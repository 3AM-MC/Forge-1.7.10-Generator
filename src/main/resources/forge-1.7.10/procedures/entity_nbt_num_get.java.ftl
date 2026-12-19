<#--
  Reads the number stored under the given key in the entity's persistent NBT
  data (<entity>.getEntityData()) as a double. Missing keys and non-numeric
  values read as 0; a null entity or key reads as 0 as well.
-->
((new Object() {
    public double get(Entity entity, String name) {
        if (entity == null || name == null) return 0.0;
        NBTTagCompound _data = entity.getEntityData();
        return _data != null ? _data.getDouble(name) : 0.0;
    }
}).get(${input$entity}, ${input$tagName}))
