<#include "/aiconditions.java.ftl">
this.tasks.addTask(${cbi+1}, new EntityAIAttackOnCollide(this, ${field$speed}, ${field$longmemory?lower_case})<@conditionCode field$condition/>);
