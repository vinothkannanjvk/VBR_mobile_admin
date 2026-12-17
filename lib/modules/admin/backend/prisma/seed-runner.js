'use strict';

const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const compiledSeed = path.resolve(__dirname, '../dist/prisma/seed.js');
if (fs.existsSync(compiledSeed)) {
  require(compiledSeed);
} else {
  execSync('npx ts-node prisma/seed.ts', { stdio: 'inherit' });
}
