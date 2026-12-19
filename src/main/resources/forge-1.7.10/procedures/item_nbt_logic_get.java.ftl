<#include "mcitems.ftl">
((new Object() {
    public boolean get(ItemStack stack, String name) {
        return stack != null && name != null && stack.hasTagCompound() && stack.getTagCompound().getBoolean(name);
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${input$tagName}))