<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
    }

    public static void serverStarting(cpw.mods.fml.common.event.FMLServerStartingEvent event) {
        <#assign dependenciesCode><@procedureDependenciesCode dependencies, {}/></#assign>
        <#if dependenciesCode?trim?has_content>execute(${dependenciesCode});<#else>execute();</#if>
    }

