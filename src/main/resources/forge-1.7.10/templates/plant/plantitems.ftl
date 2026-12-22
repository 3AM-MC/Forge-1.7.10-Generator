<#--
  Shared Forge 1.7.10 helpers for plant and recipe templates.

  MCItem values come from MItemBlock beans (or plain strings in preview data).
  Plants are registered by their own initializer class, so CUSTOM: references
  to a plant are resolved to the plant initializer instead of the block
  initializer used by utils/mcitems.ftl. Recipe outputs, recipe ingredients and
  plant drops all go through these helpers so both element types stay
  consistent.
-->
<#include "/mcitems.ftl">

<#--
  Returns the raw value of an MCItem, or an empty string when it is missing.
-->
<#function plantItemRaw mappedItem>
    <#if !mappedItem??>
        <#return "">
    </#if>
    <#return mcItemRaw(mappedItem)>
</#function>

<#--
  Tells whether an MCItem can be turned into a Java expression by this
  generator. Tags and empty entries are not usable on Forge 1.7.10.
-->
<#function plantItemUsable mappedItem>
    <#if !mappedItem??>
        <#return false>
    </#if>
    <#--
      MItemBlock beans expose the scalar value of their hash form, so
      FreeMarker reports both ?is_string and ?is_hash as true. The bean must be
      checked as a hash first, otherwise an empty MCItem reads as an empty
      string and ?is_string is taken for its raw value.
    -->
    <#if mappedItem?is_hash>
        <#if mappedItem.isEmpty()>
            <#return false>
        </#if>
        <#assign raw = mcItemRaw(mappedItem)>
    <#else>
        <#assign raw = mappedItem?string>
    </#if>
    <#return raw?has_content && raw != "Blocks.AIR">
</#function>

<#--
  Returns the Java expression for an ItemStack of the given MCItem. Custom
  plant references use the plant initializer; every other entry falls back to
  the shared mappedMCItemToItemStackCode helper. Returns an empty string when
  no valid expression can be produced (tags, missing elements, air).
-->
<#function plantItemStackCode mappedItem amount=1>
    <#if !plantItemUsable(mappedItem)>
        <#return "">
    </#if>
    <#assign raw = plantItemRaw(mappedItem)>
    <#if raw?starts_with("TAG:")>
        <#return "">
    </#if>
    <#if raw?starts_with("CUSTOM:")>
        <#assign elementName = raw?replace("CUSTOM:", "")>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if !element?has_content>
            <#return "">
        </#if>
        <#if element.getTypeString() == "plant">
            <#return "new ItemStack(" + package + ".init." + JavaModName + "Plants." + element.getRegistryNameUpper() + ", " + amount + ")">
        </#if>
    </#if>
    <#return mappedMCItemToItemStackCode(mappedItem, amount)>
</#function>

<#--
  Resolves one canBePlacedOn entry to a Java expression for a Block. Only
  blocks, plants, fluid blocks and vanilla Blocks.* entries are accepted;
  anything else is skipped so the generated canPlaceBlockOn override cannot
  reference an item where a block is expected.
-->
<#function plantGroundExpr allowed>
    <#if !allowed??>
        <#return "">
    </#if>
    <#assign raw = plantItemRaw(allowed)>
    <#if !raw?has_content || raw?starts_with("TAG:")>
        <#return "">
    </#if>
    <#if raw?starts_with("CUSTOM:")>
        <#assign elementName = raw?replace("CUSTOM:", "")>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if !element?has_content>
            <#return "">
        </#if>
        <#assign typeName = element.getTypeString()>
        <#if typeName == "plant">
            <#return package + ".init." + JavaModName + "Plants." + element.getRegistryNameUpper()>
        <#elseif typeName == "block">
            <#return package + ".init." + JavaModName + "Blocks." + element.getRegistryNameUpper()>
        <#elseif typeName == "fluid">
            <#return package + ".init." + JavaModName + "Fluids." + element.getRegistryNameUpper() + "_BLOCK">
        </#if>
        <#return "">
    </#if>
    <#assign mapped = mcItemMapped(allowed, 0)>
    <#if mapped?contains("#")>
        <#assign mapped = mapped?split("#")[0]>
    </#if>
    <#if !mapped?starts_with("Blocks.") || mapped == "Blocks.AIR">
        <#return "">
    </#if>
    <#return mapped>
</#function>

<#--
  Maps the soundOnStep value to a field of Block.SoundType. Works with both
  MappableElement beans and plain preview strings; unknown values fall back to
  the plant step sound.
-->
<#function plantStepSound rawSound>
    <#assign raw = "">
    <#if rawSound??>
        <#if rawSound?is_hash>
            <#assign raw = (rawSound.getUnmappedValue())!"">
        <#else>
            <#assign raw = rawSound?string>
        </#if>
    </#if>
    <#if !raw?trim?has_content || raw?trim == "No step sound">
        <#assign raw = "plant">
    </#if>
    <#assign raw = raw?trim?upper_case>
    <#assign mapped = generator.map(raw, "stepsounds")>
    <#--
      Forge 1.7.10 has no slime step sound (it was added in a later Minecraft
      version), so unsupported sound fields fall back to the plant sound.
    -->
    <#assign supportedSounds = ["soundTypeGravel", "soundTypeWood", "soundTypeGrass", "soundTypeStone",
        "soundTypeMetal", "soundTypeGlass", "soundTypeCloth", "soundTypeSand", "soundTypeSnow",
        "soundTypeLadder", "soundTypeAnvil", "soundTypePiston"]>
    <#if !supportedSounds?seq_contains(mapped)>
        <#return "soundTypeGrass">
    </#if>
    <#return mapped>
</#function>
