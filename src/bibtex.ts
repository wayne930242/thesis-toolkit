import { ProjectError } from "./errors.ts";

const CROSSREF = /\b(?:crossref|xdata)\s*=\s*(?:\{([^{}]*)\}|"([^"]*)")/gi;

export interface BibEntry {
  /** The entry verbatim, from `@` to its closing brace. */
  text: string;
  /** Keys this entry inherits fields from through `crossref` or `xdata`. */
  parents: string[];
}

export interface ParsedBib {
  entries: Map<string, BibEntry>;
  /** `@string` and `@preamble` blocks, which any entry may depend on. */
  shared: string[];
  /** Keys defined more than once; `entries` holds the first definition. */
  duplicates: string[];
}

function lineOf(text: string, index: number): number {
  return text.slice(0, index).split("\n").length;
}

/** Index just past the `}` or `)` closing the block opened at `open`. */
function blockEnd(bib: string, open: number): number {
  const closer = bib[open] === "(" ? ")" : "}";
  let depth = 0;
  let quoted = false;
  for (let i = open + 1; i < bib.length; i++) {
    const char = bib[i];
    if (char === "\\") {
      i++;
    } else if (char === "{") {
      depth++;
    } else if (char === "}" && depth > 0) {
      depth--;
    } else if (depth === 0 && char === '"') {
      quoted = !quoted;
    } else if (depth === 0 && !quoted && char === closer) {
      return i + 1;
    }
  }
  throw new ProjectError(`bibliography: unterminated entry at line ${lineOf(bib, open)}`);
}

/** Keys in the `crossref` and `xdata` fields of an entry's body. */
function parentsOf(body: string): string[] {
  return [...body.matchAll(CROSSREF)]
    .flatMap((field) => (field[1] ?? field[2] ?? "").split(","))
    .map((key) => key.trim())
    .filter((key) => key !== "");
}

/**
 * Split a BibTeX file into entries by brace depth, so one-line entries, indented closing braces,
 * and fields whose `}` starts a line all parse. Text outside entries is a comment, as in BibTeX.
 */
export function parseBib(bib: string): ParsedBib {
  const entries = new Map<string, BibEntry>();
  const shared: string[] = [];
  const duplicates = new Set<string>();
  const start = /@\s*([A-Za-z]+)\s*([{(])/g;
  let match: RegExpExecArray | null;
  let previousEnd = 0;
  while ((match = start.exec(bib)) !== null) {
    const type = (match[1] as string).toLowerCase();
    const open = match.index + match[0].length - 1;
    const end = blockEnd(bib, open);
    // Only the text since the line's start or the previous entry's end can comment this one out.
    const from = Math.max(bib.lastIndexOf("\n", match.index) + 1, previousEnd);
    if (/(^|[^\\])%/.test(bib.slice(from, match.index))) {
      // A `%` comment (`% old: @book{key, ...}`): BibTeX and Typst skip it, so must we.
      start.lastIndex = match.index + match[0].length;
      continue;
    }
    const text = bib.slice(match.index, end);
    start.lastIndex = end;
    previousEnd = end;
    if (type === "comment") {
      continue;
    }
    if (type === "string" || type === "preamble") {
      shared.push(text);
      continue;
    }
    const body = bib.slice(open + 1, end - 1);
    const comma = body.indexOf(",");
    const key = (comma === -1 ? body : body.slice(0, comma)).trim();
    if (key === "") {
      throw new ProjectError(`bibliography: entry without a key at line ${lineOf(bib, match.index)}`);
    }
    if (entries.has(key)) {
      duplicates.add(key);
      continue;
    }
    entries.set(key, { text, parents: parentsOf(body) });
  }
  return { entries, shared, duplicates: [...duplicates].sort() };
}
