<#-- Drains up to the given amount of fluid from a fluid handler block. -->
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    int _amount = ${opt.toInt(input$amount)};
    ForgeDirection _dir = (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction})));
    if (_amount > 0 && _tile instanceof net.minecraftforge.fluids.IFluidHandler) {
        net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
        net.minecraftforge.fluids.FluidStack _drained = _handler.drain(_dir, _amount, true);
        if (_drained != null && _drained.amount > 0) {
            _tile.markDirty();
        }
    }
}
