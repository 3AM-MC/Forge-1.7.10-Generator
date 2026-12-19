<#--
  True when the given entity is a player who currently has the selected GUI open.
  Forge 1.7.10 does not track an open GUI id per player, so the runtime class
  name of the player's open container is compared with the container generated
  for the GUI (client.gui.<Name>Gui$ContainerMod). This works on both sides: the
  server assigns that container in the IGuiHandler, and the client window
  assigns its own container instance to the player when the screen is shown.
  Only the container class name is compared, so no client-only class is loaded
  here and dedicated servers stay safe.
-->
((new Object() {
    public boolean get(Entity entity, String containerClassName) {
        if (!(entity instanceof EntityPlayer)) return false;
        Container _open = ((EntityPlayer) entity).openContainer;
        return _open != null && containerClassName.equals(_open.getClass().getName());
    }
}).get(${input$entity}, "${package}.client.gui.${field$guiname}Gui$ContainerMod"))
