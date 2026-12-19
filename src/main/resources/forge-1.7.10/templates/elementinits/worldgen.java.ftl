<#-- @formatter:off -->
<#--
  Forge 1.7.10 world generator registration.

  MCreator note: this file is regenerated on each build.

  Structures and features are plain IWorldGenerator implementations. Forge
  1.7.10 orders world generators by the weight passed to
  GameRegistry.registerWorldGenerator: structures run before features so a
  structure is stamped before decoration features touch the same chunk. The
  registration must happen in preInit (after biome and dimension registration
  so biome restricted generators see the final biome table).
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;

public class ${JavaModName}WorldGen {

    public static void register() {
        <#list (types.structures![]) as structure>
        GameRegistry.registerWorldGenerator(new ${package}.worldgen.${structure.getModElement().getName()}StructureGenerator(), 10);
        </#list>
        <#list (types.features![]) as feature>
        <#if feature.hasConfiguredFeature() && !feature.skipPlacement>
        GameRegistry.registerWorldGenerator(new ${package}.worldgen.${feature.getModElement().getName()}FeatureGenerator(), 20);
        </#if>
        </#list>
    }
}
<#-- @formatter:on -->
