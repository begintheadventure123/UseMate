import { normalizeUsageModel } from "./normalizeUsageModel";
import { assertPositiveFinite } from "./validation";
import { addAssumption } from "./assumptions";
import { ValidationError } from "./errors";
const QUANTITY_PROXY_ASSUMPTION = {
    id: "system-quantity-proxy",
    type: "system",
    description: "Daily quantity uses frequency per day as a proxy; per-use quantity is not modeled.",
};
export function estimateUsage(perspective, usageModel, price) {
    const model = normalizeUsageModel(usageModel);
    const assumptions = model.assumptions;
    if (!assumptions.length) {
        throw new ValidationError("estimateUsage requires non-empty assumptions.");
    }
    switch (perspective) {
        case "daily_cost": {
            if (price === undefined) {
                throw new ValidationError("estimateUsage requires a price for daily_cost.");
            }
            assertPositiveFinite(price, "price");
            const durationDays = model.typicalUsage.durationDays;
            return {
                version: "v1",
                perspective,
                value: {
                    min: price / durationDays.max,
                    median: price / durationDays.median,
                    max: price / durationDays.min,
                },
                confidence: model.confidence,
                assumptions,
            };
        }
        case "daily_frequency": {
            const frequency = model.typicalUsage.frequencyPerDay;
            return {
                version: "v1",
                perspective,
                value: { ...frequency },
                confidence: model.confidence,
                assumptions,
            };
        }
        case "daily_quantity": {
            const frequency = model.typicalUsage.frequencyPerDay;
            return {
                version: "v1",
                perspective,
                value: { ...frequency },
                confidence: model.confidence,
                assumptions: addAssumption(assumptions, QUANTITY_PROXY_ASSUMPTION),
            };
        }
        default: {
            const _exhaustive = perspective;
            return _exhaustive;
        }
    }
}
