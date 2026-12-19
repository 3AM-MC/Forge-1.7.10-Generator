<#include "mcitems.ftl">
((new Object() {
    public boolean can(ItemStack stack, DamageSource source) {
        if (stack == null || stack.getItem() == null || source == null) return false;
        return stack.isItemStackDamageable();
    }
}).can(${mappedMCItemToItemStackCode(input$item, 1)}, ${input$damagesource}))