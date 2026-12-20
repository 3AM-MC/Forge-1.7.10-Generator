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
import net.minecraft.util.ResourceLocation;
import net.minecraft.world.IBlockAccess;
import org.lwjgl.opengl.GL11;

/**
 * Renders Blockbench JSON block models (format 1.9.0) on Forge 1.7.10.
 * Face UVs in these models are texture pixel coordinates, so they are divided
 * by the real PNG dimensions read from the loaded resource pack.
 */
@SideOnly(Side.CLIENT)
public class CustomModelRenderer implements ISimpleBlockRenderingHandler {

    public static int RENDER_ID = 0;
    private static final CustomModelRenderer INSTANCE = new CustomModelRenderer();
    private static final Map<String, ModelEntry> MODELS = new HashMap<String, ModelEntry>();
    private static final Map<String, ModelData> PARSED = new HashMap<String, ModelData>();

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
<#if renderTypeId(block) == 2>
<#assign modelRaw = block.customModelName!"">
<#assign modelName = modelRaw?split(":")[0]>
        add("${modid}.${block.getModElement().getRegistryName()}", "${modelName?js_string}", tex("${block.texture.format("%s:%s")}")<#list block.getTextureMap().entrySet() as texture>,
                "${texture.getKey()?js_string}", tex("${texture.getValue().format("%s:%s")}")</#list>);
</#if>
</#list>
    }

    private static TextureRef tex(String fullName) {
        int separator = fullName.indexOf(':');
        if (separator < 0) {
            return new TextureRef("${modid}", fullName);
        }
        return new TextureRef(fullName.substring(0, separator), fullName.substring(separator + 1));
    }

    private static void add(String blockName, String model, TextureRef fallback, Object... pairs) {
        Map<String, TextureRef> textures = new HashMap<String, TextureRef>();
        for (int i = 0; i + 1 < pairs.length; i += 2) {
            textures.put((String) pairs[i], (TextureRef) pairs[i + 1]);
        }
        MODELS.put(blockName, new ModelEntry(model, fallback, textures));
    }

    @Override
    public void renderInventoryBlock(Block block, int metadata, int modelId, RenderBlocks renderer) {
    }

    private static ModelEntry findEntry(Block block) {
        String name = block.getUnlocalizedName();
        ModelEntry entry = MODELS.get(name);
        if (entry == null && name.startsWith("tile.")) {
            entry = MODELS.get(name.substring(5));
        }
        if (entry == null) {
            entry = MODELS.get("tile." + name);
        }
        return entry;
    }

    @Override
    public boolean renderWorldBlock(IBlockAccess world, int x, int y, int z, Block block, int modelId, RenderBlocks renderer) {
        ModelEntry entry = findEntry(block);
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
                float[][] quad = buildQuad(box, faceEntry.getKey(), face, texture, x, y, z);
                if (quad != null) {
                    quads.add(quad);
                }
            }
        }
        GL11.glDisable(GL11.GL_CULL_FACE);
        for (Map.Entry<TextureRef, List<float[][]>> batch : batches.entrySet()) {
            mc.renderEngine.bindTexture(batch.getKey().location);
            tessellator.startDrawingQuads();
            tessellator.setBrightness(brightness);
            tessellator.setColorOpaque_F(1.0F, 1.0F, 1.0F);
            for (float[][] quad : batch.getValue()) {
                for (int i = 0; i < 4; i++) {
                    tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4]);
                }
                for (int i = 3; i >= 0; i--) {
                    tessellator.addVertexWithUV(quad[i][0], quad[i][1], quad[i][2], quad[i][3], quad[i][4]);
                }
            }
            tessellator.draw();
        }
        GL11.glEnable(GL11.GL_CULL_FACE);
        mc.renderEngine.bindTexture(TextureMap.locationBlocksTexture);
        tessellator.startDrawingQuads();
        return true;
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
            ResourceLocation location = new ResourceLocation(ref.namespace, "textures/blocks/" + ref.name + ".png");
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
            return ref.width > 0 && ref.height > 0;
        } catch (Exception ex) {
            System.err.println("[${modid}] Missing custom model texture: " + ref.namespace + ":" + ref.name);
            return false;
        }
    }

    private static float[][] buildQuad(Box box, String faceName, Face face, TextureRef texture, int bx, int by, int bz) {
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
            result[i][3] = u / texture.width;
            result[i][4] = v / texture.height;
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

        ModelEntry(String model, TextureRef fallback, Map<String, TextureRef> textures) {
            this.model = model;
            this.fallback = fallback;
            this.textures = textures;
        }
    }

    private static final class TextureRef {
        final String namespace;
        final String name;
        ResourceLocation location;
        int width;
        int height;
        boolean resolved;

        TextureRef(String namespace, String name) {
            this.namespace = namespace;
            this.name = name;
        }
    }

    private static final class ModelData {
        final List<Box> boxes = new ArrayList<Box>();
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
}
<#-- @formatter:on -->
