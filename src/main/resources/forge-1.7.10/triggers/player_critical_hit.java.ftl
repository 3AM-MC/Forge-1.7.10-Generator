<#include "procedures.java.ftl">
<#--
  Forge 1.7.10 has no CriticalHitEvent. The attack event is the closest native hook: the vanilla
  critical conditions are evaluated with the same fields the 1.7.10 attack code uses, and the
  vanilla modifier (1.5x when falling, 1.0x otherwise) is exposed to the procedure.
-->
public class ${name}Procedure {
    public static void register() {
        ${name}Procedure handler = new ${name}Procedure();
        MinecraftForge.EVENT_BUS.register(handler);
        FMLCommonHandler.instance().bus().register(handler);
    }

    @SubscribeEvent
    public void onPlayerCriticalHit(AttackEntityEvent event) {
        if (event.entityPlayer == null || event.target == null) {
            return;
        }
        EntityPlayer _player = event.entityPlayer;
        boolean _vanillaCritical = _player.fallDistance > 0.0F && !_player.onGround && !_player.isOnLadder() && !_player.isInWater() && !_player.isPotionActive(Potion.blindness) && _player.ridingEntity == null && event.target instanceof EntityLivingBase;
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {
            "x": "_player.posX",
            "y": "_player.posY",
            "z": "_player.posZ",
            "world": "_player.worldObj",
            "entity": "event.target",
            "sourceentity": "_player",
            "damagemodifier": "(_vanillaCritical ? 1.5F : 1.0F)",
            "isvanillacritical": "_vanillaCritical"
        }/></#assign>
        execute(event<#if dependenciesCode?has_content>, ${dependenciesCode}</#if>);
    }
