<#-- Applies bone meal to the block at the given position, growing it when possible. -->
{
    if (world instanceof WorldServer) {
        int _bx = (int) (${input$x});
        int _by = (int) (${input$y});
        int _bz = (int) (${input$z});
        if (net.minecraft.item.ItemDye.func_150919_a(new ItemStack(Items.dye, 1, 15), world, _bx, _by, _bz)) {
            world.playAuxSFX(2005, _bx, _by, _bz, 0);
        }
    }
}
