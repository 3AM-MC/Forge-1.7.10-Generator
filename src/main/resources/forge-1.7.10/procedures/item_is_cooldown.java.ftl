<#include "mcitems.ftl">
((new Object() {
    public boolean check(Entity entity, ItemStack stack) {
        if (entity == null || stack == null || stack.getItem() == null) return false;
        long _now = System.currentTimeMillis() / 50L;
        try { if (entity.worldObj != null) { _now = entity.worldObj.getTotalWorldTime(); } } catch (Exception _e) { }
        String _key = "unknown#" + stack.getItemDamage();
        try { _key = String.valueOf(Item.itemRegistry.getNameForObject(stack.getItem())) + "#" + stack.getItemDamage(); } catch (Exception _e) { }
        net.minecraft.nbt.NBTTagList _old = entity.getEntityData().getTagList("MCreatorItemCooldowns", 10);
        if (_old != null) {
            for (int _i = 0; _i < _old.tagCount(); _i++) {
                NBTTagCompound _c = _old.getCompoundTagAt(_i);
                if (_c != null && _c.getString("item").equals(_key) && _c.getLong("end") > _now) return true;
            }
        }
        return false;
    }
}).check(${input$entity}, ${mappedMCItemToItemStackCode(input$item, 1)}))