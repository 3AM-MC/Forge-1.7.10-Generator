<#include "mcitems.ftl">
(new Object() {
    public void set(World w, int x, int y, int z, String name, ItemStack value) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile == null || name == null) return;
        NBTTagCompound _nbt = new NBTTagCompound();
        _tile.writeToNBT(_nbt);
        if (value == null) {
            _nbt.removeTag(name);
        } else {
            NBTTagCompound _v = new NBTTagCompound();
            value.writeToNBT(_v);
            _nbt.setTag(name, _v);
        }
        _tile.readFromNBT(_nbt);
        _tile.markDirty();
        w.markBlockForUpdate(x, y, z);
    }
}).set(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${input$tagName}, ${mappedMCItemToItemStackCode(input$tagValue, 1)});