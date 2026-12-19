<#-- @formatter:off -->
<#--
  Forge 1.7.10 Mixin configuration (SpongePowered Mixin 0.7.11).

  MCreator note: this file is regenerated on each build.

  The configuration lives in the mod resources next to mcmod.info, is named
  after the mod id and is referenced from the jar manifest (MixinConfigs) and
  from the development run arguments (-Dmixin.configs=...). The refmap is
  written by the Mixin annotation processor during the Gradle build.

  Every generated Mixin class must be listed in "mixins" (common, loaded on
  client and server) or in "client" / "server" only. Keep the list empty when
  the mod has no Mixin: an empty configuration is still valid and the
  infrastructure stays available for future generator features.

  Current generated mixins:
  * <Mod>NetherBiomeMixin - only generated for mods that define at least one
    biome. It lets a biome flagged "Can spawn in nether" replace the vanilla
    Nether biome in World#getBiomeGenForCoords (see netherbiome_mixin.java.ftl).
-->
{
  "required": true,
  "minVersion": "0.7.11",
  "package": "${package}.mixin",
  "compatibilityLevel": "JAVA_8",
  "refmap": "mixins.${modid}.refmap.json",
  "mixins": [
    <#if (types.biomes![])?has_content>"${JavaModName}NetherBiomeMixin"</#if>
  ],
  "client": [],
  "server": []
}
<#-- @formatter:on -->
