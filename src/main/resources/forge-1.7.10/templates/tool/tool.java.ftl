<#-- @formatter:off -->
<#--
  Forge 1.7.10 tool.

  Generates ${name}Item for the Pickaxe, Axe, Spade, Hoe, Sword, Shears,
  Fishing rod and Shield tool types. Special, MultiTool and any unknown tool
  type fall back to a plain Item that keeps durability and enchantability, so
  the generated class always compiles and is always a legal MCreator item.

  Forge 1.7.10 has no item models, attack speed or off hand. A Shield is a
  plain durable Item whose right-click use action is EnumAction.block, which
  makes EntityPlayer.isBlocking() and the vanilla damage reduction apply.
  Unsupported fields are excluded by tool.definition.yaml.
-->
<#include "/mcitems.ftl">
<#include "/creativeTabs.ftl">
<#assign toolType = (data.toolType!"")>
<#assign rarity = ((data.rarity!"COMMON")?lower_case)>
<#if rarity != "uncommon" && rarity != "rare" && rarity != "epic"><#assign rarity = "common"></#if>
<#assign harvestLevel = 0>
<#if (data.blockDropsTier!"") == "STONE"><#assign harvestLevel = 1><#elseif (data.blockDropsTier!"") == "IRON"><#assign harvestLevel = 2><#elseif (data.blockDropsTier!"") == "DIAMOND"><#assign harvestLevel = 3><#elseif (data.blockDropsTier!"") == "NETHERITE"><#assign harvestLevel = 4></#if>
<#assign maxUses = (data.usageCount!100)>
<#assign efficiency = (data.efficiency!4)>
<#assign damageVsEntity = (data.damageVsEntity!4)>
<#assign enchantability = (data.enchantability!2)>
<#assign baseDamage = damageVsEntity - 4>
<#assign isMaterialTool = toolType == "Pickaxe" || toolType == "Axe" || toolType == "Spade" || toolType == "Hoe" || toolType == "Sword">
<#assign tabs = (data.creativeTabs)![]>
<#assign hasMultipleTabs = tabs?size gt 1>

<#--
  Resolves one repair item to a Java expression that evaluates to an Item.
  Custom elements are referenced through the generator's own init holders.
  Tool and armor elements are skipped there because their classes are not
  registered through the Items holder; they never produce broken references.
-->
<#function repairItemExpression mappedItem>
    <#if !mappedItem??>
        <#return "">
    </#if>
    <#if mcItemIsCustom(mappedItem)>
        <#assign elementName = mcItemRaw(mappedItem)?replace("CUSTOM:", "")>
        <#assign element = (w.getWorkspace().getModElementByName(elementName))!"">
        <#if !element?has_content>
            <#return "">
        </#if>
        <#if element.getTypeString() == "tool">
            <#return package + ".init." + JavaModName + "Tools." + element.getRegistryNameUpper()>
        <#elseif element.getTypeString() == "block" || element.getTypeString() == "plant">
            <#return "Item.getItemFromBlock(" + package + ".init." + JavaModName + "Blocks." + element.getRegistryNameUpper() + ")">
        <#elseif element.getTypeString() == "item">
            <#return package + ".init." + JavaModName + "Items." + element.getRegistryNameUpper()>
        <#else>
            <#return "">
        </#if>
    </#if>
    <#assign mapped = mcItemMapped(mappedItem)>
    <#if mapped?contains("#")>
        <#assign mapped = mapped?split("#")[0]>
    </#if>
    <#if mapped?starts_with("Blocks.")>
        <#-- Block mappings denote a Block; repair checks compare Items. -->
        <#return "Item.getItemFromBlock(" + mapped + ")">
    </#if>
    <#return mapped>
</#function>

<#assign repairExpressions = []>
<#list (data.repairItems![]) as repairItem>
    <#assign repairExpr = repairItemExpression(repairItem)>
    <#if repairExpr?has_content>
        <#assign repairExpressions = repairExpressions + [repairExpr]>
    </#if>
</#list>

package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.projectile.EntityFishHook;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.EnumAction;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemAxe;
import net.minecraft.item.ItemFishingRod;
import net.minecraft.item.ItemHoe;
import net.minecraft.item.ItemPickaxe;
import net.minecraft.item.ItemShears;
import net.minecraft.item.ItemSpade;
import net.minecraft.item.ItemStack;
import net.minecraft.item.ItemSword;
import net.minecraft.util.StatCollector;
import net.minecraft.world.World;
import net.minecraftforge.common.util.EnumHelper;

public class ${name}Item extends <#if toolType == "Pickaxe">ItemPickaxe<#elseif toolType == "Axe">ItemAxe<#elseif toolType == "Spade">ItemSpade<#elseif toolType == "Hoe">ItemHoe<#elseif toolType == "Sword">ItemSword<#elseif toolType == "Shears">ItemShears<#elseif toolType == "Fishing rod">ItemFishingRod<#else>Item</#if> {
<#if isMaterialTool>

    /**
     * Tool material registered through Forge for this element. The harvest level
     * is taken from blockDropsTier, the durability, efficiency and enchantability
     * from the element fields. The damage argument is the requested
     * damageVsEntity minus the vanilla material offset of 4, which keeps the
     * same relation between damageVsEntity and the effective attack damage as
     * vanilla tool materials (swords apply the material value directly).
     */
    private static final Item.ToolMaterial MATERIAL = EnumHelper.addToolMaterial("${registryname?upper_case}", ${harvestLevel?c}, ${maxUses?c}, ${efficiency?c}f, ${baseDamage?c}f, ${enchantability?c});
</#if>
<#if hasMultipleTabs>

    private static final CreativeTabs[] CREATIVE_TABS = new CreativeTabs[] {
        <#list tabs as creativeTab>
        ${creativeTabValue([creativeTab])}<#if creativeTab?has_next>,</#if>
        </#list>
    };
</#if>

    public ${name}Item() {
        <#if isMaterialTool>
        super(MATERIAL);
        <#else>
        super();
        </#if>
        setUnlocalizedName("${modid}.${registryname}");
        <#if data.texture?has_content>
        setTextureName("${data.texture.namespace()}:${data.texture.name()}");
        <#else>
        setTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue(tabs)});
<#if isMaterialTool>
        <#-- Durability, stack size and harvest behavior come from the tool material. -->
<#else>
        <#-- Shears, fishing rods and the plain-item fallback are configured directly. -->
        setMaxStackSize(1);
        setMaxDamage(${maxUses?c});
</#if>
    }

    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${rarity};
    }

    @Override
    public String getItemStackDisplayName(ItemStack stack) {
        String key = getUnlocalizedName(stack);
        if (StatCollector.canTranslate(key)) {
            return StatCollector.translateToLocal(key).trim();
        }
        String withSuffix = key + ".name";
        if (StatCollector.canTranslate(withSuffix)) {
            return StatCollector.translateToLocal(withSuffix).trim();
        }
        return super.getItemStackDisplayName(stack);
    }

    @Override
    public int getItemEnchantability() {
        return ${enchantability?c};
    }
<#if toolType == "Shield">

    @Override
    public EnumAction getItemUseAction(ItemStack stack) {
        return EnumAction.block;
    }

    @Override
    public int getMaxItemUseDuration(ItemStack stack) {
        return 72000;
    }

    @Override
    public ItemStack onItemRightClick(ItemStack itemStackIn, World worldIn, EntityPlayer player) {
        player.setItemInUse(itemStackIn, this.getMaxItemUseDuration(itemStackIn));
        return itemStackIn;
    }
</#if>
<#if toolType == "Fishing rod">

    @Override
    @SideOnly(Side.CLIENT)
    public void registerIcons(net.minecraft.client.renderer.texture.IIconRegister register) {
        this.itemIcon = register.registerIcon(this.getIconString());
    }

    @Override
    @SideOnly(Side.CLIENT)
    public net.minecraft.util.IIcon func_94597_g() {
        return this.itemIcon;
    }

    /**
     * Casts this rod's own fish hook. Reeling in is delegated to the vanilla
     * rod behaviour because it only interacts with the player's fishEntity.
     */
    @Override
    public ItemStack onItemRightClick(ItemStack itemStackIn, World worldIn, EntityPlayer player) {
        if (player.fishEntity != null) {
            return super.onItemRightClick(itemStackIn, worldIn, player);
        }
        worldIn.playSoundAtEntity(player, "random.bow", 0.5F, 0.4F / (itemRand.nextFloat() * 0.4F + 0.8F));
        if (!worldIn.isRemote) {
            worldIn.spawnEntityInWorld(new FishHook(worldIn, player));
        }
        player.swingItem();
        return itemStackIn;
    }

    /**
     * Fish hook owned by this custom rod. Vanilla 1.7.10 removes a hook whose
     * angler does not hold the exact vanilla fishing rod item, so the vanilla
     * update is invoked with a temporary vanilla rod stack on the server side.
     * The original stack is restored before control returns to the game.
     */
    public static class FishHook extends EntityFishHook {

        public FishHook(World world) {
            super(world);
        }

        public FishHook(World world, EntityPlayer angler) {
            super(world, angler);
        }

        @Override
        public void onUpdate() {
            if (!worldObj.isRemote && field_146042_b != null) {
                ItemStack held = field_146042_b.getCurrentEquippedItem();
                if (held != null && held.getItem() instanceof ${name}Item) {
                    int slot = field_146042_b.inventory.currentItem;
                    field_146042_b.inventory.mainInventory[slot] = new ItemStack(Items.fishing_rod);
                    try {
                        super.onUpdate();
                    } finally {
                        field_146042_b.inventory.mainInventory[slot] = held;
                    }
                    return;
                }
            }
            super.onUpdate();
        }
    }
</#if>
<#if hasMultipleTabs>

    @Override
    public CreativeTabs[] getCreativeTabs() {
        return CREATIVE_TABS;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public void getSubItems(Item item, CreativeTabs tab, List subItems) {
        for (CreativeTabs supportedTab : CREATIVE_TABS) {
            if (supportedTab == tab) {
                subItems.add(new ItemStack(item));
                return;
            }
        }
    }
</#if>
<#if repairExpressions?has_content>

    @Override
    public boolean getIsRepairable(ItemStack toRepair, ItemStack repair) {
        return <#list repairExpressions as repairExpr>repair.getItem() == ${repairExpr}<#sep> || </#list> || super.getIsRepairable(toRepair, repair);
    }
</#if>
}
<#-- @formatter:on -->
