<#-- Copy of the item stack stored in one slot of a block inventory, or no item. -->
/*@ItemStack*/(new Object() {
    public ItemStack get(World w, int x, int y, int z, int slot) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraft.inventory.IInventory) {
            net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
            if (slot >= 0 && slot < _inv.getSizeInventory()) {
                ItemStack _st = _inv.getStackInSlot(slot);
                return _st == null ? null : _st.copy();
            }
        }
        return null;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$slotid)}))
