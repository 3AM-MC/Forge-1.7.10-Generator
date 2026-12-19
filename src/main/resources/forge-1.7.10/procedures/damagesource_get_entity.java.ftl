/*@Entity*/((new Object() {
    public Entity get(DamageSource source) {
        return source == null ? null : source.getEntity();
    }
}).get(${input$damagesource}))