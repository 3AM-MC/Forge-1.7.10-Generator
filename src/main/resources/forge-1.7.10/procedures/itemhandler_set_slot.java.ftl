<#include "mcitems.ftl">
{
    ItemStack _isc = ${mappedMCItemToItemStackCode(input$item, 1)};
    final int _sltid = ${opt.toInt(input$slotid)};
    ItemStack _src = ${mappedMCItemToItemStackCode(input$slotitem, 1)};
    final ItemStack _setstack = _src == null ? null : _src.copy();
    if (_setstack != null) {
        _setstack.stackSize = ${opt.toInt(input$amount)};
    }
    if (_isc != null && _isc.getItem() instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _isc.getItem();
        if (_sltid >= 0 && _sltid < _inv.getSizeInventory()) {
            _inv.setInventorySlotContents(_sltid, _setstack);
            _inv.markDirty();
        }
    }
}