// The monthly limit per caller: who gets the allowance, who is exempt.
//
//     cd functions && npm test

import {test} from "node:test";
import assert from "node:assert/strict";
import {
  appIdsWithoutMonthlyLimit,
  carePlannerAppId,
  carePlannerAndroidAppId,
  cookPlannerAndroidAppId,
  cookPlannerAppId,
  monetizationFor,
  bakePlannerAndroidAppId,
  hourlyLimitFor,
  readAndroidProClaim,
  monthlyLimitFor,
} from "../lib/index.js";

const android = cookPlannerAndroidAppId;
const iphone = "1:936649524074:ios:2f737f317cf14538d65b13";

test("without a configured allowance nobody is limited", () => {
  assert.equal(monthlyLimitFor(0, false, iphone), 0);
  assert.equal(monthlyLimitFor(0, false, undefined), 0);
});

test("the iPhone without Pro gets the allowance", () => {
  assert.equal(monthlyLimitFor(5, false, iphone), 5);
  assert.equal(monthlyLimitFor(5, false, undefined), 5);
});

test("a verified Pro purchase lifts the limit", () => {
  assert.equal(monthlyLimitFor(5, true, iphone), 0);
});

test("CookPlanner's Android app gets the allowance unless Play reported Pro", () => {
  assert.ok(!appIdsWithoutMonthlyLimit.has(android));
  assert.equal(monthlyLimitFor(5, false, android), 5);
  assert.equal(monthlyLimitFor(5, true, android), 0);
});

test("BakePlanner on Android has its own switches and believes the app's Pro claim", () => {
  assert.ok(!appIdsWithoutMonthlyLimit.has(bakePlannerAndroidAppId));
  const bake = monetizationFor(bakePlannerAndroidAppId);
  assert.equal(bake.document, "config/monetizationAndroid");
  assert.equal(bake.trustsAppClaim, true);
  assert.equal(monetizationFor(iphone).trustsAppClaim, undefined);
  assert.equal(monthlyLimitFor(5, false, bakePlannerAndroidAppId), 5);
  assert.equal(monthlyLimitFor(5, true, bakePlannerAndroidAppId), 0);
});

test("only an explicit proAndroid: true counts as Pro", () => {
  assert.equal(readAndroidProClaim({proAndroid: true}), true);
  assert.equal(readAndroidProClaim({proAndroid: "true"}), false);
  assert.equal(readAndroidProClaim({}), false);
  assert.equal(readAndroidProClaim(null), false);
});

test("CookPlanner has its own switches and product, BakePlanner keeps its own", () => {
  const cook = monetizationFor(cookPlannerAppId);
  assert.equal(cook.document, "config/cookplannerMonetization");
  assert.equal(cook.product.productId, "de.hpm64625.CookPlanner.pro");
  assert.equal(cook.product.grandfathering, false);
  const bake = monetizationFor(iphone);
  assert.equal(bake.document, "config/monetization");
  assert.equal(bake.product.productId, "de.hpm64625.BackPlaner.pro");
  assert.equal(monetizationFor(undefined).document, "config/monetization");
});

test("CookPlanner is no longer exempt: its allowance applies without Pro", () => {
  assert.ok(!appIdsWithoutMonthlyLimit.has(cookPlannerAppId));
  assert.equal(monthlyLimitFor(5, false, cookPlannerAppId), 5);
  assert.equal(monthlyLimitFor(5, true, cookPlannerAppId), 0);
  assert.equal(monthlyLimitFor(0, false, cookPlannerAppId), 0);
});

test("CookPlanner on Android has its own switches and believes the app's Pro claim", () => {
  const cook = monetizationFor(cookPlannerAndroidAppId);
  assert.equal(cook.document, "config/cookplannerMonetizationAndroid");
  assert.equal(cook.trustsAppClaim, true);
  assert.equal(monetizationFor(cookPlannerAppId).trustsAppClaim, undefined);
});

test("CarePlanner has no purchase and is exempt from the monthly allowance", () => {
  assert.equal(monthlyLimitFor(5, false, carePlannerAppId), 0);
  assert.equal(monthlyLimitFor(5, false, carePlannerAndroidAppId), 0);
  assert.equal(monetizationFor(carePlannerAndroidAppId).document, "config/monetization");
  assert.equal(monetizationFor(carePlannerAppId).document, "config/monetization");
});

test("an administrator has no monthly and no hourly limit, in every app", () => {
  for (const app of [iphone, cookPlannerAppId, carePlannerAppId, android, undefined]) {
    assert.equal(monthlyLimitFor(5, false, app, true), 0);
  }
  assert.equal(hourlyLimitFor(true), 0);
});

test("everyone else keeps the hourly limit", () => {
  assert.equal(hourlyLimitFor(false), 20);
  assert.equal(monthlyLimitFor(5, false, iphone, false), 5);
});
