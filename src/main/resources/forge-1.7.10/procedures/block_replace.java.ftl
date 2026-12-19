<#include "mcitems.ftl">
<#assign _keepNbt = (field$nbt!"FALSE") == "TRUE">
{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    <#if _keepNbt>
    TileEntity _oldTe = world.getTileEntity(_x, _y, _z);
    NBTTagCompound _nbt = null;
    if (_oldTe != null) {
        _nbt = new NBTTagCompound();
        _oldTe.writeToNBT(_nbt);
    }
    </#if>
    world.setBlock(_x, _y, _z, ${mappedBlockToBlock(input$block)}, ${mappedBlockToMeta(input$block)}, 3);
    <#if _keepNbt>
    if (_nbt != null) {
        TileEntity _newTe = world.getTileEntity(_x, _y, _z);
        if (_newTe != null) {
            _newTe.readFromNBT(_nbt);
        }
    }
    </#if>
}
