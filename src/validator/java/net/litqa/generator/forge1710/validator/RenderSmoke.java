package net.litqa.generator.forge1710.validator;

import freemarker.template.Configuration;
import freemarker.template.DefaultObjectWrapperBuilder;
import freemarker.template.Template;
import freemarker.cache.FileTemplateLoader;
import freemarker.cache.MultiTemplateLoader;
import freemarker.cache.TemplateLoader;

import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

/**
 * Renders the shipped templates with a small mock model.
 *
 * <p>This is not a substitute for a real MCreator workspace. It catches
 * FreeMarker data-model mistakes that a syntax-only validator cannot see, such
 * as a missing field or a method that is not exposed by the model wrapper.</p>
 */
public final class RenderSmoke {

    private RenderSmoke() {
    }

    public static void main(String[] args) throws Exception {
        Path templates = Path.of(args[0]);
        Path output = Path.of(args[1]);

        Configuration configuration = new Configuration(Configuration.VERSION_2_3_35);
        // Resolve like the generator does: element templates first, then the
        // shared utility macros (procedures.java.ftl and friends) from utils/.
        configuration.setTemplateLoader(new MultiTemplateLoader(new TemplateLoader[] {
                new FileTemplateLoader(templates.toFile()),
                new FileTemplateLoader(templates.getParent().resolve("utils").toFile()) }));
        configuration.setDefaultEncoding(StandardCharsets.UTF_8.name());
        configuration.setObjectWrapper(
                new DefaultObjectWrapperBuilder(Configuration.VERSION_2_3_35).build());

        Map<String, Object> root = new HashMap<>();
        root.put("package", "com.example.test");
        root.put("modid", "testmod");
        root.put("JavaModName", "TestMod");
        root.put("name", "Ruby");
        root.put("registryname", "ruby");
        root.put("settings", new Settings());
        root.put("JavaConventions", new JavaConventions());
        root.put("w", new WorkspaceProvider());

        Map<String, Object> data = new HashMap<>();
        data.put("rarity", "UNCOMMON");
        data.put("stackSize", 16);
        data.put("damageCount", 0);
        data.put("enchantability", 10);
        data.put("isFood", true);
        data.put("nutritionalValue", 4);
        data.put("saturation", 0.6);
        data.put("isMeat", false);
        data.put("isAlwaysEdible", true);
        data.put("material", "rock");
        data.put("hardness", 2.0);
        data.put("resistance", 10.0);
        data.put("soundOnStep", "GROUND");
        data.put("unbreakable", false);
        data.put("harvestTool", "pickaxe");
        data.put("harvestLevel", 0);
        data.put("lightOpacity", 0);
        data.put("texture", new Texture());
        List<Object> creativeTabs = new ArrayList<>();
        creativeTabs.add(new TabValue("MISC"));
        creativeTabs.add(new TabValue("CUSTOM:ruby_tab"));
        data.put("creativeTabs", creativeTabs);
        root.put("data", data);
        root.put("generator", new Generator());

        List<ItemWrapper> items = new ArrayList<>();
        items.add(new ItemWrapper());
        List<TabWrapper> tabs = new ArrayList<>();
        tabs.add(new TabWrapper());
        List<BlockWrapper> blocks = new ArrayList<>();
        blocks.add(new BlockWrapper());
        Map<String, Object> types = new HashMap<>();
        types.put("items", items);
        types.put("tabs", tabs);
        types.put("blocks", blocks);
        root.put("types", types);

        Files.createDirectories(output);
        render(configuration, root, "modbase/mod.java.ftl", output.resolve("TestMod.java"));
        render(configuration, root, "modbase/mcmod.info.ftl", output.resolve("mcmod.info"));
        render(configuration, root, "elementinits/items.java.ftl", output.resolve("TestModItems.java"));
        render(configuration, root, "elementinits/tabs.java.ftl", output.resolve("TestModTabs.java"));
        render(configuration, root, "elementinits/blocks.java.ftl", output.resolve("TestModBlocks.java"));
        render(configuration, root, "item/item.java.ftl", output.resolve("RubyItem.java"));
        render(configuration, root, "block/block.java.ftl", output.resolve("RubyBlock.java"));

        renderPlants(configuration, root, output);
        renderToolAndBucket(configuration, root, templates, output);

        System.out.println("RENDER SMOKE PASSED: " + output.toAbsolutePath());
    }

    /**
     * Renders the fishing rod and fluid bucket templates and checks the fixes
     * for the custom rod identity and the empty bucket texture fallback.
     */
    private static void renderToolAndBucket(Configuration configuration, Map<String, Object> baseRoot,
            Path templates, Path output) throws Exception {
        Map<String, Object> toolData = new HashMap<>();
        toolData.put("toolType", "Fishing rod");
        toolData.put("rarity", "COMMON");
        toolData.put("usageCount", 64);
        toolData.put("efficiency", 2);
        toolData.put("damageVsEntity", 1);
        toolData.put("enchantability", 10);
        toolData.put("texture", new Texture("ruby_rod"));
        List<Object> toolTabs = new ArrayList<>();
        toolTabs.add(new TabValue("TOOLS"));
        toolData.put("creativeTabs", toolTabs);
        toolData.put("repairItems", new ArrayList<>());
        Map<String, Object> toolRoot = new HashMap<>(baseRoot);
        toolRoot.put("data", toolData);
        toolRoot.put("name", "Ruby");
        toolRoot.put("registryname", "ruby_rod");
        String toolCode = render(configuration, toolRoot, "tool/tool.java.ftl",
                output.resolve("RubyRodItem.java"));
        require(toolCode.contains("extends ItemFishingRod"), "A fishing rod must extend ItemFishingRod");
        require(toolCode.contains("register.registerIcon(this.getIconString())"),
                "A fishing rod must register its own base icon");
        require(toolCode.contains("registerIcons(net.minecraft.client.renderer.texture.IIconRegister register)"),
                "A fishing rod must use the 1.7.10 IIconRegister type for its icon callback");
        require(toolCode.contains("return this.itemIcon;"),
                "A fishing rod without a cast texture must reuse the base icon");
        require(toolCode.contains("new FishHook(worldIn, player)"),
                "A fishing rod must cast its own hook subclass");
        require(toolCode.contains("extends EntityFishHook"), "The custom hook must extend EntityFishHook");
        require(toolCode.contains("new ItemStack(Items.fishing_rod, held.stackSize, held.getItemDamage())"),
                "The custom hook must present the vanilla rod identity while preserving the held stack size and damage");
        require(toolCode.contains("setTagCompound(") && toolCode.contains("stackTagCompound.copy()"),
                "The custom hook must copy the held rod's NBT onto the temporary vanilla rod");
        require(toolCode.contains("mainInventory[slot] = held;"),
                "The custom hook must restore the original rod stack and its NBT");

        Map<String, Object> bucketData = new HashMap<>();
        bucketData.put("textureBucket", "");
        bucketData.put("rarity", "COMMON");
        bucketData.put("creativeTabs", new ArrayList<>());
        Map<String, Object> bucketRoot = new HashMap<>(baseRoot);
        bucketRoot.put("data", bucketData);
        bucketRoot.put("name", "FirstFluid");
        bucketRoot.put("registryname", "first_fluid");
        String bucketCode = render(configuration, bucketRoot, "fluid/fluidbucket.java.ftl",
                output.resolve("FirstFluidBucket.java"));
        require(bucketCode.contains("setTextureName(\"bucket_empty\");"),
                "An empty fluid bucket texture must fall back to the vanilla bucket icon");
        require(!bucketCode.contains("setTextureName(\"bucket\");"),
                "An empty fluid bucket must not reference the missing bucket icon");

        String buildScript = Files.readString(
                templates.getParent().resolve("workspacebase/build.gradle"), StandardCharsets.UTF_8);
        require(buildScript.contains("-XX:+UseG1GC"), "Development clients must use G1GC");
        require(buildScript.contains("maxHeapSize = '2g'"), "Development client heap must stay bounded");

        String runOptions = Files.readString(
                templates.getParent().resolve("workspacebase/run/options.txt"), StandardCharsets.UTF_8);
        require(runOptions.contains("renderDistance:5"), "Development clients must start with a light render distance");
        require(runOptions.contains("fancyGraphics:false"), "Development clients must start with fast graphics");
        require(runOptions.contains("mipmapLevels:2"), "Development clients must start with a light mipmap level");
        require(runOptions.contains("enableVsync:false"), "Development clients must not be capped by vsync");
    }

    /**
     * Renders the plant template for every supported plant layout and checks
     * the code shapes that differ between them.
     */
    private static void renderPlants(Configuration configuration, Map<String, Object> baseRoot,
            Path output) throws Exception {
        // Normal plant: the empty MItemBlock-style drop must not become a drop stack.
        PlantData normal = new PlantData("normal", "ruby_flower");
        Map<String, Object> normalRoot = plantRoot(baseRoot, normal, "RubyFlower", "ruby_flower");
        String normalCode = render(configuration, normalRoot, "plant/plant.java.ftl",
                output.resolve("RubyFlowerBlock.java"));
        require(!normalCode.contains("new ItemStack(,") && !normalCode.contains("new ItemStack( "),
                "An empty custom drop must not produce an ItemStack");
        require(normalCode.contains("Item item = Item.getItemFromBlock(this);"),
                "A plant without custom drop must fall back to its own item form");
        require(normalCode.contains("drops.add(new ItemStack(item, 1, damageDropped(metadata)));"),
                "The default plant drop must use the configured drop amount");
        require(normalCode.contains("Block.soundTypeGrass"),
                "A StepSound bean must be read through getUnmappedValue");
        require(!normalCode.contains("BlockDoublePlant"), "A normal plant is not a double plant");

        // Normal plant with a custom drop item from another block element.
        PlantData custom = new PlantData("normal", "ruby_flower");
        custom.setCustomDrop(new McItemValue("CUSTOM:ruby_drop", ""));
        custom.setDropAmount(2);
        String customCode = render(configuration, plantRoot(baseRoot, custom, "RubyFlower", "ruby_flower"),
                "plant/plant.java.ftl", output.resolve("RubyFlowerCustomDropBlock.java"));
        require(customCode.contains(
                "drops.add(new ItemStack(com.example.test.init.TestModBlocks.RUBY_DROP, 2));"),
                "A custom plant drop must be resolved through the block initializer");

        // Double plant with separate top and bottom textures.
        PlantData tall = new PlantData("double", "ruby_tall_top");
        tall.setTextureBottom(new Texture("ruby_tall_bottom"));
        Map<String, Object> tallRoot = plantRoot(baseRoot, tall, "RubyTall", "ruby_tall");
        String tallCode = render(configuration, tallRoot, "plant/plant.java.ftl",
                output.resolve("RubyTallBlock.java"));
        require(tallCode.contains("extends BlockDoublePlant"), "A double plant must extend BlockDoublePlant");
        require(tallCode.contains("reg.registerIcon(\"testmod:ruby_tall_top\");"),
                "The upper texture must be registered");
        require(tallCode.contains("reg.registerIcon(\"testmod:ruby_tall_bottom\");"),
                "The lower texture must be registered separately");
        require(tallCode.contains("func_149888_a"), "The double plant must supply both renderer icons");
        require(tallCode.contains("PLANT_TYPE = 1"), "The double plant must avoid the sunflower plant type");
        require(tallCode.contains("metadata & UPPER_BIT"), "The upper double plant half must not drop items");
        require(tallCode.contains("getSubBlocks(Item itemIn, CreativeTabs tab, List list)"),
                "A double plant must not list the vanilla subtypes");
        require(tallCode.contains("onBlockPlacedBy(World worldIn"),
                "A double plant must place both halves with the generated plant type");

        // Double plant without a bottom texture falls back to the top texture.
        PlantData tallFallback = new PlantData("double", "ruby_tall_top");
        String fallbackCode = render(configuration,
                plantRoot(baseRoot, tallFallback, "RubyTall", "ruby_tall"),
                "plant/plant.java.ftl", output.resolve("RubyTallFallbackBlock.java"));
        require(fallbackCode.contains("bottomIcon = reg.registerIcon(\"testmod:ruby_tall_top\");"),
                "The bottom texture must fall back to the top texture");
        require(!fallbackCode.contains("ruby_tall_bottom"),
                "No lower texture name may be referenced when the bottom texture is empty");

        // Growable plant with configured ground blocks.
        PlantData growable = new PlantData("growapable", "ruby_cane");
        growable.getCanBePlacedOn().add(new McItemValue("Blocks.SAND", "Blocks.sand"));
        growable.setGrowapableMaxHeight(4);
        String growableCode = render(configuration, plantRoot(baseRoot, growable, "RubyCane", "ruby_cane"),
                "plant/plant.java.ftl", output.resolve("RubyCaneBlock.java"));
        require(growableCode.contains("ground == this || ground == Blocks.sand"),
                "Growable plants must accept themselves and configured ground blocks");
        require(growableCode.contains("height < 4"), "The configured growable height must be used");

        // Sapling.
        PlantData sapling = new PlantData("sapling", "ruby_sapling");
        String saplingCode = render(configuration, plantRoot(baseRoot, sapling, "RubySapling", "ruby_sapling"),
                "plant/plant.java.ftl", output.resolve("RubySaplingBlock.java"));
        require(saplingCode.contains("extends BlockSapling"), "A sapling must extend BlockSapling");
        require(saplingCode.contains("registerBlockIcons"), "A sapling must register its own icon");

        // Initializer for all rendered plants.
        Map<String, Object> initRoot = new HashMap<>(baseRoot);
        List<PlantWrapper> plants = new ArrayList<>();
        plants.add(new PlantWrapper("single", "Single"));
        plants.add(new PlantWrapper("double", "Double"));
        Map<String, Object> initTypes = new HashMap<>();
        initTypes.put("plants", plants);
        initRoot.put("types", initTypes);
        String initCode = render(configuration, initRoot, "plant/plants_init.java.ftl",
                output.resolve("TestModPlants.java"));
        require(initCode.contains("public static final Block SINGLE = new com.example.test.block.SingleBlock();"),
                "The plants initializer must instantiate each plant block");
        require(initCode.contains(
                        "GameRegistry.registerBlock(SINGLE, com.example.test.block.SingleBlock.PlantItem.class, \"single\");"),
                "The plants initializer must register each plant with its PlantItem");
    }

    private static Map<String, Object> plantRoot(Map<String, Object> baseRoot, PlantData plant,
            String name, String registryName) {
        Map<String, Object> root = new HashMap<>(baseRoot);
        root.put("data", plant);
        root.put("name", name);
        root.put("registryname", registryName);
        List<PlantWrapper> plants = new ArrayList<>();
        plants.add(new PlantWrapper(registryName, name));
        Map<String, Object> types = new HashMap<>();
        types.put("plants", plants);
        root.put("types", types);
        return root;
    }

    private static void require(boolean condition, String message) {
        if (!condition) {
            throw new IllegalStateException("Render smoke check failed: " + message);
        }
    }

    private static String render(Configuration configuration, Map<String, Object> root,
            String templateName, Path output) throws Exception {
        Template template = configuration.getTemplate(templateName);
        StringWriter writer = new StringWriter();
        template.process(root, writer);
        String rendered = writer.toString();
        Files.writeString(output, rendered, StandardCharsets.UTF_8);
        return rendered;
    }

    public static final class Settings {
        public String getModID() {
            return "testmod";
        }

        public String getModName() {
            return "Test Mod";
        }

        public String getDescription() {
            return "A test mod.";
        }

        public String getVersion() {
            return "1.0";
        }

        public String getAuthor() {
            return "LitQA";
        }

        public String getCredits() {
            return "Test credits.";
        }

        public String getWebsiteURL() {
            return "";
        }

        public String getUpdateURL() {
            return "";
        }
    }

    public static final class JavaConventions {
        public String escapeStringForJava(String value) {
            return value.replace("\\", "\\\\").replace("\"", "\\\"");
        }
    }

    public static final class Texture {
        private final String name;

        public Texture() {
            this("ruby");
        }

        public Texture(String name) {
            this.name = name;
        }

        public boolean isEmpty() {
            return name == null || name.isEmpty();
        }

        public String namespace() {
            return "testmod";
        }

        public String name() {
            return name;
        }
    }

    /**
     * Mirrors an MCItem value (MItemBlock): FreeMarker reports both
     * {@code ?is_string} and {@code ?is_hash} as true for this bean.
     */
    public static final class McItemValue {
        private final String unmapped;
        private final String mapped;

        public McItemValue(String unmapped, String mapped) {
            this.unmapped = unmapped;
            this.mapped = mapped;
        }

        public boolean isEmpty() {
            return unmapped == null || unmapped.isEmpty();
        }

        public String getUnmappedValue() {
            return unmapped;
        }

        public String getMappedValue() {
            return mapped;
        }

        public String getMappedValue(int index) {
            return index == 0 ? mapped : "";
        }

        @Override
        public String toString() {
            return mapped;
        }
    }

    /**
     * Mirrors the Plant generatable element. The bean exposes a public
     * textureBottom field and a textureBottom() method with the same name, just
     * like the real element class.
     */
    public static final class PlantData {
        private final String plantType;
        private final Texture texture;
        private Texture textureBottom;
        private Object soundOnStep = new McItemValue("PLANT", "soundTypeGrass");
        private final List<Object> creativeTabs = new ArrayList<>();
        private double hardness;
        private double resistance;
        private int luminance;
        private boolean unbreakable;
        private int growapableMaxHeight = 3;
        private final List<Object> canBePlacedOn = new ArrayList<>();
        private int dropAmount = 1;
        private Object customDrop = new McItemValue("", "");
        private int xpAmountMin;
        private int xpAmountMax;
        private boolean isReplaceable;
        private int flammability;
        private int fireSpreadSpeed;

        public PlantData(String plantType, String texture) {
            this.plantType = plantType;
            this.texture = new Texture(texture);
            this.creativeTabs.add(new TabValue("DECORATIONS"));
            this.creativeTabs.add(new TabValue("CUSTOM:ruby_tab"));
        }

        public String getPlantType() {
            return plantType;
        }

        public Texture getTexture() {
            return texture;
        }

        public Texture getTextureBottom() {
            return textureBottom;
        }

        public Object getSoundOnStep() {
            return soundOnStep;
        }

        public List<Object> getCreativeTabs() {
            return creativeTabs;
        }

        public double getHardness() {
            return hardness;
        }

        public double getResistance() {
            return resistance;
        }

        public int getLuminance() {
            return luminance;
        }

        public boolean getUnbreakable() {
            return unbreakable;
        }

        public int getGrowapableMaxHeight() {
            return growapableMaxHeight;
        }

        public List<Object> getCanBePlacedOn() {
            return canBePlacedOn;
        }

        public int getDropAmount() {
            return dropAmount;
        }

        public Object getCustomDrop() {
            return customDrop;
        }

        public int getXpAmountMin() {
            return xpAmountMin;
        }

        public int getXpAmountMax() {
            return xpAmountMax;
        }

        public boolean getIsReplaceable() {
            return isReplaceable;
        }

        public int getFlammability() {
            return flammability;
        }

        public int getFireSpreadSpeed() {
            return fireSpreadSpeed;
        }

        public void setTextureBottom(Texture textureBottom) {
            this.textureBottom = textureBottom;
        }

        public void setCustomDrop(Object customDrop) {
            this.customDrop = customDrop;
        }

        public void setDropAmount(int dropAmount) {
            this.dropAmount = dropAmount;
        }

        public void setGrowapableMaxHeight(int growapableMaxHeight) {
            this.growapableMaxHeight = growapableMaxHeight;
        }

        public Texture textureBottom() {
            return textureBottom == null || textureBottom.isEmpty() ? texture : textureBottom;
        }
    }

    public static final class WorkspaceProvider {
        public WorkspaceMock getWorkspace() {
            return new WorkspaceMock();
        }
    }

    public static final class WorkspaceMock {
        public ModElement getModElementByName(String name) {
            if ("ruby_drop".equals(name)) {
                return new ModElement("ruby_drop", "RubyDrop", "block");
            }
            if ("ruby".equals(name)) {
                return new ModElement("ruby", "Ruby", "item");
            }
            return null;
        }
    }

    public static final class PlantWrapper {
        private final String registryName;
        private final String name;

        public PlantWrapper(String registryName, String name) {
            this.registryName = registryName;
            this.name = name;
        }

        public ModElement getModElement() {
            return new ModElement(registryName, name, "plant");
        }
    }

    public static final class ItemWrapper {
        public ModElement getModElement() {
            return new ModElement();
        }
    }

    public static final class BlockWrapper {
        public ModElement getModElement() {
            return new ModElement("ruby_block", "Ruby");
        }

        public boolean getHasInventory() {
            return false;
        }

        public int renderType() {
            return 0;
        }
    }

    public static final class TabWrapper {
        public ModElement getModElement() {
            return new ModElement("ruby_tab", "Ruby Tab");
        }

        public boolean isShowSearch() {
            return true;
        }

        public ItemValue getIcon() {
            return new ItemValue("Items.APPLE", "Items.apple");
        }
    }

    public static final class TabValue {
        private final String value;

        public TabValue(String value) {
            this.value = value;
        }

        public String getUnmappedValue() {
            return value;
        }

        public String getMappedValue(int index) {
            return index == 0 ? value : "";
        }
    }

    public static final class ItemValue {
        private final String unmapped;
        private final String mapped;

        public ItemValue(String unmapped, String mapped) {
            this.unmapped = unmapped;
            this.mapped = mapped;
        }

        public String getUnmappedValue() {
            return unmapped;
        }

        public String getMappedValue(int index) {
            return index == 0 ? mapped : "";
        }

        public boolean isEmpty() {
            return unmapped == null || unmapped.isEmpty();
        }
    }

    public static final class Generator {
        public String map(String value, String mapping) {
            if ("materials".equals(mapping)) {
                return value;
            }
            if ("stepsounds".equals(mapping)) {
                if ("GROUND".equals(value)) {
                    return "soundTypeGravel";
                }
                if ("PLANT".equals(value)) {
                    return "soundTypeGrass";
                }
                return "soundTypeStone";
            }
            if ("effects".equals(mapping)) {
                return "Potion.moveSpeed";
            }
            return "CreativeTabs.tabMisc";
        }

        public String getRegistryNameFromFullName(String value) {
            return value.replace("CUSTOM:", "");
        }
    }

    public static final class ModElement {
        private final String registryName;
        private final String name;
        private final String typeString;

        public ModElement() {
            this("ruby", "Ruby", "item");
        }

        public ModElement(String registryName, String name) {
            this(registryName, name, "block");
        }

        public ModElement(String registryName, String name, String typeString) {
            this.registryName = registryName;
            this.name = name;
            this.typeString = typeString;
        }

        public String getTypeString() {
            return typeString;
        }

        public String getRegistryName() {
            return registryName;
        }

        public String getRegistryNameUpper() {
            return registryName.toUpperCase(Locale.ROOT);
        }

        public String getName() {
            return name;
        }
    }
}
