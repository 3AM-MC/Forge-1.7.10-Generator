((new Object() {
    public boolean check(DamageSource source) {
        if (source == null) return false;
        if (source instanceof net.minecraft.util.EntityDamageSourceIndirect) return true;
        return source.getSourceOfDamage() != source.getEntity();
    }
}).check(${input$damagesource}))