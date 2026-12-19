<#include "proc_ent_a_macros.ftl">
<#assign _attr = procEntAAttr(generator.map(field$attribute, "attributes"))>
<#if _attr?has_content>
if (${input$entity} instanceof EntityLivingBase) {
	net.minecraft.entity.ai.attributes.IAttributeInstance _baseAttr = ((EntityLivingBase) ${input$entity}).getEntityAttribute(${_attr});
	if (_baseAttr != null) {
		_baseAttr.setBaseValue(${input$value});
	}
}
<#else>
/* The selected attribute does not exist on Forge 1.7.10; the base value was not changed. */
</#if>
