<#-- Returns the registry id under which the entity type is registered, or an empty string. -->
<#assign _registryName = "(new Object() {\n\tpublic String get(Entity _entity) {\n\t\tif (_entity == null) {\n\t\t\treturn \"\";\n\t\t}\n\t\tString _name = net.minecraft.entity.EntityList.getEntityString(_entity);\n\t\treturn _name == null ? \"\" : _name;\n\t}\n}.get(" + input$entity + "))">
${_registryName}
