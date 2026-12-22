<#--
  Resolves a repair-material MCItem to a Java expression that evaluates to an
  Item for the Forge 1.7.10 armor and tool templates.

  Custom values arrive as "CUSTOM:<element>" or "CUSTOM:<element>.<part>".
  Armor pieces and fluid buckets are addressed through their init-holder
  fields (see mcitems.ftl), while blocks and plants are Block fields that must
  be wrapped with Item.getItemFromBlock. Unsupported elements return an empty
  string so callers can leave out that condition.

  Requires /mcitems.ftl to be included in the same template namespace.
-->
<#function repairItemExpression mappedItem>
    <#if !mappedItem??>
        <#return "">
    </#if>
    <#if mcItemIsCustom(mappedItem)>
        <#assign rawCustom = mcItemRaw(mappedItem)?replace("CUSTOM:", "")>
        <#assign elementName = rawCustom>
        <#assign suffix = "">
        <#if rawCustom?contains(".")>
            <#assign elementName = rawCustom?keep_before_last(".")>
            <#assign suffix = rawCustom?keep_after_last(".")>
        </#if>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if !element?has_content>
            <#return "">
        </#if>
        <#assign typeString = element.getTypeString()>
        <#assign registryUpper = element.getRegistryNameUpper()>
        <#if typeString == "tool">
            <#return package + ".init." + JavaModName + "Tools." + registryUpper>
        <#elseif typeString == "block">
            <#return "Item.getItemFromBlock(" + package + ".init." + JavaModName + "Blocks." + registryUpper + ")">
        <#elseif typeString == "plant">
            <#return "Item.getItemFromBlock(" + package + ".init." + JavaModName + "Plants." + registryUpper + ")">
        <#elseif typeString == "item">
            <#return package + ".init." + JavaModName + "Items." + registryUpper>
        <#elseif typeString == "armor">
            <#if suffix == "body">
                <#return package + ".init." + JavaModName + "Armors." + registryUpper + "_CHESTPLATE">
            <#elseif suffix == "legs">
                <#return package + ".init." + JavaModName + "Armors." + registryUpper + "_LEGGINGS">
            <#elseif suffix == "boots">
                <#return package + ".init." + JavaModName + "Armors." + registryUpper + "_BOOTS">
            <#elseif suffix == "helmet">
                <#return package + ".init." + JavaModName + "Armors." + registryUpper + "_HELMET">
            <#else>
                <#return "">
            </#if>
        <#elseif typeString == "fluid">
            <#if suffix == "bucket">
                <#return package + ".init." + JavaModName + "Fluids." + registryUpper + "_BUCKET">
            <#else>
                <#return "">
            </#if>
        <#else>
            <#return "">
        </#if>
    </#if>
    <#assign mapped = mcItemMapped(mappedItem)>
    <#if mapped?contains("#")>
        <#assign mapped = mapped?split("#")[0]>
    </#if>
    <#if mapped?starts_with("Blocks.")>
        <#-- Block mappings denote a Block; repair checks compare Items. -->
        <#return "Item.getItemFromBlock(" + mapped + ")">
    </#if>
    <#return mapped>
</#function>
