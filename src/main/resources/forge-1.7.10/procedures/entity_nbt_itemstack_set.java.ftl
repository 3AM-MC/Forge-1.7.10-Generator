<#include "mcitems.ftl">
<#--
  Stores an item stack, including its size, damage and own NBT, under the
  given key in the entity's persistent NBT data (<entity>.getEntityData()).
  A null or empty stack removes the key again, which reads back as an empty
  stack in entity_nbt_itemstack_get. Does nothing for a null entity or key.
-->
{
    Entity _entity = ${input$entity};
    String _name = ${input$tagName};
    ItemStack _value = ${mappedMCItemToItemStackCode(input$tagValue, 1)};
    if (_entity != null && _name != null) {
        NBTTagCompound _data = _entity.getEntityData();
        if (_data != null) {
            if (_value == null || _value.stackSize <= 0) {
                _data.removeTag(_name);
            } else {
                NBTTagCompound _tag = new NBTTagCompound();
                _value.writeToNBT(_tag);
                _data.setTag(_name, _tag);
            }
        }
    }
}
