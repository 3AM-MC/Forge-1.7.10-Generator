<#-- @formatter:off -->
<#--
  Forge 1.7.10 HUD overlay.

  Rendered from RenderGameOverlayEvent.Post for the HELMET element. The GL
  attribute state is pushed/popped around all drawing so other overlay
  listeners keep their state. Textures use the modern screens/ layout and
  Gui.func_146110_a (arbitrary sized textured rectangle).
-->
<#include "/procedures.java.ftl">
package ${package}.client.screens;

import ${package}.procedures.*;
import cpw.mods.fml.common.eventhandler.EventPriority;
import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.Minecraft;
import net.minecraft.client.gui.Gui;
import net.minecraft.client.gui.inventory.GuiInventory;
import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.util.ResourceLocation;
import net.minecraft.world.World;
import net.minecraftforge.client.event.RenderGameOverlayEvent;
import org.lwjgl.opengl.GL11;

@SideOnly(Side.CLIENT)
public class ${name}Overlay {

	<#if data.baseTexture?has_content>
	private static final ResourceLocation BACKGROUND = new ResourceLocation("${modid}:textures/screens/${data.baseTexture}");
	</#if>
	<#list data.getComponentsOfType("Image") as component>
	private static final ResourceLocation IMAGE_${component?index} = new ResourceLocation("${modid}:textures/screens/${component.image}");
	</#list>
	<#list data.getComponentsOfType("Sprite") as component>
	private static final ResourceLocation SPRITE_${component?index} = new ResourceLocation("${modid}:textures/screens/${component.sprite}");
	</#list>

	@SubscribeEvent(priority = EventPriority.${data.priority})
	public void eventHandler(RenderGameOverlayEvent.Post event) {
		if (event.type != RenderGameOverlayEvent.ElementType.HELMET) {
			return;
		}
		int w = event.resolution.getScaledWidth();
		int h = event.resolution.getScaledHeight();
		World world = null;
		double x = 0;
		double y = 0;
		double z = 0;
		EntityPlayer entity = Minecraft.getMinecraft().thePlayer;
		if (entity != null) {
			world = entity.worldObj;
			x = entity.posX;
			y = entity.posY;
			z = entity.posZ;
		}
		if (<@procedureOBJToConditionCode data.displayCondition/>) {
			GL11.glPushAttrib(GL11.GL_ALL_ATTRIB_BITS);
			GL11.glDisable(GL11.GL_DEPTH_TEST);
			GL11.glDepthMask(false);
			GL11.glEnable(GL11.GL_BLEND);
			GL11.glBlendFunc(GL11.GL_SRC_ALPHA, GL11.GL_ONE_MINUS_SRC_ALPHA);
			GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
			<#if data.baseTexture?has_content>
			Minecraft.getMinecraft().getTextureManager().bindTexture(BACKGROUND);
			Gui.func_146110_a(0, 0, 0, 0, w, h, w, h);
			</#if>
			<#list data.getComponentsOfType("Image") as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>) {
			</#if>
				Minecraft.getMinecraft().getTextureManager().bindTexture(IMAGE_${component?index});
				GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
				Gui.func_146110_a(<@calculatePosition component/>, 0, 0, ${component.getWidth(w.getWorkspace())?c}, ${component.getHeight(w.getWorkspace())?c}, ${component.getWidth(w.getWorkspace())?c}, ${component.getHeight(w.getWorkspace())?c});
			<#if hasProcedure(component.displayCondition)>
			}
			</#if>
			</#list>
			<#list data.getComponentsOfType("Sprite") as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>) {
			</#if>
				Minecraft.getMinecraft().getTextureManager().bindTexture(SPRITE_${component?index});
				GL11.glColor4f(1.0F, 1.0F, 1.0F, 1.0F);
				Gui.func_146110_a(<@calculatePosition component/>, <#if (component.getTextureWidth(w.getWorkspace()) gt component.getTextureHeight(w.getWorkspace()))><@getSpriteByIndex component "width"/>, 0<#else>0, <@getSpriteByIndex component "height"/></#if>, ${component.getWidth(w.getWorkspace())?c}, ${component.getHeight(w.getWorkspace())?c}, ${component.getTextureWidth(w.getWorkspace())?c}, ${component.getTextureHeight(w.getWorkspace())?c});
			<#if hasProcedure(component.displayCondition)>
			}
			</#if>
			</#list>
			<#list data.getComponentsOfType("Label") as component>
			<#if hasProcedure(component.displayCondition)>
			if (<@procedureOBJToConditionCode component.displayCondition/>) {
			</#if>
				Minecraft.getMinecraft().fontRenderer.<#if component.hasShadow>drawStringWithShadow<#else>drawString</#if>(<#if hasProcedure(component.text)><@procedureOBJToStringCode component.text/><#else>net.minecraft.util.StatCollector.translateToLocal("gui.${modid}.${registryname}.${component.getName()}")</#if>, <@calculatePosition component/>, ${component.color.getRGB()?c});
			<#if hasProcedure(component.displayCondition)>
			}
			</#if>
			</#list>
			<#list data.getComponentsOfType("EntityModel") as component>
			if (<@procedureOBJToConditionCode component.entityModel/> instanceof EntityLivingBase) {
				EntityLivingBase livingEntity = (EntityLivingBase) <@procedureOBJToConditionCode component.entityModel/>;
				<#assign position><@calculatePosition component=component x_offset=10 y_offset=20/></#assign>
				<#assign posX = position?keep_before(",")?trim>
				<#assign posY = position?keep_after(",")?trim>
				<#if hasProcedure(component.displayCondition)>
				if (<@procedureOBJToConditionCode component.displayCondition/>) {
				</#if>
				GuiInventory.func_147046_a(${posX}, ${posY}, ${component.scale?c}, ${component.rotationX / 20.0}F, 0.0F, livingEntity);
				<#if hasProcedure(component.displayCondition)>
				}
				</#if>
			}
			</#list>
			GL11.glPopAttrib();
		}
	}
}

<#macro calculatePosition component x_offset=0 y_offset=0>
	<#if component.anchorPoint.name() == "TOP_LEFT">
		${component.x + x_offset}, ${component.y + y_offset}
	<#elseif component.anchorPoint.name() == "TOP_CENTER">
		w / 2 + ${component.x - (213 - x_offset)}, ${component.y + y_offset}
	<#elseif component.anchorPoint.name() == "TOP_RIGHT">
		w - ${427 - (component.x + x_offset)}, ${component.y + y_offset}
	<#elseif component.anchorPoint.name() == "CENTER_LEFT">
		${component.x + x_offset}, h / 2 + ${component.y - (120 - y_offset)}
	<#elseif component.anchorPoint.name() == "CENTER">
		w / 2 + ${component.x - (213 - x_offset)}, h / 2 + ${component.y - (120 - y_offset)}
	<#elseif component.anchorPoint.name() == "CENTER_RIGHT">
		w - ${427 - (component.x + x_offset)}, h / 2 + ${component.y - (120 - y_offset)}
	<#elseif component.anchorPoint.name() == "BOTTOM_LEFT">
		${component.x + x_offset}, h - ${240 - (component.y + y_offset)}
	<#elseif component.anchorPoint.name() == "BOTTOM_CENTER">
		w / 2 + ${component.x - (213 - x_offset)}, h - ${240 - (component.y + y_offset)}
	<#elseif component.anchorPoint.name() == "BOTTOM_RIGHT">
		w - ${427 - (component.x + x_offset)}, h - ${240 - (component.y + y_offset)}
	</#if>
</#macro>

<#macro getSpriteByIndex component dim>
	<#if hasProcedure(component.spriteIndex)>
		net.minecraft.util.MathHelper.clamp_int((int) (<@procedureOBJToNumberCode component.spriteIndex/>) * <#if dim == "width">${component.getWidth(w.getWorkspace())?c}<#else>${component.getHeight(w.getWorkspace())?c}</#if>, 0, <#if dim == "width">${(component.getTextureWidth(w.getWorkspace()) - component.getWidth(w.getWorkspace()))?c}<#else>${(component.getTextureHeight(w.getWorkspace()) - component.getHeight(w.getWorkspace()))?c}</#if>)
	<#else>
		<#if dim == "width">
			${(component.getWidth(w.getWorkspace()) * component.spriteIndex.getFixedValue())?int}
		<#else>
			${(component.getHeight(w.getWorkspace()) * component.spriteIndex.getFixedValue())?int}
		</#if>
	</#if>
</#macro>
<#-- @formatter:on -->
