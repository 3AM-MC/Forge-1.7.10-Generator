((new Object() {
    public boolean check(DamageSource source) {
        return source != null && source.isDifficultyScaled();
    }
}).check(${input$damagesource}))