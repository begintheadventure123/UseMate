import type { AiAssistanceConfig, AiAdvisoryStatus } from "./types";
export declare const AI_ASSISTANCE_DEFAULT: AiAssistanceConfig;
export declare function resolveAssistance(config?: AiAssistanceConfig): AiAssistanceConfig;
export declare function disabledStatus(reason: string): AiAdvisoryStatus;
