<#-- @formatter:off -->
<#--
  Forge 1.7.10 chunk generator for a custom dimension.

  worldGenType selects the terrain generator:
   - Normal world gen  -> vanilla ChunkProviderGenerate (overworld terrain);
     the configured biome provider supplies the biomes of the dimension.
   - Nether like gen   -> vanilla ChunkProviderHell.
   - End like gen      -> vanilla ChunkProviderEnd.
   - Void gen          -> empty chunks built here: no terrain, just air and the
     biome data taken from the dimension's biome provider.

  Every IChunkProvider method is implemented explicitly so the class never
  relies on obfuscated member names of the vanilla generators.
-->
<#assign genType = data.worldGenType!"Normal world gen">
package ${package}.world.dimension;

import java.util.List;
import net.minecraft.block.Block;
import net.minecraft.entity.EnumCreatureType;
import net.minecraft.util.IProgressUpdate;
import net.minecraft.world.ChunkPosition;
import net.minecraft.world.World;
import net.minecraft.world.chunk.Chunk;
import net.minecraft.world.chunk.IChunkProvider;
import net.minecraft.world.gen.ChunkProviderEnd;
import net.minecraft.world.gen.ChunkProviderGenerate;
import net.minecraft.world.gen.ChunkProviderHell;

public class ${name}ChunkGenerator implements IChunkProvider {

    private final World worldObj;
    private final IChunkProvider delegate;
<#if genType == "Void gen">
    /** Seed of the dimension, kept for parity with the vanilla providers. */
    @SuppressWarnings("unused")
    private final long seed;
</#if>

    public ${name}ChunkGenerator(World world, long seed) {
        this.worldObj = world;
<#if genType == "Nether like gen">
        this.delegate = new ChunkProviderHell(world, seed);
<#elseif genType == "End like gen">
        this.delegate = new ChunkProviderEnd(world, seed);
<#elseif genType == "Void gen">
        this.delegate = null;
        this.seed = seed;
<#else>
        this.delegate = new ChunkProviderGenerate(world, seed, world.getWorldInfo().isMapFeaturesEnabled());
</#if>
    }

    @Override
    public boolean chunkExists(int x, int z) {
<#if genType == "Void gen">
        return true;
<#else>
        return this.delegate.chunkExists(x, z);
</#if>
    }

    @Override
    public Chunk provideChunk(int x, int z) {
<#if genType == "Void gen">
        // 16 x 16 x 128 blocks of air, with the biome ids of this dimension.
        Block[] blocks = new Block[32768];
        byte[] metadata = new byte[32768];
        Chunk chunk = new Chunk(this.worldObj, blocks, metadata, x, z);
        byte[] biomes = chunk.getBiomeArray();
        for (int i = 0; i < biomes.length; i++) {
            int blockX = (x << 4) + (i & 15);
            int blockZ = (z << 4) + (i >> 4);
            biomes[i] = (byte) (this.worldObj.getBiomeGenForCoords(blockX, blockZ).biomeID & 255);
        }
        chunk.generateSkylightMap();
        return chunk;
<#else>
        return this.delegate.provideChunk(x, z);
</#if>
    }

    @Override
    public Chunk loadChunk(int x, int z) {
<#if genType == "Void gen">
        return this.provideChunk(x, z);
<#else>
        return this.delegate.loadChunk(x, z);
</#if>
    }

    @Override
    public void populate(IChunkProvider provider, int x, int z) {
<#if genType != "Void gen">
        this.delegate.populate(provider, x, z);
</#if>
    }

    @Override
    public boolean saveChunks(boolean saveAll, IProgressUpdate progress) {
<#if genType == "Void gen">
        return true;
<#else>
        return this.delegate.saveChunks(saveAll, progress);
</#if>
    }

    @Override
    public boolean unloadQueuedChunks() {
<#if genType == "Void gen">
        return false;
<#else>
        return this.delegate.unloadQueuedChunks();
</#if>
    }

    @Override
    public boolean canSave() {
<#if genType == "Void gen">
        return true;
<#else>
        return this.delegate.canSave();
</#if>
    }

    @Override
    public String makeString() {
        return "${JavaConventions.escapeStringForJava(name)}ChunkGenerator";
    }

    @Override
    public List getPossibleCreatures(EnumCreatureType type, int x, int y, int z) {
<#if genType == "Void gen">
        return this.worldObj.getBiomeGenForCoords(x, z).getSpawnableList(type);
<#else>
        return this.delegate.getPossibleCreatures(type, x, y, z);
</#if>
    }

    @Override
    public ChunkPosition func_147416_a(World world, String structureName, int x, int y, int z) {
<#if genType == "Void gen">
        return null;
<#else>
        return this.delegate.func_147416_a(world, structureName, x, y, z);
</#if>
    }

    @Override
    public int getLoadedChunkCount() {
<#if genType == "Void gen">
        return 0;
<#else>
        return this.delegate.getLoadedChunkCount();
</#if>
    }

    @Override
    public void recreateStructures(int x, int z) {
<#if genType != "Void gen">
        this.delegate.recreateStructures(x, z);
</#if>
    }

    @Override
    public void saveExtraData() {
<#if genType != "Void gen">
        this.delegate.saveExtraData();
</#if>
    }
}
<#-- @formatter:on -->
