<#include "mcitems.ftl">
((new Object() {
    public boolean can(ItemStack toRepair, ItemStack repair) {
        return toRepair != null && repair != null && toRepair.getItem() != null && repair.getItem() != null && toRepair.getItem().getIsRepairable(toRepair, repair);
    }
}).can(${mappedMCItemToItemStackCode(input$item, 1)}, ${mappedMCItemToItemStackCode(input$repairitem, 1)}))