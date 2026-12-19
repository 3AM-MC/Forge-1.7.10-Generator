<#-- Clears one slot of a block inventory. Slots are zero-based. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    if (_tile instanceof net.minecraft.inventory.IInventory) {
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        int _slot = ${opt.toInt(input$slotid)};
        if (_slot >= 0 && _slot < _inv.getSizeInventory()) {
            _inv.setInventorySlotContents(_slot, null);
            _inv.markDirty();
        }
    }
}
