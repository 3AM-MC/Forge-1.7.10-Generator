<#include "procedures.java.ftl">
public class ${name}Procedure {
    public static void register() {
    }

    public static void init(cpw.mods.fml.common.event.FMLInitializationEvent event) {
        if (FMLCommonHandler.instance().getSide().isClient()) {
            <#assign dependenciesCode><@procedureDependenciesCode dependencies, {}/></#assign>
            <#if dependenciesCode?trim?has_content>execute(${dependenciesCode});<#else>execute();</#if>
        }
    }

