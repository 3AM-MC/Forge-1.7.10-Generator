<#-- @formatter:off -->
<#include "/creativeTabs.ftl">
<#--
  Forge 1.7.10 item for a special entity (boat).

  Right-clicking places the boat on the block the player is looking at,
  mirroring the vanilla 1.7.10 ItemBoat logic with the 1.7.10 item API:
  getMovingObjectPositionFromPlayer + block replaceability + ForgeDirection
  offset + canPlayerEdit + spawnEntityInWorld. The item uses the element's
  item texture (textures/items/<registryname>.png) under the mod namespace.
-->
package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.util.MovingObjectPosition;
import net.minecraft.world.World;
import net.minecraftforge.common.util.ForgeDirection;

public class ${name}Item extends Item {

    public ${name}Item() {
        this.setMaxStackSize(1);
        this.setUnlocalizedName("${modid}.${registryname}");
        this.setTextureName("${modid}:${registryname}");
        this.setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
    }

    <#assign rarity = ((data.rarity!"COMMON")?lower_case)>
    <#if rarity != "common">
    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${rarity};
    }
    </#if>

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubItems(Item item, CreativeTabs tab, List subItems) {
        <#list ((data.creativeTabs)![]) as creativeTab>
        if (tab == ${creativeTabValue([creativeTab])}) {
            subItems.add(new ItemStack(item));
        }
        </#list>
    }
    </#if>

    @Override
    public ItemStack onItemRightClick(ItemStack stack, World world, EntityPlayer player) {
        MovingObjectPosition rayTrace = this.getMovingObjectPositionFromPlayer(world, player, true);
        if (rayTrace == null || rayTrace.typeOfHit != MovingObjectPosition.MovingObjectType.BLOCK) {
            return stack;
        }

        int x = rayTrace.blockX;
        int y = rayTrace.blockY;
        int z = rayTrace.blockZ;
        Block block = world.getBlock(x, y, z);
        if (!block.isReplaceable(world, x, y, z)) {
            ForgeDirection direction = ForgeDirection.getOrientation(rayTrace.sideHit);
            x += direction.offsetX;
            y += direction.offsetY;
            z += direction.offsetZ;
        }

        if (!player.canPlayerEdit(x, y, z, rayTrace.sideHit, stack)) {
            return stack;
        }

        if (!world.isRemote) {
            ${package}.entity.${name}Entity entity = new ${package}.entity.${name}Entity(world, x + 0.5D, y + 0.5D, z + 0.5D);
            entity.rotationYaw = player.rotationYaw;
            world.spawnEntityInWorld(entity);
        }

        --stack.stackSize;
        return stack;
    }

}
<#-- @formatter:on -->
