((new Object() {
    public String get(World w, int x, int y, int z, String name) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile == null || name == null) return "";
        NBTTagCompound _nbt = new NBTTagCompound();
        _tile.writeToNBT(_nbt);
        return _nbt.getString(name);
    }
}).get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$tagName}))