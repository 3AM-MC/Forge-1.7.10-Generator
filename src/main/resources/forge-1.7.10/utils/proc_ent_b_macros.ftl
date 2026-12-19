<#--
  Shared helpers for the entity, projectile, team and sound procedure templates
  of the Forge 1.7.10 generator.

  procEntBProjectileClass: resolves a projectile data-list value to a Forge 1.7.10
  entity class. The mapping may already deliver a fully qualified class name; when
  the mapping is missing or unknown the raw data-list id is matched against the
  native projectile table, and otherwise the supplied fallback class is used.
-->
<#function procEntBProjectileClass mapped raw fallback>
	<#if mapped?starts_with("net.minecraft.")>
		<#return mapped>
	</#if>
	<#local key = raw?trim?lower_case>
	<#if key == "snowball" || key == "llamaspit">
		<#return "net.minecraft.entity.projectile.EntitySnowball">
	<#elseif key == "egg">
		<#return "net.minecraft.entity.projectile.EntityEgg">
	<#elseif key == "experiencebottle" || key == "expbottle" || key == "xp_bottle">
		<#return "net.minecraft.entity.item.EntityExpBottle">
	<#elseif key == "enderpearl">
		<#return "net.minecraft.entity.item.EntityEnderPearl">
	<#elseif key == "arrow" || key == "spectralarrow" || key == "spectral_arrow">
		<#return "net.minecraft.entity.projectile.EntityArrow">
	<#elseif key == "smallfireball" || key == "small_fireball">
		<#return "net.minecraft.entity.projectile.EntitySmallFireball">
	<#elseif key == "largefireball" || key == "large_fireball" || key == "dragonfireball" || key == "dragon_fireball">
		<#return "net.minecraft.entity.projectile.EntityLargeFireball">
	<#elseif key == "witherskull" || key == "wither_skull">
		<#return "net.minecraft.entity.projectile.EntityWitherSkull">
	<#else>
		<#return fallback>
	</#if>
</#function>
