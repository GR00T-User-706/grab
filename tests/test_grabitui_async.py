#!/usr/bin/env python3
"""Static regression checks for the GrabitUI download execution path."""

import ast
import pathlib
import sys

source_path = pathlib.Path(sys.argv[1])
tree = ast.parse(source_path.read_text(encoding="utf-8"), filename=str(source_path))


def find_method(class_name, method_name):
    for node in tree.body:
        if isinstance(node, ast.ClassDef) and node.name == class_name:
            for member in node.body:
                if isinstance(member, (ast.FunctionDef, ast.AsyncFunctionDef)) and member.name == method_name:
                    return member
    raise AssertionError(f"Missing {class_name}.{method_name}")


def called_names(node):
    names = set()
    for item in ast.walk(node):
        if isinstance(item, ast.Call):
            function = item.func
            if isinstance(function, ast.Attribute):
                names.add(function.attr)
            elif isinstance(function, ast.Name):
                names.add(function.id)
    return names


request_download = find_method("BackScreen", "request_download")
assert "run_grab" not in called_names(request_download), (
    "Download request still invokes the synchronous CLI helper"
)

progress_worker = find_method("DownloadProgressScreen", "_run_download")
worker_calls = called_names(progress_worker)
assert "create_subprocess_exec" in worker_calls, "Download worker must use asyncio subprocesses"
assert "read" in worker_calls, "Download worker must consume process output while running"
assert "switch_screen" in worker_calls, "Download worker must present the final result"
assert "exception" in worker_calls, "Download worker must log unexpected Python exceptions"

cancel_worker = find_method("DownloadProgressScreen", "_terminate_process")
assert "killpg" in called_names(cancel_worker), (
    "Cancellation must stop the download process group, not just the UI task"
)

assert "LoadingIndicator" in source_path.read_text(encoding="utf-8"), (
    "Download screen must show an animated activity indicator"
)

assert "grabitui.log" in source_path.read_text(encoding="utf-8"), (
    "A dedicated GrabitUI Python error log must be configured"
)

inspect_worker = find_method("URLInspectScreen", "_inspect")
assert "create_subprocess_exec" in called_names(inspect_worker), (
    "URL inspection must run asynchronously without blocking the TUI"
)
assert "urlinspect" in source_path.read_text(encoding="utf-8"), (
    "GrabitUI must invoke the standalone urlinspect utility"
)
assert 'id="inspect-selected"' in source_path.read_text(encoding="utf-8"), (
    "Discovery must expose inspection for the selected candidate"
)

print("PASS GrabitUI asynchronous download, URL inspection, and diagnostics checks")
