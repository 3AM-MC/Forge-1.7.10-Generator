<#if data.tameable>
<#include "/aiconditions.java.ftl">
this.tasks.addTask(${cbi+1}, new EntityAIFollowOwner(this, ${field$speed}, (float) ${field$min_distance}, (float) ${field$max_distance})<@conditionCode field$condition/>);
</#if>
