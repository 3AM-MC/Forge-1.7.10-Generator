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
<#assign boxRegex = "texOffs\\((\\d+),\\s*(\\d+)\\)\\s*\\.addBox\\((-?[0-9.]+F),\\s*(-?[0-9.]+F),\\s*(-?[0-9.]+F),\\s*([0-9.]+F),\\s*([0-9.]+F),\\s*([0-9.]+F)(?:,\\s*new CubeDeformation\\(([0-9.-]+F)\\))?\\)">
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
        super(0.0F);
        this.${partName} = new ModelRenderer(this);
        <#list norm?matches(boxRegex) as box>
        <#assign w = box?groups[6]?replace("F", "", "r")?number?int?c>
        <#assign h = box?groups[7]?replace("F", "", "r")?number?int?c>
        <#assign d = box?groups[8]?replace("F", "", "r")?number?int?c>
        this.${partName}.setTextureOffset(${box?groups[1]}, ${box?groups[2]});
        this.${partName}.addBox(${box?groups[3]}, ${box?groups[4]}, ${box?groups[5]}, ${w}, ${h}, ${d}<#if (box?groups[9])??>, ${box?groups[9]}</#if>);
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
