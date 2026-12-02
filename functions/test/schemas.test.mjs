// The response schemas the analyses send to Gemini: Vertex AI refuses a
// schema with an empty enum value (analyzeCosmeticRecipe failed with
// "enum[0]: cannot be empty" on 2 Dec 2026), so no schema may have one.
//
//     cd functions && npm test

import {test} from "node:test";
import assert from "node:assert/strict";
import {cosmeticSchema, dishSchema, recipeSchema} from "../lib/index.js";

/**
 * Every enum value in a schema with its path.
 * @param {object} node A schema or part of one.
 * @param {string} path Where it sits.
 * @return {Array<[string, string]>} The values.
 */
function enumValues(node, path = "") {
  if (!node || typeof node !== "object") return [];
  const own = Array.isArray(node.enum) ? node.enum.map((value) => [path, value]) : [];
  return own.concat(Object.entries(node).flatMap(([key, child]) => enumValues(child, `${path}.${key}`)));
}

for (const [name, schema] of Object.entries({cosmeticSchema, dishSchema, recipeSchema})) {
  test(`${name} has no empty enum value`, () => {
    const empty = enumValues(schema).filter(([, value]) => typeof value !== "string" || value.trim() === "");
    assert.deepEqual(empty, []);
  });
}

test("the cosmetic schema names 'none' for a recipe without a yield unit", () => {
  assert.ok(cosmeticSchema.properties.yieldUnit.enum.includes("none"));
});
