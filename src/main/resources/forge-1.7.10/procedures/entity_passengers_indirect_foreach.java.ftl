<#--
  Runs the action once for every entity riding the given entity, directly or
  through other riders (the 1.7.10 counterpart of getRecursivePassengers() /
  getIndirectPassengers(), which include the immediate rider as well). Forge
  1.7.10 has a single passenger slot per vehicle, so stacked riders form a
  chain. The riders are collected into a snapshot before the loop body runs:
  first by walking the riddenByEntity chain from the root (works even without a
  world), then by scanning the loaded entities and players of the world for
  entities whose ridingEntity chain leads back to the root. Both walks are
  limited to 20 steps as a safety guard against broken or cyclic links.
-->
{
    final Entity _passengerRoot = ${input$entity};
    if (_passengerRoot != null) {
        java.util.List _passengerList = new java.util.ArrayList();
        Entity _passengerNext = _passengerRoot.riddenByEntity;
        for (int _passengerDepth = 0; _passengerNext != null && _passengerNext != _passengerRoot && _passengerDepth < 20; _passengerDepth++) {
            if (!_passengerList.contains(_passengerNext)) {
                _passengerList.add(_passengerNext);
            }
            _passengerNext = _passengerNext.riddenByEntity;
        }
        World _passengerWorld = world != null ? world : _passengerRoot.worldObj;
        if (_passengerWorld != null) {
            java.util.List _passengerCandidates = new java.util.ArrayList();
            if (_passengerWorld.loadedEntityList != null) {
                _passengerCandidates.addAll(_passengerWorld.loadedEntityList);
            }
            if (_passengerWorld.playerEntities != null) {
                _passengerCandidates.addAll(_passengerWorld.playerEntities);
            }
            for (Object _passengerCandidateObj : _passengerCandidates) {
                if (!(_passengerCandidateObj instanceof Entity)) {
                    continue;
                }
                Entity _passengerCandidate = (Entity) _passengerCandidateObj;
                if (_passengerCandidate == _passengerRoot || _passengerList.contains(_passengerCandidate)) {
                    continue;
                }
                Entity _passengerChain = _passengerCandidate.ridingEntity;
                for (int _passengerDepth = 0; _passengerChain != null && _passengerDepth < 20; _passengerDepth++) {
                    if (_passengerChain == _passengerRoot) {
                        _passengerList.add(_passengerCandidate);
                        break;
                    }
                    _passengerChain = _passengerChain.ridingEntity;
                }
            }
        }
        for (Object _passengerObj : _passengerList) {
            Entity entityiterator = (Entity) _passengerObj;
            ${statement$foreach}
        }
    }
}
