<#include "proc_ent_a_macros.ftl">
<#assign _attr = procEntAAttr(generator.map(field$attribute, "attributes"))>
<#if _attr?has_content>
if (${input$entity} instanceof EntityLivingBase) {
	EntityLivingBase _rmEntity = (EntityLivingBase) ${input$entity};
	net.minecraft.entity.ai.attributes.IAttributeInstance _rmAttribute = _rmEntity.getEntityAttribute(${_attr});
	if (_rmAttribute != null) {
		java.util.UUID _rmId = java.util.UUID.nameUUIDFromBytes("attribute_modifier:${field$name}".getBytes());
		net.minecraft.entity.ai.attributes.AttributeModifier _rmModifier = _rmAttribute.getModifier(_rmId);
		if (_rmModifier != null) {
			_rmAttribute.removeModifier(_rmModifier);
		}
	}
}
<#else>
/* The selected attribute does not exist on Forge 1.7.10; no modifier was removed. */
</#if>
