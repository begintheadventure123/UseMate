import type { Range } from "./models/types";
import { ValidationError } from "./errors";

export function assertPositiveFinite(value: number, label: string): void {
  if (!Number.isFinite(value) || value <= 0) {
    throw new ValidationError(`${label} must be a positive, finite number.`);
  }
}

export function assertRange(range: Range, label: string): void {
  assertPositiveFinite(range.min, `${label}.min`);
  assertPositiveFinite(range.median, `${label}.median`);
  assertPositiveFinite(range.max, `${label}.max`);
  if (range.min > range.median || range.median > range.max) {
    throw new ValidationError(`${label} must be ordered (min <= median <= max).`);
  }
}
