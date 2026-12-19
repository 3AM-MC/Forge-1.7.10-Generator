<#include "mcitems.ftl">
<#if input$block??>
world.setBlock((int) (${input$x}), (int) (${input$y}), (int) (${input$z}), ${mappedBlockToBlock(input$block)}, ${mappedBlockToMeta(input$block)}, 3);
<#else>
/* block_add: input block was not provided */
</#if>
