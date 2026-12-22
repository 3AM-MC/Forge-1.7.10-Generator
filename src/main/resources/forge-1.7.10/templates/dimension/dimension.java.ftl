<#-- @formatter:off -->
<#--
  Forge 1.7.10 dimension (WorldProvider).

  The provider is registered at runtime by the generated @JavaModNameDimensions
  init class through DimensionManager.registerProviderType and
  DimensionManager.registerDimension. Only the fields with a real 1.7.10
  counterpart are read here; everything else is hidden by
  dimension.definition.yaml so that generated code never silently drops a
  configured behaviour.

  Mapping notes for 1.7.10:
   - worldGenType selects the vanilla chunk generator that is used by the
     generated $nameChunkGenerator (Normal -> ChunkProviderGenerate,
     Nether like -> ChunkProviderHell, End like -> ChunkProviderEnd,
     Void -> empty chunks built by the generator itself).
   - biomeProvider is replaced by the generated $nameBiomeProvider, which
     distributes the configured dimension biomes deterministically.
   - hasSkyLight maps to WorldProvider.hasNoSky (inverted).
   - imitateOverworldBehaviour maps to isSurfaceWorld() and switches off the
     dimension weather so custom worlds do not rain or thunder.
   - bedWorks is not a 1.7.10 field: beds follow canRespawnHere() in 1.7.10, so
     bedWorks is excluded from the element UI.
   - onPlayerEntersDimension / onPlayerLeavesDimension have no WorldProvider
     callback in 1.7.10 and are excluded.
   - hasFixedTime uses the vanilla celestial angle formula evaluated at
     fixedTimeValue (0..24000 ticks) instead of the raw value.
   - canRespawnHere is refused for Void generators: their chunks contain only
     air, so there is no column that could carry a spawn or respawn.
   - canCoordinateBeSpawn only accepts columns with a solid support block and
     two passable blocks above it. Surface generators check the block above the
     highest solid or liquid block; a nether style generator scans downwards
     from below the bedrock roof. getSpawnPoint() reports the matching safe
     height for the chosen spawn column, so a respawning player is not placed
     at the raw world info height (which would be inside a nether roof).
-->
<#assign genType = data.worldGenType!"Normal world gen">
package ${package}.world.dimension;

import net.minecraft.block.Block;
import net.minecraft.block.material.Material;
import net.minecraft.util.ChunkCoordinates;
import net.minecraft.util.Vec3;
import net.minecraft.world.WorldProvider;
import net.minecraft.world.chunk.Chunk;
import net.minecraft.world.chunk.IChunkProvider;

public class ${name}WorldProvider extends WorldProvider {

    @Override
    protected void registerWorldChunkManager() {
        this.worldChunkMgr = new ${name}BiomeProvider(this.worldObj.getSeed(), this.worldObj.getWorldInfo().getTerrainType());
        this.isHellWorld = ${(data.worldGenType == "Nether like gen")?c};
        this.hasNoSky = ${(!(data.hasSkyLight!false))?c};
    }

    @Override
    public IChunkProvider createChunkGenerator() {
        return new ${name}ChunkGenerator(this.worldObj, this.worldObj.getSeed());
    }

    @Override
    public String getDimensionName() {
        return "${JavaConventions.escapeStringForJava(name)}";
    }

    @Override
    public boolean canRespawnHere() {
        <#if genType == "Void gen">
        // A void generator provides no terrain to stand or respawn on; refuse
        // the option instead of reporting an unusable respawn column.
        return false;
        <#else>
        return ${(data.canRespawnHere!false)?c};
        </#if>
    }

    @Override
    public boolean isSurfaceWorld() {
        return ${(data.imitateOverworldBehaviour!false)?c};
    }

    @Override
    public boolean isSkyColored() {
        return ${(data.worldGenType != "End like gen")?c};
    }

    @Override
    public boolean canCoordinateBeSpawn(int x, int z) {
        return this.canRespawnHere() && this.findSafeSpawnY(x, z) > 0;
    }

    @Override
    public ChunkCoordinates getSpawnPoint() {
        ChunkCoordinates spawn = super.getSpawnPoint();
        if (this.canRespawnHere()) {
            int safeY = this.findSafeSpawnY(spawn.posX, spawn.posZ);
            if (safeY > 0) {
                spawn.posY = safeY;
            }
        }
        return spawn;
    }

    @Override
    public ChunkCoordinates getRandomizedSpawnPoint() {
        if (this.canRespawnHere()) {
            // Do not fuzz the verified spawn column or reset its height to the
            // top block; the stored spawn column is already a safe candidate.
            return this.getSpawnPoint();
        }
        return super.getRandomizedSpawnPoint();
    }

    <#if genType == "Nether like gen">
    /**
     * Highest foot position below the bedrock roof that has a solid support
     * block and two passable blocks above it, or -1 when none exists.
     */
    private int findSafeSpawnY(int x, int z) {
        for (int y = 125; y >= 1; y--) {
            if (this.isSafeSpawnSpot(x, y, z)) {
                return y;
            }
        }
        return -1;
    }
    <#elseif genType == "Void gen">
    private int findSafeSpawnY(int x, int z) {
        // Void chunks contain only air, so no column can hold a spawn.
        return -1;
    }
    <#else>
    /**
     * Surface generators: the block above the highest non-leaf solid or liquid
     * block is the only possible foot position of a column.
     */
    private int findSafeSpawnY(int x, int z) {
        int top = this.worldObj.getTopSolidOrLiquidBlock(x, z);
        if (top >= 1 && top <= 254 && this.isSafeSpawnSpot(x, top, z)) {
            return top;
        }
        return -1;
    }
    </#if>

    private boolean isSpawnPassable(int x, int y, int z) {
        Block block = this.worldObj.getBlock(x, y, z);
        Material material = block.getMaterial();
        if (material == null || material.blocksMovement() || material.isLiquid()) {
            return false;
        }
        return material != Material.fire && material != Material.portal;
    }

    private boolean isSpawnSupport(int x, int y, int z) {
        Block block = this.worldObj.getBlock(x, y, z);
        Material material = block.getMaterial();
        return material != null && material.blocksMovement() && !material.isLiquid();
    }

    private boolean isSafeSpawnSpot(int x, int y, int z) {
        return y >= 1 && y <= 254
                && this.isSpawnPassable(x, y, z)
                && this.isSpawnPassable(x, y + 1, z)
                && this.isSpawnSupport(x, y - 1, z);
    }

    <#if (data.coordinateScale!1) != 1>
    @Override
    public double getMovementFactor() {
        return ${data.coordinateScale?c}D;
    }
    </#if>

    <#if (data.ambientLight!0) != 0>
    @Override
    protected void generateLightBrightnessTable() {
        float ambient = ${data.ambientLight?c}F;
        for (int i = 0; i <= 15; ++i) {
            float f1 = 1.0F - (float) i / 15.0F;
            this.lightBrightnessTable[i] = (1.0F - f1) / (f1 * 3.0F + 1.0F) * (1.0F - ambient) + ambient;
        }
    }
    </#if>

    <#if !(data.imitateOverworldBehaviour!false)>
    @Override
    public void calculateInitialWeather() {
        // Custom dimensions that do not imitate the overworld stay weather-free.
    }

    @Override
    public void updateWeather() {
        // Custom dimensions that do not imitate the overworld stay weather-free.
    }

    @Override
    public boolean canDoLightning(Chunk chunk) {
        return false;
    }

    @Override
    public boolean canDoRainSnowIce(Chunk chunk) {
        return false;
    }
    </#if>

    <#if (data.hasFixedTime!false)>
    @Override
    public float calculateCelestialAngle(long worldTime, float partialTicks) {
        return super.calculateCelestialAngle((long) ${(data.fixedTimeValue!0)?c}, 0.0F);
    }
    <#elseif data.worldGenType == "Nether like gen">
    @Override
    public float calculateCelestialAngle(long worldTime, float partialTicks) {
        return 0.5F;
    }
    <#elseif data.worldGenType == "End like gen">
    @Override
    public float calculateCelestialAngle(long worldTime, float partialTicks) {
        return 0.0F;
    }
    </#if>

    @Override
    public Vec3 getFogColor(float celestialAngle, float partialTicks) {
        <#if (data.useCustomEffects!false) && data.airColor??>
        return Vec3.createVectorHelper(${(data.airColor.getRed() / 255)?c}D, ${(data.airColor.getGreen() / 255)?c}D, ${(data.airColor.getBlue() / 255)?c}D);
        <#elseif data.defaultEffects == "the_nether" || data.worldGenType == "Nether like gen">
        return Vec3.createVectorHelper(0.20000000298023224D, 0.029999999329447746D, 0.029999999329447746D);
        <#elseif data.defaultEffects == "the_end" || data.worldGenType == "End like gen">
        // Exact 1.7.10 WorldProviderEnd result: each channel is divided as
        // float, multiplied by 0.15F in float arithmetic, then widened to double.
        return Vec3.createVectorHelper(0.0941176563501358D, 0.0752941220998764D, 0.0941176563501358D);
        <#else>
        return super.getFogColor(celestialAngle, partialTicks);
        </#if>
    }

    @Override
    public boolean doesXZShowFog(int x, int z) {
        return ${((data.hasFog!false) || data.worldGenType == "Nether like gen")?c};
    }

    @Override
    public float getCloudHeight() {
        <#if (data.hasClouds!false)>
        return ${(data.cloudHeight!192)?c}F;
        <#else>
        return Float.NaN;
        </#if>
    }
}
<#-- @formatter:on -->
