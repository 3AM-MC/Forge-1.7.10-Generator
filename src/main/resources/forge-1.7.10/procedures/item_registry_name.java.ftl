<#include "mcitems.ftl">
((new Object() {
    public String get(ItemStack stack) {
        if (stack == null || stack.getItem() == null) return "";
        try {
            String _name = Item.itemRegistry.getNameForObject(stack.getItem());
            return _name == null ? "" : _name;
        } catch (Exception _e) {
            return "";
        }
    }
}).get(${mappedMCItemToItemStackCode(input$item, 1)}))