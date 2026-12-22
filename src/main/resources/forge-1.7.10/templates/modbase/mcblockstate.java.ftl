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
import java.util.ArrayList;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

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
     * only have four metadata bits. Blocks with custom properties register a
     * compact schema below so each property gets its own bits inside those four
     * bits (booleans take one bit, integers take just enough bits for their
     * range and enums take an index). Blocks without a schema retain the legacy
     * raw-metadata behaviour.
     */

    private static final Map<Class<?>, Schema> SCHEMAS = new HashMap<Class<?>, Schema>();
    private static final ThreadLocal<String> PLACED_FACING = new ThreadLocal<String>();

    /**
     * Placement context for a block whose rotation property does not fit into
     * the four metadata bits next to its other properties. The value is only
     * visible while the placement callbacks (onBlockPlaced/onBlockAdded) run.
     */
    public static void setPlacementFacing(net.minecraftforge.common.util.ForgeDirection direction) {
        if (direction == null) {
            PLACED_FACING.remove();
        } else {
            PLACED_FACING.set(direction.name().toLowerCase(Locale.ENGLISH));
        }
    }

    public static void clearPlacementFacing() {
        PLACED_FACING.remove();
    }

    private static final class Schema {
        final List<Property> properties = new ArrayList<Property>();
    }

    private static final class Property {
        char kind;
        String name;
        int offset;
        int width;
        int minValue;
        String[] values;

        int mask() {
            return (1 << width) - 1;
        }
    }

    private static int bitsFor(int maxValue) {
        int bits = 0;
        while ((maxValue >> bits) > 0) {
            bits++;
        }
        return Math.max(1, bits);
    }

    private static String normalize(String value) {
        if (value == null) {
            return "";
        }
        String text = value.trim();
        int colon = text.lastIndexOf(':');
        if (colon >= 0) {
            text = text.substring(colon + 1);
        }
        text = text.toLowerCase(Locale.ENGLISH);
        while (text.length() > 1) {
            int underscore = text.lastIndexOf('_');
            if (underscore <= 0 || underscore == text.length() - 1) {
                break;
            }
            boolean digits = true;
            for (int i = underscore + 1; i < text.length(); i++) {
                if (Character.digit(text.charAt(i), 10) < 0) {
                    digits = false;
                    break;
                }
            }
            if (!digits) {
                break;
            }
            text = text.substring(0, underscore);
        }
        return text;
    }

    /**
     * Registers the property layout of a generated block class. Definitions are
     * {kind, name, ...}: "B" boolean, "I" integer (min, max) and "E" enum values.
     */
    public static synchronized void registerSchema(Class<?> blockClass, String[]... definitions) {
        if (blockClass == null || definitions == null) {
            return;
        }
        boolean hasFacing = false;
        boolean hasDirectionalType = false;
        for (String[] definition : definitions) {
            if (definition == null || definition.length < 3 || definition[0].charAt(0) != 'E') {
                continue;
            }
            String _name = normalize(definition[1]);
            if ("facing".equals(_name)) {
                hasFacing = true;
            } else if ("type".equals(_name)) {
                boolean floor = false, ceiling = false, wall = false;
                for (int i = 2; i < definition.length; i++) {
                    String _v = normalize(definition[i]);
                    floor |= "floor".equals(_v);
                    ceiling |= "ceiling".equals(_v);
                    wall |= "wall".equals(_v);
                }
                hasDirectionalType = floor && ceiling && wall;
            }
        }
        Schema schema = new Schema();
        int offset = 0;
        for (String[] definition : definitions) {
            if (definition == null || definition.length < 2) {
                continue;
            }
            Property property = new Property();
            property.kind = definition[0].charAt(0);
            property.name = definition[1];
            // Lantern placement types are fully determined by the facing side
            // (up = floor, down = ceiling, any horizontal side = wall).  Do
            // not spend metadata bits on a redundant derived property.
            if (hasFacing && hasDirectionalType && property.kind == 'E' && "type".equals(normalize(property.name))) {
                continue;
            }
            if (property.kind == 'B') {
                property.width = 1;
            } else if (property.kind == 'E') {
                property.values = Arrays.copyOfRange(definition, 2, definition.length);
                property.width = bitsFor(Math.max(0, property.values.length - 1));
            } else if (property.kind == 'I' && definition.length >= 4) {
                property.minValue = Integer.parseInt(definition[2]);
                int maxValue = Integer.parseInt(definition[3]);
                property.width = bitsFor(Math.max(0, maxValue - property.minValue));
            } else {
                continue;
            }
            property.offset = offset;
			// 1.7.10 stores all block metadata in a four-bit nibble.
			if (offset + property.width > 4) {
                continue;
            }
            offset += property.width;
            schema.properties.add(property);
        }
        SCHEMAS.put(blockClass, schema);
    }

    private static Property findProperty(Block block, String name) {
        if (block == null) {
            return null;
        }
        Schema schema = SCHEMAS.get(block.getClass());
        if (schema == null) {
            return null;
        }
        String wanted = normalize(name);
        for (Property property : schema.properties) {
            if (normalize(property.name).equals(wanted)) {
                return property;
            }
        }
        return null;
    }

    public static boolean hasProperty(Block block, String name) {
        return findProperty(block, name) != null;
    }

    private static String findEnumValue(Property property, String value) {
        if (property == null || property.values == null || value == null) {
            return null;
        }
        String wanted = normalize(value);
        for (String candidate : property.values) {
            if (normalize(candidate).equals(wanted)) {
                return candidate;
            }
        }
        return null;
    }

    /**
     * Returns the metadata bits occupied by the named properties of a block.
     * 1.7.10 stores only four metadata bits, so state models may specify a
     * subset of a block's properties; the renderer uses this mask to match
     * those models without being confused by unrelated state bits.
     */
    public static int stateMask(Block block, String... propertyNames) {
        if (block == null || propertyNames == null) {
            return 0;
        }
        int mask = 0;
        for (String name : propertyNames) {
            Property property = findProperty(block, name);
            if (property != null) {
                mask |= property.mask() << property.offset;
            } else if ("type".equals(normalize(name))) {
                Property facing = findProperty(block, "facing");
                if (facing != null) {
                    mask |= facing.mask() << facing.offset;
                }
            }
        }
        return mask;
    }

    public static boolean getBooleanProperty(MCBlockState state, String property) {
        if (state == null) {
            return false;
        }
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'B') {
            return ((state.meta >>> found.offset) & found.mask()) != 0;
        }
        return (state.meta & 1) != 0;
    }

    public static int getIntegerProperty(MCBlockState state, String property) {
        if (state == null) {
            return -1;
        }
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'I') {
            return ((state.meta >>> found.offset) & found.mask()) + found.minValue;
        }
        return state.meta;
    }

    public static String getEnumProperty(MCBlockState state, String property) {
        if (state == null) {
            return "normal";
        }
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'E') {
            int index = (state.meta >>> found.offset) & found.mask();
            return found.values[index < found.values.length ? index : 0];
        }
        String wanted = normalize(property);
        if ("facing".equals(wanted)) {
            String placed = PLACED_FACING.get();
            if (placed != null) {
                return placed;
            }
        } else if ("axis".equals(wanted)) {
            int axisMeta = state.meta & 12;
            return axisMeta == 4 ? "x" : (axisMeta == 8 ? "z" : "y");
        } else if ("type".equals(wanted) && findProperty(state.block, "facing") != null) {
            String facing = getEnumProperty(state, "facing");
            if ("down".equalsIgnoreCase(facing)) {
                return "ceiling";
            }
            if ("up".equalsIgnoreCase(facing)) {
                return "floor";
            }
            return "wall";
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
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'B') {
            int bit = 1 << found.offset;
            int next = value ? (state.meta | bit) : (state.meta & ~bit);
            return new MCBlockState(state.block, next, state.variant);
        }
        int next = value ? (state.meta | 1) : (state.meta & ~1);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withIntegerProperty(MCBlockState state, String property, int value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'I') {
            int minimum = found.minValue;
            int maximum = minimum + found.mask();
            int clamped = value < minimum ? minimum : (value > maximum ? maximum : value);
            int bits = found.mask() << found.offset;
            int next = (state.meta & ~bits) | ((clamped - minimum) << found.offset);
            return new MCBlockState(state.block, next, state.variant);
        }
        int next = value < 0 ? 0 : (value > 15 ? 15 : value);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withEnumProperty(MCBlockState state, String property, String value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        Property found = findProperty(state.block, property);
        if (found != null && found.kind == 'E') {
            String match = findEnumValue(found, value);
            if (match != null) {
                int index = 0;
                for (int i = 0; i < found.values.length; i++) {
                    if (found.values[i].equals(match)) {
                        index = i;
                        break;
                    }
                }
                int bits = found.mask() << found.offset;
                int next = (state.meta & ~bits) | ((index << found.offset) & bits);
                return new MCBlockState(state.block, next, match);
            }
            return new MCBlockState(state.block, state.meta, value);
        }
        if ("type".equals(normalize(property)) && findProperty(state.block, "facing") != null && value != null) {
            String _normalized = normalize(value);
            if ("floor".equals(_normalized)) {
                return withEnumProperty(state, "facing", "up");
            }
            if ("ceiling".equals(_normalized)) {
                return withEnumProperty(state, "facing", "down");
            }
            if ("wall".equals(_normalized)) {
                return withEnumProperty(state, "facing", "north");
            }
        }
        int parsed = metaForEnumValue(value);
        int next = parsed >= 0 ? parsed : state.meta;
        return new MCBlockState(state.block, next, value);
    }

    /**
     * Sets a named property on a raw metadata value. Used by state-aware model
     * registration and by generated procedures.
     */
    public static int setProperty(Block block, int meta, String property, Object value) {
        MCBlockState state = new MCBlockState(block, meta);
        if (value instanceof Boolean) {
            return withBooleanProperty(state, property, ((Boolean) value).booleanValue()).getMeta();
        }
        if (value instanceof Number) {
            return withIntegerProperty(state, property, ((Number) value).intValue()).getMeta();
        }
        if (value instanceof String) {
            return withEnumProperty(state, property, (String) value).getMeta();
        }
        return meta;
    }

    /**
     * Encodes name/value pairs into the metadata layout of the given block.
     * Intended for generated static model tables.
     */
    public static int encodeState(Block block, Object... nameValues) {
        int meta = 0;
        if (nameValues == null) {
            return meta;
        }
        for (int i = 0; i + 1 < nameValues.length; i += 2) {
            if (nameValues[i] == null) {
                continue;
            }
            meta = setProperty(block, meta, String.valueOf(nameValues[i]), nameValues[i + 1]);
        }
        return meta;
    }

    public static net.minecraftforge.common.util.ForgeDirection getDirectionProperty(MCBlockState state) {
        if (state == null || state.block == null) {
            return net.minecraftforge.common.util.ForgeDirection.NORTH;
        }
        Block block = state.block;
        int meta = state.meta;
        Property facingProperty = findProperty(block, "facing");
        if (facingProperty != null) {
            String value = getEnumProperty(state, "facing");
            try {
                return net.minecraftforge.common.util.ForgeDirection.valueOf(value.toUpperCase(Locale.ENGLISH));
            } catch (IllegalArgumentException ignored) {
                return net.minecraftforge.common.util.ForgeDirection.NORTH;
            }
        }
        Property axisProperty = findProperty(block, "axis");
        if (axisProperty != null) {
            String value = getEnumProperty(state, "axis");
            return "x".equals(value) ? net.minecraftforge.common.util.ForgeDirection.EAST
                    : ("z".equals(value) ? net.minecraftforge.common.util.ForgeDirection.SOUTH
                    : net.minecraftforge.common.util.ForgeDirection.UP);
        }
        String placed = PLACED_FACING.get();
        if (placed != null) {
            try {
                return net.minecraftforge.common.util.ForgeDirection.valueOf(placed.toUpperCase(Locale.ENGLISH));
            } catch (IllegalArgumentException ignored) {
                // Fall through to the metadata based defaults.
            }
        }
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
        if (findProperty(block, "facing") != null) {
            String facing = direction.name().toLowerCase(Locale.ENGLISH);
            if (findEnumValue(findProperty(block, "facing"), facing) != null) {
                return withEnumProperty(state, "facing", facing);
            }
            return state;
        }
        if (findProperty(block, "axis") != null) {
            String axis = direction == net.minecraftforge.common.util.ForgeDirection.UP
                    || direction == net.minecraftforge.common.util.ForgeDirection.DOWN ? "y"
                    : (direction == net.minecraftforge.common.util.ForgeDirection.EAST
                    || direction == net.minecraftforge.common.util.ForgeDirection.WEST ? "x" : "z");
            return withEnumProperty(state, "axis", axis);
        }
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
