<#include "mcitems.ftl">
if (!world.isRemote) {
    EntityFallingBlock _falling = new EntityFallingBlock(world, ${input$x}, ${input$y}, ${input$z}, ${mappedBlockToBlock(input$block)}, ${mappedBlockToMeta(input$block)});
    world.spawnEntityInWorld(_falling);
}
