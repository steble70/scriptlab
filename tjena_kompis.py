#!/usr/bin/env python3
"""Post a weekly repository-maintenance report to a persistent GitHub issue."""

from __future__ import annotations

import json
import os
import re
import sys
from datetime import datetime, timedelta, timezone
from pathlib import Path
from urllib.error import HTTPError
from urllib.parse import urlencode
from urllib.request import Request, urlopen

REMINDER_TITLE = "Tjena kompis: weekly repository reminder"
STALE_AFTER = timedelta(days=14)
FAILED_RUN_WINDOW = timedelta(days=7)
SCAN_EXTENSIONS = {".py", ".ps1", ".md", ".yml", ".yaml", ".json", ".txt"}
SKIP_DIRS = {".git", ".venv", "venv", "__pycache__", "node_modules", ".ipynb_checkpoints"}
MARKER_PATTERN = re.compile(r"(?<![A-Za-z0-9_])(?:TODO|FIXME)(?![A-Za-z0-9_])")
COMMENT_PREFIX_PATTERN = re.compile(r"(?:#|//|--|;|/\*+|\*+|<!--)\s*$")


def is_marker_line(line: str) -> bool:
    """Return whether a line contains an actual TODO or FIXME marker."""
    match = MARKER_PATTERN.search(line)
    if not match:
        return False

    before = line[:match.start()]
    after = line[match.end():]
    if COMMENT_PREFIX_PATTERN.search(before):
        return True

    prefix = before.strip()
    return not prefix and (
        not after or after[0].isspace() or after[0] in ":;-"
    )


def github_request(method: str, path: str, payload: dict | None = None) -> dict | list:
    token = os.environ.get("GITHUB_TOKEN")
    if not token:
        raise RuntimeError("GITHUB_TOKEN is required")

    api_url = os.environ.get("GITHUB_API_URL", "https://api.github.com").rstrip("/")
    body = json.dumps(payload).encode("utf-8") if payload is not None else None
    request = Request(
        f"{api_url}{path}",
        data=body,
        method=method,
        headers={
            "Accept": "application/vnd.github+json",
            "Authorization": f"Bearer {token}",
            "X-GitHub-Api-Version": "2022-11-28",
            "User-Agent": "tjena-kompis-repository-reminder",
            **({"Content-Type": "application/json"} if body is not None else {}),
        },
    )
    try:
        with urlopen(request, timeout=30) as response:
            response_body = response.read()
    except HTTPError as error:
        details = error.read().decode("utf-8", errors="replace")
        raise RuntimeError(f"GitHub API returned HTTP {error.code}: {details}") from error

    return json.loads(response_body) if response_body else {}


def repository_name() -> str:
    repository = os.environ.get("GITHUB_REPOSITORY", "")
    if not re.fullmatch(r"[^/]+/[^/]+", repository):
        raise RuntimeError("GITHUB_REPOSITORY must be set to owner/repository")
    return repository


def list_pages(path: str, key: str | None = None) -> list[dict]:
    results: list[dict] = []
    for page in range(1, 11):
        separator = "&" if "?" in path else "?"
        query = urlencode({"per_page": 100, "page": page})
        response = github_request("GET", f"{path}{separator}{query}")
        items = response[key] if key else response
        if not isinstance(items, list):
            raise RuntimeError(f"Unexpected GitHub API response while reading {path}")
        results.extend(items)
        if len(items) < 100:
            return results
    raise RuntimeError(f"More than 1,000 records returned while reading {path}; refusing an incomplete report")


def parse_timestamp(value: str) -> datetime:
    return datetime.fromisoformat(value.replace("Z", "+00:00"))


def collect_stale_work() -> tuple[list[dict], list[dict]]:
    owner_repo = repository_name()
    cutoff = datetime.now(timezone.utc) - STALE_AFTER
    items = list_pages(f"/repos/{owner_repo}/issues?state=open")
    stale_issues = []
    stale_pull_requests = []
    for item in items:
        if parse_timestamp(item["updated_at"]) >= cutoff:
            continue
        target = stale_pull_requests if "pull_request" in item else stale_issues
        target.append(item)
    return stale_issues, stale_pull_requests


def collect_failed_runs() -> list[dict]:
    owner_repo = repository_name()
    cutoff = datetime.now(timezone.utc) - FAILED_RUN_WINDOW
    runs = list_pages(f"/repos/{owner_repo}/actions/runs", key="workflow_runs")
    return [
        run
        for run in runs
        if run.get("conclusion") == "failure"
        and parse_timestamp(run["created_at"]) >= cutoff
    ]


def collect_markers() -> tuple[int, list[str]]:
    root = Path.cwd()
    total = 0
    findings: list[str] = []
    for directory, subdirectories, filenames in os.walk(root):
        subdirectories[:] = [name for name in subdirectories if name not in SKIP_DIRS]
        for filename in filenames:
            path = Path(directory) / filename
            if path.suffix.lower() not in SCAN_EXTENSIONS or path.name == "tjena_kompis.py":
                continue
            if path.stat().st_size > 1_000_000:
                continue
            text = path.read_text(encoding="utf-8", errors="replace")
            for line_number, line in enumerate(text.splitlines(), start=1):
                if is_marker_line(line):
                    total += 1
                    if len(findings) < 30:
                        excerpt = line.strip()[:160]
                        findings.append(f"- `{path.relative_to(root).as_posix()}:{line_number}` — `{excerpt}`")
    return total, findings


def format_items(items: list[dict]) -> list[str]:
    return [
        f"- [#{item['number']} {item['title']}]({item['html_url']}) — last updated {item['updated_at'][:10]}"
        for item in items[:20]
    ]


def make_report(
    stale_issues: list[dict],
    stale_pull_requests: list[dict],
    failed_runs: list[dict],
    marker_count: int,
    markers: list[str],
) -> str:
    now = datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M UTC")
    lines = [f"## Tjena kompis — repository check ({now})", ""]
    lines.append(f"### Issues inactive for 14+ days ({len(stale_issues)})")
    lines.extend(format_items(stale_issues) or ["- None found."])
    lines.append("")
    lines.append(f"### Pull requests inactive for 14+ days ({len(stale_pull_requests)})")
    lines.extend(format_items(stale_pull_requests) or ["- None found."])
    lines.append("")
    lines.append(f"### Failed Actions runs from the last 7 days ({len(failed_runs)})")
    lines.extend(
        [
            f"- [{run['name']}]({run['html_url']}) — {run['created_at'][:10]}"
            for run in failed_runs[:20]
        ]
        or ["- None found."]
    )
    lines.append("")
    lines.append(f"### TODO/FIXME markers in source files ({marker_count})")
    lines.extend(markers or ["- None found."])
    if marker_count > len(markers):
        lines.append(f"- Showing the first {len(markers)} markers.")
    lines.append("")
    lines.append("This report is generated weekly; review the linked items and decide what to tackle next.")
    return "\n".join(lines)


def post_report(report: str) -> str:
    owner_repo = repository_name()
    open_issues = list_pages(f"/repos/{owner_repo}/issues?state=open")
    reminder = next(
        (
            issue
            for issue in open_issues
            if "pull_request" not in issue and issue.get("title") == REMINDER_TITLE
        ),
        None,
    )
    if reminder:
        result = github_request(
            "POST",
            f"/repos/{owner_repo}/issues/{reminder['number']}/comments",
            {"body": report},
        )
        return result["html_url"]

    owner = owner_repo.split("/", maxsplit=1)[0]
    result = github_request(
        "POST",
        f"/repos/{owner_repo}/issues",
        {"title": REMINDER_TITLE, "body": report, "assignees": [owner]},
    )
    return result["html_url"]


def main() -> int:
    stale_issues, stale_pull_requests = collect_stale_work()
    failed_runs = collect_failed_runs()
    marker_count, markers = collect_markers()
    report = make_report(
        stale_issues,
        stale_pull_requests,
        failed_runs,
        marker_count,
        markers,
    )
    issue_url = post_report(report)
    print(report)
    print(f"\nReminder posted: {issue_url}")
    return 0


if __name__ == "__main__":
    try:
        sys.exit(main())
    except Exception as error:
        print(f"tjena_kompis failed: {error}", file=sys.stderr)
        raise
