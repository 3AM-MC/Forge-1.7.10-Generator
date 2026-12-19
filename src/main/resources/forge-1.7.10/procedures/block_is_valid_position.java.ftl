<#include "mcitems.ftl">
<#-- Checks whether the block can be placed and stay at the given position. -->
(new Object() {
    public boolean can(World w, Block _block, int x, int y, int z) {
        if (_block == null) {
            return false;
        }
        return _block.canPlaceBlockAt(w, x, y, z) && _block.canBlockStay(w, x, y, z);
    }
}.can(world, ${mappedBlockToBlock(input$block)}, (int) (${input$x}), (int) (${input$y}), (int) (${input$z})))
