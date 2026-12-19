<#--
  Stores the given text under the key in the entity's persistent NBT data
  (<entity>.getEntityData()). Does nothing for a null entity or key.
-->
{
    Entity _entity = ${input$entity};
    String _name = ${input$tagName};
    if (_entity != null && _name != null) {
        NBTTagCompound _data = _entity.getEntityData();
        if (_data != null) {
            _data.setString(_name, ${input$tagValue});
        }
    }
}
