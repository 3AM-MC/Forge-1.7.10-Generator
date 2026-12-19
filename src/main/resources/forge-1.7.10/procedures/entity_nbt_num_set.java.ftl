<#--
  Stores the given number under the key in the entity's persistent NBT data
  (<entity>.getEntityData()) as a double. Does nothing for a null entity or key.
-->
{
    Entity _entity = ${input$entity};
    String _name = ${input$tagName};
    if (_entity != null && _name != null) {
        NBTTagCompound _data = _entity.getEntityData();
        if (_data != null) {
            _data.setDouble(_name, ${input$tagValue});
        }
    }
}
