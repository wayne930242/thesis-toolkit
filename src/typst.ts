import { spawnSync } from "node:child_process";
import { runChild } from "./child.ts";
import { DependencyError } from "./errors.ts";
import { fontDir } from "./paths.ts";
import { packagePath } from "./typst-packages.ts";

/** `path()` values, which the thesis template's bibliography helper relies on, need Typst 0.15. */
const MIN_TYPST: readonly [number, number] = [0, 15];

export function requireTypst(): void {
  const result = spawnSync("typst", ["--version"], { encoding: "utf8" });
  if (result.error || result.status !== 0) {
    throw new DependencyError("typst is not installed; see https://github.com/typst/typst#installation");
  }
  const match = result.stdout.match(/typst (\d+)\.(\d+)/);
  const major = Number(match?.[1] ?? 0);
  const minor = Number(match?.[2] ?? 0);
  if (major < MIN_TYPST[0] || (major === MIN_TYPST[0] && minor < MIN_TYPST[1])) {
    throw new DependencyError(`typst ${MIN_TYPST.join(".")} or newer is required; found: ${result.stdout.trim()}`);
  }
}

export interface TypstRun {
  watch: boolean;
  input: string;
  output: string;
  root: string;
  inputs: Record<string, string>;
}

/** Run `typst compile|watch` with the toolkit's fonts and packages; resolves to the exit code. */
export function runTypst(run: TypstRun): Promise<number> {
  const args = [
    run.watch ? "watch" : "compile",
    run.input,
    run.output,
    "--root",
    run.root,
    "--font-path",
    fontDir,
    "--package-path",
    packagePath(),
  ];
  for (const [key, value] of Object.entries(run.inputs)) {
    args.push("--input", `${key}=${value}`);
  }
  return runChild("typst", args);
}
