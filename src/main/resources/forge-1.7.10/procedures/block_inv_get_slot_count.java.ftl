<#-- Number of slots in the inventory of the block at the given position. -->
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraft.inventory.IInventory) {
            net.minecraft.inventory.IInventory _inv = (net.minecraft.inventory.IInventory) _tile;
            return _inv.getSizeInventory();
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z})))
