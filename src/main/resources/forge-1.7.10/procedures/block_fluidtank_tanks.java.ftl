<#-- Number of tanks exposed by a fluid handler block. -->
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z, ForgeDirection dir) {
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraftforge.fluids.IFluidHandler) {
            net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
            net.minecraftforge.fluids.FluidTankInfo[] _info = _handler.getTankInfo(dir);
            return _info == null ? 0 : _info.length;
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction})))))
