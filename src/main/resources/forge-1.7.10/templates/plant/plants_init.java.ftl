<#-- @formatter:off -->
<#--
  Forge 1.7.10 plant registration.

  Plants use their own initializer because the shared block initializer only
  handles plain blocks. Every plant block is registered together with its
  PlantItem item form; both are created in preInit, after creative tabs and
  plain blocks have been loaded and before crafting recipes are registered.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.block.Block;

public class ${JavaModName}Plants {

<#list types.plants as plant>
    public static final Block ${plant.getModElement().getRegistryNameUpper()} = new ${package}.block.${plant.getModElement().getName()}Block();
</#list>

    public static void init() {
<#list types.plants as plant>
        GameRegistry.registerBlock(${plant.getModElement().getRegistryNameUpper()}, ${package}.block.${plant.getModElement().getName()}Block.PlantItem.class, "${plant.getModElement().getRegistryName()}");
</#list>
    }
}
<#-- @formatter:on -->
