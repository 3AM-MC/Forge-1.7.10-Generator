<#include "mcitems.ftl">
/*@float*/((new Object() {
    public float get(Entity entity, ItemStack stack) {
        if (entity == null || stack == null || stack.getItem() == null) return 0.0F;
        long _now = System.currentTimeMillis() / 50L;
        try { if (entity.worldObj != null) { _now = entity.worldObj.getTotalWorldTime(); } } catch (Exception _e) { }
        String _key = "unknown#" + stack.getItemDamage();
        try { _key = String.valueOf(Item.itemRegistry.getNameForObject(stack.getItem())) + "#" + stack.getItemDamage(); } catch (Exception _e) { }
        net.minecraft.nbt.NBTTagList _old = entity.getEntityData().getTagList("MCreatorItemCooldowns", 10);
        if (_old != null) {
            for (int _i = 0; _i < _old.tagCount(); _i++) {
                NBTTagCompound _c = _old.getCompoundTagAt(_i);
                if (_c == null || !_c.getString("item").equals(_key)) continue;
                long _remain = _c.getLong("end") - _now;
                long _total = Math.max(1L, _c.getLong("total"));
                if (_remain <= 0) return 0.0F;
                return (float) (Math.min(_remain, _total) * 100.0 / (double) _total);
            }
        }
        return 0.0F;
    }
}).get(${input$entity}, ${mappedMCItemToItemStackCode(input$item, 1)}))