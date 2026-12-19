<#--
  Reads the text stored under the given key in the entity's persistent NBT data
  (<entity>.getEntityData()). Missing keys and non-text values read as an empty
  string; a null entity or key reads as an empty string as well.
-->
((new Object() {
    public String get(Entity entity, String name) {
        if (entity == null || name == null) return "";
        NBTTagCompound _data = entity.getEntityData();
        return _data != null ? _data.getString(name) : "";
    }
}).get(${input$entity}, ${input$tagName}))
