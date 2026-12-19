/*@ItemStack*/(new Object() {
    public ItemStack get(World w, int x, int y, int z, String name) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile == null || name == null) return null;
        NBTTagCompound _nbt = new NBTTagCompound();
        _tile.writeToNBT(_nbt);
        NBTTagCompound _c = _nbt.getCompoundTag(name);
        if (_c == null || _c.hasNoTags()) return null;
        return ItemStack.loadItemStackFromNBT(_c);
    }
}).get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$tagName})