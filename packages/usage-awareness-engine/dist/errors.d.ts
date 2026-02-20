export declare class ValidationError extends Error {
    readonly code = "INVALID_INPUT";
    constructor(message: string);
}
