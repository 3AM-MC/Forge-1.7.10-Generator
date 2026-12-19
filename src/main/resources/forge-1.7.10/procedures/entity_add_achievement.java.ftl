<#include "proc_ent_a_macros.ftl">
<#assign _achField = procEntAAch(generator.map(field$achievement, "achievements"))><#if _achField?has_content>if (${input$entity} instanceof EntityPlayer) {
	((EntityPlayer) ${input$entity}).triggerAchievement(net.minecraft.stats.AchievementList.${_achField});
}
</#if>