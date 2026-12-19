(new Object() {
    public void set(World w, int x, int y, int z, String name, String value) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile == null || name == null) return;
        NBTTagCompound _nbt = new NBTTagCompound();
        _tile.writeToNBT(_nbt);
        _nbt.setString(name, value == null ? "" : value);
        _tile.readFromNBT(_nbt);
        _tile.markDirty();
        w.markBlockForUpdate(x, y, z);
    }
}).set(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$tagName}, ${input$tagValue});