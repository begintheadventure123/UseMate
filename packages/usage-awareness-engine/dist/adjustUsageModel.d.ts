import type { UsageModel, UsageModelV1 } from "./models/types";
type Adjustment = "more" | "less";
export declare function adjustUsageModel(usageModel: UsageModel, adjustment: Adjustment): UsageModelV1;
export {};
