<#-- @formatter:off -->
<#--
  Forge 1.7.10 arrow fired by a ranged living entity that uses the
  "Default item" projectile mode (data.hasCustomProjectile()).

  It extends EntityArrow and reuses the 1.7.10 arrow hit handling and
  RenderArrow renderer. The generated class is a distinct registered entity
  (so other mods and commands can tell these arrows apart), and exposes the
  constructors the mob's ranged attack AI uses.

  Note: the 1.12.2 template overrides onHit(RayTraceResult) to apply the
  projectile element's damage/knockback. Forge 1.7.10 EntityArrow keeps its
  hit logic private inside onUpdate and only exposes onImpact on
  EntityThrowable, so these arrows use vanilla arrow damage and knockback.
  Damage overrides for a living entity's ranged attack are not available in
  1.7.10 without re-implementing EntityArrow.onUpdate.
-->
package ${package}.entity;

import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.projectile.EntityArrow;
import net.minecraft.world.World;

public class ${name}EntityProjectile extends EntityArrow {

    public ${name}EntityProjectile(World world) {
        super(world);
        this.setSize(0.5F, 0.5F);
    }

    public ${name}EntityProjectile(World world, double x, double y, double z) {
        super(world, x, y, z);
        this.setSize(0.5F, 0.5F);
    }

    public ${name}EntityProjectile(World world, EntityLivingBase shooter, float velocity) {
        super(world, shooter, velocity);
        this.setSize(0.5F, 0.5F);
    }

    public ${name}EntityProjectile(EntityLivingBase shooter, World world) {
        this(world, shooter, 1.6F);
    }

    public ${name}EntityProjectile(World world, EntityLivingBase shooter, EntityLivingBase target, float velocity, float inaccuracy) {
        super(world, shooter, target, velocity, inaccuracy);
        this.setSize(0.5F, 0.5F);
    }

    public static ${name}EntityProjectile shoot(World world, EntityLivingBase shooter, EntityLivingBase target, float velocity, float inaccuracy) {
        ${name}EntityProjectile arrow = new ${name}EntityProjectile(world, shooter, target, velocity, inaccuracy);
        world.spawnEntityInWorld(arrow);
        return arrow;
    }

    public static ${name}EntityProjectile shoot(World world, EntityLivingBase shooter, float velocity) {
        ${name}EntityProjectile arrow = new ${name}EntityProjectile(world, shooter, velocity);
        world.spawnEntityInWorld(arrow);
        return arrow;
    }

}
<#-- @formatter:on -->
