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
    private final String variant;

    public MCBlockState(Block block, int meta) {
        this(block, meta, null);
    }

    public MCBlockState(Block block, int meta, String variant) {
        this.block = block;
        this.meta = meta & 15;
        this.variant = variant;
    }

    public Block getBlock() {
        return block;
    }

    public int getMeta() {
        return meta;
    }

    /**
     * Optional string value of an enum-like property (for example "type").
     * Minecraft 1.7.10 has no block state properties, so procedure values keep
     * this value on the holder; vanilla metadata stores only numbers.
     */
    public String getVariant() {
        return variant;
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

    /*
     * Property helpers used by the block state procedure blocks. 1.7.10 blocks
     * only have four metadata bits, so numeric properties map to the metadata
     * value, boolean properties use its lowest bit and orientation uses the
     * metadata layouts of the common vanilla block families.
     */

    public static boolean getBooleanProperty(MCBlockState state, String property) {
        return state != null && (state.meta & 1) != 0;
    }

    public static int getIntegerProperty(MCBlockState state, String property) {
        return state == null ? -1 : state.meta;
    }

    public static String getEnumProperty(MCBlockState state, String property) {
        if (state == null) {
            return "normal";
        }
        if (state.variant != null) {
            return state.variant;
        }
        return state.meta == 0 ? "normal" : String.valueOf(state.meta);
    }

    public static int metaForEnumValue(String value) {
        if (value == null) {
            return -1;
        }
        String text = value.trim().toLowerCase(java.util.Locale.ENGLISH);
        if (text.length() == 0) {
            return -1;
        }
        if (text.equals("normal") || text.equals("none") || text.equals("default") || text.equals("base")
                || text.equals("empty") || text.equals("off") || text.equals("false") || text.equals("inactive")
                || text.equals("bottom") || text.equals("lower") || text.equals("left") || text.equals("single")
                || text.equals("straight") || text.equals("north") || text.equals("south") || text.equals("west")
                || text.equals("east")) {
            return 0;
        }
        if (text.equals("true") || text.equals("on") || text.equals("lit") || text.equals("powered")
                || text.equals("active") || text.equals("top") || text.equals("upper") || text.equals("right")
                || text.equals("inner") || text.equals("outer")) {
            return 1;
        }
        try {
            int parsed = Integer.parseInt(text);
            return parsed < 0 ? 0 : (parsed > 15 ? 15 : parsed);
        } catch (NumberFormatException ignored) {
            return -1;
        }
    }

    public static MCBlockState withBooleanProperty(MCBlockState state, String property, boolean value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        int next = value ? (state.meta | 1) : (state.meta & ~1);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withIntegerProperty(MCBlockState state, String property, int value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        int next = value < 0 ? 0 : (value > 15 ? 15 : value);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withEnumProperty(MCBlockState state, String property, String value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        int parsed = metaForEnumValue(value);
        int next = parsed >= 0 ? parsed : state.meta;
        return new MCBlockState(state.block, next, value);
    }

    public static net.minecraftforge.common.util.ForgeDirection getDirectionProperty(MCBlockState state) {
        if (state == null || state.block == null) {
            return net.minecraftforge.common.util.ForgeDirection.NORTH;
        }
        Block block = state.block;
        int meta = state.meta;
        if (block instanceof net.minecraft.block.BlockRotatedPillar) {
            int axis = meta & 12;
            if (axis == 4) {
                return net.minecraftforge.common.util.ForgeDirection.EAST;
            }
            if (axis == 8) {
                return net.minecraftforge.common.util.ForgeDirection.SOUTH;
            }
            return net.minecraftforge.common.util.ForgeDirection.UP;
        }
        if (block instanceof net.minecraft.block.BlockStairs) {
            switch (meta & 3) {
                case 0: return net.minecraftforge.common.util.ForgeDirection.EAST;
                case 1: return net.minecraftforge.common.util.ForgeDirection.WEST;
                case 2: return net.minecraftforge.common.util.ForgeDirection.SOUTH;
                default: return net.minecraftforge.common.util.ForgeDirection.NORTH;
            }
        }
        if (block instanceof net.minecraft.block.BlockDirectional) {
            switch (meta & 3) {
                case 0: return net.minecraftforge.common.util.ForgeDirection.SOUTH;
                case 1: return net.minecraftforge.common.util.ForgeDirection.WEST;
                case 2: return net.minecraftforge.common.util.ForgeDirection.NORTH;
                default: return net.minecraftforge.common.util.ForgeDirection.EAST;
            }
        }
        if (block instanceof net.minecraft.block.BlockPistonBase || block instanceof net.minecraft.block.BlockPistonExtension) {
            switch (meta & 7) {
                case 0: return net.minecraftforge.common.util.ForgeDirection.DOWN;
                case 1: return net.minecraftforge.common.util.ForgeDirection.UP;
                case 2: return net.minecraftforge.common.util.ForgeDirection.NORTH;
                case 3: return net.minecraftforge.common.util.ForgeDirection.SOUTH;
                case 4: return net.minecraftforge.common.util.ForgeDirection.WEST;
                case 5: return net.minecraftforge.common.util.ForgeDirection.EAST;
                default: return net.minecraftforge.common.util.ForgeDirection.NORTH;
            }
        }
        switch (meta) {
            case 2: return net.minecraftforge.common.util.ForgeDirection.NORTH;
            case 3: return net.minecraftforge.common.util.ForgeDirection.SOUTH;
            case 4: return net.minecraftforge.common.util.ForgeDirection.WEST;
            case 5: return net.minecraftforge.common.util.ForgeDirection.EAST;
            default: return net.minecraftforge.common.util.ForgeDirection.NORTH;
        }
    }

    public static MCBlockState withDirectionProperty(MCBlockState state, net.minecraftforge.common.util.ForgeDirection direction) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        if (direction == null) {
            return state;
        }
        Block block = state.block;
        int meta = state.meta;
        int next = meta;
        if (block instanceof net.minecraft.block.BlockRotatedPillar) {
            if (direction == net.minecraftforge.common.util.ForgeDirection.EAST || direction == net.minecraftforge.common.util.ForgeDirection.WEST) {
                next = (meta & ~12) | 4;
            } else if (direction == net.minecraftforge.common.util.ForgeDirection.NORTH || direction == net.minecraftforge.common.util.ForgeDirection.SOUTH) {
                next = (meta & ~12) | 8;
            } else {
                next = meta & ~12;
            }
        } else if (block instanceof net.minecraft.block.BlockStairs) {
            int facing = 0;
            switch (direction) {
                case EAST: facing = 0; break;
                case WEST: facing = 1; break;
                case SOUTH: facing = 2; break;
                case NORTH: facing = 3; break;
                default: facing = meta & 3;
            }
            next = (meta & ~3) | facing;
        } else if (block instanceof net.minecraft.block.BlockDirectional) {
            int facing = 0;
            switch (direction) {
                case SOUTH: facing = 0; break;
                case WEST: facing = 1; break;
                case NORTH: facing = 2; break;
                case EAST: facing = 3; break;
                default: facing = meta & 3;
            }
            next = (meta & ~3) | facing;
        } else if (block instanceof net.minecraft.block.BlockPistonBase || block instanceof net.minecraft.block.BlockPistonExtension) {
            int facing = 0;
            switch (direction) {
                case DOWN: facing = 0; break;
                case UP: facing = 1; break;
                case NORTH: facing = 2; break;
                case SOUTH: facing = 3; break;
                case WEST: facing = 4; break;
                case EAST: facing = 5; break;
                default: facing = meta & 7;
            }
            next = (meta & ~7) | facing;
        } else {
            switch (direction) {
                case NORTH: next = 2; break;
                case SOUTH: next = 3; break;
                case WEST: next = 4; break;
                case EAST: next = 5; break;
                default: next = meta;
            }
        }
        return new MCBlockState(block, next, state.variant);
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
        return block == state.block && meta == state.meta
                && (variant == null ? state.variant == null : variant.equals(state.variant));
    }

    @Override
    public int hashCode() {
        int result = (block == null ? 0 : Block.getIdFromBlock(block)) * 31 + meta;
        return result * 31 + (variant == null ? 0 : variant.hashCode());
    }
}
<#-- @formatter:on -->
