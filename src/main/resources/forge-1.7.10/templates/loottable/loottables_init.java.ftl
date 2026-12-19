<#-- @formatter:off -->
<#include "/mcitems.ftl">
<#--
  Forge 1.7.10 loot tables.

  Forge 1.7.10 has no JSON loot tables and no loot table registry, so every
  MCreator Loot Table element is compiled into WeightedRandomChestContent
  entries by this generated initializer (load() is called once from preInit).

  * A table of type "Chest", a table with a "loot table to modify" target, or
    a table whose name starts with "chests/" is added to Forge's
    ChestGenHooks: each entry becomes one WeightedRandomChestContent (item,
    stack size range, weight). 1.12.2 chest
    table names (chests/simple_dungeon, minecraft:chests/desert_pyramid, ...)
    are mapped to the matching 1.7.10 ChestGenHooks category. Names that have
    no 1.7.10 vanilla category are registered under their own category name.
  * Every table is also exposed through the static API below so generated
    entities, structures and other code can roll its entries and honour the
    per-pool roll counts of the MCreator element.

  Limitations of the 1.7.10 chest integration (documented, not accidental):
  - ChestGenHooks draws from one flat weighted list, so pools and their roll
    counts are flattened for vanilla chests. Use the API (getPoolContents /
    getRollRange or Table.roll) when per-pool rolls matter.
  - "empty" entries and entries with weight 0 are skipped: a 1.7.10 chest
    content list cannot hold an empty pick and a zero total weight would make
    WeightedRandom fail.
  - count ranges are clamped to at least 1 so a pick never yields a size 0
    stack. Bonus rolls, enchantment levels, silk touch, fortune and explosion
    decay do not exist for 1.7.10 chest contents.
-->
<#function normalizeLootKey target>
    <#assign key = target?trim?lower_case>
    <#assign colon = key?index_of(":")>
    <#if colon gte 0>
        <#assign key = key?substring(colon + 1)>
    </#if>
    <#if key?starts_with("chests/")>
        <#assign key = key?substring(7)>
    </#if>
    <#assign key = key?replace("-", "_")?replace(" ", "_")?replace(":", "_")?replace("/", "_")>
    <#return key>
</#function>

<#--
  True when an entry holds no item that can be put into a chest: a missing
  item, an air item (mapped or written as a raw expression) or a custom item
  whose mod element cannot be resolved. 1.7.10 chest content lists cannot hold
  an empty pick, so such entries are skipped.
-->
<#function lootEntryIsEmpty item>
    <#if !item??>
        <#return true>
    </#if>
    <#if item?is_string>
        <#assign raw = item?trim>
        <#if raw == "" || raw == "air" || raw == "minecraft:air" || raw == "Blocks.air" || raw == "Items.air">
            <#return true>
        </#if>
    </#if>
    <#return mappedMCItemToRegistryName(item) == "minecraft:air">
</#function>

<#function lootChestCategory target>
    <#assign key = normalizeLootKey(target)>
    <#if key == "simple_dungeon" || key == "dungeon" || key == "dungeon_chest" || key == "dungeonchest">
        <#return "ChestGenHooks.DUNGEON_CHEST">
    <#elseif key == "abandoned_mineshaft" || key == "mineshaft" || key == "mineshaft_corridor" || key == "mineshaftcorridor">
        <#return "ChestGenHooks.MINESHAFT_CORRIDOR">
    <#elseif key == "desert_pyramid" || key == "pyramid_desert" || key == "pyramiddesertchest" || key == "pyramiddesertychest">
        <#return "ChestGenHooks.PYRAMID_DESERT_CHEST">
    <#elseif key == "jungle_temple" || key == "jungle_pyramid" || key == "pyramid_jungle" || key == "pyramidjunglechest">
        <#return "ChestGenHooks.PYRAMID_JUNGLE_CHEST">
    <#elseif key == "jungle_temple_dispenser" || key == "jungle_pyramid_dispenser" || key == "pyramidjungledispenser">
        <#return "ChestGenHooks.PYRAMID_JUNGLE_DISPENSER">
    <#elseif key == "stronghold_corridor" || key == "strongholdcorridor">
        <#return "ChestGenHooks.STRONGHOLD_CORRIDOR">
    <#elseif key == "stronghold_library" || key == "strongholdlibrary">
        <#return "ChestGenHooks.STRONGHOLD_LIBRARY">
    <#elseif key == "stronghold_crossing" || key == "stronghold_room_crossing" || key == "strongholdcrossing">
        <#return "ChestGenHooks.STRONGHOLD_CROSSING">
    <#elseif key == "village_blacksmith" || key == "blacksmith" || key == "villageblacksmith">
        <#return "ChestGenHooks.VILLAGE_BLACKSMITH">
    <#elseif key == "spawn_bonus_chest" || key == "bonus_chest" || key == "bonuschest">
        <#return "ChestGenHooks.BONUS_CHEST">
    <#else>
        <#return "\"" + JavaConventions.escapeStringForJava(target?trim) + "\"">
    </#if>
</#function>
package ${package}.init;

import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Random;

import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraft.util.WeightedRandom;
import net.minecraft.util.WeightedRandomChestContent;
import net.minecraftforge.common.ChestGenHooks;

/**
 * Loot tables generated from the workspace's Loot Table elements.
 *
 * <p>Forge 1.7.10 has no JSON loot tables. Entries are compiled into
 * {@link WeightedRandomChestContent} instances and loaded once from preInit.
 * Chest tables (type "Chest", a "loot table to modify" target, or a name
 * starting with "chests/") are added to {@link ChestGenHooks}; every table can
 * be queried through the static methods below from entities, structures or other
 * generated code.</p>
 *
 * <p>Static API (names accept the full resource location
 * "modid:chests/name", the path "chests/name" or the short name "name"):</p>
 * <ul>
 * <li>{@link #getTable(String)} - the table descriptor, or null</li>
 * <li>{@link #getContents(String)} - every entry of the table, flattened</li>
 * <li>{@link #getPoolContents(String, int)} - entries of one pool</li>
 * <li>{@link #getRollRange(String, int)} - {minRolls, maxRolls} of one pool</li>
 * <li>{@link #getTables()} - every registered table</li>
 * <li>{@link Table#roll(Random)} - weighted picks for all pools, honouring rolls</li>
 * <li>{@link Table#rollStacks(Random)} - the ItemStacks those picks generate</li>
 * </ul>
 */
public class ${JavaModName}LootTables {

    private static final WeightedRandomChestContent[] NO_ENTRIES = new WeightedRandomChestContent[0];
    private static final Map<String, Table> TABLES = new HashMap<String, Table>();
    private static final List<Table> TABLE_LIST = new ArrayList<Table>();
    private static boolean loaded = false;

    private ${JavaModName}LootTables() {
    }

    public static void load() {
        if (loaded)
            return;
        loaded = true;

        Table table;
        WeightedRandomChestContent[][] pools;
        WeightedRandomChestContent[] entries;
        int[] minRolls;
        int[] maxRolls;

<#list (types.loottables![]) as loottable>
        // ${loottable.getName()} (${loottable.getResourceLocation()}), type "${(loottable.type!"Generic")}"
<#assign tableType = (loottable.type!"")>
<#assign tableName = (loottable.getName()!"")?trim?lower_case>
<#assign nameIsChest = tableName?starts_with("chests/") || tableName?starts_with("chest/")>
<#assign hasTarget = false>
<#if loottable.hasLootModifier() || tableType == "Chest" || nameIsChest>
    <#assign hasTarget = true>
    <#if loottable.hasLootModifier()>
        <#assign chestTarget = (loottable.lootTableToModify!"")?trim>
    <#else>
        <#assign chestTarget = loottable.getResourceLocation()>
    </#if>
    <#assign categoryExpression = lootChestCategory(chestTarget)>
    <#if !categoryExpression?starts_with("ChestGenHooks.")>
        // "${chestTarget?trim}" is not a 1.7.10 vanilla chest category; it is registered under this custom category name.
    </#if>
</#if>
        pools = new WeightedRandomChestContent[][] {
<#list (loottable.pools![]) as pool>
            new WeightedRandomChestContent[] {
<#list (pool.entries![]) as entry>
<#if entry.item?? && (entry.weight!1) gt 0 && !lootEntryIsEmpty(entry.item)>
<#assign minCount = (entry.minCount!1)>
<#assign maxCount = (entry.maxCount!1)>
<#if minCount lt 1><#assign minCount = 1></#if>
<#if maxCount lt minCount><#assign maxCount = minCount></#if>
                new WeightedRandomChestContent(${mappedMCItemToItemStackCode(entry.item)}, ${minCount?c}, ${maxCount?c}, ${(entry.weight!1)?c}),
</#if>
</#list>
            }<#if pool_has_next>,</#if>
</#list>
        };
        minRolls = new int[] { <#list (loottable.pools![]) as pool>${(pool.minrolls!1)?c}<#if pool_has_next>, </#if></#list> };
        maxRolls = new int[] { <#list (loottable.pools![]) as pool>${(pool.maxrolls!1)?c}<#if pool_has_next>, </#if></#list> };
<#if hasTarget>
        table = register("${JavaConventions.escapeStringForJava((loottable.getResourceLocation())!"")}", ${categoryExpression}, pools, minRolls, maxRolls);
        entries = table.getAllContents();
        for (int e = 0; e < entries.length; e++)
            ChestGenHooks.addItem(table.getCategory(), entries[e]);
<#else>
        table = register("${JavaConventions.escapeStringForJava((loottable.getResourceLocation())!"")}", null, pools, minRolls, maxRolls);
</#if>

</#list>
    }

    private static Table register(String resourceLocation, String category, WeightedRandomChestContent[][] pools,
            int[] minRolls, int[] maxRolls) {
        Table table = new Table(resourceLocation, category, pools, minRolls, maxRolls);
        TABLE_LIST.add(table);

        String key = resourceLocation.toLowerCase(Locale.ENGLISH);
        TABLES.put(key, table);

        String path = key;
        int colon = path.indexOf(':');
        if (colon >= 0)
            path = path.substring(colon + 1);
        TABLES.put(path, table);

        String shortName = path.startsWith("chests/") ? path.substring("chests/".length()) : path;
        int slash = shortName.lastIndexOf('/');
        if (slash >= 0)
            shortName = shortName.substring(slash + 1);
        TABLES.put(shortName, table);
        return table;
    }

    /** Returns the table registered under the given name, or null when there is none. */
    public static Table getTable(String name) {
        if (name == null)
            return null;
        return TABLES.get(name.trim().toLowerCase(Locale.ENGLISH));
    }

    /** Returns every entry of the table flattened into one array (empty when the table is unknown). */
    public static WeightedRandomChestContent[] getContents(String name) {
        Table table = getTable(name);
        return table == null ? NO_ENTRIES : table.getAllContents();
    }

    /** Returns the entries of a single pool (empty when the table or pool is unknown). */
    public static WeightedRandomChestContent[] getPoolContents(String name, int pool) {
        Table table = getTable(name);
        return table == null ? NO_ENTRIES : table.getPool(pool);
    }

    /** Returns {minRolls, maxRolls} of a single pool ({0, 0} when the table or pool is unknown). */
    public static int[] getRollRange(String name, int pool) {
        Table table = getTable(name);
        return table == null ? new int[] { 0, 0 } : new int[] { table.getMinRolls(pool), table.getMaxRolls(pool) };
    }

    /** Returns every registered table in registration order. */
    public static List<Table> getTables() {
        return Collections.unmodifiableList(TABLE_LIST);
    }

    /**
     * One MCreator Loot Table element compiled for Forge 1.7.10.
     */
    public static final class Table {

        private final String resourceLocation;
        private final String category;
        private final WeightedRandomChestContent[][] pools;
        private final int[] minRolls;
        private final int[] maxRolls;

        private Table(String resourceLocation, String category, WeightedRandomChestContent[][] pools, int[] minRolls,
                int[] maxRolls) {
            this.resourceLocation = resourceLocation;
            this.category = category;
            this.pools = pools;
            this.minRolls = minRolls;
            this.maxRolls = maxRolls;
        }

        /** The namespaced table name, for example "mymod:chests/simple_dungeon". */
        public String getResourceLocation() {
            return resourceLocation;
        }

        /**
         * The ChestGenHooks category this table feeds, for example
         * {@link ChestGenHooks#DUNGEON_CHEST}, or null when the table is not
         * wired to a chest (and can still be rolled through this API).
         */
        public String getCategory() {
            return category;
        }

        public int getPoolCount() {
            return pools.length;
        }

        /** The entries of one pool, or an empty array when the pool index is out of range. */
        public WeightedRandomChestContent[] getPool(int pool) {
            if (pool < 0 || pool >= pools.length)
                return NO_ENTRIES;
            return pools[pool];
        }

        public int getMinRolls(int pool) {
            return pool >= 0 && pool < minRolls.length ? minRolls[pool] : 0;
        }

        public int getMaxRolls(int pool) {
            return pool >= 0 && pool < maxRolls.length ? maxRolls[pool] : 0;
        }

        /** Every entry of every pool as one flat array (what ChestGenHooks receives). */
        public WeightedRandomChestContent[] getAllContents() {
            int size = 0;
            for (int i = 0; i < pools.length; i++)
                size += pools[i].length;
            WeightedRandomChestContent[] all = new WeightedRandomChestContent[size];
            int offset = 0;
            for (int i = 0; i < pools.length; i++) {
                System.arraycopy(pools[i], 0, all, offset, pools[i].length);
                offset += pools[i].length;
            }
            return all;
        }

        /**
         * Rolls every pool separately: each pool is rolled between its minRolls
         * and maxRolls times and picks weighted entries from its own entries.
         * Empty pools are skipped. The returned array is a list of picks; give
         * it to the caller's inventory logic or use the entries' stacks as
         * templates.
         */
        public WeightedRandomChestContent[] roll(Random rand) {
            List<WeightedRandomChestContent> rolled = new ArrayList<WeightedRandomChestContent>();
            for (int p = 0; p < pools.length; p++) {
                if (pools[p].length == 0)
                    continue;
                int lo = Math.max(0, Math.min(minRolls[p], maxRolls[p]));
                int hi = Math.max(lo, Math.max(minRolls[p], maxRolls[p]));
                int rolls = lo + rand.nextInt(hi - lo + 1);
                for (int r = 0; r < rolls; r++) {
                    WeightedRandomChestContent pick = (WeightedRandomChestContent) WeightedRandom.getRandomItem(rand,
                            pools[p]);
                    if (pick != null)
                        rolled.add(pick);
                }
            }
            return rolled.toArray(new WeightedRandomChestContent[rolled.size()]);
        }

        /**
         * Rolls every pool like {@link #roll(Random)} and turns each pick into
         * the item stacks it generates: the stack size is rolled between the
         * entry's minimum and maximum count, and counts larger than the item's
         * stack limit are split into single items just like ChestGenHooks does.
         * Ready for entity drops or custom inventories.
         */
        public List<ItemStack> rollStacks(Random rand) {
            List<ItemStack> stacks = new ArrayList<ItemStack>();
            WeightedRandomChestContent[] picks = roll(rand);
            for (int i = 0; i < picks.length; i++) {
                WeightedRandomChestContent pick = picks[i];
                ItemStack[] generated = ChestGenHooks.generateStacks(rand, pick.theItemId,
                        pick.theMinimumChanceToGenerateItem, pick.theMaximumChanceToGenerateItem);
                for (int s = 0; s < generated.length; s++)
                    stacks.add(generated[s]);
            }
            return stacks;
        }
    }
}
<#-- @formatter:on -->
