<#-- @formatter:off -->
<#--
  Forge 1.7.10 teleporter for a custom dimension.

  The generated portal is created directly by the portal igniter and has no
  obsidian frame, so the vanilla Teleporter search (which only recognises
  nether portal blocks and would build an obsidian portal) is replaced by a
  simple safe-surface placement. Players transferred through the generated
  portal arrive near the same horizontal coordinates in the target dimension,
  on top of the highest solid or liquid block.

  Vanilla Teleporter bookkeeping fields are not touched; only the four public
  entry points used by ServerConfigurationManager.transferPlayerToDimension
  and by the portal block are overridden.
-->
package ${package}.world.dimension;

import net.minecraft.entity.Entity;
import net.minecraft.world.Teleporter;
import net.minecraft.world.WorldServer;

public class ${name}Teleporter extends Teleporter {

    private final WorldServer worldServerInstance;

    public ${name}Teleporter(WorldServer worldServer) {
        super(worldServer);
        this.worldServerInstance = worldServer;
    }

    @Override
    public void placeInPortal(Entity entity, double x, double y, double z, float rotationYaw) {
        int targetX = (int) Math.floor(x);
        int targetZ = (int) Math.floor(z);
        int targetY = this.worldServerInstance.getTopSolidOrLiquidBlock(targetX, targetZ);
        if (targetY < 2) {
            targetY = 64;
        }
        // Stay below the build height of a 1.7.10 world (256 blocks).
        if (targetY > 250) {
            targetY = 250;
        }
        // If the top block is not a safe standing spot (for example a void
        // world without a floor), fall back to a fixed height above the void.
        if (targetY <= 1) {
            targetY = 64;
        }
        entity.setLocationAndAngles(targetX + 0.5D, targetY, targetZ + 0.5D, rotationYaw, 0.0F);
        entity.motionX = 0.0D;
        entity.motionY = 0.0D;
        entity.motionZ = 0.0D;
        entity.fallDistance = 0.0F;
    }

    @Override
    public boolean placeInExistingPortal(Entity entity, double x, double y, double z, float rotationYaw) {
        // No cached portal positions are maintained; placeInPortal places the
        // entity directly.
        return false;
    }

    @Override
    public boolean makePortal(Entity entity) {
        // The generated portal block is built by the igniter, not by teleport.
        return false;
    }

    @Override
    public void removeStalePortalLocations(long worldTime) {
        // No portal position cache is maintained by this teleporter.
    }
}
<#-- @formatter:on -->
