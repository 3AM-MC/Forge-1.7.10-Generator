<#include "mcitems.ftl">
/*@int*/((new Object() {
    public int get(ItemStack stack) {
        if (stack != null && stack.getItem() instanceof ItemFood) return ((ItemFood) stack.getItem()).func_150905_g(stack);
        return 0;
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))