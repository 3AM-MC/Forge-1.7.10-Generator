<#--
  Forge 1.7.10 MCItem helpers.

  Mapped values use the two-column form of mappings/blocksitems.yaml:
    index 0 -> Java expression (example: Blocks.STONE#1)
    index 1 -> registry name (example: stone#1)

  Procedure inputs arrive as generated Java snippets, possibly carrying one of
  the type marker comments used by MCreator (for example /*@ItemStack*/ or
  /*@BlockState*/). Those snippets must be embedded without extra wrapping.
-->
<#--
  MCreator's FreeMarker wrapper exposes every Java String as a hash too, so
  both ?is_hash and ?is_string are true for plain generated expressions.
  Real MCItem beans are the only values that provide getUnmappedValue().
-->
<#function mcItemIsBean mappedItem>
    <#if !mappedItem?? || !mappedItem?is_hash>
        <#return false>
    </#if>
    <#if (mappedItem.getUnmappedValue)??>
        <#return true>
    </#if>
    <#return false>
</#function>

<#function mcItemRaw mappedItem>
    <#if !mappedItem??>
        <#return "">
    <#elseif mcItemIsBean(mappedItem)>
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
    <#elseif mcItemIsBean(mappedItem)>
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
    <#elseif mcItemIsBean(mappedItem)>
        <#if mcItemIsCustom(mappedItem)>
            <#return customMCItemToItemStackCode(mcItemRaw(mappedItem), amount)>
        </#if>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#assign parts = mapped?split("#")>
            <#return "new ItemStack(" + parts[0] + ", " + amount + ", " + parts[1] + ")">
        <#else>
            <#return "new ItemStack(" + mapped + ", " + amount + ")">
        </#if>
    <#elseif mappedItem?is_string>
        <#assign rawString = mappedItem?trim>
        <#if rawString?starts_with("/*@ItemStack*/")>
            <#return rawString?replace("/*@ItemStack*/", "")>
        <#elseif rawString?contains("/*@?*/")>
            <#assign outputs = rawString?keep_after("/*@?*/")?keep_before_last(")")>
            <#return rawString?keep_before("/*@?*/") + "?" + mappedMCItemToItemStackCode(outputs?keep_before("/*@:*/"), amount)
                + ":" + mappedMCItemToItemStackCode(outputs?keep_after("/*@:*/"), amount) + ")">
        <#elseif rawString?starts_with("CUSTOM:")>
            <#return customMCItemToItemStackCode(rawString, amount)>
        <#elseif rawString?starts_with("Blocks.") || rawString?starts_with("Items.") || rawString?starts_with("net.minecraft.")>
            <#if rawString?contains("#")>
                <#assign parts = rawString?split("#")>
                <#return "new ItemStack(" + parts[0] + ", " + amount + ", " + parts[1] + ")">
            <#else>
                <#return "new ItemStack(" + rawString + ", " + amount + ")">
            </#if>
        <#elseif rawString?contains("ItemStack") || rawString?starts_with("new ") || rawString?starts_with("(") || rawString?matches("^[A-Za-z_$][A-Za-z0-9_$.]*$")>
            <#return rawString>
        <#else>
            <#return "new ItemStack(" + rawString + ", " + amount + ")">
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

<#function customMCItemToItemStackCode rawCustomValue amount=1>
    <#assign rawCustom = rawCustomValue?replace("CUSTOM:", "")>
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
</#function>

<#--
  Resolves an MCItem or item expression to an Item instance expression.
-->
<#function mappedMCItemToItem mappedItem>
    <#return mappedMCItemToItemStackCode(mappedItem, 1) + ".getItem()">
</#function>

<#function mappedMCItemToRegistryName mappedItem>
    <#if mcItemIsCustom(mappedItem)>
        <#assign rawCustom = mcItemRaw(mappedItem)?replace("CUSTOM:", "")>
        <#assign element = (w.getWorkspace().getModElementByName(rawCustom?keep_before_last(".")))!"">
        <#if element?has_content>
            <#return modid + ":" + element.getRegistryName()>
        <#else>
            <#return "minecraft:air">
        </#if>
    <#else>
        <#return "minecraft:" + (mcItemMapped(mappedItem, 1)?keep_before("#"))>
    </#if>
</#function>

<#--
  Resolves a mapped block item or blockstate expression to a 1.7.10 Block expression.
  Metadata is carried separately because 1.7.10 has no BlockState objects.
-->
<#function mappedBlockToBlock mappedItem>
    <#if !mappedItem??>
        <#return "Blocks.air">
    <#elseif mcItemIsBean(mappedItem)>
        <#if mcItemIsCustom(mappedItem)>
            <#return customMCItemToBlock(mcItemRaw(mappedItem))>
        </#if>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#return mapped?keep_before("#")>
        <#elseif mapped?starts_with("Blocks.") || mapped?starts_with("net.minecraft.block.") || mapped?starts_with("com.") || mapped?starts_with("mod.")>
            <#return mapped>
        <#else>
            <#return "Blocks.air">
        </#if>
    <#elseif mappedItem?is_string>
        <#assign rawString = mappedItem?trim>
        <#if rawString?starts_with("/*@BlockState*/")>
            <#assign expr = rawString?replace("/*@BlockState*/", "")>
            <#if expr?trim?starts_with("new MCBlockState")>
                <#if expr?trim?starts_with("new MCBlockState") && expr?trim?ends_with(")")>
                    <#assign inner = expr?trim?keep_before_last(")")?keep_after("new MCBlockState(")>
                    <#if inner?contains(", ")>
                        <#return inner?keep_before_last(", ")>
                    </#if>
                </#if>
            </#if>
            <#return "(" + expr + ").getBlock()">
        <#elseif rawString?starts_with("CUSTOM:")>
            <#return customMCItemToBlock(rawString)>
        <#elseif rawString?starts_with("Blocks.") || rawString?starts_with("net.minecraft.block.")>
            <#return rawString?keep_before("#")>
        <#elseif rawString?starts_with("Items.")>
            <#return "Blocks.air">
        <#elseif rawString?starts_with("new MCBlockState") && rawString?ends_with(")")>
            <#assign inner = rawString?keep_before_last(")")?keep_after("new MCBlockState(")>
            <#if inner?contains(", ")>
                <#return inner?keep_before_last(", ")>
            </#if>
            <#return "Blocks.air">
        <#elseif rawString?starts_with("net.minecraft.") || rawString?starts_with("com.") || rawString?starts_with("mod.") || rawString?matches("^[A-Za-z_$][A-Za-z0-9_$.()]*$")>
            <#return rawString>
        <#else>
            <#return "Blocks.air">
        </#if>
    <#else>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#return mapped?keep_before("#")>
        <#elseif mapped?starts_with("Blocks.") || mapped?starts_with("net.minecraft.block.") || mapped?starts_with("com.") || mapped?starts_with("mod.")>
            <#return mapped>
        <#else>
            <#return "Blocks.air">
        </#if>
    </#if>
</#function>

<#function customMCItemToBlock rawCustomValue>
    <#assign rawCustom = rawCustomValue?replace("CUSTOM:", "")>
    <#assign elementName = rawCustom>
    <#if rawCustom?contains(".")>
        <#assign elementName = rawCustom?keep_before_last(".")>
    </#if>
    <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
    <#if element?has_content>
        <#assign typeString = element.getTypeString()>
        <#if typeString == "block">
            <#return package + ".init." + JavaModName + "Blocks." + element.getRegistryNameUpper()>
        <#elseif typeString == "plant">
            <#return package + ".init." + JavaModName + "Plants." + element.getRegistryNameUpper()>
        <#elseif typeString == "fluid">
            <#return package + ".init." + JavaModName + "Fluids." + element.getRegistryNameUpper() + "_BLOCK">
        </#if>
    </#if>
    <#return "Blocks.air">
</#function>

<#function mappedBlockToMeta mappedItem>
    <#if !mappedItem??>
        <#return "0">
    <#elseif mcItemIsBean(mappedItem)>
        <#if mcItemIsCustom(mappedItem)>
            <#return "0">
        </#if>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#assign metaValue = mapped?keep_after("#")>
            <#if metaValue == "32767">
                <#return "0">
            <#else>
                <#return metaValue>
            </#if>
        <#else>
            <#return "0">
        </#if>
    <#elseif mappedItem?is_string>
        <#assign rawString = mappedItem?trim>
        <#if rawString?starts_with("/*@BlockState*/")>
            <#assign expr = rawString?replace("/*@BlockState*/", "")>
            <#if expr?trim?starts_with("new MCBlockState") && expr?trim?ends_with(")")>
                <#assign inner = expr?trim?keep_before_last(")")?keep_after("new MCBlockState(")>
                <#if inner?contains(", ")>
                    <#return inner?keep_after_last(", ")>
                </#if>
            </#if>
            <#return "(" + expr + ").getMeta()">
        <#elseif rawString?starts_with("new MCBlockState") && rawString?ends_with(")")>
            <#assign inner = rawString?keep_before_last(")")?keep_after("new MCBlockState(")>
            <#if inner?contains(", ")>
                <#return inner?keep_after_last(", ")>
            </#if>
            <#return "0">
        <#elseif rawString?starts_with("Blocks.") && rawString?contains("#")>
            <#assign metaValue = rawString?keep_after("#")>
            <#if metaValue == "32767">
                <#return "0">
            <#else>
                <#return metaValue>
            </#if>
        <#else>
            <#return "0">
        </#if>
    <#else>
        <#assign mapped = mcItemMapped(mappedItem)>
        <#if mapped?contains("#")>
            <#assign metaValue = mapped?keep_after("#")>
            <#if metaValue == "32767">
                <#return "0">
            <#else>
                <#return metaValue>
            </#if>
        <#else>
            <#return "0">
        </#if>
    </#if>
</#function>

<#function mappedBlockToBlockStateCode mappedItem>
    <#if !mappedItem??>
        <#return "new MCBlockState(Blocks.air, 0)">
    <#elseif mcItemIsBean(mappedItem)>
        <#return "new MCBlockState(" + mappedBlockToBlock(mappedItem) + ", " + mappedBlockToMeta(mappedItem) + ")">
    <#elseif mappedItem?is_string>
        <#assign rawString = mappedItem?trim>
        <#if rawString?starts_with("/*@BlockState*/")>
            <#assign expr = rawString?replace("/*@BlockState*/", "")?trim>
            <#if expr?starts_with("new MCBlockState")>
                <#return expr>
            <#else>
                <#return "(" + expr + ")">
            </#if>
        <#elseif rawString?starts_with("new MCBlockState")>
            <#return rawString>
        <#elseif rawString?starts_with("CUSTOM:") || rawString?starts_with("Blocks.") || rawString?starts_with("net.minecraft.")>
            <#return "new MCBlockState(" + mappedBlockToBlock(rawString) + ", " + mappedBlockToMeta(rawString) + ")">
        <#else>
            <#return rawString>
        </#if>
    <#else>
        <#return "new MCBlockState(" + mappedBlockToBlock(mappedItem) + ", " + mappedBlockToMeta(mappedItem) + ")">
    </#if>
</#function>
