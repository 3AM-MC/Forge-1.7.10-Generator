((new Object() {
    public boolean check(DamageSource source) {
        if (source == null) return false;
        Entity _e = source.getEntity();
        return _e instanceof EntityPlayer && ((EntityPlayer) _e).capabilities.isCreativeMode;
    }
}).check(${input$damagesource}))