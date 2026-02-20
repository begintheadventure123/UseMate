import type { Assumption, AssumptionType } from "./models/types";
export declare function normalizeAssumptions(assumptions: Assumption[] | string[], source?: AssumptionType): Assumption[];
export declare function addAssumption(assumptions: Assumption[], assumption: Assumption): Assumption[];
export declare function assumptionDescriptions(assumptions: Assumption[]): string[];
