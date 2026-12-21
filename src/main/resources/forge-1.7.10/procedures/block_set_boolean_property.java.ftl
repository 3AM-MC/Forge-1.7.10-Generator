{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    int _old = world.getBlockMetadata(_x, _y, _z);
    boolean _value = ${input$value};
    int _next = _value ? (_old | 1) : (_old & ~1);
    if (_next != _old) {
        world.setBlockMetadataWithNotify(_x, _y, _z, _next, 3);
        world.updateLightByType(EnumSkyBlock.Block, _x, _y, _z);
    }
}
