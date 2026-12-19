<#-- @formatter:off -->
<#--
  Forge 1.7.10 special entity renderer.

  Extends vanilla RenderBoat (ModelBoat) so the entity keeps the classic boat
  shape and animation, overriding only the texture: the element's entity
  texture is copied to assets/<modid>/textures/entities/<registryname>.png.
  Without an entity texture the vanilla boat texture is used.
-->
package ${package}.client.renderer;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.renderer.entity.RenderBoat;
import net.minecraft.entity.item.EntityBoat;
import net.minecraft.util.ResourceLocation;

@SideOnly(Side.CLIENT)
public class ${name}Renderer extends RenderBoat {

    <#if data.entityTexture?? && data.entityTexture.getRawTextureName()?has_content>
    private static final ResourceLocation TEXTURE = new ResourceLocation("${modid}", "textures/entities/${registryname}.png");
    <#else>
    private static final ResourceLocation TEXTURE = new ResourceLocation("textures/entity/boat.png");
    </#if>

    @Override
    protected ResourceLocation getEntityTexture(EntityBoat entity) {
        return TEXTURE;
    }

}
<#-- @formatter:on -->
