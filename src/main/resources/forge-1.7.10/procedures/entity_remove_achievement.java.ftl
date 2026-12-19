<#-- Revokes a Forge 1.7.10 achievement from a server player and syncs the statistics packet. -->
<#assign _statId = generator.map(field$achievement, "achievements")>
<#if _statId?has_content && _statId?starts_with("\"achievement.")>
if (${input$entity} instanceof EntityPlayerMP) {
	EntityPlayerMP _achPlayer = (EntityPlayerMP) ${input$entity};
	net.minecraft.stats.StatBase _achStat = net.minecraft.stats.StatList.func_151177_a(${_statId});
	if (_achStat instanceof net.minecraft.stats.Achievement) {
		net.minecraft.stats.StatisticsFile _achStats = _achPlayer.func_147099_x();
		_achStats.func_150873_a(_achPlayer, _achStat, 0);
		cpw.mods.fml.common.ObfuscationReflectionHelper.setPrivateValue(net.minecraft.stats.StatisticsFile.class, _achStats, Boolean.TRUE, "field_150886_g");
		_achStats.func_150876_a(_achPlayer);
	}
}
<#else>
/* The selected achievement has no Forge 1.7.10 counterpart; nothing was removed. */
</#if>
