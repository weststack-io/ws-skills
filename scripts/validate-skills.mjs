#!/usr/bin/env node
// validate-skills.mjs: zero-dependency checks for this repo's skills and packaging.
//
// Usage: node scripts/validate-skills.mjs [--strict] [--root <dir>]
//   --strict   treat warnings as errors (CI uses this)
//   --root     repo root (default: the parent of this script's directory)
//
// Exit codes: 0 no errors (warnings tolerated unless --strict), 1 findings, 2 unexpected failure.
//
// What it checks (see AGENTS.md for the rules behind each):
//   - every skills/**/SKILL.md (up to two levels deep) has parseable frontmatter with a valid `name`
//     equal to its folder, a `description` of 1..1024 chars, and no unexpected keys
//   - no XML-style tags in name or description, and no reserved word (anthropic, claude) in name
//   - SKILL.md is at most 500 lines and its body has no {{PLACEHOLDER}} outside code spans
//     (spec-workflow mentions `{{PLACEHOLDERS}}` inside backticks, which is fine)
//   - templates/* keep at least one {{ each (warning) and templates/*.json parse
//   - agents/openai.yaml exists with interface.display_name and interface.short_description
//   - no CRLF and no UTF-8 BOM in any text file
//   - .claude-plugin/plugin.json and marketplace.json are consistent with the skills on disk and with
//     each other (name, source, version)
//   - README.md links every skill, docs/<name>.md exists, CHANGELOG.md has the current version

import { readFileSync, readdirSync, existsSync } from "node:fs";
import { join, relative, resolve, dirname, sep, basename } from "node:path";
import { fileURLToPath } from "node:url";

const args = process.argv.slice(2);
const strict = args.includes("--strict");
const rootIdx = args.indexOf("--root");
const ROOT = resolve(rootIdx >= 0 ? args[rootIdx + 1] : join(dirname(fileURLToPath(import.meta.url)), ".."));

const NAME_RE = /^[a-z0-9]+(-[a-z0-9]+)*$/;
const SEMVER_RE = /^\d+\.\d+\.\d+(-[0-9A-Za-z.-]+)?(\+[0-9A-Za-z.-]+)?$/;
const ALLOWED_KEYS = new Set(["name", "description", "license", "metadata", "allowed-tools", "argument-hint", "disable-model-invocation"]);
const MAX_SKILL_LINES = 500;
const MAX_DESCRIPTION = 1024;
const MAX_NAME = 64;
const TEXT_FILE_RE = /(\.(md|json|yaml|yml|mjs|js|sh|ps1|txt)|^LICENSE|^\.gitattributes|^\.gitignore)$/i;

const findings = [];
const error = (path, msg) => findings.push({ level: "ERROR", path, msg });
const warn = (path, msg) => findings.push({ level: "WARN", path, msg });
const rel = (p) => relative(ROOT, p).split(sep).join("/");
const read = (p) => readFileSync(p, "utf8");

// Minimal YAML frontmatter reader: top-level `key: value`, block scalars (| or >), and nested maps kept as
// raw text. Enough for SKILL.md frontmatter; deliberately not a YAML library.
function parseFrontmatter(text, path) {
  if (!text.startsWith("---\n")) { error(path, "missing frontmatter (file must start with ---)"); return null; }
  const end = text.indexOf("\n---", 4);
  if (end < 0) { error(path, "frontmatter is not closed with ---"); return null; }
  const lines = text.slice(4, end).split("\n");
  const body = text.slice(end + 4).replace(/^\r?\n/, "");
  const data = {};
  let i = 0;
  while (i < lines.length) {
    const line = lines[i];
    if (line.trim() === "" || line.trimStart().startsWith("#")) { i++; continue; }
    const m = /^([A-Za-z0-9_-]+):(.*)$/.exec(line);
    if (!m) { error(path, `cannot parse frontmatter line ${i + 1}: ${line}`); return null; }
    const key = m[1];
    let value = m[2].trim();
    if (["|", "|-", ">", ">-", ""].includes(value)) {
      const block = [];
      i++;
      while (i < lines.length && (lines[i].startsWith(" ") || lines[i].trim() === "")) { block.push(lines[i]); i++; }
      const joined = block.map((l) => l.replace(/^\s+/, "")).join(value.startsWith(">") ? " " : "\n").trim();
      data[key] = value === "" ? block.join("\n") : joined;
      continue;
    }
    const quoted = (value.length >= 2) && ((value[0] === '"' && value.at(-1) === '"') || (value[0] === "'" && value.at(-1) === "'"));
    if (quoted) value = value.slice(1, -1);
    data[key] = value;
    i++;
  }
  return { data, body };
}

const stripCode = (md) => md.replace(/```[\s\S]*?```/g, "").replace(/`[^`\n]*`/g, "");

function findSkills(dir, depth = 0) {
  const out = [];
  if (!existsSync(dir)) return out;
  for (const entry of readdirSync(dir, { withFileTypes: true })) {
    if (!entry.isDirectory()) continue;
    const p = join(dir, entry.name);
    if (existsSync(join(p, "SKILL.md"))) out.push(p);
    else if (depth < 1) out.push(...findSkills(p, depth + 1));
  }
  return out;
}

function walkFiles(dir, out = []) {
  for (const e of readdirSync(dir, { withFileTypes: true })) {
    if (e.name === ".git" || e.name === "node_modules") continue;
    const p = join(dir, e.name);
    if (e.isDirectory()) walkFiles(p, out);
    else out.push(p);
  }
  return out;
}

function readJson(path) {
  try { return JSON.parse(read(path)); } catch (e) { error(rel(path), `invalid JSON: ${e.message}`); return null; }
}

function checkSkill(dir) {
  const name = basename(dir);
  const skillMd = join(dir, "SKILL.md");
  const p = rel(skillMd);
  const text = read(skillMd);
  const fm = parseFrontmatter(text, p);
  if (!fm) return;

  const { data, body } = fm;
  if (!data.name) error(p, "frontmatter is missing `name`");
  else {
    if (!NAME_RE.test(data.name)) error(p, `name "${data.name}" must be lowercase letters, digits and single hyphens`);
    if (data.name.length > MAX_NAME) error(p, `name is longer than ${MAX_NAME} characters`);
    if (data.name !== name) error(p, `name "${data.name}" does not match folder "${name}"`);
  }
  if (!data.description || data.description.trim() === "") error(p, "frontmatter is missing `description`");
  else if (data.description.length > MAX_DESCRIPTION) error(p, `description is ${data.description.length} characters (max ${MAX_DESCRIPTION})`);
  for (const field of ["name", "description"]) {
    if (data[field] && /<[^>]*>/.test(data[field])) error(p, `${field} contains an XML-style tag (${data[field].match(/<[^>]*>/)[0]}); Anthropic's skill spec forbids XML tags in name and description`);
  }
  if (data.name && /anthropic|claude/.test(data.name)) error(p, `name "${data.name}" contains a reserved word (anthropic, claude)`);
  for (const key of Object.keys(data)) {
    if (ALLOWED_KEYS.has(key)) continue;
    if (key === "compatibility") warn(p, "`compatibility` is valid in the Agent Skills spec but `claude plugin validate --strict` rejects it");
    else error(p, `unexpected frontmatter key \`${key}\` (allowed: ${[...ALLOWED_KEYS].join(", ")})`);
  }

  const lineCount = text.split("\n").length;
  if (lineCount > MAX_SKILL_LINES) error(p, `SKILL.md is ${lineCount} lines (max ${MAX_SKILL_LINES})`);
  const leftover = stripCode(body).match(/\{\{[^}]*\}\}/g);
  if (leftover) error(p, `body contains placeholder(s) outside code spans: ${[...new Set(leftover)].join(", ")}`);

  const templates = join(dir, "templates");
  if (existsSync(templates)) {
    for (const f of walkFiles(templates)) {
      const content = read(f);
      if (!content.includes("{{")) warn(rel(f), "template contains no {{PLACEHOLDER}}; is it really a template?");
      if (f.endsWith(".json")) readJson(f);
    }
  }

  const yaml = join(dir, "agents", "openai.yaml");
  if (!existsSync(yaml)) error(rel(yaml), "missing (Codex metadata: interface.display_name and interface.short_description)");
  else {
    const y = read(yaml);
    if (!/^interface:\s*$/m.test(y)) error(rel(yaml), "missing top-level `interface:`");
    if (!/^\s+display_name:\s*\S/m.test(y)) error(rel(yaml), "missing or empty `interface.display_name`");
    if (!/^\s+short_description:\s*\S/m.test(y)) error(rel(yaml), "missing or empty `interface.short_description`");
  }
}

function checkEncoding() {
  for (const f of walkFiles(ROOT)) {
    if (!TEXT_FILE_RE.test(basename(f))) continue;
    const buf = readFileSync(f);
    if (buf.length >= 3 && buf[0] === 0xef && buf[1] === 0xbb && buf[2] === 0xbf) error(rel(f), "has a UTF-8 BOM");
    if (buf.includes(0x0d)) error(rel(f), "has CRLF line endings (repo is LF only)");
  }
}

function checkPackaging(skillDirs) {
  const pluginPath = join(ROOT, ".claude-plugin", "plugin.json");
  const marketPath = join(ROOT, ".claude-plugin", "marketplace.json");
  let plugin = null;
  let market = null;
  if (existsSync(pluginPath)) plugin = readJson(pluginPath); else error(rel(pluginPath), "missing");
  if (existsSync(marketPath)) market = readJson(marketPath); else error(rel(marketPath), "missing");

  if (plugin) {
    const p = rel(pluginPath);
    if (!plugin.name || !NAME_RE.test(plugin.name)) error(p, "`name` must be kebab-case");
    if (!plugin.version || !SEMVER_RE.test(plugin.version)) error(p, "`version` must be semver (x.y.z)");
    if (!plugin.author || !plugin.author.name) error(p, "`author.name` is required for marketplace validation");
    const listed = Array.isArray(plugin.skills) ? plugin.skills : typeof plugin.skills === "string" ? [plugin.skills] : [];
    const listedDirs = new Set();
    for (const entry of listed) {
      const abs = resolve(ROOT, entry);
      if (!existsSync(join(abs, "SKILL.md"))) error(p, `skills entry "${entry}" has no SKILL.md`);
      else listedDirs.add(rel(abs));
    }
    for (const d of skillDirs) {
      if (!listedDirs.has(rel(d))) error(p, `skill "${basename(d)}" is on disk but not in \`skills\` (add "./${rel(d)}")`);
    }
  }

  if (plugin && market) {
    const p = rel(marketPath);
    const entry = Array.isArray(market.plugins) ? market.plugins.find((x) => x.name === plugin.name) : null;
    if (!market.name || !NAME_RE.test(market.name)) error(p, "`name` must be kebab-case");
    if (!entry) error(p, `no plugins[] entry named "${plugin.name}"`);
    else {
      if (entry.source !== "./") error(p, `plugins[].source must be "./" for a self-hosted plugin (got ${JSON.stringify(entry.source)})`);
      if (entry.version !== undefined && entry.version !== plugin.version) error(p, `plugins[].version ${entry.version} differs from plugin.json ${plugin.version}`);
    }
  }

  const readmePath = join(ROOT, "README.md");
  let readme = "";
  if (existsSync(readmePath)) readme = read(readmePath); else error("README.md", "missing");
  for (const d of skillDirs) {
    const link = `${rel(d)}/SKILL.md`;
    if (readme && !readme.includes(link)) error("README.md", `does not link ${link}`);
    const doc = join(ROOT, "docs", `${basename(d)}.md`);
    if (!existsSync(doc)) error(rel(doc), "missing docs page for this skill");
  }

  const changelogPath = join(ROOT, "CHANGELOG.md");
  if (!existsSync(changelogPath)) error("CHANGELOG.md", "missing");
  else if (plugin && plugin.version && !read(changelogPath).includes(`## [${plugin.version}]`)) {
    error("CHANGELOG.md", `has no "## [${plugin.version}]" section for the current plugin version`);
  }
}

function main() {
  const skillDirs = findSkills(join(ROOT, "skills"));
  if (skillDirs.length === 0) error("skills/", "no skills found (expected skills/<name>/SKILL.md)");
  for (const d of skillDirs) checkSkill(d);
  checkEncoding();
  checkPackaging(skillDirs);

  for (const f of findings) console.log(`${f.level} ${f.path}: ${f.msg}`);
  const errors = findings.filter((f) => f.level === "ERROR").length;
  const warnings = findings.length - errors;
  console.log(`validate-skills: ${skillDirs.length} skills, ${errors} errors, ${warnings} warnings${strict ? " (strict)" : ""}`);
  process.exitCode = errors > 0 || (strict && warnings > 0) ? 1 : 0;
}

try { main(); } catch (e) { console.error(`validate-skills: unexpected failure: ${e.stack || e}`); process.exitCode = 2; }
