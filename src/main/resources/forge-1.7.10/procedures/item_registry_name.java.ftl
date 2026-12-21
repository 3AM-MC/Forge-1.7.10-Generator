<#include "mcitems.ftl">
((new Object() {
    public String get(ItemStack stack) {
        if (stack == null || stack.getItem() == null) return "minecraft:air";
        try {
            String _name = Item.itemRegistry.getNameForObject(stack.getItem());
            return _name == null ? "minecraft:air" : _name;
        } catch (Exception _e) {
            return "minecraft:air";
        }
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))
