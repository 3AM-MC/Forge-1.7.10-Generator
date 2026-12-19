<#include "mcitems.ftl">
/*@ItemStack*/((new Object() {
    public ItemStack get(ItemStack stack, int slot) {
        if (stack == null || stack.getItem() == null || !(stack.getItem() instanceof net.minecraft.inventory.IInventory)) return null;
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) stack.getItem();
        if (slot < 0 || slot >= _inv.getSizeInventory()) return null;
        ItemStack _s = _inv.getStackInSlot(slot);
        return _s == null ? null : _s.copy();
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${opt.toInt(input$slotid)}))