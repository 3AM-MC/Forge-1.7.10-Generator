<#-- @formatter:off -->
<#--
  Forge 1.7.10 block registration.

  Registration is done once in preInit. No item form is generated separately:
  GameRegistry.registerBlock creates the ItemBlock and registers its renderer.
  Blocks with an inventory also register their tile entity class here.
-->
package ${package}.init;

import cpw.mods.fml.common.registry.GameRegistry;
import net.minecraft.block.Block;

public class ${JavaModName}Blocks {

    public static int CUSTOM_MODEL_RENDER_ID = 0;

<#list types.blocks as block>
    public static final Block ${block.getModElement().getRegistryNameUpper()} = new ${package}.block.${block.getModElement().getName()}Block();
</#list>

    public static void init() {
<#list types.blocks as block>
<#if (block.blockBase!"") == "Door">
        GameRegistry.registerBlock(${block.getModElement().getRegistryNameUpper()}, ${package}.item.DoorItemBlock.class, "${block.getModElement().getRegistryName()}");
<#else>
        GameRegistry.registerBlock(${block.getModElement().getRegistryNameUpper()}, "${block.getModElement().getRegistryName()}");
</#if>
</#list>
<#list types.blocks as block>
<#if block.hasInventory>
        GameRegistry.registerTileEntity(${package}.block.entity.${block.getModElement().getName()}BlockEntity.class, ${package}.${JavaModName}.MODID + ":${block.getModElement().getRegistryName()}");
</#if>
</#list>
    }
}
<#-- @formatter:on -->
