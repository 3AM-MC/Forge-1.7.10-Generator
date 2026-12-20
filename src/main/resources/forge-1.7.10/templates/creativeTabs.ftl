<#--
  Resolves the creative tab used by an element.

  Forge 1.7.10 stores one default tab on Item/Block. Elements with multiple
  selected tabs additionally override getSubItems to expose the stack in each
  selected tab.
-->
<#function creativeTabValue tabs defaultTab="CreativeTabs.tabMisc">
    <#if !tabs?has_content>
        <#return defaultTab>
    </#if>

    <#assign tab = tabs?first>
    <#assign raw = tab.getUnmappedValue()>

    <#if !raw?has_content || raw == "No creative tab entry">
        <#return defaultTab>
    <#elseif raw?starts_with("CUSTOM:")>
        <#assign customTabName = raw?replace("CUSTOM:", "", "f")>
        <#--
          A converted workspace can keep a reference to a creative tab that was
          deleted in a later editing session. Only reference the generated tab
          field when the workspace still contains that tab element.
        -->
        <#assign existingTab = (w.getWorkspace().getModElementByName(customTabName))!"">
        <#if existingTab?has_content>
            <#return package + ".init." + JavaModName + "Tabs.TAB_" + existingTab.getRegistryNameUpper()>
        <#else>
            <#return defaultTab>
        </#if>
    <#else>
        <#return generator.map(raw, "tabs")>
    </#if>
</#function>
