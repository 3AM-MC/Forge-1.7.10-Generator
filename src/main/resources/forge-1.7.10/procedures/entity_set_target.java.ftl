if (${input$entity} instanceof EntityLiving) {
    ((EntityLiving) ${input$entity}).setAttackTarget(<#if input$sourceentity == "null">null<#else>(${input$sourceentity} instanceof EntityLivingBase ? (EntityLivingBase) ${input$sourceentity} : null)</#if>);
}
