<#include "mcitems.ftl">
<#-- Inserts items into one slot; returns the remaining amount that did not fit. -->
/*@int*/(new Object() {
    public int insert(World w, int x, int y, int z, int slot, int amount, ItemStack stack, boolean simulate) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (!(_tile instanceof net.minecraft.inventory.IInventory) || stack == null || amount <= 0) {
            return amount > 0 ? amount : 0;
        }
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        if (slot < 0 || slot >= _inv.getSizeInventory() || !_inv.isItemValidForSlot(slot, stack)) {
            return amount;
        }
        int _limit = Math.min(_inv.getInventoryStackLimit(), stack.getMaxStackSize());
        ItemStack _existing = _inv.getStackInSlot(slot);
        if (_existing == null) {
            int _toInsert = Math.min(amount, _limit);
            if (!simulate && _toInsert > 0) {
                ItemStack _placed = stack.copy();
                _placed.stackSize = _toInsert;
                _inv.setInventorySlotContents(slot, _placed);
                _inv.markDirty();
            }
            return amount - _toInsert;
        }
        if (!_existing.isItemEqual(stack) || !ItemStack.areItemStackTagsEqual(_existing, stack)) {
            return amount;
        }
        int _room = Math.min(_limit, _existing.getMaxStackSize()) - _existing.stackSize;
        if (_room < 0) {
            _room = 0;
        }
        int _toInsert = Math.min(amount, _room);
        if (!simulate && _toInsert > 0) {
            _existing.stackSize += _toInsert;
            _inv.setInventorySlotContents(slot, _existing);
            _inv.markDirty();
        }
        return amount - _toInsert;
    }
}.insert(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$slotid)}, ${opt.toInt(input$amount)}, ${mappedMCItemToItemStackCode(input$item, 1)}, ${field$simulated?lower_case}))
