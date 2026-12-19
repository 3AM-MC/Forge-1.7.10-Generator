<#include "mcitems.ftl">
<#-- Checks whether the given amount of an item fits into one slot of a block inventory. -->
(new Object() {
    public boolean can(World w, int x, int y, int z, int slot, int amount, ItemStack stack) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (!(_tile instanceof net.minecraft.inventory.IInventory) || stack == null) {
            return false;
        }
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        if (slot < 0 || slot >= _inv.getSizeInventory()) {
            return false;
        }
        if (!_inv.isItemValidForSlot(slot, stack)) {
            return false;
        }
        if (amount <= 0) {
            return true;
        }
        int _limit = Math.min(_inv.getInventoryStackLimit(), stack.getMaxStackSize());
        ItemStack _existing = _inv.getStackInSlot(slot);
        if (_existing == null) {
            return amount <= _limit;
        }
        if (!_existing.isItemEqual(stack) || !ItemStack.areItemStackTagsEqual(_existing, stack)) {
            return false;
        }
        return _existing.stackSize + amount <= Math.min(_limit, _existing.getMaxStackSize());
    }
}.can(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$slotid)}, ${opt.toInt(input$amount)}, ${mappedMCItemToItemStackCode(input$item, 1)}))
