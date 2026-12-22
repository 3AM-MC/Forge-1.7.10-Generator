<#-- @formatter:off -->
package ${package}.client;

import java.awt.image.BufferedImage;
import java.io.InputStream;
import java.io.InputStreamReader;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

import javax.imageio.ImageIO;

import com.google.gson.JsonArray;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;

import cpw.mods.fml.client.registry.ISimpleBlockRenderingHandler;
import cpw.mods.fml.client.registry.RenderingRegistry;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.client.Minecraft;
import net.minecraft.client.renderer.RenderBlocks;
import net.minecraft.client.renderer.Tessellator;
import net.minecraft.client.renderer.texture.TextureMap;
import net.minecraft.item.ItemStack;
import net.minecraft.util.ResourceLocation;
import net.minecraft.world.IBlockAccess;
import net.minecraftforge.client.IItemRenderer;
import org.lwjgl.opengl.GL11;

/**
 * Renders Blockbench JSON block models (format 1.9.0) on Forge 1.7.10.
 * Face UVs use Minecraft's standard 0..16 model UV space; legacy faces whose
 * UVs are written in texture pixels are detected per bound texture and
 * normalized by that texture's size (see isLegacyPixelUv). One model may mix
 * legacy and standard faces on different textures.
 * Animated textures are vertical sheets (width x width*frames); only the
 * active frame is sampled. Geometry is drawn as authored: no rotation is
 * inferred from block property names.
 */
@SideOnly(Side.CLIENT)
public class CustomModelRenderer implements ISimpleBlockRenderingHandler {

    public static int RENDER_ID = 0;
    private static final CustomModelRenderer INSTANCE = new CustomModelRenderer();
    private static final Map<String, ModelEntry> MODELS = new HashMap<String, ModelEntry>();
    private static final Map<String, Map<Integer, Variant>> STATE_MODELS = new HashMap<String, Map<Integer, Variant>>();
    private static final Map<String, TextureRef> DEFAULT_CROSS = new HashMap<String, TextureRef>();
    private static final Map<String, ModelData> PARSED = new HashMap<String, ModelData>();
    private static final Map<String, ModelEntry> ITEM_MODELS = new HashMap<String, ModelEntry>();
    private static final ItemModelRenderer ITEM_RENDERER = new ItemModelRenderer();

    <#function renderTypeId(b)>
        <#local rt = 0>
        <#attempt>
            <#local rt = b.renderType()>
        <#recover>
            <#local rt = b.renderType!0>
        </#attempt>
        <#return rt>
    </#function>

    public static void register() {
        RENDER_ID = RenderingRegistry.getNextAvailableRenderId();
        ${package}.init.${JavaModName}Blocks.CUSTOM_MODEL_RENDER_ID = RENDER_ID;
        RenderingRegistry.registerBlockHandler(RENDER_ID, INSTANCE);
<#list (types.blocks![]) as block>
<#assign blockId = modid + "." + block.getModElement().getRegistryName()>
<#assign blockField = package + ".init." + JavaModName + "Blocks." + block.getModElement().getRegistryNameUpper()>
<#assign hasStateModel = false>
<#if (block.getStateCombinations()![])?size gt 0>
<#list block.getStateCombinations() as state>
<#if (state.renderType!0) == 2>
<#assign hasStateModel = true>
</#if>
</#list>
</#if>
<#if renderTypeId(block) == 2>
<#assign modelRaw = block.customModelName!"">
<#assign modelName = modelRaw?split(":")[0]>
        add("${blockId}", "${modelName?js_string}", blockTex("${block.texture.format("%s:%s")}")<#list block.getTextureMap().entrySet() as texture>,
                "${texture.getKey()?js_string}", blockTex("${texture.getValue().format("%s:%s")}")</#list>);
        net.minecraftforge.client.MinecraftForgeClient.registerItemRenderer(net.minecraft.item.Item.getItemFromBlock(${blockField}), ITEM_RENDERER);
<#elseif renderTypeId(block) == 12>
        addDefaultCross("${blockId}", blockTex("${block.texture.format("%s:%s")}"));
</#if>
<#if renderTypeId(block) != 2 && hasStateModel>
        net.minecraftforge.client.MinecraftForgeClient.registerItemRenderer(net.minecraft.item.Item.getItemFromBlock(${blockField}), ITEM_RENDERER);
</#if>
<#if (block.getStateCombinations()![])?size gt 0>
<#-- State-aware block models: each explicit state is encoded with the same
     property schema that the generated block class registers. -->
<#list block.getStateCombinations() as state>
<#assign stateType = state.renderType!0>
<#assign stateMetaArgs><#list state.stateMap.entrySet() as entry>"${entry.getKey().name?js_string}", <#if entry.getValue()?is_boolean>${entry.getValue()?c}<#elseif entry.getValue()?is_number>${entry.getValue()?c}<#else>"${entry.getValue()?js_string}"</#if><#if entry_has_next>, </#if></#list></#assign>
<#if stateType == 2>
<#assign stateModelRaw = state.customModelName!"">
<#assign stateModelName = stateModelRaw?split(":")[0]>
        addState("${blockId}", ${package}.util.MCBlockState.encodeState(${blockField}, ${stateMetaArgs}), ${package}.util.MCBlockState.stateMask(${blockField}<#list state.stateMap.entrySet() as entry>, "${entry.getKey().name?js_string}"</#list>), 2, "${stateModelName?js_string}", blockTex("${state.texture.format("%s:%s")}")<#list state.getTextureMap().entrySet() as texture>,
                "${texture.getKey()?js_string}", blockTex("${texture.getValue().format("%s:%s")}")</#list>);
<#elseif stateType == 12>
        addCrossState("${blockId}", ${package}.util.MCBlockState.encodeState(${blockField}, ${stateMetaArgs}), ${package}.util.MCBlockState.stateMask(${blockField}<#list state.stateMap.entrySet() as entry>, "${entry.getKey().name?js_string}"</#list>), blockTex("${state.texture.format("%s:%s")}"));
</#if>
</#list>
</#if>
</#list>
<#list (types.items![]) as item>
<#if (item.renderType!0) == 1 && (item.customModelName!"")?has_content>
<#assign itemModelRaw = item.customModelName>
<#assign itemModelName = itemModelRaw?split(":")[0]>
        addItem("${modid}.${item.getModElement().getRegistryName()}", "${itemModelName?js_string}", itemTex("${item.texture.format("%s:%s")}")<#list item.getTextureMap().entrySet() as texture>,
                "${texture.getKey()?js_string}", itemTex("${texture.getValue().format("%s:%s")}")</#list>);
        net.minecraftforge.client.MinecraftForgeClient.registerItemRenderer(${package}.init.${JavaModName}Items.${item.getModElement().getRegistryNameUpper()}, ITEM_RENDERER);
</#if>
</#list>
    }

    private static TextureRef blockTex(String fullName) {
        return tex(fullName, "textures/blocks/");
    }

    private static TextureRef itemTex(String fullName) {
        return tex(fullName, "textures/items/");
    }

    private static TextureRef tex(String fullName, String folder) {
        int separator = fullName.indexOf(':');
        if (separator < 0) {
            return new TextureRef("${modid}", fullName, folder);
        }
        return new TextureRef(fullName.substring(0, separator), fullName.substring(separator + 1), folder);
    }

    private static void add(String blockName, String model, TextureRef fallback, Object... pairs) {
        Map<String, TextureRef> textures = new HashMap<String, TextureRef>();
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            textures.put((String) pairs[i], (TextureRef) pairs[i + 1]);
        }
        MODELS.put(blockName, new ModelEntry(model, fallback, textures));
    }

    private static void addItem(String itemName, String model, TextureRef fallback, Object... pairs) {
        Map<String, TextureRef> textures = new HashMap<String, TextureRef>();
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            textures.put((String) pairs[i], (TextureRef) pairs[i + 1]);
        }
        ITEM_MODELS.put(itemName, new ModelEntry(model, fallback, textures));
    }

    private static void addState(String blockName, int meta, int mask, int renderType, String model, TextureRef fallback, Object... pairs) {
        Map<String, TextureRef> textures = new HashMap<String, TextureRef>();
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            textures.put((String) pairs[i], (TextureRef) pairs[i + 1]);
        }
        Map<Integer, Variant> variants = STATE_MODELS.get(blockName);
        if (variants == null) {
            variants = new HashMap<Integer, Variant>();
            STATE_MODELS.put(blockName, variants);
        }
        variants.put(meta, new Variant(mask, renderType, new ModelEntry(model, fallback, textures), null));
    }

    private static void addCrossState(String blockName, int meta, int mask, TextureRef texture) {
        Map<Integer, Variant> variants = STATE_MODELS.get(blockName);
        if (variants == null) {
            variants = new HashMap<Integer, Variant>();
            STATE_MODELS.put(blockName, variants);
        }
        variants.put(meta, new Variant(mask, 12, null, texture));
    }

    private static void addDefaultCross(String blockName, TextureRef texture) {
        DEFAULT_CROSS.put(blockName, texture);
    }

    private static ModelEntry findItemEntry(ItemStack stack) {
        if (stack == null || stack.getItem() == null) {
            return null;
        }
        String name = stack.getItem().getUnlocalizedName();
        ModelEntry entry = ITEM_MODELS.get(name);
        if (entry == null && name.startsWith("item.")) {
            entry = ITEM_MODELS.get(name.substring(5));
        }
        if (entry == null) {
            // A block item is rendered from the same metadata-selected state
            // variant that the world renderer uses. Item damage is the block
            // metadata in 1.7.10, so different metadata values must not all
            // fall back to the block's default model.
            Block block = Block.getBlockFromItem(stack.getItem());
            if (block != null && block != net.minecraft.init.Blocks.air) {
                Variant variant = findVariant(block, stack.getItemDamage());
                if (variant != null && variant.renderType == 2 && variant.model != null) {
                    return variant.model;
                }
            }
            entry = MODELS.get(name);
            if (entry == null && name.startsWith("tile.")) {
                entry = MODELS.get(name.substring(5));
            }
            if (entry == null) {
                entry = MODELS.get("tile." + name);
            }
        }
        return entry;
    }

    @Override
    public void renderInventoryBlock(Block block, int metadata, int modelId, RenderBlocks renderer) {
    }

    private static String blockKey(Block block) {
        String name = block.getUnlocalizedName();
        if (name.startsWith("tile.")) {
            name = name.substring(5);
        }
        return name;
    }

    private static ModelEntry findEntry(Block block) {
        String name = blockKey(block);
        ModelEntry entry = MODELS.get(name);
        if (entry == null) {
            entry = MODELS.get("tile." + name);
        }
        return entry;
    }

    private static Variant findVariant(Block block, int metadata) {
        Map<Integer, Variant> variants = STATE_MODELS.get(blockKey(block));
        if (variants == null) {
            return null;
        }
        int meta = metadata & 15;
        Variant exact = variants.get(meta);
        if (exact != null) {
            return exact;
        }
        Variant match = null;
        int bestBits = 0;
        for (Map.Entry<Integer, Variant> item : variants.entrySet()) {
            Variant candidate = item.getValue();
            if (candidate.mask <= 0) {
                continue;
            }
            if ((meta & candidate.mask) == (item.getKey().intValue() & candidate.mask)) {
                int bits = Integer.bitCount(candidate.mask);
                if (bits > bestBits) {
                    bestBits = bits;
                    match = candidate;
                }
            }
        }
        return match;
    }

    @Override
    public boolean renderWorldBlock(IBlockAccess world, int x, int y, int z, Block block, int modelId, RenderBlocks renderer) {
        int metadata = world.getBlockMetadata(x, y, z);
        Variant variant = findVariant(block, metadata);
        ModelEntry entry = null;
        if (variant != null) {
            if (variant.renderType == 12) {
                return renderCrossed(world, x, y, z, block, variant.crossTexture);
            }
            entry = variant.model;
        }
        if (entry == null) {
            entry = findEntry(block);
        }
        if (entry == null) {
            TextureRef cross = DEFAULT_CROSS.get(blockKey(block));
            if (cross != null) {
                return renderCrossed(world, x, y, z, block, cross);
            }
        }
        if (entry == null) {
            return false;
        }
        ModelData data = loadModel(entry.model);
        if (data.boxes.isEmpty()) {
            return false;
        }
        Minecraft mc = Minecraft.getMinecraft();
        Tessellator tessellator = Tessellator.instance;
        int brightness = block.getMixedBrightnessForBlock(world, x, y, z);
        if (brightness == 0) {
            // Opaque custom-rendered blocks do not store light at their own position.
            brightness = world.getLightBrightnessForSkyBlocks(x, y + 1, z, 0);
            if (brightness == 0) {
                brightness = world.getLightBrightnessForSkyBlocks(x, y - 1, z, 0);
            }
        }
        // Flush already queued atlas geometry before binding standalone textures.
        tessellator.draw();
        Map<TextureRef, List<float[][]>> batches = new LinkedHashMap<TextureRef, List<float[][]>>();
        for (Box box : data.boxes) {
            for (Map.Entry<String, Face> faceEntry : box.faces.entrySet()) {
                Face face = faceEntry.getValue();
                TextureRef texture = entry.textures.get(face.texture);
                if (texture == null) {
                    texture = entry.fallback;
                }
                if (texture == null || !resolve(texture)) {
                    continue;
                }
                List<float[][]> quads = batches.get(texture);
                if (quads == null) {
                    quads = new ArrayList<float[][]>();
                    batches.put(texture, quads);
                }
                boolean pixelUv = isLegacyPixelUv(data, entry, texture);
                float[][] quad = buildQuad(box, faceEntry.getKey(), face, texture, x, y, z, pixelUv);
                if (quad != null) {
                    quads.add(quad);
                }
            }
        }
        GL11.glDisable(GL11.GL_CULL_FACE);
        GL11.glPushMatrix();
        for (Map.Entry<TextureRef, List<float[][]>> batch : batches.entrySet()) {
            batch.getKey().updateAnimation();
            mc.renderEngine.bindTexture(batch.getKey().location);
            tessellator.startDrawingQuads();
            tessellator.setBrightness(brightness);
            tessellator.setColorOpaque_F(1.0F, 1.0F, 1.0F);
            for (float[][] quad : batch.getValue()) {
                for (int i = 0; i < 4; i++) {
                    tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4] * batch.getKey().vScale + batch.getKey().vOffset);
                }
                for (int i = 3; i >= 0; i--) {
                    tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4] * batch.getKey().vScale + batch.getKey().vOffset);
                }
            }
            tessellator.draw();
        }
        GL11.glPopMatrix();
        GL11.glEnable(GL11.GL_CULL_FACE);
        mc.renderEngine.bindTexture(TextureMap.locationBlocksTexture);
        tessellator.startDrawingQuads();
        return true;
    }

    /**
     * Draws a plant-style crossed quad with a state specific texture. All
     * geometry resources come from the vanilla renderer formula so stateful
     * stems keep their normal size, placement and brightness.
     */
    private static boolean renderCrossed(IBlockAccess world, int x, int y, int z, Block block, TextureRef texture) {
        if (texture == null || !resolve(texture)) {
            return false;
        }
        Minecraft mc = Minecraft.getMinecraft();
        Tessellator tessellator = Tessellator.instance;
        int brightness = block.getMixedBrightnessForBlock(world, x, y, z);
        tessellator.draw();
        texture.updateAnimation();
        mc.renderEngine.bindTexture(texture.location);
        GL11.glDisable(GL11.GL_CULL_FACE);
        tessellator.startDrawingQuads();
        tessellator.setBrightness(brightness);
        tessellator.setColorOpaque_F(1.0F, 1.0F, 1.0F);
        double d7 = 0.45D;
        double x0 = x + 0.5D - d7;
        double x1 = x + 0.5D + d7;
        double z0 = z + 0.5D - d7;
        double z1 = z + 0.5D + d7;
        double y0 = y;
        double y1 = y + 1.0D;
        float maxV = texture.vScale + texture.vOffset;
        float minV = texture.vOffset;
        float u0 = 0.0F;
        float u1 = 1.0F;
        quad(tessellator, x0, y1, z0, x0, y0, z0, x1, y0, z1, x1, y1, z1, u0, minV, u1, maxV);
        quad(tessellator, x1, y1, z1, x1, y0, z1, x0, y0, z0, x0, y1, z0, u0, minV, u1, maxV);
        quad(tessellator, x0, y1, z1, x0, y0, z1, x1, y0, z0, x1, y1, z0, u0, minV, u1, maxV);
        quad(tessellator, x1, y1, z0, x1, y0, z0, x0, y0, z1, x0, y1, z1, u0, minV, u1, maxV);
        tessellator.draw();
        GL11.glEnable(GL11.GL_CULL_FACE);
        mc.renderEngine.bindTexture(TextureMap.locationBlocksTexture);
        tessellator.startDrawingQuads();
        return true;
    }

    private static void quad(Tessellator tessellator, double ax, double ay, double az, double bx, double by, double bz,
            double cx, double cy, double cz, double dx, double dy, double dz, float u0, float v0, float u1, float v1) {
        tessellator.addVertexWithUV(ax, ay, az, u0, v0);
        tessellator.addVertexWithUV(bx, by, bz, u0, v1);
        tessellator.addVertexWithUV(cx, cy, cz, u1, v1);
        tessellator.addVertexWithUV(dx, dy, dz, u1, v0);
        tessellator.addVertexWithUV(dx, dy, dz, u1, v0);
        tessellator.addVertexWithUV(cx, cy, cz, u1, v1);
        tessellator.addVertexWithUV(bx, by, bz, u0, v1);
        tessellator.addVertexWithUV(ax, ay, az, u0, v0);
    }

    @Override
    public boolean shouldRender3DInInventory(int modelId) {
        return false;
    }

    @Override
    public int getRenderId() {
        return RENDER_ID;
    }

    private static boolean resolve(TextureRef ref) {
        if (ref.resolved) {
            return ref.location != null;
        }
        ref.resolved = true;
        try {
            ResourceLocation location = new ResourceLocation(ref.namespace, ref.folder + ref.name + ".png");
            InputStream stream = Minecraft.getMinecraft().getResourceManager().getResource(location).getInputStream();
            try {
                BufferedImage image = ImageIO.read(stream);
                if (image == null) {
                    return false;
                }
                ref.width = image.getWidth();
                ref.height = image.getHeight();
            } finally {
                stream.close();
            }
            ref.location = location;
            if (ref.height > ref.width && ref.height % ref.width == 0) {
                ResourceLocation metaLocation = new ResourceLocation(ref.namespace, ref.folder + ref.name + ".png.mcmeta");
                try {
                    InputStream metaStream = Minecraft.getMinecraft().getResourceManager().getResource(metaLocation).getInputStream();
                    try {
                        JsonElement metaElement = new JsonParser().parse(new InputStreamReader(metaStream, "UTF-8"));
                        JsonObject animation = metaElement.getAsJsonObject().getAsJsonObject("animation");
                        ref.frames = ref.height / ref.width;
                        ref.vScale = 1.0F / ref.frames;
                        if (animation != null) {
                            if (animation.has("frametime")) {
                                ref.frameTime = Math.max(1, animation.get("frametime").getAsInt());
                            }
                            if (animation.has("frames") && animation.get("frames").isJsonArray()) {
                                JsonArray frameArray = animation.getAsJsonArray("frames");
                                int[] order = new int[frameArray.size()];
                                for (int i = 0; i < order.length; i++) {
                                    JsonElement frame = frameArray.get(i);
                                    order[i] = frame.isJsonObject() ? frame.getAsJsonObject().get("index").getAsInt() : frame.getAsInt();
                                }
                                if (order.length > 0) {
                                    ref.frameOrder = order;
                                }
                            }
                        }
                    } finally {
                        metaStream.close();
                    }
                } catch (Exception notAnimated) {
                    ref.frames = 1;
                    ref.vScale = 1.0F;
                }
            }
            return ref.width > 0 && ref.height > 0;
        } catch (Exception ex) {
            System.err.println("[${modid}] Missing custom model texture: " + ref.namespace + ":" + ref.folder + ref.name + ".png");
            return false;
        }
    }

    /**
     * Detects legacy exporters that wrote UVs in texture pixels instead of the
     * standard 0..16 model space. The decision uses only model and resource
     * data: a model with an explicit texture_size declaration is always
     * standard. Otherwise only the faces bound to the texture being classified
     * are inspected: that texture's UVs are treated as legacy pixels only when
     * it is larger than 16 pixels in a dimension where its UVs exceed 16 while
     * every UV on it still fits inside its pixel bounds. Other textures of the
     * same model keep their own classification, and models without such
     * evidence keep the standard normalization, so deliberate REPEAT tiling on
     * a 16x16 texture (for example water) is unchanged. The per-texture result
     * is cached on the model entry.
     */
    private static boolean isLegacyPixelUv(ModelData data, ModelEntry entry, TextureRef target) {
        if (data.declaredTextureSize) {
            return false;
        }
        Boolean cached = entry.legacyUvs.get(target);
        if (cached != null) {
            return cached.booleanValue();
        }
        if (!resolve(target)) {
            return false;
        }
        float[] bounds = new float[] { Float.POSITIVE_INFINITY, Float.POSITIVE_INFINITY,
                Float.NEGATIVE_INFINITY, Float.NEGATIVE_INFINITY };
        for (Box box : data.boxes) {
            for (Face face : box.faces.values()) {
                TextureRef texture = entry.textures.get(face.texture);
                if (texture == null) {
                    texture = entry.fallback;
                }
                if (texture != target) {
                    continue;
                }
                bounds[0] = Math.min(bounds[0], Math.min(face.u1, face.u2));
                bounds[1] = Math.min(bounds[1], Math.min(face.v1, face.v2));
                bounds[2] = Math.max(bounds[2], Math.max(face.u1, face.u2));
                bounds[3] = Math.max(bounds[3], Math.max(face.v1, face.v2));
            }
        }
        float epsilon = 0.001F;
        boolean fitsPixels = bounds[0] >= -epsilon && bounds[1] >= -epsilon
                && bounds[2] <= target.width + epsilon && bounds[3] <= target.height + epsilon;
        boolean uOutsideStandard = target.width > 16 && bounds[2] > 16.0F + epsilon;
        boolean vOutsideStandard = target.height > 16 && bounds[3] > 16.0F + epsilon;
        boolean legacy = fitsPixels && (uOutsideStandard || vOutsideStandard);
        entry.legacyUvs.put(target, Boolean.valueOf(legacy));
        return legacy;
    }

    private static float[][] buildQuad(Box box, String faceName, Face face, TextureRef texture, int bx, int by, int bz, boolean pixelUv) {
        float x0 = box.minX, x1 = box.maxX, y0 = box.minY, y1 = box.maxY, z0 = box.minZ, z1 = box.maxZ;
        float[][] corners;
        String dir = faceName.toLowerCase(Locale.ROOT);
        if ("north".equals(dir)) {
            corners = new float[][] { { x1, y1, z0, 0, 0 }, { x0, y1, z0, 1, 0 }, { x0, y0, z0, 1, 1 }, { x1, y0, z0, 0, 1 } };
        } else if ("south".equals(dir)) {
            corners = new float[][] { { x0, y1, z1, 0, 0 }, { x1, y1, z1, 1, 0 }, { x1, y0, z1, 1, 1 }, { x0, y0, z1, 0, 1 } };
        } else if ("east".equals(dir)) {
            corners = new float[][] { { x1, y1, z1, 0, 0 }, { x1, y1, z0, 1, 0 }, { x1, y0, z0, 1, 1 }, { x1, y0, z1, 0, 1 } };
        } else if ("west".equals(dir)) {
            corners = new float[][] { { x0, y1, z0, 0, 0 }, { x0, y1, z1, 1, 0 }, { x0, y0, z1, 1, 1 }, { x0, y0, z0, 0, 1 } };
        } else if ("up".equals(dir)) {
            corners = new float[][] { { x0, y1, z0, 0, 0 }, { x1, y1, z0, 1, 0 }, { x1, y1, z1, 1, 1 }, { x0, y1, z1, 0, 1 } };
        } else if ("down".equals(dir)) {
            corners = new float[][] { { x0, y0, z1, 0, 0 }, { x1, y0, z1, 1, 0 }, { x1, y0, z0, 1, 1 }, { x0, y0, z0, 0, 1 } };
        } else {
            return null;
        }
        float uDivisor = pixelUv ? Math.max(1.0F, (float) texture.width) : 16.0F;
        float vDivisor = pixelUv ? Math.max(1.0F, (float) texture.height) : 16.0F;
        float[][] result = new float[4][5];
        for (int i = 0; i < 4; i++) {
            float s = corners[i][3];
            float t = corners[i][4];
            if (face.rotation == 90) {
                float ns = t;
                float nt = 1.0F - s;
                s = ns;
                t = nt;
            } else if (face.rotation == 180) {
                s = 1.0F - s;
                t = 1.0F - t;
            } else if (face.rotation == 270) {
                float ns = 1.0F - t;
                float nt = s;
                s = ns;
                t = nt;
            }
            float u = face.u1 + s * (face.u2 - face.u1);
            float v = face.v1 + t * (face.v2 - face.v1);
            float vx = corners[i][0];
            float vy = corners[i][1];
            float vz = corners[i][2];
            if (box.angle != 0.0F) {
                float dx = vx - box.originX;
                float dy = vy - box.originY;
                float dz = vz - box.originZ;
                float radians = (float) Math.toRadians(box.angle);
                float c = (float) Math.cos(radians);
                float sn = (float) Math.sin(radians);
                if ("x".equals(box.axis)) {
                    float ny = dy * c - dz * sn;
                    float nz = dy * sn + dz * c;
                    dy = ny;
                    dz = nz;
                } else if ("z".equals(box.axis)) {
                    float nx = dx * c - dy * sn;
                    float ny = dx * sn + dy * c;
                    dx = nx;
                    dy = ny;
                } else {
                    float nx = dx * c + dz * sn;
                    float nz = -dx * sn + dz * c;
                    dx = nx;
                    dz = nz;
                }
                vx = dx + box.originX;
                vy = dy + box.originY;
                vz = dz + box.originZ;
            }
            result[i][0] = bx + vx;
            result[i][1] = by + vy;
            result[i][2] = bz + vz;
            // Standard model space is 0..16; legacy pixel UVs use the bound texture size.
            result[i][3] = u / uDivisor;
            result[i][4] = v / vDivisor;
        }
        return result;
    }

    private static ModelData loadModel(String name) {
        ModelData cached = PARSED.get(name);
        if (cached != null) {
            return cached;
        }
        ModelData data = new ModelData();
        try {
            ResourceLocation location = new ResourceLocation("${modid}", "models/custom/" + name + ".json");
            InputStream stream = Minecraft.getMinecraft().getResourceManager().getResource(location).getInputStream();
            JsonObject root;
            try {
                root = new JsonParser().parse(new InputStreamReader(stream, "UTF-8")).getAsJsonObject();
            } finally {
                stream.close();
            }
            if (root.has("texture_size")) {
                float[] size = floats(root.getAsJsonArray("texture_size"));
                if (size.length >= 2 && size[0] > 0.0F && size[1] > 0.0F) {
                    data.declaredTextureSize = true;
                }
            }
            JsonArray elements = root.getAsJsonArray("elements");
            for (JsonElement element : elements) {
                JsonObject object = element.getAsJsonObject();
                Box box = new Box();
                float[] from = floats(object.getAsJsonArray("from"));
                float[] to = floats(object.getAsJsonArray("to"));
                box.minX = from[0] / 16.0F;
                box.minY = from[1] / 16.0F;
                box.minZ = from[2] / 16.0F;
                box.maxX = to[0] / 16.0F;
                box.maxY = to[1] / 16.0F;
                box.maxZ = to[2] / 16.0F;
                box.axis = "y";
                box.originX = 0.5F;
                box.originY = 0.5F;
                box.originZ = 0.5F;
                if (object.has("rotation")) {
                    JsonObject rotation = object.getAsJsonObject("rotation");
                    if (rotation.has("angle")) box.angle = rotation.get("angle").getAsFloat();
                    if (rotation.has("axis")) box.axis = rotation.get("axis").getAsString();
                    if (rotation.has("origin")) {
                        float[] origin = floats(rotation.getAsJsonArray("origin"));
                        box.originX = origin[0] / 16.0F;
                        box.originY = origin[1] / 16.0F;
                        box.originZ = origin[2] / 16.0F;
                    }
                }
                JsonObject faces = object.getAsJsonObject("faces");
                for (Map.Entry<String, JsonElement> entry : faces.entrySet()) {
                    JsonObject faceObject = entry.getValue().getAsJsonObject();
                    if (!faceObject.has("uv")) continue;
                    Face face = new Face();
                    float[] uv = floats(faceObject.getAsJsonArray("uv"));
                    face.u1 = uv[0];
                    face.v1 = uv[1];
                    face.u2 = uv[2];
                    face.v2 = uv[3];
                    face.rotation = faceObject.has("rotation") ? faceObject.get("rotation").getAsInt() : 0;
                    String texture = faceObject.has("texture") ? faceObject.get("texture").getAsString() : "";
                    if (texture.startsWith("#")) texture = texture.substring(1);
                    face.texture = texture;
                    box.faces.put(entry.getKey(), face);
                }
                if (!box.faces.isEmpty()) data.boxes.add(box);
            }
        } catch (Exception ex) {
            System.err.println("[${modid}] Failed to load custom block model " + name + ": " + ex);
        }
        PARSED.put(name, data);
        return data;
    }

    private static float[] floats(JsonArray array) {
        float[] result = new float[array.size()];
        for (int i = 0; i < result.length; i++) {
            result[i] = array.get(i).getAsFloat();
        }
        return result;
    }

    private static final class ModelEntry {
        final String model;
        final TextureRef fallback;
        final Map<String, TextureRef> textures;
        // Per-texture result: true only for faces written in legacy pixel UVs.
        final Map<TextureRef, Boolean> legacyUvs = new HashMap<TextureRef, Boolean>();

        ModelEntry(String model, TextureRef fallback, Map<String, TextureRef> textures) {
            this.model = model;
            this.fallback = fallback;
            this.textures = textures;
        }
    }

    private static final class Variant {
        final int mask;
        final int renderType;
        final ModelEntry model;
        final TextureRef crossTexture;

        Variant(int mask, int renderType, ModelEntry model, TextureRef crossTexture) {
            this.mask = mask;
            this.renderType = renderType;
            this.model = model;
            this.crossTexture = crossTexture;
        }
    }

    private static final class TextureRef {
        final String namespace;
        final String name;
        final String folder;
        ResourceLocation location;
        int width;
        int height;
        boolean resolved;
        int frames = 1;
        int frameTime = 1;
        int[] frameOrder;
        float vScale = 1.0F;
        float vOffset = 0.0F;

        TextureRef(String namespace, String name, String folder) {
            this.namespace = namespace;
            this.name = name;
            this.folder = folder;
        }

        void updateAnimation() {
            if (frames <= 1) {
                return;
            }
            int count = frameOrder != null ? frameOrder.length : frames;
            long step = System.currentTimeMillis() / 50L / frameTime;
            int position = (int) (step % count);
            int frame = frameOrder != null ? frameOrder[position] : position;
            if (frame < 0 || frame >= frames) {
                frame = 0;
            }
            vOffset = frame * vScale;
        }
    }

    private static final class ModelData {
        final List<Box> boxes = new ArrayList<Box>();
        boolean declaredTextureSize;
    }

    private static final class Box {
        float minX, minY, minZ, maxX, maxY, maxZ;
        float angle;
        String axis;
        float originX, originY, originZ;
        final Map<String, Face> faces = new LinkedHashMap<String, Face>();
    }

    private static final class Face {
        float u1, v1, u2, v2;
        int rotation;
        String texture;
    }

    /**
     * Draws the same Blockbench geometry for inventory icons, dropped items and
     * both hand views. Forge provides the block-style transforms; the parsed
     * boxes are already normalized to the item cube (0..1).
     */
    private static final class ItemModelRenderer implements IItemRenderer {

        @Override
        public boolean handleRenderType(ItemStack item, ItemRenderType type) {
            return findItemEntry(item) != null;
        }

        @Override
        public boolean shouldUseRenderHelper(ItemRenderType type, ItemStack item, ItemRendererHelper helper) {
            if (type == ItemRenderType.INVENTORY) {
                return helper == ItemRendererHelper.INVENTORY_BLOCK;
            }
            if (type == ItemRenderType.ENTITY) {
                return helper == ItemRendererHelper.ENTITY_ROTATION || helper == ItemRendererHelper.BLOCK_3D;
            }
            if (type == ItemRenderType.EQUIPPED || type == ItemRenderType.EQUIPPED_FIRST_PERSON) {
                return helper == ItemRendererHelper.EQUIPPED_BLOCK;
            }
            return false;
        }

        @Override
        public void renderItem(ItemRenderType type, ItemStack stack, Object... data) {
            ModelEntry entry = findItemEntry(stack);
            if (entry == null) {
                return;
            }
            ModelData model = loadModel(entry.model);
            if (model.boxes.isEmpty()) {
                return;
            }
            Map<TextureRef, List<float[][]>> batches = new LinkedHashMap<TextureRef, List<float[][]>>();
            for (Box box : model.boxes) {
                for (Map.Entry<String, Face> faceEntry : box.faces.entrySet()) {
                    Face face = faceEntry.getValue();
                    TextureRef texture = entry.textures.get(face.texture);
                    if (texture == null) {
                        texture = entry.fallback;
                    }
                    if (texture == null || !resolve(texture)) {
                        continue;
                    }
                    List<float[][]> quads = batches.get(texture);
                    if (quads == null) {
                        quads = new ArrayList<float[][]>();
                        batches.put(texture, quads);
                    }
                    boolean pixelUv = isLegacyPixelUv(model, entry, texture);
                    float[][] quad = buildQuad(box, faceEntry.getKey(), face, texture, 0, 0, 0, pixelUv);
                    if (quad != null) {
                        quads.add(quad);
                    }
                }
            }
            if (batches.isEmpty()) {
                return;
            }
            Minecraft mc = Minecraft.getMinecraft();
            Tessellator tessellator = Tessellator.instance;
            GL11.glPushMatrix();
            GL11.glPushAttrib(GL11.GL_ENABLE_BIT | GL11.GL_COLOR_BUFFER_BIT);
            GL11.glDisable(GL11.GL_CULL_FACE);
            GL11.glEnable(GL11.GL_TEXTURE_2D);
            GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
            for (Map.Entry<TextureRef, List<float[][]>> batch : batches.entrySet()) {
                batch.getKey().updateAnimation();
                mc.renderEngine.bindTexture(batch.getKey().location);
                tessellator.startDrawingQuads();
                tessellator.setBrightness(0xF000F0);
                tessellator.setColorOpaque_F(1.0F, 1.0F, 1.0F);
                for (float[][] quad : batch.getValue()) {
                    for (int i = 0; i < 4; i++) {
                        tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4] * batch.getKey().vScale + batch.getKey().vOffset);
                    }
                    for (int i = 3; i >= 0; i--) {
                        tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4] * batch.getKey().vScale + batch.getKey().vOffset);
                    }
                }
                tessellator.draw();
            }
            GL11.glPopAttrib();
            GL11.glPopMatrix();
        }
    }
}
<#-- @formatter:on -->
