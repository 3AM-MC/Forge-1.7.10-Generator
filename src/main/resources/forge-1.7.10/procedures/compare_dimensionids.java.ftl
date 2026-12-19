((new Object() {
    public boolean isEqual(Object a, Object b) {
        if (a == null || b == null) return a == b;
        if (a instanceof Number && b instanceof Number) return ((Number) a).intValue() == ((Number) b).intValue();
        return a.equals(b);
    }
}).isEqual(${input$a}, ${input$b}))