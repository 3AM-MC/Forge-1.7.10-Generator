<#-- @formatter:off -->
<#--
  Forge 1.7.10 drinkable custom potion item.

  Extends ItemPotion so the vanilla drinking animation, glass bottle return and
  server-side effect application work unchanged; only the effect list, the icon
  and the display name are overridden. Icons reuse the vanilla potion bottle
  and liquid overlay sprites, tinted with the potion's liquid colour.
-->
package ${package}.potion;

import java.util.ArrayList;
import java.util.List;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.renderer.texture.IIconRegister;
import net.minecraft.creativetab.CreativeTabs;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.item.Item;
import net.minecraft.item.ItemPotion;
import net.minecraft.item.ItemStack;
import net.minecraft.potion.Potion;
import net.minecraft.potion.PotionEffect;
import net.minecraft.util.IIcon;
import net.minecraft.util.StatCollector;

public class ${name}PotionItem extends ItemPotion {

	@SideOnly(Side.CLIENT)
	private IIcon bottleIcon;
	@SideOnly(Side.CLIENT)
	private IIcon overlayIcon;

	public ${name}PotionItem() {
		super();
		setUnlocalizedName("${modid}.${registryname}");
		setTextureName("${modid}:${registryname}");
		setCreativeTab(CreativeTabs.tabBrewing);
		setMaxStackSize(1);
	}

	@Override
	@SideOnly(Side.CLIENT)
	@SuppressWarnings("unchecked")
	public void getSubItems(Item item, CreativeTabs tab, List subItems) {
		if (tab == getCreativeTab()) {
			subItems.add(new ItemStack(item, 1, 0));
		}
	}

	private static int idOf(Potion potion) {
		for (int i = 0; i < Potion.potionTypes.length; i++) {
			if (Potion.potionTypes[i] == potion) {
				return i;
			}
		}
		return 0;
	}

	public static List<PotionEffect> buildEffects() {
		List<PotionEffect> list = new ArrayList<PotionEffect>();
		<#list (data.effects![]) as entry>
		<#assign effRaw = entry.effect.getUnmappedValue()>
		<#if effRaw?starts_with("CUSTOM:")>
		<#-- mapping template yields <JavaModName>PotionEffects.<REGISTRYNAME>, declared in the init package -->
		<#assign eff = package + ".init." + generator.map(effRaw, "effects")>
		<#else>
		<#assign eff = generator.map(effRaw, "effects")>
		</#if>
		list.add(new PotionEffect(idOf(${eff}), <#if entry.infinite>2147483647<#else>${entry.getDuration()?c}</#if>, ${entry.amplifier?c}<#if entry.ambient>, true</#if>));
		</#list>
		return list;
	}

	@Override
	public List<PotionEffect> getEffects(ItemStack stack) {
		return buildEffects();
	}

	@Override
	public List<PotionEffect> getEffects(int meta) {
		return buildEffects();
	}

	@Override
	public String getItemStackDisplayName(ItemStack stack) {
		return StatCollector.translateToLocal(getUnlocalizedName(stack) + ".name");
	}

	@Override
	@SuppressWarnings("unchecked")
	public void addInformation(ItemStack stack, EntityPlayer player, List list, boolean advanced) {
		for (PotionEffect effect : buildEffects()) {
			list.add(StatCollector.translateToLocal(effect.getEffectName()) + " (" + Potion.getDurationString(effect) + ")");
		}
	}

	@Override
	@SideOnly(Side.CLIENT)
	public void registerIcons(IIconRegister register) {
		this.bottleIcon = register.registerIcon("potion_bottle_drinkable");
		this.overlayIcon = register.registerIcon("potion_overlay");
	}

	@Override
	@SideOnly(Side.CLIENT)
	public IIcon getIconFromDamage(int meta) {
		return this.bottleIcon;
	}

	@Override
	@SideOnly(Side.CLIENT)
	public IIcon getIconFromDamageForRenderPass(int meta, int pass) {
		return pass == 0 ? this.overlayIcon : this.bottleIcon;
	}

	@Override
	@SideOnly(Side.CLIENT)
	public boolean requiresMultipleRenderPasses() {
		return true;
	}

	@Override
	@SideOnly(Side.CLIENT)
	public int getColorFromItemStack(ItemStack stack, int pass) {
		return pass == 0 ? ${name}Potion.liquidColor() : 16777215;
	}
}
<#-- @formatter:on -->
