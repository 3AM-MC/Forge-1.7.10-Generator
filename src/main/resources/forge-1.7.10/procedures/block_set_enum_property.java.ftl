{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    int _next = MCBlockState.metaForEnumValue(String.valueOf(${input$value}));
    if (_next >= 0 && _next != world.getBlockMetadata(_x, _y, _z)) {
        world.setBlockMetadataWithNotify(_x, _y, _z, _next, 3);
        world.updateLightByType(EnumSkyBlock.Block, _x, _y, _z);
    }
}
