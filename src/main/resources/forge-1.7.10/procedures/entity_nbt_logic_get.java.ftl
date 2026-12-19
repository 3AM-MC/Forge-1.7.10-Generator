<#--
  Reads the Boolean stored under the given key in the entity's persistent NBT
  data (<entity>.getEntityData()). Missing keys and non-Boolean values read as
  false; a null entity or key reads as false as well.
-->
((new Object() {
    public boolean get(Entity entity, String name) {
        if (entity == null || name == null) return false;
        NBTTagCompound _data = entity.getEntityData();
        return _data != null && _data.getBoolean(name);
    }
}).get(${input$entity}, ${input$tagName}))
