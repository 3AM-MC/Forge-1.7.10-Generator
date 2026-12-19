<#--
  Shared helpers for the entity procedure templates of the Forge 1.7.10 generator.
  procEntAAttr: keeps only attribute mapping values that exist on 1.7.10 entities.
  procEntAAch:  extracts the AchievementList field name from a mapped statId literal.
  procEntARay:  builds the 1.7.10 block ray trace expression (start/end vectors + flags).
-->
<#function procEntAAttr attr>
	<#if attr?starts_with("net.minecraft.entity.SharedMonsterAttributes.")>
		<#return attr>
	<#else>
		<#return "">
	</#if>
</#function>
<#function procEntAAch ach>
	<#if ach?starts_with("\"achievement.")>
		<#return ach?replace("\"", "")?replace("achievement.", "")>
	<#else>
		<#return "">
	</#if>
</#function>
<#function procEntARay e dist fluid block>
	<#assign _liquid = (fluid != "NONE")?c>
	<#assign _ignore = (block == "COLLIDER" || block == "FALLDAMAGE_RESETTING")?c>
	<#assign _last = (!(block == "COLLIDER" || block == "FALLDAMAGE_RESETTING"))?c>
	<#assign _start = "Vec3.createVectorHelper(" + e + ".posX, " + e + ".posY + " + e + ".getEyeHeight(), " + e + ".posZ)">
	<#assign _end = "Vec3.createVectorHelper(" + e + ".posX + " + e + ".getLook(1.0F).x * (" + dist + "), " + e + ".posY + " + e + ".getEyeHeight() + " + e + ".getLook(1.0F).y * (" + dist + "), " + e + ".posZ + " + e + ".getLook(1.0F).z * (" + dist + "))">
	<#return "(" + e + ").worldObj.rayTraceBlocks(" + _start + ", " + _end + ", " + _liquid + ", " + _ignore + ", " + _last + ")">
</#function>
