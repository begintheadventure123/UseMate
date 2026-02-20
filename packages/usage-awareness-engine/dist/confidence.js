const ORDER = ["low", "medium", "high"];
export function lowerConfidence(confidence) {
    const index = ORDER.indexOf(confidence);
    if (index <= 0) {
        return "low";
    }
    return ORDER[index - 1];
}
export function minConfidence(confidences) {
    return confidences.reduce((current, next) => {
        return ORDER.indexOf(next) < ORDER.indexOf(current) ? next : current;
    }, "high");
}
// Combining multiple uncertain inputs should lower confidence.
export function combineConfidence(confidences) {
    const base = minConfidence(confidences);
    if (confidences.length <= 1) {
        return base;
    }
    return lowerConfidence(base);
}
