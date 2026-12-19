<#include "mcitems.ftl">
<#-- Checks whether the block is a source fluid block. In this version source blocks are the stationary water and lava blocks; flowing blocks and fluid levels are not represented by the block item itself. -->
(${mappedBlockToBlock(input$block)} == Blocks.water || ${mappedBlockToBlock(input$block)} == Blocks.lava)
