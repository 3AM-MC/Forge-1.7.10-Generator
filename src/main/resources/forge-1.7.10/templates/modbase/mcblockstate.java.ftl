<#-- @formatter:off -->
<#--
  Small block + metadata value object used as the "blockstate" procedure type.
  Minecraft 1.7.10 has no immutable block state API, so procedures pass the
  block and its metadata together through this holder.
-->
package ${package}.util;

import net.minecraft.block.Block;
import net.minecraft.block.BlockDoor;
import net.minecraft.block.BlockTrapDoor;
import net.minecraft.init.Blocks;
import net.minecraft.item.ItemBlock;
import net.minecraft.item.ItemStack;
import net.minecraftforge.common.util.ForgeDirection;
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
        int maxValue;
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
        return bits;
    }

    /**
     * Registers the property layout of a generated block class. Definitions are
     * {kind, name, ...}: "B" boolean, "I" integer (min, max) and "E" enum values.
     * Every declared property is laid out in declaration order. A property that
     * does not fit into the four metadata bits is reported and left unregistered;
     * its value is never derived from another property.
     */
    public static synchronized void registerSchema(Class<?> blockClass, String[]... definitions) {
        if (blockClass == null || definitions == null) {
            return;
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
            if (property.kind == 'B') {
                property.width = 1;
            } else if (property.kind == 'E') {
                property.values = Arrays.copyOfRange(definition, 2, definition.length);
                if (property.values.length == 0) {
                    continue;
                }
                property.width = bitsFor(Math.max(0, property.values.length - 1));
            } else if (property.kind == 'I' && definition.length >= 4) {
                property.minValue = Integer.parseInt(definition[2]);
                property.maxValue = Integer.parseInt(definition[3]);
                if (property.maxValue < property.minValue) {
                    continue;
                }
                property.width = bitsFor(Math.max(0, property.maxValue - property.minValue));
            } else {
                continue;
            }
            property.offset = offset;
            // 1.7.10 stores all block metadata in a four-bit nibble.
            if (offset + property.width > 4) {
                System.err.println("[MCBlockState] Property '" + property.name + "' of "
                        + blockClass.getSimpleName() + " does not fit into the four block metadata bits"
                        + " next to the properties declared before it; it is not registered.");
                continue;
            }
            offset += property.width;
            schema.properties.add(property);
        }
        SCHEMAS.put(blockClass, schema);
    }

    /**
     * Property names reach the runtime through two MCreator spellings: the
     * schema/state-map spelling (for example "CUSTOM:eaten", "LIT", "AGE_7")
     * and the procedure spelling (for example "eaten", "lit", "age"). They
     * identify the same declared property, so lookups accept both without
     * changing the schema or the metadata layout. Exact names always win;
     * this only aliases names that would otherwise never resolve at all.
     */
    private static String canonicalPropertyName(String name) {
        if (name == null) {
            return "";
        }
        String canonical = name.trim();
        if (canonical.regionMatches(true, 0, "CUSTOM:", 0, 7)) {
            canonical = canonical.substring(7);
        }
        return canonical.toLowerCase(Locale.ENGLISH);
    }

    private static String legacyPropertyName(String name) {
        String canonical = canonicalPropertyName(name);
        int underscore = canonical.lastIndexOf('_');
        if (underscore > 0 && underscore + 1 < canonical.length()) {
            boolean numericSuffix = true;
            for (int i = underscore + 1; i < canonical.length(); i++) {
                if (!Character.isDigit(canonical.charAt(i))) {
                    numericSuffix = false;
                    break;
                }
            }
            if (numericSuffix) {
                return canonical.substring(0, underscore);
            }
        }
        return canonical;
    }

    private static Property findProperty(Block block, String name) {
        if (block == null || name == null) {
            return null;
        }
        Schema schema = SCHEMAS.get(block.getClass());
        if (schema == null) {
            return null;
        }
        Property canonicalMatch = null;
        Property legacyMatch = null;
        String canonical = canonicalPropertyName(name);
        String legacy = legacyPropertyName(name);
        for (Property property : schema.properties) {
            if (property.name.equals(name)) {
                return property;
            }
            if (canonicalMatch == null && canonicalPropertyName(property.name).equals(canonical)) {
                canonicalMatch = property;
            }
            if (legacyMatch == null && legacyPropertyName(property.name).equals(legacy)) {
                legacyMatch = property;
            }
        }
        return canonicalMatch != null ? canonicalMatch : legacyMatch;
    }

    public static boolean hasProperty(Block block, String name) {
        return findProperty(block, name) != null;
    }

    private static String findEnumValue(Property property, String value) {
        if (property == null || property.values == null || value == null) {
            return null;
        }
        for (String candidate : property.values) {
            if (candidate.equals(value)) {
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
            }
        }
        return mask;
    }

    public static boolean getBooleanProperty(MCBlockState state, String property) {
        if (state == null) {
            return false;
        }
        Property found = findProperty(state.block, property);
        if (found != null) {
            if (found.kind != 'B') {
                return false;
            }
            return ((state.meta >>> found.offset) & found.mask()) != 0;
        }
        if (state.block != null && SCHEMAS.get(state.block.getClass()) != null) {
            // Schema-backed blocks expose only the properties they declared.
            return false;
        }
        return (state.meta & 1) != 0;
    }

    public static int getIntegerProperty(MCBlockState state, String property) {
        if (state == null) {
            return -1;
        }
        Property found = findProperty(state.block, property);
        if (found != null) {
            if (found.kind != 'I') {
                return -1;
            }
            int value = ((state.meta >>> found.offset) & found.mask()) + found.minValue;
            // Unused bit patterns of a non power-of-two range are clamped to
            // the declared maximum instead of exposing values the property
            // cannot hold.
            return value > found.maxValue ? found.maxValue : value;
        }
        if (state.block != null && SCHEMAS.get(state.block.getClass()) != null) {
            return -1;
        }
        // Legacy raw-metadata fallback for blocks without a schema.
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
        // Only an explicit enum value (or the holder's own variant) is returned;
        // property names and metadata bits are never interpreted as directions.
        if (state.variant != null) {
            return state.variant;
        }
        return state.meta == 0 ? "normal" : String.valueOf(state.meta);
    }

    public static MCBlockState withBooleanProperty(MCBlockState state, String property, boolean value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        Property found = findProperty(state.block, property);
        if (found != null) {
            if (found.kind != 'B') {
                return state;
            }
            int bit = 1 << found.offset;
            int next = value ? (state.meta | bit) : (state.meta & ~bit);
            return new MCBlockState(state.block, next, state.variant);
        }
        if (state.block != null && SCHEMAS.get(state.block.getClass()) != null) {
            return state;
        }
        // Legacy raw-metadata fallback for blocks without a schema.
        int next = value ? (state.meta | 1) : (state.meta & ~1);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withIntegerProperty(MCBlockState state, String property, int value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        Property found = findProperty(state.block, property);
        if (found != null) {
            if (found.kind != 'I') {
                return state;
            }
            int minimum = found.minValue;
            int maximum = found.maxValue;
            int clamped = value < minimum ? minimum : (value > maximum ? maximum : value);
            int bits = found.mask() << found.offset;
            int next = (state.meta & ~bits) | ((clamped - minimum) << found.offset);
            return new MCBlockState(state.block, next, state.variant);
        }
        if (state.block != null && SCHEMAS.get(state.block.getClass()) != null) {
            return state;
        }
        // Legacy raw-metadata fallback for blocks without a schema.
        int next = value < 0 ? 0 : (value > 15 ? 15 : value);
        return new MCBlockState(state.block, next, state.variant);
    }

    public static MCBlockState withEnumProperty(MCBlockState state, String property, String value) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        Property found = findProperty(state.block, property);
        if (found == null || found.kind != 'E') {
            // Unknown properties and values of an undeclared kind are not guessed.
            return state;
        }
        String match = findEnumValue(found, value);
        if (match == null) {
            return state;
        }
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

    /**
     * Sets a named property on a raw metadata value. Used by state-aware model
     * registration and by generated procedures.
     */
    public static int setProperty(Block block, int meta, String property, Object value) {
        if (value == null) {
            return meta;
        }
        MCBlockState state = new MCBlockState(block, meta);
        Property declared = findProperty(block, property);
        if (declared != null) {
            if (declared.kind == 'B') {
                if (value instanceof Boolean) {
                    return withBooleanProperty(state, property, ((Boolean) value).booleanValue()).getMeta();
                }
                return meta;
            }
            if (declared.kind == 'I') {
                if (value instanceof Number) {
                    return withIntegerProperty(state, property, ((Number) value).intValue()).getMeta();
                }
                return meta;
            }
            if (declared.kind == 'E') {
                return withEnumProperty(state, property, String.valueOf(value)).getMeta();
            }
            return meta;
        }
        if (block != null && SCHEMAS.get(block.getClass()) != null) {
            // An undeclared property of a schema-backed block is left untouched.
            return meta;
        }
        // Legacy raw-metadata fallback for blocks without a schema.
        if (value instanceof Boolean) {
            return withBooleanProperty(state, property, ((Boolean) value).booleanValue()).getMeta();
        }
        if (value instanceof Number) {
            return withIntegerProperty(state, property, ((Number) value).intValue()).getMeta();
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

    public static ForgeDirection getDirectionProperty(MCBlockState state) {
        if (state == null || state.block == null) {
            return ForgeDirection.NORTH;
        }
        Block block = state.block;
        int meta = state.meta;
        // The door and trapdoor metadata contracts are fixed by vanilla.
        if (block instanceof BlockDoor) {
            if ((meta & 8) != 0) {
                // The upper half stores the hinge in bit 0 and carries no facing.
                return ForgeDirection.UNKNOWN;
            }
            switch (meta & 3) {
                case 0: return ForgeDirection.EAST;
                case 1: return ForgeDirection.SOUTH;
                case 2: return ForgeDirection.WEST;
                default: return ForgeDirection.NORTH;
            }
        }
        if (block instanceof BlockTrapDoor) {
            switch (meta & 3) {
                case 0: return ForgeDirection.NORTH;
                case 1: return ForgeDirection.SOUTH;
                case 2: return ForgeDirection.WEST;
                default: return ForgeDirection.EAST;
            }
        }
        Property facingProperty = findProperty(block, "facing");
        if (facingProperty != null) {
            if (facingProperty.kind != 'E') {
                return ForgeDirection.UNKNOWN;
            }
            String value = getEnumProperty(state, "facing");
            try {
                return ForgeDirection.valueOf(value.toUpperCase(Locale.ENGLISH));
            } catch (IllegalArgumentException ignored) {
                return ForgeDirection.UNKNOWN;
            }
        }
        Property axisProperty = findProperty(block, "axis");
        if (axisProperty != null) {
            if (axisProperty.kind != 'E') {
                return ForgeDirection.UNKNOWN;
            }
            String value = getEnumProperty(state, "axis");
            if ("x".equals(value)) {
                return ForgeDirection.EAST;
            }
            if ("z".equals(value)) {
                return ForgeDirection.SOUTH;
            }
            if ("y".equals(value)) {
                return ForgeDirection.UP;
            }
            return ForgeDirection.UNKNOWN;
        }
        String placed = PLACED_FACING.get();
        if (placed != null) {
            try {
                return ForgeDirection.valueOf(placed.toUpperCase(Locale.ENGLISH));
            } catch (IllegalArgumentException ignored) {
                // Fall through to the metadata based contracts below.
            }
        }
        // Vanilla block classes define their own metadata bit layouts.
        if (block instanceof net.minecraft.block.BlockRotatedPillar) {
            int axis = meta & 12;
            if (axis == 4) {
                return ForgeDirection.EAST;
            }
            if (axis == 8) {
                return ForgeDirection.SOUTH;
            }
            return ForgeDirection.UP;
        }
        if (block instanceof net.minecraft.block.BlockStairs) {
            switch (meta & 3) {
                case 0: return ForgeDirection.EAST;
                case 1: return ForgeDirection.WEST;
                case 2: return ForgeDirection.SOUTH;
                default: return ForgeDirection.NORTH;
            }
        }
        if (block instanceof net.minecraft.block.BlockDirectional) {
            switch (meta & 3) {
                case 0: return ForgeDirection.SOUTH;
                case 1: return ForgeDirection.WEST;
                case 2: return ForgeDirection.NORTH;
                default: return ForgeDirection.EAST;
            }
        }
        if (block instanceof net.minecraft.block.BlockPistonBase || block instanceof net.minecraft.block.BlockPistonExtension) {
            switch (meta & 7) {
                case 0: return ForgeDirection.DOWN;
                case 1: return ForgeDirection.UP;
                case 2: return ForgeDirection.NORTH;
                case 3: return ForgeDirection.SOUTH;
                case 4: return ForgeDirection.WEST;
                case 5: return ForgeDirection.EAST;
                default: return ForgeDirection.NORTH;
            }
        }
        if (SCHEMAS.get(block.getClass()) != null) {
            // A schema-backed block without a declared direction property has
            // no generic metadata layout to guess from.
            return ForgeDirection.UNKNOWN;
        }
        // Legacy raw metadata layout of vanilla blocks that have no schema.
        switch (meta) {
            case 2: return ForgeDirection.NORTH;
            case 3: return ForgeDirection.SOUTH;
            case 4: return ForgeDirection.WEST;
            case 5: return ForgeDirection.EAST;
            default: return ForgeDirection.NORTH;
        }
    }

    public static MCBlockState withDirectionProperty(MCBlockState state, ForgeDirection direction) {
        if (state == null) {
            return new MCBlockState(Blocks.air, 0);
        }
        if (direction == null || state.block == null) {
            return state;
        }
        Block block = state.block;
        int meta = state.meta;
        int next = meta;
        // The door and trapdoor metadata contracts are fixed by vanilla. The
        // upper door half only stores hinge and power bits, so it is never written.
        if (block instanceof BlockDoor) {
            if ((meta & 8) != 0) {
                return state;
            }
            switch (direction) {
                case EAST: next = (meta & ~3) | 0; break;
                case SOUTH: next = (meta & ~3) | 1; break;
                case WEST: next = (meta & ~3) | 2; break;
                case NORTH: next = (meta & ~3) | 3; break;
                default: next = meta;
            }
            return new MCBlockState(block, next, state.variant);
        }
        if (block instanceof BlockTrapDoor) {
            // Bit 2 (open) and bit 3 (top half) are unrelated to the direction.
            switch (direction) {
                case NORTH: next = (meta & ~3) | 0; break;
                case SOUTH: next = (meta & ~3) | 1; break;
                case WEST: next = (meta & ~3) | 2; break;
                case EAST: next = (meta & ~3) | 3; break;
                default: next = meta;
            }
            return new MCBlockState(block, next, state.variant);
        }
        Property facingProperty = findProperty(block, "facing");
        if (facingProperty != null) {
            if (facingProperty.kind != 'E') {
                return state;
            }
            String facing = direction.name().toLowerCase(Locale.ENGLISH);
            if (findEnumValue(facingProperty, facing) != null) {
                return withEnumProperty(state, "facing", facing);
            }
            return state;
        }
        Property axisProperty = findProperty(block, "axis");
        if (axisProperty != null) {
            if (axisProperty.kind != 'E') {
                return state;
            }
            String axis;
            if (direction == ForgeDirection.UP || direction == ForgeDirection.DOWN) {
                axis = "y";
            } else if (direction == ForgeDirection.EAST || direction == ForgeDirection.WEST) {
                axis = "x";
            } else if (direction == ForgeDirection.NORTH || direction == ForgeDirection.SOUTH) {
                axis = "z";
            } else {
                return state;
            }
            if (findEnumValue(axisProperty, axis) == null) {
                return state;
            }
            return withEnumProperty(state, "axis", axis);
        }
        if (block instanceof net.minecraft.block.BlockRotatedPillar) {
            if (direction == ForgeDirection.EAST || direction == ForgeDirection.WEST) {
                next = (meta & ~12) | 4;
            } else if (direction == ForgeDirection.NORTH || direction == ForgeDirection.SOUTH) {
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
        } else if (SCHEMAS.get(block.getClass()) != null) {
            // Schema-backed blocks without a declared facing/axis property do
            // not have a generic metadata direction layout.
            return state;
        } else {
            // Legacy raw metadata layout of vanilla blocks that have no schema.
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
