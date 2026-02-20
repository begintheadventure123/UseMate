import { createInterface } from "node:readline/promises";
import { stdin, stdout } from "node:process";

import {
  USAGE_MODELS,
  adjustUsageModel,
  estimateUsage,
} from "../../packages/usage-awareness-engine/src";

type Adjustment = "more" | "less" | "none";
type Perspective = "daily_cost" | "daily_quantity" | "daily_frequency";

const rl = createInterface({ input: stdin, output: stdout });

function printEstimate(label: string, estimate: ReturnType<typeof estimateUsage>) {
  console.log(`\n${label}`);
  console.log(`${estimate.perspective} range:`, estimate.value);
  console.log("Confidence:", estimate.confidence);
  console.log("Assumptions:");
  for (const assumption of estimate.assumptions) {
    console.log(`- [${assumption.type}] ${assumption.description} (${assumption.id})`);
  }
}

async function promptCategory(): Promise<string> {
  const keys = Object.keys(USAGE_MODELS);
  console.log("Available categories:");
  keys.forEach((key, index) => {
    console.log(`${index + 1}) ${key}`);
  });

  while (true) {
    const input = (await rl.question("Select category (name or number): ")).trim();
    const index = Number.parseInt(input, 10);
    if (!Number.isNaN(index) && index >= 1 && index <= keys.length) {
      return keys[index - 1];
    }
    if (keys.includes(input)) {
      return input;
    }
    console.log("Invalid category. Try again.");
  }
}

async function promptPerspective(): Promise<Perspective> {
  const perspectives: Perspective[] = [
    "daily_cost",
    "daily_quantity",
    "daily_frequency",
  ];
  console.log("Available perspectives:");
  perspectives.forEach((perspective, index) => {
    console.log(`${index + 1}) ${perspective}`);
  });

  while (true) {
    const input = (await rl.question("Select perspective (name or number): ")).trim();
    const index = Number.parseInt(input, 10);
    if (!Number.isNaN(index) && index >= 1 && index <= perspectives.length) {
      return perspectives[index - 1];
    }
    if (perspectives.includes(input as Perspective)) {
      return input as Perspective;
    }
    console.log("Invalid perspective. Try again.");
  }
}

async function promptPrice(): Promise<number> {
  while (true) {
    const input = (await rl.question("Enter price (number): ")).trim();
    const price = Number.parseFloat(input);
    if (Number.isFinite(price) && price > 0) {
      return price;
    }
    console.log("Price must be a positive number.");
  }
}

async function promptAdjustment(): Promise<Adjustment> {
  while (true) {
    const input = (await rl.question("Adjustment (more/less/none): ")).trim();
    if (input === "more" || input === "less" || input === "none") {
      return input;
    }
    console.log("Please enter 'more', 'less', or 'none'.");
  }
}

async function main() {
  const category = await promptCategory();
  const perspective = await promptPerspective();
  const price = perspective === "daily_cost" ? await promptPrice() : undefined;

  const baseEstimate = estimateUsage(
    perspective,
    USAGE_MODELS[category],
    price
  );
  printEstimate("Base estimate", baseEstimate);

  const adjustment = await promptAdjustment();
  if (adjustment !== "none") {
    const adjustedModel = adjustUsageModel(USAGE_MODELS[category], adjustment);
    const adjustedEstimate = estimateUsage(perspective, adjustedModel, price);
    printEstimate(`Adjusted estimate (${adjustment})`, adjustedEstimate);
  }

  rl.close();
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : String(error));
  rl.close();
  process.exit(1);
});
