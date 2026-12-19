<#include "mcitems.ftl">
/*@ItemStack*/((new Object() {
    public ItemStack enchant(World w, ItemStack stack, int levels) {
        if (stack == null || stack.getItem() == null) return stack;
        ItemStack _out = stack.copy();
        Random _rand = (w != null && w.rand != null) ? w.rand : new Random();
        try { net.minecraft.enchantment.EnchantmentHelper.addRandomEnchantment(_rand, _out, Math.max(1, levels)); } catch (Exception _e) { }
        return _out;
    }
}).enchant(world, ${mappedMCItemToItemStackCode(input$item, 1)}, (int) (${input$levels})))