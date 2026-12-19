<#-- @formatter:off -->
<#--
  Forge 1.7.10 custom code element registration.

  Every code element is a class in the mod root package (generated from
  code.java.ftl, then edited by the user). load() creates one instance per
  code element and registers it on both event buses so that @SubscribeEvent
  instance methods in the user's class are invoked. Called from mod pre-init.
-->
/*
 *	MCreator note: This file will be REGENERATED on each build.
 */
package ${package}.init;

import cpw.mods.fml.common.FMLCommonHandler;
import net.minecraftforge.common.MinecraftForge;

public class ${JavaModName}CustomCode {

	private ${JavaModName}CustomCode() {
	}

	public static void load() {
		<#list (types.codes![]) as code>
		{
			${package}.${code.getModElement().getName()} instance = new ${package}.${code.getModElement().getName()}();
			MinecraftForge.EVENT_BUS.register(instance);
			FMLCommonHandler.instance().bus().register(instance);
		}
		</#list>
	}
}
<#-- @formatter:on -->
