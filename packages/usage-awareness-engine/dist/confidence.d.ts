import type { Confidence } from "./models/types";
export declare function lowerConfidence(confidence: Confidence): Confidence;
export declare function minConfidence(confidences: Confidence[]): Confidence;
export declare function combineConfidence(confidences: Confidence[]): Confidence;
