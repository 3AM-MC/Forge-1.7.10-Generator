<#if field$paramid?is_number><#assign _pid = field$paramid?c><#else><#assign _pid = field$paramid?string></#if>
(cmdparams.containsKey("${_pid}") ? cmdparams.get("${_pid}").toString() : "")
