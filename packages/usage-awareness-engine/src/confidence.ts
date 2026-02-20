import type { Confidence } from "./models/types";

const ORDER: Confidence[] = ["low", "medium", "high"];

export function lowerConfidence(confidence: Confidence): Confidence {
  const index = ORDER.indexOf(confidence);
  if (index <= 0) {
    return "low";
  }
  return ORDER[index - 1];
}

export function minConfidence(confidences: Confidence[]): Confidence {
  return confidences.reduce((current, next) => {
    return ORDER.indexOf(next) < ORDER.indexOf(current) ? next : current;
  }, "high" as Confidence);
}

// Combining multiple uncertain inputs should lower confidence.
export function combineConfidence(confidences: Confidence[]): Confidence {
  const base = minConfidence(confidences);
  if (confidences.length <= 1) {
    return base;
  }
  return lowerConfidence(base);
}
