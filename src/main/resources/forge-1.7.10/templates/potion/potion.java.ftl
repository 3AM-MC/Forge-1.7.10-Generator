<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom potion type.

  The instance registers itself in Potion.potionTypes[id] from the Potion
  constructor. The liquid colour is the average RGB of the configured effects,
  mirroring the colour calculation of modern MCreator potions.
-->
package ${package}.potion;

import net.minecraft.potion.Potion;

public class ${name}Potion extends Potion {

	public ${name}Potion(int id) {
		super(id, false, liquidColor());
		setPotionName("potion.${modid}.${registryname}");
	}

	public static int liquidColor() {
		int r = 0;
		int g = 0;
		int b = 0;
		int n = 0;
		<#list (data.effects![]) as entry>
		r += (${entry.getLiquidColor(w.getWorkspace())?c} >> 16) & 255;
		g += (${entry.getLiquidColor(w.getWorkspace())?c} >> 8) & 255;
		b += ${entry.getLiquidColor(w.getWorkspace())?c} & 255;
		n++;
		</#list>
		if (n == 0) {
			return 0xFFFFFF;
		}
		return ((r / n) << 16) | ((g / n) << 8) | (b / n);
	}
}
<#-- @formatter:on -->
