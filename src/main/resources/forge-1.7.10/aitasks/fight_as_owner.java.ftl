<#if data.tameable>
<#include "/aiconditions.java.ftl">
this.targetTasks.addTask(${cbi+1}, new EntityAIOwnerHurtTarget(this)<@conditionCode field$condition/>);
</#if>
