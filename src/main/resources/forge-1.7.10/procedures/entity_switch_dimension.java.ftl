<#-- Moves the entity to the selected dimension using the vanilla travelToDimension logic. -->
<#assign _dimension = generator.map(field$dimension, "dimensions")>
if (${input$entity} != null && ${input$entity}.worldObj != null && !${input$entity}.worldObj.isRemote && ${input$entity}.dimension != ${_dimension}) {
	${input$entity}.travelToDimension(${_dimension});
}
