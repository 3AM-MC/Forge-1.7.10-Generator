<#include "mcitems.ftl">
<#-- Filled bucket of the given fluid block, or no item when the block is not a fluid. -->
/*@ItemStack*/(new Object() {
    public ItemStack get(Block _block) {
        if (_block == null) {
            return null;
        }
        if (_block == Blocks.water || _block == Blocks.flowing_water) {
            return new ItemStack(Items.water_bucket);
        }
        if (_block == Blocks.lava || _block == Blocks.flowing_lava) {
            return new ItemStack(Items.lava_bucket);
        }
        net.minecraftforge.fluids.Fluid _fluid = net.minecraftforge.fluids.FluidRegistry.lookupFluidForBlock(_block);
        if (_fluid != null) {
            ItemStack _filled = net.minecraftforge.fluids.FluidContainerRegistry.fillFluidContainer(new net.minecraftforge.fluids.FluidStack(_fluid, net.minecraftforge.fluids.FluidContainerRegistry.BUCKET_VOLUME), new ItemStack(Items.bucket));
            if (_filled != null) {
                return _filled;
            }
        }
        return null;
    }
}.get(${mappedBlockToBlock(input$block)}))
