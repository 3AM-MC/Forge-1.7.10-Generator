<#include "mcitems.ftl">
<#assign _itcls = generator.map(field$item_type, "itemtypes")><#if _itcls == "0"><#assign _itcls = "java.lang.annotation.Annotation"></#if>
((new Object() {
    public boolean check(ItemStack stack) {
        return stack != null && stack.getItem() != null && stack.getItem() instanceof ${_itcls};
    }
}).check(${mappedMCItemToItemStackCode(input$item, 1)}))