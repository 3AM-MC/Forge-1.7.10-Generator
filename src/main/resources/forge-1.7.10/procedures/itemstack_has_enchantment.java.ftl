<#include "mcitems.ftl">
((new Object() {
    public boolean check(ItemStack stack, Enchantment enchantment) {
        return stack != null && enchantment != null && net.minecraft.enchantment.EnchantmentHelper.getEnchantmentLevel(enchantment.effectId, stack) > 0;
    }
}).check(${mappedMCItemToItemStackCode(input$item, 1)}, ${generator.map(field$enhancement, "enchantments")}))