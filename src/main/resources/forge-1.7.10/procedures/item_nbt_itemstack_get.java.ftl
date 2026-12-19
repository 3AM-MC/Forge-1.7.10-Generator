<#include "mcitems.ftl">
/*@ItemStack*/(new Object() {
    public ItemStack get(ItemStack stack, String name) {
        if (stack == null || name == null || !stack.hasTagCompound()) return null;
        NBTTagCompound _c = stack.getTagCompound().getCompoundTag(name);
        if (_c == null || _c.hasNoTags()) return null;
        return ItemStack.loadItemStackFromNBT(_c);
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}, ${input$tagName})