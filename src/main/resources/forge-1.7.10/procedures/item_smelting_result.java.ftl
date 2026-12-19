<#include "mcitems.ftl">
/*@ItemStack*/((new Object() {
    public ItemStack get(ItemStack stack) {
        if (stack == null) return null;
        ItemStack _r = net.minecraft.item.crafting.FurnaceRecipes.smelting().getSmeltingResult(stack);
        return _r == null ? null : _r.copy();
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))