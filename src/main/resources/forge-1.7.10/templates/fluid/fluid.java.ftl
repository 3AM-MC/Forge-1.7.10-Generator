<#-- @formatter:off -->
<#--
  Forge 1.7.10 fluid definition.

  A plain net.minecraftforge.fluids.Fluid instance carries the physical
  properties. Icons are attached on the client by the matching fluid block
  (registerBlockIcons), because 1.7.10 resolves block textures through IIcon
  registration rather than JSON models.
-->
package ${package}.fluid;

import net.minecraft.item.EnumRarity;
import net.minecraftforge.fluids.Fluid;

public class ${name}Fluid extends Fluid {

    public ${name}Fluid() {
        super("${registryname}");
        setUnlocalizedName("${modid}.${registryname}");
        setLuminosity(${data.luminosity});
        setDensity(${data.density});
        setViscosity(${data.viscosity});
        setTemperature(${data.temperature});
        <#assign rarity = (data.rarity!"COMMON")?lower_case>
        setRarity(EnumRarity.${rarity});
    }

}
<#-- @formatter:on -->
