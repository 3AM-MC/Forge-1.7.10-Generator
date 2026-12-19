/*@ItemStack*/((new Object() {
    public ItemStack make(int potionId, int meta) {
        ItemStack _stack = new ItemStack(Items.potionitem, 1, meta);
        if (potionId > 0 && potionId < Potion.potionTypes.length && Potion.potionTypes[potionId] != null) {
            NBTTagCompound _tag = new NBTTagCompound();
            net.minecraft.nbt.NBTTagList _fx = new net.minecraft.nbt.NBTTagList();
            _fx.appendTag(new PotionEffect(potionId, 3600, 0).writeCustomPotionEffectToNBT(new NBTTagCompound()));
            _tag.setTag("CustomPotionEffects", _fx);
            _stack.setTagCompound(_tag);
        }
        return _stack;
    }
}).make(${generator.map(field$potion, "potions")}, <#if field$type == "POTION">0<#else>16384</#if>))