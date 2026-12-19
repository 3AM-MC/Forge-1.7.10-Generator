<#include "mcitems.ftl">
(new Object() {
    public void set(Entity entity, ItemStack stack, int ticks) {
        if (entity == null || stack == null || stack.getItem() == null) return;
        long _now = System.currentTimeMillis() / 50L;
        try { if (entity.worldObj != null) { _now = entity.worldObj.getTotalWorldTime(); } } catch (Exception _e) { }
        String _key = "unknown#" + stack.getItemDamage();
        try { _key = String.valueOf(Item.itemRegistry.getNameForObject(stack.getItem())) + "#" + stack.getItemDamage(); } catch (Exception _e) { }
        NBTTagCompound _data = entity.getEntityData();
        net.minecraft.nbt.NBTTagList _old = _data.getTagList("MCreatorItemCooldowns", 10);
        net.minecraft.nbt.NBTTagList _new = new net.minecraft.nbt.NBTTagList();
        if (_old != null) {
            for (int _i = 0; _i < _old.tagCount(); _i++) {
                NBTTagCompound _c = _old.getCompoundTagAt(_i);
                if (_c == null) continue;
                if (_c.getString("item").equals(_key)) continue;
                if (_c.getLong("end") <= _now) continue;
                _new.appendTag(_c);
            }
        }
        if (ticks > 0) {
            NBTTagCompound _n = new NBTTagCompound();
            long _total = Math.max(1L, (long) ticks);
            _n.setString("item", _key);
            _n.setLong("end", _now + _total);
            _n.setLong("total", _total);
            _new.appendTag(_n);
        }
        _data.setTag("MCreatorItemCooldowns", _new);
    }
}).set(${input$entity}, ${mappedMCItemToItemStackCode(input$item, 1)}, (int) (${input$ticks}));