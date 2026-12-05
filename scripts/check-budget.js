#!/usr/bin/env node
const fs = require('fs');

function evaluateBudget(infracostData, maxMonthlyUsd = 500, maxDiffUsd = 100) {
  const totalMonthly = parseFloat(infracostData.totalMonthlyCost || '0');
  const diffMonthly = parseFloat(infracostData.diffTotalMonthlyCost || '0');
  const failures = [];

  if (totalMonthly > maxMonthlyUsd) {
    failures.push(`Total monthly cost $${totalMonthly.toFixed(2)} exceeds cap $${maxMonthlyUsd.toFixed(2)}`);
  }
  if (diffMonthly > maxDiffUsd) {
    failures.push(`Monthly cost increase +$${diffMonthly.toFixed(2)} exceeds PR threshold $${maxDiffUsd.toFixed(2)}`);
  }
  return {
    passed: failures.length === 0,
    totalMonthly,
    diffMonthly,
    failures
  };
}

if (require.main === module) {
  const file = process.argv[2];
  const maxTotal = parseFloat(process.argv[3] || '500');
  const maxDiff = parseFloat(process.argv[4] || '100');
  if (!file) {
    console.error('Usage: node check-budget.js <infracost.json> [maxMonthlyUsd] [maxDiffUsd]');
    process.exit(1);
  }
  const data = JSON.parse(fs.readFileSync(file, 'utf8'));
  const result = evaluateBudget(data, maxTotal, maxDiff);
  console.log(JSON.stringify(result, null, 2));
  if (!result.passed) process.exit(1);
}

module.exports = { evaluateBudget };
