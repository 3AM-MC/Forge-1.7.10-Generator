<#include "mcitems.ftl">
if (!world.isRemote) {
    EntityItem _item = new EntityItem(world, ${input$x}, ${input$y}, ${input$z}, ${mappedMCItemToItemStackCode(input$block, 1)});
    _item.delayBeforeCanPickup = (int) (${input$pickUpDelay});
    <#if (field$despawn!"TRUE") == "FALSE">
    _item.setNoDespawn();
    </#if>
    world.spawnEntityInWorld(_item);
}
