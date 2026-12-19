<#include "mcitems.ftl">
((new Object() {
    public boolean can(ItemStack stack) {
        return stack != null && net.minecraft.item.crafting.FurnaceRecipes.smelting().getSmeltingResult(stack) != null;
    }
}).can(${mappedMCItemToItemStackCode(input$item, 1)}))