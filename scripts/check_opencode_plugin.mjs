#!/usr/bin/env node
// CI gate for the OpenCode plugin (.opencode-plugin/index.js + the root package.json).
//
// OpenCode itself does not run in CI, so this drives the plugin's setup() with a recording
// stand-in for the host context and checks what it registers against the source tree:
//   - one skill per skills/<name>/SKILL.md, ID sdd-one-<name>, path = that SKILL.md (existing),
//     content without frontmatter, a description;
//   - one /sdd-one-<name> command per skill, whose execute() attaches exactly that skill;
//   - one subagent per agents/*.md, no model, system prompt = body, denies that follow `tools:`;
//   - the package that `opencode plugin add github:…` installs (npm pack) carries skills/,
//     skills/_shared/, agents/ and the entry file — the relative links need the whole subtree.
// Run: node scripts/check_opencode_plugin.mjs   (from the repo root; exit 1 on any failure)

import assert from "node:assert/strict"
import { execFileSync } from "node:child_process"
import { existsSync, readdirSync, readFileSync } from "node:fs"
import path from "node:path"
import { fileURLToPath, pathToFileURL } from "node:url"

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const pkg = JSON.parse(readFileSync(path.join(ROOT, "package.json"), "utf8"))
const entry = path.join(ROOT, pkg.exports["."])
assert.ok(existsSync(entry), `package.json exports["."] → ${pkg.exports["."]} does not exist`)

const plugin = (await import(pathToFileURL(entry).href)).default
assert.equal(plugin.id, "sdd-one")
assert.equal(typeof plugin.setup, "function")

// --- run setup() against a recording host ----------------------------------------------------
const skills = []
const commands = []
const agents = new Map()
const prompts = []
const DEFAULT_PERMISSIONS = [{ action: "*", resource: "*", effect: "allow" }]
const ctx = {
  skill: { transform: async (cb) => cb({ add: (s) => skills.push(s) }) },
  command: { transform: async (cb) => cb({ add: (c) => commands.push(c) }) },
  agent: {
    transform: async (cb) =>
      cb({
        update: (id, fn) => {
          const info = agents.get(id) ?? { id, name: id, permissions: [...DEFAULT_PERMISSIONS] }
          fn(info)
          agents.set(id, info)
        },
      }),
  },
  session: { prompt: async (input) => prompts.push(input) },
}
await plugin.setup(ctx)

// --- skills ----------------------------------------------------------------------------------
const skillDirs = readdirSync(path.join(ROOT, "skills"), { withFileTypes: true })
  .filter((d) => d.isDirectory() && existsSync(path.join(ROOT, "skills", d.name, "SKILL.md")))
  .map((d) => d.name)
  .sort()
assert.deepEqual(skills.map((s) => s.id).sort(), skillDirs.map((n) => `sdd-one-${n}`))
for (const s of skills) {
  const base = s.id.slice("sdd-one-".length)
  assert.equal(s.path, path.join(ROOT, "skills", base, "SKILL.md"), `${s.id}: path`)
  assert.ok(s.description && s.description.length > 20, `${s.id}: description`)
  assert.ok(!s.content.startsWith("---") && s.content.trim().length > 0, `${s.id}: content must be the body`)
}

// --- commands --------------------------------------------------------------------------------
assert.deepEqual(commands.map((c) => c.name).sort(), skills.map((s) => s.id).sort())
for (const c of commands) {
  assert.ok(c.description.startsWith("sdd-one · "), `${c.name}: description`)
  await c.execute({ sessionID: "ses_test", prompt: { text: "checkout-discounts" }, delivery: "queue" })
  const sent = prompts.at(-1)
  assert.deepEqual(sent.skills, [{ id: c.name }], `${c.name}: attaches its own skill`)
  assert.equal(sent.text, "checkout-discounts", `${c.name}: passes the arguments through`)
}
await commands[0].execute({ sessionID: "ses_test", prompt: { text: "  " }, delivery: "queue" })
assert.ok(prompts.at(-1).text.length > 0, "an empty argument still sends a non-empty prompt")

// --- agents ----------------------------------------------------------------------------------
const agentFiles = readdirSync(path.join(ROOT, "agents")).filter((f) => f.endsWith(".md")).sort()
assert.equal(agents.size, agentFiles.length)
for (const file of agentFiles) {
  const text = readFileSync(path.join(ROOT, "agents", file), "utf8")
  const name = text.match(/^name: (.+)$/m)[1].trim()
  const tools = new Set(text.match(/^tools: (.+)$/m)[1].split(",").map((t) => t.trim()))
  const info = agents.get(`sdd-one-${name}`)
  assert.ok(info, `agent sdd-one-${name} registered`)
  assert.equal(info.mode, "subagent")
  assert.equal(info.model, undefined, `${info.id}: must not pin a model`)
  assert.ok(info.description && info.system && !info.system.startsWith("---"), `${info.id}: description + body`)
  assert.deepEqual(info.permissions[0], DEFAULT_PERMISSIONS[0], `${info.id}: host defaults kept first`)
  const denied = new Set(info.permissions.filter((p) => p.effect === "deny" && p.resource === "*").map((p) => p.action))
  assert.ok(denied.has("subagent") && denied.has("question"), `${info.id}: subagent/question denied`)
  assert.equal(denied.has("edit"), !(tools.has("Write") || tools.has("Edit")), `${info.id}: edit`)
  assert.equal(denied.has("shell"), !tools.has("Bash"), `${info.id}: shell`)
  assert.equal(denied.has("webfetch"), !tools.has("WebFetch"), `${info.id}: webfetch`)
  assert.equal(denied.has("websearch"), !tools.has("WebSearch"), `${info.id}: websearch`)
}

// --- the installed package carries the whole subtree -------------------------------------------
const packed = JSON.parse(execFileSync("npm", ["pack", "--dry-run", "--json", "--ignore-scripts"], { cwd: ROOT, encoding: "utf8" }))
const files = new Set(packed[0].files.map((f) => f.path))
for (const want of [pkg.exports["."].replace(/^\.\//, ""), "skills/_shared/handoff.md", "skills/specify/SKILL.md", "agents/reviewer.md"]) {
  assert.ok(files.has(want), `npm pack is missing ${want}`)
}
const skillFiles = [...files].filter((f) => /^skills\/[^/]+\/SKILL\.md$/.test(f))
assert.equal(skillFiles.length, skillDirs.length, "npm pack carries every SKILL.md")

console.log(`OK: opencode plugin registers ${skills.length} skills, ${commands.length} commands, ${agents.size} subagents; package carries ${files.size} files`)
