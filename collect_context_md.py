#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
collect_context_md_v4.py

用途：
    根据 JSON 清单，从 Godot 项目中收集指定文件、目录树、glob 匹配文件、关键词命中，
    生成一个 Markdown 上下文包，方便发给 ChatGPT / Codex 阅读。

v4 修复点：
    1. 完全不使用 pathlib.Path.glob / rglob 处理 **/*。
    2. include_globs 使用 os.walk 扫描真实文件，再用 fnmatch 匹配。
    3. 避免 Windows 将 ** 当作真实目录解析导致 WinError 123。
    4. 支持中文路径。
    5. 支持缺失文件、未匹配 glob、总长度限制、单文件长度限制。
"""

from __future__ import annotations

import argparse
import datetime as _dt
import fnmatch
import json
import os
import sys
from pathlib import Path
from typing import Dict, Iterable, List, Set, Tuple


TEXT_EXTENSIONS = {
    ".gd",
    ".tscn",
    ".tres",
    ".json",
    ".md",
    ".txt",
    ".csv",
    ".cfg",
    ".ini",
    ".import",
    ".translation",
    ".godot",
    ".shader",
    ".glsl",
    ".py",
    ".yml",
    ".yaml",
    ".toml",
    ".xml",
    ".html",
    ".css",
    ".js",
    ".ts",
}


DEFAULT_EXCLUDE_DIR_NAMES = {
    ".git",
    "__pycache__",
    ".pytest_cache",
    ".mypy_cache",
    ".ruff_cache",
}


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(
        description="Collect project files into a Markdown context package."
    )
    parser.add_argument(
        "--root",
        default=".",
        help="Project root directory. Default: current directory.",
    )
    parser.add_argument(
        "--spec",
        required=True,
        help="JSON request spec path.",
    )
    parser.add_argument(
        "--out",
        default=None,
        help="Output Markdown path. If omitted, use spec['output'] or context_package.md.",
    )
    return parser.parse_args()


def load_json(path: Path) -> Dict:
    with path.open("r", encoding="utf-8-sig") as f:
        return json.load(f)


def norm_rel(path_text: str) -> str:
    """Normalize a relative path or glob pattern to POSIX style."""
    s = str(path_text).replace("\\", "/").strip()
    while s.startswith("./"):
        s = s[2:]
    while s.startswith("/"):
        s = s[1:]
    return s


def rel_posix(path: Path, root: Path) -> str:
    try:
        rel = path.relative_to(root)
    except ValueError:
        rel = path
    return norm_rel(rel.as_posix())


def is_probably_text_file(path: Path) -> bool:
    if path.suffix.lower() in TEXT_EXTENSIONS:
        return True
    if path.name in {"project.godot"}:
        return True
    return False


def read_text_safely(path: Path, max_chars: int) -> Tuple[str, bool, str]:
    """
    Return: (content, truncated, encoding_used)
    """
    encodings = ["utf-8-sig", "utf-8", "gb18030", "gbk"]
    raw = None

    try:
        raw = path.read_bytes()
    except Exception as e:
        return f"[读取失败] {type(e).__name__}: {e}", False, "error"

    for enc in encodings:
        try:
            text = raw.decode(enc)
            truncated = len(text) > max_chars
            if truncated:
                text = text[:max_chars] + "\n\n[文件内容已截断：超过 max_file_chars]"
            return text, truncated, enc
        except UnicodeDecodeError:
            continue

    text = raw.decode("utf-8", errors="replace")
    truncated = len(text) > max_chars
    if truncated:
        text = text[:max_chars] + "\n\n[文件内容已截断：超过 max_file_chars]"
    return text, truncated, "utf-8-replace"


def pattern_matches(rel: str, pattern: str) -> bool:
    """
    Windows-safe glob matching.

    Important:
    - We do not use Path.glob.
    - We normalize both rel and pattern to POSIX style.
    - We add special handling for patterns ending in /**/* so direct child files also match.
    """
    rel = norm_rel(rel)
    pattern = norm_rel(pattern)

    if not pattern:
        return False

    if fnmatch.fnmatchcase(rel, pattern):
        return True

    # Common intended meaning:
    # data/foo/**/* should match:
    # data/foo/a.txt
    # data/foo/bar/b.txt
    if pattern.endswith("/**/*"):
        base = pattern[:-5]
        if rel.startswith(base + "/") and rel != base:
            return True

    # data/foo/** should match everything below data/foo
    if pattern.endswith("/**"):
        base = pattern[:-3]
        if rel.startswith(base + "/") and rel != base:
            return True

    # Directory pattern support:
    # .godot/** should also match ".godot"
    if pattern.endswith("/**"):
        base = pattern[:-3]
        if rel == base:
            return True

    return False


def any_pattern_matches(rel: str, patterns: Iterable[str]) -> bool:
    return any(pattern_matches(rel, p) for p in patterns)


def should_skip_dir(rel_dir: str, exclude_globs: List[str]) -> bool:
    name = rel_dir.rsplit("/", 1)[-1]
    if name in DEFAULT_EXCLUDE_DIR_NAMES:
        return True

    if any_pattern_matches(rel_dir, exclude_globs):
        return True

    # If excluded pattern is ".godot/**", skip ".godot" itself too.
    for pat in exclude_globs:
        pat = norm_rel(pat)
        if pat.endswith("/**"):
            base = pat[:-3]
            if rel_dir == base or rel_dir.startswith(base + "/"):
                return True
        if pat.endswith("/**/*"):
            base = pat[:-5]
            if rel_dir == base or rel_dir.startswith(base + "/"):
                return True

    return False


def build_all_files(root: Path, exclude_globs: List[str]) -> List[Path]:
    all_files: List[Path] = []

    for cur_dir, dir_names, file_names in os.walk(root):
        cur_path = Path(cur_dir)

        # Filter directories in-place so os.walk does not descend into them.
        kept_dirs = []
        for d in sorted(dir_names):
            d_path = cur_path / d
            rel_d = rel_posix(d_path, root)
            if not should_skip_dir(rel_d, exclude_globs):
                kept_dirs.append(d)
        dir_names[:] = kept_dirs

        for name in sorted(file_names):
            p = cur_path / name
            rel = rel_posix(p, root)
            if any_pattern_matches(rel, exclude_globs):
                continue
            all_files.append(p)

    return all_files


def collect_include_files(
    root: Path,
    include_files: List[str],
    exclude_globs: List[str],
) -> Tuple[List[Path], List[str]]:
    found: List[Path] = []
    missing: List[str] = []

    for item in include_files:
        rel = norm_rel(item)
        if any_pattern_matches(rel, exclude_globs):
            continue

        p = root / rel
        if p.exists() and p.is_file():
            found.append(p)
        elif p.exists() and p.is_dir():
            # Include all files under explicit directory, without using glob.
            for cur_dir, dir_names, file_names in os.walk(p):
                cur_path = Path(cur_dir)

                kept_dirs = []
                for d in sorted(dir_names):
                    d_path = cur_path / d
                    rel_d = rel_posix(d_path, root)
                    if not should_skip_dir(rel_d, exclude_globs):
                        kept_dirs.append(d)
                dir_names[:] = kept_dirs

                for name in sorted(file_names):
                    f = cur_path / name
                    rel_f = rel_posix(f, root)
                    if not any_pattern_matches(rel_f, exclude_globs):
                        found.append(f)
        else:
            missing.append(rel)

    return found, missing


def collect_glob_files(
    root: Path,
    all_files: List[Path],
    include_globs: List[str],
    exclude_globs: List[str],
) -> Tuple[List[Path], List[str]]:
    matched: List[Path] = []
    unmatched_patterns: List[str] = []

    rel_to_path = [(rel_posix(p, root), p) for p in all_files]

    for pat in include_globs:
        pat_norm = norm_rel(pat)
        this_pattern_matches: List[Path] = []

        for rel, p in rel_to_path:
            if any_pattern_matches(rel, exclude_globs):
                continue
            if pattern_matches(rel, pat_norm):
                this_pattern_matches.append(p)

        if not this_pattern_matches:
            unmatched_patterns.append(pat_norm)
        else:
            matched.extend(this_pattern_matches)

    return matched, unmatched_patterns


def unique_sorted_paths(paths: Iterable[Path], root: Path) -> List[Path]:
    seen: Set[str] = set()
    out: List[Path] = []

    for p in paths:
        try:
            key = rel_posix(p.resolve(), root.resolve())
        except Exception:
            key = rel_posix(p, root)

        if key not in seen:
            seen.add(key)
            out.append(p)

    out.sort(key=lambda x: rel_posix(x, root).lower())
    return out


def file_language_for_fence(path: Path) -> str:
    ext = path.suffix.lower()
    if ext == ".gd":
        return "gdscript"
    if ext == ".json":
        return "json"
    if ext == ".md":
        return "markdown"
    if ext == ".py":
        return "python"
    if ext == ".csv":
        return "csv"
    if ext in {".tscn", ".tres", ".cfg", ".ini", ".godot"}:
        return "ini"
    if ext in {".yml", ".yaml"}:
        return "yaml"
    if ext == ".xml":
        return "xml"
    if ext == ".html":
        return "html"
    if ext == ".css":
        return "css"
    if ext in {".js", ".ts"}:
        return "javascript"
    return ""


def fence_for_text(text: str) -> str:
    return "````" if "```" in text else "```"


def make_tree_for_root(
    root: Path,
    rel_root: str,
    exclude_globs: List[str],
    max_entries: int = 2000,
) -> str:
    rel_root = norm_rel(rel_root)
    base = root / rel_root

    if not base.exists():
        return f"{rel_root}/  [不存在]\n"

    if base.is_file():
        return f"{rel_root}\n"

    lines: List[str] = [f"{rel_root}/"]
    count = 0

    for cur_dir, dir_names, file_names in os.walk(base):
        cur_path = Path(cur_dir)
        rel_cur = rel_posix(cur_path, root)

        kept_dirs = []
        for d in sorted(dir_names):
            d_path = cur_path / d
            rel_d = rel_posix(d_path, root)
            if not should_skip_dir(rel_d, exclude_globs):
                kept_dirs.append(d)
        dir_names[:] = kept_dirs

        depth = 0 if rel_cur == rel_root else len(Path(rel_cur).parts) - len(Path(rel_root).parts)
        indent = "  " * max(depth, 0)

        if rel_cur != rel_root:
            lines.append(f"{indent}{cur_path.name}/")
            count += 1

        child_indent = "  " * (depth + 1)

        for name in sorted(file_names):
            f = cur_path / name
            rel_f = rel_posix(f, root)
            if any_pattern_matches(rel_f, exclude_globs):
                continue
            lines.append(f"{child_indent}{name}")
            count += 1

            if count >= max_entries:
                lines.append(f"{child_indent}[目录树已截断：超过 {max_entries} 项]")
                return "\n".join(lines) + "\n"

    return "\n".join(lines) + "\n"


def grep_keywords_in_files(
    root: Path,
    files: List[Path],
    keywords: List[str],
    max_hits_per_keyword: int = 80,
) -> Dict[str, List[str]]:
    result: Dict[str, List[str]] = {k: [] for k in keywords}

    if not keywords:
        return result

    for p in files:
        if not is_probably_text_file(p):
            continue

        text, _truncated, _enc = read_text_safely(p, max_chars=300000)
        if text.startswith("[读取失败]"):
            continue

        lines = text.splitlines()

        for idx, line in enumerate(lines, start=1):
            for kw in keywords:
                if kw in line:
                    hits = result.setdefault(kw, [])
                    if len(hits) < max_hits_per_keyword:
                        rel = rel_posix(p, root)
                        snippet = line.strip()
                        if len(snippet) > 220:
                            snippet = snippet[:220] + "..."
                        hits.append(f"{rel}:{idx}: {snippet}")

    return result


def write_markdown(
    root: Path,
    spec: Dict,
    output_path: Path,
    files: List[Path],
    missing_files: List[str],
    unmatched_patterns: List[str],
    tree_roots: List[str],
    grep_result: Dict[str, List[str]],
) -> None:
    title = spec.get("title", "项目上下文包")
    description = spec.get("description", "")
    max_file_chars = int(spec.get("max_file_chars", 50000))
    max_total_chars = int(spec.get("max_total_chars", 1200000))
    exclude_globs = [norm_rel(x) for x in spec.get("exclude_globs", [])]

    chunks: List[str] = []

    def add(s: str) -> bool:
        current_len = sum(len(x) for x in chunks)
        if current_len + len(s) > max_total_chars:
            chunks.append(
                "\n\n---\n\n"
                f"[上下文包已截断：超过 max_total_chars={max_total_chars}]\n"
            )
            return False
        chunks.append(s)
        return True

    now = _dt.datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    add(f"# {title}\n\n")
    if description:
        add(f"{description}\n\n")

    add("## 0. 生成信息\n\n")
    add(f"- 生成时间：{now}\n")
    add(f"- 项目根目录：`{root}`\n")
    add(f"- 收集文件数：{len(files)}\n")
    add(f"- 单文件最大字符数：{max_file_chars}\n")
    add(f"- 总上下文最大字符数：{max_total_chars}\n\n")

    add("## 1. 目录树\n\n")
    if not tree_roots:
        add("[未指定 tree_roots]\n\n")
    else:
        for tr in tree_roots:
            tr_norm = norm_rel(tr)
            add(f"### 1.x `{tr_norm}`\n\n")
            tree_text = make_tree_for_root(root, tr_norm, exclude_globs)
            fence = fence_for_text(tree_text)
            add(f"{fence}text\n{tree_text}{fence}\n\n")

    add("## 2. 关键词命中\n\n")
    if not grep_result:
        add("[未指定 grep_keywords]\n\n")
    else:
        for kw, hits in grep_result.items():
            add(f"### `{kw}`\n\n")
            if not hits:
                add("- 未命中\n\n")
            else:
                for h in hits:
                    add(f"- `{h}`\n")
                add("\n")

    add("## 3. 缺失文件与未匹配规则\n\n")
    add("### 3.1 include_files 中不存在的项\n\n")
    if missing_files:
        for m in missing_files:
            add(f"- `{m}`\n")
    else:
        add("- 无\n")
    add("\n")

    add("### 3.2 include_globs 未匹配到文件的规则\n\n")
    if unmatched_patterns:
        for p in unmatched_patterns:
            add(f"- `{p}`\n")
    else:
        add("- 无\n")
    add("\n")

    add("## 4. 文件内容\n\n")

    for p in files:
        rel = rel_posix(p, root)

        if not p.exists() or not p.is_file():
            continue

        add(f"### `{rel}`\n\n")

        if not is_probably_text_file(p):
            add("[跳过：疑似非文本文件]\n\n")
            continue

        text, truncated, enc = read_text_safely(p, max_file_chars)
        lang = file_language_for_fence(p)
        fence = fence_for_text(text)

        add(f"- 编码：`{enc}`\n")
        add(f"- 大小：`{p.stat().st_size}` bytes\n")
        if truncated:
            add(f"- 状态：`已按 max_file_chars={max_file_chars} 截断`\n")
        add("\n")

        ok = add(f"{fence}{lang}\n{text}\n{fence}\n\n")
        if not ok:
            break

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text("".join(chunks), encoding="utf-8")


def main() -> int:
    args = parse_args()

    root = Path(args.root).expanduser().resolve()
    spec_path = Path(args.spec).expanduser()
    if not spec_path.is_absolute():
        spec_path = (Path.cwd() / spec_path).resolve()

    if not root.exists() or not root.is_dir():
        print(f"[错误] root 不存在或不是目录：{root}", file=sys.stderr)
        return 2

    if not spec_path.exists():
        print(f"[错误] spec 不存在：{spec_path}", file=sys.stderr)
        return 2

    spec = load_json(spec_path)

    output_arg = args.out or spec.get("output") or "context_package.md"
    output_path = Path(output_arg).expanduser()
    if not output_path.is_absolute():
        output_path = (Path.cwd() / output_path).resolve()

    include_files = [norm_rel(x) for x in spec.get("include_files", [])]
    include_globs = [norm_rel(x) for x in spec.get("include_globs", [])]
    exclude_globs = [norm_rel(x) for x in spec.get("exclude_globs", [])]
    tree_roots = [norm_rel(x) for x in spec.get("tree_roots", [])]
    grep_keywords = [str(x) for x in spec.get("grep_keywords", [])]

    print("[1/5] 扫描项目文件...")
    all_files = build_all_files(root, exclude_globs)

    print("[2/5] 收集 include_files...")
    files_from_explicit, missing_files = collect_include_files(
        root=root,
        include_files=include_files,
        exclude_globs=exclude_globs,
    )

    print("[3/5] 收集 include_globs...")
    files_from_globs, unmatched_patterns = collect_glob_files(
        root=root,
        all_files=all_files,
        include_globs=include_globs,
        exclude_globs=exclude_globs,
    )

    files = unique_sorted_paths(
        list(files_from_explicit) + list(files_from_globs),
        root=root,
    )

    print("[4/5] 搜索关键词...")
    grep_result = grep_keywords_in_files(root, files, grep_keywords)

    print("[5/5] 写入 Markdown...")
    write_markdown(
        root=root,
        spec=spec,
        output_path=output_path,
        files=files,
        missing_files=missing_files,
        unmatched_patterns=unmatched_patterns,
        tree_roots=tree_roots,
        grep_result=grep_result,
    )

    print(f"[完成] 已生成：{output_path}")
    print(f"[统计] 收集文件数：{len(files)}")
    if missing_files:
        print(f"[提示] 缺失 include_files：{len(missing_files)}")
    if unmatched_patterns:
        print(f"[提示] 未匹配 include_globs：{len(unmatched_patterns)}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())