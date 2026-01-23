import { UsageModel } from "./types";

export const USAGE_CATALOG: UsageModel[] = [
  {
    category: "face_cleanser",
    unit: "item",
    typicalUsage: {
      frequencyPerDay: { min: 1, median: 2, max: 2 },
      durationDays: { min: 60, median: 90, max: 120 }
    },
    confidence: "medium",
    assumptions: [
      "Typical use is once or twice per day",
      "Pea-sized amount per use",
      "Bottle size around 150-200ml"
    ]
  }
];
