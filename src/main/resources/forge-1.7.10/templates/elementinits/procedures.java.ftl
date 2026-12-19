<#-- @formatter:off -->
<#--
  Registration entry point for generated procedures. Triggered procedures
  subscribe their handlers here; plain procedures simply have a no-op hook.
-->
package ${package}.init;

public class ${JavaModName}Procedures {

    public static void register() {
<#list types.procedures as procedure>
        ${package}.procedures.${procedure.getModElement().getName()}Procedure.register();
</#list>
    }
}
<#-- @formatter:on -->
