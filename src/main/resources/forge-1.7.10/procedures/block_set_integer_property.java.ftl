{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    int _raw = (int) (${input$value});
    int _next = _raw < 0 ? 0 : (_raw > 15 ? 15 : _raw);
    if (_next != world.getBlockMetadata(_x, _y, _z)) {
        world.setBlockMetadataWithNotify(_x, _y, _z, _next, 3);
        world.updateLightByType(EnumSkyBlock.Block, _x, _y, _z);
    }
}
