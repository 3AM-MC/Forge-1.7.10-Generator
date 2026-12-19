{
    Entity _ent = ${input$entity};
    _ent.setPosition(${input$x}, ${input$y}, ${input$z});
    _ent.motionX = 0;
    _ent.motionY = 0;
    _ent.motionZ = 0;
    if (_ent instanceof EntityPlayerMP) {
        ((EntityPlayerMP) _ent).playerNetServerHandler.setPlayerLocation(${input$x}, ${input$y}, ${input$z}, _ent.rotationYaw, _ent.rotationPitch);
    }
}
