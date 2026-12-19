<#-- Runs the action for every player currently in the world. -->
{
    for (Object _o : new java.util.ArrayList(world.playerEntities)) {
        Entity entityiterator = (Entity) _o;
        ${statement$foreach}
    }
}
