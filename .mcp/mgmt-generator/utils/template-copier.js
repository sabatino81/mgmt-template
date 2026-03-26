/**
 * Template copying and renaming utilities for mgmt-generator MCP server.
 *
 * Uses only Node.js built-in modules (fs/promises, path).
 */

import { readdir, readFile, writeFile, cp, mkdir } from 'node:fs/promises';
import path from 'node:path';

// Directories / folders to exclude when copying the template tree.
const EXCLUDE_DIRS = new Set([
  '.dart_tool',
  'build',
  '.mcp',
  '.git',
  'node_modules',
  '.claude',
  '.idea',
]);

// ---------------------------------------------------------------------------
// copyTemplate
// ---------------------------------------------------------------------------

/**
 * Recursively copy the template directory to a new target directory,
 * excluding build artifacts and tool-specific folders.
 *
 * Uses `fs.cp` with a `filter` callback for exclusions.
 *
 * @param {string} templateDir - Absolute path to the template project root.
 * @param {string} targetDir   - Absolute path to the destination directory.
 * @returns {Promise<void>}
 */
export async function copyTemplate(templateDir, targetDir) {
  const normalizedTemplate = path.resolve(templateDir);
  const normalizedTarget = path.resolve(targetDir);

  await cp(normalizedTemplate, normalizedTarget, {
    recursive: true,
    force: true,
    filter: (source) => {
      const baseName = path.basename(source);
      if (EXCLUDE_DIRS.has(baseName) && source !== normalizedTemplate) {
        return false;
      }
      return true;
    },
  });
}

// ---------------------------------------------------------------------------
// writeConfigs
// ---------------------------------------------------------------------------

/**
 * Write configuration YAML files into `<targetDir>/config/`.
 *
 * @param {string} targetDir
 *   Absolute path to the generated project root.
 * @param {Record<string, string>} configs
 *   Map of filename (e.g. "app.yaml") to YAML string content.
 *   Expected keys: app.yaml, colors.yaml, categories.yaml,
 *   assumptions.yaml, simulator.yaml (or any set of config files).
 * @returns {Promise<string[]>} List of absolute paths written.
 */
export async function writeConfigs(targetDir, configs) {
  const configDir = path.join(targetDir, 'config');
  await mkdir(configDir, { recursive: true });

  const written = [];
  for (const [filename, content] of Object.entries(configs)) {
    const filePath = path.join(configDir, filename);
    await writeFile(filePath, content, 'utf-8');
    written.push(filePath);
  }
  return written;
}

// ---------------------------------------------------------------------------
// renamePackage — helpers
// ---------------------------------------------------------------------------

/**
 * Recursively walk a directory and return all file paths matching a predicate.
 *
 * @param {string}                dir       - Directory to walk.
 * @param {(name: string) => boolean} match - Predicate receiving the file name.
 * @returns {Promise<string[]>} Matching absolute file paths.
 */
async function walkFiles(dir, match) {
  const results = [];
  const entries = await readdir(dir, { withFileTypes: true });

  for (const entry of entries) {
    const fullPath = path.join(dir, entry.name);

    if (entry.isDirectory()) {
      // Skip excluded directories during walk as well.
      if (EXCLUDE_DIRS.has(entry.name)) continue;
      const nested = await walkFiles(fullPath, match);
      results.push(...nested);
    } else if (entry.isFile() && match(entry.name)) {
      results.push(fullPath);
    }
  }

  return results;
}

// ---------------------------------------------------------------------------
// renamePackage
// ---------------------------------------------------------------------------

/**
 * Replace every occurrence of `mgmt_template` with `newPackageName`
 * across all `.dart` files and `pubspec.yaml` in the target directory.
 *
 * @param {string} targetDir       - Absolute path to the project root.
 * @param {string} newPackageName  - The new Dart package name (snake_case).
 * @returns {Promise<number>} Number of files modified.
 */
export async function renamePackage(targetDir, newPackageName) {
  const OLD_PACKAGE = 'mgmt_template';

  if (!newPackageName || typeof newPackageName !== 'string') {
    throw new Error('newPackageName must be a non-empty string');
  }

  // Collect all candidate files.
  const files = await walkFiles(targetDir, (name) => {
    return name.endsWith('.dart') || name === 'pubspec.yaml';
  });

  let modifiedCount = 0;

  for (const filePath of files) {
    const original = await readFile(filePath, 'utf-8');
    const updated = original.replaceAll(OLD_PACKAGE, newPackageName);

    if (updated !== original) {
      await writeFile(filePath, updated, 'utf-8');
      modifiedCount++;
    }
  }

  return modifiedCount;
}
