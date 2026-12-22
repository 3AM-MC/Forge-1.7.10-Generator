<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom entity attributes.

  Every attribute element becomes a RangedAttribute. Forge 1.7.10 only has the
  4-argument constructor RangedAttribute(String unlocalizedName, double
  defaultValue, double minimumValue, double maximumValue) - there is no parent
  attribute parameter and no ServerEntityAttributeProvider.

  ${JavaModName}Entities.init() calls init() from preInit. init() subscribes
  this class' listener instance to the Forge event bus (the 1.7.10 EventBus
  only accepts listener instances, not Class objects). onEntityConstructing
  attaches the attribute to the matching living entities before any entity
  reads its attributes.
-->
<#include "/proc_world_entities.ftl">
package ${package}.init;

import java.util.UUID;

import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.ai.attributes.IAttribute;
import net.minecraft.entity.ai.attributes.RangedAttribute;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.event.entity.EntityEvent;

public class ${JavaModName}Attributes {

    <#list (types.attributes![]) as attribute>
    public static final IAttribute ${attribute.getModElement().getRegistryNameUpper()} = new RangedAttribute("${modid}.${attribute.getModElement().getRegistryName()}", ${attribute.defaultValue?c}D, ${attribute.minValue?c}D, ${attribute.maxValue?c}D);
    </#list>

    public static void init() {
        MinecraftForge.EVENT_BUS.register(new ${JavaModName}Attributes());
    }

    @SubscribeEvent
    public void onEntityConstructing(EntityEvent.EntityConstructing event) {
        Entity entity = event.entity;
        if (!(entity instanceof EntityLivingBase)) {
            return;
        }
        EntityLivingBase living = (EntityLivingBase) entity;

        <#list (types.attributes![]) as attribute>
        <#assign attributeConst = attribute.getModElement().getRegistryNameUpper()>
        if (living.getAttributeMap().getAttributeInstance(${attributeConst}) == null) {
            boolean applies = false;
            <#if attribute.addToAllEntities>
            applies = true;
            </#if>
            <#if attribute.addToPlayers>
            if (living instanceof EntityPlayer) {
                applies = true;
            }
            </#if>
            <#list (attribute.entities![]) as entityEntry>
            <#assign entityRaw = (entityEntry.getUnmappedValue())!"">
            <#if entityRaw?starts_with("CUSTOM:")>
            <#assign entityClass = package + ".entity." + entityRaw?remove_beginning("CUSTOM:") + "Entity">
            <#elseif entityRaw?starts_with("EXTERNAL:")>
            <#assign entityClass = entityRaw?remove_beginning("EXTERNAL:")>
            <#elseif entityRaw?contains(".")>
            <#-- Already fully qualified; do not send it through the mapping default. -->
            <#assign entityClass = entityRaw>
            <#else>
            <#assign entityClass = procWorldEntityClass((generator.map(entityRaw, "entities"))!"")>
            </#if>
            <#if entityClass?has_content>
            if (living instanceof ${entityClass}) {
                applies = true;
            }
            </#if>
            </#list>
            if (applies) {
                living.getAttributeMap().registerAttribute(${attributeConst});
            }
        }
        </#list>
    }

}
<#-- @formatter:on -->
