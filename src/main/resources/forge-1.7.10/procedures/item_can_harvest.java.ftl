<#include "mcitems.ftl">
((new Object() {
    public boolean can(ItemStack stack, Block block) {
        return stack != null && stack.getItem() != null && block != null && stack.getItem().canHarvestBlock(block, stack);
    }
}).can(${mappedMCItemToItemStackCode(input$item, 1)}, ${mappedBlockToBlock(input$block)}))