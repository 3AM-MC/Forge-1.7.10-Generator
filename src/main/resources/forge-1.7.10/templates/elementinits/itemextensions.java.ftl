<#-- @formatter:off -->
<#--
  Forge 1.7.10 item extension registration (dispense behaviors).

  Fuel extensions are registered by <JavaModName>Fuels.init(); this class only
  registers the dispense behavior of extensions that enable one. Called from
  mod pre-init after items are registered.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

public class ${JavaModName}ItemExtensions {

	private ${JavaModName}ItemExtensions() {
	}

	public static void load() {
		<#list (types.itemextensions![]) as itemextension>
		<#if itemextension.hasDispenseBehavior>
		${package}.item.extension.${itemextension.getModElement().getName()}ItemExtension.init();
		</#if>
		</#list>
	}
}
<#-- @formatter:on -->
