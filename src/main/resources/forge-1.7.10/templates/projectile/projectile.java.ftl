<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#include "/procedures.java.ftl">
<#--
  Forge 1.7.10 projectile.

  1.7.10 EntityArrow handles its own impact inline in onUpdate() and offers no
  onHit(RayTraceResult) hook, so custom projectiles are built on the abstract
  net.minecraft.entity.projectile.EntityThrowable instead. This keeps the
  MCreator projectile element fields usable:
    - damage / knockback / igniteFire / showParticles
    - disableGravity -> getGravityVelocity() returns 0
    - disableDiscarding -> the projectile sticks in the block it hit
    - onHitsBlock / onHitsPlayer / onHitsEntity / onFlyingTick procedures
    - power -> launch velocity of the static shoot helpers
    - actionSound -> played when shoot(...) launches the projectile
  The renderer uses the element's projectile item as an item sprite
  (RenderSnowball), the 1.7.10 equivalent of the 1.12.2 fallback renderer.
-->
<#assign actionSound = "">
<#if data.actionSound?? && (data.actionSound.getUnmappedValue())?has_content && !data.actionSound.getUnmappedValue()?starts_with("CUSTOM:") && (data.actionSound.getMappedValue())?has_content>
<#assign actionSound = data.actionSound.getMappedValue()>
</#if>
package ${package}.entity;

<#if hasProcedure(data.onHitsPlayer) || hasProcedure(data.onHitsEntity) || hasProcedure(data.onHitsBlock) || hasProcedure(data.onFlyingTick)>
import ${package}.procedures.*;
</#if>

import java.util.Random;

import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.projectile.EntityThrowable;
import net.minecraft.util.DamageSource;
import net.minecraft.util.MathHelper;
import net.minecraft.util.MovingObjectPosition;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.world.World;

public class ${name}Entity extends EntityThrowable {

    private float damage = ${data.damage?c}F;
    private int knockback = ${data.knockback?c};
    private boolean stuck = false;

    @Override
    public void writeEntityToNBT(NBTTagCompound tagCompound) {
        super.writeEntityToNBT(tagCompound);
        tagCompound.setFloat("ForgeGenProjectileDamage", this.damage);
        tagCompound.setInteger("ForgeGenProjectileKnockback", this.knockback);
        tagCompound.setBoolean("ForgeGenProjectileStuck", this.stuck);
    }

    @Override
    public void readEntityFromNBT(NBTTagCompound tagCompound) {
        super.readEntityFromNBT(tagCompound);
        if (tagCompound.hasKey("ForgeGenProjectileDamage")) {
            this.damage = tagCompound.getFloat("ForgeGenProjectileDamage");
        }
        if (tagCompound.hasKey("ForgeGenProjectileKnockback")) {
            this.knockback = tagCompound.getInteger("ForgeGenProjectileKnockback");
        }
        if (tagCompound.hasKey("ForgeGenProjectileStuck")) {
            this.stuck = tagCompound.getBoolean("ForgeGenProjectileStuck");
        }
    }

    public ${name}Entity(World world) {
        super(world);
        this.setSize(${data.modelWidth?c}F, ${data.modelHeight?c}F);
    }

    public ${name}Entity(World world, double x, double y, double z) {
        super(world, x, y, z);
        this.setSize(${data.modelWidth?c}F, ${data.modelHeight?c}F);
    }

    public ${name}Entity(EntityLivingBase shooter, World world) {
        super(world, shooter);
        this.setSize(${data.modelWidth?c}F, ${data.modelHeight?c}F);
    }

    private void discard() {
        this.motionX = 0.0D;
        this.motionY = 0.0D;
        this.motionZ = 0.0D;
        this.setDead();
    }

    @Override
    protected float getGravityVelocity() {
        <#if data.disableGravity>
        return 0.0F;
        <#else>
        return super.getGravityVelocity();
        </#if>
    }

    @Override
    protected void onImpact(MovingObjectPosition movingObjectPosition) {
        if (this.worldObj.isRemote) {
            <#if data.disableDiscarding>
            if (movingObjectPosition.typeOfHit == MovingObjectPosition.MovingObjectType.BLOCK) {
                this.stuck = true;
                this.motionX = 0.0D;
                this.motionY = 0.0D;
                this.motionZ = 0.0D;
            }
            </#if>
            return;
        }
        if (movingObjectPosition.entityHit != null) {
            Entity hit = movingObjectPosition.entityHit;
            if (hit instanceof EntityLivingBase) {
                EntityLivingBase livingHit = (EntityLivingBase) hit;
                livingHit.attackEntityFrom(DamageSource.causeThrownDamage(this, this.getThrower()), this.damage);
                <#if data.knockback != 0>
                double horizontalSpeed = MathHelper.sqrt_double(this.motionX * this.motionX + this.motionZ * this.motionZ);
                if (horizontalSpeed > 0.0D) {
                    livingHit.motionX += this.motionX * (double) this.knockback * 0.6D / horizontalSpeed;
                    livingHit.motionZ += this.motionZ * (double) this.knockback * 0.6D / horizontalSpeed;
                    livingHit.motionY += 0.1D;
                }
                </#if>
                <#if data.igniteFire>
                livingHit.setFire(5);
                </#if>
            }
            <#if hasProcedure(data.onHitsPlayer)>
            if (hit instanceof EntityPlayer) {
                <@procedureCode data.onHitsPlayer, {
                    "x": "this.posX",
                    "y": "this.posY",
                    "z": "this.posZ",
                    "entity": "hit",
                    "sourceentity": "this.getThrower()",
                    "immediatesourceentity": "this",
                    "world": "this.worldObj"
                }/>
            }
            </#if>
            <#if hasProcedure(data.onHitsEntity)>
            if (!(hit instanceof EntityPlayer)) {
                <@procedureCode data.onHitsEntity, {
                    "x": "this.posX",
                    "y": "this.posY",
                    "z": "this.posZ",
                    "entity": "hit",
                    "sourceentity": "this.getThrower()",
                    "immediatesourceentity": "this",
                    "world": "this.worldObj"
                }/>
            }
            </#if>
            this.discard();
        } else if (movingObjectPosition.typeOfHit == MovingObjectPosition.MovingObjectType.BLOCK) {
            <#if hasProcedure(data.onHitsBlock)>
            <@procedureCode data.onHitsBlock, {
                "x": "movingObjectPosition.blockX",
                "y": "movingObjectPosition.blockY",
                "z": "movingObjectPosition.blockZ",
                "entity": "this.getThrower()",
                "immediatesourceentity": "this",
                "world": "this.worldObj"
            }/>
            </#if>
            <#if data.disableDiscarding>
            this.stuck = true;
            this.motionX = 0.0D;
            this.motionY = 0.0D;
            this.motionZ = 0.0D;
            <#else>
            this.discard();
            </#if>
        } else {
            this.discard();
        }
    }

    @Override
    public void onUpdate() {
        if (this.stuck) {
            <#if hasProcedure(data.onFlyingTick)>
            <@procedureCode data.onFlyingTick, {
                "x": "this.posX",
                "y": "this.posY",
                "z": "this.posZ",
                "entity": "this.getThrower()",
                "immediatesourceentity": "this",
                "world": "this.worldObj"
            }/>
            </#if>
            return;
        }
        super.onUpdate();
        if (this.worldObj.isRemote && !this.inGround) {
            <#if data.showParticles>
            this.worldObj.spawnParticle("crit", this.posX, this.posY, this.posZ, -this.motionX * 0.2D, -this.motionY * 0.2D, -this.motionZ * 0.2D);
            </#if>
        }
        <#if hasProcedure(data.onFlyingTick)>
        <@procedureCode data.onFlyingTick, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this.getThrower()",
            "immediatesourceentity": "this",
            "world": "this.worldObj"
        }/>
        </#if>
    }

    public static ${name}Entity shoot(World world, EntityLivingBase shooter, Random random) {
        return shoot(world, shooter, random, ${data.power?c}F, ${data.damage?c}, ${data.knockback?c});
    }

    public static ${name}Entity shoot(World world, EntityLivingBase shooter, Random random, float pullingPower) {
        return shoot(world, shooter, random, pullingPower * ${data.power?c}F, ${data.damage?c}, ${data.knockback?c});
    }

    public static ${name}Entity shoot(World world, EntityLivingBase shooter, Random random, float power, double damage, int knockback) {
        ${name}Entity projectile = new ${name}Entity(shooter, world);
        projectile.damage = (float) damage;
        projectile.knockback = knockback;
        projectile.setThrowableHeading(shooter.getLook(1).xCoord, shooter.getLook(1).yCoord, shooter.getLook(1).zCoord, power * 2.0F, 0.0F);
        <#if data.igniteFire>
        projectile.setFire(100);
        </#if>
        world.spawnEntityInWorld(projectile);
        <#if actionSound?has_content>
        world.playSoundAtEntity(shooter, "${actionSound}", 1.0F, 1.0F / (world.rand.nextFloat() * 0.5F + 1.0F) + (power * 0.5F));
        </#if>
        return projectile;
    }

    public static ${name}Entity shoot(EntityLivingBase shooter, EntityLivingBase target) {
        ${name}Entity projectile = new ${name}Entity(shooter, shooter.worldObj);
        double x = target.posX - shooter.posX;
        double y = target.posY + (double) target.getEyeHeight() - 1.1D;
        double z = target.posZ - shooter.posZ;
        double horizontal = MathHelper.sqrt_double(x * x + z * z);
        projectile.setThrowableHeading(x, y - projectile.posY + horizontal * 0.2F, z, ${data.power?c}F * 2.0F, 12.0F);
        <#if data.igniteFire>
        projectile.setFire(100);
        </#if>
        shooter.worldObj.spawnEntityInWorld(projectile);
        <#if actionSound?has_content>
        shooter.worldObj.playSoundAtEntity(shooter, "${actionSound}", 1.0F, 1.0F / (shooter.worldObj.rand.nextFloat() * 0.5F + 1.0F));
        </#if>
        return projectile;
    }

}
<#-- @formatter:on -->
