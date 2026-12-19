<#-- Runs the action for every entity inside the given box (corners are inclusive block positions). -->
{
    for (Object _o : world.getEntitiesWithinAABBExcludingEntity(${input$exclude}, net.minecraft.util.AxisAlignedBB.getBoundingBox((double) (${input$x1}), (double) (${input$y1}), (double) (${input$z1}), (double) (${input$x2}), (double) (${input$y2}), (double) (${input$z2})))) {
        Entity entityiterator = (Entity) _o;
        ${statement$foreach}
    }
}
