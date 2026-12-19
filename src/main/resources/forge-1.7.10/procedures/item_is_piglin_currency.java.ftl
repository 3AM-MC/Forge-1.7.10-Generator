<#include "mcitems.ftl">
((new Object() {
    public boolean check(ItemStack stack) {
        return stack != null && stack.getItem() == Items.gold_ingot;
    }
}).check(${mappedMCItemToItemStackCode(input$item, 1)}))