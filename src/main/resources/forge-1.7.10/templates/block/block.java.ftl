<#-- @formatter:off -->
<#--
  Forge 1.7.10 block.

  A plain block stays a stateless full cube. When the element has an inventory,
  the block gets a TileEntity (see block/tileentity.java.ftl) and, if enabled, a
  comparator output. onBlockActivated is only emitted when the element opens a
  bound GUI on right click or runs an onRightClicked procedure, so plain blocks
  keep the cheap default activation path.
-->
<#include "/creativeTabs.ftl">
<#include "/procedures.java.ftl">
<#function renderTypeId(b)>
    <#local rt = -1>
    <#if b.renderType??>
        <#attempt>
            <#local rt = b.renderType()>
        <#recover>
            <#attempt>
                <#local rt = b.renderType>
            <#recover>
            </#attempt>
        </#attempt>
    </#if>
    <#-- Converted workspace slabs expose their base through blockBase while the
         runtime renderType getter reports the legacy sentinel -1. -->
    <#if rt == -1 && (b.blockBase!"") == "Slab">
        <#return 11>
    </#if>
    <#if rt < 0>
        <#return 0>
    </#if>
    <#return rt>
</#function>
<#assign renderType = renderTypeId(data)>
<#assign blockBase = (data.blockBase!"")>
<#--
  Converted workspaces describe the special vanilla block behaviour through
  blockBase while renderType is only the generic renderer hint (usually 11 for
  everything that is not a plain cube). Give these bases private template
  codes so they do not fall into the slab/model branches below.
-->
<#if blockBase == "Door">
    <#assign renderType = 20>
<#elseif blockBase == "TrapDoor">
    <#assign renderType = 21>
<#elseif blockBase == "Fence">
    <#assign renderType = 22>
<#elseif blockBase == "FenceGate">
    <#assign renderType = 23>
<#elseif blockBase == "Stairs">
    <#assign renderType = 24>
<#elseif blockBase == "Wall">
    <#assign renderType = 25>
</#if>
<#function faceTex tex fallback>
    <#local t = tex>
    <#attempt>
        <#local t = tex()>
    <#recover>
    </#attempt>
    <#if t?? && t?has_content && t.name()?has_content>
        <#return t.namespace() + ":" + t.name()>
    <#else>
        <#return fallback>
    </#if>
</#function>
<#assign fallbackTexture = modid + ":" + registryname>
<#if data.texture?has_content>
    <#assign fallbackTexture = data.texture.namespace() + ":" + data.texture.name()>
</#if>
package ${package}.block;

import java.util.List;
import java.util.Random;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
<#if renderType == 20>
import net.minecraft.block.BlockDoor;
import net.minecraft.client.renderer.IconFlipped;
<#elseif renderType == 21>
import net.minecraft.block.BlockTrapDoor;
<#elseif renderType == 22>
import net.minecraft.block.BlockFence;
<#elseif renderType == 23>
import net.minecraft.block.BlockFenceGate;
<#elseif renderType == 24>
import net.minecraft.block.BlockStairs;
import net.minecraft.init.Blocks;
<#elseif renderType == 25>
import net.minecraft.block.BlockWall;
import net.minecraft.init.Blocks;
</#if>
import net.minecraft.block.material.Material;
import net.minecraft.client.renderer.texture.IIconRegister;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.inventory.Container;
import net.minecraft.inventory.IInventory;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.tileentity.TileEntity;
import net.minecraft.util.AxisAlignedBB;
import net.minecraft.util.IIcon;
import net.minecraft.world.IBlockAccess;
import net.minecraft.world.World;
<#assign hasLuminanceProcedure = hasProcedure(data.luminance)>
import net.minecraftforge.common.util.ForgeDirection;
import ${package}.util.MCBlockState;
<#assign hasAnyBlockProcedure = hasProcedure(data.onRightClicked) || hasLuminanceProcedure || hasProcedure(data.onBlockAdded) || hasProcedure(data.onTickUpdate) || hasProcedure(data.onRedstoneOn) || hasProcedure(data.onRedstoneOff) || hasProcedure(data.placingCondition) || hasProcedure(data.onDestroyedByPlayer) || hasProcedure(data.onEntityWalksOn)>
<#if hasAnyBlockProcedure>
import ${package}.procedures.*;
</#if>

<#assign hasInventory = (data.hasInventory!false)>
<#assign opensGui = (data.openGUIOnRightClick!false) && (data.guiBoundTo!"")?has_content>
<#assign hasComparator = hasInventory && (data.inventoryComparatorPower!false)>
<#assign dropsInventory = hasInventory && (data.inventoryDropWhenDestroyed!false)>
<#assign hasRedstoneLit = false>
<#assign hasRedstonePowered = false>
<#list (data.customProperties![]) as pv>
    <#if pv.property().name == "LIT"><#assign hasRedstoneLit = true></#if>
    <#if pv.property().name == "POWERED"><#assign hasRedstonePowered = true></#if>
</#list>
<#assign hasRedstoneState = hasRedstoneLit || hasRedstonePowered>
<#assign hasRedstoneOnHandler = hasProcedure(data.onRedstoneOn)>
<#assign hasRedstoneOffHandler = hasProcedure(data.onRedstoneOff)>
<#assign hasExplicitRedstoneHandler = hasRedstoneOnHandler || hasRedstoneOffHandler>
<#assign hasRedstoneHandlers = hasRedstoneState || hasExplicitRedstoneHandler>
<#-- A block declaring both LIT and POWERED latches its light on a rising edge;
     a block with only LIT follows the signal. Explicit procedures own LIT. -->
<#assign isToggleLight = hasRedstoneLit && hasRedstonePowered>
<#assign fixedLuminance = 0>
<#if data.luminance?? && !hasLuminanceProcedure>
    <#assign fixedLuminance = data.luminance.getFixedValue()>
</#if>
<#assign hasFixedLuminance = !hasLuminanceProcedure && fixedLuminance != 0>
<#assign useAutomaticRedstoneLight = hasRedstoneLit && !hasLuminanceProcedure && !hasFixedLuminance>
<#assign hasStateJson = false>
<#list (data.states![]) as state>
<#if (state.renderType!0) == 2>
<#assign hasStateJson = true>
</#if>
</#list>

<#assign baseClassName = "Block">
<#if renderType == 20><#assign baseClassName = "BlockDoor">
<#elseif renderType == 21><#assign baseClassName = "BlockTrapDoor">
<#elseif renderType == 22><#assign baseClassName = "BlockFence">
<#elseif renderType == 23><#assign baseClassName = "BlockFenceGate">
<#elseif renderType == 24><#assign baseClassName = "BlockStairs">
<#elseif renderType == 25><#assign baseClassName = "BlockWall">
</#if>
<#assign rotationProperty = "">
<#assign rotationValues = []>
<#assign rotationMode = data.rotationMode!0>
<#if baseClassName == "Block">
    <#if rotationMode == 1 || rotationMode == 3>
        <#assign rotationProperty = "facing">
        <#assign rotationValues = ["north", "east", "south", "west"]>
    <#elseif rotationMode == 2 || rotationMode == 4>
        <#assign rotationProperty = "facing">
        <#assign rotationValues = ["down", "up", "north", "south", "west", "east"]>
    <#elseif rotationMode == 5>
        <#assign rotationProperty = "axis">
        <#assign rotationValues = ["y", "x", "z"]>
    </#if>
</#if>
<#assign customPropCount = (data.customProperties![])?size>

public class ${name}Block extends ${baseClassName} {

<#if customPropCount gt 0 || rotationProperty != "">
    static {
        MCBlockState.registerSchema(${name}Block.class,
<#list data.customProperties as pv>
<#assign prop = pv.property()>
<#assign defaultValue = pv.value()>
<#if prop.arrayData??>
                <#-- 1.7.10 stores block metadata in four bits. Only the default
                     and the values referenced by explicit states need an enum
                     slot, so unused Blockbench values must not consume bits. -->
                <#assign enumValues = []>
                <#list (data.getDefinedStates()![]) as combination>
                    <#list combination.stateMap.entrySet() as entry>
                        <#if entry.getKey().name == prop.name>
                            <#assign enumValue = entry.getValue()?string>
                            <#if enumValue != (defaultValue?string) && !enumValues?seq_contains(enumValue)>
                                <#assign enumValues = enumValues + [enumValue]>
                            </#if>
                        </#if>
                    </#list>
                </#list>
                new String[] { "E", "${prop.name?js_string}", "${(defaultValue?string)?js_string}"<#list enumValues as value>, "${value?js_string}"</#list> }<#if pv_has_next || rotationProperty != "">,</#if>
<#elseif prop.min??>
                new String[] { "I", "${prop.name?js_string}", "${prop.min?c}", "${prop.max?c}" }<#if pv_has_next || rotationProperty != "">,</#if>
<#else>
                new String[] { "B", "${prop.name?js_string}" }<#if pv_has_next || rotationProperty != "">,</#if>
</#if>
</#list>
<#if rotationProperty != "">
                new String[] { "E", "${rotationProperty}", <#list rotationValues as value>"${value}"<#if value_has_next>, </#if></#list> }
</#if>
        );
    }

</#if>
<#if renderType == 10>
    @SideOnly(Side.CLIENT)
    private IIcon iconBottom;
    @SideOnly(Side.CLIENT)
    private IIcon iconTop;
    @SideOnly(Side.CLIENT)
    private IIcon iconFront;
    @SideOnly(Side.CLIENT)
    private IIcon iconBack;
    @SideOnly(Side.CLIENT)
    private IIcon iconRight;
    @SideOnly(Side.CLIENT)
    private IIcon iconLeft;
</#if>

    public ${name}Block() {
        <#assign stepSound = generator.map((data.soundOnStep!"stone"), "stepsounds")>
        <#assign supportedStepSounds = ["soundTypeGravel", "soundTypeWood", "soundTypeGrass", "soundTypeStone",
            "soundTypeMetal", "soundTypeGlass", "soundTypeCloth", "soundTypeSand", "soundTypeSnow",
            "soundTypeLadder", "soundTypeAnvil", "soundTypePiston"]>
        <#if !supportedStepSounds?seq_contains(stepSound)>
            <#assign stepSound = "soundTypeStone">
        </#if>
        <#assign materialName = ((data.material!"")?has_content)?then(data.material, "rock")>
        <#assign materialName = generator.map(materialName, "materials")>
<#if renderType == 20>
        super(Material.${materialName});
<#elseif renderType == 21>
        super(Material.${materialName});
<#elseif renderType == 22>
        super("${fallbackTexture}", Material.${materialName});
<#elseif renderType == 23>
        super();
<#elseif renderType == 24>
        super(Blocks.stone, 0);
<#elseif renderType == 25>
        super(Blocks.stone);
<#else>
        super(Material.${materialName});
</#if>
        setBlockName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setBlockTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setBlockTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
        setHardness(${(data.hardness!1.0)?c}f);
        setResistance(${(data.resistance!10.0)?c}f);
        setStepSound(Block.${stepSound});
        <#if (data.unbreakable)!false>
        setBlockUnbreakable();
        </#if>
        <#if (data.harvestTool!"")?has_content>
        setHarvestLevel("${data.harvestTool}", ${(data.harvestLevel!0)});
        </#if>
        <#if (data.lightOpacity!0) != 0>
        setLightOpacity(${data.lightOpacity});
        </#if>
        <#if hasFixedLuminance>
        setLightLevel(${(fixedLuminance / 15.0)?c}f);
        </#if>
<#if renderType == 12 || renderType == 13>
        setBlockBounds(0.125F, 0.0F, 0.125F, 0.875F, 1.0F, 0.875F);
</#if>
    }

<#if renderType == 10>
    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister registry) {
        <#assign topName = faceTex((data.textureTop)!"", fallbackTexture)>
        <#assign frontName = faceTex((data.textureFront)!"", fallbackTexture)>
        <#assign backName = faceTex((data.textureBack)!"", fallbackTexture)>
        <#assign rightName = faceTex((data.textureRight)!"", fallbackTexture)>
        <#assign leftName = faceTex((data.textureLeft)!"", fallbackTexture)>
        this.iconBottom = registry.registerIcon("${fallbackTexture}");
        this.iconTop = registry.registerIcon("${topName}");
        this.iconFront = registry.registerIcon("${frontName}");
        this.iconBack = registry.registerIcon("${backName}");
        this.iconRight = registry.registerIcon("${rightName}");
        this.iconLeft = registry.registerIcon("${leftName}");
        this.blockIcon = this.iconTop;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int metadata) {
<#if rotationProperty == "facing">
        String _facing = MCBlockState.getEnumProperty(new MCBlockState(this, metadata), "facing");
        int _facingIndex = "east".equals(_facing) ? 1 : ("south".equals(_facing) ? 2 : ("west".equals(_facing) ? 3 : ("north".equals(_facing) ? 0 : -1)));
        if (_facingIndex >= 0 && side >= 2) {
            int _relative = side == 2 ? 0 : (side == 5 ? 1 : (side == 3 ? 2 : 3));
            switch ((_relative - _facingIndex + 4) % 4) {
                case 0: return this.iconFront;
                case 1: return this.iconLeft;
                case 2: return this.iconBack;
                default: return this.iconRight;
            }
        }
<#elseif rotationProperty == "axis">
        String _axis = MCBlockState.getEnumProperty(new MCBlockState(this, metadata), "axis");
        if ("x".equals(_axis)) {
            if (side == 4 || side == 5) return this.iconTop;
            return side == 0 || side == 1 ? this.iconFront : this.iconFront;
        } else if ("z".equals(_axis)) {
            if (side == 2 || side == 3) return this.iconTop;
            return this.iconFront;
        }
</#if>
        switch (side) {
            case 0: return this.iconBottom;
            case 1: return this.iconTop;
            case 2: return this.iconFront;
            case 3: return this.iconBack;
            case 4: return this.iconRight;
            default: return this.iconLeft;
        }
    }
</#if>

<#if false && renderType == 11>
    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister registry) {
        <#assign topName = faceTex((data.textureTop)!"", fallbackTexture)>
        <#assign frontName = faceTex((data.textureFront)!"", fallbackTexture)>
        this.iconBottom = registry.registerIcon("${fallbackTexture}");
        this.iconTop = registry.registerIcon("${topName}");
        this.iconFront = registry.registerIcon("${frontName}");
        this.blockIcon = this.iconTop;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int metadata) {
        switch (side) {
            case 0: return this.iconBottom;
            case 1: return this.iconTop;
            default: return this.iconFront;
        }
    }

    @Override
    public boolean isOpaqueCube() {
        return false;
    }

    @Override
    public boolean renderAsNormalBlock() {
        return false;
    }

    @Override
    public void setBlockBoundsBasedOnState(IBlockAccess world, int x, int y, int z) {
        int metadata = world.getBlockMetadata(x, y, z);
        if (metadata == 1) {
            setBlockBounds(0.0F, 0.0F, 0.0F, 1.0F, 1.0F, 1.0F);
        } else if ((metadata & 8) != 0) {
            setBlockBounds(0.0F, 0.5F, 0.0F, 1.0F, 1.0F, 1.0F);
        } else {
            setBlockBounds(0.0F, 0.0F, 0.0F, 1.0F, 0.5F, 1.0F);
        }
    }

    @Override
    public void setBlockBoundsForItemRender() {
        setBlockBounds(0.0F, 0.0F, 0.0F, 1.0F, 0.5F, 1.0F);
    }

    @Override
    public AxisAlignedBB getCollisionBoundingBoxFromPool(World world, int x, int y, int z) {
        setBlockBoundsBasedOnState(world, x, y, z);
        return super.getCollisionBoundingBoxFromPool(world, x, y, z);
    }

    @Override
    public AxisAlignedBB getSelectedBoundingBoxFromPool(World world, int x, int y, int z) {
        setBlockBoundsBasedOnState(world, x, y, z);
        return super.getSelectedBoundingBoxFromPool(world, x, y, z);
    }

    @Override
    public int onBlockPlaced(World world, int x, int y, int z, int side, float hitX, float hitY, float hitZ, int metadata) {
        if (side == 0) {
            return 8;
        }
        if (side != 1 && hitY > 0.5F) {
            return 8;
        }
        return 0;
    }

    @Override
    public void onNeighborBlockChange(World world, int x, int y, int z, Block neighbor) {
        if (world.isRemote) {
            return;
        }
<#if hasRedstoneHandlers>
updateRedstoneState(world, x, y, z);
</#if>
        int metadata = world.getBlockMetadata(x, y, z);
        if (metadata != 0 && metadata != 8) {
            return;
        }
        int otherY = metadata == 0 ? y + 1 : y - 1;
        if (otherY < 0 || otherY > 255) {
            return;
        }
        if (world.getBlock(x, otherY, z) == this) {
            int otherMeta = world.getBlockMetadata(x, otherY, z);
            if ((metadata == 0 && otherMeta == 8) || (metadata == 8 && otherMeta == 0)) {
                world.setBlockMetadataWithNotify(x, y, z, 1, 3);
                world.setBlockToAir(x, otherY, z);
            }
        }
    }

    @Override
    public int damageDropped(int metadata) {
        return 0;
    }

    @Override
    public void dropBlockAsItemWithChance(World world, int x, int y, int z, int metadata, float chance, int fortune) {
        if (!world.isRemote) {
            if (metadata == 1) {
                dropBlockAsItem(world, x, y, z, new ItemStack(this, 1, 0));
                dropBlockAsItem(world, x, y, z, new ItemStack(this, 1, 0));
            } else {
                dropBlockAsItem(world, x, y, z, new ItemStack(this, 1, 0));
            }
        }
    }
</#if>

<#if rotationProperty != "">
    @Override
    public int onBlockPlaced(World world, int x, int y, int z, int side, float hitX, float hitY, float hitZ, int metadata) {
        ForgeDirection placedDirection = ForgeDirection.getOrientation(side);
<#if rotationMode == 1 || rotationMode == 3>
        MCBlockState.setPlacementFacing(placedDirection);
        return metadata;
<#elseif rotationMode == 2 || rotationMode == 4>
        if (MCBlockState.hasProperty(this, "facing")) {
            return MCBlockState.setProperty(this, metadata, "facing", placedDirection.name().toLowerCase(java.util.Locale.ENGLISH));
        }
        MCBlockState.setPlacementFacing(placedDirection);
        return metadata;
<#else>
        if (MCBlockState.hasProperty(this, "axis")) {
            String axis = (placedDirection == ForgeDirection.UP || placedDirection == ForgeDirection.DOWN) ? "y"
                    : ((placedDirection == ForgeDirection.EAST || placedDirection == ForgeDirection.WEST) ? "x" : "z");
            return MCBlockState.setProperty(this, metadata, "axis", axis);
        }
        return metadata;
</#if>
    }

    @Override
    public void onBlockPlacedBy(World world, int x, int y, int z, net.minecraft.entity.EntityLivingBase placer, ItemStack stack) {
        super.onBlockPlacedBy(world, x, y, z, placer, stack);
<#if rotationMode == 1 || rotationMode == 3>
        if (placer != null) {
            int yawIndex = net.minecraft.util.MathHelper.floor_double((double) (placer.rotationYaw * 4.0F / 360.0F) + 0.5D) & 3;
            String facing = yawIndex == 0 ? "north" : (yawIndex == 1 ? "east" : (yawIndex == 2 ? "south" : "west"));
            int currentMeta = world.getBlockMetadata(x, y, z);
            if (MCBlockState.hasProperty(this, "facing")) {
                int nextMeta = MCBlockState.setProperty(this, currentMeta, "facing", facing);
                if (nextMeta != currentMeta) {
                    world.setBlockMetadataWithNotify(x, y, z, nextMeta, 3);
                }
            }
        }
</#if>
        MCBlockState.clearPlacementFacing();
    }
</#if>

<#if renderType == 12 || renderType == 13>
    @Override
    public boolean isOpaqueCube() {
        return false;
    }

    @Override
    public boolean renderAsNormalBlock() {
        return false;
    }

    @Override
    public int getRenderType() {
        return <#if hasStateJson>${package}.init.${JavaModName}Blocks.CUSTOM_MODEL_RENDER_ID<#else>1</#if>;
    }

    @Override
    public AxisAlignedBB getCollisionBoundingBoxFromPool(World world, int x, int y, int z) {
        return null;
    }
</#if>

<#if renderType == 20>
    @SideOnly(Side.CLIENT)
    private IIcon[] doorUpperIcons;
    @SideOnly(Side.CLIENT)
    private IIcon[] doorLowerIcons;

    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister registry) {
        <#assign upperName = faceTex((data.textureTop)!"", fallbackTexture)>
        this.doorUpperIcons = new IIcon[2];
        this.doorLowerIcons = new IIcon[2];
        this.doorUpperIcons[0] = registry.registerIcon("${upperName}");
        this.doorLowerIcons[0] = registry.registerIcon("${fallbackTexture}");
        this.doorUpperIcons[1] = new IconFlipped(this.doorUpperIcons[0], true, false);
        this.doorLowerIcons[1] = new IconFlipped(this.doorLowerIcons[0], true, false);
        this.blockIcon = this.doorLowerIcons[0];
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int metadata) {
        return this.doorLowerIcons[0];
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(IBlockAccess worldIn, int x, int y, int z, int side) {
        if (side != 1 && side != 0) {
            int combined = this.func_150012_g(worldIn, x, y, z);
            int facing = combined & 3;
            boolean flipped = (combined & 4) != 0;
            boolean mirror = false;
            boolean upper = (combined & 8) != 0;

            if (flipped) {
                if (facing == 0 && side == 2) {
                    mirror = !mirror;
                } else if (facing == 1 && side == 5) {
                    mirror = !mirror;
                } else if (facing == 2 && side == 3) {
                    mirror = !mirror;
                } else if (facing == 3 && side == 4) {
                    mirror = !mirror;
                }
            } else {
                if (facing == 0 && side == 5) {
                    mirror = !mirror;
                } else if (facing == 1 && side == 3) {
                    mirror = !mirror;
                } else if (facing == 2 && side == 4) {
                    mirror = !mirror;
                } else if (facing == 3 && side == 2) {
                    mirror = !mirror;
                }

                if ((combined & 16) != 0) {
                    mirror = !mirror;
                }
            }

            return upper ? this.doorUpperIcons[mirror ? 1 : 0] : this.doorLowerIcons[mirror ? 1 : 0];
        }
        return this.doorLowerIcons[0];
    }
</#if>

<#if renderType == 23 || renderType == 24 || renderType == 25>
    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister registry) {
        this.blockIcon = registry.registerIcon("${fallbackTexture}");
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int metadata) {
        return this.blockIcon;
    }
</#if>

<#if renderType == 2>
    @Override
    public boolean isOpaqueCube() {
        return false;
    }

    @Override
    public boolean renderAsNormalBlock() {
        return false;
    }

    @Override
    public int getRenderType() {
        return ${package}.init.${JavaModName}Blocks.CUSTOM_MODEL_RENDER_ID;
    }
</#if>

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubBlocks(Item itemIn, CreativeTabs tab, List list) {
        <#list ((data.creativeTabs)![]) as creativeTab>
        if (tab == ${creativeTabValue([creativeTab])}) {
            list.add(new ItemStack(itemIn));
        }
        </#list>
    }
    </#if>

    <#if hasInventory>
    @Override
    public boolean hasTileEntity(int metadata) {
        return true;
    }

    @Override
    public TileEntity createTileEntity(World world, int metadata) {
        return new ${package}.block.entity.${name}BlockEntity();
    }
    </#if>

    <#if dropsInventory>
    @Override
    public void breakBlock(World worldIn, int x, int y, int z, Block blockBroken, int meta) {
        TileEntity tileentity = worldIn.getTileEntity(x, y, z);
        if (tileentity instanceof IInventory) {
            IInventory inventory = (IInventory) tileentity;
            for (int i = 0; i < inventory.getSizeInventory(); i++) {
                ItemStack stack = inventory.getStackInSlot(i);
                if (stack != null) {
                    this.dropBlockAsItem(worldIn, x, y, z, stack);
                }
            }
        }
        super.breakBlock(worldIn, x, y, z, blockBroken, meta);
    }
    </#if>

    <#if hasComparator>
    @Override
    public boolean hasComparatorInputOverride() {
        return true;
    }

    @Override
    public int getComparatorInputOverride(World worldIn, int x, int y, int z, int side) {
        TileEntity tileentity = worldIn.getTileEntity(x, y, z);
        return tileentity instanceof IInventory ? Container.calcRedstoneFromInventory((IInventory) tileentity) : 0;
    }
    </#if>

    <#if opensGui || hasProcedure(data.onRightClicked)>
    @Override
    public boolean onBlockActivated(World worldIn, int x, int y, int z, EntityPlayer player, int side, float subX, float subY, float subZ) {
        <#if hasProcedure(data.onRightClicked)>
        World world = worldIn;
        Entity entity = player;
        double px = player.posX;
        double py = player.posY;
        double pz = player.posZ;
        ForgeDirection direction = ForgeDirection.getOrientation(side);
        MCBlockState blockstate = new MCBlockState(this, worldIn.getBlockMetadata(x, y, z));
        ItemStack itemstack = player.getCurrentEquippedItem();
        </#if>
        <#if opensGui>
        if (!player.isSneaking()) {
            if (!worldIn.isRemote) {
                ${package}.init.${JavaModName}GUIs.open(player, ${package}.init.${JavaModName}GUIs.idForName("${data.guiBoundTo}"), worldIn, x, y, z);
            }
            return true;
        }
        </#if>
        <#if hasProcedure(data.onRightClicked)>
        <@procedureOBJToCode data.onRightClicked/>
        </#if>
        return <#if hasProcedure(data.onRightClicked)>true<#else>false</#if>;
    }
    </#if>

    <#if hasRedstoneHandlers>
    /**
     * Keeps LIT / POWERED properties in sync with the redstone signal and
     * dispatches the element's onRedstoneOn / onRedstoneOff procedures.
     * Blocks declaring both LIT and POWERED latch their light on a rising
     * edge. Blocks with only LIT follow the signal level. If the element
     * defines a redstone procedure, that procedure owns the LIT property.
     */
    private void updateRedstoneState(World worldIn, int x, int y, int z) {
        World world = worldIn;
        int meta = worldIn.getBlockMetadata(x, y, z);
        boolean powered = worldIn.isBlockIndirectlyGettingPowered(x, y, z);
        MCBlockState blockstate = new MCBlockState(this, meta);
        <#if hasRedstonePowered>
        boolean wasPowered = MCBlockState.getBooleanProperty(blockstate, "POWERED");
        <#elseif hasRedstoneLit>
        boolean wasPowered = MCBlockState.getBooleanProperty(blockstate, "LIT");
        <#else>
        boolean wasPowered = powered;
        </#if>
        <#if hasRedstoneOnHandler>
        if (powered && (!wasPowered<#if !hasRedstoneState> || true</#if>)) {
            <@procedureOBJToCode data.onRedstoneOn/>
            meta = worldIn.getBlockMetadata(x, y, z);
        }
        </#if>
        <#if hasRedstoneOffHandler>
        if (!powered && wasPowered) {
            blockstate = new MCBlockState(this, meta);
            <@procedureOBJToCode data.onRedstoneOff/>
            meta = worldIn.getBlockMetadata(x, y, z);
        }
        </#if>
        int next = meta;
        <#if hasRedstonePowered>
        next = MCBlockState.setProperty(this, next, "POWERED", Boolean.valueOf(powered));
        </#if>
        <#if hasRedstoneLit && !hasExplicitRedstoneHandler>
        <#if isToggleLight>
        boolean lit = MCBlockState.getBooleanProperty(blockstate, "LIT");
        if (powered && !wasPowered) {
            lit = !lit;
        }
        next = MCBlockState.setProperty(this, next, "LIT", Boolean.valueOf(lit));
        <#else>
        next = MCBlockState.setProperty(this, next, "LIT", Boolean.valueOf(powered));
        </#if>
        </#if>
        if (next != meta) {
            worldIn.setBlockMetadataWithNotify(x, y, z, next, 3);
            worldIn.func_147451_t(x, y, z);
        }
    }

    <#if hasProcedure(data.onBlockAdded)>
    @Override
    public void onBlockAdded(World worldIn, int x, int y, int z) {
        super.onBlockAdded(worldIn, x, y, z);
        <#if hasRedstoneState>
        if (!worldIn.isRemote) {
            updateRedstoneState(worldIn, x, y, z);
        }
        </#if>
        World world = worldIn;
        MCBlockState blockstate = new MCBlockState(this, worldIn.getBlockMetadata(x, y, z));
        <@procedureOBJToCode data.onBlockAdded/>
        <#if rotationProperty != "">
        MCBlockState.clearPlacementFacing();
        </#if>
    }
    <#elseif hasRedstoneState>
    @Override
    public void onBlockAdded(World worldIn, int x, int y, int z) {
        super.onBlockAdded(worldIn, x, y, z);
        if (!worldIn.isRemote) {
            updateRedstoneState(worldIn, x, y, z);
        }
        <#if rotationProperty != "">
        MCBlockState.clearPlacementFacing();
        </#if>
    }
    </#if>

<#if hasRedstoneHandlers>
    @Override
    public void onNeighborBlockChange(World worldIn, int x, int y, int z, Block neighbor) {
        super.onNeighborBlockChange(worldIn, x, y, z, neighbor);
        if (!worldIn.isRemote) {
            updateRedstoneState(worldIn, x, y, z);
        }
    }
    </#if>

    <#if useAutomaticRedstoneLight>
    @Override
    public int getLightValue(IBlockAccess worldIn, int x, int y, int z) {
        MCBlockState blockstate = new MCBlockState(this, worldIn.getBlockMetadata(x, y, z));
        return MCBlockState.getBooleanProperty(blockstate, "LIT") ? 15 : 0;
    }
    </#if>
    </#if>

    <#if hasProcedure(data.onTickUpdate)>
    @Override
    public void updateTick(World worldIn, int x, int y, int z, Random random) {
        World world = worldIn;
        MCBlockState blockstate = new MCBlockState(this, worldIn.getBlockMetadata(x, y, z));
        <@procedureOBJToCode data.onTickUpdate/>
    }
    </#if>

    <#if hasLuminanceProcedure>
    @Override
    public int getLightValue(IBlockAccess worldIn, int x, int y, int z) {
        MCBlockState blockstate = new MCBlockState(this, worldIn.getBlockMetadata(x, y, z));
        int _light = (int) (<@procedureToRetvalCode name=data.luminance.getName() dependencies=data.luminance.getDependencies(generator.getWorkspace()) customVals={"blockstate": "blockstate", "world": "((worldIn instanceof World) ? (World) worldIn : null)", "x": "x", "y": "y", "z": "z"} />);
        return _light < 0 ? 0 : (_light > 15 ? 15 : _light);
    }
    </#if>

    <#if hasProcedure(data.placingCondition)>
    @Override
    public boolean canPlaceBlockAt(World worldIn, int x, int y, int z) {
        Object _allow = <@procedureToRetvalCode name=data.placingCondition.getName() dependencies=data.placingCondition.getDependencies(generator.getWorkspace()) customVals={"world": "worldIn", "x": "x", "y": "y", "z": "z"} />;
        return !(_allow instanceof Boolean) || ((Boolean) _allow).booleanValue();
    }
    </#if>

    <#if hasProcedure(data.onDestroyedByPlayer)>
    @Override
    public boolean onDestroyedByPlayer(World worldIn, int x, int y, int z, int metadata, EntityPlayer player) {
        Object _result = <@procedureToRetvalCode name=data.onDestroyedByPlayer.getName() dependencies=data.onDestroyedByPlayer.getDependencies(generator.getWorkspace()) customVals={"world": "worldIn", "x": "x", "y": "y", "z": "z", "entity": "player", "blockstate": "new MCBlockState(this, metadata)"} />;
        return !(_result instanceof Boolean) || ((Boolean) _result).booleanValue();
    }
    </#if>

    <#if hasProcedure(data.onEntityWalksOn)>
    @Override
    public void onEntityWalking(World worldIn, int x, int y, int z, Entity entity) {
        World world = worldIn;
        <#assign _walkVals = {"world": "worldIn", "x": "x", "y": "y", "z": "z", "entity": "entity"}>
        <@procedureOBJToCode data.onEntityWalksOn customVals=_walkVals />
    }
    </#if>
}
<#-- @formatter:on -->
