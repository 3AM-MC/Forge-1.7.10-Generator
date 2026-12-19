<#include "proc_data_cmds.ftl">
{
    java.util.List<Entity> _cmdEntities = <@cmdEntities field$param/>;
    for (Entity entityiterator : _cmdEntities) {
        ${statement$foreach}
    }
}