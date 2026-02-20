import type { AiAssistanceConfig, AiAdvisoryStatus } from "./types";

export const AI_ASSISTANCE_DEFAULT: AiAssistanceConfig = { enabled: true };

export function resolveAssistance(config?: AiAssistanceConfig): AiAssistanceConfig {
  return config ?? AI_ASSISTANCE_DEFAULT;
}

export function disabledStatus(reason: string): AiAdvisoryStatus {
  return { enabled: false, reason };
}
