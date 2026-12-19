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
-->
package ${package}.world.dimension;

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
        return ${(data.canRespawnHere!false)?c};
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
        return false;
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
        return Vec3.createVectorHelper(0.10000000149011612D, 0.08000000566244125D, 0.10000000149011612D);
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
