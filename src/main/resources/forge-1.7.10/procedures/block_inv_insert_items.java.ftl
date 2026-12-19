<#include "mcitems.ftl">
<#-- Inserts as many of the given items as possible into one slot of a block inventory. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    if (_tile instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        int _slot = ${opt.toInt(input$slotid)};
        int _amount = ${opt.toInt(input$amount)};
        ItemStack _stack = ${mappedMCItemToItemStackCode(input$item, 1)};
        if (_stack != null && _amount > 0 && _slot >= 0 && _slot < _inv.getSizeInventory() && _inv.isItemValidForSlot(_slot, _stack)) {
            int _limit = Math.min(_inv.getInventoryStackLimit(), _stack.getMaxStackSize());
            ItemStack _existing = _inv.getStackInSlot(_slot);
            if (_existing == null) {
                int _toInsert = Math.min(_amount, _limit);
                if (_toInsert > 0) {
                    ItemStack _placed = _stack.copy();
                    _placed.stackSize = _toInsert;
                    _inv.setInventorySlotContents(_slot, _placed);
                    _inv.markDirty();
                }
            } else if (_existing.isItemEqual(_stack) && ItemStack.areItemStackTagsEqual(_existing, _stack)) {
                int _room = Math.min(_limit, _existing.getMaxStackSize()) - _existing.stackSize;
                if (_room > 0) {
                    int _toInsert = Math.min(_amount, _room);
                    _existing.stackSize += _toInsert;
                    _inv.setInventorySlotContents(_slot, _existing);
                    _inv.markDirty();
                }
            }
        }
    }
}
