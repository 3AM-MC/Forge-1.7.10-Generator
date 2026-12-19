<#--
  Makes the source entity ride the target entity (Forge 1.7.10 mountEntity).
  Forge 1.7.10 has a single passenger slot per vehicle, so a different existing
  passenger of the target is dismounted first to keep the riddenByEntity and
  ridingEntity links consistent. Mounting is skipped for null entities, when the
  rider already rides the target, and when the target is the rider itself or is
  (directly or indirectly) riding the rider, which would create a cycle.
-->
{
    final Entity _rideRider = ${input$sourceentity};
    final Entity _rideVehicle = ${input$entity};
    if (_rideRider != null && _rideVehicle != null && _rideRider != _rideVehicle && _rideRider.ridingEntity != _rideVehicle) {
        boolean _rideAllowed = true;
        Entity _rideCheck = _rideVehicle.ridingEntity;
        for (int _rideDepth = 0; _rideCheck != null && _rideDepth < 20; _rideDepth++) {
            if (_rideCheck == _rideRider) {
                _rideAllowed = false;
                break;
            }
            _rideCheck = _rideCheck.ridingEntity;
        }
        if (_rideAllowed) {
            Entity _rideOldPassenger = _rideVehicle.riddenByEntity;
            if (_rideOldPassenger != null && _rideOldPassenger != _rideRider) {
                _rideOldPassenger.mountEntity(null);
            }
            _rideRider.mountEntity(_rideVehicle);
        }
    }
}
