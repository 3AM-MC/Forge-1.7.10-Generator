<#include "mcitems.ftl">
<#--
  Reads the item stack stored under the given key in the entity's persistent
  NBT data (<entity>.getEntityData(), Forge 1.7.10's equivalent of the modern
  persistent data compound). The stack is serialized with ItemStack.writeToNBT,
  so its size, damage and custom NBT are restored as well. Returns an empty
  stack (null) when the entity or key is null, the key is missing or not a
  compound, or the stored data does not describe a valid item stack.
-->
/*@ItemStack*/(new Object() {
    public ItemStack get(Entity entity, String name) {
        if (entity == null || name == null) return null;
        NBTTagCompound _data = entity.getEntityData();
        if (_data == null || !_data.hasKey(name, 10)) return null;
        NBTTagCompound _tag = _data.getCompoundTag(name);
        if (_tag == null || _tag.hasNoTags()) return null;
        ItemStack _stack = ItemStack.loadItemStackFromNBT(_tag);
        return _stack != null && _stack.stackSize > 0 ? _stack : null;
    }
}).get(${input$entity}, ${input$tagName})
