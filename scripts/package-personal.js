// Builds a local-only .vsix that uses images/icon-personal.png (the Claude
// logo, (c) Anthropic, all rights reserved). Never upload this package; the
// Marketplace build is the plain `npx @vscode/vsce package`.
const fs = require('fs');
const path = require('path');
const { execSync } = require('child_process');

const root = path.join(__dirname, '..');
const pkgFile = path.join(root, 'package.json');
const icon = 'images/icon-personal.png';

if (!fs.existsSync(path.join(root, icon))) {
  console.error(`${icon} is missing. Run: pwsh scripts/make-icon-personal.ps1`);
  process.exit(1);
}

const original = fs.readFileSync(pkgFile, 'utf8');
const pkg = JSON.parse(original);
const out = `${pkg.name}-${pkg.version}-personal.vsix`;
const ignore = fs
  .readFileSync(path.join(root, '.vscodeignore'), 'utf8')
  .split(/\r?\n/)
  .filter((l) => l.trim() !== icon)
  .join('\n');
const ignoreFile = path.join(root, '.vscodeignore.personal');

try {
  fs.writeFileSync(pkgFile, JSON.stringify({ ...pkg, icon }, null, 2) + '\n');
  fs.writeFileSync(ignoreFile, ignore + '\n.vscodeignore.personal\n');
  execSync(`npx --yes @vscode/vsce package --ignoreFile .vscodeignore.personal --out ${out}`, {
    cwd: root,
    stdio: 'inherit',
  });
  console.log(`\nLocal only, do not publish: code --install-extension ${out}`);
} finally {
  fs.writeFileSync(pkgFile, original);
  fs.rmSync(ignoreFile, { force: true });
}
