/*@Entity*/((new Object() {
    public Entity get(DamageSource source) {
        return source == null ? null : source.getSourceOfDamage();
    }
}).get(${input$damagesource}))