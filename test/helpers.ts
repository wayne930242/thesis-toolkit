import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { dirname, join } from "node:path";
import { type TypstPackage, toolkitPackages } from "../src/typst-packages.ts";

/** Create a temp directory populated with `files` (relative path → content). */
export function fixture(files: Record<string, string>): string {
  const root = mkdtempSync(join(tmpdir(), "thesis-toolkit-"));
  for (const [path, content] of Object.entries(files)) {
    const file = join(root, path);
    mkdirSync(dirname(file), { recursive: true });
    writeFileSync(file, content);
  }
  return root;
}

/** A package the toolkit ships, by name. */
export function shippedPackage(name: string): TypstPackage {
  const pkg = toolkitPackages().find((candidate) => candidate.name === name);
  if (!pkg) {
    throw new Error(`the toolkit ships no Typst package named ${name}`);
  }
  return pkg;
}
