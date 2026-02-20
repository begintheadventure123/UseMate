export function normalizeAssumptions(assumptions, source = "catalog") {
    if (assumptions.length === 0) {
        return [];
    }
    if (typeof assumptions[0] === "string") {
        return assumptions.map((description, index) => ({
            id: `legacy-${source}-${index + 1}`,
            type: source,
            description,
        }));
    }
    return assumptions;
}
export function addAssumption(assumptions, assumption) {
    return [...assumptions, assumption];
}
export function assumptionDescriptions(assumptions) {
    return assumptions.map((assumption) => assumption.description);
}
