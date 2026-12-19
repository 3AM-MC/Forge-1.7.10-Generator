<#-- @formatter:off -->
<#--
  Forge 1.7.10 base mod class.

  This file is regenerated on each build. Every initializer is guarded by the
  element types it serves, so workspaces that do not use a type stay unchanged.
-->
package ${package};

import cpw.mods.fml.common.Mod;
import cpw.mods.fml.common.event.FMLPreInitializationEvent;

@Mod(modid = "${modid}", name = "${JavaConventions.escapeStringForJava(settings.getModName())}", version = "${JavaConventions.escapeStringForJava(settings.getVersion())}")
public class ${JavaModName} {

    public static final String MODID = "${modid}";
    public static final String NAME = "${JavaConventions.escapeStringForJava(settings.getModName())}";
    public static final String VERSION = "${JavaConventions.escapeStringForJava(settings.getVersion())}";

    @Mod.EventHandler
    public void preInit(FMLPreInitializationEvent event) {
        <#if (types.tabs![])?has_content>
        ${package}.init.${JavaModName}Tabs.load();
        </#if>
        <#if (types.fluids![])?has_content>
        ${package}.init.${JavaModName}Fluids.init();
        </#if>
        <#if (types.items![])?has_content>
        ${package}.init.${JavaModName}Items.init();
        </#if>
        <#if (types.blocks![])?has_content>
        ${package}.init.${JavaModName}Blocks.init();
        </#if>
        <#if (types.plants![])?has_content>
        ${package}.init.${JavaModName}Plants.init();
        </#if>
        <#if (types.tools![])?has_content>
        ${package}.init.${JavaModName}Tools.init();
        </#if>
        <#if (types.armors![])?has_content>
        ${package}.init.${JavaModName}Armors.init();
        </#if>
        <#if (types.enchantments![])?has_content>
        ${package}.init.${JavaModName}Enchantments.init();
        </#if>
        <#if (types.potioneffects![])?has_content>
        ${package}.init.${JavaModName}PotionEffects.init();
        </#if>
        <#if (types.recipes![])?has_content>
        ${package}.init.${JavaModName}Recipes.init();
        </#if>
        <#if (types.procedures![])?has_content>
        ${package}.init.${JavaModName}Procedures.register();
        </#if>
    }
}
<#-- @formatter:on -->
