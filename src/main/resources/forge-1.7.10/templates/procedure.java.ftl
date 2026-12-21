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

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;
import java.util.UUID;
import net.minecraft.block.Block;
import net.minecraft.block.BlockLiquid;
import net.minecraft.block.IGrowable;
import net.minecraft.block.material.Material;
import net.minecraft.enchantment.Enchantment;
import net.minecraft.entity.Entity;
import net.minecraft.entity.EntityLiving;
import net.minecraft.entity.EntityLivingBase;
import net.minecraft.entity.boss.EntityDragon;
import net.minecraft.entity.boss.EntityWither;
import net.minecraft.entity.effect.EntityLightningBolt;
import net.minecraft.entity.item.EntityFallingBlock;
import net.minecraft.entity.item.EntityItem;
import net.minecraft.entity.item.EntityXPOrb;
import net.minecraft.entity.monster.EntityCreeper;
import net.minecraft.entity.monster.EntityGhast;
import net.minecraft.entity.monster.EntityMob;
import net.minecraft.entity.monster.EntitySlime;
import net.minecraft.entity.monster.EntityZombie;
import net.minecraft.entity.passive.EntityTameable;
import net.minecraft.entity.player.EntityPlayer;
import net.minecraft.entity.player.EntityPlayerMP;
import net.minecraft.entity.player.InventoryPlayer;
import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.Item;
import net.minecraft.item.ItemFood;
import net.minecraft.item.ItemStack;
import net.minecraft.nbt.NBTTagCompound;
import net.minecraft.potion.Potion;
import net.minecraft.potion.PotionEffect;
import net.minecraft.server.MinecraftServer;
import net.minecraft.tileentity.TileEntity;
import net.minecraft.util.ChatComponentText;
import net.minecraft.util.DamageSource;
import net.minecraft.util.EnumChatFormatting;
import net.minecraft.util.IChatComponent;
import net.minecraft.util.MathHelper;
import net.minecraft.util.StatCollector;
import net.minecraft.util.Vec3;
import net.minecraft.world.EnumDifficulty;
import net.minecraft.world.EnumSkyBlock;
import net.minecraft.world.World;
import net.minecraft.world.WorldServer;
import net.minecraft.world.WorldSettings;
import net.minecraftforge.common.MinecraftForge;
import net.minecraftforge.common.BiomeDictionary;
import net.minecraftforge.common.util.ForgeDirection;
import net.minecraftforge.event.CommandEvent;
import net.minecraftforge.event.ServerChatEvent;
import net.minecraftforge.event.entity.EntityJoinWorldEvent;
import net.minecraftforge.event.entity.EntityStruckByLightningEvent;
import net.minecraftforge.event.entity.item.ItemExpireEvent;
import net.minecraftforge.event.entity.living.LivingAttackEvent;
import net.minecraftforge.event.entity.living.LivingDeathEvent;
import net.minecraftforge.event.entity.living.LivingEvent;
import net.minecraftforge.event.entity.living.LivingFallEvent;
import net.minecraftforge.event.entity.living.LivingHealEvent;
import net.minecraftforge.event.entity.living.LivingHurtEvent;
import net.minecraftforge.event.entity.living.LivingSetAttackTargetEvent;
import net.minecraftforge.event.entity.player.AchievementEvent;
import net.minecraftforge.event.entity.player.AttackEntityEvent;
import net.minecraftforge.event.entity.player.BonemealEvent;
import net.minecraftforge.event.entity.player.EntityInteractEvent;
import net.minecraftforge.event.entity.player.EntityItemPickupEvent;
import net.minecraftforge.event.entity.player.FillBucketEvent;
import net.minecraftforge.event.entity.player.PlayerDestroyItemEvent;
import net.minecraftforge.event.entity.player.PlayerInteractEvent;
import net.minecraftforge.event.entity.player.PlayerPickupXpEvent;
import net.minecraftforge.event.entity.player.PlayerSleepInBedEvent;
import net.minecraftforge.event.entity.player.PlayerUseItemEvent;
import net.minecraftforge.event.entity.player.PlayerWakeUpEvent;
import net.minecraftforge.event.entity.player.UseHoeEvent;
import net.minecraftforge.event.world.BlockEvent;
import net.minecraftforge.event.world.ExplosionEvent;
import net.minecraftforge.event.world.WorldEvent;
import cpw.mods.fml.common.FMLCommonHandler;
import cpw.mods.fml.common.Loader;
import cpw.mods.fml.common.eventhandler.Event;
import cpw.mods.fml.common.eventhandler.SubscribeEvent;
import cpw.mods.fml.common.gameevent.TickEvent;
import ${package}.init.*;
<#assign hasConfiguration = false>
<#list generator.getWorkspace().getModElements() as modElement>
    <#if modElement.getType().getReadableName() == "Configuration">
        <#assign hasConfiguration = true>
    </#if>
</#list>
<#if hasConfiguration>
import ${package}.configuration.*;
</#if>
import ${package}.util.MCBlockState;
import static net.minecraftforge.common.util.ForgeDirection.*;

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
