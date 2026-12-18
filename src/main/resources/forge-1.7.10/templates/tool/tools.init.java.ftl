<#-- @formatter:off -->
<#--
  Forge 1.7.10 tool registration.

  Tools are Items and are registered through GameRegistry like the regular
  items in the Items holder. This class is only generated when the workspace
  contains at least one tool element, and its init() must run in preInit after
  the Items holder has been initialised.

  MCreator note: this file is regenerated on each build.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.item.Item;

public class ${JavaModName}Tools {

<#list tools as tool>
    public static final Item ${tool.getModElement().getRegistryNameUpper()} = new ${package}.item.${tool.getModElement().getName()}Item();
</#list>

    public static void init() {
<#list tools as tool>
        GameRegistry.registerItem(${tool.getModElement().getRegistryNameUpper()}, "${tool.getModElement().getRegistryName()}");
</#list>
    }
}
<#-- @formatter:on -->
