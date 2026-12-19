<#-- @formatter:off -->
<#--
  Forge 1.7.10 client entity renderer registration.

  This class is only loaded on the physical client: the generated mod class
  calls ${JavaModName}Entities.init() from preInit, which invokes register()
  only when FMLCommonHandler.getSide().isClient().

  Living entities use their generated model renderer; custom ranged living
  entity projectiles reuse the vanilla arrow renderer; projectiles use an item
  sprite renderer; special entities (boats) use a RenderBoat subclass with the
  element's texture.
-->
package ${package}.init;

import cpw.mods.fml.client.registry.RenderingRegistry;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.renderer.entity.RenderArrow;

@SideOnly(Side.CLIENT)
public class ${JavaModName}EntityRenderers {

    public static void register() {
        <#list (types.livingentities![]) as entity>
        <#assign entityName = entity.getModElement().getName()>
        RenderingRegistry.registerEntityRenderingHandler(${package}.entity.${entityName}Entity.class, new ${package}.client.renderer.${entityName}Renderer());
        <#if entity.hasCustomProjectile()>
        RenderingRegistry.registerEntityRenderingHandler(${package}.entity.${entityName}EntityProjectile.class, new RenderArrow());
        </#if>
        </#list>
        <#list (types.projectiles![]) as projectile>
        RenderingRegistry.registerEntityRenderingHandler(${package}.entity.${projectile.getModElement().getName()}Entity.class, new ${package}.client.renderer.${projectile.getModElement().getName()}Renderer());
        </#list>
        <#list (types.specialentities![]) as specialentity>
        RenderingRegistry.registerEntityRenderingHandler(${package}.entity.${specialentity.getModElement().getName()}Entity.class, new ${package}.client.renderer.${specialentity.getModElement().getName()}Renderer());
        </#list>
    }

}
<#-- @formatter:on -->
