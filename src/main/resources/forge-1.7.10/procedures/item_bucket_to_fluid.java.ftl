<#include "mcitems.ftl">
/*@BlockState*/(new Object() {
    public MCBlockState get(ItemStack stack) {
        if (stack == null || stack.getItem() == null) return new MCBlockState(Blocks.air, 0);
        String _name = null;
        try { _name = Item.itemRegistry.getNameForObject(stack.getItem()); } catch (Exception _e) { _name = null; }
        if (_name != null && _name.endsWith("_bucket")) {
            String _target = _name.substring(0, _name.length() - 7);
            try {
                Object _o = Block.blockRegistry.getObject(_target);
                if (_o instanceof Block) return new MCBlockState((Block) _o, 0);
            } catch (Exception _e) { }
        }
        return new MCBlockState(Blocks.air, 0);
    }
}).get(${mappedMCItemToItemStackCode(input$source, 1)})