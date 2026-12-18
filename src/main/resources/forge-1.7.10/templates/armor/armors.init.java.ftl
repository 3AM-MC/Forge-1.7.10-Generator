<#-- @formatter:off -->
<#--
  Forge 1.7.10 armor registration.

  Each enabled armor piece is an independent ItemArmor instance (helmet,
  chestplate, leggings, boots) and is registered through GameRegistry with the
  "<registryname>_<piece>" name, matching the unlocalized names and the
  localization keys emitted for the armor element. This class is only generated
  when the workspace contains at least one armor element, and its init() must
  run in preInit after the Items and Tools holders have been initialised (armor
  repair items may point at tools).

  MCreator note: this file is regenerated on each build.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.item.Item;

public class ${JavaModName}Armors {

<#list (armors![]) as armor>
<#if (armor.enableHelmet!false)>
    public static final Item ${armor.getModElement().getRegistryNameUpper()}_HELMET = new ${package}.item.${armor.getModElement().getName()}Item.Helmet();
</#if>
<#if (armor.enableBody!false)>
    public static final Item ${armor.getModElement().getRegistryNameUpper()}_CHESTPLATE = new ${package}.item.${armor.getModElement().getName()}Item.Chestplate();
</#if>
<#if (armor.enableLeggings!false)>
    public static final Item ${armor.getModElement().getRegistryNameUpper()}_LEGGINGS = new ${package}.item.${armor.getModElement().getName()}Item.Leggings();
</#if>
<#if (armor.enableBoots!false)>
    public static final Item ${armor.getModElement().getRegistryNameUpper()}_BOOTS = new ${package}.item.${armor.getModElement().getName()}Item.Boots();
</#if>
</#list>

    public static void init() {
<#list (armors![]) as armor>
<#if (armor.enableHelmet!false)>
        GameRegistry.registerItem(${armor.getModElement().getRegistryNameUpper()}_HELMET, "${armor.getModElement().getRegistryName()}_helmet");
</#if>
<#if (armor.enableBody!false)>
        GameRegistry.registerItem(${armor.getModElement().getRegistryNameUpper()}_CHESTPLATE, "${armor.getModElement().getRegistryName()}_chestplate");
</#if>
<#if (armor.enableLeggings!false)>
        GameRegistry.registerItem(${armor.getModElement().getRegistryNameUpper()}_LEGGINGS, "${armor.getModElement().getRegistryName()}_leggings");
</#if>
<#if (armor.enableBoots!false)>
        GameRegistry.registerItem(${armor.getModElement().getRegistryNameUpper()}_BOOTS, "${armor.getModElement().getRegistryName()}_boots");
</#if>
</#list>
    }
}
<#-- @formatter:on -->
