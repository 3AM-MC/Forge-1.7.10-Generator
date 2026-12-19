<#-- Stops the current pathfinding task of a mob. -->
if (${input$entity} instanceof EntityLiving) {
	((EntityLiving) ${input$entity}).getNavigator().clearPathEntity();
}
