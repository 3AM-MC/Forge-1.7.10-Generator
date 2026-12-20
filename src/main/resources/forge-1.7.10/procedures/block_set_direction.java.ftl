{
    int _x = (int) (${input$x});
    int _y = (int) (${input$y});
    int _z = (int) (${input$z});
    MCBlockState _state = new MCBlockState(world.getBlock(_x, _y, _z), world.getBlockMetadata(_x, _y, _z));
    MCBlockState _next = MCBlockState.withDirectionProperty(_state, ${input$direction});
    if (_next.getMeta() != _state.getMeta()) {
        world.setBlockMetadataWithNotify(_x, _y, _z, _next.getMeta(), 3);
    }
}
