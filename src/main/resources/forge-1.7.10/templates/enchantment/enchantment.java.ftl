<#-- @formatter:off -->
<#--
  Forge 1.7.10 enchantment.

  Only fields implemented by this generator are read here. Unsupported fields
  are hidden by enchantment.definition.yaml so that generated code never
  silently drops a configured behavior.
-->
<#include "/mcitems.ftl">
<#--
  MCreator 2026.3 describes the applicable items with item tags such as
  "TAG:minecraft:enchantable/sword". Forge 1.7.10 has no item tags, so the
  tags with a known 1.7.10 meaning are translated to instanceof-style checks
  on the item. Tags without a 1.7.10 equivalent are skipped and listed in a
  comment inside the generated class.
-->
<#function itemTagPredicate tag>
    <#local t = tag?lower_case>
    <#if t?ends_with("/foot_armor")>
        <#return "item instanceof ItemArmor && ((ItemArmor) item).armorType == 3">
    <#elseif t?ends_with("/leg_armor")>
        <#return "item instanceof ItemArmor && ((ItemArmor) item).armorType == 2">
    <#elseif t?ends_with("/chest_armor")>
        <#return "item instanceof ItemArmor && ((ItemArmor) item).armorType == 1">
    <#elseif t?ends_with("/head_armor")>
        <#return "item instanceof ItemArmor && ((ItemArmor) item).armorType == 0">
    <#elseif t?ends_with("/armor") || t?ends_with("/equippable")>
        <#return "item instanceof ItemArmor">
    <#elseif t?ends_with("/sword") || t?ends_with("/fire_aspect")>
        <#return "item instanceof ItemSword">
    <#elseif t?ends_with("/weapon") || t?ends_with("/sharp_weapon")>
        <#return "item instanceof ItemSword || item instanceof ItemAxe">
    <#elseif t?ends_with("/axe")>
        <#return "item instanceof ItemAxe">
    <#elseif t?ends_with("/mining") || t?ends_with("/mining_loot")>
        <#return "item instanceof ItemTool || item instanceof ItemShears">
    <#elseif t?ends_with("/fishing")>
        <#return "item instanceof ItemFishingRod">
    <#elseif t?ends_with("/bow") || t?ends_with("/crossbow")>
        <#return "item instanceof ItemBow">
    <#elseif t?ends_with("/durability")>
        <#return "stack.isItemStackDamageable()">
    <#elseif t?ends_with("/vanishing")>
        <#return "true">
    <#else>
        <#return "">
    </#if>
</#function>
<#--
  EnumEnchantmentType only acts as a fallback when no item predicate can be
  built (empty supported items list, or only tags without a 1.7.10 meaning).
  The category is derived from the selected equipment slots first and from a
  single item tag second.
-->
<#function tagToEnchantmentType tag>
    <#local t = tag?lower_case>
    <#if t?ends_with("/foot_armor")>
        <#return "armor_feet">
    <#elseif t?ends_with("/leg_armor")>
        <#return "armor_legs">
    <#elseif t?ends_with("/chest_armor")>
        <#return "armor_torso">
    <#elseif t?ends_with("/head_armor")>
        <#return "armor_head">
    <#elseif t?ends_with("/armor") || t?ends_with("/equippable")>
        <#return "armor">
    <#elseif t?ends_with("/sword") || t?ends_with("/weapon") || t?ends_with("/sharp_weapon") || t?ends_with("/fire_aspect")>
        <#return "weapon">
    <#elseif t?ends_with("/mining") || t?ends_with("/mining_loot")>
        <#return "digger">
    <#elseif t?ends_with("/fishing")>
        <#return "fishing_rod">
    <#elseif t?ends_with("/bow") || t?ends_with("/crossbow")>
        <#return "bow">
    <#elseif t?ends_with("/durability")>
        <#return "breakable">
    <#elseif t?ends_with("/vanishing")>
        <#return "all">
    <#else>
        <#return "">
    </#if>
</#function>
<#assign supportedItems = (data.supportedItems![])>
<#assign category = "all">
<#if data.supportedSlots??>
    <#assign slot = (data.supportedSlots.getUnmappedValue())!>
    <#if slot?has_content>
        <#assign slotKey = slot?lower_case>
        <#if slotKey == "feet">
            <#assign category = "armor_feet">
        <#elseif slotKey == "legs">
            <#assign category = "armor_legs">
        <#elseif slotKey == "chest" || slotKey == "body">
            <#assign category = "armor_torso">
        <#elseif slotKey == "head">
            <#assign category = "armor_head">
        <#elseif slotKey == "armor">
            <#assign category = "armor">
        </#if>
    </#if>
</#if>
<#if category == "all" && supportedItems?size == 1 && mcItemRaw(supportedItems?first)?starts_with("TAG:")>
    <#assign tagCategory = tagToEnchantmentType(mcItemRaw(supportedItems?first))>
    <#if tagCategory?has_content>
        <#assign category = tagCategory>
    </#if>
</#if>
<#assign itemPredicates = []>
<#assign ignoredTags = []>
<#list supportedItems as supportedItem>
    <#assign rawItem = mcItemRaw(supportedItem)>
    <#if rawItem?starts_with("TAG:")>
        <#assign predicate = itemTagPredicate(rawItem)>
        <#if predicate?has_content>
            <#assign itemPredicates = itemPredicates + [predicate]>
        <#else>
            <#assign ignoredTags = ignoredTags + [rawItem?replace("TAG:", "")]>
        </#if>
    <#elseif rawItem?has_content>
        <#assign itemPredicates = itemPredicates + ["item == (" + mappedMCItemToItemStackCode(supportedItem, 1) + ").getItem()"]>
    </#if>
</#list>
<#assign incompatibleRefs = []>
<#assign knownEnchantmentKeys = ["PROTECTION", "FIRE_PROTECTION", "FEATHER_FALLING", "BLAST_PROTECTION", "PROJECTILE_PROTECTION", "RESPIRATION", "AQUA_AFFINITY", "THORNS", "SHARPNESS", "SMITE", "BANE_OF_ARTHROPODS", "KNOCKBACK", "FIRE_ASPECT", "LOOTING", "EFFICIENCY", "SILK_TOUCH", "UNBREAKING", "FORTUNE", "POWER", "PUNCH", "FLAME", "INFINITY", "LUCK_OF_THE_SEA", "LURE"]>
<#list (data.incompatibleEnchantments![]) as incompatible>
    <#assign incompatibleRaw = ((incompatible.getUnmappedValue())!"")?trim>
    <#if incompatibleRaw?starts_with("CUSTOM:")>
        <#assign incompatibleElement = (w.getWorkspace().getModElementByName(incompatibleRaw?replace("CUSTOM:", "")))!>
        <#if incompatibleElement?has_content && incompatibleElement.getTypeString() == "enchantment" && incompatibleElement.getRegistryName() != registryname>
            <#assign incompatibleRefs = incompatibleRefs + [package + ".init." + JavaModName + "Enchantments." + incompatibleElement.getRegistryNameUpper()]>
        </#if>
    <#elseif incompatibleRaw?has_content && !incompatibleRaw?starts_with("#") && knownEnchantmentKeys?seq_contains(incompatibleRaw)>
        <#assign incompatibleRefs = incompatibleRefs + [generator.map(incompatibleRaw, "enchantments")]>
    </#if>
</#list>
package ${package}.enchantment;

import net.minecraft.enchantment.Enchantment;
import net.minecraft.enchantment.EnumEnchantmentType;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemArmor;
import net.minecraft.item.ItemAxe;
import net.minecraft.item.ItemBow;
import net.minecraft.item.ItemFishingRod;
import net.minecraft.item.ItemShears;
import net.minecraft.item.ItemStack;
import net.minecraft.item.ItemSword;
import net.minecraft.item.ItemTool;
<#if (data.damageModifier!0) != 0>
import net.minecraft.util.DamageSource;
</#if>

/**
 * Enchantment generated by MCreator for Forge 1.7.10.
 * <p>
 * Forge 1.7.10 has no enchantment registry: the {@link Enchantment} constructor
 * stores this instance in {@code Enchantment.enchantmentsList} at the id
 * returned by the generated init class. The enchantment is registered when
 * {@code ${JavaModName}Enchantments.init()} is called during pre-init.
 */
public class ${name}Enchantment extends Enchantment {
<#if ignoredTags?has_content>

    // The following item tags have no Forge 1.7.10 equivalent and were ignored:
    // <#list ignoredTags as ignoredTag>${ignoredTag}<#sep>, </#list>
</#if>

    public ${name}Enchantment() {
        super(${package}.init.${JavaModName}Enchantments.nextFreeEnchantmentId(), ${(data.weight!10)?c}, EnumEnchantmentType.${category});
        setName("${modid}.${registryname}");
    }

    @Override
    public int getMaxLevel() {
        return ${(data.maxLevel!4)?c};
    }

    /**
     * Same cost curve as the 2026.3 data-driven definition: base 1 plus 10 per
     * level above the first.
     */
    @Override
    public int getMinEnchantability(int level) {
        return 1 + (level - 1) * 10;
    }

    /**
     * Same cost curve as the 2026.3 data-driven definition: base 6 plus 10 per
     * level above the first.
     */
    @Override
    public int getMaxEnchantability(int level) {
        return 6 + (level - 1) * 10;
    }
<#if (data.damageModifier!0) != 0>

    /**
     * 2026.3 "damage modifier" is the damage protection effect: each level adds
     * the configured amount to the armor enchantment protection modifier.
     */
    @Override
    public int calcModifierDamage(int level, DamageSource source) {
        return level * ${(data.damageModifier!0)?c};
    }
</#if>
<#if itemPredicates?has_content>

    /**
     * Item compatibility built from the 2026.3 "supported items" list.
     */
    @Override
    public boolean canApply(ItemStack stack) {
        if (stack == null || stack.getItem() == null) {
            return false;
        }
        Item item = stack.getItem();
        return <#list itemPredicates as predicate>(${predicate})<#sep> || </#list>;
    }
</#if>
<#if (data.isTreasureEnchantment)!false>

    /**
     * Treasure enchantments cannot be obtained from an enchanting table or an
     * enchanted book. They still work when applied with an anvil or commands.
     */
    @Override
    public boolean canApplyAtEnchantingTable(ItemStack stack) {
        return false;
    }

    @Override
    public boolean isAllowedOnBooks() {
        return false;
    }
</#if>
<#if incompatibleRefs?has_content>

    @Override
    public boolean canApplyTogether(Enchantment other) {
        if (other == null || !super.canApplyTogether(other)) {
            return false;
        }
<#list incompatibleRefs as incompatibleRef>
        if (other == ${incompatibleRef}) {
            return false;
        }
</#list>
        return true;
    }
</#if>
}
<#-- @formatter:on -->
