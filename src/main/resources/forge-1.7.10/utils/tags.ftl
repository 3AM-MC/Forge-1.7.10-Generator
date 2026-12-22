<#--
  Forge 1.7.10 tag helpers.

  Forge 1.7.10 has no data pack tag registry, so workspace tags are mirrored
  into Forge's Ore Dictionary during preInit. Tag elements are read from the
  workspace map: a tag key renders as "<TYPE>:<namespace>:<path>" and an entry
  renders as "Entry[name=..., isManaged=..., owner=...]".
-->
<#--
  Returns the entry name from a TagElement.Entry rendered through toString().
-->
<#function tagEntryName entry>
    <#assign text = entry?string>
    <#if text?contains("name=")>
        <#return text?keep_after("name=")?keep_before(", isManaged=")>
    </#if>
    <#return text>
</#function>

<#function tagKeyType key>
    <#return key?string?keep_before(":")>
</#function>

<#function tagKeyPath key>
    <#return key?string?keep_after(":")>
</#function>

<#--
  Turns "gold" / "gold_ingot" style path segments into their capitalised form.
-->
<#function tagCamel value>
    <#assign result = "">
    <#list value?split("_") as part>
        <#if part?has_content>
            <#assign result = result + part?cap_first>
        </#if>
    </#list>
    <#return result>
</#function>

<#--
  Verified Forge 1.7.10 ore dictionary name for common vanilla/forge tags.
  This table mirrors the template's runtime compatibility lookup: only
  names actually registered by Forge 1.7.10 are returned. Names introduced
  by newer versions stay on their generated tag_* name.
-->
<#function tagCommonOreName path>
    <#assign p = path?trim?lower_case>
    <#if p?starts_with("#")>
        <#assign p = p?substring(1)>
    </#if>
    <#if p?starts_with("TAG:")>
        <#assign p = p?remove_beginning("TAG:")>
    </#if>
    <#if !p?contains(":")>
        <#assign p = "minecraft:" + p>
    </#if>
    <#assign namespace = p?keep_before(":")>
    <#assign name = p?keep_after(":")>
    <#if namespace == "minecraft" || namespace == "forge">
        <#if name == "planks" || name == "wooden_tool_materials">
            <#return "plankWood">
        <#elseif name == "logs" || name == "logs_that_burn">
            <#return "logWood">
        <#elseif name == "wooden_slabs">
            <#return "slabWood">
        <#elseif name == "saplings">
            <#return "treeSapling">
        <#elseif name == "leaves">
            <#return "treeLeaves">
        <#elseif name == "ores/gold">
            <#return "oreGold">
        <#elseif name == "ores/iron">
            <#return "oreIron">
        <#elseif name == "ores/lapis">
            <#return "oreLapis">
        <#elseif name == "ores/diamond">
            <#return "oreDiamond">
        <#elseif name == "ores/redstone">
            <#return "oreRedstone">
        <#elseif name == "ores/emerald">
            <#return "oreEmerald">
        <#elseif name == "ores/quartz">
            <#return "oreQuartz">
        <#elseif name == "ores/coal">
            <#return "oreCoal">
        <#elseif name == "storage_blocks/gold">
            <#return "blockGold">
        <#elseif name == "storage_blocks/iron">
            <#return "blockIron">
        <#elseif name == "storage_blocks/lapis">
            <#return "blockLapis">
        <#elseif name == "storage_blocks/diamond">
            <#return "blockDiamond">
        <#elseif name == "storage_blocks/redstone">
            <#return "blockRedstone">
        <#elseif name == "storage_blocks/emerald">
            <#return "blockEmerald">
        <#elseif name == "storage_blocks/quartz">
            <#return "blockQuartz">
        <#elseif name == "storage_blocks/coal">
            <#return "blockCoal">
        <#elseif name == "ingots/iron">
            <#return "ingotIron">
        <#elseif name == "ingots/gold">
            <#return "ingotGold">
        <#elseif name == "ingots/brick">
            <#return "ingotBrick">
        <#elseif name == "ingots/nether_brick">
            <#return "ingotBrickNether">
        <#elseif name == "nuggets/gold">
            <#return "nuggetGold">
        <#elseif name == "gems/diamond">
            <#return "gemDiamond">
        <#elseif name == "gems/emerald">
            <#return "gemEmerald">
        <#elseif name == "gems/quartz">
            <#return "gemQuartz">
        <#elseif name == "gems/lapis">
            <#return "gemLapis">
        <#elseif name == "dusts/redstone">
            <#return "dustRedstone">
        <#elseif name == "dusts/glowstone">
            <#return "dustGlowstone">
        </#if>
    </#if>
    <#return "">
</#function>

<#--
  Ore dictionary name generated for a declared workspace tag key.
-->
<#function tagOreDictionaryName key>
    <#assign path = tagKeyPath(key)>
    <#assign common = tagCommonOreName(path)>
    <#if common?has_content>
        <#return common>
    </#if>
    <#assign clean = path?lower_case?replace("[^a-z0-9_]+", "_", "r")?replace("^_+|_+$", "", "r")>
    <#return "tag_" + clean>
</#function>

<#--
  Finds a declared workspace tag key of the requested type. Exact path matches
  win; a suffix match keeps nested references working when a workspace stores
  the own namespace as "mod" while nested entries use the real mod id.
-->
<#function tagFindKey ws rawPath type>
    <#assign p = (rawPath!"")?trim>
    <#if p?starts_with("TAG:")>
        <#assign p = p?remove_beginning("TAG:")>
    </#if>
    <#if p?starts_with("#")>
        <#assign p = p?substring(1)>
    </#if>
    <#if ws?? && p?has_content>
        <#list ws.getTagElements().entrySet() as _mapEntry>
            <#assign _tag = _mapEntry.getKey()>
            <#assign key = _tag?string>
            <#if tagKeyType(key) == type && tagKeyPath(key) == p>
                <#return key>
            </#if>
        </#list>
        <#list ws.getTagElements().entrySet() as _mapEntry>
            <#assign _tag = _mapEntry.getKey()>
            <#assign key = _tag?string>
            <#if tagKeyType(key) == type && tagKeyPath(key)?keep_after_last(":") == p?keep_after_last(":")>
                <#return key>
            </#if>
        </#list>
    </#if>
    <#return "">
</#function>

<#function tagEntriesForKey ws key>
    <#list ws.getTagElements().entrySet() as _mapEntry>
        <#assign _tag = _mapEntry.getKey()>
        <#if _tag?string == key>
            <#assign result = []>
            <#assign _entries = _mapEntry.getValue()>
            <#if _entries??>
                <#list _entries as _entry>
                    <#assign result = result + [tagEntryName(_entry)]>
                </#list>
            </#if>
            <#return result>
        </#if>
    </#list>
    <#return []>
</#function>

<#--
  Recursively flattens nested TAG: entries of one tag key.
-->
<#function tagFlattenEntries ws key type visited="">
    <#if !key?has_content>
        <#return []>
    </#if>
    <#assign marker = "|" + key + "|">
    <#if visited?contains(marker)>
        <#return []>
    </#if>
    <#assign nextVisited = visited + marker>
    <#assign result = []>
    <#list tagEntriesForKey(ws, key) as entryName>
        <#if entryName?starts_with("TAG:")>
            <#assign childKey = tagFindKey(ws, entryName?remove_beginning("TAG:"), type)>
            <#if childKey?has_content>
                <#assign result = result + tagFlattenEntries(ws, childKey, type, nextVisited)>
            </#if>
        <#else>
            <#assign result = result + [entryName]>
        </#if>
    </#list>
    <#return result>
</#function>

<#--
  Ore dictionary name used by recipes/procedures for a tag reference. Declared
  workspace tags resolve to their generated registration name; vanilla/forge
  tags fall back to the conventional 1.7.10 name. Unknown custom tags return
  an empty string so callers can skip an unusable recipe.
-->
<#function tagOreNameFor ws rawTag type="ITEMS">
    <#assign p = (rawTag!"")?trim>
    <#if p?starts_with("TAG:")>
        <#assign p = p?remove_beginning("TAG:")>
    </#if>
    <#if !p?has_content>
        <#return "">
    </#if>
    <#assign key = tagFindKey(ws, p, type)>
    <#if key?has_content>
        <#return tagOreDictionaryName(key)>
    </#if>
    <#assign fallbackKey = tagFindKey(ws, p, "ITEMS")>
    <#if fallbackKey?has_content>
        <#return tagOreDictionaryName(fallbackKey)>
    </#if>
    <#assign fallbackKey = tagFindKey(ws, p, "BLOCKS")>
    <#if fallbackKey?has_content>
        <#return tagOreDictionaryName(fallbackKey)>
    </#if>
    <#return tagCommonOreName(p)>
</#function>

<#--
  Java expression for an ItemStack representing a tag entry, or an empty string
  when the entry cannot be represented on Forge 1.7.10.
-->
<#function tagItemStackCode ws raw>
    <#assign r = (raw!"")?trim>
    <#if !r?has_content || r?starts_with("TAG:") || r?starts_with("#")>
        <#return "">
    </#if>
    <#if r?starts_with("CUSTOM:")>
        <#assign rawCustom = r?remove_beginning("CUSTOM:")>
        <#assign elementName = rawCustom>
        <#assign suffix = "">
        <#if rawCustom?contains(".")>
            <#assign elementName = rawCustom?keep_before_last(".")>
            <#assign suffix = rawCustom?keep_after_last(".")>
        </#if>
        <#assign element = (ws.getModElementByName(elementName))!"">
        <#if !element?has_content>
            <#return "">
        </#if>
        <#assign typeString = element.getTypeString()>
        <#assign registryUpper = element.getRegistryNameUpper()>
        <#if typeString == "plant">
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Plants." + registryUpper + ", 1)">
        <#elseif typeString == "block">
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Blocks." + registryUpper + ", 1)">
        <#elseif typeString == "tool">
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Tools." + registryUpper + ", 1)">
        <#elseif typeString == "armor">
            <#if suffix == "body">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_CHESTPLATE, 1)">
            <#elseif suffix == "legs">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_LEGGINGS, 1)">
            <#elseif suffix == "boots">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_BOOTS, 1)">
            <#elseif suffix == "helmet">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_HELMET, 1)">
            </#if>
            <#return "">
        <#elseif typeString == "fluid">
            <#if suffix == "bucket">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Fluids." + registryUpper + "_BUCKET, 1)">
            </#if>
            <#return "">
        <#else>
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Items." + registryUpper + ", 1)">
        </#if>
    </#if>
    <#if r?starts_with("Blocks.") || r?starts_with("Items.")>
        <#assign lookup = r>
        <#assign forcedMeta = "">
        <#if r?contains("#")>
            <#assign lookup = r?keep_before("#")>
            <#assign forcedMeta = r?keep_after("#")>
        </#if>
        <#assign mapped = (generator.map(lookup, "blocksitems", 0))!"">
        <#if !mapped?has_content || (mapped == "Items.apple" && lookup != "Items.APPLE")>
            <#-- Modern tag files refer to many 1.7.10 blocks through Items.* (torch, lanterns, ...). -->
            <#if lookup?starts_with("Items.")>
                <#assign altLookup = "Blocks." + lookup?remove_beginning("Items.")>
                <#assign mapped = (generator.map(altLookup, "blocksitems", 0))!"">
                <#if !mapped?has_content || (mapped == "Items.apple" && altLookup != "Blocks.APPLE")>
                    <#assign mapped = "">
                </#if>
            <#else>
                <#assign mapped = "">
            </#if>
        </#if>
        <#if !mapped?has_content>
            <#return "">
        </#if>
        <#if mapped?contains("#")>
            <#assign parts = mapped?split("#")>
            <#if forcedMeta?has_content>
                <#return "new ItemStack(" + parts[0] + ", 1, " + forcedMeta + ")">
            </#if>
            <#return "new ItemStack(" + parts[0] + ", 1, " + parts[1] + ")">
        </#if>
        <#if forcedMeta?has_content>
            <#return "new ItemStack(" + mapped + ", 1, " + forcedMeta + ")">
        </#if>
        <#return "new ItemStack(" + mapped + ", 1)">
    </#if>
    <#return "">
</#function>
