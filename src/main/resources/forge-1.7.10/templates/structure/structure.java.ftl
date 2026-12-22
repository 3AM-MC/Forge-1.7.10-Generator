<#-- @formatter:off -->
<#--
  Forge 1.7.10 structure generator.

  MCreator 2026.3 structures are NBT templates placed through the modern
  worldgen JSON system. Forge 1.7.10 has neither a structure template manager
  nor a data-driven structure registry, so this backend loads the same .nbt
  template from the mod assets at runtime and stamps its blocks into the
  world from a plain IWorldGenerator:

    - spacing / separation: deterministic region grid (at most one structure
      per spacing x spacing chunk region, offset inside the region so that the
      minimum distance between two structure origins is respected)
    - restrictionBiomes: biome filter at the structure origin
    - useStartHeight + startHeightMin/startHeightMax: explicit Y range,
      otherwise the structure origin is placed at the top solid block
    - the template is read from assets/<namespace>/structures/<name>.nbt
      (the generator's structures_dir setting copies workspace structure files
      there); palette names are mapped to 1.7.10 blocks and metadata

  Not available on 1.7.10: terrain adaptation (beard/encapsulation), jigsaw
  pools, structure void handling beyond skipping unknown palette entries,
  block entity NBT (chests stay empty, signs stay blank), entity records, and
  block state properties other than stairs facing/half, log axis, slab type
  and chest facing. Air/void palette entries are not placed, so the structure
  is an add-only stamp instead of carving air into terrain.
-->
<#include "/proc_worldgen_xml.ftl">
<#include "/proc_worldgen_structure_map.ftl">
<#assign _rawStructure = ((data.structure!"")?trim)>
<#assign _structureName = _rawStructure?remove_ending(".nbt")?remove_beginning("structures/")>
<#if !_structureName?has_content>
    <#stop "A structure template (.nbt) must be selected for the 1.7.10 structure element">
</#if>
<#if _structureName?contains(":")>
    <#assign _structureDomain = _structureName?keep_before(":")>
    <#assign _structurePath = _structureName?keep_after(":")>
<#else>
    <#assign _structureDomain = modid>
    <#assign _structurePath = _structureName>
</#if>
<#assign _spacing = (data.spacing!5)>
<#assign _separation = (data.separation!2)>
<#assign _useStartHeight = (data.useStartHeight!false)>
<#assign _startMin = (data.startHeightMin!0)>
<#assign _startMax = (data.startHeightMax!128)>
<#assign _biomes = []>
<#if (data.restrictionBiomes)??>
    <#assign _biomes = w.filterBrokenReferences(data.restrictionBiomes)>
</#if>
<#assign _biomeExprs = wgBiomeExprs(_biomes)>
<#assign _hasCustomBiome = _biomeExprs?join(" ")?contains("Biomes.")>
<#assign _blockMap = wgStructureBlockMap()>
package ${package}.worldgen;

import java.io.InputStream;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Random;
import net.minecraft.block.Block;
import net.minecraft.init.Blocks;
import net.minecraft.nbt.CompressedStreamTools;
import net.minecraft.nbt.NBTBase;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.nbt.NBTTagIntArray;
import net.minecraft.nbt.NBTTagList;
import net.minecraft.world.World;
import net.minecraft.world.biome.BiomeGenBase;
import net.minecraft.world.chunk.IChunkProvider;
import cpw.mods.fml.common.IWorldGenerator;
<#if _hasCustomBiome>
import ${package}.init.${JavaModName}Biomes;
</#if>

<#--
  NBT structure generator for "${_rawStructure}".
-->
public class ${name}StructureGenerator implements IWorldGenerator {

    private static final class PlacedBlock {
        final int x;
        final int y;
        final int z;
        final Block oldBlock;
        final Block newBlock;

        PlacedBlock(int x, int y, int z, Block oldBlock, Block newBlock) {
            this.x = x;
            this.y = y;
            this.z = z;
            this.oldBlock = oldBlock;
            this.newBlock = newBlock;
        }
    }

    private static final String STRUCTURE_RESOURCE = "/assets/${_structureDomain}/structures/${_structurePath}.nbt";
    private static final int SPACING = ${_spacing?c};
    private static final int SEPARATION = ${_separation?c};
    private static final boolean USE_START_HEIGHT = ${_useStartHeight?c};
    private static final int START_HEIGHT_MIN = ${_startMin?c};
    private static final int START_HEIGHT_MAX = ${_startMax?c};

    private static final HashMap BLOCK_MAP = new HashMap();
    private static final HashMap META_MAP = new HashMap();

    static {
<#list _blockMap?keys as _key>
        BLOCK_MAP.put("minecraft:${_key}", ${_blockMap[_key]?keep_before("|")});
        META_MAP.put("minecraft:${_key}", Integer.valueOf(${_blockMap[_key]?keep_after("|")}));
</#list>
    }

    @Override
    public void generate(Random random, int chunkX, int chunkZ, World world, IChunkProvider chunkGenerator, IChunkProvider chunkProvider) {
        if (world.isRemote || SPACING <= 0) {
            return;
        }
        int _regionSize = Math.max(1, SPACING);
        int _sep = Math.max(0, Math.min(SEPARATION, _regionSize - 1));
        int _regionX = chunkX >= 0 ? chunkX / _regionSize : -((-chunkX + _regionSize - 1) / _regionSize);
        int _regionZ = chunkZ >= 0 ? chunkZ / _regionSize : -((-chunkZ + _regionSize - 1) / _regionSize);
        long _seed = world.getSeed() + _regionX * 341873128712L + _regionZ * 132897987541L;
        Random _regionRandom = new Random(_seed);
        int _span = Math.max(1, _regionSize - _sep);
        int _structureChunkX = _regionX * _regionSize + _regionRandom.nextInt(_span);
        int _structureChunkZ = _regionZ * _regionSize + _regionRandom.nextInt(_span);
        if (chunkX != _structureChunkX || chunkZ != _structureChunkZ) {
            return;
        }
        Random _posRandom = new Random(_seed ^ 0x5DEECE66DL);
        int x = chunkX * 16 + _posRandom.nextInt(16);
        int z = chunkZ * 16 + _posRandom.nextInt(16);
        if (!isBiomeAllowed(world, x, z)) {
            return;
        }
        int y;
        if (USE_START_HEIGHT) {
            int _min = Math.min(START_HEIGHT_MIN, START_HEIGHT_MAX);
            int _max = Math.max(START_HEIGHT_MIN, START_HEIGHT_MAX);
            if (_min < 1) {
                _min = 1;
            }
            if (_max > world.getHeight() - 1) {
                _max = world.getHeight() - 1;
            }
            if (_min > _max) {
                _min = _max;
            }
            y = _min + _posRandom.nextInt(_max - _min + 1);
        } else {
            y = world.getTopSolidOrLiquidBlock(x, z);
        }
        if (y <= 0 || y >= world.getHeight()) {
            return;
        }
        placeTemplate(world, x, y, z);
    }

    private boolean isBiomeAllowed(World world, int x, int z) {
        <#if _biomeExprs?has_content>
        BiomeGenBase _biome = world.getBiomeGenForCoords(x, z);
        <#list _biomeExprs as biomeExpr>
        if (_biome == ${biomeExpr}) {
            return true;
        }
        </#list>
        return false;
        <#else>
        return true;
        </#if>
    }

    private static void placeTemplate(World world, int x, int y, int z) {
        NBTTagCompound root = null;
        InputStream in = null;
        try {
            in = ${name}StructureGenerator.class.getResourceAsStream(STRUCTURE_RESOURCE);
            if (in == null) {
                return;
            }
            root = CompressedStreamTools.readCompressed(in);
        } catch (Exception e) {
            return;
        } finally {
            if (in != null) {
                try {
                    in.close();
                } catch (Exception e) {
                    // ignore close failures
                }
            }
        }
        if (root == null) {
            return;
        }
        int[] size = readInts(root.getTag("size"));
        if (size.length < 3) {
            return;
        }
        NBTTagList palette = root.getTagList("palette", 10);
        NBTTagList blocks = root.getTagList("blocks", 10);
        if (palette.tagCount() == 0 || blocks.tagCount() == 0) {
            return;
        }
        Block[] paletteBlocks = new Block[palette.tagCount()];
        int[] paletteMeta = new int[palette.tagCount()];
        NBTTagCompound[] paletteProps = new NBTTagCompound[palette.tagCount()];
        for (int i = 0; i < palette.tagCount(); i++) {
            NBTTagCompound entry = palette.getCompoundTagAt(i);
            String name = entry.getString("Name");
            NBTBase propsTag = entry.getTag("Properties");
            NBTTagCompound props = propsTag instanceof NBTTagCompound ? (NBTTagCompound) propsTag : null;
            int[] resolved = resolveBlock(name);
            paletteBlocks[i] = resolved[0] == -1 ? null : Block.getBlockById(resolved[0]);
            paletteMeta[i] = resolved[1];
            paletteProps[i] = props;
        }
        int worldHeight = world.getHeight();
        List<PlacedBlock> placed = new ArrayList<PlacedBlock>();
        for (int i = 0; i < blocks.tagCount(); i++) {
            NBTTagCompound blockTag = blocks.getCompoundTagAt(i);
            int state = blockTag.getInteger("state");
            if (state < 0 || state >= paletteBlocks.length) {
                continue;
            }
            Block block = paletteBlocks[state];
            if (block == null) {
                continue;
            }
            int[] pos = readInts(blockTag.getTag("pos"));
            if (pos.length < 3) {
                continue;
            }
            int bx = x + pos[0];
            int by = y + pos[1];
            int bz = z + pos[2];
            if (by <= 0 || by >= worldHeight) {
                continue;
            }
            Block placedBlock = resolvePlacedBlock(block, paletteProps[state]);
            int meta = adjustMeta(placedBlock, paletteMeta[state], paletteProps[state]);
            Block oldBlock = world.getBlock(bx, by, bz);
            // Place and sync the complete template first. Deferring flag-1
            // neighbor updates until every block is present avoids making
            // supports react to a partially stamped structure.
            if (world.setBlock(bx, by, bz, placedBlock, meta, 2)) {
                placed.add(new PlacedBlock(bx, by, bz, oldBlock, placedBlock));
            }
        }
        for (int i = 0; i < placed.size(); i++) {
            PlacedBlock entry = placed.get(i);
            world.notifyBlockChange(entry.x, entry.y, entry.z, entry.oldBlock);
            if (entry.newBlock.hasComparatorInputOverride()) {
                world.func_147453_f(entry.x, entry.y, entry.z, entry.newBlock);
            }
        }
    }

    private static int[] resolveBlock(String name) {
        if (name == null || name.isEmpty()) {
            return new int[] { -1, 0 };
        }
        String fullName = name.contains(":") ? name : "minecraft:" + name;
        String path = fullName.substring(fullName.indexOf(':') + 1);
        if ("air".equals(path) || "cave_air".equals(path) || "void_air".equals(path) || "structure_void".equals(path)) {
            return new int[] { -1, 0 };
        }
        if (BLOCK_MAP.containsKey(fullName)) {
            Block mapped = (Block) BLOCK_MAP.get(fullName);
            int mappedMeta = ((Integer) META_MAP.get(fullName)).intValue();
            return new int[] { Block.getIdFromBlock(mapped), mappedMeta };
        }
        Object registered = Block.blockRegistry.getObject(fullName);
        if (registered instanceof Block) {
            return new int[] { Block.getIdFromBlock((Block) registered), 0 };
        }
        if (fullName.startsWith("${modid}:")) {
            Block custom = findGeneratedBlock(path);
            if (custom != null) {
                return new int[] { Block.getIdFromBlock(custom), 0 };
            }
        }
        return new int[] { -1, 0 };
    }

    private static Block findGeneratedBlock(String path) {
        String fieldName = path.replaceAll("[^A-Za-z0-9_]", "_").toUpperCase(java.util.Locale.ENGLISH);
        String[] classes = new String[] { "${package}.init.${JavaModName}Blocks", "${package}.init.${JavaModName}Plants" };
        for (int c = 0; c < classes.length; c++) {
            try {
                Class<?> holder = Class.forName(classes[c]);
                java.lang.reflect.Field[] fields = holder.getFields();
                for (int i = 0; i < fields.length; i++) {
                    if (fields[i].getType() == Block.class && fields[i].getName().equalsIgnoreCase(fieldName)) {
                        Object value = fields[i].get(null);
                        if (value instanceof Block) {
                            return (Block) value;
                        }
                    }
                }
            } catch (Throwable t) {
                // the initializer class is optional (for example no generated plants)
            }
        }
        return null;
    }

    private static Block resolvePlacedBlock(Block block, NBTTagCompound props) {
        if (props != null && "double".equals(props.getString("type"))) {
            if (block == Blocks.stone_slab) {
                return Blocks.double_stone_slab;
            }
            if (block == Blocks.wooden_slab) {
                return Blocks.double_wooden_slab;
            }
        }
        return block;
    }

    private static int adjustMeta(Block block, int baseMeta, NBTTagCompound props) {
        if (props == null) {
            return baseMeta;
        }
        if (block instanceof net.minecraft.block.BlockStairs) {
            String facing = props.getString("facing");
            int f = baseMeta & 3;
            if ("east".equals(facing)) {
                f = 0;
            } else if ("west".equals(facing)) {
                f = 1;
            } else if ("south".equals(facing)) {
                f = 2;
            } else if ("north".equals(facing)) {
                f = 3;
            }
            int half = "top".equals(props.getString("half")) ? 4 : 0;
            return f | half;
        }
        if (block instanceof net.minecraft.block.BlockLog) {
            String axis = props.getString("axis");
            int base = baseMeta & 3;
            if ("x".equals(axis)) {
                return base | 4;
            }
            if ("z".equals(axis)) {
                return base | 8;
            }
            if ("y".equals(axis)) {
                return base;
            }
            return baseMeta;
        }
        if (block == Blocks.stone_slab || block == Blocks.wooden_slab) {
            int base = baseMeta & 7;
            if ("top".equals(props.getString("type"))) {
                return base | 8;
            }
            return base;
        }
        if (block == Blocks.double_stone_slab || block == Blocks.double_wooden_slab) {
            // A double slab is its own block in 1.7.10 and uses only the
            // variant bits; bit 3 belongs to a single top slab.
            return baseMeta & 7;
        }
        if (block instanceof net.minecraft.block.BlockChest) {
            String facing = props.getString("facing");
            if ("north".equals(facing)) {
                return 2;
            }
            if ("south".equals(facing)) {
                return 3;
            }
            if ("west".equals(facing)) {
                return 4;
            }
            if ("east".equals(facing)) {
                return 5;
            }
        }
        return baseMeta;
    }

    /*
     * Reads an integer vector from NBT. Modern structure files store size and
     * block positions as TAG_Int_Array; files written before 1.13 use a list
     * of TAG_Int values, which is parsed from its textual form because the
     * 1.7.10 NBTTagList API has no public integer element accessor.
     */
    private static int[] readInts(NBTBase tag) {
        if (tag == null) {
            return new int[0];
        }
        if (tag instanceof NBTTagIntArray) {
            return ((NBTTagIntArray) tag).func_150302_c();
        }
        if (tag instanceof NBTTagList) {
            NBTTagList list = (NBTTagList) tag;
            int n = list.tagCount();
            int[] out = new int[n];
            if (n > 0 && list.func_150303_d() == 11) {
                for (int i = 0; i < n; i++) {
                    int[] part = list.func_150306_c(i);
                    out[i] = part.length > 0 ? part[0] : 0;
                }
                return out;
            }
            String[] parts = list.toString().replace("[", "").replace("]", "").split(",");
            int count = 0;
            for (int i = 0; i < parts.length && count < n; i++) {
                String p = parts[i].trim();
                int colon = p.indexOf(':');
                if (colon >= 0) {
                    p = p.substring(colon + 1);
                }
                try {
                    out[count++] = Integer.parseInt(p.trim());
                } catch (NumberFormatException e) {
                    // skip unreadable entries
                }
            }
            return count == n ? out : java.util.Arrays.copyOf(out, count);
        }
        return new int[0];
    }
}
<#-- @formatter:on -->
