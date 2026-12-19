<#-- Maximum amount of fluid that can currently be drained from a fluid handler block. -->
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z, int amount, ForgeDirection dir) {
        if (amount <= 0) {
            return 0;
        }
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_tile instanceof net.minecraftforge.fluids.IFluidHandler) {
            net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
            net.minecraftforge.fluids.FluidStack _drained = _handler.drain(dir, amount, false);
            if (_drained != null && _drained.amount > 0) {
                return Math.min(amount, _drained.amount);
            }
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$amount)}, (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction})))))
