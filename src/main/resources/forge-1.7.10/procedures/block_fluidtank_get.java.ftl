<#-- Amount of fluid currently stored in the given tank of a fluid handler block. -->
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z, int tank, ForgeDirection dir) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraftforge.fluids.IFluidHandler) {
            net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
            net.minecraftforge.fluids.FluidTankInfo[] _info = _handler.getTankInfo(dir);
            if (_info != null && tank >= 0 && tank < _info.length) {
                net.minecraftforge.fluids.FluidStack _stack = _info[tank].fluid;
                return _stack == null ? 0 : _stack.amount;
            }
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$tank)}, (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction})))))
