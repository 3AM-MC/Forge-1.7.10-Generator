<#-- Removes up to the given amount of items from one slot of a block inventory. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    if (_tile instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        int _slot = ${opt.toInt(input$slotid)};
        int _amount = ${opt.toInt(input$amount)};
        if (_amount > 0 && _slot >= 0 && _slot < _inv.getSizeInventory()) {
            _inv.decrStackSize(_slot, _amount);
            _inv.markDirty();
        }
    }
}
