<#-- Stack size currently stored in one slot of a block inventory. -->
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z, int slot) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraft.inventory.IInventory) {
            net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
            if (slot >= 0 && slot < _inv.getSizeInventory()) {
                ItemStack _st = _inv.getStackInSlot(slot);
                return _st == null ? 0 : _st.stackSize;
            }
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$slotid)}))
