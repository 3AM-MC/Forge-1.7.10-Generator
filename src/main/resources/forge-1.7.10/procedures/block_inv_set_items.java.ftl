<#include "mcitems.ftl">
<#-- Replaces the content of one slot of a block inventory. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    if (_tile instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        int _slot = ${opt.toInt(input$slotid)};
        int _amount = ${opt.toInt(input$amount)};
        if (_slot >= 0 && _slot < _inv.getSizeInventory()) {
            if (_amount <= 0) {
                _inv.setInventorySlotContents(_slot, null);
            } else {
                ItemStack _setstack = ${mappedMCItemToItemStackCode(input$item, 1)}.copy();
                _setstack.stackSize = _amount;
                _inv.setInventorySlotContents(_slot, _setstack);
            }
            _inv.markDirty();
        }
    }
}
