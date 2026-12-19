<#-- @formatter:off -->
<#--
  Forge 1.7.10 portal block for a custom dimension.

  The generated portal is frameless: the portal igniter creates the 2 x 3
  portal blocks directly, so the vanilla neighbour check (which would delete
  any BlockPortal without a complete obsidian frame) is disabled. Walking into
  the portal sends the entity to the linked custom dimension, and walking into
  a portal of the custom dimension sends it back to the overworld.

  block metadata: 1 = portal plane spans the X axis, 2 = portal plane spans
  the Z axis (same convention as net.minecraft.block.BlockPortal).
-->
<#assign portalLight = ((data.portalLuminance!0) / 15.0)?c>
package ${package}.block;

import net.minecraft.block.Block;
import net.minecraft.block.BlockPortal;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayerMP;
import net.minecraft.server.MinecraftServer;
import net.minecraft.world.World;
import net.minecraft.world.WorldServer;
import ${package}.init.${JavaModName}Dimensions;
import ${package}.world.dimension.${name}Teleporter;

public class ${name}PortalBlock extends BlockPortal {

    public ${name}PortalBlock() {
        super();
        this.setHardness(-1.0F);
        this.setStepSound(soundTypeGlass);
        this.setBlockName("${modid}.${registryname}_portal");
        this.setLightLevel(${portalLight}F);
    }

    @Override
    public void onNeighborBlockChange(World world, int x, int y, int z, Block neighbor) {
        // The generated portal has no obsidian frame to validate.
    }

    /**
     * Builds a 2 x 3 portal whose bottom-left block is (x, y, z).
     * When alongX is true the portal spans the X axis, otherwise the Z axis.
     * Returns false (and changes nothing) if any of the six blocks is occupied.
     */
    public boolean portalSpawn(World world, int x, int y, int z, boolean alongX) {
        if (world.isRemote) {
            return false;
        }
        for (int width = 0; width < 2; width++) {
            for (int height = 0; height < 3; height++) {
                int bx = alongX ? x + width : x;
                int bz = alongX ? z : z + width;
                int by = y + height;
                if (by < 1 || by > 254) {
                    return false;
                }
                if (!world.isAirBlock(bx, by, bz) && !world.getBlock(bx, by, bz).isReplaceable(world, bx, by, bz)) {
                    return false;
                }
            }
        }
        int metadata = alongX ? 1 : 2;
        for (int width = 0; width < 2; width++) {
            for (int height = 0; height < 3; height++) {
                int bx = alongX ? x + width : x;
                int bz = alongX ? z : z + width;
                world.setBlock(bx, y + height, bz, this, metadata, 3);
            }
        }
        return true;
    }

    @Override
    public void onEntityCollidedWithBlock(World world, int x, int y, int z, Entity entity) {
        if (world.isRemote || entity == null) {
            return;
        }
        if (entity.ridingEntity != null || entity.riddenByEntity != null) {
            return;
        }
        if (entity.timeUntilPortal > 0) {
            return;
        }
        int targetDimension = entity.dimension == ${JavaModName}Dimensions.${registryname?upper_case} ? 0 : ${JavaModName}Dimensions.${registryname?upper_case};
        entity.timeUntilPortal = entity.getPortalCooldown();

        if (entity instanceof EntityPlayerMP) {
            EntityPlayerMP player = (EntityPlayerMP) entity;
            MinecraftServer server = MinecraftServer.getServer();
            WorldServer targetWorld = server.worldServerForDimension(targetDimension);
            server.getConfigurationManager().transferPlayerToDimension(player, targetDimension,
                    new ${name}Teleporter(targetWorld));
        } else {
            entity.travelToDimension(targetDimension);
        }
    }
}
<#-- @formatter:on -->
