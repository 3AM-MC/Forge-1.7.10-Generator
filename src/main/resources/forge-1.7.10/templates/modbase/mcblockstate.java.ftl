<#-- @formatter:off -->
<#--
  Small block + metadata value object used as the "blockstate" procedure type.
  Minecraft 1.7.10 has no immutable block state API, so procedures pass the
  block and its metadata together through this holder.
-->
package ${package}.util;

import net.minecraft.block.Block;
import net.minecraft.init.Blocks;
import net.minecraft.item.ItemBlock;
import net.minecraft.item.ItemStack;

public final class MCBlockState {

    private final Block block;
    private final int meta;

    public MCBlockState(Block block, int meta) {
        this.block = block;
        this.meta = meta;
    }

    public Block getBlock() {
        return block;
    }

    public int getMeta() {
        return meta;
    }

    /**
     * Builds a block metadata pair from an item stack. Only item blocks carry
     * block metadata; every other stack resolves to air.
     */
    public static MCBlockState fromItemStack(ItemStack stack) {
        if (stack != null && stack.getItem() instanceof ItemBlock) {
            ItemBlock itemBlock = (ItemBlock) stack.getItem();
            return new MCBlockState(itemBlock.field_150939_a, stack.getItemDamage());
        }
        return new MCBlockState(Blocks.air, 0);
    }

    @Override
    public boolean equals(Object other) {
        if (this == other) {
            return true;
        }
        if (!(other instanceof MCBlockState)) {
            return false;
        }
        MCBlockState state = (MCBlockState) other;
        return block == state.block && meta == state.meta;
    }

    @Override
    public int hashCode() {
        return (block == null ? 0 : Block.getIdFromBlock(block)) * 31 + meta;
    }
}
<#-- @formatter:on -->
