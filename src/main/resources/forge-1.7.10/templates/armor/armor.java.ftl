<#-- @formatter:off -->
<#--
  Forge 1.7.10 armor set.

  ${name}Item is a holder for the shared ArmorMaterial and for one static
  nested ItemArmor subclass per enabled piece. The piece classes extend
  net.minecraft.item.ItemArmor and are registered as independent items by the
  Armors init holder. Forge 1.7.10 only supports four armor slots:
  helmet (0), chestplate (1), leggings (2) and boots (3).

  Armor material: EnumHelper.addArmorMaterial registers the material with the
  durability multiplier, the four damage reduction values (helmet, chestplate,
  leggings, boots) and the enchantability. 1.7.10 multiplies the durability
  argument by 11 (helmet), 16 (chestplate), 15 (leggings) and 13 (boots), so
  maxDamage is a per-piece multiplier, not a base durability value.

  Armor layer textures: the generated getArmorTexture returns
  "<modid>:textures/models/armor/<armorTexture>_layer_1.png" for helmet,
  chestplate and boots and "..._layer_2.png" for leggings. Place those two
  files in assets/<modid>/textures/models/armor/. The item icons come from
  the per-piece textures; when none is chosen the template falls back to
  "<modid>:<registryname>_<piece>".

  Toughness, knockback resistance, equip sounds, custom armor models,
  translucency, glow, armor tick procedures and attribute modifiers do not
  exist in 1.7.10 and are excluded by armor.definition.yaml.
-->
<#include "/mcitems.ftl">
<#include "/creativeTabs.ftl">
<#assign rarity = ((data.rarity!"COMMON")?lower_case)>
<#if rarity != "uncommon" && rarity != "rare" && rarity != "epic"><#assign rarity = "common"></#if>
<#assign maxDamageFactor = (data.maxDamage!15)>
<#assign reductionHelmet = (data.damageValueHelmet!2)>
<#assign reductionBody = (data.damageValueBody!6)>
<#assign reductionLeggings = (data.damageValueLeggings!5)>
<#assign reductionBoots = (data.damageValueBoots!2)>
<#assign enchantability = (data.enchantability!9)>
<#assign armorTexture = registryname>
<#if data.armorTextureFile?? && data.armorTextureFile?has_content><#assign armorTexture = data.armorTextureFile></#if>
<#assign helmetModelName = (data.helmetModelName!"Default")>
<#assign helmetModelTexture = (data.helmetModelTexture!"")>
<#assign customHelmet = (data.enableHelmet!false) && helmetModelName?has_content && helmetModelName != "Default" && helmetModelName != "normal">
<#if customHelmet && helmetModelTexture?has_content && !helmetModelTexture?ends_with(".png")>
    <#assign helmetModelTexture = helmetModelTexture + ".png">
</#if>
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

<#--
  Emits one nested ItemArmor subclass.

  className  - nested class name (Helmet, Chestplate, Leggings, Boots)
  armorType  - 1.7.10 ItemArmor slot: 0 helmet, 1 chestplate, 2 leggings, 3 boots
  enable     - whether the piece is enabled on the element
  texture    - item TextureHolder of the piece, or an empty string
  suffix     - registry and unlocalized name suffix of the piece
-->
<#macro armorPiece className armorType enable texture suffix>
<#if enable>
    public static class ${className} extends ItemArmor {

        public ${className}() {
            super(MATERIAL, 0, ${armorType?c});
            setUnlocalizedName("${modid}.${registryname}_${suffix}");
            <#if texture?has_content>
            setTextureName("${texture.namespace()}:${texture.name()}");
            <#else>
            setTextureName("${modid}:${registryname}_${suffix}");
            </#if>
            setCreativeTab(${creativeTabValue(tabs)});
        }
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

        @Override
        public EnumRarity getRarity(ItemStack stack) {
            return EnumRarity.${rarity};
        }

        @Override
        public String getItemStackDisplayName(ItemStack stack) {
            String key = getUnlocalizedName(stack);
            if (net.minecraft.util.StatCollector.canTranslate(key)) {
                return net.minecraft.util.StatCollector.translateToLocal(key).trim();
            }
            String withSuffix = key + ".name";
            if (net.minecraft.util.StatCollector.canTranslate(withSuffix)) {
                return net.minecraft.util.StatCollector.translateToLocal(withSuffix).trim();
            }
            return super.getItemStackDisplayName(stack);
        }

        @Override
        public String getArmorTexture(ItemStack stack, Entity entity, int slot, String type) {
<#if className == "Helmet" && customHelmet && helmetModelTexture?has_content>
            if (slot == 0 && type == null) {
                return "${modid}:textures/entities/${helmetModelTexture}";
            }
</#if>
            return "${modid}:textures/models/armor/${armorTexture}_layer_" + (slot == 2 ? 2 : 1)
                    + (type == null ? "" : "_" + type) + ".png";
        }
<#if className == "Helmet" && customHelmet>

        @Override
        @SideOnly(Side.CLIENT)
        public net.minecraft.client.model.ModelBiped getArmorModel(net.minecraft.entity.EntityLivingBase entityLiving, ItemStack itemStack, int slot) {
            if (slot == 0) {
                return new ${package}.client.model.${helmetModelName}();
            }
            return super.getArmorModel(entityLiving, itemStack, slot);
        }
</#if>
<#if repairExpressions?has_content>

        @Override
        public boolean getIsRepairable(ItemStack toRepair, ItemStack repair) {
            return <#list repairExpressions as repairExpr>repair.getItem() == ${repairExpr}<#sep> || </#list> || super.getIsRepairable(toRepair, repair);
        }
</#if>
    }
</#if>
</#macro>

package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.Entity;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemArmor;
import net.minecraft.item.ItemStack;
import net.minecraftforge.common.util.EnumHelper;

public class ${name}Item {

    /**
     * Armor material registered through Forge for this set. The durability
     * argument is a per-piece multiplier (11x helmet, 16x chestplate,
     * 15x leggings, 13x boots); the reduction array is ordered helmet,
     * chestplate, leggings, boots.
     */
    public static final ItemArmor.ArmorMaterial MATERIAL = EnumHelper.addArmorMaterial("${registryname?upper_case}", ${maxDamageFactor?c}, new int[] { ${reductionHelmet?c}, ${reductionBody?c}, ${reductionLeggings?c}, ${reductionBoots?c} }, ${enchantability?c});
<#if hasMultipleTabs>

    private static final CreativeTabs[] CREATIVE_TABS = new CreativeTabs[] {
        <#list tabs as creativeTab>
        ${creativeTabValue([creativeTab])}<#if creativeTab?has_next>,</#if>
        </#list>
    };
</#if>

    <@armorPiece className="Helmet" armorType=0 enable=(data.enableHelmet!false) texture=((data.textureHelmet)!"") suffix="helmet"/>
    <@armorPiece className="Chestplate" armorType=1 enable=(data.enableBody!false) texture=((data.textureBody)!"") suffix="chestplate"/>
    <@armorPiece className="Leggings" armorType=2 enable=(data.enableLeggings!false) texture=((data.textureLeggings)!"") suffix="leggings"/>
    <@armorPiece className="Boots" armorType=3 enable=(data.enableBoots!false) texture=((data.textureBoots)!"") suffix="boots"/>
}
<#-- @formatter:on -->
