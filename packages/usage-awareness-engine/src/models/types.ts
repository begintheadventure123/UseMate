// Domain contract types for the Usage Awareness Engine.
export type Range = {
  min: number;
  median: number;
  max: number;
};

export type Confidence = "low" | "medium" | "high";

export type Unit = "item" | "ml" | "g";

export type UsagePerspective = "daily_cost" | "daily_quantity" | "daily_frequency";

export type AssumptionType = "catalog" | "user" | "system";

export type Assumption = {
  id: string;
  type: AssumptionType;
  description: string;
};

export type UsageModelV1 = {
  version: "v1";
  category: string;
  unit: Unit;
  maturity: "experimental" | "stable";
  typicalUsage: {
    frequencyPerDay: Range;
    durationDays: Range;
  };
  confidence: Confidence;
  assumptions: Assumption[];
};

export type LegacyUsageModel = Omit<UsageModelV1, "version" | "assumptions" | "maturity"> & {
  assumptions: string[];
  maturity?: "experimental" | "stable";
};

export type UsageModel = UsageModelV1 | LegacyUsageModel;

export type EstimationResult = {
  version: "v1";
  perspective: UsagePerspective;
  value: Range;
  confidence: Confidence;
  assumptions: Assumption[];
  notes?: string;
};

export type DailyCostEstimate = {
  version: "v1";
  dailyCost: Range;
  confidence: Confidence;
  assumptions: Assumption[];
  notes?: string;
};
