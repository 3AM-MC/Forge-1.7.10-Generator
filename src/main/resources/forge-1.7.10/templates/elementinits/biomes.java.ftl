<#-- @formatter:off -->
<#--
  Forge 1.7.10 biome registration.

  MCreator note: this file is regenerated on each build.

  1.7.10 stores biomes in a fixed 256-slot table indexed by a numeric id and
  has no biome registry. Each generated biome receives the first free id in
  40..127 (vanilla 1.7.10 uses 0..39 and 128..167) or, if those slots are
  exhausted, the first free id in 168..255. The allocation happens at runtime
  when init() runs, before any world is created, so it never collides with
  vanilla or other mods that registered earlier.
-->
package ${package}.init;

import net.minecraft.world.biome.BiomeGenBase;
<#list biomes as biome>
import ${package}.world.biome.${biome.getModElement().getName()}Biome;
</#list>

public class ${JavaModName}Biomes {

<#list biomes as biome>
    public static BiomeGenBase ${biome.getModElement().getRegistryNameUpper()};
</#list>

    /**
     * Creates and registers all generated biomes. Must run in preInit, before
     * dimensions and before any world is created.
     */
    public static void init() {
<#list biomes as biome>
        ${biome.getModElement().getRegistryNameUpper()} = new ${biome.getModElement().getName()}Biome(nextBiomeId());
</#list>
<#list biomes as biome>
<#if (biome.spawnBiome!true)>
        ${biome.getModElement().getName()}Biome.init();
</#if>
</#list>
    }

    private static int nextBiomeId() {
        BiomeGenBase[] registered = BiomeGenBase.getBiomeGenArray();
        for (int id = 40; id < 128; id++) {
            if (registered[id] == null) {
                return id;
            }
        }
        for (int id = 168; id < 256; id++) {
            if (registered[id] == null) {
                return id;
            }
        }
        throw new IllegalStateException("No free Forge 1.7.10 biome id left in the biome table");
    }

    /**
     * Returns the first generated biome flagged to spawn in the Nether, or null
     * if none is configured. Read by the generated Nether biome Mixin.
     */
    public static BiomeGenBase getNetherBiome() {
<#assign netherBiome = "">
<#list biomes as biome>
    <#if (biome.spawnBiomeNether!false) && (netherBiome?has_content == false)>
        <#assign netherBiome = biome.getModElement().getRegistryNameUpper()>
    </#if>
</#list>
<#if netherBiome?has_content>
        return ${netherBiome};
<#else>
        return null;
</#if>
    }
}
<#-- @formatter:on -->
