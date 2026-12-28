#!/usr/bin/env python3
"""Validate the SDD Claude Code plugin.

Checks the plugin manifest + marketplace manifest agree on name / version / description,
that the version is semver, and that every triggering skill and agent carries the required
frontmatter. Run from the repo root:

    python3 scripts/validate_plugin.py

Exits non-zero on the first category of failures (CI gate). Prints one line per check.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SEMVER = re.compile(r"^\d+\.\d+\.\d+$")

errors: list[str] = []
checks = 0


def check(ok: bool, ok_msg: str, fail_msg: str) -> bool:
    global checks
    checks += 1
    if ok:
        print(f"  ok   {ok_msg}")
    else:
        print(f"  FAIL {fail_msg}")
        errors.append(fail_msg)
    return ok


def flat(path: Path) -> str:
    """Whitespace-normalised body, lowercased — for contract-phrase substring tests.

    A contract phrase like «stage-handoff block» is prose, so a writer is free to
    wrap it across a line. A raw substring test then fails on a purely typographic
    choice, which is exactly what turned the v2.1.0 release red. Collapse every run
    of whitespace to a single space before testing.
    """
    return " ".join(path.read_text().split()).lower()


def load_json(rel: str):
    path = ROOT / rel
    if not path.exists():
        errors.append(f"{rel} is missing")
        return None
    try:
        return json.loads(path.read_text())
    except json.JSONDecodeError as exc:
        errors.append(f"{rel} is not valid JSON: {exc}")
        return None


def read_frontmatter(path: Path) -> dict[str, str]:
    """Return the top-level scalar keys of a leading --- YAML frontmatter block."""
    text = path.read_text()
    if not text.startswith("---"):
        return {}
    end = text.find("\n---", 3)
    if end == -1:
        return {}
    block = text[3:end]
    fm: dict[str, str] = {}
    for line in block.splitlines():
        m = re.match(r"^([A-Za-z_][\w-]*):\s*(.*)$", line)
        if m:
            fm[m.group(1)] = m.group(2).strip()
    return fm


def work_type_rows(path: Path, heading: str) -> list[tuple[str, ...]]:
    """Data rows of the work-type table under `heading`, whitespace-normalised."""
    if not path.is_file():
        return []
    rows, inside = [], False
    for line in path.read_text(encoding="utf-8").splitlines():
        if line.startswith("## "):
            inside = line.strip() == heading
        elif inside and re.match(r"\|\s*\d+\s*\|", line):
            rows.append(tuple(" ".join(cell.split()) for cell in line.strip().strip("|").split("|")))
    return rows


def flow_name_rows(path: Path) -> dict[str, str]:
    """Flow name → the skill it follows, from the «Flow names» table of flows.md."""
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    section = re.search(r"^## Flow names$(.*?)^## ", text, re.M | re.S)
    return dict(re.findall(r"^\| `([a-z-]+)` \| `([a-z-]+)` \|", section.group(1), re.M)) if section else {}


def main() -> int:
    print("== manifests ==")
    plugin = load_json(".claude-plugin/plugin.json")
    market = load_json(".claude-plugin/marketplace.json")
    if plugin is None or market is None:
        for e in errors:
            print(f"  FAIL {e}")
        print(f"\nFAILED: {len(errors)} error(s)")
        return 1

    # --- plugin.json: name / version / description ---
    name = plugin.get("name", "")
    version = plugin.get("version", "")
    desc = plugin.get("description", "")
    check(name == "sdd-one", "plugin name is 'sdd-one'", f"plugin name is {name!r}, expected 'sdd-one'")
    check(bool(SEMVER.match(version)), f"plugin version {version!r} is semver", f"plugin version {version!r} is not semver X.Y.Z")
    check(len(desc) >= 50, f"plugin description present ({len(desc)} chars)", f"plugin description too short ({len(desc)} chars)")
    check(bool(plugin.get("license")), "plugin declares a license", "plugin.json has no license")
    auth = plugin.get("author")
    auth_name = auth if isinstance(auth, str) else (auth.get("name") if isinstance(auth, dict) else None)
    check(bool(auth_name), "plugin declares an author", "plugin.json has no author")

    # --- manifest schema FIELD TYPES (Claude Code's loader rejects wrong types) ---
    repo = plugin.get("repository")
    check(repo is None or isinstance(repo, str),
          "plugin repository is a string (or absent)",
          "plugin.json `repository` must be a STRING URL, not an object {type,url} — Claude Code's manifest schema rejects the object form")
    check(plugin.get("homepage") is None or isinstance(plugin.get("homepage"), str),
          "plugin homepage is a string (or absent)", "plugin.json `homepage` must be a string")
    check(auth is None or isinstance(auth, (str, dict)),
          "plugin author is a string or object (or absent)", "plugin.json `author` must be a string or object")

    # --- marketplace.json: agrees with plugin.json on name / version / description ---
    print("== marketplace ==")
    plugins = market.get("plugins", [])
    entry = next((p for p in plugins if p.get("name") == "sdd-one"), None)
    if check(entry is not None, "marketplace lists the 'sdd-one' plugin", "marketplace.json has no plugin named 'sdd-one'"):
        check(entry.get("version") == version,
              f"marketplace version matches plugin.json ({version})",
              f"marketplace version {entry.get('version')!r} != plugin.json {version!r}")
        check(bool(entry.get("description")), "marketplace entry has a description", "marketplace 'sdd-one' entry has no description")
        check(bool(entry.get("source")), "marketplace entry has a source", "marketplace 'sdd-one' entry has no source")

    # --- cross-tool manifests: the Codex + Cursor + OpenCode mirrors carry the same name + version ---
    # v1.9.0 ships .codex-plugin/ + .agents/plugins/ (Codex CLI) and .cursor-plugin/ (Cursor);
    # a version bump that misses one of them would silently publish a stale manifest.
    print("== cross-tool manifests ==")

    def load_tool_manifest(rel: str):
        path = ROOT / rel
        if not check(path.exists(), f"{rel} exists", f"{rel} is missing"):
            return None
        try:
            return json.loads(path.read_text())
        except json.JSONDecodeError as exc:
            check(False, "", f"{rel} is not valid JSON: {exc}")
            return None

    for rel in (".codex-plugin/plugin.json", ".cursor-plugin/plugin.json"):
        data = load_tool_manifest(rel)
        if data is None:
            continue
        check(data.get("name") == "sdd-one", f"{rel} name is 'sdd-one'",
              f"{rel} name is {data.get('name')!r}, expected 'sdd-one'")
        check(data.get("version") == version,
              f"{rel} version matches plugin.json ({version})",
              f"{rel} version {data.get('version')!r} != plugin.json {version!r}")

    codex_market = load_tool_manifest(".agents/plugins/marketplace.json")
    if codex_market is not None:
        check(codex_market.get("name") == "sdd-one",
              ".agents marketplace name is 'sdd-one'",
              f".agents marketplace name is {codex_market.get('name')!r}, expected 'sdd-one'")
        cm_entry = next((p for p in codex_market.get("plugins", []) if p.get("name") == "sdd-one"), None)
        check(cm_entry is not None and bool(cm_entry.get("source")),
              ".agents marketplace lists the 'sdd-one' plugin with a source",
              ".agents/plugins/marketplace.json has no 'sdd-one' plugin entry with a source")
        # Codex CANNOT install a plugin whose local path is the marketplace root: it strips `./`
        # and rejects the empty remainder (codex-rs marketplace.rs, resolve_local_plugin_source_path)
        # — the entry is silently skipped and the marketplace lists zero plugins. The self-marketplace
        # therefore must use the git `url` object form pointing back at this repo.
        cm_src = (cm_entry or {}).get("source")
        check(isinstance(cm_src, dict) and cm_src.get("source") == "url"
              and str(cm_src.get("url", "")).startswith("https://github.com/"),
              ".agents marketplace 'sdd-one' source is the git url form (root-local './' is uninstallable in codex)",
              f".agents marketplace 'sdd-one' source must be {{'source': 'url', 'url': 'https://github.com/…'}} — "
              f"codex silently skips a root-local './' plugin; got {cm_src!r}")

    # The OpenCode plugin's manifest is the root package.json (OpenCode has no plugin.json):
    # same name + version as the others, its entry file present, and `files` covering the
    # subtree the plugin reads at runtime — a git install packs only what `files` lists, and a
    # missing skills/_shared/ would break every relative link. Registration itself is checked
    # by scripts/check_opencode_plugin.mjs.
    oc_pkg = load_tool_manifest("package.json")
    if oc_pkg is not None:
        check(oc_pkg.get("name") == "sdd-one", "package.json name is 'sdd-one'",
              f"package.json name is {oc_pkg.get('name')!r}, expected 'sdd-one'")
        check(oc_pkg.get("version") == version,
              f"package.json version matches plugin.json ({version})",
              f"package.json version {oc_pkg.get('version')!r} != plugin.json {version!r}")
        oc_entry = (oc_pkg.get("exports") or {}).get(".")
        check(isinstance(oc_entry, str) and (ROOT / oc_entry).is_file(),
              f"package.json exports['.'] points at an existing file ({oc_entry})",
              f"package.json exports['.'] must name the OpenCode plugin entry file; got {oc_entry!r}")
        oc_files = set(oc_pkg.get("files") or [])
        missing = [d for d in ("skills/", "agents/", ".opencode-plugin/") if d not in oc_files]
        check(not missing, "package.json files covers skills/, agents/, .opencode-plugin/",
              f"package.json files is missing {missing} — a git install would leave them out")
        check(not oc_pkg.get("dependencies"), "package.json has no runtime dependencies",
              "package.json declares dependencies — the plugin is dependency-free on purpose "
              "(Plugin.define is the identity); adding one needs its license reviewed")

    installer = ROOT / "install.sh"
    check(installer.exists() and installer.read_text().startswith("#!/usr/bin/env bash"),
          "install.sh exists and is a bash script (#!/usr/bin/env bash)",
          "install.sh is missing or lacks the #!/usr/bin/env bash shebang")

    VALID_MODELS = {"haiku", "sonnet", "opus", "fable", "inherit"}
    VALID_EFFORTS = {"low", "medium", "high", "xhigh", "max"}
    agent_names = {p.stem for p in (ROOT / "agents").glob("*.md")}

    def parse_list(v: str) -> list[str]:
        v = v.strip()
        if v.startswith("[") and v.endswith("]"):
            v = v[1:-1]
        return [x.strip() for x in v.split(",") if x.strip()]

    def check_profile(label: str, fm: dict, require: bool, require_agents: bool = False):
        """Validate model/effort/agents attributes if present (required on skills)."""
        m, e = fm.get("model"), fm.get("effort")
        if require:
            check(m is not None, f"{label} declares model", f"{label} is missing the model attribute")
            check(e is not None, f"{label} declares effort", f"{label} is missing the effort attribute")
        if require_agents:
            check(fm.get("agents") is not None,
                  f"{label} declares agents",
                  f"{label} is missing the agents attribute (use `agents: []` when it spawns none)")
        if m is not None:
            check(m in VALID_MODELS or "-" in m or "." in m,
                  f"{label} model {m!r} is valid", f"{label} model {m!r} not in {sorted(VALID_MODELS)} or a full id")
        if e is not None:
            check(e in VALID_EFFORTS or e.isdigit(),
                  f"{label} effort {e!r} is valid", f"{label} effort {e!r} not in {sorted(VALID_EFFORTS)} or a number")
        ag = fm.get("agents")
        if ag is not None:
            for a in parse_list(ag):
                check(a in agent_names, f"{label} → agent '{a}' exists",
                      f"{label} references agent '{a}' with no agents/{a}.md")

    # --- skills: every trigger skill has name + description + model/effort/agents profile ---
    print("== skills ==")
    skills_dir = ROOT / "skills"
    for skill_md in sorted(skills_dir.glob("*/SKILL.md")):
        base = skill_md.parent.name
        if base == "_shared":
            check(False, "", "skills/_shared must not contain SKILL.md (it would register as a skill)")
            continue
        fm = read_frontmatter(skill_md)
        check(fm.get("name") == base,
              f"skill '{base}' has matching name frontmatter",
              f"skill '{base}': frontmatter name is {fm.get('name')!r}, expected {base!r}")
        check(len(fm.get("description", "")) >= 30 or "description" in _block_keys(skill_md),
              f"skill '{base}' has a description",
              f"skill '{base}' has no/short description")
        check_profile(f"skill '{base}'", fm, require=True, require_agents=True)
        # Skill frontmatter executes BEFORE any settings are read — a skill that pins an
        # entitlement-gated tier hard-fails at skill start for every account without that tier
        # (proven by the 1140b0c-era hard-fail). Judgment tier lives on the AGENTS + judgment_model.
        check(fm.get("model") not in ("opus", "fable"),
              f"skill '{base}' does not pin an entitlement-gated model tier",
              f"skill '{base}' frontmatter pins model: {fm.get('model')} — skill frontmatter runs "
              f"before settings, so accounts without that tier hard-fail; use `model: inherit` "
              f"(judgment quality belongs to the agents / judgment_model)")
    check((skills_dir / "_shared").is_dir() and not (skills_dir / "_shared" / "SKILL.md").exists(),
          "_shared is reference-only (no SKILL.md)",
          "_shared is missing or contains a SKILL.md")

    # --- agents: name + description ---
    print("== agents ==")
    for agent_md in sorted((ROOT / "agents").glob("*.md")):
        fm = read_frontmatter(agent_md)
        check(bool(fm.get("name")), f"agent '{agent_md.stem}' has a name", f"agent '{agent_md.name}' has no name frontmatter")
        check("description" in _block_keys(agent_md), f"agent '{agent_md.stem}' has a description", f"agent '{agent_md.name}' has no description")
        check_profile(f"agent '{agent_md.stem}'", fm, require=True)

    # === semantic + consistency invariants (the checks a human ran by hand each change) ===
    # The groups above check structure (manifests agree, frontmatter valid). These check the
    # conventions the plugin actually relies on: doc links resolve, the invocation form is right,
    # every stage ends with its handoff block, the surface taxonomy is single-source, and no
    # _shared/ file lost all its referrers. Structure passing != the conventions holding.
    skill_glob = sorted((ROOT / "skills").rglob("*.md"))
    skill_specs = sorted((ROOT / "skills").glob("*/SKILL.md"))
    doc_pool = skill_glob + sorted((ROOT / "agents").glob("*.md"))

    # --- skill count in prose: README + the 4 manifests state the REAL skill count ---
    # The "N atomic" phrase is marketing prose that silently rots when a skill is added;
    # every file that carries it must agree with the actual number of skills/*/SKILL.md.
    print("== skill count in prose ==")
    # Flow names (skills/bug → fix, …) only point to another skill, so the prose does not count them.
    flow_names = flow_name_rows(ROOT / "skills/_shared/flows.md")
    n_skills = len([s for s in skill_specs if s.parent.name not in flow_names])
    ATOMIC_RE = re.compile(r"\b(\d+) atomic")
    for rel in ("README.md", ".claude-plugin/plugin.json", ".claude-plugin/marketplace.json",
                ".codex-plugin/plugin.json", ".cursor-plugin/plugin.json"):
        counts = ATOMIC_RE.findall((ROOT / rel).read_text())
        check(bool(counts) and all(int(c) == n_skills for c in counts),
              f"{rel} states the real skill count ({n_skills} atomic)",
              f"{rel} must say '{n_skills} atomic …' to match the {n_skills} skills/*/SKILL.md that are not flow names "
              f"(found: {counts if counts else 'no `N atomic` phrase'})")

    # --- markdown relative links resolve (replaces the per-change manual link sweep) ---
    # Only *.md / dir targets are resolved (the doc cross-references). Skipped: http(s), #anchors,
    # any <placeholder> target, and the template-runtime paths that resolve ONLY inside a generated
    # spec-docs/features/<slug>/ folder (the skills/*/templates/ scaffolds link to those).
    print("== links ==")
    LINK_RE = re.compile(r"\[[^\]]*\]\(([^)]+)\)")
    LINK_ALLOW = {"./CONTEXT.md", "../spec.md", "../sad.md", "../data-model.md", "../tasks.json",
                  "../ux-flows.md", "../screens.md"}
    LINK_ALLOW_PREFIX = ("../contracts/", "../adr/", "./features/")
    link_files = sorted(set(skill_glob + sorted((ROOT / "agents").glob("*.md")) + [ROOT / "README.md"]))
    n_links = 0
    broken: list[str] = []
    for f in link_files:
        for m in LINK_RE.finditer(f.read_text()):
            target = m.group(1).strip()
            if target.startswith(("http://", "https://")) or target.startswith("#"):
                continue
            if "<" in target:                        # placeholder, e.g. spec-docs/features/<slug>/…
                continue
            path_part = target.split("#", 1)[0]
            if not path_part or not (path_part.endswith(".md") or path_part.endswith("/")):
                continue                             # only doc (*.md) + dir links are resolvable here
            if path_part in LINK_ALLOW or path_part.startswith(LINK_ALLOW_PREFIX):
                continue                             # template-runtime: resolves only in a feature folder
            n_links += 1
            if not (f.parent / path_part).exists():
                broken.append(f"{f.relative_to(ROOT)} → {target}")
    check(not broken,
          f"all {n_links} relative doc links resolve (template-runtime paths allowlisted)",
          "broken relative links (real *.md/dir target missing, not template-runtime):\n        "
          + "\n        ".join(broken))

    # --- invocation form: the namespaced /sdd-one:<name> only ---
    # The plugin ships skills (no commands/ dir), so Claude Code invokes them /sdd-one:<name> and
    # spawns agents as sdd-one:<name>. Rejected (they would route to the upstream `sdd` plugin or
    # to nothing): the old namespace /sdd:<name> or sdd:<agent>, and any hyphenated /sdd-<name> or
    # /sdd-one-<name>. A word char before the slash means a URL path (owner/sdd-one,
    # proof/sdd-notification-preferences), not an invocation — skipped.
    # We scan docs + the manifests (the v1.8.4 sweep missed plugin.json's description —
    # that gap stays closed).
    # One exception: OpenCode's and Copilot's file installs invoke skills as /sdd-one-<name>
    # (OpenCode: a command install.sh generates per skill; Copilot: the skill's own prefixed
    # name, since a skill is its slash command), so the hyphenated /sdd-one- form passes on a
    # line that names OpenCode or Copilot — and only that form; /sdd: and /sdd-<name> stay
    # stale on every line. (The Copilot *plugin* route is /sdd-one:<name>, same as Claude Code.)
    print("== invocation form ==")
    STALE_SLASH = re.compile(r"(?<![\w.-])/sdd(?::|-one-|-(?!one\b))")
    OPENCODE_SLASH = re.compile(r"(?<![\w.-])/sdd-one-")
    STALE_AGENT = re.compile(r"(?<![\w./-])sdd:[a-z<{]")
    form_files = link_files + [ROOT / ".claude-plugin" / "plugin.json", ROOT / ".claude-plugin" / "marketplace.json"]
    offenders: list[str] = []
    for f in sorted(set(form_files)):
        for i, line in enumerate(f.read_text().splitlines(), 1):
            slash = STALE_SLASH.search(line)
            if slash and ("opencode" in line.lower() or "copilot" in line.lower()):
                # drop the allowed OpenCode / Copilot form, then re-test the rest of the line
                slash = STALE_SLASH.search(OPENCODE_SLASH.sub("", line))
            if slash or STALE_AGENT.search(line):
                offenders.append(f"{f.relative_to(ROOT)}:{i}")
    check(not offenders,
          "invocation form is namespaced /sdd-one:<name> everywhere (no /sdd:, sdd:<agent> or hyphenated form)",
          "found a stale invocation form (use /sdd-one:<name> / sdd-one:<agent>) at: " + ", ".join(offenders))

    # --- every stage ends with the handoff block (the v1.8.1 output contract) ---
    # The phrase «stage-handoff block» is the contract wording every spine's final step uses;
    # a bare `handoff.md` substring (e.g. in a passing mention) is not enough to prove the
    # skill actually ends with the block.
    print("== handoff block ==")
    for skill_md in skill_specs:
        base = skill_md.parent.name
        check("stage-handoff block" in flat(skill_md),
              f"skill '{base}' emits the stage-handoff block (the literal phrase is present)",
              f"skill '{base}' SKILL.md never says 'stage-handoff block' — every stage must end with «emit the stage-handoff block per _shared/handoff.md»")

    # --- every skill verifies its own output (the structural self-check contract) ---
    # _shared/self-check.md defines the contract; every SKILL.md either runs a named checklist
    # or maps its heavy verifier (critic/reviewer/drift/mermaid/GATE) onto it — the literal
    # phrase «structural self-check» is the greppable evidence, same mechanism as the
    # stage-handoff check above.
    print("== structural self-check ==")
    for skill_md in skill_specs:
        base = skill_md.parent.name
        check("structural self-check" in flat(skill_md),
              f"skill '{base}' names its structural self-check",
              f"skill '{base}' SKILL.md never says 'structural self-check' — every skill must run "
              f"the checklist (or map its heavy verifier) per _shared/self-check.md")

    # --- skill dir names are BRE-safe (install.sh interpolates them into a sed pattern) ---
    print("== skill dir names ==")
    DIRNAME_RE = re.compile(r"^[a-z0-9-]+$")
    for skill_md in skill_specs:
        base = skill_md.parent.name
        check(bool(DIRNAME_RE.match(base)),
              f"skill dir '{base}' matches ^[a-z0-9-]+$",
              f"skill dir '{base}' must match ^[a-z0-9-]+$ — install.sh interpolates the dir name into a sed (BRE) pattern, so a dot/underscore/+ would break the rename pass")

    # --- cross-tool mechanism coverage: every Claude mechanism a spine uses is mapped ---
    # tool-adapters.md is the single Codex/Cursor mapping table; a spine that starts using a
    # new Claude-specific mechanism without a row there strands non-Claude users.
    print("== cross-tool mechanism coverage ==")
    adapters_text = (ROOT / "skills" / "_shared" / "tool-adapters.md").read_text()
    MECHANISMS = ["AskUserQuestion", "TeamCreate", "Workflow", "subagent_type", "/clear", "TaskCreate"]
    for mech in MECHANISMS:
        used_in = [s.parent.name for s in skill_specs if mech in s.read_text()]
        if not used_in:
            continue  # no spine uses it — nothing to map
        check(mech in adapters_text,
              f"mechanism '{mech}' (used by {len(used_in)} skill(s)) is mapped in tool-adapters.md",
              f"mechanism '{mech}' is used by {', '.join(sorted(used_in))} but has no row in _shared/tool-adapters.md — Codex/Cursor users get no mapping for it")

    # --- the surface taxonomy is single-source in _shared/surfaces.md (DRY) ---
    # The two canonical tables (the taxonomy + the per-skill gating table) live ONLY here; a SKILL.md
    # that copies a header row has duplicated the source of truth (surfaces.md's own discipline rule).
    print("== taxonomy single-source ==")
    surfaces_text = (ROOT / "skills" / "_shared" / "surfaces.md").read_text()
    TAXONOMY_ROWS = [
        "| Surface | `api` contract form |",             # the per-skill gating table
        "| Surface | What it is (the C4 container) |",    # the surface taxonomy table
    ]
    for row in TAXONOMY_ROWS:
        dups = [str(s.relative_to(ROOT)) for s in skill_specs if row in s.read_text()]
        check(row in surfaces_text and not dups,
              f"taxonomy row `{row} …` is single-source in _shared/surfaces.md",
              (f"taxonomy row `{row} …` is duplicated in a SKILL.md (must live only in _shared/surfaces.md): "
               + ", ".join(dups)) if dups
              else f"taxonomy row `{row} …` is missing from _shared/surfaces.md (did it move/rename?)")

    # --- the design-pipeline boundary stays declared in surfaces.md ---
    # v2.0.0 moved screen-level design into the design skills (ux-flows.md / screens.md);
    # surfaces.md carries the architecture ↔ design boundary (SAD keeps the UI-architecture
    # decision, the design skills keep the screens). If either mention drops, the boundary was
    # silently reverted to the pre-2.0 "no screen artifact" scope.
    print("== design-pipeline boundary ==")
    for token in ("screens.md", "ux-flows.md"):
        check(token in surfaces_text,
              f"_shared/surfaces.md names {token} (the design-pipeline boundary)",
              f"_shared/surfaces.md never mentions '{token}' — the architecture ↔ design boundary "
              f"(SAD keeps UI-architecture; screen-level design lives in the design skills' "
              f"artifacts) must stay declared there")

    # --- architecture-map template shape: the machine-readable keys survey fills ---
    # implement's command-detection cascade reads test_cmd/lint_cmd from the map frontmatter and
    # design/others key freshness off reflects_commit — the template must keep declaring them.
    print("== architecture-map template ==")
    amap = ROOT / "skills" / "survey" / "templates" / "architecture-map.md"
    amap_fm = _block_keys(amap)
    for key in ("test_cmd", "reflects_commit"):
        check(key in amap_fm,
              f"architecture-map template frontmatter declares `{key}`",
              f"skills/survey/templates/architecture-map.md frontmatter lost the `{key}` key — "
              f"command-detection / staleness checks read it")

    # --- model policy consistency: judgment_model is documented everywhere it matters ---
    # The judgment_model settings key (open value-set switch for the judgment agents) is defined in
    # the settings doc, consumed per agent-roster's precedence, and surfaced to users in the README —
    # if any file drops the mention, the policy silently forks. Both policy files must also carry
    # the "floor" rule (default-is-a-floor: never silently downgrade judgment below the session),
    # so the rule can't vanish from one of them.
    print("== model policy ==")
    for rel in ("skills/implement/references/settings.md", "skills/_shared/agent-roster.md",
                "README.md"):
        check("judgment_model" in (ROOT / rel).read_text(),
              f"{rel} documents judgment_model",
              f"{rel} never mentions 'judgment_model' — the settings doc, the roster policy and the README must all carry it")
    for rel in ("skills/implement/references/settings.md", "skills/_shared/agent-roster.md"):
        check("floor" in (ROOT / rel).read_text().lower(),
              f"{rel} carries the judgment_model floor rule",
              f"{rel} never says 'floor' — the default-is-a-floor rule (no silent judgment downgrade below the session) must stay in both policy files")

    # --- the route table is single-source in _shared/size-matrix.md + `.route` is threaded ---
    # The Routes table (quick/standard/full handoff behaviour) lives ONLY in size-matrix.md;
    # and the `.route` artifact must be named by the files that write/consume it — a rename or
    # a dropped mention silently reverts the pipeline to always-standard.
    print("== routes ==")
    size_matrix_text = (ROOT / "skills" / "_shared" / "size-matrix.md").read_text()
    ROUTE_HEADER = "| Route | Handoff behaviour at an optional stage |"
    route_dups = [str(s.relative_to(ROOT)) for s in skill_specs if ROUTE_HEADER in s.read_text()]
    check(ROUTE_HEADER in size_matrix_text and not route_dups,
          "route table is single-source in _shared/size-matrix.md",
          (f"route table header is duplicated in a SKILL.md (must live only in _shared/size-matrix.md): "
           + ", ".join(route_dups)) if route_dups
          else "route table header is missing from _shared/size-matrix.md (did it move/rename?)")
    for rel in ("skills/_shared/size-matrix.md", "skills/_shared/handoff.md",
                "skills/classify-size/SKILL.md", "skills/specify/SKILL.md"):
        check('.route' in (ROOT / rel).read_text(),
              f"{rel} mentions the .route artifact",
              f"{rel} never mentions '.route' — it writes or resolves the route and must name the artifact")

    # --- the settings file: one canon, one create-anchor, one editor ---
    # Three invariants that only prose holds up, so the validator holds them mechanically:
    # (1) the README's copy of the template agrees with the canon key-for-key — README trims the
    #     inline comments for width, so only key+value are compared, but a drifted DEFAULT there
    #     is a lie in the most-read file; (2) exactly the six pipeline skills + config carry the
    #     create step, identified by its bold anchor + a link to the canon — a seventh skill
    #     growing its own create step, or one of the six losing it, is the regression that made
    #     the file non-deterministic in the first place; (3) no file outside config/ offers to
    #     SAVE a value into the settings file — creating is many skills' job, changing values is
    #     config's alone, and that rule previously leaked (command-detection.md offered to save
    #     the cmd_* keys).
    print("== settings file invariants ==")
    canon_text = (ROOT / "skills" / "_shared" / "settings-file.md").read_text()

    def yaml_pairs(text: str) -> dict[str, str]:
        block = re.search(r"```yaml\n(.*?)```", text, re.S)
        if not block:
            return {}
        out = {}
        for line in block.group(1).splitlines():
            m = re.match(r"^([a-z_]+):\s*(.*?)\s*(?:#.*)?$", line)
            if m:
                out[m.group(1)] = m.group(2)
        return out

    canon_keys = yaml_pairs(canon_text[canon_text.index("## The documented frontmatter"):])
    readme_text = (ROOT / "README.md").read_text()
    readme_keys = yaml_pairs(readme_text[readme_text.index("### The settings file"):])
    drift = sorted(k for k in set(canon_keys) | set(readme_keys)
                   if canon_keys.get(k) != readme_keys.get(k))
    check(bool(canon_keys) and not drift,
          f"README's settings block matches the canon ({len(canon_keys)} keys, same defaults)",
          f"README.md's settings YAML has drifted from skills/_shared/settings-file.md on: "
          f"{', '.join(drift) if drift else '(no canon block found)'} — the README block must "
          f"carry the same keys and the same default values (comments may be trimmed for width)")

    CREATORS = ("interview", "survey", "roadmap", "scaffold", "specify", "implement", "config")
    CREATE_ANCHOR = "**ensure the settings file"
    for base in CREATORS:
        body = flat(ROOT / "skills" / base / "SKILL.md")
        check(CREATE_ANCHOR in body and "settings-file.md" in body,
              f"skill '{base}' carries the settings create step (anchor + canon link)",
              f"skill '{base}' lost the «**Ensure the settings file …**» step or its link to "
              f"_shared/settings-file.md — the file must be created deterministically by all "
              f"{len(CREATORS)} of {', '.join(CREATORS)}")
    strays = [s.parent.name for s in skill_specs
              if s.parent.name not in CREATORS and CREATE_ANCHOR in flat(s)]
    check(not strays,
          f"no skill outside the {len(CREATORS)} creators carries the create step",
          f"skill(s) {', '.join(strays)} grew their own settings create step — the step belongs to "
          f"{', '.join(CREATORS)} only; every other skill reads the file")

    SAVE_OFFER = re.compile(
        r"(offer to (save|write|persist|set)|save (them|it|these|the commands) to)[^\n]{0,60}sdd-one\.local\.md",
        re.I)
    editors = {ROOT / "skills" / "_shared" / "settings-file.md"}
    leaks = [str(f.relative_to(ROOT)) for f in doc_pool
             if f not in editors and "skills/config/" not in str(f) and SAVE_OFFER.search(f.read_text())]
    check(not leaks,
          "only config/ offers to save a value into .claude/sdd-one.local.md",
          f"{', '.join(leaks)} offers to save a value into .claude/sdd-one.local.md — changing values "
          f"belongs to the `config` skill alone; point the user at /sdd-one:config instead")

    # --- install.sh can still extract the settings template from the canon ---
    # install.sh writes .claude/sdd-one.local.md at install time (Codex/Cursor) by awk-extracting the
    # yaml block + the «What each key does» section OUT of _shared/settings-file.md, deliberately
    # keeping one copy of the template. That coupling is invisible: renaming a heading or adding a
    # second ```yaml block there would silently produce an empty/wrong settings file. So run the
    # installer's OWN awk programs here and assert they still yield both pieces.
    print("== install.sh settings extraction ==")
    canon = ROOT / "skills" / "_shared" / "settings-file.md"
    installer_text = (ROOT / "install.sh").read_text()
    progs = re.findall(r"\$\(awk '([^']+)' \"\$canon\"\)", installer_text)
    if check(len(progs) == 2,
             "install.sh carries the two awk extraction programs",
             f"install.sh must extract the settings template from _shared/settings-file.md with two "
             f"awk programs (found {len(progs)}) — did the extraction change shape?"):
        try:
            fm = subprocess.run(["awk", progs[0], str(canon)], capture_output=True, text=True, check=True).stdout
            body = subprocess.run(["awk", progs[1], str(canon)], capture_output=True, text=True, check=True).stdout
        except (OSError, subprocess.CalledProcessError) as exc:
            fm = body = ""
            check(False, "", f"running install.sh's awk extraction failed: {exc}")
        check("interview_depth:" in fm and "judgment_model:" in fm and fm.count(":") >= 24,
              f"install.sh extracts the full settings frontmatter ({len(fm.splitlines())} lines)",
              "install.sh's awk no longer extracts the documented frontmatter from "
              "_shared/settings-file.md — check the `## The documented frontmatter` heading and "
              "that it is still followed by exactly one ```yaml block")
        check(body.startswith("## What each key does") and "**`interview_depth`**" in body,
              f"install.sh extracts the «What each key does» body ({len(body.splitlines())} lines)",
              "install.sh's awk no longer extracts the «What each key does» section from "
              "_shared/settings-file.md — was the heading renamed or moved?")

    # --- no orphan in _shared/: every shared reference is pointed to by >=1 file ---
    print("== _shared no-orphan ==")
    for sf in sorted((ROOT / "skills" / "_shared").glob("*.md")):
        referrers = [p for p in doc_pool if p != sf and sf.name in p.read_text()]
        check(bool(referrers),
              f"_shared/{sf.name} is referenced by {len(referrers)} file(s)",
              f"_shared/{sf.name} is an orphan — nothing under skills/ or agents/ points to it")

    print("== README work types ==")
    source = work_type_rows(ROOT / "skills/_shared/flows.md", "## Work types")
    readme = work_type_rows(ROOT / "README.md", "## Start here")
    check(bool(source), "flows.md work-type table found", "flows.md work-type table not found")
    check(bool(readme), "README «Start here» table found", "README «Start here» work-type table not found")
    for i in range(max(len(source), len(readme))):
        want = source[i] if i < len(source) else None
        got = readme[i] if i < len(readme) else None
        check(want == got, f"README work type row {i + 1} equals flows.md",
              f"README work type row {i + 1} differs: flows.md has {want}, README has {got}")

    print("== flow catalogue ==")
    flows_path = ROOT / "skills/_shared/flows.md"
    flows_text = flows_path.read_text(encoding="utf-8") if flows_path.is_file() else ""
    menu = re.search(r"^## Menu$.*?^```\n(.*?)^```$", flows_text, re.M | re.S)
    want_menu = [f"{r[0]}. {r[1]} — {r[2]}" + ("" if r[3] == "available" else f" ({r[3]})")
                 for r in source if len(r) == 4]
    check(bool(menu) and menu.group(1).splitlines() == want_menu,
          "flows.md menu equals the work-type table",
          "flows.md «Menu» block differs from the «Work types» table")
    index = flows_text.partition("## Stage → flows index")[2]
    stages = re.findall(r"^\| `([a-z-]+)` \|", index, re.M)
    check(bool(stages), "flows.md stage index found", "flows.md stage → flows index not found")
    for name in stages:
        skill = ROOT / "skills" / name / "SKILL.md"
        text = skill.read_text(encoding="utf-8") if skill.is_file() else ""
        for anchor in ("work.md#entry-check", "work.md#record-step"):
            check(anchor in text, f"{name} links {anchor}", f"skills/{name}/SKILL.md does not link {anchor}")

    # --- flow names: a type with a flow starts by its name; the name copies no rule and no profile drifts ---
    print("== flow names ==")
    check(bool(flow_names), "flows.md flow-name table found", "flows.md «Flow names» table not found")
    for row in (r for r in source if len(r) == 4):
        has_skill = (ROOT / "skills" / row[1] / "SKILL.md").is_file()
        check(has_skill == (row[3] == "available"),
              f"work type '{row[1]}' has a skill of its name exactly when its flow is available",
              f"work type '{row[1]}' is «{row[3]}» but skills/{row[1]}/SKILL.md "
              f"{'exists' if has_skill else 'is missing'}")
    start_by_name = (ROOT / "README.md").read_text(encoding="utf-8").partition("### Start by name\n")[2].partition("\n### ")[0]
    direct_pick = re.search(r"^- \*\*Direct pick\*\*.*?(?=^- )",
                            (ROOT / "skills/start/SKILL.md").read_text(encoding="utf-8"), re.M | re.S)
    for row in (r for r in source if len(r) == 4 and r[3] == "available"):
        check(f"| `/sdd-one:{row[1]} " in start_by_name, f"README «Start by name» lists '{row[1]}'",
              f"README «Start by name» has no row for /sdd-one:{row[1]}")
        check(row[1] in flow_names or f"- **Stages:** `{row[1]}`\n" in flows_text,
              f"'{row[1]}' is in the «Flow names» table or is its flow's only stage",
              f"'{row[1]}' is neither in the «Flow names» table of flows.md nor the only stage of its flow")
    for name, target in flow_names.items():
        if target == "start":
            check(bool(direct_pick) and f"`{name}`" in direct_pick.group(0), f"start takes '{name}' as a direct pick",
                  f"skills/start/SKILL.md «Direct pick» does not name '{name}'")
        spec, target_spec = (ROOT / "skills" / n / "SKILL.md" for n in (name, target))
        if not check(spec.is_file() and target_spec.is_file(), f"flow name '{name}' and its skill '{target}' exist",
                     f"flow name '{name}' → '{target}': skills/{name}/SKILL.md or skills/{target}/SKILL.md is missing"):
            continue
        check(f"(../{target}/SKILL.md)" in spec.read_text(encoding="utf-8"),
              f"flow name '{name}' links '{target}'", f"skills/{name}/SKILL.md does not link ../{target}/SKILL.md")
        fm, target_fm = read_frontmatter(spec), read_frontmatter(target_spec)
        differ = [k for k in ("model", "effort", "agents") if fm.get(k) != target_fm.get(k)]
        check(not differ, f"flow name '{name}' has the profile of '{target}'",
              f"skills/{name}/SKILL.md differs from skills/{target}/SKILL.md in: {', '.join(differ)}")

    print("== flow diagram ==")
    svg_path = ROOT / "assets/flows.svg"
    svg = svg_path.read_text(encoding="utf-8") if svg_path.is_file() else ""
    blocks = re.findall(r"^### `([a-z-]+)` flow$.*?^- \*\*Stages:\*\* (.*?)$", flows_text, re.M | re.S)
    check(bool(blocks), "flows.md stage lines found", "flows.md has no «Stages» lines")
    for flow, line in blocks:
        want = [(n, bool(o)) for n, o in re.findall(r"`([a-z-]+)`( \(optional\))?", line)]
        group = re.search(rf'<g id="flow-{flow}">(.*?)</g>', svg, re.S)
        got = [(n, kind == "opt") for kind, n in re.findall(
            r'<rect class="(bb|opt)"[^>]*/>\s*<text[^>]*>([a-z-]+)</text>', group.group(1) if group else "")]
        check(want == got, f"assets/flows.svg «{flow}» stages equal flows.md",
              f"assets/flows.svg «{flow}» differs: flows.md has {want}, the diagram has {got}")

    # --- run rules: a rule the short flows share is written once (bug-flow AC-16) ---
    print("== run rules ==")
    wrong = repeated_rules_self_test()
    check(not wrong, "repeated-heading scan catches a planted repeat",
          "repeated-heading scan self-test failed for: " + ", ".join(wrong))
    if check((ROOT / SHARED_RULES).is_file(), f"{SHARED_RULES} exists", f"missing {SHARED_RULES}"):
        repeated = repeated_rules()
        check(not repeated, "no shared run rule is repeated in a skill's own rules",
              "heading of the shared run rules repeated — write the rule once:\n"
              + "\n".join(f"       {hit}" for hit in repeated))

    wrong = unfilled_points_self_test()
    check(not wrong, "supplied-point scan catches a planted gap",
          "supplied-point scan self-test failed for: " + ", ".join(wrong))
    unfilled = unfilled_points()
    check(not unfilled, "every skill fills in every point of the shared run rules",
          "a point the shared run rules leave to the skill is not filled in:\n"
          + "\n".join(f"       {hit}" for hit in unfilled))

    wrong = missing_record_sections_self_test()
    check(not wrong, "record-section scan catches a planted gap",
          "record-section scan self-test failed for: " + ", ".join(wrong))
    missing = missing_record_sections()
    check(not missing, "the task, bug and refactor record templates have the sections the run rules read",
          "record template lacks a section the shared run rules read:\n"
          + "\n".join(f"       {hit}" for hit in missing))

    wrong = hash_line_gaps_self_test()
    check(not wrong, "hash-line scan catches a planted gap",
          "hash-line scan self-test failed for: " + ", ".join(wrong))
    gaps = hash_line_gaps()
    check(not gaps, "every section a hash line covers is in the skill's record template",
          "hash lines and record template disagree:\n" + "\n".join(f"       {hit}" for hit in gaps))

    rules_file, helper_file = ROOT / SHARED_RULES, ROOT / EVAL_HASHES
    if check(rules_file.is_file() and helper_file.is_file(), f"{EVAL_HASHES} exists",
             f"missing {SHARED_RULES} or {EVAL_HASHES}"):
        rules_text, helper_text = (f.read_text(encoding="utf-8") for f in (rules_file, helper_file))
        lines = hash_lines(SKILL_RULES[1])
        drift = eval_hash_drift(rules_text, helper_text, lines)
        check(not drift, "the eval helper hashes a bug record like the run rules",
              f"the eval helper and the run rules hash differently: {drift}")
        check(bool(eval_hash_drift(rules_text, helper_text.replace("1,12", "1,10"), lines)),
              "hash comparison catches a planted difference",
              "hash comparison self-test failed: a shorter hash in the eval helper was not noticed")

    # --- pipeline documents live under spec-docs/: no old-root path left in plugin text ---
    print("== document root ==")
    wrong = old_root_self_test()
    check(not wrong, "old-root scan catches planted leftovers",
          "old-root scan self-test failed for: " + ", ".join(wrong))
    leftovers = old_root_leftovers()
    check(not leftovers,
          "no old-root pipeline path outside the allowlist",
          "old document root still named — pipeline documents live under spec-docs/:\n" + "\n".join(f"       {hit}" for hit in leftovers))

    print()
    if errors:
        print(f"FAILED: {len(errors)} error(s) out of {checks} checks")
        return 1
    print(f"PASSED: {checks} checks")
    return 0


# A catalogue location under a previous root (`docs/` before 4.0, `agent-docs/` in 4.0–4.1), or the
# bare root itself. `spec-docs/…` never matches, nor does a developer's private `.agent-docs/`, nor any
# other `docs/<name>`: that is a document the developer wrote.
OLD_ROOT = re.compile(
    r"(?<![\w.-])(?:agent-)?docs/(?:(?:roadmap|idea-brief|architecture-map|design-system)\.md"
    r"|(?:adr|features|work)(?![\w-])|(?![\w.]))")
# The only places that must name a previous root (spec agent-docs-root AC-08, rename-docs-root AC-05):
# whole files, plus the README upgrade section and the glossary's document-root entry.
OLD_ROOT_ALLOWED = ("scripts/validate_plugin.py",)
OLD_ROOT_ALLOWED_SECTION = {"README.md": "### Coming from 4.x"}
OLD_ROOT_ALLOWED_LINE = {"CONTEXT.md": "- document root — "}


def old_root_leftovers(root: Path = ROOT) -> list[str]:
    """Every old-root pipeline path in plugin text or in plugin file paths, outside the allowlist."""
    files = [f for d in ("skills", "agents", "evals", "scripts") for f in sorted((root / d).rglob("*"))]
    hits = []
    extra = [root / "README.md", root / "CONTRIBUTING.md", root / "CONTEXT.md", root / "package.json"] + sorted(
        f for d in (".claude-plugin", ".codex-plugin", ".cursor-plugin", ".copilot-plugin", ".opencode-plugin")
        if (root / d).is_dir() for f in (root / d).rglob("*")) + sorted((root / "assets").rglob("*.svg"))
    for f in files + extra:
        rel = f.relative_to(root).as_posix()
        if not f.is_file() or "__pycache__" in rel or rel.startswith(OLD_ROOT_ALLOWED):
            continue
        if OLD_ROOT.search(rel):
            hits.append(f"{rel}: file sits under the old root")
        try:
            lines = f.read_text(encoding="utf-8").splitlines()
        except (OSError, UnicodeDecodeError):
            continue  # binary or unreadable: not plugin text
        in_section = False
        for n, line in enumerate(lines, 1):
            if line.startswith("#"):
                in_section = line.strip() == OLD_ROOT_ALLOWED_SECTION.get(rel)
            if in_section or line.startswith(OLD_ROOT_ALLOWED_LINE.get(rel, "\0")):
                continue
            hits += [f"{rel}:{n}: {m.group(0)}" for m in OLD_ROOT.finditer(line)]
    return hits


def old_root_self_test() -> list[str]:
    """Plant leftovers in a throwaway tree; return the cases the scan gets wrong."""
    planted = {  # relative path: (content, must be reported)
        "skills/a/SKILL.md": ("see docs/roadmap.md", True),
        "agents/b.md": ("docs/work/x", True),
        "assets/c.svg": ("<text>docs/idea-brief.md</text>", True),
        "evals/s/fixture/docs/features/a/spec.md": ("clean", True),
        "skills/ok/SKILL.md": ("spec-docs/roadmap.md and docs/architecture.md", False),
        "README.md": ("docs/roadmap.md", True),
        "scripts/validate_plugin.py": ("docs/roadmap.md", False),
        "skills/c/SKILL.md": ("see agent-docs/roadmap.md", True),
        "agents/d.md": ("agent-docs/work/x", True),
        "evals/t/fixture/agent-docs/features/a/spec.md": ("clean", True),
        "skills/private/SKILL.md": ("notes in .agent-docs/ and the agent-docs-root slug", False),
        "CONTEXT.md": ("- document root — `spec-docs/`; earlier `agent-docs/` and `docs/`", False),
        "CONTRIBUTING.md": ("### Coming from 4.x\nrename agent-docs/ by hand", True),
    }
    with tempfile.TemporaryDirectory() as tmp:
        for rel, (content, _) in planted.items():
            path = Path(tmp) / rel
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(content, encoding="utf-8")
        hits = old_root_leftovers(Path(tmp))
    reported = {hit.split(":")[0] for hit in hits}
    wrong = [rel for rel, (_, expected) in planted.items() if (rel in reported) != expected]
    return wrong


# The run rules shared by the short flows, and the file each skill keeps for its differences.
SHARED_RULES = "skills/_shared/run-rules.md"
SKILL_RULES = ("skills/task/references/task-rules.md", "skills/fix/references/bug-rules.md",
               "skills/refactor/references/refactor-rules.md")


def repeated_rules(root: Path = ROOT) -> list[str]:
    """`file: heading` for every `## ` heading of the shared run rules that a skill's own rules repeat.

    A missing file has no headings here; `hash_line_gaps` reports it.
    """
    def headings(rel: str) -> list[str]:
        path = root / rel
        text = path.read_text(encoding="utf-8") if path.is_file() else ""
        return [h.strip() for h in re.findall(r"^## (.+)$", text, re.M)]

    shared = {h.lower() for h in headings(SHARED_RULES)}
    return [f"{rel}: {h}" for rel in SKILL_RULES for h in headings(rel) if h.lower() in shared]


def repeated_rules_self_test() -> list[str]:
    """Plant a repeated heading in a throwaway tree; return the cases the scan gets wrong."""
    shared = "# Rules\n\n## Masking\n\n## Hashes\n\n### Detail\n"
    task, fix, refactor = SKILL_RULES
    cases = {  # name: (planted files, expected hits)
        "repeat": ({SHARED_RULES: shared, task: "## Splits\n\n## Hashes\n", fix: "## Masking\n"},
                   [f"{task}: Hashes", f"{fix}: Masking"]),
        "repeat in refactor": ({SHARED_RULES: shared, refactor: "## Parts\n\n## Masking\n"},
                               [f"{refactor}: Masking"]),
        "own headings only": ({SHARED_RULES: shared, task: "## Splits\n\n### Detail\n",
                               refactor: "## Parts\n"}, []),
        "no delta file": ({SHARED_RULES: shared}, []),
    }
    wrong = []
    for name, (files, expected) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            for rel, content in files.items():
                path = Path(tmp) / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")
            if repeated_rules(Path(tmp)) != expected:
                wrong.append(name)
    return wrong


def supplied_points(rel: str, heading: str, root: Path = ROOT) -> dict[str, str]:
    """Point -> text of the two-column table in the first section whose heading matches; {} when there is none."""
    path = root / rel
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    section = re.search(rf"^## {heading}$(.*?)(?=^## |\Z)", text, re.M | re.S)
    rows = re.findall(r"^\|([^|\n]+)\|(.*)\|[ \t]*$", section.group(1), re.M) if section else []
    return {point.strip(): value.strip() for point, value in rows[2:]}  # without the header and its rule


def unfilled_points(root: Path = ROOT) -> list[str]:
    """`file: point` for every point of the shared table that a skill's own rules leave out or leave empty."""
    points = supplied_points(SHARED_RULES, "What the skill supplies", root)
    if not points:
        return [f"{SHARED_RULES}: no table of points"]
    hits = []
    for rel in SKILL_RULES:
        values = supplied_points(rel, r"What [a-z-]+ supplies", root)
        hits += [f"{rel}: {point}" for point in points if not values.get(point)]
    return hits


def unfilled_points_self_test() -> list[str]:
    """Plant tables of points in a throwaway tree; return the cases the scan gets wrong."""
    task, fix, refactor = SKILL_RULES
    good = {
        SHARED_RULES: "## What the skill supplies\n\n| Point | What it is |\n|---|---|\n"
                      "| Command | how it starts |\n| Late check | on `base` |\n\n## Names\n",
        task: "## What task supplies\n\n| Point | Value |\n|---|---|\n| Command | `a` |\n| Late check | fails |\n",
        fix: "## What fix supplies\n\n| Point | Value |\n|---|---|\n| Command | `b` |\n| Late check | fails |\n",
        refactor: "## What refactor supplies\n\n| Point | Value |\n|---|---|\n| Command | `c` |\n"
                  "| Late check | fails |\n",
    }
    row = "| Late check | fails |\n"
    cases = {  # name: (changed files, None = left out; expected hits)
        "complete": ({}, []),
        "missing row": ({task: good[task].replace(row, "")}, [f"{task}: Late check"]),
        "empty value": ({fix: good[fix].replace(row, "| Late check | |\n")}, [f"{fix}: Late check"]),
        "row in another section": ({task: good[task].replace(row, "\n## Other\n\n" + row)}, [f"{task}: Late check"]),
        "no rules file": ({fix: None}, [f"{fix}: Command", f"{fix}: Late check"]),
        "missing row in refactor": ({refactor: good[refactor].replace(row, "")}, [f"{refactor}: Late check"]),
        "no refactor rules file": ({refactor: None}, [f"{refactor}: Command", f"{refactor}: Late check"]),
        "no shared table": ({SHARED_RULES: "## Names\n"}, [f"{SHARED_RULES}: no table of points"]),
    }
    wrong = []
    for name, (changes, expected) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            for rel, content in {**good, **changes}.items():
                if content is None:
                    continue
                path = Path(tmp) / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")
            if unfilled_points(Path(tmp)) != expected:
                wrong.append(name)
    return wrong


# The record templates of the short flows, in the order of SKILL_RULES, and the sections the shared run
# rules read in all of them.
RECORD_TEMPLATES = ("skills/task/templates/task.md", "skills/fix/templates/bug.md",
                    "skills/refactor/templates/refactor.md")
RECORD_SECTIONS = ("## Files", "## Steps", "## Review rounds")


def missing_record_sections(root: Path = ROOT) -> list[str]:
    """`file: heading` for every shared section a record template lacks; a missing template lacks all."""
    hits = []
    for rel in RECORD_TEMPLATES:
        path = root / rel
        lines = path.read_text(encoding="utf-8").splitlines() if path.is_file() else []
        hits += [f"{rel}: {heading}" for heading in RECORD_SECTIONS if heading not in lines]
    return hits


def missing_record_sections_self_test() -> list[str]:
    """Plant record templates in a throwaway tree; return the cases the scan gets wrong."""
    task, bug, refactor = RECORD_TEMPLATES
    full = "# Record\n\n## Files\n\n## Steps\n\n## Review rounds\n"
    cases = {  # name: (planted files, expected hits)
        "complete": ({task: full, bug: full, refactor: full}, []),
        "renamed section": ({task: full, bug: full.replace("## Steps", "## Steps taken"), refactor: full},
                            [f"{bug}: ## Steps"]),
        "no template": ({task: full, refactor: full}, [f"{bug}: {heading}" for heading in RECORD_SECTIONS]),
        "renamed section in refactor": ({task: full, bug: full,
                                         refactor: full.replace("## Files", "## Changed files")},
                                        [f"{refactor}: ## Files"]),
        "no refactor template": ({task: full, bug: full},
                                 [f"{refactor}: {heading}" for heading in RECORD_SECTIONS]),
    }
    wrong = []
    for name, (files, expected) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            for rel, content in files.items():
                path = Path(tmp) / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")
            if missing_record_sections(Path(tmp)) != expected:
                wrong.append(name)
    return wrong


def hash_lines(rel: str, root: Path = ROOT) -> dict[str, str]:
    """`<line>` -> `<sections>` of the hash command, as a skill's own rules state them; {} when unreadable."""
    path = root / rel
    text = path.read_text(encoding="utf-8") if path.is_file() else ""
    table = re.search(r"^\*\*Hash lines\*\*.*?(?=^## |\Z)", text, re.M | re.S)
    rows = re.findall(r"^\| `([a-z]+)` \| `([^`]+)` \|", table.group(0), re.M) if table else []
    return dict(rows or re.findall(r"`<line>` is `([a-z]+)` and `<sections>` is\s+`([^`]+)`", text))


def hash_line_gaps(root: Path = ROOT) -> list[str]:
    """Rules files without hash lines, and hashed sections that the skill's record template lacks.

    A renamed section would hash as empty input, so a changed record would look unchanged.
    """
    hits = []
    for rules, template in zip(SKILL_RULES, RECORD_TEMPLATES):
        lines = hash_lines(rules, root)
        if not lines:
            hits.append(f"{rules}: missing, or names no hash lines")
        path = root / template
        headings = path.read_text(encoding="utf-8").splitlines() if path.is_file() else []
        hits += [f"{template}: ## {section} (hash line `{name}`)" for name, sections in lines.items()
                 for section in sections.split("|") if f"## {section}" not in headings]
    return hits


def hash_line_gaps_self_test() -> list[str]:
    """Plant rules and templates in a throwaway tree; return the cases the scan gets wrong."""
    task, bug, refactor = RECORD_TEMPLATES
    task_rules, bug_rules, refactor_rules = SKILL_RULES
    good = {
        task_rules: "`<line>` is `record` and `<sections>` is\n`Goal|Criteria`.\n",
        bug_rules: "**Hash lines**:\n\n| `<line>` | `<sections>` |\n|---|---|\n| `check` | `Named check` | red |\n",
        task: "## Goal\n\n## Criteria\n",
        bug: "## Named check\n",
        refactor_rules: "`<line>` is `record` and `<sections>` is\n`Goal|Parts`.\n",
        refactor: "## Goal\n\n## Parts\n",
    }
    cases = {  # name: (changed files, None = left out; expected hits)
        "complete": ({}, []),
        "renamed section": ({task: "## Goal\n\n## Criterion\n"}, [f"{task}: ## Criteria (hash line `record`)"]),
        "no rules file": ({bug_rules: None}, [f"{bug_rules}: missing, or names no hash lines"]),
        "no hash lines": ({bug_rules: "## Rules\n"}, [f"{bug_rules}: missing, or names no hash lines"]),
        "renamed section in refactor": ({refactor: "## Goal\n\n## Part\n"},
                                        [f"{refactor}: ## Parts (hash line `record`)"]),
        "no refactor rules file": ({refactor_rules: None},
                                   [f"{refactor_rules}: missing, or names no hash lines"]),
        "no refactor template": ({refactor: None}, [f"{refactor}: ## Goal (hash line `record`)",
                                                    f"{refactor}: ## Parts (hash line `record`)"]),
    }
    wrong = []
    for name, (changes, expected) in cases.items():
        with tempfile.TemporaryDirectory() as tmp:
            for rel, content in {**good, **changes}.items():
                if content is None:
                    continue
                path = Path(tmp) / rel
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(content, encoding="utf-8")
            if hash_line_gaps(Path(tmp)) != expected:
                wrong.append(name)
    return wrong


# The eval fixtures compute the hashes of a placed bug record themselves. Both sides run on this record
# and must print the same.
EVAL_HASHES = "evals/lib/bug-record.sh"
SAMPLE_RECORD = """# Bug: sample

## Reproduction

Doing X, expected Y, got Z.

## Diagnosis

- Cause: `a.sh:1`
{named_check}
## Files

- `a b.sh` — code
- `gone.sh` — test

## Steps

- [ ] reproduce
"""


def eval_hash_drift(rules_text: str, helper_text: str, lines: dict[str, str]) -> str:
    """Why the eval helper and the hash command of the run rules disagree; "" when they agree."""
    block = re.search(r"^```bash\nrecord=.*?\n(awk .*?\"<line>\"\}')\n(.*?)^```$", rules_text, re.M | re.S)
    if not block:
        return f"no hash command found in {SHARED_RULES}"
    section_cmd, files_cmd = block.groups()
    command = "\n".join([section_cmd.replace("<sections>", sections).replace("<line>", name)
                         for name, sections in lines.items()] + [files_cmd])
    for named_check in ("", "\n## Named check\n\n- Check: x\n"):
        with tempfile.TemporaryDirectory() as tmp:
            (Path(tmp) / "record.md").write_text(SAMPLE_RECORD.format(named_check=named_check), encoding="utf-8")
            (Path(tmp) / "a b.sh").write_text("echo 1\n", encoding="utf-8")
            (Path(tmp) / "helper.sh").write_text(helper_text, encoding="utf-8")
            outputs = []
            for script in (f"record=record.md\n{command}", ". ./helper.sh; record_hashes record.md"):
                try:
                    run = subprocess.run(["bash", "-c", script], cwd=tmp, capture_output=True, text=True)
                except OSError as exc:
                    return f"cannot run the hash command: {exc}"
                outputs.append(run.stdout)
                if run.returncode or run.stderr:
                    return f"the hash command failed: {run.stderr.strip()}"
            if len(outputs[0].splitlines()) != len(lines) + 2:
                return f"{SHARED_RULES} prints an unexpected number of lines: {outputs[0]!r}"
            if outputs[0] != outputs[1]:
                return f"{SHARED_RULES} prints {outputs[0]!r}, {EVAL_HASHES} prints {outputs[1]!r}"
    return ""


def _block_keys(path: Path) -> set[str]:
    """Keys present in the frontmatter, including multi-line (folded) ones like `description: >`."""
    text = path.read_text()
    if not text.startswith("---"):
        return set()
    end = text.find("\n---", 3)
    block = text[3:end] if end != -1 else ""
    return {m.group(1) for m in re.finditer(r"^([A-Za-z_][\w-]*):", block, re.M)}


if __name__ == "__main__":
    sys.exit(main())
