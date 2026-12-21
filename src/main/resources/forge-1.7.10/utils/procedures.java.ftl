<#--
  Helpers for calling generated procedures from other procedures and triggers.
-->
<#macro procedureDependenciesCode requiredDependencies dependencies={}>
<@javacompress>
    <#local deps_filtered = [] />
    <#list requiredDependencies as dependency>
        <#list dependencies as name, value>
            <#if dependency.getName() == name>
                <#local deps_filtered += [value] />
            </#if>
        </#list>
    </#list>
    <#list deps_filtered as value>${value}<#if value?has_next>,</#if></#list>
</@javacompress>
</#macro>

<#macro procedureCode object dependencies={} semicolon=true>
    ${object.getName()}Procedure.execute(<@procedureDependenciesCode object.getDependencies(generator.getWorkspace()) dependencies/>)<#if semicolon>;</#if>
</#macro>

<#macro procedureCodeWithOptResult object type defaultResult dependencies={}>
    <#if hasReturnValueOf(object, type)>
        return <@procedureCode object dependencies/>;
    <#else>
        <@procedureCode object dependencies/>
        return ${defaultResult};
    </#if>
</#macro>

<#macro procedureToRetvalCode name dependencies customVals={}>
    <#local depsBuilder = []>
    <#list dependencies as dependency>
        <#if !customVals[dependency.getName()]?has_content>
            <#local depsBuilder += [dependency.getName()]>
        <#else>
            <#local depsBuilder += [customVals[dependency.getName()]]>
        </#if>
    </#list>
    ${(name)}Procedure.execute(<#list depsBuilder as dep>${dep}<#if dep?has_next>,</#if></#list>)
</#macro>

<#macro procedureToCode name dependencies customVals={}>
    <@procedureToRetvalCode name=name dependencies=dependencies customVals=customVals/>;
</#macro>

<#macro procedureOBJToCode object="" customVals={}>
    <#if hasProcedure(object)>
        <@procedureToCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />
    </#if>
</#macro>

<#macro procedureOBJToConditionCode object="" defaultValue=true invertCondition=false customVals={}>
    <#if hasProcedure(object)>
        <#if invertCondition>!</#if>(<@procedureToRetvalCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />)
    <#else>
        ${defaultValue?c}
    </#if>
</#macro>

<#macro procedureOBJToNumberCode object="" customVals={}>
    <#if hasProcedure(object)>
        (<@procedureToRetvalCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />)
    <#else>
        0
    </#if>
</#macro>

<#macro procedureOBJToStringCode object="" customVals={}>
    <#if hasProcedure(object)>
        <@procedureToRetvalCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />
    <#else>
        ""
    </#if>
</#macro>

<#macro procedureOBJToItemstackCode object="" addMarker=true customVals={}>
    <#if addMarker>/*@ItemStack*/</#if>
    <#if hasProcedure(object)>
        <@procedureToRetvalCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />
    <#else>
        null
    </#if>
</#macro>

<#macro procedureOBJToInteractionResultCode object="" customVals={}>
    <#if hasProcedure(object)>
        <@procedureToRetvalCode name=object.getName() dependencies=object.getDependencies(generator.getWorkspace()) customVals=customVals />
    <#else>
        null
    </#if>
</#macro>

<#function hasProcedure object="">
    <#return object?has_content && w.hasProcedure(object)>
</#function>

<#function hasReturnValueOf object="" type="">
    <#return hasProcedure(object) && (object.getReturnValueType(generator.getWorkspace()) == type)>
</#function>
