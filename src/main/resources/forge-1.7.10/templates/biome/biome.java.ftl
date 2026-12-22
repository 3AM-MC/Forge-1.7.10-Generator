<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#--
  Forge 1.7.10 biome (net.minecraft.world.biome.BiomeGenBase subclass).

  MCreator note: this file is regenerated on each build.

  1.7.10 differences handled here:
  * Biomes live in a fixed 256-slot table (BiomeGenBase.getBiomeGenArray())
    instead of a registry. The numeric id is allocated by the generated
    <Mod>Biomes initializer (first free slot in 40..127, then 168..255) and
    passed to the constructor, which lets BiomeGenBase register the instance.
  * topBlock / fillerBlock are plain Block fields, not block states, so only
    the mapped block is used (block metadata is ignored).
  * Decoration uses BiomeDecorator's integer counts; the modern biome element
    only exposes treesPerChunk, so all other vegetation counts are zeroed like
    the 1.12.2 generator does and treesPerChunk is applied.
  * Root height 0.1 / height variation 0.3 match the 1.12.2 generator defaults;
    modern climate points (continentalness, erosion, weirdness, depth) have no
    1.7.10 counterpart and are only used to derive the BiomeManager weight and
    climate type.
  * Spawn types: monster -> spawnableMonsterList, ambient -> cave list,
    waterCreature / waterAmbient / undergroundWaterCreature -> water list,
    everything else -> creature list.
  * The Forge 1.7.10 generator has no custom entity element yet, so a spawn
    entry that references a CUSTOM: entity falls back to EntityZombie instead
    of emitting a reference to a class that is never generated.
  * Only vanilla tree generators exist in 1.7.10; "Birch trees" uses
    WorldGenForest (birch trees), "Mega spruce trees" uses
    WorldGenTaiga2 as the closest large conifer.
-->
<#function climateRangeWeight point>
    <#if !point??><#return 0></#if>
    <#assign climateLength = point.max - point.min>
    <#if climateLength lt 0><#assign climateLength = -climateLength></#if>
    <#if climateLength gt 4><#assign climateLength = 4></#if>
    <#assign climateWeight = (climateLength / 4 * 100)?round>
    <#if climateWeight lt 0><#assign climateWeight = 0></#if>
    <#if climateWeight gt 100><#assign climateWeight = 100></#if>
    <#return climateWeight>
</#function>
<#function entityClassCode entityName>
    <#if entityName == "EntityBlaze"><#return "net.minecraft.entity.monster.EntityBlaze">
    <#elseif entityName == "EntityCaveSpider"><#return "net.minecraft.entity.monster.EntityCaveSpider">
    <#elseif entityName == "EntityCreeper"><#return "net.minecraft.entity.monster.EntityCreeper">
    <#elseif entityName == "EntityEnderman"><#return "net.minecraft.entity.monster.EntityEnderman">
    <#elseif entityName == "EntityGhast"><#return "net.minecraft.entity.monster.EntityGhast">
    <#elseif entityName == "EntityGiantZombie"><#return "net.minecraft.entity.monster.EntityGiantZombie">
    <#elseif entityName == "EntityIronGolem"><#return "net.minecraft.entity.monster.EntityIronGolem">
    <#elseif entityName == "EntityMagmaCube"><#return "net.minecraft.entity.monster.EntityMagmaCube">
    <#elseif entityName == "EntityPigZombie"><#return "net.minecraft.entity.monster.EntityPigZombie">
    <#elseif entityName == "EntitySilverfish"><#return "net.minecraft.entity.monster.EntitySilverfish">
    <#elseif entityName == "EntitySkeleton"><#return "net.minecraft.entity.monster.EntitySkeleton">
    <#elseif entityName == "EntitySlime"><#return "net.minecraft.entity.monster.EntitySlime">
    <#elseif entityName == "EntitySpider"><#return "net.minecraft.entity.monster.EntitySpider">
    <#elseif entityName == "EntityWitch"><#return "net.minecraft.entity.monster.EntityWitch">
    <#elseif entityName == "EntityZombie"><#return "net.minecraft.entity.monster.EntityZombie">
    <#elseif entityName == "EntitySnowman"><#return "net.minecraft.entity.monster.EntitySnowman">
    <#elseif entityName == "EntityWither"><#return "net.minecraft.entity.boss.EntityWither">
    <#elseif entityName == "EntityEnderDragon" || entityName == "EntityDragon"><#return "net.minecraft.entity.boss.EntityDragon">
    <#elseif entityName == "EntityBat"><#return "net.minecraft.entity.passive.EntityBat">
    <#elseif entityName == "EntityChicken"><#return "net.minecraft.entity.passive.EntityChicken">
    <#elseif entityName == "EntityCow"><#return "net.minecraft.entity.passive.EntityCow">
    <#elseif entityName == "EntityHorse"><#return "net.minecraft.entity.passive.EntityHorse">
    <#elseif entityName == "EntityMooshroom"><#return "net.minecraft.entity.passive.EntityMooshroom">
    <#elseif entityName == "EntityOcelot" || entityName == "EntityOzelot"><#return "net.minecraft.entity.passive.EntityOcelot">
    <#elseif entityName == "EntityPig"><#return "net.minecraft.entity.passive.EntityPig">
    <#elseif entityName == "EntitySheep"><#return "net.minecraft.entity.passive.EntitySheep">
    <#elseif entityName == "EntitySquid"><#return "net.minecraft.entity.passive.EntitySquid">
    <#elseif entityName == "EntityVillager"><#return "net.minecraft.entity.passive.EntityVillager">
    <#elseif entityName == "EntityWolf"><#return "net.minecraft.entity.passive.EntityWolf">
    <#elseif entityName?starts_with("CUSTOM:") || entityName?contains(".EntityCustom")>
        <#-- Custom entities are not generated by the Forge 1.7.10 generator yet; keep the spawn list valid with a vanilla hostile mob. -->
        <#return "net.minecraft.entity.monster.EntityZombie">
    <#else>
        <#-- Non-living or unsupported entity type: fall back to a vanilla hostile mob so the list stays valid. -->
        <#return "net.minecraft.entity.monster.EntityZombie">
    </#if>
</#function>
<#assign groundBlock = (data.groundBlock)!>
<#assign undergroundBlock = (data.undergroundBlock)!>
<#assign spawnBiome = data.spawnBiome!true>
<#assign biomeWeight = climateRangeWeight(data.genTemperature!) + climateRangeWeight(data.genHumidity!) + climateRangeWeight(data.genContinentalness!) + climateRangeWeight(data.genErosion!) + climateRangeWeight(data.genWeirdness!)>
<#if biomeWeight lt 1><#assign biomeWeight = 1></#if>
package ${package}.world.biome;

import ${package}.init.${JavaModName}Biomes;

import java.util.Random;

import net.minecraft.block.Block;
import net.minecraft.init.Blocks;
import net.minecraft.world.biome.BiomeGenBase;
import net.minecraft.world.gen.feature.WorldGenAbstractTree;
import net.minecraft.world.gen.feature.WorldGenBigTree;
import net.minecraft.world.gen.feature.WorldGenForest;
import net.minecraft.world.gen.feature.WorldGenMegaPineTree;
import net.minecraft.world.gen.feature.WorldGenSavannaTree;
import net.minecraft.world.gen.feature.WorldGenTaiga2;
import net.minecraft.world.gen.feature.WorldGenTrees;
import net.minecraftforge.common.BiomeManager;

public class ${name}Biome extends BiomeGenBase {

<#if spawnBiome>
    /**
     * Registers this biome for overworld world generation and weighted spawning.
     * Called after the biome instance has been created by {@link ${JavaModName}Biomes}.
     */
    public static void init() {
        BiomeManager.addSpawnBiome(${JavaModName}Biomes.${REGISTRYNAME});
        BiomeManager.addBiome(BiomeManager.BiomeType.<#if data.temperature lt -0.25>ICY<#elseif data.temperature lte 0.15>COOL<#elseif data.temperature lte 1.0>WARM<#else>DESERT</#if>,
                new BiomeManager.BiomeEntry(${JavaModName}Biomes.${REGISTRYNAME}, ${biomeWeight?c}));
    }
</#if>

    public ${name}Biome(int biomeId) {
        super(biomeId);
        this.biomeName = "${JavaConventions.escapeStringForJava(data.name)}";
        this.topBlock = ${mappedBlockToBlock(groundBlock)};
        this.fillerBlock = ${mappedBlockToBlock(undergroundBlock)};
        this.rootHeight = 0.1F;
        this.heightVariation = 0.3F;
        this.temperature = ${data.temperature?c}F;
        this.rainfall = ${data.rainingPossibility?c}F;
        this.waterColorMultiplier = ${(data.waterColor?has_content?then(data.waterColor.getRGB(), 16777215))?c};

        <#-- Snow falls when it is cold enough and precipitation is enabled; otherwise rain is only disabled when precipitation is zero. -->
        <#if data.rainingPossibility gt 0 && data.temperature lte 0.15>
        this.setEnableSnow();
        <#elseif data.rainingPossibility lte 0>
        this.setDisableRain();
        </#if>

        this.theBiomeDecorator.treesPerChunk = ${data.treesPerChunk!0};
        this.theBiomeDecorator.flowersPerChunk = 0;
        this.theBiomeDecorator.grassPerChunk = 0;
        this.theBiomeDecorator.sandPerChunk = 0;
        this.theBiomeDecorator.sandPerChunk2 = 0;
        this.theBiomeDecorator.clayPerChunk = 0;
        this.theBiomeDecorator.waterlilyPerChunk = 0;
        this.theBiomeDecorator.deadBushPerChunk = 0;
        this.theBiomeDecorator.mushroomsPerChunk = 0;
        this.theBiomeDecorator.reedsPerChunk = 0;
        this.theBiomeDecorator.cactiPerChunk = 0;
        this.theBiomeDecorator.bigMushroomsPerChunk = 0;

        <#if data.spawnStronghold!true>
        BiomeManager.addStrongholdBiome(this);
        </#if>

        <#if (data.villageType!"none") != "none">
        BiomeManager.addVillageBiome(this, true);
        </#if>

        this.spawnableMonsterList.clear();
        this.spawnableCreatureList.clear();
        this.spawnableWaterCreatureList.clear();
        this.spawnableCaveCreatureList.clear();

<#list data.spawnEntries![] as spawnEntry>
    <#assign rawEntity = (spawnEntry.entity)!"" >
    <#if rawEntity?has_content>
        <#if rawEntity?is_string><#assign entName = rawEntity><#else><#assign entName = rawEntity.getUnmappedValue()></#if>
        <#if entName?has_content && entName != "null">
            <#assign entityCode = entityClassCode(entName)>
            <#assign rawType = (spawnEntry.spawnType)!"" >
            <#if rawType?is_string><#assign spawnType = rawType><#else><#assign spawnType = rawType.getUnmappedValue()></#if>
            <#if spawnType == "monster">
        this.spawnableMonsterList.add(new BiomeGenBase.SpawnListEntry(${entityCode}.class, ${spawnEntry.weight?c}, ${spawnEntry.minGroup?c}, ${spawnEntry.maxGroup?c}));
            <#elseif spawnType == "ambient">
        this.spawnableCaveCreatureList.add(new BiomeGenBase.SpawnListEntry(${entityCode}.class, ${spawnEntry.weight?c}, ${spawnEntry.minGroup?c}, ${spawnEntry.maxGroup?c}));
            <#elseif spawnType == "waterCreature" || spawnType == "waterAmbient" || spawnType == "undergroundWaterCreature">
        this.spawnableWaterCreatureList.add(new BiomeGenBase.SpawnListEntry(${entityCode}.class, ${spawnEntry.weight?c}, ${spawnEntry.minGroup?c}, ${spawnEntry.maxGroup?c}));
            <#else>
        this.spawnableCreatureList.add(new BiomeGenBase.SpawnListEntry(${entityCode}.class, ${spawnEntry.weight?c}, ${spawnEntry.minGroup?c}, ${spawnEntry.maxGroup?c}));
            </#if>
        </#if>
    </#if>
</#list>
    }

<#if (data.treesPerChunk!0) gt 0>
    @Override
    public WorldGenAbstractTree func_150567_a(Random rand) {
        <#assign treeType = data.vanillaTreeType!"Default">
        <#if treeType == "Big trees">
        return new WorldGenBigTree(false);
        <#elseif treeType == "Birch trees">
        return new WorldGenForest(false, false);
        <#elseif treeType == "Savanna trees">
        return new WorldGenSavannaTree(false);
        <#elseif treeType == "Mega pine trees">
        return new WorldGenMegaPineTree(false, false);
        <#elseif treeType == "Mega spruce trees">
        return new WorldGenTaiga2(false);
        <#else>
        return new WorldGenTrees(false);
        </#if>
    }
</#if>

<#if data.grassColor?has_content>
    @Override
    public int getBiomeGrassColor(int x, int y, int z) {
        return ${data.grassColor.getRGB()?c};
    }
</#if>

<#if data.foliageColor?has_content>
    @Override
    public int getBiomeFoliageColor(int x, int y, int z) {
        return ${data.foliageColor.getRGB()?c};
    }
</#if>

<#if data.airColor?has_content>
    @Override
    public int getSkyColorByTemp(float currentTemperature) {
        return ${data.airColor.getRGB()?c};
    }
</#if>
}
<#-- @formatter:on -->
