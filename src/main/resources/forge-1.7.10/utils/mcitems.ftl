<#--
  Forge 1.7.10 MCItem helpers.

  Mapped values use the two-column form of mappings/blocksitems.yaml:
    index 0 -> Java expression (example: Blocks.STONE#1)
    index 1 -> registry name (example: stone#1)
-->
<#function mcItemRaw mappedItem>
    <#if !mappedItem??>
        <#return "">
    <#elseif mappedItem?is_hash>
        <#assign raw = (mappedItem.getUnmappedValue())!"" >
        <#if raw?has_content>
            <#return raw>
        </#if>
        <#assign mapped = (mappedItem.getMappedValue(0))!"" >
        <#if mapped?has_content>
            <#return mapped>
        </#if>
        <#return mappedItem?string>
    <#else>
        <#return mappedItem?string>
    </#if>
</#function>

<#function mcItemMapped mappedItem index=0>
    <#if !mappedItem??>
        <#return "Items.apple">
    <#elseif mappedItem?is_hash>
        <#assign value = (mappedItem.getMappedValue(index))!"" >
        <#if value?has_content>
            <#return value>
        </#if>
        <#return (mappedItem.getUnmappedValue())!"Items.apple">
    <#else>
        <#return mappedItem?string>
    </#if>
</#function>

<#function mcItemIsCustom mappedItem>
    <#return mcItemRaw(mappedItem)?starts_with("CUSTOM:")>
</#function>

<#function mappedMCItemToItemStackCode mappedItem amount=1>
    <#if !mappedItem??>
        <#return "new ItemStack(Items.apple, " + amount + ")">
    <#elseif mcItemIsCustom(mappedItem)>
        <#assign rawCustom = mcItemRaw(mappedItem)?replace("CUSTOM:", "")>
        <#assign elementName = rawCustom>
        <#assign suffix = "">
        <#if rawCustom?contains(".")>
            <#assign elementName = rawCustom?keep_before_last(".")>
            <#assign suffix = rawCustom?keep_after_last(".")>
        </#if>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if element?has_content>
            <#assign typeString = element.getTypeString()>
            <#assign registryUpper = element.getRegistryNameUpper()>
            <#if typeString == "plant">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Plants." + registryUpper + ", " + amount + ")">
            <#elseif typeString == "block">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Blocks." + registryUpper + ", " + amount + ")">
            <#elseif typeString == "tool">
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Tools." + registryUpper + ", " + amount + ")">
            <#elseif typeString == "armor">
                <#if suffix == "body">
                    <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_CHESTPLATE, " + amount + ")">
                <#elseif suffix == "legs">
                    <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_LEGGINGS, " + amount + ")">
                <#elseif suffix == "boots">
                    <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_BOOTS, " + amount + ")">
                <#elseif suffix == "helmet">
                    <#return "new ItemStack(" + package + ".init." + JavaModName + "Armors." + registryUpper + "_HELMET, " + amount + ")">
                <#else>
                    <#return "new ItemStack(Items.apple, " + amount + ")">
                </#if>
            <#elseif typeString == "fluid">
                <#if suffix == "bucket">
                    <#return "new ItemStack(" + package + ".init." + JavaModName + "Fluids." + registryUpper + "_BUCKET, " + amount + ")">
                <#else>
                    <#return "new ItemStack(Items.apple, " + amount + ")">
                </#if>
            <#else>
                <#return "new ItemStack(" + package + ".init." + JavaModName + "Items." + registryUpper + ", " + amount + ")">
            </#if>
        <#else>
            <#return "new ItemStack(Items.apple, " + amount + ")">
        </#if>
    <#else>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#assign parts = mapped?split("#")>
            <#return "new ItemStack(" + parts[0] + ", " + amount + ", " + parts[1] + ")">
        <#else>
            <#return "new ItemStack(" + mapped + ", " + amount + ")">
        </#if>
    </#if>
</#function>
