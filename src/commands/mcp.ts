import { spawnSync } from "node:child_process";
import { mkdirSync } from "node:fs";
import { ensurePaperSearch, ensureResearchHub } from "../artifacts.ts";
import { runChild } from "../child.ts";
import { DependencyError, ToolkitError } from "../errors.ts";
import { cacheDir } from "../paths.ts";

export const mcpUsage = `thesis-toolkit mcp research-hub

  Start the research-hub MCP server over stdio. Downloads the pinned research-hub binary
  (checksum-verified) and paper-search-mcp source into the cache on first use.
  RSH_* environment variables pass through (e.g. RSH_LIBRARY_API_URL, RSH_DOWNLOAD_DIRECTORY;
  RSH_LIBRARY_ADMIN_TOKEN enables save_papers_to_library).
  Requires uv for paper-search-mcp.`;

export async function mcp(args: string[]): Promise<number> {
  if (args.length !== 1 || args[0] !== "research-hub") {
    throw new ToolkitError(`usage:\n${mcpUsage}`);
  }
  if (spawnSync("uv", ["--version"]).status !== 0) {
    throw new DependencyError("uv is not installed; see https://docs.astral.sh/uv/getting-started/installation/");
  }
  const cache = cacheDir();
  mkdirSync(cache, { recursive: true });
  const binary = await ensureResearchHub(cache);
  const paperSearch = await ensurePaperSearch(cache);

  const env = { ...process.env };
  env.RSH_PAPER_SEARCH_PROJECT_DIR ??= paperSearch;
  return runChild(binary, [], env);
}
