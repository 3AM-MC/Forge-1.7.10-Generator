<#-- Inserts up to the given amount of the selected fluid into a fluid handler block. -->
<#assign _fluidName = ((field$fluid == "LAVA" || field$fluid == "FLOWING_LAVA")?then("lava", "water"))>
{
    TileEntity _tile = world.getTileEntity((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
    int _amount = ${opt.toInt(input$amount)};
    ForgeDirection _dir = (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction})));
    net.minecraftforge.fluids.Fluid _fluid = net.minecraftforge.fluids.FluidRegistry.getFluid("${_fluidName}");
    if (_fluid != null && _amount > 0 && _tile instanceof net.minecraftforge.fluids.IFluidHandler) {
        net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
        int _filled = _handler.fill(_dir, new net.minecraftforge.fluids.FluidStack(_fluid, _amount), true);
        if (_filled > 0) {
            _tile.markDirty();
        }
    }
}
