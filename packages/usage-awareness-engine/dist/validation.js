import { ValidationError } from "./errors";
export function assertPositiveFinite(value, label) {
    if (!Number.isFinite(value) || value <= 0) {
        throw new ValidationError(`${label} must be a positive, finite number.`);
    }
}
export function assertRange(range, label) {
    assertPositiveFinite(range.min, `${label}.min`);
    assertPositiveFinite(range.median, `${label}.median`);
    assertPositiveFinite(range.max, `${label}.max`);
    if (range.min > range.median || range.median > range.max) {
        throw new ValidationError(`${label} must be ordered (min <= median <= max).`);
    }
}
