import { cp, mkdir, mkdtemp, readdir, rm, writeFile } from 'node:fs/promises';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { expect, it } from 'vitest';
import { runProjectTests } from '../src/project-tests.js';

const engine = process.env.GODOT_SMOKE_PATH;
const addon = process.env.GDUNIT4_SMOKE_PATH;

it.skipIf(!engine || !addon)('reads and cleans up reports from the installed gdUnit4 runner', async () => {
  const projectPath = await mkdtemp(join(tmpdir(), 'godot gdunit smoke '));
  try {
    await cp(addon!, join(projectPath, 'addons', 'gdUnit4'), { recursive: true });
    await writeFile(join(projectPath, 'project.godot'), 'config_version=5\n');
    await mkdir(join(projectPath, 'tests'));
    await writeFile(join(projectPath, 'tests', 'SmokeTest.gd'), [
      'extends GdUnitTestSuite',
      'func test_smoke() -> void:',
      '\tassert_bool(true).is_true()',
    ].join('\n'));

    const result = await runProjectTests({ projectPath, testPaths: ['tests'] }, engine!);
    expect(result).toMatchObject({ framework: 'gdunit4', status: 'passed', reportStatus: 'available',
      counts: { tests: 1, passed: 1 } });
    const files = await readdir(projectPath);
    expect(files).not.toContain('tmp');
    expect(files.some(name => name.startsWith('.godot-mcp-tests-'))).toBe(false);
  } finally {
    await rm(projectPath, { recursive: true, force: true });
  }
}, 150000);
