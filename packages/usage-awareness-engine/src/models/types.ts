// Domain contract types for the Usage Awareness Engine.
export type Range = {
  min: number;
  median: number;
  max: number;
};

export type Confidence = "low" | "medium" | "high";

export type Unit = "item" | "ml" | "g";

export type UsageModel = {
  category: string;
  unit: Unit;
  typicalUsage: {
    frequencyPerDay: Range;
    durationDays: Range;
  };
  confidence: Confidence;
  assumptions: string[];
};

export type DailyCostEstimate = {
  dailyCost: Range;
  confidence: Confidence;
  assumptions: string[];
  notes?: string;
};
