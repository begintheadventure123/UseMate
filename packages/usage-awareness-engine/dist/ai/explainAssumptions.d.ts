import type { Assumption } from "../models/types";
import type { AiAssumptionExplainOptions, AiAssumptionExplanationResult } from "./types";
export declare function explainAssumptions(assumptions: Assumption[] | string[], options?: AiAssumptionExplainOptions): AiAssumptionExplanationResult;
