<#if data.breedable || data.tameable>
<#include "/aiconditions.java.ftl">
this.tasks.addTask(${cbi+1}, new EntityAIMate(this, ${field$speed})<@conditionCode field$condition/>);
</#if>
