{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    net.minecraft.block.Block _block = world.getBlock(_x, _y, _z);
    int _old = world.getBlockMetadata(_x, _y, _z);
    boolean _value = ${input$value};
    int _next = MCBlockState.setProperty(_block, _old, ${input$property}, Boolean.valueOf(_value));
    if (_next != _old) {
        world.setBlockMetadataWithNotify(_x, _y, _z, _next, 3);
        world.updateLightByType(EnumSkyBlock.Block, _x, _y, _z);
        world.func_147451_t(_x, _y, _z);
        world.markBlockForUpdate(_x, _y, _z);
    }
}
