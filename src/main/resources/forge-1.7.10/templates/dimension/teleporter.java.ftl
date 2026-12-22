<#-- @formatter:off -->
<#--
  Forge 1.7.10 teleporter for a custom dimension.

  The generated portal is created directly by the portal igniter and has no
  obsidian frame, so the vanilla Teleporter search (which only recognises
  nether portal blocks and would build an obsidian portal) is replaced by a
  landing search that checks the real blocks of the target world.

  A valid landing spot has two passable blocks for the entity (feet and head,
  never liquid, fire or portal blocks) on top of a solid support block. The
  search starts at the incoming column and walks outward in square rings, so
  tall terrain is never clamped into the ground and a spot below the bedrock
  roof of a nether style dimension is preferred over the roof itself. Normal,
  end-like and void style targets search the actual surface of each column;
  nether style targets scan downwards from the highest feet position that can
  exist below the roof (y = 125 in a 1.7.10 chunk).

  If no natural landing exists within the search radius (void worlds, ocean
  columns, gaps between floating islands or a solid column below the nether
  roof), a 3 x 3 platform with two cleared blocks of head room is built at the
  incoming column, so the entity always arrives on solid and reachable ground.

  Vanilla Teleporter bookkeeping fields are not touched; only the four public
  entry points used by ServerConfigurationManager.transferPlayerToDimension,
  its entity overload and the portal block are overridden.
-->
<#assign genType = data.worldGenType!"Normal world gen">
package ${package}.world.dimension;

import net.minecraft.block.Block;
import net.minecraft.block.material.Material;
import net.minecraft.entity.Entity;
import net.minecraft.init.Blocks;
import net.minecraft.util.ChunkCoordinates;
import net.minecraft.world.Teleporter;
import net.minecraft.world.WorldServer;

public class ${name}Teleporter extends Teleporter {

    private static final int SEARCH_RADIUS = 16;
    private static final int NETHER_ROOF_FEET_Y = 125;

    private final WorldServer worldServerInstance;

    public ${name}Teleporter(WorldServer worldServer) {
        super(worldServer);
        this.worldServerInstance = worldServer;
    }

    @Override
    public void placeInPortal(Entity entity, double x, double y, double z, float rotationYaw) {
        int targetX = (int) Math.floor(x);
        int targetZ = (int) Math.floor(z);
        ChunkCoordinates landing = this.findSafeLanding(targetX, targetZ);
        entity.setLocationAndAngles(landing.posX + 0.5D, landing.posY, landing.posZ + 0.5D, rotationYaw, 0.0F);
        entity.motionX = 0.0D;
        entity.motionY = 0.0D;
        entity.motionZ = 0.0D;
        entity.fallDistance = 0.0F;
    }

    /**
     * Returns the first safe landing spot, starting at the incoming column and
     * expanding in square rings. When no column in range is naturally safe, a
     * platform is built at the incoming column.
     */
    private ChunkCoordinates findSafeLanding(int targetX, int targetZ) {
        boolean netherStyle = this.isCustomNetherStyleTarget();
        for (int radius = 0; radius <= SEARCH_RADIUS; radius++) {
            for (int dz = -radius; dz <= radius; dz++) {
                for (int dx = -radius; dx <= radius; dx++) {
                    if (Math.max(Math.abs(dx), Math.abs(dz)) != radius) {
                        continue;
                    }
                    int candidateX = targetX + dx;
                    int candidateZ = targetZ + dz;
                    int candidateY = netherStyle
                            ? this.findNetherLandingY(candidateX, candidateZ)
                            : this.findSurfaceLandingY(candidateX, candidateZ);
                    if (candidateY > 0) {
                        return new ChunkCoordinates(candidateX, candidateY, candidateZ);
                    }
                }
            }
        }
        return this.buildFallbackLanding(targetX, targetZ, netherStyle);
    }

    /**
     * A nether style landing is only searched below the bedrock roof, whose
     * lowest possible air layer is y = 126 (feet at y = 125).
     */
    private int findNetherLandingY(int x, int z) {
        for (int y = NETHER_ROOF_FEET_Y; y >= 1; y--) {
            if (this.isSafeStandingSpot(x, y, z)) {
                return y;
            }
        }
        return -1;
    }

    private int findSurfaceLandingY(int x, int z) {
        int top = this.worldServerInstance.getTopSolidOrLiquidBlock(x, z);
        if (top >= 1 && top <= 254 && this.isSafeStandingSpot(x, top, z)) {
            return top;
        }
        return -1;
    }

    private boolean isCustomNetherStyleTarget() {
        <#if genType == "Nether like gen">
        return this.worldServerInstance.provider instanceof ${name}WorldProvider;
        <#else>
        return false;
        </#if>
    }

    private boolean isCustomEndStyleTarget() {
        <#if genType == "End like gen">
        return this.worldServerInstance.provider instanceof ${name}WorldProvider;
        <#else>
        return false;
        </#if>
    }

    private boolean isPassable(int x, int y, int z) {
        if (y < 0 || y > 255) {
            return false;
        }
        Block block = this.worldServerInstance.getBlock(x, y, z);
        Material material = block.getMaterial();
        if (material == null || material.blocksMovement() || material.isLiquid()) {
            return false;
        }
        return material != Material.fire && material != Material.portal;
    }

    private boolean isSolidSupport(int x, int y, int z) {
        if (y < 0 || y > 255) {
            return false;
        }
        Block block = this.worldServerInstance.getBlock(x, y, z);
        Material material = block.getMaterial();
        return material != null && material.blocksMovement() && !material.isLiquid();
    }

    private boolean isSafeStandingSpot(int x, int y, int z) {
        return y >= 1 && y <= 254
                && this.isPassable(x, y, z)
                && this.isPassable(x, y + 1, z)
                && this.isSolidSupport(x, y - 1, z);
    }

    /**
     * No naturally safe spot was found in range. Choose a usable height at the
     * incoming column first, then build the platform there.
     */
    private ChunkCoordinates buildFallbackLanding(int targetX, int targetZ, boolean netherStyle) {
        int landingY = netherStyle
                ? this.findNetherClearanceY(targetX, targetZ)
                : this.findSurfaceFallbackY(targetX, targetZ);
        Block platformBlock = netherStyle ? Blocks.netherrack
                : (this.isCustomEndStyleTarget() ? Blocks.end_stone : Blocks.stone);
        this.buildLandingPlatform(targetX, landingY, targetZ, platformBlock);
        return new ChunkCoordinates(targetX, landingY, targetZ);
    }

    /**
     * Highest two-block air pocket below the nether roof, or the mid-height of
     * the dimension when the whole column is solid (the platform builder then
     * clears the feet and head blocks).
     */
    private int findNetherClearanceY(int x, int z) {
        for (int y = NETHER_ROOF_FEET_Y; y >= 1; y--) {
            if (this.isPassable(x, y, z) && this.isPassable(x, y + 1, z)) {
                return y;
            }
        }
        return 64;
    }

    /**
     * Foot height for a surface fallback. Empty columns (void) use y = 64.
     * Columns whose surface is too high for two blocks below the build height
     * use y = 254: the platform builder clears the feet and head blocks and
     * supplies the support block instead of placing the entity inside terrain.
     */
    private int findSurfaceFallbackY(int x, int z) {
        int top = this.worldServerInstance.getTopSolidOrLiquidBlock(x, z);
        if (top < 1) {
            return 64;
        }
        if (top > 254) {
            return 254;
        }
        return top;
    }

    /**
     * Builds a 3 x 3 platform around the landing column: every position gets a
     * solid support block below the feet and two passable blocks above it.
     * Existing safe blocks are kept.
     */
    private void buildLandingPlatform(int centerX, int landingY, int centerZ, Block platformBlock) {
        int supportY = landingY - 1;
        for (int dz = -1; dz <= 1; dz++) {
            for (int dx = -1; dx <= 1; dx++) {
                int x = centerX + dx;
                int z = centerZ + dz;
                if (!this.isSolidSupport(x, supportY, z)) {
                    this.worldServerInstance.setBlock(x, supportY, z, platformBlock, 0, 2);
                }
                if (!this.isPassable(x, landingY, z)) {
                    this.worldServerInstance.setBlock(x, landingY, z, Blocks.air, 0, 2);
                }
                if (!this.isPassable(x, landingY + 1, z)) {
                    this.worldServerInstance.setBlock(x, landingY + 1, z, Blocks.air, 0, 2);
                }
            }
        }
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
