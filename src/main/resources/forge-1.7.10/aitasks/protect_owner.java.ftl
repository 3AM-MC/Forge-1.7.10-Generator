<#if data.tameable>
<#include "/aiconditions.java.ftl">
this.targetTasks.addTask(${cbi+1}, new EntityAIOwnerHurtByTarget(this)<@conditionCode field$condition/>);
</#if>
