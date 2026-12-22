<#-- @formatter:off -->
<#--
  Forge 1.7.10 fluid bucket.

  ItemBucket already implements filling on right click and places the fluid as
  a source block (metadata 0). Picking the fluid back up with an empty vanilla
  bucket is handled by the FillBucketEvent listener in the fluids initializer.
  When the element has no dedicated bucket texture the vanilla bucket icon is
  reused instead of pointing at a missing asset.
-->
<#include "/creativeTabs.ftl">
package ${package}.item;

import java.util.List;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.Block;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.item.EnumRarity;
import net.minecraft.item.Item;
import net.minecraft.item.ItemBucket;
import net.minecraft.item.ItemStack;

public class ${name}Bucket extends ItemBucket {

    public ${name}Bucket(Block block) {
        super(block);
        setUnlocalizedName("${modid}.${registryname}_bucket");
<#if data.textureBucket?has_content>
setTextureName("${data.textureBucket.format("%s:%s")}");
<#else>
setTextureName("bucket_empty");
</#if>
        setCreativeTab(${creativeTabValue((data.creativeTabs)![])});
        setMaxStackSize(1);
    }

    <#assign rarity = (data.rarity!"COMMON")?lower_case>
    <#if rarity != "common">
    @Override
    public EnumRarity getRarity(ItemStack stack) {
        return EnumRarity.${rarity};
    }
    </#if>

    <#if (((data.creativeTabs)![])?size gt 1)>
    @Override
    public CreativeTabs[] getCreativeTabs() {
        return new CreativeTabs[] {
            <#list ((data.creativeTabs)![]) as creativeTab>
            ${creativeTabValue([creativeTab])}<#if creativeTab?has_next>,</#if>
            </#list>
        };
    }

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
