<#include "/procedures.java.ftl">
<#-- @formatter:off -->
<#--
  Adds optional start/continue conditions to a 1.7.10 EntityAIBase task.
  The condition string is the standard MCreator "start,continue" pair.
  Forge 1.7.10 only knows shouldExecute() and continueExecuting(); the
  1.8+ shouldContinueExecuting() hook does not exist here.
-->
<#macro conditionCode conditionfield="" includeBrackets=true>
    <#if conditionfield?has_content>
        <#assign conditions = generator.procedureNamesToObjects(conditionfield)>
        <#if hasProcedure(conditions[0]) || hasProcedure(conditions[1])>
            <#if includeBrackets>{</#if>
                <#if hasProcedure(conditions[0])>
                @Override public boolean shouldExecute() {
                    double x = ${name}Entity.this.posX;
                    double y = ${name}Entity.this.posY;
                    double z = ${name}Entity.this.posZ;
                    Entity entity = ${name}Entity.this;
                    World world = ${name}Entity.this.worldObj;
                    return super.shouldExecute() && <@procedureOBJToConditionCode conditions[0]/>;
                }
                </#if>
                <#if hasProcedure(conditions[1])>
                @Override public boolean continueExecuting() {
                    double x = ${name}Entity.this.posX;
                    double y = ${name}Entity.this.posY;
                    double z = ${name}Entity.this.posZ;
                    Entity entity = ${name}Entity.this;
                    World world = ${name}Entity.this.worldObj;
                    return super.continueExecuting() && <@procedureOBJToConditionCode conditions[1]/>;
                }
                </#if>
            <#if includeBrackets>}</#if>
        </#if>
    </#if>
</#macro>
<#-- @formatter:on -->
