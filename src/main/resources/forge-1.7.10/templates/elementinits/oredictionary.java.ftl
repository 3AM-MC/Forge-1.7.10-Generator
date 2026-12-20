<#-- @formatter:off -->
<#include "/tags.ftl">
<#--
  Forge 1.7.10 Ore Dictionary bridge for workspace tags.

  Every workspace ITEMS/BLOCKS tag is flattened (nested TAG entries included)
  and registered as one Ore Dictionary name. The lookup helper lets generated
  procedures resolve tag strings without depending on modern tag APIs.
-->
<#assign ws = generator.getWorkspace()>
<#assign entriesByName = {}>
<#assign aliasNames = []>
<#assign aliasTargets = []>
<#list ws.getTagElements().entrySet() as _mapEntry>
    <#assign _tag = _mapEntry.getKey()>
    <#assign _key = _tag?string>
    <#assign _type = tagKeyType(_key)>
    <#if _type == "ITEMS" || _type == "BLOCKS">
        <#assign _oreName = tagOreDictionaryName(_key)>
        <#assign _current = entriesByName[_oreName]![]>
        <#list tagFlattenEntries(ws, _key, _type) as _rawEntry>
            <#assign _code = tagItemStackCode(ws, _rawEntry)>
            <#if _code?has_content && !_current?seq_contains(_code)>
                <#assign _current = _current + [_code]>
            </#if>
        </#list>
        <#assign entriesByName = entriesByName + {_oreName: _current}>
        <#assign _suffix = tagKeyPath(_key)?keep_after_last(":")?lower_case>
        <#if _suffix?has_content && !aliasNames?seq_contains(_suffix)>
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

    static {
<#list aliasNames as _alias>
        TAG_ALIASES.put("${_alias}", "${aliasTargets[_alias?index]}");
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

    /**
     * Resolves a tag reference like TAG:mod:ores/gold, mod:ores/gold or tag_mod_ores_gold
     * to the item stacks registered for it during preInit.
     */
    public static List<ItemStack> getOres(String tag) {
        List<ItemStack> result = new ArrayList<ItemStack>();
        if (tag == null)
            return result;
        String t = tag.trim();
        if (t.length() == 0)
            return result;
        if (t.startsWith("TAG:"))
            t = t.substring(4);
        if (t.startsWith("#"))
            t = t.substring(1);
        if (t.length() == 0)
            return result;

        List<String> names = new ArrayList<String>();
        names.add(t);
        int separator = t.indexOf(':');
        if (separator >= 0)
            names.add(t.substring(separator + 1));
        String suffix = separator >= 0 ? t.substring(t.lastIndexOf(':') + 1) : t;
        String lowSuffix = suffix.toLowerCase(Locale.ENGLISH);
        names.add(lowSuffix);
        names.add("tag_" + t.replace(':', '_').toLowerCase(Locale.ENGLISH));
        names.add("tag_" + lowSuffix);
        String alias = TAG_ALIASES.get(lowSuffix);
        if (alias != null)
            names.add(alias);
        if (lowSuffix.equals("planks") || lowSuffix.equals("wooden_tool_materials"))
            names.add("plankWood");
        else if (lowSuffix.equals("logs") || lowSuffix.equals("logs_that_burn"))
            names.add("logWood");
        else if (lowSuffix.equals("wooden_slabs"))
            names.add("slabWood");
        else if (lowSuffix.equals("stone_tool_materials") || lowSuffix.equals("stone_crafting_materials"))
            names.add("stoneToolMaterial");

        Set<String> tried = new HashSet<String>();
        for (int i = 0; i < names.size(); i++) {
            String name = names.get(i);
            if (name == null || name.length() == 0 || !tried.add(name))
                continue;
            List<ItemStack> ores = OreDictionary.getOres(name);
            if (ores == null)
                continue;
            for (int j = 0; j < ores.size(); j++) {
                ItemStack stack = ores.get(j);
                if (stack != null && stack.getItem() != null && !result.contains(stack))
                    result.add(stack);
            }
        }
        return result;
    }
}
