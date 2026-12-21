<#-- @formatter:off -->
<#--
  Forge 1.7.10 item.

  Only fields implemented by the A batch are read here. Unsupported fields are
  hidden by item.definition.yaml so that generated code never silently drops a
  configured behavior.
-->
<#include "/creativeTabs.ftl">
<#include "/procedures.java.ftl">
package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemFood;
import net.minecraft.item.ItemStack;
import net.minecraft.util.StatCollector;
import net.minecraft.world.World;
import net.minecraftforge.common.util.ForgeDirection;
import ${package}.procedures.*;

public class ${name}Item extends <#if (data.isFood)!false>ItemFood<#else>Item</#if> {

    public ${name}Item() {
        <#if (data.isFood)!false>
        super(${(data.nutritionalValue)!0}, ${(data.saturation)!0}f, ${((data.isMeat)!false)?c});
        </#if>
        setUnlocalizedName("${modid}.${registryname}");
        <#if data.texture?has_content>
        <#assign itemTexture = data.texture.namespace() + ":" + data.texture.name()>
        <#--
          Heart of the Sea was added in 1.13 and has no 1.7.10 texture.
          Fall back to an existing vanilla item sprite instead of leaving
          the item with a missing texture error.
        -->
        <#if itemTexture == "minecraft:heart_of_the_sea">
        <#assign itemTexture = "minecraft:ender_eye">
        </#if>
        setTextureName("${itemTexture}");
        <#else>
        setTextureName("${modid}:${registryname}");
        </#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
        <#if (data.isFood)!false && (data.isAlwaysEdible)!false>
        setAlwaysEdible();
        </#if>

        <#if (data.damageCount!0) != 0>
        setMaxStackSize(1);
        setMaxDamage(${data.damageCount});
        <#elseif (data.stackSize!64) != 64>
        setMaxStackSize(${data.stackSize});
        </#if>
    }

    <#assign rarity = (data.rarity!"COMMON")?lower_case>
    <#if rarity != "common">
    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${rarity};
    }
    </#if>

    @Override
    public int getItemEnchantability() {
        return ${data.enchantability!0};
    }

    <#if hasProcedure(data.onRightClickedOnBlock)>
    @Override
    public boolean onItemUse(ItemStack stack, EntityPlayer player, World world, int x, int y, int z, int side, float hitX, float hitY, float hitZ) {
        Object result = <@procedureToRetvalCode name=(data.onRightClickedOnBlock.getName()) dependencies=(data.onRightClickedOnBlock.getDependencies(generator.getWorkspace())) customVals={"world": "world", "x": "(double) x", "y": "(double) y", "z": "(double) z", "entity": "player", "direction": "ForgeDirection.getOrientation(side)", "itemstack": "stack"}/>;
        if (result instanceof Boolean) {
            return ((Boolean) result).booleanValue();
        }
        return "SUCCESS".equals(String.valueOf(result)) || "CONSUME".equals(String.valueOf(result));
    }
    </#if>

    @Override
    public String getItemStackDisplayName(ItemStack stack) {
        String key = getUnlocalizedName(stack);
        String translated = StatCollector.translateToLocal(key);
        if (translated != null && !translated.equals(key)) {
            return translated.trim();
        }
        return super.getItemStackDisplayName(stack);
    }

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    @SideOnly(Side.CLIENT)
    public void getSubItems(Item item, CreativeTabs tab, List subItems) {
        <#list ((data.creativeTabs)![]) as creativeTab>
        if (tab == ${creativeTabValue([creativeTab])}) {
            subItems.add(new ItemStack(item));
        }
        </#list>
    }
    </#if>
}
<#-- @formatter:on -->
