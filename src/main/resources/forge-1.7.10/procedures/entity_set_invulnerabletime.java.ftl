<#-- Sets the remaining hurt invulnerability time (in ticks) of the entity. -->
if (${input$entity} != null) {
	${input$entity}.hurtResistantTime = ${opt.toInt(input$invulnerableTime)};
}
