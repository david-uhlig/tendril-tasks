#!/usr/bin/env python3
"""Guards Gustwave's snapshots, conventions spec and component statuses
without waiting for the user. Each check either lets the change through or
refuses it with the reason, so a session, background job included, never
stalls on a permission prompt. The change still shows up in the PR diff, and
the Stop step lists it for the user.

Registered in .claude/settings.json for three events:

PreToolUse (Bash|Edit|Write|MultiEdit), refused before they run:
  - UPDATE_API_SNAPSHOTS / UPDATE_STYLE_SNAPSHOTS while no component source
    in the gem differs from origin/main: the rewrite could only make a failing
    spec pass (gems/gustwave/AGENTS.md: "Never update a snapshot just to make
    the spec pass");
  - hand edits of snapshot fixtures: they're generated;
  - edits of spec/components/conventions_spec.rb other than removing entries
    from known_violations or exceptions;
  - a changed @status, unless the user's last prompt asks for it (it mentions
    "status" or the new status by name).

PostToolUse (Bash), after a snapshot rewrite: tells Claude which rewritten
snapshots belong to a component whose source didn't change, unless shared
code (lib/, a module without a snapshot) changed too.

Stop: shows the user the branch's snapshot, @status and conventions spec
changes, once per state of them in a session. Never keeps Claude going.
"""
import hashlib
import json
import os
import re
import subprocess
import sys

GEM = "gems/gustwave"
COMPONENTS = f"{GEM}/app/components/"
SOURCE = [f"{GEM}/app", f"{GEM}/lib", f"{GEM}/lookbook/component_status.rb"]
SNAPSHOTS = {f"{GEM}/spec/fixtures/api_snapshots/": "API", f"{GEM}/spec/fixtures/style_snapshots/": "Style"}
CONVENTIONS = f"{GEM}/spec/components/conventions_spec.rb"

UPDATE = re.compile(r"\bUPDATE_(API|STYLE)_SNAPSHOTS\b")
FIXTURE = re.compile(r"/spec/fixtures/[^/]+_snapshots/")
STATUS = re.compile(r"@status[ \t]+([a-z]+)")
REGENERATE = (
    "Change the component, then regenerate: "
    "UPDATE_API_SNAPSHOTS=1 bundle exec rspec spec/components/api_snapshot_spec.rb for API snapshots, "
    "UPDATE_STYLE_SNAPSHOTS=1 with the component's spec for style snapshots (see Gustwave::Test::StyleSnapshots)."
)
ASK_LATER = "If you think it's needed, leave it and ask the user in your final message."


def git(cwd, *args):
    """stdout of a git command, or None if it failed."""
    try:
        out = subprocess.run(["git", "-C", cwd, *args], capture_output=True, text=True, timeout=10)
    except (OSError, subprocess.SubprocessError):
        return None
    return out.stdout.strip() if out.returncode == 0 else None


def repo_root(path):
    folder = path if os.path.isdir(path) else os.path.dirname(path)
    while folder and not os.path.isdir(folder):
        folder = os.path.dirname(folder)
    root = git(folder or ".", "rev-parse", "--show-toplevel")
    return root if root and os.path.isdir(os.path.join(root, GEM)) else None


def merge_base(root):
    return git(root, "merge-base", "origin/main", "HEAD") or "HEAD"


def changed(root, base, *paths):
    """Repository paths that differ from base, uncommitted and untracked included."""
    diff = git(root, "diff", "--name-only", base, "--", *paths) or ""
    new = git(root, "ls-files", "--others", "--exclude-standard", "--", *paths) or ""
    return set((diff + "\n" + new).split("\n")) - {""}


def statuses(text):
    return STATUS.findall(text or "")


def deny(reason):
    return {"hookSpecificOutput": {
        "hookEventName": "PreToolUse",
        "permissionDecision": "deny",
        "permissionDecisionReason": reason,
    }}


# --- Edits ----------------------------------------------------------------

def read(path):
    try:
        with open(path, encoding="utf-8") as f:
            return f.read()
    except OSError:
        return ""


def after_edit(tool, given, before):
    """The file's text after the edit, or None if the edit won't apply."""
    if tool == "Write":
        return given.get("content") or ""
    edits = given.get("edits") if tool == "MultiEdit" else [given]
    text = before
    for edit in edits or []:
        old, new = edit.get("old_string") or "", edit.get("new_string") or ""
        if not old or old not in text:
            return None
        text = text.replace(old, new) if edit.get("replace_all") else text.replace(old, new, 1)
    return text


HASHES = ("known_violations", "exceptions")
COMPONENT_OPEN = re.compile(r'^\s*"([^"]+)" => \{\s*$')
COMPONENT_CLOSE = re.compile(r"^\s*\},?\s*$")
ENTRY = re.compile(r'^\s*("(?:[^"\\]|\\.)*") => (.+?),?\s*$')


def conventions_lists(text):
    """(rest, entries) for the conventions spec: its text with the
    known_violations and exceptions literals cut out, and their entries as
    (hash, component, finding, value). None if a literal can't be read."""
    lines = text.split("\n")
    entries = set()
    for name in HASHES:
        start = next((i for i, line in enumerate(lines) if re.match(rf"^  {name} = \{{\}}?\s*$", line)), None)
        if start is None:
            return None
        if lines[start].rstrip().endswith("{}"):
            end = start
        else:
            end = next((i for i in range(start + 1, len(lines)) if lines[i] == "  }"), None)
            if end is None:
                return None
        component = None
        for line in lines[start + 1:end]:
            if not line.strip():
                continue
            if m := COMPONENT_OPEN.match(line):
                component = m.group(1)
            elif COMPONENT_CLOSE.match(line):
                component = None
            elif (m := ENTRY.match(line)) and component:
                entries.add((name, component, m.group(1), m.group(2)))
            else:
                return None
        lines[start:end + 1] = [f"  {name} = ..."]
    return "\n".join(lines), entries


def only_removes_entries(before, after):
    old, new = conventions_lists(before), conventions_lists(after)
    return bool(old and new) and old[0] == new[0] and new[1] <= old[1]


def last_human_prompt(transcript):
    """The text of the last prompt the user typed, from the transcript."""
    try:
        with open(transcript, encoding="utf-8") as f:
            lines = f.readlines()
    except (OSError, TypeError):
        return ""
    for line in reversed(lines):
        try:
            entry = json.loads(line)
        except ValueError:
            continue
        if entry.get("type") != "user" or (entry.get("origin") or {}).get("kind") != "human":
            continue
        content = (entry.get("message") or {}).get("content")
        if isinstance(content, str):
            return content
        if isinstance(content, list):
            return "\n".join(b.get("text", "") for b in content if isinstance(b, dict) and b.get("type") == "text")
    return ""


def status_asked(prompt, new):
    words = ["status"] + [s.removesuffix("d") for s in new]  # "deprecate" asks for deprecated too
    return any(re.search(rf"\b{re.escape(w)}", prompt, re.IGNORECASE) for w in words)


def check_edit(data, tool, given):
    path = given.get("file_path") or ""
    if FIXTURE.search(path):
        return deny(f"Snapshot fixtures are generated, don't edit them by hand. {REGENERATE}")
    if not path.endswith(".rb"):  # @status tags and the conventions spec are Ruby
        return None
    before = read(path)
    after = after_edit(tool, given, before)
    if after is None or after == before:
        return None
    if path.endswith(f"/{CONVENTIONS}") or path == CONVENTIONS:
        if not only_removes_entries(before, after):
            return deny(
                "This changes conventions_spec.rb beyond removing entries from known_violations or exceptions. "
                "Fix the finding instead, following the rule its message names: don't add a known violation or "
                f"an exception to make the spec pass. {ASK_LATER}"
            )
    old, new = statuses(before), statuses(after)
    if old and old != new:
        if not status_asked(last_human_prompt(data.get("transcript_path")), new):
            return deny(
                f"This changes a component's @status ({', '.join(old)} → {', '.join(new) or 'none'}). Status "
                f"changes follow docs/design.md's lifecycle and happen only when the user asks. {ASK_LATER}"
            )
    return None


# --- Snapshot rewrites ----------------------------------------------------

def check_rewrite(cwd):
    root = repo_root(cwd)
    if not root:
        return None
    if changed(root, merge_base(root), *SOURCE):
        return None
    return deny(
        "No component source in gems/gustwave differs from origin/main, so rewriting snapshots could only make "
        "a failing spec pass. Fix the cause instead: a snapshot changes only with an intended change to the "
        f"component. {ASK_LATER}"
    )


def snapshot_stem(path):
    for folder in SNAPSHOTS:
        if path.startswith(folder):
            return os.path.splitext(path[len(folder):])[0]
    return None


def unexplained_snapshots(root):
    """Changed snapshots whose component's source is unchanged, or [] if shared code changed."""
    base = merge_base(root)
    fixtures = sorted(p for p in changed(root, base, *SNAPSHOTS) if snapshot_stem(p))
    if not fixtures:
        return []
    # Every component with a snapshot, as its path below app/components without the extension
    tracked = (git(root, "ls-files", "--", *SNAPSHOTS) or "").split("\n")
    stems = {snapshot_stem(p) for p in tracked + fixtures} - {None}
    sources = changed(root, base, *SOURCE)

    def component(path):
        if not path.startswith(COMPONENTS):
            return None
        rest = path[len(COMPONENTS):]
        return next((s for s in stems if rest.startswith((f"{s}.", f"{s}/"))), None)

    if any(component(p) is None for p in sources):
        return []  # lib/, a base class or a module: it may explain any snapshot
    touched = {component(p) for p in sources}
    return [p for p in fixtures if snapshot_stem(p) not in touched]


def check_rewritten(data, cwd):
    root = repo_root(cwd)
    if not root:
        return 0
    state = load_state(root, data.get("session_id"))
    unexplained = [p for p in unexplained_snapshots(root) if p not in state.get("reported", [])]
    if not unexplained:
        return 0
    state["reported"] = state.get("reported", []) + unexplained
    save_state(root, data.get("session_id"), state)
    print(
        "These snapshots changed though their component's source didn't:\n  " + "\n  ".join(unexplained) +
        "\nIf a parent class or a slot's component explains it, say so in your final message. Otherwise "
        "restore them from origin/main and fix the cause: never update a snapshot just to make the spec pass.",
        file=sys.stderr,
    )
    return 2


# --- Stop summary ---------------------------------------------------------

def state_path(root, session):
    folder = os.path.join(git(root, "rev-parse", "--absolute-git-dir") or os.path.join(root, ".git"), "claude-hooks")
    os.makedirs(folder, exist_ok=True)
    return os.path.join(folder, f"gustwave-guard-{re.sub(r'[^A-Za-z0-9_-]', '_', session or 'unknown')}.json")


def load_state(root, session):
    try:
        with open(state_path(root, session)) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def save_state(root, session, state):
    with open(state_path(root, session), "w") as f:
        json.dump(state, f)


def review_notes(root):
    base = merge_base(root)
    notes = []
    for folder, kind in SNAPSHOTS.items():
        names = sorted(snapshot_stem(p) for p in changed(root, base, folder) if snapshot_stem(p))
        if names:
            notes.append(f"{kind} snapshots: {', '.join(n.removeprefix('gustwave/') for n in names)}")
    for path in sorted(changed(root, base, f"{GEM}/app")):
        if not path.endswith(".rb"):
            continue
        old = statuses(git(root, "show", f"{base}:{path}"))
        new = statuses(read(os.path.join(root, path)))
        if old and old != new:
            notes.append(f"@status of {path.removeprefix(COMPONENTS)}: {', '.join(old)} → {', '.join(new) or 'none'}")
    if changed(root, base, CONVENTIONS):
        notes.append("spec/components/conventions_spec.rb")
    return notes


def summarize(data, cwd):
    root = repo_root(cwd)
    if not root:
        return None
    notes = review_notes(root)
    digest = hashlib.sha1("\n".join(notes).encode()).hexdigest()
    state = load_state(root, data.get("session_id"))
    if not notes or state.get("summary") == digest:
        return None
    state["summary"] = digest
    save_state(root, data.get("session_id"), state)
    return {"systemMessage": "Gustwave changes to review on this branch:\n- " + "\n- ".join(notes)}


# --- Entry point ----------------------------------------------------------

def main():
    try:
        data = json.load(sys.stdin)
    except ValueError:
        return 0
    event, tool = data.get("hook_event_name"), data.get("tool_name")
    given = data.get("tool_input") or {}
    cwd = data.get("cwd") or os.getcwd()
    out = None
    if event == "PreToolUse":
        if tool == "Bash":
            if UPDATE.search(given.get("command") or ""):
                out = check_rewrite(cwd)
        elif tool in ("Edit", "Write", "MultiEdit"):
            out = check_edit(data, tool, given)
    elif event == "PostToolUse" and tool == "Bash":
        if UPDATE.search(given.get("command") or ""):
            return check_rewritten(data, cwd)
    elif event == "Stop":
        out = summarize(data, cwd)
    if out:
        print(json.dumps(out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
