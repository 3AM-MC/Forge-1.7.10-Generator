<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#--
  Forge 1.7.10 projectile renderer.

  Custom projectile entities are EntityThrowable subclasses, not arrow
  entities, so the vanilla arrow renderer does not fit. Projectiles are drawn
  as the element's item sprite with RenderSnowball (the 1.7.10 counterpart of
  the 1.12.2 snowball fallback); an empty projectile item falls back to the
  snowball icon. Custom Blockbench/JSON projectile models are not available in
  1.7.10 and entityModel is excluded from the element fields.
-->
package ${package}.client.renderer;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.renderer.entity.RenderSnowball;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;

@SideOnly(Side.CLIENT)
public class ${name}Renderer extends RenderSnowball {

    public ${name}Renderer() {
        super(<#if data.projectileItem.isEmpty()>Items.snowball<#else>${mappedMCItemToItem(data.projectileItem)}</#if>);
    }

}
<#-- @formatter:on -->
