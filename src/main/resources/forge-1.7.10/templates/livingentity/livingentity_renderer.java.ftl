<#-- @formatter:off -->
<#--
  Forge 1.7.10 living entity renderer.

  The model is picked from the element's mobModelName. Forge 1.7.10 only ships
  the vanilla box models, so every model name maps onto one of them:
    Biped / Piglin / custom names -> ModelBiped (rendered through RenderBiped)
    Chicken -> ModelChicken, Cow -> ModelCow, Creeper -> ModelCreeper,
    Ghast -> ModelGhast, Ocelot -> ModelOcelot, Pig -> ModelPig,
    Slime -> ModelSlime(16), Cod/Salmon -> ModelSquid,
    Spider -> ModelSpider, Villager -> ModelVillager(0.0F),
    Silverfish -> ModelSilverfish, Witch -> ModelWitch(0.0F)
  Unknown/custom model class names fall back to the biped model with the
  element texture (no generated custom ModelBase classes on 1.7.10).

  The texture is mobModelTexture resolved against textures/entities/ of the
  mod, or the vanilla texture that belongs to the chosen model.
-->
<#assign modelName = (data.mobModelName!"Biped")>
<#assign humanoid = !(modelName == "Chicken" || modelName == "Cow" || modelName == "Creeper" || modelName == "Ghast" || modelName == "Ocelot" || modelName == "Pig" || modelName == "Slime" || modelName == "Cod" || modelName == "Salmon" || modelName == "Spider" || modelName == "Villager" || modelName == "Silverfish" || modelName == "Witch")>
<#if modelName == "Chicken">
    <#assign modelExpression = "new ModelChicken()">
    <#assign fallbackTexture = "textures/entity/chicken.png">
<#elseif modelName == "Cow">
    <#assign modelExpression = "new ModelCow()">
    <#assign fallbackTexture = "textures/entity/cow/cow.png">
<#elseif modelName == "Creeper">
    <#assign modelExpression = "new ModelCreeper()">
    <#assign fallbackTexture = "textures/entity/creeper/creeper.png">
<#elseif modelName == "Ghast">
    <#assign modelExpression = "new ModelGhast()">
    <#assign fallbackTexture = "textures/entity/ghast/ghast.png">
<#elseif modelName == "Ocelot">
    <#assign modelExpression = "new ModelOcelot()">
    <#assign fallbackTexture = "textures/entity/cat/ocelot.png">
<#elseif modelName == "Pig">
    <#assign modelExpression = "new ModelPig()">
    <#assign fallbackTexture = "textures/entity/pig/pig.png">
<#elseif modelName == "Slime">
    <#assign modelExpression = "new ModelSlime(16)">
    <#assign fallbackTexture = "textures/entity/slime/slime.png">
<#elseif modelName == "Cod" || modelName == "Salmon">
    <#assign modelExpression = "new ModelSquid()">
    <#assign fallbackTexture = "textures/entity/squid.png">
<#elseif modelName == "Spider">
    <#assign modelExpression = "new ModelSpider()">
    <#assign fallbackTexture = "textures/entity/spider/spider.png">
<#elseif modelName == "Villager">
    <#assign modelExpression = "new ModelVillager(0.0F)">
    <#assign fallbackTexture = "textures/entity/villager/villager.png">
<#elseif modelName == "Silverfish">
    <#assign modelExpression = "new ModelSilverfish()">
    <#assign fallbackTexture = "textures/entity/silverfish.png">
<#elseif modelName == "Witch">
    <#assign modelExpression = "new ModelWitch(0.0F)">
    <#assign fallbackTexture = "textures/entity/witch.png">
<#else>
    <#assign modelExpression = "new ModelBiped()">
    <#assign fallbackTexture = "textures/entity/steve.png">
</#if>
package ${package}.client.renderer;

import net.minecraft.client.model.ModelBase;
import net.minecraft.client.model.ModelBiped;
import net.minecraft.client.model.ModelChicken;
import net.minecraft.client.model.ModelCow;
import net.minecraft.client.model.ModelCreeper;
import net.minecraft.client.model.ModelGhast;
import net.minecraft.client.model.ModelOcelot;
import net.minecraft.client.model.ModelPig;
import net.minecraft.client.model.ModelSilverfish;
import net.minecraft.client.model.ModelSlime;
import net.minecraft.client.model.ModelSpider;
import net.minecraft.client.model.ModelSquid;
import net.minecraft.client.model.ModelVillager;
import net.minecraft.client.model.ModelWitch;
import net.minecraft.client.renderer.entity.RenderBiped;
import net.minecraft.client.renderer.entity.RenderLiving;
import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityLiving;
import net.minecraft.util.ResourceLocation;
import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;

import ${package}.entity.${name}Entity;

@SideOnly(Side.CLIENT)
public class ${name}Renderer extends <#if humanoid>RenderBiped<#else>RenderLiving</#if> {

    <#if (data.mobModelTexture!"")?has_content>
    private static final ResourceLocation TEXTURE = getTexture("${data.mobModelTexture}");
    <#else>
    private static final ResourceLocation TEXTURE = new ResourceLocation("${fallbackTexture}");
    </#if>

    public ${name}Renderer() {
        super(${modelExpression}, ${data.modelShadowSize?c}F);
    }

    <#if humanoid>
    @Override
    protected ResourceLocation getEntityTexture(EntityLiving entity) {
        return TEXTURE;
    }
    <#else>
    @Override
    protected ResourceLocation getEntityTexture(Entity entity) {
        return TEXTURE;
    }
    </#if>

    private static ResourceLocation getTexture(String path) {
        if (path == null || path.isEmpty())
            return new ResourceLocation("${fallbackTexture}");
        if (path.contains(":"))
            return new ResourceLocation(path);
        if (!path.endsWith(".png"))
            path += ".png";
        return new ResourceLocation("${modid}", "textures/entities/" + path);
    }

}
<#-- @formatter:on -->
