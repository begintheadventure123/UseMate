import type { Confidence, UsageModel } from "../models/types";
export type AiAssistanceConfig = {
    enabled: boolean;
};
export type AiAdvisoryStatus = {
    enabled: boolean;
    reason: string;
};
export type AiMatchSuggestion = {
    category: string;
    confidence: Confidence;
    reasoning: string;
};
export type AiMatchResult = AiAdvisoryStatus & {
    suggestions: AiMatchSuggestion[];
};
export type AiAssumptionExplanation = {
    id: string;
    explanation: string;
};
export type AiAssumptionExplanationResult = AiAdvisoryStatus & {
    explanations: AiAssumptionExplanation[];
};
export type AiMissingInput = {
    id: string;
    question: string;
    reason: string;
};
export type AiMissingInputResult = AiAdvisoryStatus & {
    missing: AiMissingInput[];
};
export type AiMatchOptions = {
    assistance?: AiAssistanceConfig;
    limit?: number;
    usageModels: Record<string, UsageModel>;
};
export type AiAssumptionExplainOptions = {
    assistance?: AiAssistanceConfig;
};
export type AiMissingInputOptions = {
    assistance?: AiAssistanceConfig;
    usageModel?: UsageModel;
    perspective?: "daily_cost" | "daily_quantity" | "daily_frequency";
    price?: number;
};
