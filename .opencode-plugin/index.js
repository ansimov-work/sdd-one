// sdd-one — OpenCode server plugin.
//
// OpenCode has no declarative plugin manifest (no plugin.json): a plugin is an npm-compatible
// package whose code registers what it brings. The root package.json is the manifest
// (`exports["."]` points here); this file registers, straight from the repo's own files:
//   - every skills/<name>/SKILL.md as skill `sdd-one-<name>` — the ID is set here, so the skill
//     directories keep their names and every relative link (../_shared/, ../../agents/,
//     ../config/) resolves unchanged; no rename, no link rewrite (unlike install.sh opencode);
//   - one /sdd-one-<name> command per skill — it sends the user's arguments with that skill
//     attached, the bridge to the Claude form /sdd-one:<name>;
//   - every agents/<name>.md as subagent `sdd-one-<name>`: no pinned model (it inherits the
//     session's), the body as its system prompt, and each capability the Claude `tools:` line
//     lacks as a permission deny. `subagent` and `question` are always denied: a clean-context
//     helper returns a report, it neither fans out further nor talks to the user.
//
// Install: opencode plugin add github:ansimov-work/sdd-one
// No dependencies on purpose: `Plugin.define` from @opencode/plugin is the identity function,
// so a plain default export is the same plugin without an npm install step.

import { readdir, readFile } from "node:fs/promises"
import path from "node:path"
import { fileURLToPath } from "node:url"

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), "..")
const PREFIX = "sdd-one-"

// Claude tool names → the OpenCode permission action they grant; a missing tool → deny.
const CAPABILITIES = [
  ["edit", ["Write", "Edit"]],
  ["shell", ["Bash"]],
  ["webfetch", ["WebFetch"]],
  ["websearch", ["WebSearch"]],
]
const ALWAYS_DENIED = ["subagent", "question"]

/** Frontmatter scalars + folded `key: >` blocks, and the body after the closing `---`. */
export function splitFrontmatter(text) {
  if (!text.startsWith("---")) return { fm: {}, body: text }
  const end = text.indexOf("\n---", 3)
  if (end === -1) return { fm: {}, body: text }
  const fm = {}
  let folded = null
  for (const line of text.slice(3, end).split("\n")) {
    if (folded && /^\s/.test(line)) {
      fm[folded] = fm[folded] ? `${fm[folded]} ${line.trim()}` : line.trim()
      continue
    }
    folded = null
    const m = line.match(/^([\w-]+):\s*(.*)$/)
    if (!m) continue
    if ([">", "|", ">-", "|-"].includes(m[2])) {
      folded = m[1]
      fm[folded] = ""
    } else {
      fm[m[1]] = m[2]
    }
  }
  return { fm, body: text.slice(end + 4).replace(/^\r?\n/, "") }
}

/** The command-palette label: the description's first clause, kept short. */
function summary(description) {
  const first = (description || "").split(/ — |\. /)[0].replace(/\.$/, "")
  return first.length > 100 ? `${first.slice(0, 97).trimEnd()}…` : first
}

export async function loadSkills(root = ROOT) {
  const dir = path.join(root, "skills")
  const skills = []
  for (const entry of (await readdir(dir, { withFileTypes: true })).sort((a, b) => a.name.localeCompare(b.name))) {
    if (!entry.isDirectory()) continue
    const file = path.join(dir, entry.name, "SKILL.md")
    let text
    try {
      text = await readFile(file, "utf8")
    } catch {
      continue // _shared/ and any other non-skill directory
    }
    const { fm, body } = splitFrontmatter(text)
    const id = PREFIX + entry.name
    skills.push({ id, name: id, description: fm.description, path: file, content: body })
  }
  return skills
}

export async function loadAgents(root = ROOT) {
  const dir = path.join(root, "agents")
  const agents = []
  for (const file of (await readdir(dir)).filter((f) => f.endsWith(".md")).sort()) {
    const { fm, body } = splitFrontmatter(await readFile(path.join(dir, file), "utf8"))
    const tools = new Set((fm.tools || "").split(",").map((t) => t.trim()))
    const denied = CAPABILITIES.filter(([, needs]) => !needs.some((t) => tools.has(t)))
      .map(([action]) => action)
      .concat(ALWAYS_DENIED)
    agents.push({ id: PREFIX + (fm.name || path.basename(file, ".md")), description: fm.description, system: body.trim(), denied })
  }
  return agents
}

export default {
  id: "sdd-one",
  async setup(ctx) {
    const [skills, agents] = await Promise.all([loadSkills(), loadAgents()])

    await ctx.skill.transform((editor) => {
      for (const skill of skills) editor.add(skill)
    })

    await ctx.command.transform((editor) => {
      for (const skill of skills) {
        editor.add({
          name: skill.id,
          description: `sdd-one · ${summary(skill.description)}`,
          execute: async ({ sessionID, prompt, delivery }) => {
            await ctx.session.prompt({
              sessionID,
              text: prompt?.text?.trim() || `Run the ${skill.id} skill.`,
              skills: [{ id: skill.id }],
              delivery,
            })
          },
        })
      }
    })

    // AgentEditor has no add(); update() on an unknown id creates the agent (verified on
    // OpenCode 2.5.1). The host's default permissions come first, our denies after them —
    // the last matching rule wins.
    await ctx.agent.transform((editor) => {
      for (const agent of agents) {
        editor.update(agent.id, (info) => {
          info.mode = "subagent"
          info.description = agent.description
          info.system = agent.system
          info.permissions = [
            ...(info.permissions || []),
            ...agent.denied.map((action) => ({ action, resource: "*", effect: "deny" })),
          ]
        })
      }
    })
  },
}
