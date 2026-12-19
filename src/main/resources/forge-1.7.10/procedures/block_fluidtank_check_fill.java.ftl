<#-- Maximum amount of the selected fluid that can currently be inserted into a fluid handler block. -->
<#assign _fluidName = ((field$fluid == "LAVA" || field$fluid == "FLOWING_LAVA")?then("lava", "water"))>
/*@int*/(new Object() {
    public int get(World w, int x, int y, int z, int amount, ForgeDirection dir, String fluidName) {
        if (amount <= 0) {
            return 0;
        }
        net.minecraftforge.fluids.Fluid _fluid = net.minecraftforge.fluids.FluidRegistry.getFluid(fluidName);
        TileEntity _tile = w.getTileEntity(x, y, z);
        if (_fluid != null && _tile instanceof net.minecraftforge.fluids.IFluidHandler) {
            net.minecraftforge.fluids.IFluidHandler _handler = (net.minecraftforge.fluids.IFluidHandler) _tile;
            int _accepted = _handler.fill(dir, new net.minecraftforge.fluids.FluidStack(_fluid, amount), false);
            if (_accepted > 0) {
                return Math.min(amount, _accepted);
            }
        }
        return 0;
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${opt.toInt(input$amount)}, (((ForgeDirection) (${input$direction})) == null ? ForgeDirection.UNKNOWN : ((ForgeDirection) (${input$direction}))), "${_fluidName}"))
