<#-- @formatter:off -->
<#--
  Forge 1.7.10 plant block.

  Forge 1.7.10 has no block state system, so a plant is one metadata block
  whose item form is the ItemBlock created by GameRegistry.registerBlock:

    normal      cross-shaped plant (flowers, bushes, grass); BlockBush render type 1
    sapling     cross-shaped sapling that grows into a vanilla oak tree
                (BlockSapling with a single icon and metadata 0)
    growapable  sugar-cane-like plant that grows upward on itself (BlockBush)
    double      two-block tall plant drawn with render type 40
                (BlockDoublePlant with separate bottom and top icons)

  Registration lives in the matching plants initializer. Bottom and top icons
  are registered explicitly so that double plants can use two textures.
-->
<#include "/creativeTabs.ftl">
<#include "/plant/plantitems.ftl">

<#assign plantType = (data.plantType!"normal")>
<#assign isDouble = plantType == "double">
<#assign isSapling = plantType == "sapling">
<#assign isGrowapable = plantType == "growapable">
<#assign creativeTabs = (data.creativeTabs)![]>
<#assign defaultTab = "CreativeTabs.tabDecorations">
<#assign stepSound = plantStepSound((data.soundOnStep)! "")>
<#assign growapableMaxHeight = (data.growapableMaxHeight!3)>
<#if growapableMaxHeight lt 1>
    <#assign growapableMaxHeight = 1>
</#if>

<#-- Bottom icon falls back to the top icon when no separate texture is set. -->
<#assign topTexture = modid + ":" + registryname>
<#if data.texture?has_content>
    <#assign topTexture = data.texture.namespace() + ":" + data.texture.name()>
</#if>
<#assign bottomTexture = topTexture>
<#assign bottomTextureHolder = (data.textureBottom())!"">
<#if bottomTextureHolder?has_content>
    <#assign bottomTexture = bottomTextureHolder.namespace() + ":" + bottomTextureHolder.name()>
</#if>

<#-- Ground blocks from canBePlacedOn. Tags and non-block entries are skipped. -->
<#assign groundExprs = []>
<#list (data.canBePlacedOn)![] as allowed>
    <#assign groundExpr = plantGroundExpr(allowed)>
    <#if groundExpr?has_content>
        <#assign groundExprs = groundExprs + [groundExpr]>
    </#if>
</#list>

<#-- Optional custom drop and the amount that should be dropped. -->
<#assign dropAmount = (data.dropAmount!1)>
<#assign hasCustomDrop = plantItemUsable((data.customDrop)! "")>
<#assign customDropCode = "">
<#if hasCustomDrop && (dropAmount gt 0)>
    <#assign customDropCode = plantItemStackCode((data.customDrop)! "", dropAmount)>
</#if>

<#-- Experience dropped when the plant is harvested. -->
<#assign xpMin = (data.xpAmountMin!0)>
<#assign xpMax = (data.xpAmountMax!0)>
<#if xpMax lt xpMin>
    <#assign xpMax = xpMin>
</#if>

package ${package}.block;

import java.util.ArrayList;
import java.util.List;
import java.util.Random;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.block.BlockBush;
<#if isDouble>
import net.minecraft.block.BlockDoublePlant;
import net.minecraft.entity.EntityLivingBase;
</#if>
import net.minecraft.block.BlockSapling;
import net.minecraft.client.renderer.texture.IIconRegister;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemBlock;
import net.minecraft.item.ItemStack;
import net.minecraft.util.IIcon;
import net.minecraft.world.IBlockAccess;
import net.minecraft.world.World;
import net.minecraftforge.common.util.ForgeDirection;

public class ${name}Block extends <#if isDouble>BlockDoublePlant<#elseif isSapling>BlockSapling<#else>BlockBush</#if> {

    public ${name}Block() {
        super();
        setBlockName("${modid}.${registryname}");
        setBlockTextureName("${topTexture}");
        setCreativeTab(${creativeTabValue(creativeTabs, defaultTab)});
        setHardness(${(data.hardness!0.0)?c}f);
        setResistance(${(data.resistance!0.0)?c}f);
        setStepSound(Block.${stepSound});
        <#if (data.luminance!0) gt 0>
        setLightLevel(${((data.luminance!0) / 15.0)?c}f);
        </#if>
        <#if (data.unbreakable)!false>
        setBlockUnbreakable();
        </#if>
    }

    <#if isDouble>

    <#-- Both halves use plant type 1 so the vanilla sunflower overlay is never drawn. -->
    private static final int PLANT_TYPE = 1;
    private static final int UPPER_BIT = 8;

    @SideOnly(Side.CLIENT)
    private IIcon topIcon;

    @SideOnly(Side.CLIENT)
    private IIcon bottomIcon;

    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister reg) {
        topIcon = reg.registerIcon("${topTexture}");
        bottomIcon = reg.registerIcon("${bottomTexture}");
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int meta) {
        // Metadata 0 is used by the item form, so it shows the upper texture.
        if (meta == 0 || (meta & UPPER_BIT) != 0) {
            return topIcon;
        }
        return bottomIcon;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon func_149888_a(boolean upper, int type) {
        return upper ? topIcon : bottomIcon;
    }

    /**
     * Places both halves as the generated plant type. The item form always
     * reports metadata 0, so the lower half metadata is written explicitly and
     * the upper half carries the upper-half bit.
     */
    @Override
    public void onBlockPlacedBy(World worldIn, int x, int y, int z, EntityLivingBase placer, ItemStack itemIn) {
        worldIn.setBlock(x, y, z, this, PLANT_TYPE, 3);
        worldIn.setBlock(x, y + 1, z, this, UPPER_BIT | PLANT_TYPE, 3);
    }

    /**
     * The item form only uses metadata 0, so drops from either half report
     * metadata 0 instead of the internal lower-half plant type.
     */
    @Override
    public int damageDropped(int meta) {
        return 0;
    }

    /**
     * Pick-block reads this damage value. Normalizing it keeps the picked
     * plant stack consistent with the creative tab entry and default drops.
     */
    @Override
    public int getDamageValue(World worldIn, int x, int y, int z) {
        return 0;
    }

    /**
     * Bone meal on a double plant drops the plant item without removing the
     * block. Resolve the lower-half metadata first so the drop goes through
     * this block's getDrops and honours customDrop and dropAmount.
     */
    @Override
    public void func_149853_b(World worldIn, Random random, int x, int y, int z) {
        int meta = worldIn.getBlockMetadata(x, y, z);
        if ((meta & UPPER_BIT) != 0) {
            meta = worldIn.getBlockMetadata(x, y - 1, z);
        }
        dropBlockAsItemWithChance(worldIn, x, y, z, meta, 1.0F, 0);
    }
    </#if>

    <#if isSapling>
    @SideOnly(Side.CLIENT)
    private IIcon icon;

    /**
     * The sapling uses one icon for every metadata value. Vanilla BlockSapling
     * expects six tree icons and writes an 8 bit on the metadata while growing,
     * so the icon lookup must ignore the metadata.
     */
    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int meta) {
        return icon;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister reg) {
        icon = reg.registerIcon(getTextureName());
    }

    @Override
    public int damageDropped(int meta) {
        return 0;
    }
    </#if>

    <#if isDouble || isSapling || (creativeTabs?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubBlocks(Item itemIn, CreativeTabs tab, List list) {
        <#if (creativeTabs?size gt 1)>
        <#list creativeTabs as creativeTab>
        if (tab == ${creativeTabValue([creativeTab], defaultTab)}) {
            list.add(new ItemStack(itemIn, 1, 0));
        }
        </#list>
        <#else>
        if (tab == ${creativeTabValue(creativeTabs, defaultTab)}) {
            list.add(new ItemStack(itemIn, 1, 0));
        }
        </#if>
    }
    </#if>

    <#if isGrowapable || groundExprs?has_content>
    /**
     * Ground blocks this plant can stay on. Growable plants also accept
     * themselves so that a column can be placed and stacked.
     */
    @Override
    protected boolean canPlaceBlockOn(Block ground) {
        return <#if isGrowapable>ground == this || </#if><#if groundExprs?has_content><#list groundExprs as groundExpr>ground == ${groundExpr}<#if groundExpr_has_next> || </#if></#list><#else>super.canPlaceBlockOn(ground)</#if>;
    }
    </#if>

    <#if isGrowapable>

    /**
     * Grows the column upward by one block per random tick while the light
     * level is high enough and the configured maximum height is not reached.
     */
    @Override
    public void updateTick(World worldIn, int x, int y, int z, Random random) {
        super.updateTick(worldIn, x, y, z, random);
        if (worldIn.isRemote) {
            return;
        }
        if (worldIn.getBlockLightValue(x, y + 1, z) < 9 || random.nextInt(8) != 0) {
            return;
        }
        int height = 1;
        while (y - height >= 0 && worldIn.getBlock(x, y - height, z) == this) {
            height++;
        }
        if (height < ${growapableMaxHeight} && worldIn.isAirBlock(x, y + 1, z)) {
            worldIn.setBlock(x, y + 1, z, this, 0, 3);
        }
    }
    </#if>

    <#if (data.isReplaceable)!false>
    @Override
    public boolean isReplaceable(IBlockAccess world, int x, int y, int z) {
        return true;
    }
    </#if>

    <#if ((data.flammability!0) gt 0)>
    @Override
    public int getFlammability(IBlockAccess world, int x, int y, int z, ForgeDirection face) {
        return ${data.flammability!0};
    }
    </#if>

    <#if ((data.fireSpreadSpeed!0) gt 0)>
    @Override
    public int getFireSpreadSpeed(IBlockAccess world, int x, int y, int z, ForgeDirection face) {
        return ${data.fireSpreadSpeed!0};
    }
    </#if>

    /**
     * Handles the drop amount for the default drop and custom drops. A double
     * plant only drops from its lower half; the upper half is removed together
     * with it by the vanilla block logic.
     */
    @Override
    public ArrayList<ItemStack> getDrops(World world, int x, int y, int z, int metadata, int fortune) {
        ArrayList<ItemStack> drops = new ArrayList<ItemStack>();
        <#if isDouble>
        if ((metadata & UPPER_BIT) != 0) {
            return drops;
        }
        </#if>
        <#if !(dropAmount gt 0)>
        // dropAmount is 0, so the plant drops nothing.
        <#elseif hasCustomDrop>
        <#if customDropCode?has_content>
        drops.add(${customDropCode});
        <#else>
        // The configured custom drop cannot be resolved on Forge 1.7.10 (for example a tag), so nothing is dropped.
        </#if>
        <#else>
        Item item = Item.getItemFromBlock(this);
        if (item != null) {
            drops.add(new ItemStack(item, ${dropAmount}, damageDropped(metadata)));
        }
        </#if>
        return drops;
    }

    <#if xpMax gt 0>
    @Override
    public int getExpDrop(IBlockAccess world, int metadata, int fortune) {
        return ${xpMin} + (int) (Math.random() * ${xpMax - xpMin + 1});
    }
    </#if>

    /**
     * Item form of the plant, registered by the plants initializer.
     *
     * Forge 1.7.10 only asks a block item about the creative tab returned by
     * getCreativeTabToDisplayOn(). Returning every selected tab here lets one
     * plant appear in several creative tabs; the block's getSubBlocks adds the
     * stack for each matching tab.
     */
    public static class PlantItem extends ItemBlock {

        public PlantItem(Block block) {
            super(block);
        }

        @Override
        public CreativeTabs[] getCreativeTabs() {
            <#if (creativeTabs?size gt 1)>
            return new CreativeTabs[] {
                <#list creativeTabs as creativeTab>
                ${creativeTabValue([creativeTab], defaultTab)}<#if creativeTab_has_next>,</#if>
                </#list>
            };
            <#else>
            return new CreativeTabs[] { ${creativeTabValue(creativeTabs, defaultTab)} };
            </#if>
        }
    }
}
<#-- @formatter:on -->
