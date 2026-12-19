<#-- @formatter:off -->
<#--
  Forge 1.7.10 portal igniter item for a custom dimension.

  Right-clicking a block creates the generated 2 x 3 portal block directly in
  front of the clicked face. If the preferred orientation is blocked, the
  other orientation is tried. Every use costs one durability point; the item
  has 65 uses like flint and steel.

  The item is registered under the dimension's registry name by the generated
  @JavaModNameDimensions initializer.
-->
<#include "/creativeTabs.ftl">
package ${package}.item;

import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.world.World;
import ${package}.block.${name}PortalBlock;
import ${package}.init.${JavaModName}Dimensions;

public class ${name}Item extends Item {

    public ${name}Item() {
        super();
        setMaxStackSize(1);
        setMaxDamage(64);
        setUnlocalizedName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
    }

    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${(data.igniterRarity!"COMMON")?lower_case};
    }

    @Override
    public boolean onItemUse(ItemStack stack, EntityPlayer player, World world, int x, int y, int z,
            int side, float hitX, float hitY, float hitZ) {
        if (world.isRemote) {
            return false;
        }
        // Empty block next to the clicked face becomes the bottom-left corner
        // of the generated portal.
        int px = x;
        int py = y;
        int pz = z;
        switch (side) {
            case 0:
                py--;
                break;
            case 1:
                py++;
                break;
            case 2:
                pz--;
                break;
            case 3:
                pz++;
                break;
            case 4:
                px--;
                break;
            case 5:
                px++;
                break;
            default:
                break;
        }
        // Clicking a north/south face makes the portal span X; clicking an
        // east/west face makes it span Z. For the top/bottom faces choose the
        // orientation that has free space for the second column.
        boolean preferAlongX;
        if (side == 2 || side == 3) {
            preferAlongX = true;
        } else if (side == 4 || side == 5) {
            preferAlongX = false;
        } else {
            preferAlongX = world.isAirBlock(px + 1, py, pz) && world.isAirBlock(px + 1, py + 1, pz);
        }
        if (!player.canPlayerEdit(px, py, pz, side, stack)) {
            return false;
        }
        ${name}PortalBlock portal = ${JavaModName}Dimensions.${registryname?upper_case}_PORTAL;
        if (!portal.portalSpawn(world, px, py, pz, preferAlongX)
                && !portal.portalSpawn(world, px, py, pz, !preferAlongX)) {
            return false;
        }
        stack.damageItem(1, player);
        return true;
    }
}
<#-- @formatter:on -->
