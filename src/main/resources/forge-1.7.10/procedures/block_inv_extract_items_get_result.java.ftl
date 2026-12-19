<#-- Removes up to the given amount from one slot and returns the removed stack. When simulated, nothing is changed. -->
/*@ItemStack*/(new Object() {
    public ItemStack extract(World w, int x, int y, int z, int slot, int amount, boolean simulate) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (!(_tile instanceof net.minecraft.inventory.IInventory) || amount <= 0) {
            return null;
        }
        net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
        if (slot < 0 || slot >= _inv.getSizeInventory()) {
            return null;
        }
        ItemStack _st = _inv.getStackInSlot(slot);
        if (_st == null || _st.stackSize <= 0) {
            return null;
        }
        int _toRemove = Math.min(amount, _st.stackSize);
        ItemStack _result = _st.copy();
        _result.stackSize = _toRemove;
        if (!simulate) {
            _inv.decrStackSize(slot, _toRemove);
            _inv.markDirty();
        }
        return _result;
    }
}.extract(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$slotid)}, ${opt.toInt(input$amount)}, ${field$simulated?lower_case}))
