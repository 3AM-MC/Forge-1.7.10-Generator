<#include "/tags.ftl">
<#--
  Forge 1.7.10 has no entity type tag registry. Workspace ENTITIES tags are
  resolved at generation time into instanceof checks for entity classes that
  exist in 1.7.10. Entries without a 1.7.10 counterpart (for example Husks or
  Piglins added in later versions) are skipped instead of producing broken
  references or broadening the check to an unrelated mob.
-->
<#assign _ws = generator.getWorkspace()>
<#assign _entityClasses = {
    "EntityBlaze": "net.minecraft.entity.monster.EntityBlaze",
    "EntityCaveSpider": "net.minecraft.entity.monster.EntityCaveSpider",
    "EntityCreeper": "net.minecraft.entity.monster.EntityCreeper",
    "EntityEnderman": "net.minecraft.entity.monster.EntityEnderman",
    "EntityGhast": "net.minecraft.entity.monster.EntityGhast",
    "EntityGiantZombie": "net.minecraft.entity.monster.EntityGiantZombie",
    "EntityIronGolem": "net.minecraft.entity.monster.EntityIronGolem",
    "EntityMagmaCube": "net.minecraft.entity.monster.EntityMagmaCube",
    "EntityPigZombie": "net.minecraft.entity.monster.EntityPigZombie",
    "EntitySilverfish": "net.minecraft.entity.monster.EntitySilverfish",
    "EntitySkeleton": "net.minecraft.entity.monster.EntitySkeleton",
    "EntitySlime": "net.minecraft.entity.monster.EntitySlime",
    "EntitySnowman": "net.minecraft.entity.monster.EntitySnowman",
    "EntitySpider": "net.minecraft.entity.monster.EntitySpider",
    "EntityWitch": "net.minecraft.entity.monster.EntityWitch",
    "EntityWither": "net.minecraft.entity.boss.EntityWither",
    "EntityZombie": "net.minecraft.entity.monster.EntityZombie",
    "EntityBat": "net.minecraft.entity.passive.EntityBat",
    "EntityChicken": "net.minecraft.entity.passive.EntityChicken",
    "EntityCow": "net.minecraft.entity.passive.EntityCow",
    "EntityHorse": "net.minecraft.entity.passive.EntityHorse",
    "EntityMooshroom": "net.minecraft.entity.passive.EntityMooshroom",
    "EntityOcelot": "net.minecraft.entity.passive.EntityOcelot",
    "EntityPig": "net.minecraft.entity.passive.EntityPig",
    "EntitySheep": "net.minecraft.entity.passive.EntitySheep",
    "EntitySquid": "net.minecraft.entity.passive.EntitySquid",
    "EntityVillager": "net.minecraft.entity.passive.EntityVillager",
    "EntityWolf": "net.minecraft.entity.passive.EntityWolf",
    "EntityDragon": "net.minecraft.entity.boss.EntityDragon",
    "EntityWitherSkull": "net.minecraft.entity.projectile.EntityWitherSkull",
    "EntityItem": "net.minecraft.entity.item.EntityItem",
    "EntityXPOrb": "net.minecraft.entity.item.EntityXPOrb",
    "EntityArrow": "net.minecraft.entity.projectile.EntityArrow",
    "EntitySnowball": "net.minecraft.entity.projectile.EntitySnowball",
    "EntityEnderPearl": "net.minecraft.entity.item.EntityEnderPearl",
    "EntityEnderEye": "net.minecraft.entity.item.EntityEnderEye",
    "EntityFireball": "net.minecraft.entity.projectile.EntityFireball",
    "EntitySmallFireball": "net.minecraft.entity.projectile.EntitySmallFireball",
    "EntityLargeFireball": "net.minecraft.entity.projectile.EntityLargeFireball",
    "EntityEgg": "net.minecraft.entity.projectile.EntityEgg",
    "EntityPotion": "net.minecraft.entity.projectile.EntityPotion",
    "EntityExpBottle": "net.minecraft.entity.item.EntityExpBottle",
    "EntityEnderCrystal": "net.minecraft.entity.item.EntityEnderCrystal",
    "EntityHanging": "net.minecraft.entity.EntityHanging",
    "EntityPainting": "net.minecraft.entity.item.EntityPainting",
    "EntityItemFrame": "net.minecraft.entity.item.EntityItemFrame",
    "EntityLeashKnot": "net.minecraft.entity.EntityLeashKnot",
    "EntityBoat": "net.minecraft.entity.item.EntityBoat",
    "EntityMinecart": "net.minecraft.entity.item.EntityMinecart",
    "EntityMinecartEmpty": "net.minecraft.entity.item.EntityMinecartEmpty",
    "EntityMinecartChest": "net.minecraft.entity.item.EntityMinecartChest",
    "EntityMinecartFurnace": "net.minecraft.entity.item.EntityMinecartFurnace",
    "EntityMinecartHopper": "net.minecraft.entity.item.EntityMinecartHopper",
    "EntityMinecartTNT": "net.minecraft.entity.item.EntityMinecartTNT",
    "EntityMinecartMobSpawner": "net.minecraft.entity.ai.EntityMinecartMobSpawner",
    "EntityFallingBlock": "net.minecraft.entity.item.EntityFallingBlock",
    "EntityTNTPrimed": "net.minecraft.entity.item.EntityTNTPrimed",
    "EntityLightningBolt": "net.minecraft.entity.effect.EntityLightningBolt",
    "EntityPlayer": "net.minecraft.entity.player.EntityPlayer"
}>
/*@logic*/(new Object() {
    public boolean test(Object entity, String tag) {
        if (entity == null || tag == null) {
            return false;
        }
        String _t = tag.trim().toLowerCase(java.util.Locale.ENGLISH);
        if (_t.startsWith("tag:")) {
            _t = _t.substring(4).trim();
        }
        if (_t.startsWith("#")) {
            _t = _t.substring(1).trim();
        }
<#list _ws.getTagElements().entrySet() as _mapEntry>
    <#assign _tagKey = _mapEntry.getKey()?string>
    <#if tagKeyType(_tagKey) == "ENTITIES">
        <#assign _checks = []>
        <#list tagFlattenEntries(_ws, _tagKey, "ENTITIES") as _entry>
            <#if _entry?starts_with("CUSTOM:")>
                <#assign _customName = _entry?remove_beginning("CUSTOM:")>
                <#assign _customElement = _ws.getModElementByName(_customName)!"">
                <#if _customElement?has_content>
                    <#assign _checks = _checks + ["entity instanceof " + package + ".entity." + _customName + "Entity"]>
                </#if>
            <#elseif _entityClasses[_entry]??>
                <#assign _checks = _checks + ["entity instanceof " + _entityClasses[_entry]]>
            </#if>
        </#list>
        <#if (_checks?size gt 0)>
        <#assign _path = tagKeyPath(_tagKey)?lower_case>
        <#assign _short = _path?keep_after_last(":")>
        if ((_t.equals("${_path?js_string}") || _t.endsWith(":${_short?js_string}") || _t.equals("${_short?js_string}"))
                && (${_checks?join(" || ")})) {
            return true;
        }
        </#if>
    </#if>
</#list>
        return false;
    }
}.test(${input$entity!"null"}, ${input$tag!"null"}))
