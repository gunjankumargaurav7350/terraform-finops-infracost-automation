const assert = require('assert');
const fs = require('fs');
const path = require('path');
const { evaluateBudget } = require('../scripts/check-budget');

const sample = JSON.parse(fs.readFileSync(path.join(__dirname, 'sample-infracost.json'), 'utf8'));
const passRes = evaluateBudget(sample, 500, 100);
assert.strictEqual(passRes.passed, true);

const failRes = evaluateBudget({ totalMonthlyCost: '750.00', diffTotalMonthlyCost: '120.00' }, 500, 100);
assert.strictEqual(failRes.passed, false);
assert.strictEqual(failRes.failures.length, 2);
console.log('[PASS] FinOps budget guardrail unit tests passed.');
