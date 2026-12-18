<#-- @formatter:off -->
<#--
  Forge 1.7.10 fluid block.

  BlockFluidClassic provides the flow and spread logic. RenderBlockFluid asks
  the block for its icon (top/bottom = still, sides = flowing), so both icons
  are registered here and also pushed to the shared Fluid instance for
  FluidStack rendering in tanks, buckets and other mods.
-->
package ${package}.block;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.block.material.Material;
import net.minecraft.client.renderer.texture.IIconRegister;
import net.minecraft.util.IIcon;
import net.minecraftforge.fluids.BlockFluidClassic;

import ${package}.init.${JavaModName}Fluids;

public class ${name}Block extends BlockFluidClassic {

    @SideOnly(Side.CLIENT)
    private IIcon stillIcon;

    @SideOnly(Side.CLIENT)
    private IIcon flowingIcon;

    public ${name}Block() {
        <#-- The 2026.3 data model stores WATER/LAVA in upper case; 1.7.10 Material constants are lower case. -->
        super(${package}.init.${JavaModName}Fluids.${registryname?upper_case}, Material.${(data.type!"WATER")?lower_case});
        setBlockName("${modid}.${registryname}");
        setHardness(100.0F);
        setResistance(${(data.resistance!100.0)?c}f);
        setDensity(${data.density});
        setTemperature(${data.temperature});
        <#if (data.flowRate!5) gt 0>
        setQuantaPerBlock(${data.flowRate});
        </#if>
        <#if (data.tickRate!10) gt 0>
        setTickRate(${data.tickRate});
        </#if>
        <#if (data.luminance!0) gt 0>
        setMaxScaledLight(${data.luminance});
        </#if>
    }

    @Override
    @SideOnly(Side.CLIENT)
    public IIcon getIcon(int side, int meta) {
        return (side == 0 || side == 1) ? stillIcon : flowingIcon;
    }

    @Override
    @SideOnly(Side.CLIENT)
    public void registerBlockIcons(IIconRegister register) {
        stillIcon = register.registerIcon("${data.textureStill.format("%s:%s")}");
        flowingIcon = register.registerIcon("${data.textureFlowing.format("%s:%s")}");
        blockIcon = stillIcon;
        ${package}.init.${JavaModName}Fluids.${registryname?upper_case}.setIcons(stillIcon, flowingIcon);
    }

}
<#-- @formatter:on -->
