<#--
  Stops the entity from riding its current vehicle. Forge 1.7.10 has no
  dismountRidingEntity/stopRiding method: mountEntity(null) is the vanilla way
  to dismount (it also lets EntityPlayer/EntityPlayerMP players run their
  dismount handling and sync). Nothing happens when the entity is null or is
  not riding anything.
-->
{
    final Entity _dismountEntity = ${input$entity};
    if (_dismountEntity != null && _dismountEntity.ridingEntity != null) {
        _dismountEntity.mountEntity(null);
    }
}
