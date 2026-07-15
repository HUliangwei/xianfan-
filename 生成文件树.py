#!/usr/bin/env python3
# -*- coding: utf-8 -*-

"""
生成当前脚本所在目录的文件树，并输出到：文件树.md

用法：
1. 把本脚本放到你想扫描的目录下。
2. 运行：
   python 生成文件树.py
3. 同目录下会生成：
   文件树.md
"""

from pathlib import Path


OUTPUT_FILE = "文件树.md"

# 默认忽略的文件夹
IGNORE_DIRS = {
    ".git",
    "__pycache__",
    ".venv",
    "venv",
    ".idea",
    ".vscode",
    "node_modules",
}

# 默认忽略的文件
IGNORE_FILES = {
    OUTPUT_FILE,
}


def should_ignore(path: Path) -> bool:
    """判断某个路径是否需要忽略。"""
    if path.is_dir() and path.name in IGNORE_DIRS:
        return True

    if path.is_file() and path.name in IGNORE_FILES:
        return True

    return False


def sort_paths(paths):
    """
    排序规则：
    1. 文件夹在前
    2. 文件在后
    3. 按名称排序，忽略大小写
    """
    return sorted(
        paths,
        key=lambda p: (
            not p.is_dir(),
            p.name.lower()
        )
    )


def build_tree_lines(root: Path) -> list[str]:
    """生成文件树文本行。"""
    lines = [f"{root.name}/"]

    def walk(directory: Path, prefix: str = ""):
        children = [
            child for child in directory.iterdir()
            if not should_ignore(child)
        ]
        children = sort_paths(children)

        for index, child in enumerate(children):
            is_last = index == len(children) - 1
            connector = "└── " if is_last else "├── "
            lines.append(prefix + connector + child.name + ("/" if child.is_dir() else ""))

            if child.is_dir():
                next_prefix = prefix + ("    " if is_last else "│   ")
                walk(child, next_prefix)

    walk(root)
    return lines


def write_markdown(tree_lines: list[str], output_path: Path):
    """把文件树写入 Markdown 文件。"""
    content = "# 文件树\n\n"
    content += "```text\n"
    content += "\n".join(tree_lines)
    content += "\n```\n"

    output_path.write_text(content, encoding="utf-8")


def main():
    # 使用脚本所在目录，而不是命令行当前目录
    root = Path(__file__).resolve().parent
    output_path = root / OUTPUT_FILE

    tree_lines = build_tree_lines(root)
    write_markdown(tree_lines, output_path)

    print(f"文件树已生成：{output_path}")


if __name__ == "__main__":
    main()
