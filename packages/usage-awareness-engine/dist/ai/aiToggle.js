export const AI_ASSISTANCE_DEFAULT = { enabled: true };
export function resolveAssistance(config) {
    return config ?? AI_ASSISTANCE_DEFAULT;
}
export function disabledStatus(reason) {
    return { enabled: false, reason };
}
