<#include "mcitems.ftl">
/*@int*/((new Object() {
    public int get(ItemStack stack, Enchantment enchantment) {
        return stack == null || enchantment == null ? 0 : net.minecraft.enchantment.EnchantmentHelper.getEnchantmentLevel(enchantment.effectId, stack);
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${generator.map(field$enhancement, "enchantments")}))