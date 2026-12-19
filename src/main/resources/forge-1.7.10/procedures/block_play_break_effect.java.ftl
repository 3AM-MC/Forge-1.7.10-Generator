<#include "mcitems.ftl">
world.playAuxSFX(2001, (int) (${input$x}), (int) (${input$y}), (int) (${input$z}), Block.getIdFromBlock(${mappedBlockToBlock(input$block)}) + (${mappedBlockToMeta(input$block)} << 12));
