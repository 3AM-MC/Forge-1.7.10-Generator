<#-- @formatter:off -->
<#--
  Forge 1.7.10 static achievements.

  Every achievement element becomes a net.minecraft.stats.Achievement. The
  constructor registers the display bounds and registerStat() adds the
  achievement to StatList and to the vanilla "Minecraft" achievement page, so
  it shows up in the achievements GUI and can be granted with
  /achievement give <player> achievement.<modid>.<registryname>.

  Elements are ordered so that custom parents are constructed first. Parent
  references that cannot be resolved (vanilla achievements, unknown names,
  cycles) become root achievements.
-->
<#include "/mcitems.ftl">
<#assign ordered = []>
<#assign resolvedKeys = []>
<#assign pending = types.achievements![]>
<#if (pending?size > 0)>
<#list 1..(pending?size + 1) as pass>
	<#if (pending?size > 0)>
		<#assign still = []>
		<#list pending as a>
			<#assign parentKey = "">
			<#if a.parent??><#assign parentKey = a.parent.getUnmappedValue()></#if>
			<#if parentKey == "" || resolvedKeys?seq_contains(parentKey)>
				<#assign ordered = ordered + [a]>
				<#assign resolvedKeys = resolvedKeys + [a.getModElement().getName(), a.getModElement().getRegistryName(), modid + ":" + a.getModElement().getRegistryName()]>
			<#else>
				<#assign still = still + [a]>
			</#if>
		</#list>
		<#assign pending = still>
	</#if>
</#list>
<#if (pending?size > 0)>
	<#-- unresolved or cyclic parent references: keep the remaining achievements as roots -->
	<#assign ordered = ordered + pending>
</#if>
</#if>
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import java.util.HashMap;
import java.util.Map;

import net.minecraft.init.Blocks;
import net.minecraft.init.Items;
import net.minecraft.item.ItemStack;
import net.minecraft.stats.Achievement;

public class ${JavaModName}Achievements {

	private static final Map<String, Achievement> BY_KEY = new HashMap<String, Achievement>();

<#list ordered as a>
	<#assign regName = a.getModElement().getRegistryName()>
	<#assign elemName = a.getModElement().getName()>
	<#assign parentKey = "">
	<#if a.parent??><#assign parentKey = a.parent.getUnmappedValue()></#if>
	<#if !(a.achievementIcon??) || a.achievementIcon.isEmpty()>
	<#assign iconCode = "new ItemStack(Items.book)">
	<#else>
	<#assign iconCode = mappedMCItemToItemStackCode(a.achievementIcon)>
	</#if>
	public static final Achievement ${a.getModElement().getRegistryNameUpper()} = register(
			"achievement.${modid}.${regName}",
			"${modid}.${regName}",
			2 + ${(a?index * 2)?c},
			2 + ${((a?index % 2) * 2)?c},
			${iconCode},
			<#if parentKey != "">lookup("${parentKey?j_string}")<#else>null</#if>,
			${((a.achievementType!"task") == "challenge")?c},
			"${elemName?j_string}",
			"${regName?j_string}");

</#list>
	private ${JavaModName}Achievements() {
	}

	/**
	 * Loads (initializes) this class so that all achievements are constructed
	 * and registered. Called from mod pre-init.
	 */
	public static void load() {
	}

	private static Achievement register(String statId, String threadName, int column, int row, ItemStack icon, Achievement parent, boolean special, String elementName, String registryName) {
		Achievement achievement = new Achievement(statId, threadName, column, row, icon, parent);
		if (special) {
			achievement.setSpecial();
		}
		if (parent == null) {
			achievement.initIndependentStat();
		}
		achievement.registerStat();
		BY_KEY.put(elementName, achievement);
		BY_KEY.put(registryName, achievement);
		BY_KEY.put("${modid}:" + registryName, achievement);
		return achievement;
	}

	private static Achievement lookup(String key) {
		return BY_KEY.get(key);
	}
}
<#-- @formatter:on -->
