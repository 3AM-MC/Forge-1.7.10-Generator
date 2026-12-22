<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#include "/procedures.java.ftl">
<#--
  Forge 1.7.10 living entity.

  The superclass follows the 1.12.2 generator logic, mapped onto 1.7.10
  classes:
    tameable            -> EntityTameable (which already is an EntityAnimal)
    breedable           -> EntityAnimal
    aiBase != (none)    -> the matching vanilla mob class (EntityZombie, ...)
    mobBehaviourType Creature -> EntityCreature
    otherwise           -> EntityMob

  Attributes use 1.7.10 SharedMonsterAttributes (maxHealth, followRange,
  knockbackResistance, movementSpeed, attackDamage). 1.7.10 has no armor
  attribute: armorBaseValue is added through getTotalArmorValue().

  AI tasks are added to this.tasks / this.targetTasks in the constructor.
  The task code in aicode is produced from the AI task blockly editor through
  templates/aitasks/*.java.ftl, which use the 1.7.10 EntityAI* constructors.
  Bat, MagmaCube, Slime and Squid have hardcoded vanilla AI, so their task
  code is not emitted (matching unmodifiable_ai_bases in the definition).

  The 1.12.2-only pieces are intentionally left out and listed in
  field_exclusions of the definition: custom DataWatcher parameters,
  inventories/GUI, boss bars, projectile custom item types, water/flying
  navigation flags, collision overrides, damage-type immunities other than
  fire, and the onInitialSpawn hook.
-->
<#assign aiBase = (data.aiBase!"(none)")>
<#if aiBase == "">
<#assign aiBase = "(none)">
</#if>
<#assign extendsClass = "net.minecraft.entity.monster.EntityMob">
<#if data.tameable>
<#assign extendsClass = "net.minecraft.entity.passive.EntityTameable">
<#elseif data.breedable>
<#assign extendsClass = "net.minecraft.entity.passive.EntityAnimal">
<#elseif aiBase == "Bat">
<#assign extendsClass = "net.minecraft.entity.passive.EntityBat">
<#elseif aiBase == "Blaze">
<#assign extendsClass = "net.minecraft.entity.monster.EntityBlaze">
<#elseif aiBase == "Chicken">
<#assign extendsClass = "net.minecraft.entity.passive.EntityChicken">
<#elseif aiBase == "Cow">
<#assign extendsClass = "net.minecraft.entity.passive.EntityCow">
<#elseif aiBase == "Creeper">
<#assign extendsClass = "net.minecraft.entity.monster.EntityCreeper">
<#elseif aiBase == "Enderman">
<#assign extendsClass = "net.minecraft.entity.monster.EntityEnderman">
<#elseif aiBase == "Horse">
<#assign extendsClass = "net.minecraft.entity.passive.EntityHorse">
<#elseif aiBase == "IronGolem">
<#assign extendsClass = "net.minecraft.entity.monster.EntityIronGolem">
<#elseif aiBase == "MagmaCube">
<#assign extendsClass = "net.minecraft.entity.monster.EntityMagmaCube">
<#elseif aiBase == "Ocelot">
<#assign extendsClass = "net.minecraft.entity.passive.EntityOcelot">
<#elseif aiBase == "Pig">
<#assign extendsClass = "net.minecraft.entity.passive.EntityPig">
<#elseif aiBase == "Skeleton">
<#assign extendsClass = "net.minecraft.entity.monster.EntitySkeleton">
<#elseif aiBase == "Slime">
<#assign extendsClass = "net.minecraft.entity.monster.EntitySlime">
<#elseif aiBase == "Spider">
<#assign extendsClass = "net.minecraft.entity.monster.EntitySpider">
<#elseif aiBase == "Squid">
<#assign extendsClass = "net.minecraft.entity.passive.EntitySquid">
<#elseif aiBase == "Villager">
<#assign extendsClass = "net.minecraft.entity.passive.EntityVillager">
<#elseif aiBase == "Witch">
<#assign extendsClass = "net.minecraft.entity.monster.EntityWitch">
<#elseif aiBase == "Wolf">
<#assign extendsClass = "net.minecraft.entity.passive.EntityWolf">
<#elseif aiBase == "Zombie">
<#assign extendsClass = "net.minecraft.entity.monster.EntityZombie">
<#elseif (data.mobBehaviourType!"Mob") == "Creature">
<#assign extendsClass = "net.minecraft.entity.EntityCreature">
</#if>
<#assign isMobClass = extendsClass == "net.minecraft.entity.monster.EntityMob">
<#assign isAnimal = data.tameable || data.breedable>
<#-- 1.7.10 AI tasks such as EntityAIWander / EntityAIAttackOnCollide require an
     EntityCreature owner. Bat and Ghast extend EntityFlying/EntityAmbientCreature
     and Slime/MagmaCube extend EntityLiving directly, so those bases keep their
     vanilla AI and never receive Blockly tasks. Squid keeps vanilla water AI too. -->
<#assign aiTasksEnabled = data.hasAI && aiBase != "Bat" && aiBase != "Ghast" && aiBase != "MagmaCube" && aiBase != "Slime" && aiBase != "Squid">
<#-- 1.7.10 EntityAIControlledByPlayer takes any EntityLiving (its host field is
     EntityLiving), so every generated mob can be steered while mounted. -->
<#assign ridableSupported = data.ridable>
<#assign spawnType = "monster">
<#if data.mobSpawningType??>
<#assign spawnType = (data.mobSpawningType.getUnmappedValue())!"monster">
</#if>
<#assign creatureType = "UNDEFINED">
<#if (data.mobCreatureType!"UNDEFINED") == "UNDEAD">
<#assign creatureType = "UNDEAD">
<#elseif (data.mobCreatureType!"UNDEFINED") == "ARTHROPOD">
<#assign creatureType = "ARTHROPOD">
</#if>
<#assign livingSound = "">
<#if data.livingSound?? && (data.livingSound.getUnmappedValue())?has_content && !data.livingSound.getUnmappedValue()?starts_with("CUSTOM:") && (data.livingSound.getMappedValue())?has_content>
<#assign livingSound = data.livingSound.getMappedValue()>
</#if>
<#assign hurtSound = "">
<#if data.hurtSound?? && (data.hurtSound.getUnmappedValue())?has_content && !data.hurtSound.getUnmappedValue()?starts_with("CUSTOM:") && (data.hurtSound.getMappedValue())?has_content>
<#assign hurtSound = data.hurtSound.getMappedValue()>
</#if>
<#assign deathSound = "">
<#if data.deathSound?? && (data.deathSound.getUnmappedValue())?has_content && !data.deathSound.getUnmappedValue()?starts_with("CUSTOM:") && (data.deathSound.getMappedValue())?has_content>
<#assign deathSound = data.deathSound.getMappedValue()>
</#if>
<#assign stepSound = "">
<#if data.stepSound?? && (data.stepSound.getUnmappedValue())?has_content && !data.stepSound.getUnmappedValue()?starts_with("CUSTOM:") && (data.stepSound.getMappedValue())?has_content>
<#assign stepSound = data.stepSound.getMappedValue()>
</#if>
package ${package}.entity;

<#if hasProcedure(data.whenMobIsHurt) || hasProcedure(data.whenMobDies) || hasProcedure(data.whenThisMobKillsAnother) || hasProcedure(data.whenMobFalls) || hasProcedure(data.onStruckByLightning) || hasProcedure(data.onMobTickUpdate) || hasProcedure(data.onPlayerCollidesWith) || hasProcedure(data.onRightClickedOn) || hasProcedure(data.spawningCondition)>
import ${package}.procedures.*;
</#if>

import net.minecraft.block.Block;
import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityAgeable;
import net.minecraft.entity.EntityCreature;
import net.minecraft.entity.EntityLiving;
import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.EnumCreatureAttribute;
import net.minecraft.entity.EnumCreatureType;
import net.minecraft.entity.SharedMonsterAttributes;
import net.minecraft.entity.ai.EntityAIArrowAttack;
import net.minecraft.entity.ai.EntityAIAttackOnCollide;
import net.minecraft.entity.ai.EntityAIAvoidEntity;
import net.minecraft.entity.ai.EntityAIBreakDoor;
import net.minecraft.entity.ai.EntityAIControlledByPlayer;
import net.minecraft.entity.ai.EntityAIEatGrass;
import net.minecraft.entity.ai.EntityAIFollowOwner;
import net.minecraft.entity.ai.EntityAIFollowParent;
import net.minecraft.entity.ai.EntityAIHurtByTarget;
import net.minecraft.entity.ai.EntityAILeapAtTarget;
import net.minecraft.entity.ai.EntityAILookIdle;
import net.minecraft.entity.ai.EntityAIMate;
import net.minecraft.entity.ai.EntityAIMoveIndoors;
import net.minecraft.entity.ai.EntityAINearestAttackableTarget;
import net.minecraft.entity.ai.EntityAIOpenDoor;
import net.minecraft.entity.ai.EntityAIOwnerHurtByTarget;
import net.minecraft.entity.ai.EntityAIOwnerHurtTarget;
import net.minecraft.entity.ai.EntityAIPanic;
import net.minecraft.entity.ai.EntityAIRestrictSun;
import net.minecraft.entity.ai.EntityAISwimming;
import net.minecraft.entity.ai.EntityAITempt;
import net.minecraft.entity.ai.EntityAIWander;
import net.minecraft.entity.ai.EntityAIWatchClosest;
import net.minecraft.entity.effect.EntityLightningBolt;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.projectile.EntityArrow;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraft.util.DamageSource;
import net.minecraft.util.MathHelper;
import net.minecraft.world.World;

public class ${name}Entity extends ${extendsClass}<#if data.ranged> implements net.minecraft.entity.IRangedAttackMob</#if> {

    public ${name}Entity(World world) {
        super(world);
        this.setSize(${data.modelWidth?c}F, ${data.modelHeight?c}F);
        this.stepHeight = ${data.stepHeight?c}F;
        this.isImmuneToFire = ${data.immuneToFire?c};
        <#if (data.mobLabel!"")?has_content>
        this.setCustomNameTag("${data.mobLabel?js_string}");
        </#if>
        <#if !data.equipmentMainHand.isEmpty()>
        this.setCurrentItemOrArmor(0, ${mappedMCItemToItemStackCode(data.equipmentMainHand, 1)});
        </#if>
        <#if !data.equipmentHelmet.isEmpty()>
        this.setCurrentItemOrArmor(4, ${mappedMCItemToItemStackCode(data.equipmentHelmet, 1)});
        </#if>
        <#if !data.equipmentBody.isEmpty()>
        this.setCurrentItemOrArmor(3, ${mappedMCItemToItemStackCode(data.equipmentBody, 1)});
        </#if>
        <#if !data.equipmentLeggings.isEmpty()>
        this.setCurrentItemOrArmor(2, ${mappedMCItemToItemStackCode(data.equipmentLeggings, 1)});
        </#if>
        <#if !data.equipmentBoots.isEmpty()>
        this.setCurrentItemOrArmor(1, ${mappedMCItemToItemStackCode(data.equipmentBoots, 1)});
        </#if>
        <#if data.tameable>
        this.tasks.addTask(1, this.aiSit);
        </#if>
        <#if ridableSupported>
        this.tasks.addTask(0, new EntityAIControlledByPlayer(this, 0.3F));
        </#if>
        <#if data.ranged>
        this.tasks.addTask(1, new EntityAIArrowAttack(this, 1.0D, ${data.rangedAttackInterval?c}, ${data.rangedAttackRadius?c}F));
        </#if>
        <#if aiTasksEnabled && aicode?? && aicode?has_content>
        ${aicode}
        </#if>
    }

    @Override
    protected void entityInit() {
        super.entityInit();
    }

    @Override
    protected void applyEntityAttributes() {
        super.applyEntityAttributes();
        if (this.getEntityAttribute(SharedMonsterAttributes.maxHealth) == null) {
            this.getAttributeMap().registerAttribute(SharedMonsterAttributes.maxHealth);
        }
        this.getEntityAttribute(SharedMonsterAttributes.maxHealth).setBaseValue(${data.health?c}D);
        if (this.getEntityAttribute(SharedMonsterAttributes.movementSpeed) == null) {
            this.getAttributeMap().registerAttribute(SharedMonsterAttributes.movementSpeed);
        }
        this.getEntityAttribute(SharedMonsterAttributes.movementSpeed).setBaseValue(${data.movementSpeed?c}D);
        if (this.getEntityAttribute(SharedMonsterAttributes.knockbackResistance) == null) {
            this.getAttributeMap().registerAttribute(SharedMonsterAttributes.knockbackResistance);
        }
        this.getEntityAttribute(SharedMonsterAttributes.knockbackResistance).setBaseValue(${data.knockbackResistance?c}D);
        if (this.getEntityAttribute(SharedMonsterAttributes.followRange) == null) {
            this.getAttributeMap().registerAttribute(SharedMonsterAttributes.followRange);
        }
        this.getEntityAttribute(SharedMonsterAttributes.followRange).setBaseValue(${data.followRange?c}D);
        if (this.getEntityAttribute(SharedMonsterAttributes.attackDamage) == null) {
            this.getAttributeMap().registerAttribute(SharedMonsterAttributes.attackDamage);
        }
        this.getEntityAttribute(SharedMonsterAttributes.attackDamage).setBaseValue(${data.attackStrength?c}D);
    }

    @Override
    public boolean isAIEnabled() {
        return <#if data.hasAI || ridableSupported || data.ranged>true<#else>false</#if>;
    }

    @Override
    protected boolean canDespawn() {
        <#if data.doesDespawnWhenIdle>
        return super.canDespawn();
        <#else>
        return false;
        </#if>
    }

    <#if data.armorBaseValue != 0>
    @Override
    public int getTotalArmorValue() {
        return (int) Math.round(${data.armorBaseValue?c} + super.getTotalArmorValue());
    }
    </#if>

    @Override
    public EnumCreatureAttribute getCreatureAttribute() {
        return EnumCreatureAttribute.${creatureType};
    }

    @Override
    protected int getExperiencePoints(EntityPlayer player) {
        return ${data.xpAmount?c};
    }

    @Override
    protected void dropFewItems(boolean wasRecentlyHit, int lootingModifier) {
        super.dropFewItems(wasRecentlyHit, lootingModifier);
        <#if !data.mobDrop.isEmpty()>
        this.entityDropItem(${mappedMCItemToItemStackCode(data.mobDrop, 1)}, 0.0F);
        </#if>
    }

    @Override
    public double getMountedYOffset() {
        return super.getMountedYOffset() + ${data.mountedYOffset?c}D;
    }

    <#if livingSound?has_content>
    @Override
    protected String getLivingSound() {
        return "${livingSound}";
    }
    </#if>

    <#if hurtSound?has_content>
    @Override
    protected String getHurtSound() {
        return "${hurtSound}";
    }
    </#if>

    <#if deathSound?has_content>
    @Override
    protected String getDeathSound() {
        return "${deathSound}";
    }
    </#if>

    @Override
    protected void func_145780_a(int x, int y, int z, Block block) {
        <#if stepSound?has_content>
        this.playSound("${stepSound}", 0.15F, 1.0F);
        <#else>
        super.func_145780_a(x, y, z, block);
        </#if>
    }

    <#if hasProcedure(data.whenMobIsHurt)>
    @Override
    public boolean attackEntityFrom(DamageSource source, float amount) {
        <#if hasReturnValueOf(data.whenMobIsHurt, "logic")>
        if (!(<@procedureOBJToConditionCode object=data.whenMobIsHurt customVals={
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "source.getEntity()",
            "immediatesourceentity": "source.getSourceOfDamage()",
            "world": "this.worldObj",
            "damagesource": "source",
            "amount": "amount"
        }/>)) {
            return false;
        }
        </#if>
        if (super.attackEntityFrom(source, amount)) {
            <#if !hasReturnValueOf(data.whenMobIsHurt, "logic")>
            <@procedureCode data.whenMobIsHurt, {
                "x": "this.posX",
                "y": "this.posY",
                "z": "this.posZ",
                "entity": "this",
                "sourceentity": "source.getEntity()",
                "immediatesourceentity": "source.getSourceOfDamage()",
                "world": "this.worldObj",
                "damagesource": "source",
                "amount": "amount"
            }/>
            </#if>
            return true;
        }
        return false;
    }
    </#if>

    <#if hasProcedure(data.whenMobDies)>
    @Override
    public void onDeath(DamageSource source) {
        super.onDeath(source);
        <@procedureCode data.whenMobDies, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "source.getEntity()",
            "immediatesourceentity": "source.getSourceOfDamage()",
            "world": "this.worldObj",
            "damagesource": "source"
        }/>
    }
    </#if>

    <#if hasProcedure(data.whenThisMobKillsAnother)>
    @Override
    public void onKillEntity(EntityLivingBase entity) {
        super.onKillEntity(entity);
        <@procedureCode data.whenThisMobKillsAnother, {
            "x": "entity.posX",
            "y": "entity.posY",
            "z": "entity.posZ",
            "entity": "entity",
            "sourceentity": "this",
            "immediatesourceentity": "this",
            "world": "this.worldObj",
            "damagesource": "DamageSource.causeMobDamage(this)"
        }/>
    }
    </#if>

    <#if hasProcedure(data.whenMobFalls)>
    @Override
    protected void fall(float distance) {
        super.fall(distance);
        <@procedureCode data.whenMobFalls, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "world": "this.worldObj",
            "damagesource": "DamageSource.fall"
        }/>
    }
    </#if>

    <#if hasProcedure(data.onStruckByLightning)>
    @Override
    public void onStruckByLightning(EntityLightningBolt bolt) {
        super.onStruckByLightning(bolt);
        <@procedureCode data.onStruckByLightning, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "this",
            "immediatesourceentity": "bolt",
            "world": "this.worldObj"
        }/>
    }
    </#if>

    <#if hasProcedure(data.onMobTickUpdate)>
    @Override
    public void onEntityUpdate() {
        super.onEntityUpdate();
        <@procedureCode data.onMobTickUpdate, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "world": "this.worldObj"
        }/>
    }
    </#if>

    <#if hasProcedure(data.onPlayerCollidesWith)>
    @Override
    public void onCollideWithPlayer(EntityPlayer sourceentity) {
        super.onCollideWithPlayer(sourceentity);
        <@procedureCode data.onPlayerCollidesWith, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "sourceentity",
            "world": "this.worldObj"
        }/>
    }
    </#if>

    <#if isAnimal>
    @Override
    public EntityAgeable createChild(EntityAgeable ageable) {
        ${name}Entity child = new ${name}Entity(this.worldObj);
        <#if data.tameable>
        if (this.isTamed()) {
            child.setTamed(true);
            child.func_152115_b(this.func_152113_b());
        }
        </#if>
        return child;
    }

    @Override
    public boolean isBreedingItem(ItemStack stack) {
        <#if (data.breedTriggerItems![])?has_content>
        if (stack == null) {
            return false;
        }
        <#list (data.breedTriggerItems![]) as item>
        if (stack.getItem() == (${mappedMCItemToItemStackCode(item, 1)}).getItem()) {
            return true;
        }
        </#list>
        return false;
        <#else>
        return super.isBreedingItem(stack);
        </#if>
    }
    </#if>

    @Override
    public boolean interact(EntityPlayer player) {
        <#if ridableSupported>
        if (!this.worldObj.isRemote && this.riddenByEntity == null && player.riddenByEntity == null) {
            player.mountEntity(this);
            return true;
        }
        </#if>
        <#if data.tameable>
        if (!this.isTamed()) {
            ItemStack held = player.getHeldItem();
            if (held != null && this.isBreedingItem(held)) {
                if (!this.worldObj.isRemote) {
                    this.setTamed(true);
                    this.func_152115_b(player.getUniqueID().toString());
                    this.playTameEffect(true);
                    this.worldObj.setEntityState(this, (byte) 7);
                }
                if (--held.stackSize <= 0) {
                    player.inventory.setInventorySlotContents(player.inventory.currentItem, (ItemStack) null);
                }
                return true;
            }
            return super.interact(player);
        } else if (this.func_152114_e(player)) {
            if (!this.worldObj.isRemote) {
                this.setSitting(!this.isSitting());
                this.isJumping = false;
                this.getNavigator().clearPathEntity();
            }
            return true;
        }
        </#if>
        <#if hasProcedure(data.onRightClickedOn)>
        <#if hasReturnValueOf(data.onRightClickedOn, "actionresulttype")>
        Object _interactionResult = <@procedureOBJToInteractionResultCode object=data.onRightClickedOn customVals={
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "player",
            "immediatesourceentity": "player",
            "world": "this.worldObj",
            "itemstack": "player.getHeldItem()"
        }/>;
        if ("SUCCESS".equals(_interactionResult) || "CONSUME".equals(_interactionResult)) {
            return true;
        }
        if ("FAIL".equals(_interactionResult)) {
            return false;
        }
        return super.interact(player);
        <#else>
        <@procedureCode data.onRightClickedOn, {
            "x": "this.posX",
            "y": "this.posY",
            "z": "this.posZ",
            "entity": "this",
            "sourceentity": "player",
            "immediatesourceentity": "player",
            "world": "this.worldObj",
            "itemstack": "player.getHeldItem()"
        }/>
        return true;
        </#if>
        <#else>
        return super.interact(player);
        </#if>
    }

    <#if ridableSupported>
    @Override
    public boolean canBeSteered() {
        return <#if data.canControlForward || data.canControlStrafe>true<#else>false</#if>;
    }
    </#if>

    <#if data.ranged>
    @Override
    public void attackEntityWithRangedAttack(EntityLivingBase target, float distanceFactor) {
        <#if data.hasCustomProjectile()>
        ${name}EntityProjectile projectile = new ${name}EntityProjectile(this.worldObj, this, target, 1.6F, (float) (14 - this.worldObj.difficultySetting.getDifficultyId() * 4));
        this.worldObj.spawnEntityInWorld(projectile);
        <#else>
        EntityArrow arrow = new EntityArrow(this.worldObj, this, target, 1.6F, (float) (14 - this.worldObj.difficultySetting.getDifficultyId() * 4));
        arrow.setDamage((double) (distanceFactor * 2.0F) + this.rand.nextGaussian() * 0.25D + (double) ((float) this.worldObj.difficultySetting.getDifficultyId() * 0.11F));
        this.worldObj.spawnEntityInWorld(arrow);
        </#if>
        this.playSound("random.bow", 1.0F, 1.0F / (this.getRNG().nextFloat() * 0.4F + 0.8F));
    }
    </#if>

    @Override
    public boolean getCanSpawnHere() {
        int spawnX = MathHelper.floor_double(this.posX);
        int spawnY = MathHelper.floor_double(this.posY);
        int spawnZ = MathHelper.floor_double(this.posZ);
        <#if hasProcedure(data.spawningCondition)>
        if (!(<@procedureOBJToConditionCode object=data.spawningCondition customVals={
            "x": "spawnX",
            "y": "spawnY",
            "z": "spawnZ",
            "world": "this.worldObj"
        }/>)) {
            return false;
        }
        </#if>
        <#if spawnType == "waterCreature" || spawnType == "waterAmbient" || spawnType == "undergroundWaterCreature">
        return this.isInWater() && super.getCanSpawnHere();
        <#elseif spawnType == "creature">
        return this.worldObj.getBlock(spawnX, spawnY - 1, spawnZ) == Blocks.grass
                && this.worldObj.getFullBlockLightValue(spawnX, spawnY, spawnZ) > 8
                && super.getCanSpawnHere();
        <#elseif spawnType == "monster" && isMobClass>
        return this.worldObj.difficultySetting != net.minecraft.world.EnumDifficulty.PEACEFUL
                && this.isValidLightLevel()
                && super.getCanSpawnHere();
        <#else>
        return super.getCanSpawnHere();
        </#if>
    }

}
<#-- @formatter:on -->
