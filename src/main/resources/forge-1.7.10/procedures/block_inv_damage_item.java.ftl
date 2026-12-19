<#-- Damages the item stack in one slot of a block inventory, consuming it when it breaks. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    if (_tile instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        int _slot = ${opt.toInt(input$slotid)};
        int _amount = ${opt.toInt(input$amount)};
        if (_amount > 0 && _slot >= 0 && _slot < _inv.getSizeInventory()) {
            ItemStack _st = _inv.getStackInSlot(_slot);
            if (_st != null && _st.stackSize > 0 && _st.isItemStackDamageable()) {
                if (_st.attemptDamageItem(_amount, new Random())) {
                    _st.stackSize--;
                    _st.setItemDamage(0);
                }
                _inv.setInventorySlotContents(_slot, _st.stackSize <= 0 ? null : _st);
                _inv.markDirty();
            }
        }
    }
}
