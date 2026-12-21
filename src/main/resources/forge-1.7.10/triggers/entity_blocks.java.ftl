<#include "procedures.java.ftl">
<#--
  Forge 1.7.10 has no ShieldBlockEvent. A shield is an item whose use action is
  EnumAction.block, so the closest equivalent is a LivingAttackEvent against a
  blocking player that is not bypassed by an unblockable damage source.
-->
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @cpw.mods.fml.common.eventhandler.SubscribeEvent
    public void onEntityBlocks(net.minecraftforge.event.entity.living.LivingAttackEvent event) {
        if (event.entityLiving == null || event.entityLiving.worldObj == null || event.entityLiving.worldObj.isRemote) {
            return;
        }
        if (!(event.entityLiving instanceof net.minecraft.entity.player.EntityPlayer)) {
            return;
        }
        net.minecraft.entity.player.EntityPlayer _player = (net.minecraft.entity.player.EntityPlayer) event.entityLiving;
        if (!_player.isBlocking() || event.source == null || event.source.isUnblockable() || event.ammount <= 0.0F) {
            return;
        }
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "entity": "event.entityLiving",
            "sourceentity": "(event.source.getEntity() != null ? event.source.getEntity() : event.source.getSourceOfDamage())",
            "immediatesourceentity": "event.source.getSourceOfDamage()",
            "damagesource": "event.source",
            "world": "event.entityLiving.worldObj",
            "x": "event.entityLiving.posX", "y": "event.entityLiving.posY", "z": "event.entityLiving.posZ",
            "amount": "event.ammount",
            "originalblockedamount": "event.ammount",
            "blockedamount": "event.ammount"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }
