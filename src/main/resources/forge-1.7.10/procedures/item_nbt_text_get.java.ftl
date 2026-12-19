<#include "mcitems.ftl">
((new Object() {
    public String get(ItemStack stack, String name) {
        return stack != null && name != null && stack.hasTagCompound() ? stack.getTagCompound().getString(name) : "";
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${input$tagName}))