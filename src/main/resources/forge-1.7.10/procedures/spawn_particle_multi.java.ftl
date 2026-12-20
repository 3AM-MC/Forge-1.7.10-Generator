<#assign particleRaw = field$particle?string>
<#if particleRaw?starts_with("CUSTOM:")>
<#assign customParticleName = particleRaw?keep_after("CUSTOM:")>
if (world.isRemote) {
    for (int _customParticleIndex = 0; _customParticleIndex < (int) (${input$count}); _customParticleIndex++) {
        double _customParticleX = ${input$x} + (world.rand.nextDouble() - 0.5D) * ${input$dx};
        double _customParticleY = ${input$y} + (world.rand.nextDouble() - 0.5D) * ${input$dy};
        double _customParticleZ = ${input$z} + (world.rand.nextDouble() - 0.5D) * ${input$dz};
        double _customParticleSpeed = ${input$speed};
        ${package}.init.${JavaModName}Particles.spawnCustomParticle("${customParticleName}", world, _customParticleX, _customParticleY, _customParticleZ, (world.rand.nextDouble() - 0.5D) * _customParticleSpeed, (world.rand.nextDouble() - 0.5D) * _customParticleSpeed, (world.rand.nextDouble() - 0.5D) * _customParticleSpeed);
    }
}
<#else>
<#assign particleName = generator.map(field$particle, "particles")!"smoke">
if (world instanceof WorldServer) {
    ((WorldServer) world).func_147487_a("${particleName}", ${input$x}, ${input$y}, ${input$z}, (int) (${input$count}), ${input$dx}, ${input$dy}, ${input$dz}, ${input$speed});
}
</#if>
