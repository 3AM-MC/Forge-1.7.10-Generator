<#include "mcitems.ftl">
((new Object() {
    public boolean check(ItemStack stack) {
        return stack != null && stack.getItem() != null && stack.isItemEnchanted();
    }
}).check(${mappedMCItemToItemStackCode(input$item, 1)}))