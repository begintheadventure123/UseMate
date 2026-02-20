export class ValidationError extends Error {
    constructor(message) {
        super(message);
        this.code = "INVALID_INPUT";
        this.name = "ValidationError";
    }
}
