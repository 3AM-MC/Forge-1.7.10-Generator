<#assign entityClass = generator.map(field$entity, "entities")!"EntityZombie">
if (!world.isRemote) {
    Entity _spawned = new ${entityClass}(world);
    _spawned.setLocationAndAngles(${input$x}, ${input$y}, ${input$z}, world.rand.nextFloat() * 360F, 0);
    world.spawnEntityInWorld(_spawned);
}
