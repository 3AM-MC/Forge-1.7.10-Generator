<#include "mcitems.ftl">
((new Object() {
    public double get(ItemStack stack, String name) {
        return stack != null && name != null && stack.hasTagCompound() ? stack.getTagCompound().getDouble(name) : 0.0;
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${input$tagName}))