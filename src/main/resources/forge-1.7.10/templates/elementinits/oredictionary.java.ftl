<#-- @formatter:off -->
<#include "/tags.ftl">
<#--
  Normalizes TAG:, # and Minecraft namespacing for compatibility-table lookups.
-->
<#function oreNormalizeRef raw>
    <#assign r = (raw!"")?trim>
    <#if r?starts_with("TAG:")>
        <#assign r = r?remove_beginning("TAG:")?trim>
    </#if>
    <#if r?starts_with("#")>
        <#assign r = r?substring(1)?trim>
    </#if>
    <#if r?starts_with("TAG:")>
        <#assign r = r?remove_beginning("TAG:")?trim>
    </#if>
    <#if r?starts_with("#")>
        <#assign r = r?substring(1)?trim>
    </#if>
    <#return r?lower_case>
</#function>

<#--
  Explicit Forge 1.7.10 Ore Dictionary compatibility table. Only names and
  spellings registered by Forge 1.7.10 are listed; modern raw materials,
  tool-material tags and unrelated storage blocks are not guessed.
-->
<#function oreLegacyNames raw>
    <#assign n = oreNormalizeRef(raw)>
    <#if !n?contains(":")>
        <#assign n = "minecraft:" + n>
    </#if>
    <#assign ns = n?keep_before(":")>
    <#if ns != "minecraft" && ns != "forge">
        <#return []>
    </#if>
    <#assign p = n?keep_after(":")>
    <#if p == "planks" || p == "wooden_tool_materials">
        <#return ["plankWood"]>
    <#elseif p == "logs" || p == "logs_that_burn">
        <#return ["logWood"]>
    <#elseif p == "wooden_slabs">
        <#return ["slabWood"]>
    <#elseif p == "saplings">
        <#return ["treeSapling"]>
    <#elseif p == "leaves">
        <#return ["treeLeaves"]>
    <#elseif p == "ores/gold">
        <#return ["oreGold"]>
    <#elseif p == "ores/iron">
        <#return ["oreIron"]>
    <#elseif p == "ores/lapis">
        <#return ["oreLapis"]>
    <#elseif p == "ores/diamond">
        <#return ["oreDiamond"]>
    <#elseif p == "ores/redstone">
        <#return ["oreRedstone"]>
    <#elseif p == "ores/emerald">
        <#return ["oreEmerald"]>
    <#elseif p == "ores/quartz">
        <#return ["oreQuartz"]>
    <#elseif p == "ores/coal">
        <#return ["oreCoal"]>
    <#elseif p == "storage_blocks/gold">
        <#return ["blockGold"]>
    <#elseif p == "storage_blocks/iron">
        <#return ["blockIron"]>
    <#elseif p == "storage_blocks/lapis">
        <#return ["blockLapis"]>
    <#elseif p == "storage_blocks/diamond">
        <#return ["blockDiamond"]>
    <#elseif p == "storage_blocks/redstone">
        <#return ["blockRedstone"]>
    <#elseif p == "storage_blocks/emerald">
        <#return ["blockEmerald"]>
    <#elseif p == "storage_blocks/quartz">
        <#return ["blockQuartz"]>
    <#elseif p == "storage_blocks/coal">
        <#return ["blockCoal"]>
    <#elseif p == "ingots/iron">
        <#return ["ingotIron"]>
    <#elseif p == "ingots/gold">
        <#return ["ingotGold"]>
    <#elseif p == "ingots/brick">
        <#return ["ingotBrick"]>
    <#elseif p == "ingots/nether_brick">
        <#return ["ingotBrickNether"]>
    <#elseif p == "nuggets/gold">
        <#return ["nuggetGold"]>
    <#elseif p == "gems/diamond">
        <#return ["gemDiamond"]>
    <#elseif p == "gems/emerald">
        <#return ["gemEmerald"]>
    <#elseif p == "gems/quartz">
        <#return ["gemQuartz"]>
    <#elseif p == "gems/lapis">
        <#return ["gemLapis"]>
    <#elseif p == "dusts/redstone">
        <#return ["dustRedstone"]>
    <#elseif p == "dusts/glowstone">
        <#return ["dustGlowstone"]>
    </#if>
    <#return []>
</#function>

<#function oreLegacyStackCode legacyName>
    <#if legacyName == "oreGold">
        <#return "new ItemStack(Blocks.gold_ore, 1)">
    <#elseif legacyName == "oreIron">
        <#return "new ItemStack(Blocks.iron_ore, 1)">
    <#elseif legacyName == "oreLapis">
        <#return "new ItemStack(Blocks.lapis_ore, 1)">
    <#elseif legacyName == "oreDiamond">
        <#return "new ItemStack(Blocks.diamond_ore, 1)">
    <#elseif legacyName == "oreRedstone">
        <#return "new ItemStack(Blocks.redstone_ore, 1)">
    <#elseif legacyName == "oreEmerald">
        <#return "new ItemStack(Blocks.emerald_ore, 1)">
    <#elseif legacyName == "oreQuartz">
        <#return "new ItemStack(Blocks.quartz_ore, 1)">
    <#elseif legacyName == "oreCoal">
        <#return "new ItemStack(Blocks.coal_ore, 1)">
    <#elseif legacyName == "blockGold">
        <#return "new ItemStack(Blocks.gold_block, 1)">
    <#elseif legacyName == "blockIron">
        <#return "new ItemStack(Blocks.iron_block, 1)">
    <#elseif legacyName == "blockLapis">
        <#return "new ItemStack(Blocks.lapis_block, 1)">
    <#elseif legacyName == "blockDiamond">
        <#return "new ItemStack(Blocks.diamond_block, 1)">
    <#elseif legacyName == "blockRedstone">
        <#return "new ItemStack(Blocks.redstone_block, 1)">
    <#elseif legacyName == "blockEmerald">
        <#return "new ItemStack(Blocks.emerald_block, 1)">
    <#elseif legacyName == "blockQuartz">
        <#return "new ItemStack(Blocks.quartz_block, 1)">
    <#elseif legacyName == "blockCoal">
        <#return "new ItemStack(Blocks.coal_block, 1)">
    <#elseif legacyName == "ingotIron">
        <#return "new ItemStack(Items.iron_ingot, 1)">
    <#elseif legacyName == "ingotGold">
        <#return "new ItemStack(Items.gold_ingot, 1)">
    <#elseif legacyName == "ingotBrick">
        <#return "new ItemStack(Items.brick, 1)">
    <#elseif legacyName == "ingotBrickNether">
        <#return "new ItemStack(Items.netherbrick, 1)">
    <#elseif legacyName == "nuggetGold">
        <#return "new ItemStack(Items.gold_nugget, 1)">
    <#elseif legacyName == "gemDiamond">
        <#return "new ItemStack(Items.diamond, 1)">
    <#elseif legacyName == "gemEmerald">
        <#return "new ItemStack(Items.emerald, 1)">
    <#elseif legacyName == "gemQuartz">
        <#return "new ItemStack(Items.quartz, 1)">
    <#elseif legacyName == "gemLapis">
        <#return "new ItemStack(Items.dye, 1, 4)">
    <#elseif legacyName == "dustRedstone">
        <#return "new ItemStack(Items.redstone, 1)">
    <#elseif legacyName == "dustGlowstone">
        <#return "new ItemStack(Items.glowstone_dust, 1)">
    <#elseif legacyName == "plankWood">
        <#return "new ItemStack(Blocks.planks, 1, OreDictionary.WILDCARD_VALUE)">
    <#elseif legacyName == "slabWood">
        <#return "new ItemStack(Blocks.wooden_slab, 1, OreDictionary.WILDCARD_VALUE)">
    <#elseif legacyName == "treeSapling">
        <#return "new ItemStack(Blocks.sapling, 1, OreDictionary.WILDCARD_VALUE)">
    </#if>
    <#return "">
</#function>

<#--
  Keeps newer raw-material tags on their generated tag_* name. Forge 1.7.10
  has no vanilla raw-material counterpart, so those names must not be
  advertised as a built-in ore dictionary entry.
-->
<#function oreRegistrationName key>
    <#assign p = tagKeyPath(key)?lower_case>
    <#if p?starts_with("minecraft:") || p?starts_with("forge:")>
        <#if p?keep_after(":")?starts_with("raw_materials/")>
            <#assign clean = p?replace("[^a-z0-9_]+", "_", "r")?replace("^_+|_+$", "", "r")>
            <#return "tag_" + clean>
        </#if>
    </#if>
    <#return tagOreDictionaryName(key)>
</#function>

<#--
  Verified 1.7.10 expansions for built-in tags. These are compatibility
  approximations, not modern data-pack tag definitions.
-->
<#function oreBuiltinCodes raw>
    <#assign n = oreNormalizeRef(raw)>
    <#assign codes = []>
    <#if n == "minecraft:saplings">
        <#list 0..5 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.sapling, 1, " + meta?c + ")"]>
        </#list>
    <#elseif n == "minecraft:planks" || n == "minecraft:wooden_tool_materials">
        <#list 0..5 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.planks, 1, " + meta?c + ")"]>
        </#list>
    <#elseif n == "minecraft:logs" || n == "minecraft:logs_that_burn">
        <#list 0..3 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.log, 1, " + meta?c + ")"]>
        </#list>
        <#list 0..1 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.log2, 1, " + meta?c + ")"]>
        </#list>
    <#elseif n == "minecraft:leaves">
        <#list 0..3 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.leaves, 1, " + meta?c + ")"]>
        </#list>
        <#list 0..1 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.leaves2, 1, " + meta?c + ")"]>
        </#list>
    <#elseif n == "minecraft:wooden_slabs">
        <#list 0..5 as meta>
            <#assign codes = codes + ["new ItemStack(Blocks.wooden_slab, 1, " + meta?c + ")"]>
        </#list>
    <#else>
        <#list oreLegacyNames(n) as legacyName>
            <#assign code = oreLegacyStackCode(legacyName)>
            <#if code?has_content>
                <#assign codes = codes + [code]>
            </#if>
        </#list>
    </#if>
    <#return codes>
</#function>

<#--
  Iterative flattening preserves unresolved nested TAG/# references instead of
  dropping them. A bounded work queue avoids recursive function assignments,
  which FreeMarker shares across a call chain, and visits each tag once.
-->
<#function oreFlattenEntries ws rootKey type>
    <#assign oreQueueKeys = [rootKey]>
    <#assign oreSeenKeys = "|">
    <#assign oreFlattenedEntries = []>
    <#list 0..999 as oreQueueStep>
        <#if oreQueueStep < oreQueueKeys?size>
            <#assign oreQueueKey = oreQueueKeys[oreQueueStep]>
            <#assign oreSeenKeys = oreSeenKeys + oreQueueKey + "|">
            <#list tagEntriesForKey(ws, oreQueueKey) as oreEntryName>
                <#assign oreRaw = (oreEntryName!"")?trim>
                <#if oreRaw?starts_with("TAG:") || oreRaw?starts_with("#")>
                    <#assign oreRef = oreNormalizeRef(oreRaw)>
                    <#if oreRef?has_content>
                        <#assign oreChildKey = tagFindKey(ws, oreRef, type)>
                        <#if oreChildKey?has_content && (oreRef?starts_with("minecraft:") || oreRef?starts_with("forge:"))>
                            <#if tagKeyPath(oreChildKey)?lower_case != oreRef>
                                <#-- A slash leaf from a custom namespace must not hijack a vanilla/forge reference. -->
                                <#assign oreChildKey = "">
                            </#if>
                        </#if>
                        <#if oreChildKey?has_content>
                            <#assign oreMarker = "|" + oreChildKey + "|">
                            <#if !oreSeenKeys?contains(oreMarker)>
                                <#assign oreQueueKeys = oreQueueKeys + [oreChildKey]>
                                <#assign oreSeenKeys = oreSeenKeys + oreChildKey + "|">
                            </#if>
                        <#else>
                            <#assign oreFlattenedEntries = oreFlattenedEntries + [oreRaw]>
                        </#if>
                    </#if>
                <#else>
                    <#assign oreFlattenedEntries = oreFlattenedEntries + [oreRaw]>
                </#if>
            </#list>
        </#if>
    </#list>
    <#return oreFlattenedEntries>
</#function>

<#function oreCollectCodes ws key type>
    <#if !key?has_content>
        <#return []>
    </#if>
    <#assign oreCollectedCodes = []>
    <#list oreFlattenEntries(ws, key, type) as oreRawEntry>
        <#assign oreRawCodeEntry = (oreRawEntry!"")?trim>
        <#if oreRawCodeEntry?starts_with("TAG:") || oreRawCodeEntry?starts_with("#")>
            <#assign oreRef = oreNormalizeRef(oreRawCodeEntry)>
            <#if oreRef?has_content>
                <#list oreBuiltinCodes(oreRef) as oreBuiltinCode>
                    <#if !oreCollectedCodes?seq_contains(oreBuiltinCode)>
                        <#assign oreCollectedCodes = oreCollectedCodes + [oreBuiltinCode]>
                    </#if>
                </#list>
            </#if>
        <#else>
            <#assign oreCode = tagItemStackCode(ws, oreRawCodeEntry)>
            <#if oreCode?has_content && !oreCollectedCodes?seq_contains(oreCode)>
                <#assign oreCollectedCodes = oreCollectedCodes + [oreCode]>
            </#if>
        </#if>
    </#list>
    <#return oreCollectedCodes>
</#function>

<#function oreCollectUnresolved ws key type>
    <#if !key?has_content>
        <#return []>
    </#if>
    <#assign oreUnresolvedRefs = []>
    <#list oreFlattenEntries(ws, key, type) as oreRawFallbackEntry>
        <#assign oreRawFallback = (oreRawFallbackEntry!"")?trim>
        <#if oreRawFallback?starts_with("TAG:") || oreRawFallback?starts_with("#")>
            <#assign oreFallbackRef = oreNormalizeRef(oreRawFallback)>
            <#if oreFallbackRef?has_content && !oreBuiltinCodes(oreFallbackRef)?has_content>
                <#if !oreUnresolvedRefs?seq_contains(oreFallbackRef)>
                    <#assign oreUnresolvedRefs = oreUnresolvedRefs + [oreFallbackRef]>
                </#if>
            </#if>
        </#if>
    </#list>
    <#return oreUnresolvedRefs>
</#function>

<#--
  Forge 1.7.10 Ore Dictionary bridge for workspace tags.

  Workspace ITEMS/BLOCKS tags register concrete stacks from nested entries and
  verified legacy expansions. Unresolved nested tags remain runtime lookup
  fallbacks; getOres also understands verified old Forge ore names.
-->
<#assign ws = generator.getWorkspace()>
<#assign entriesByName = {}>
<#assign aliasNames = []>
<#assign aliasTargets = []>
<#assign fallbackOwners = []>
<#assign fallbackRefs = []>
<#list ws.getTagElements().entrySet() as _mapEntry>
    <#assign _tag = _mapEntry.getKey()>
    <#assign _key = _tag?string>
    <#assign _type = tagKeyType(_key)>
    <#if _type == "ITEMS" || _type == "BLOCKS">
        <#assign _oreName = oreRegistrationName(_key)>
        <#assign _current = entriesByName[_oreName]![]>
        <#list oreCollectCodes(ws, _key, _type) as _code>
            <#if _code?has_content && !_current?seq_contains(_code)>
                <#assign _current = _current + [_code]>
            </#if>
        </#list>
        <#assign entriesByName = entriesByName + {_oreName: _current}>
        <#list oreCollectUnresolved(ws, _key, _type) as _childRef>
            <#assign fallbackOwners = fallbackOwners + [_oreName]>
            <#assign fallbackRefs = fallbackRefs + [_childRef]>
        </#list>
        <#assign _fullAlias = tagKeyPath(_key)?lower_case>
        <#if _fullAlias?has_content && !aliasNames?seq_contains(_fullAlias)>
            <#assign aliasNames = aliasNames + [_fullAlias]>
            <#assign aliasTargets = aliasTargets + [_oreName]>
        </#if>
        <#assign _suffix = tagKeyPath(_key)?keep_after_last(":")?lower_case>
        <#if _suffix?has_content && _suffix != _fullAlias && !aliasNames?seq_contains(_suffix)>
            <#assign aliasNames = aliasNames + [_suffix]>
            <#assign aliasTargets = aliasTargets + [_oreName]>
        </#if>
    </#if>
</#list>
package ${package}.init;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.Set;

import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraftforge.oredict.OreDictionary;

<#if JavaModName?has_content>
public class ${JavaModName}OreDictionary {
<#else>
public class GeneratorOreDictionary {
</#if>

    public static final Map<String, String> TAG_ALIASES = new HashMap<String, String>();
    public static final Map<String, List<String>> TAG_FALLBACKS = new HashMap<String, List<String>>();

    static {
<#list aliasNames as _alias>
        TAG_ALIASES.put("${_alias}", "${aliasTargets[_alias?index]}");
</#list>
<#list fallbackOwners as _owner>
        addTagFallback("${_owner?js_string}", "${fallbackRefs[_owner?index]?js_string}");
</#list>
    }

    public static void init() {
<#list entriesByName as _name, _codes>
<#if (_codes?size > 0)>
        // ${_name}
<#list _codes as _code>
        registerItemOre("${_name}", ${_code});
</#list>
</#if>
</#list>
    }

    private static void registerItemOre(String name, ItemStack stack) {
        if (name == null || name.length() == 0 || stack == null || stack.getItem() == null)
            return;
        OreDictionary.registerOre(name, stack);
    }

    private static void addTagFallback(String owner, String childReference) {
        List<String> children = TAG_FALLBACKS.get(owner);
        if (children == null) {
            children = new ArrayList<String>();
            TAG_FALLBACKS.put(owner, children);
        }
        if (!children.contains(childReference))
            children.add(childReference);
    }

    private static String normalizeTagReference(String tag) {
        String t = tag == null ? "" : tag.trim();
        boolean changed = true;
        while (changed && t.length() > 0) {
            changed = false;
            if (t.startsWith("TAG:")) {
                t = t.substring(4).trim();
                changed = true;
            }
            if (t.startsWith("#")) {
                t = t.substring(1).trim();
                changed = true;
            }
        }
        return t;
    }

    private static String cleanTagName(String tag) {
        return tag.toLowerCase(Locale.ENGLISH).replaceAll("[^a-z0-9_]+", "_").replaceAll("^_+|_+$", "");
    }

    /**
     * Adds only verified old Forge ore names to the lookup candidates. The
     * namespace restriction keeps unrelated custom tags from being guessed.
     */
    private static void addLegacyTagNames(String normalized, List<String> names) {
        int separator = normalized.indexOf(':');
        String namespace = separator >= 0 ? normalized.substring(0, separator) : "minecraft";
        if (!namespace.equals("minecraft") && !namespace.equals("forge"))
            return;
        String path = separator >= 0 ? normalized.substring(separator + 1) : normalized;
        String legacy = legacyTagOreName(path);
        if (legacy != null)
            names.add(legacy);
        String runtimeCandidate = runtimeCommonOreCandidate(path);
        if (runtimeCandidate != null)
            names.add(runtimeCandidate);
    }

    /**
     * Common modern tag shapes can be queried as runtime ore dictionary
     * candidates. They make no claim that a vanilla 1.7.10 item or
     * registration exists; another mod may have registered that name.
     */
    private static String runtimeCommonOreCandidate(String path) {
        String[] prefixes = new String[] {"ores/", "storage_blocks/", "ingots/", "nuggets/", "gems/", "dusts/"};
        String[] orePrefixes = new String[] {"ore", "block", "ingot", "nugget", "gem", "dust"};
        for (int i = 0; i < prefixes.length; i++) {
            if (!path.startsWith(prefixes[i]))
                continue;
            String suffix = path.substring(prefixes[i].length());
            if (suffix.length() == 0 || !suffix.matches("[a-z0-9_]+"))
                return null;
            StringBuilder result = new StringBuilder(orePrefixes[i]);
            String[] parts = suffix.split("_");
            for (int j = 0; j < parts.length; j++) {
                if (parts[j].length() == 0)
                    continue;
                result.append(Character.toUpperCase(parts[j].charAt(0)));
                result.append(parts[j].substring(1));
            }
            return result.toString();
        }
        return null;
    }

    private static String legacyTagOreName(String path) {
        if (path.equals("planks") || path.equals("wooden_tool_materials"))
            return "plankWood";
        if (path.equals("logs") || path.equals("logs_that_burn"))
            return "logWood";
        if (path.equals("wooden_slabs"))
            return "slabWood";
        if (path.equals("saplings"))
            return "treeSapling";
        if (path.equals("leaves"))
            return "treeLeaves";
        if (path.equals("ores/gold"))
            return "oreGold";
        if (path.equals("ores/iron"))
            return "oreIron";
        if (path.equals("ores/lapis"))
            return "oreLapis";
        if (path.equals("ores/diamond"))
            return "oreDiamond";
        if (path.equals("ores/redstone"))
            return "oreRedstone";
        if (path.equals("ores/emerald"))
            return "oreEmerald";
        if (path.equals("ores/quartz"))
            return "oreQuartz";
        if (path.equals("ores/coal"))
            return "oreCoal";
        if (path.equals("storage_blocks/gold"))
            return "blockGold";
        if (path.equals("storage_blocks/iron"))
            return "blockIron";
        if (path.equals("storage_blocks/lapis"))
            return "blockLapis";
        if (path.equals("storage_blocks/diamond"))
            return "blockDiamond";
        if (path.equals("storage_blocks/redstone"))
            return "blockRedstone";
        if (path.equals("storage_blocks/emerald"))
            return "blockEmerald";
        if (path.equals("storage_blocks/quartz"))
            return "blockQuartz";
        if (path.equals("storage_blocks/coal"))
            return "blockCoal";
        if (path.equals("ingots/iron"))
            return "ingotIron";
        if (path.equals("ingots/gold"))
            return "ingotGold";
        if (path.equals("ingots/brick"))
            return "ingotBrick";
        if (path.equals("ingots/nether_brick"))
            return "ingotBrickNether";
        if (path.equals("nuggets/gold"))
            return "nuggetGold";
        if (path.equals("gems/diamond"))
            return "gemDiamond";
        if (path.equals("gems/emerald"))
            return "gemEmerald";
        if (path.equals("gems/quartz"))
            return "gemQuartz";
        if (path.equals("gems/lapis"))
            return "gemLapis";
        if (path.equals("dusts/redstone"))
            return "dustRedstone";
        if (path.equals("dusts/glowstone"))
            return "dustGlowstone";
        return null;
    }

    /**
     * Resolves a tag reference like TAG:mod:ores/gold, mod:ores/gold or tag_mod_ores_gold
     * to item stacks registered for it during preInit. Raw, generated, alias,
     * verified legacy and unresolved child candidates are all checked.
     */
    public static List<ItemStack> getOres(String tag) {
        List<ItemStack> result = new ArrayList<ItemStack>();
        if (tag == null)
            return result;
        collectTagOres(tag, result, new HashSet<String>(), new HashSet<String>());
        return result;
    }

    private static void collectTagOres(String tag, List<ItemStack> result, Set<String> visitedTags, Set<String> triedNames) {
        String t = normalizeTagReference(tag);
        if (t.length() == 0)
            return;
        String lower = t.toLowerCase(Locale.ENGLISH);
        if (!visitedTags.add(lower))
            return;
        List<String> names = new ArrayList<String>();
        names.add(t);
        names.add(lower);
        int separator = t.indexOf(':');
        if (separator >= 0) {
            names.add(t.substring(separator + 1));
            names.add(t.substring(separator + 1).toLowerCase(Locale.ENGLISH));
        }
        String suffix = separator >= 0 ? t.substring(t.lastIndexOf(':') + 1) : t;
        String lowSuffix = suffix.toLowerCase(Locale.ENGLISH);
        names.add(suffix);
        names.add(lowSuffix);
        names.add("tag_" + t.replace(':', '_').toLowerCase(Locale.ENGLISH));
        names.add("tag_" + lower.replace(':', '_').replace('/', '_'));
        names.add("tag_" + cleanTagName(t));
        names.add("tag_" + lowSuffix);

        int namespaceSeparator = lower.indexOf(':');
        String pathOnly = namespaceSeparator >= 0 ? lower.substring(namespaceSeparator + 1) : lower;
        String[] aliasKeys = new String[] {lower, pathOnly, lowSuffix};
        for (int i = 0; i < aliasKeys.length; i++) {
            String alias = TAG_ALIASES.get(aliasKeys[i]);
            if (alias != null)
                names.add(alias);
        }
        addLegacyTagNames(lower, names);

        for (int i = 0; i < names.size(); i++) {
            String name = names.get(i);
            if (name == null || name.length() == 0 || !triedNames.add(name))
                continue;
            List<ItemStack> ores = OreDictionary.getOres(name);
            if (ores != null) {
                for (int j = 0; j < ores.size(); j++) {
                    ItemStack stack = ores.get(j);
                    if (stack != null && stack.getItem() != null && !result.contains(stack))
                        result.add(stack);
                }
            }
            List<String> children = TAG_FALLBACKS.get(name);
            if (children != null) {
                for (int j = 0; j < children.size(); j++)
                    collectTagOres(children.get(j), result, visitedTags, triedNames);
            }
        }
    }
}
