<#-- Forge 1.7.10 has no per-player spawn point; the world spawn point is moved instead. -->
if (${input$entity} != null && ${input$entity}.worldObj != null && !${input$entity}.worldObj.isRemote) {
	${input$entity}.worldObj.setSpawnLocation((int) (${input$x}), (int) (${input$y}), (int) (${input$z}));
}
