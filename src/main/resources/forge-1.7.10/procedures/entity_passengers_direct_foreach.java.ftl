<#--
  Runs the action once for the entity that is directly riding the given entity
  (the 1.7.10 counterpart of getPassengers(), which only returns immediate
  riders). Forge 1.7.10 has a single passenger slot, so the immediate rider is
  the one stored in riddenByEntity. The rider is copied to the loop variable
  before the body runs, so the body can safely dismount it.
-->
{
    final Entity _passengerHolder = ${input$entity};
    if (_passengerHolder != null && _passengerHolder.riddenByEntity != null) {
        Entity entityiterator = _passengerHolder.riddenByEntity;
        ${statement$foreach}
    }
}
