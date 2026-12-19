<#include "mcitems.ftl">
/*@float*/((new Object() {
    public float get(ItemStack stack) {
        if (stack != null && stack.getItem() instanceof ItemFood) return ((ItemFood) stack.getItem()).func_150906_h(stack);
        return 0.0F;
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))