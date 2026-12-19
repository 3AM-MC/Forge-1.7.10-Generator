<#-- Best-effort horizontal/vertical facing of the block at the given position, derived from block type and metadata. -->
(new Object() {
    public ForgeDirection get(World w, int x, int y, int z) {
        Block _b = w.getBlock(x, y, z);
        int _m = w.getBlockMetadata(x, y, z);
        if (_b instanceof net.minecraft.block.BlockRotatedPillar) {
            int _axis = _m & 12;
            if (_axis == 4) {
                return ForgeDirection.EAST;
            }
            if (_axis == 8) {
                return ForgeDirection.SOUTH;
            }
            return ForgeDirection.UP;
        }
        if (_b instanceof net.minecraft.block.BlockStairs) {
            switch (_m & 3) {
                case 0:
                    return ForgeDirection.EAST;
                case 1:
                    return ForgeDirection.WEST;
                case 2:
                    return ForgeDirection.SOUTH;
                default:
                    return ForgeDirection.NORTH;
            }
        }
        if (_b instanceof net.minecraft.block.BlockDirectional) {
            switch (_m & 3) {
                case 0:
                    return ForgeDirection.SOUTH;
                case 1:
                    return ForgeDirection.WEST;
                case 2:
                    return ForgeDirection.NORTH;
                default:
                    return ForgeDirection.EAST;
            }
        }
        if (_b instanceof net.minecraft.block.BlockPistonBase || _b instanceof net.minecraft.block.BlockPistonExtension) {
            switch (_m & 7) {
                case 0:
                    return ForgeDirection.DOWN;
                case 1:
                    return ForgeDirection.UP;
                case 2:
                    return ForgeDirection.NORTH;
                case 3:
                    return ForgeDirection.SOUTH;
                case 4:
                    return ForgeDirection.WEST;
                case 5:
                    return ForgeDirection.EAST;
                default:
                    return ForgeDirection.NORTH;
            }
        }
        switch (_m) {
            case 2:
                return ForgeDirection.NORTH;
            case 3:
                return ForgeDirection.SOUTH;
            case 4:
                return ForgeDirection.WEST;
            case 5:
                return ForgeDirection.EAST;
            default:
                return ForgeDirection.NORTH;
        }
    }
}.get(world, (int) (${input$x}), (int) (${input$y}), (int) (${input$z})))
