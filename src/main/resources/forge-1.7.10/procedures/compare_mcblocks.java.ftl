<#include "mcitems.ftl">
<#assign _a = mappedBlockToBlockStateCode(input$a)>
<#assign _b = mappedBlockToBlockStateCode(input$b)>
((new Object() {
    public boolean isEqual(Object a, Object b) {
        if (a == b) return true;
        if (!(a instanceof MCBlockState) || !(b instanceof MCBlockState)) return false;
        MCBlockState _a = (MCBlockState) a;
        MCBlockState _b = (MCBlockState) b;
        return _a.getBlock() == _b.getBlock() && _a.getMeta() == _b.getMeta();
    }
}).isEqual(${_a}, ${_b}))
