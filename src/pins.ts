// What `mcp research-hub` downloads. Bump versions here; the checksums are in the release's `.sha256` assets.

/** A release asset and the SHA-256 it must have. */
export interface BinaryPin {
  target: string;
  sha256: string;
}

export const RESEARCH_HUB = {
  repo: "wayne930242/research_hub_mcp",
  version: "0.6.9",
  /** SHA-256 of each release asset, keyed by `${process.platform}-${process.arch}`. */
  binaries: {
    "darwin-arm64": {
      target: "aarch64-apple-darwin",
      sha256: "202ea73c64b54f72fe9ac3f9053294acc7efcf67325681d6b21185a9c5376c6c",
    },
    "linux-x64": {
      target: "x86_64-unknown-linux-musl",
      sha256: "900c13a2022e4e86d5c055fecba2a929b6da8d3c2d5a5ce0ca4752fcb6fa7faa",
    },
  } as Record<string, BinaryPin>,
};

export const PAPER_SEARCH = {
  repo: "openags/paper-search-mcp",
  rev: "808e462a824ce6b26fdccbed352b4bf47d7b84cb",
};
