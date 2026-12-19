<#include "mcitems.ftl">
/*@int*/((new Object() {
    public int get(ItemStack stack) {
        return stack == null ? 0 : net.minecraft.tileentity.TileEntityFurnace.getItemBurnTime(stack);
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))