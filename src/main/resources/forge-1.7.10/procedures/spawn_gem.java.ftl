<#include "mcitems.ftl">
<#-- A converted procedure may compute the stack dynamically. If that lookup
     yields null, spawning an EntityItem with the null stack crashes the game. -->
if (!world.isRemote && ${mappedMCItemToItemStackCode(input$block, 1)} != null) {
    EntityItem _item = new EntityItem(world, ${input$x}, ${input$y}, ${input$z}, ${mappedMCItemToItemStackCode(input$block, 1)});
    _item.delayBeforeCanPickup = (int) (${input$pickUpDelay});
    <#if (field$despawn!"TRUE") == "FALSE">
    _item.setNoDespawn();
    </#if>
    world.spawnEntityInWorld(_item);
}
