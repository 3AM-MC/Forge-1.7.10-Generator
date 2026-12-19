<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom particle.

  EntityFX draws with a sprite from the block atlas (getFXLayer() == 1).
  Animated particles slice the registered sprite into getTextureTileCount()
  equally high vertical frames and pick the frame from the particle age.
-->
<#include "/procedures.java.ftl">
<#assign frameCount = data.getTextureTileCount()>
<#assign maxAgeDiff2 = data.maxAgeDiff * 2>
package ${package}.client.particle;

import ${package}.procedures.*;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.particle.EntityFX;
import net.minecraft.client.renderer.Tessellator;
import net.minecraft.client.renderer.texture.TextureMap;
import net.minecraft.util.IIcon;
import net.minecraft.world.World;

@SideOnly(Side.CLIENT)
public class ${name}Particle extends EntityFX {

	private static IIcon icon;

	private final float baseScale;

	public static void registerIcons(TextureMap map) {
		icon = map.registerIcon("${modid}:particle/${registryname}");
	}

	public ${name}Particle(World world, double x, double y, double z, double vx, double vy, double vz) {
		super(world, x, y, z);
		this.setSize(${data.width}f, ${data.height}f);
		<#if !hasProcedure(data.scale) && data.scale??>
		<#if data.fixedScale>
		this.particleScale = 0.75f * ${data.scale.getFixedValue()}f;
		<#else>
		this.particleScale *= ${data.scale.getFixedValue()}f;
		</#if>
		</#if>
		this.baseScale = this.particleScale;
		<#if data.maxAgeDiff gt 0>
		this.particleMaxAge = (int) Math.max(1, ${data.maxAge?c} + (this.rand.nextInt(${maxAgeDiff2?c}) - ${data.maxAgeDiff?c}));
		<#else>
		this.particleMaxAge = ${data.maxAge?c};
		</#if>
		this.particleGravity = ${data.gravity}f;
		this.motionX = vx * ${data.speedFactor};
		this.motionY = vy * ${data.speedFactor};
		this.motionZ = vz * ${data.speedFactor};
		this.particleRed = 1.0F;
		this.particleGreen = 1.0F;
		this.particleBlue = 1.0F;
		this.particleAlpha = 1.0F;
		this.particleIcon = icon;
	}

	@Override
	public int getFXLayer() {
		return 1;
	}

	<#if data.emissiveRendering>
	@Override
	public int getBrightnessForRender(float partialTicks) {
		return 15728880;
	}
	</#if>

	@Override
	public void onUpdate() {
		super.onUpdate();
		if (this.isDead) {
			return;
		}
		<#if hasProcedure(data.scale)>
		{
			World world = this.worldObj;
			double x = this.posX;
			double y = this.posY;
			double z = this.posZ;
			this.particleScale = this.baseScale * (float) (<@procedureOBJToNumberCode data.scale/>);
		}
		</#if>
		<#if hasProcedure(data.additionalExpiryCondition)>
		{
			World world = this.worldObj;
			double x = this.posX;
			double y = this.posY;
			double z = this.posZ;
			if (<@procedureOBJToConditionCode data.additionalExpiryCondition/>) {
				this.setDead();
			}
		}
		</#if>
	}

	<#if data.animate>
	@Override
	public void renderParticle(Tessellator tessellator, float partialTicks, float rotationX, float rotationZ, float rotationYZ, float rotationXY, float rotationXZ) {
		if (icon == null) {
			return;
		}
		float minU = icon.getMinU();
		float maxU = icon.getMaxU();
		float minV = icon.getMinV();
		float maxV = icon.getMaxV();
		int frameCount = ${frameCount?c};
		int frame = frameCount <= 1 ? 0 : (this.particleAge / ${data.frameDuration?c}) % frameCount;
		float frameHeight = (maxV - minV) / frameCount;
		float v0 = minV + frame * frameHeight;
		float v1 = v0 + frameHeight;
		float f10 = 0.1F * this.particleScale;
		float f11 = (float) (this.prevPosX + (this.posX - this.prevPosX) * (double) partialTicks - EntityFX.interpPosX);
		float f12 = (float) (this.prevPosY + (this.posY - this.prevPosY) * (double) partialTicks - EntityFX.interpPosY);
		float f13 = (float) (this.prevPosZ + (this.posZ - this.prevPosZ) * (double) partialTicks - EntityFX.interpPosZ);
		tessellator.setColorRGBA_F(this.particleRed, this.particleGreen, this.particleBlue, this.particleAlpha);
		tessellator.addVertexWithUV((double) (f11 - rotationX * f10 - rotationXY * f10), (double) (f12 - rotationZ * f10), (double) (f13 - rotationYZ * f10 - rotationXZ * f10), (double) maxU, (double) v1);
		tessellator.addVertexWithUV((double) (f11 - rotationX * f10 + rotationXY * f10), (double) (f12 + rotationZ * f10), (double) (f13 - rotationYZ * f10 + rotationXZ * f10), (double) maxU, (double) v0);
		tessellator.addVertexWithUV((double) (f11 + rotationX * f10 + rotationXY * f10), (double) (f12 + rotationZ * f10), (double) (f13 + rotationYZ * f10 + rotationXZ * f10), (double) minU, (double) v0);
		tessellator.addVertexWithUV((double) (f11 + rotationX * f10 - rotationXY * f10), (double) (f12 - rotationZ * f10), (double) (f13 + rotationYZ * f10 - rotationXZ * f10), (double) minU, (double) v1);
	}
	</#if>
}
<#-- @formatter:on -->
