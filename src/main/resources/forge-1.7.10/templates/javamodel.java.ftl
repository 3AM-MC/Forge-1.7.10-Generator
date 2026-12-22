<#-- @formatter:off -->
<#--
  Converts a Blockbench Java armor model (EntityModel / ModelPart / CubeListBuilder)
  into a Forge 1.7.10 ModelBiped subclass rendered by Item#getArmorModel.
  Only the root armor shell part is converted; part offsets are entity pivots and
  are intentionally omitted so the cubes stay in head local coordinates.
-->
<#assign norm = model?replace("\\s+", " ", "r")>
<#assign classMatch = norm?matches("class\\s+(\\w+)\\s*<")?first>
<#assign partMatch = norm?matches("getChild\\(\"(\\w+)\"\\)")?first>
<#assign modelClass = classMatch?groups[1]>
<#assign partName = partMatch?groups[1]>
<#assign boxRegex = "texOffs\\((\\d+),\\s*(\\d+)\\)((?:\\s*\\.mirror\\([^)]*\\))*)\\s*\\.addBox\\((-?[0-9.]+F),\\s*(-?[0-9.]+F),\\s*(-?[0-9.]+F),\\s*([0-9.]+F),\\s*([0-9.]+F),\\s*([0-9.]+F)(?:,\\s*new CubeDeformation\\(([0-9.-]+F)\\))?\\)((?:\\s*\\.mirror\\([^)]*\\))*)">
<#assign textureWidth = 64>
<#assign textureHeight = 32>
<#assign boxes = norm?matches(boxRegex)>
<#list boxes as box>
    <#assign uOff = box?groups[1]?number>
    <#assign vOff = box?groups[2]?number>
    <#assign boxW = box?groups[7]?replace("F", "", "r")?number>
    <#assign boxH = box?groups[8]?replace("F", "", "r")?number>
    <#assign boxD = box?groups[9]?replace("F", "", "r")?number>
    <#assign needW = (uOff + 2 * boxW + 2 * boxD)?int>
    <#assign needH = (vOff + boxD + boxH)?int>
    <#if needW gt textureWidth><#assign textureWidth = needW></#if>
    <#if needH gt textureHeight><#assign textureHeight = needH></#if>
</#list>
<#assign texMax = textureWidth>
<#if textureHeight gt texMax><#assign texMax = textureHeight></#if>
<#assign texSize = 64>
<#if texMax gt 64><#assign texSize = 128></#if>
<#if texMax gt 128><#assign texSize = 256></#if>
<#if texMax gt 256><#assign texSize = 512></#if>
<#if texMax gt 512><#assign texSize = 1024></#if>
package ${package}.client.model;

import cpw.mods.fml.relauncher.Side;
import cpw.mods.fml.relauncher.SideOnly;
import net.minecraft.client.model.ModelBiped;
import net.minecraft.client.model.ModelRenderer;
import net.minecraft.entity.Entity;

@SideOnly(Side.CLIENT)
public class ${modelClass} extends ModelBiped {

    private final ModelRenderer ${partName};

    public ${modelClass}() {
        super(0.0F, 0.0F, ${texSize?c}, ${texSize?c});
        this.${partName} = new ModelRenderer(this);
        <#assign mirrorState = false>
        <#list norm?matches(boxRegex) as box>
        <#list box?groups[3]?matches("\\.mirror\\(([^)]*)\\)") as mirrorCall>
        <#assign mirrorArg = mirrorCall?groups[1]?trim>
        <#assign mirrorState = (mirrorArg == "" || mirrorArg == "true")>
        </#list>
        <#assign w = box?groups[7]?replace("F", "", "r")?number?int?c>
        <#assign h = box?groups[8]?replace("F", "", "r")?number?int?c>
        <#assign d = box?groups[9]?replace("F", "", "r")?number?int?c>
        this.${partName}.mirror = ${mirrorState?c};
        this.${partName}.setTextureOffset(${box?groups[1]}, ${box?groups[2]});
        this.${partName}.addBox(${box?groups[4]}, ${box?groups[5]}, ${box?groups[6]}, ${w}, ${h}, ${d}<#if (box?groups[10])??>, ${box?groups[10]}</#if>);
        <#list box?groups[11]?matches("\\.mirror\\(([^)]*)\\)") as mirrorCall>
        <#assign mirrorArg = mirrorCall?groups[1]?trim>
        <#assign mirrorState = (mirrorArg == "" || mirrorArg == "true")>
        </#list>
        </#list>
    }

    @Override
    public void render(Entity entity, float limbSwing, float limbSwingAmount, float ageInTicks, float netHeadYaw, float headPitch, float scale) {
        this.${partName}.rotateAngleX = headPitch / (180F / (float) Math.PI);
        this.${partName}.rotateAngleY = netHeadYaw / (180F / (float) Math.PI);
        this.${partName}.rotateAngleZ = 0.0F;
        this.${partName}.render(scale);
    }
}
<#-- @formatter:on -->
