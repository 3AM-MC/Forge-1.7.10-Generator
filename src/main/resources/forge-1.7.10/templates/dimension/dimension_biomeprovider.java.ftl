<#-- @formatter:off -->
<#--
  Forge 1.7.10 world chunk manager for a custom dimension.

  WorldChunkManager in 1.7.10 is built around GenLayer objects that produce the
  vanilla overworld climate layout. A custom dimension that should contain only
  the configured biomes therefore replaces the accessor methods with a simple,
  deterministic distribution over the configured biome list (the same hash used
  by the MCreator 1.12.2 generator: chunkX * 31 + chunkZ * 17 modulo the number
  of biomes). Every array based method is overridden so the private GenLayer
  fields of the superclass are never touched.
-->
<#assign dimensionBiomes = data.biomesInDimension![]>
package ${package}.world.dimension;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;
import net.minecraft.world.ChunkPosition;
import net.minecraft.world.WorldType;
import net.minecraft.world.biome.BiomeGenBase;
import net.minecraft.world.biome.WorldChunkManager;

public class ${name}BiomeProvider extends WorldChunkManager {

    private static final BiomeGenBase[] CONFIGURED_BIOMES = new BiomeGenBase[] {
        <#list dimensionBiomes as biome>
        ${biome}<#sep>,</#list>
    };

    private static final BiomeGenBase[] DEFAULT_BIOMES = new BiomeGenBase[] {
        <#if data.worldGenType == "Nether like gen">BiomeGenBase.hell<#elseif data.worldGenType == "End like gen">BiomeGenBase.sky<#else>BiomeGenBase.plains</#if>
    };

    private final BiomeGenBase[] biomes;

    public ${name}BiomeProvider(long seed, WorldType worldType) {
        super();
        this.biomes = CONFIGURED_BIOMES.length == 0 ? DEFAULT_BIOMES : CONFIGURED_BIOMES;
    }

    private BiomeGenBase biomeAt(int x, int z) {
        int index = ((x >> 4) * 31 + (z >> 4) * 17) % this.biomes.length;
        if (index < 0) {
            index += this.biomes.length;
        }
        return this.biomes[index];
    }

    @Override
    public List getBiomesToSpawnIn() {
        List<BiomeGenBase> spawnBiomes = new ArrayList<BiomeGenBase>();
        for (BiomeGenBase biome : this.biomes) {
            spawnBiomes.add(biome);
        }
        return spawnBiomes;
    }

    @Override
    public BiomeGenBase getBiomeGenAt(int x, int z) {
        return this.biomeAt(x, z);
    }

    @Override
    public float[] getRainfall(float[] listToReuse, int x, int z, int width, int length) {
        if (listToReuse == null || listToReuse.length < width * length) {
            listToReuse = new float[width * length];
        }
        for (int dz = 0; dz < length; dz++) {
            for (int dx = 0; dx < width; dx++) {
                BiomeGenBase biome = this.biomeAt(x + dx, z + dz);
                float rainfall = biome.getIntRainfall() / 65536.0F;
                if (rainfall > 1.0F) {
                    rainfall = 1.0F;
                }
                listToReuse[dx + dz * width] = rainfall;
            }
        }
        return listToReuse;
    }

    @Override
    public BiomeGenBase[] getBiomesForGeneration(BiomeGenBase[] biomesForGeneration, int x, int z, int width, int height) {
        return this.fillBiomes(biomesForGeneration, x, z, width, height);
    }

    @Override
    public BiomeGenBase[] loadBlockGeneratorData(BiomeGenBase[] biomes, int x, int z, int width, int height) {
        return this.fillBiomes(biomes, x, z, width, height);
    }

    @Override
    public BiomeGenBase[] getBiomeGenAt(BiomeGenBase[] biomes, int x, int z, int width, int length, boolean cacheFlag) {
        return this.fillBiomes(biomes, x, z, width, length);
    }

    private BiomeGenBase[] fillBiomes(BiomeGenBase[] biomes, int x, int z, int width, int height) {
        if (biomes == null || biomes.length < width * height) {
            biomes = new BiomeGenBase[width * height];
        }
        for (int dz = 0; dz < height; dz++) {
            for (int dx = 0; dx < width; dx++) {
                biomes[dx + dz * width] = this.biomeAt(x + dx, z + dz);
            }
        }
        return biomes;
    }

    @Override
    public boolean areBiomesViable(int x, int z, int radius, List allowed) {
        for (int dz = z - radius; dz <= z + radius; dz += 4) {
            for (int dx = x - radius; dx <= x + radius; dx += 4) {
                if (!allowed.contains(this.biomeAt(dx, dz))) {
                    return false;
                }
            }
        }
        return true;
    }

    @Override
    public ChunkPosition findBiomePosition(int x, int z, int range, List biomes, Random random) {
        if (biomes == null) {
            return null;
        }
        // Sample on the same 4-block grid as the vanilla WorldChunkManager and
        // keep only positions whose biome is in the allowed list. The first
        // match is kept until nextInt(count + 1) picks a later one, which is
        // the reservoir sampling that gives every match equal probability.
        int minChunkX = (x - range) >> 2;
        int minChunkZ = (z - range) >> 2;
        int maxChunkX = (x + range) >> 2;
        int maxChunkZ = (z + range) >> 2;
        ChunkPosition position = null;
        int matches = 0;
        for (int chunkZ = minChunkZ; chunkZ <= maxChunkZ; chunkZ++) {
            for (int chunkX = minChunkX; chunkX <= maxChunkX; chunkX++) {
                int candidateX = chunkX << 2;
                int candidateZ = chunkZ << 2;
                if (biomes.contains(this.biomeAt(candidateX, candidateZ))) {
                    if (position == null || random.nextInt(matches + 1) == 0) {
                        position = new ChunkPosition(candidateX, 0, candidateZ);
                    }
                    ++matches;
                }
            }
        }
        return position;
    }

    @Override
    public void cleanupCache() {
        // No per-instance biome cache is used; biomeAt is a pure function.
    }
}
<#-- @formatter:on -->
