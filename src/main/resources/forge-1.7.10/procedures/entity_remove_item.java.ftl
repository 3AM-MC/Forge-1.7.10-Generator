<#include "mcitems.ftl">
if (${input$entity} instanceof EntityPlayer) {
    ItemStack _item = ${mappedMCItemToItemStackCode(input$item, 1)};
    int _amount = (int) (${input$amount});
    InventoryPlayer _inv = ((EntityPlayer) ${input$entity}).inventory;
    if (_item != null) {
        for (int _i = _inv.getSizeInventory() - 1; _i >= 0 && _amount > 0; _i--) {
            ItemStack _s = _inv.getStackInSlot(_i);
            if (_s != null && _s.getItem() == _item.getItem() && _s.getItemDamage() == _item.getItemDamage()) {
                int _take = Math.min(_amount, _s.stackSize);
                _s.stackSize -= _take;
                _amount -= _take;
                if (_s.stackSize <= 0) {
                    _inv.setInventorySlotContents(_i, null);
                }
            }
        }
        _inv.markDirty();
    }
}
