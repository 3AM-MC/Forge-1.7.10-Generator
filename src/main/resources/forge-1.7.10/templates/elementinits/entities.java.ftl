<#-- @formatter:off -->
<#--
  Forge 1.7.10 entity registration.

  Every entity is registered with the classic FML pair:
    1. EntityRegistry.registerGlobalEntityID / EntityList.addMapping - gives the
       entity a stable id in 0..255, a plain name used by spawn eggs and dungeon
       chests, and (for living entities with spawn eggs) the 1.7.10 metadata egg
       colours.
    2. EntityRegistry.registerModEntity - adds the mod's spawn tracking entry.
       The global mapping must exist first, so FML keeps the plain name.

  Renderers are registered separately on the physical client through
  entityrenderers.java.ftl. Custom attributes (attributes.java.ftl) are
  registered on the event bus from here as well.
-->
package ${package}.init;

import java.util.List;

import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.common.Loader;
import cpw.mods.fml.common.ModContainer;
import cpw.mods.fml.common.registry.EntityRegistry;
import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.entity.EntityLiving;
import net.minecraft.entity.EnumCreatureType;
import net.minecraft.world.biome.BiomeGenBase;
import net.minecraftforge.common.DungeonHooks;

import ${package}.${JavaModName};

public class ${JavaModName}Entities {

    public static void init() {
        Object mod = findModInstance();
        int modEntityId = 0;

        <#list (types.livingentities![]) as entity>
        <#assign entityName = entity.getModElement().getName()>
        <#assign entityRegistryName = entity.getModElement().getRegistryName()>
        EntityRegistry.registerGlobalEntityID(${package}.entity.${entityName}Entity.class, "${entityRegistryName}", EntityRegistry.findGlobalUniqueEntityId()<#if entity.hasSpawnEgg>, ${entity.spawnEggBaseColor.getRGB()?c} & 0xFFFFFF, ${entity.spawnEggDotColor.getRGB()?c} & 0xFFFFFF</#if>);
        EntityRegistry.registerModEntity(${package}.entity.${entityName}Entity.class, "${entityRegistryName}", modEntityId++, mod, ${entity.trackingRange}, 1, true);
        <#if entity.hasCustomProjectile()>
        EntityRegistry.registerModEntity(${package}.entity.${entityName}EntityProjectile.class, "${entityRegistryName}_projectile", modEntityId++, mod, ${entity.trackingRange?c}, 1, true);
        </#if>
        <#if entity.spawnThisMob>
            <#if entity.restrictionBiomes?? && entity.restrictionBiomes?has_content>
        EntityRegistry.addSpawn(${package}.entity.${entityName}Entity.class, ${entity.spawningProbability}, ${entity.minNumberOfMobsPerGroup}, ${entity.maxNumberOfMobsPerGroup}, ${entity.mobSpawningType.getMappedValue()}, new BiomeGenBase[] {
            <#list entity.restrictionBiomes as biome>
            ${biome}<#if biome?has_next>,</#if>
            </#list>
        });
            <#else>
        spawnInAllBiomes(${package}.entity.${entityName}Entity.class, ${entity.spawningProbability}, ${entity.minNumberOfMobsPerGroup}, ${entity.maxNumberOfMobsPerGroup}, ${entity.mobSpawningType.getMappedValue()});
            </#if>
            <#if entity.spawnInDungeons>
        DungeonHooks.addDungeonMob("${entityRegistryName}", Math.max(1, ${entity.spawningProbability}));
            </#if>
        </#if>

        </#list>
        <#list (types.projectiles![]) as projectile>
        <#assign projectileName = projectile.getModElement().getName()>
        EntityRegistry.registerModEntity(${package}.entity.${projectileName}Entity.class, "${projectile.getModElement().getRegistryName()}", modEntityId++, mod, 64, 1, true);
        </#list>
        <#list (types.specialentities![]) as specialentity>
        <#assign specialEntityName = specialentity.getModElement().getName()>
        GameRegistry.registerItem(new ${package}.item.${specialEntityName}Item(), "${specialentity.getModElement().getRegistryName()}");
        EntityRegistry.registerModEntity(${package}.entity.${specialEntityName}Entity.class, "${specialentity.getModElement().getRegistryName()}", modEntityId++, mod, 80, 3, true);
        </#list>

        <#if (types.attributes![])?has_content>
        ${JavaModName}Attributes.init();
        </#if>

        if (FMLCommonHandler.instance().getSide().isClient()) {
            ${JavaModName}EntityRenderers.register();
        }
    }

    /**
     * Finds the mod instance FML constructed for this mod. EntityRegistry needs
     * it to resolve the owning mod container; the @Mod class itself does not
     * expose a static instance in this generator.
     */
    private static Object findModInstance() {
        for (Object candidate : Loader.instance().getModObjectList().values()) {
            if (candidate instanceof ${JavaModName}) {
                return candidate;
            }
        }
        return null;
    }

    /**
     * Registers a mob spawn entry for every generated biome. Passing no biomes
     * to EntityRegistry.addSpawn would register nothing, so the non-null biome
     * array is iterated explicitly.
     */
    private static void spawnInAllBiomes(Class<? extends EntityLiving> entityClass, int weight, int min, int max, EnumCreatureType type) {
        for (BiomeGenBase biome : BiomeGenBase.getBiomeGenArray()) {
            if (biome != null) {
                EntityRegistry.addSpawn(entityClass, weight, min, max, type, biome);
            }
        }
    }

}
<#-- @formatter:on -->
