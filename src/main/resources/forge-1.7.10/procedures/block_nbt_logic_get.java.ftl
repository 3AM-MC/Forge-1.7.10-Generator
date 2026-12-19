((new Object() {
    public boolean get(World w, int x, int y, int z, String name) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile == null || name == null) return false;
        NBTTagCompound _nbt = new NBTTagCompound();
        _tile.writeToNBT(_nbt);
        return _nbt.getBoolean(name);
    }
}).get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$tagName}))