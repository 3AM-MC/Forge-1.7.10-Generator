<#-- @formatter:off -->
<#--
  Forge 1.7.10 procedure class.

  The file is generated in one of two shapes:
  * a plain static utility class carrying a public execute(...) method;
  * a triggered class whose trigger template contributes the class header,
    @SubscribeEvent handler methods and the register() hook. In that case the
    body below is attached to the same class.
-->
package ${package}.procedures;

import java.util.*;
import net.minecraft.block.*;
import net.minecraft.block.material.Material;
import net.minecraft.command.*;
import net.minecraft.enchantment.*;
import net.minecraft.entity.*;
import net.minecraft.entity.ai.*;
import net.minecraft.entity.boss.*;
import net.minecraft.entity.item.*;
import net.minecraft.entity.monster.*;
import net.minecraft.entity.passive.*;
import net.minecraft.entity.player.*;
import net.minecraft.entity.projectile.*;
import net.minecraft.init.*;
import net.minecraft.inventory.*;
import net.minecraft.item.*;
import net.minecraft.nbt.*;
import net.minecraft.potion.*;
import net.minecraft.scoreboard.*;
import net.minecraft.server.*;
import net.minecraft.tileentity.*;
import net.minecraft.util.*;
import net.minecraft.world.*;
import net.minecraft.world.chunk.*;
import net.minecraft.world.storage.*;
import net.minecraftforge.common.*;
import net.minecraftforge.common.util.ForgeDirection;
import net.minecraftforge.event.*;
import net.minecraftforge.event.brewing.*;
import net.minecraftforge.event.entity.*;
import net.minecraftforge.event.entity.item.*;
import net.minecraftforge.event.entity.living.*;
import net.minecraftforge.event.entity.player.*;
import net.minecraftforge.event.terraingen.*;
import net.minecraftforge.event.world.*;
import net.minecraftforge.oredict.*;
import cpw.mods.fml.common.*;
import cpw.mods.fml.common.eventhandler.*;
import cpw.mods.fml.common.gameevent.*;
import cpw.mods.fml.common.registry.*;
import cpw.mods.fml.relauncher.*;
import ${package}.util.MCBlockState;

<#assign nullableDependencies = []/>
<#if !(data.skipDependencyNullCheck!false)>
    <#list dependencies as dependency>
        <#if dependency.getRawType() != "number"
            && dependency.getRawType() != "world"
            && dependency.getRawType() != "itemstack"
            && dependency.getRawType() != "blockstate"
            && dependency.getRawType() != "actionresulttype"
            && dependency.getRawType() != "logic"
            && dependency.getRawType() != "cmdcontext">
            <#assign nullableDependencies += [dependency.getName()]/>
        </#if>
    </#list>
</#if>

<#assign methodSignature><#list dependencies as dependency>${dependency.getType(generator.getWorkspace())} ${dependency.getName()}<#sep>, </#sep></#list></#assign>
<#assign methodArgs><#list dependencies as dependency>${dependency.getName()}<#sep>, </#sep></#list></#assign>
<#assign methodSignatureNoWorld><#list dependencies as dependency><#if dependency.getName() != "world">, ${dependency.getType(generator.getWorkspace())} ${dependency.getName()}</#if></#list></#assign>
<#assign methodArgsNoWorld><#list dependencies as dependency><#if dependency.getName() != "world">, ${dependency.getName()}</#if></#list></#assign>

<@javacompress>
<#if trigger_code?has_content>
${trigger_code}
    public static <#if return_type??>${return_type.getJavaType(generator.getWorkspace())}<#else>void</#if> execute(${methodSignature}) {
        <#if return_type??>return </#if>execute(null<#if dependencies?has_content>, </#if>${methodArgs});
    }
<#else>
public class ${name}Procedure {
</#if>
    <#if trigger_code?has_content>private <#else>public </#if>static <#if return_type??>${return_type.getJavaType(generator.getWorkspace())}<#else>void</#if> execute(<#if trigger_code?has_content>Event event<#if dependencies?has_content>, </#if></#if>${methodSignature}) {
        <#if nullableDependencies?has_content>
        if (<#list nullableDependencies as dependency>${dependency} == null <#sep>|| </#sep></#list>) {
            <#if return_type??>return ${return_type.getDefaultValue(generator.getWorkspace())};</#if>
            <#if !return_type??>return;</#if>
        }
        </#if>

        <#list localvariables as var>
        <@var.getType().getScopeDefinition(generator.getWorkspace(), "LOCAL")['init']?interpret/>
        </#list>

        ${procedurecode?replace("@procedureSignatureNoWorld@", methodSignatureNoWorld)?replace("@procedureArgsNoWorld@", methodArgsNoWorld)}

        ${additional_code?replace("@procedureSignatureNoWorld@", methodSignatureNoWorld)?replace("@procedureArgsNoWorld@", methodArgsNoWorld)}

        ${extra_templates_code}
    }

    <#if !trigger_code?has_content>
    public static void register() {
    }

    </#if>
}
</@javacompress>
<#-- @formatter:on -->
