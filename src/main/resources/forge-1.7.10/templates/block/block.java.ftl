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
package ${package}.block;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.block.material.Material;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.Entity;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.inventory.Container;
import net.minecraft.inventory.IInventory;
import net.minecraft.item.Item;
import net.minecraft.item.ItemStack;
import net.minecraft.tileentity.TileEntity;
import net.minecraft.world.World;
<#if hasProcedure(data.onRightClicked)>
import net.minecraftforge.common.util.ForgeDirection;
import ${package}.util.MCBlockState;
import ${package}.procedures.*;
</#if>

<#assign hasInventory = (data.hasInventory!false)>
<#assign opensGui = (data.openGUIOnRightClick!false) && (data.guiBoundTo!"")?has_content>
<#assign hasComparator = hasInventory && (data.inventoryComparatorPower!false)>
<#assign dropsInventory = hasInventory && (data.inventoryDropWhenDestroyed!false)>

public class ${name}Block extends Block {

    public ${name}Block() {
        <#assign stepSound = generator.map((data.soundOnStep!"stone"), "stepsounds")>
        <#assign supportedStepSounds = ["soundTypeGravel", "soundTypeWood", "soundTypeGrass", "soundTypeStone",
            "soundTypeMetal", "soundTypeGlass", "soundTypeCloth", "soundTypeSand", "soundTypeSnow",
            "soundTypeLadder", "soundTypeAnvil", "soundTypePiston"]>
        <#if !supportedStepSounds?seq_contains(stepSound)>
            <#assign stepSound = "soundTypeStone">
        </#if>
        super(Material.${generator.map((data.material!"rock"), "materials")});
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
    }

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
}
<#-- @formatter:on -->
