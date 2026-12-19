<#-- Temporarily switches the world context to the selected dimension while running the action, then restores it. -->
<#assign _dims = {"Surface": 0, "Overworld": 0, "Nether": -1, "End": 1}>
<#assign _dim = ((_dims[field$dimension])!0)>
{
    MinecraftServer _server = MinecraftServer.getServer();
    if (_server != null) {
        World _worldorig = world;
        try {
            WorldServer _worldnew = _server.worldServerForDimension(${_dim?c});
            if (_worldnew != null) {
                world = _worldnew;
                ${statement$worldstatements}
            }
        } finally {
            world = _worldorig;
        }
    }
}
