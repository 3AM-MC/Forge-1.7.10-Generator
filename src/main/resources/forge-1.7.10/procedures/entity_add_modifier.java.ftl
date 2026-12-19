<#include "proc_ent_a_macros.ftl"><#assign _attr = procEntAAttr(generator.map(field$attribute, "attributes"))><#if _attr?has_content>
if (${input$entity} instanceof EntityLivingBase) {
	EntityLivingBase _modEntity = (EntityLivingBase) ${input$entity};
	net.minecraft.entity.ai.attributes.IAttributeInstance _modAttribute = _modEntity.getEntityAttribute(${_attr});
	if (_modAttribute != null) {
		net.minecraft.entity.ai.attributes.AttributeModifier _modifier = new net.minecraft.entity.ai.attributes.AttributeModifier(java.util.UUID.nameUUIDFromBytes("attribute_modifier:${field$name}".getBytes()), "${modid}:${field$name}", ${input$value}, <#if field$operation == "ADD_VALUE">0<#elseif field$operation == "ADD_MULTIPLIED_BASE">1<#else>2</#if>);
		_modifier.setSaved(<#if field$permanent == "TRUE">true<#else>false</#if>);
		if (_modAttribute.getModifier(_modifier.getID()) == null) {
			_modAttribute.applyModifier(_modifier);
		}
	}
}
<#else>
/* The selected attribute does not exist on Forge 1.7.10; no modifier was applied. */
</#if>