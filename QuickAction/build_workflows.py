#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
生成三个「快捷操作」(.workflow)，安装后出现在 Finder 右键菜单：
  - 复制完整路径
  - 复制带引号的路径
  - 复制文件名

结构参考系统中真实可用的 Finder 文件型 Quick Action：
  serviceInputTypeIdentifier = com.apple.Automator.fileSystemObject
  workflowTypeIdentifier     = com.apple.Automator.servicesMenu
文件路径以参数 "$@" 传入 Run Shell Script（inputMethod=1）。
"""
import os
import sys
import uuid
import plistlib

# ---- 三种格式对应的 shell 命令（文件以 "$@" 传入，多个文件每行一个）----

# 强制 UTF-8 区域设置，确保中文 / Unicode 文件名也能正确写入剪贴板
# （pbcopy 会按当前 locale 解释输入，非 UTF-8 时会丢弃非 ASCII 字符）。
LOCALE = 'export LANG=en_US.UTF-8 LC_CTYPE=en_US.UTF-8\n'

CMD_FULL = LOCALE + r'''out=""
for f in "$@"; do
  [ -n "$out" ] && out+=$'\n'
  out+="$f"
done
printf '%s' "$out" | pbcopy'''

CMD_QUOTED = LOCALE + r'''out=""
for f in "$@"; do
  [ -n "$out" ] && out+=$'\n'
  out+="\"$f\""
done
printf '%s' "$out" | pbcopy'''

CMD_NAME = LOCALE + r'''out=""
for f in "$@"; do
  [ -n "$out" ] && out+=$'\n'
  out+="$(basename "$f")"
done
printf '%s' "$out" | pbcopy'''

WORKFLOWS = [
    ("复制完整路径", CMD_FULL),
    ("复制带引号的路径", CMD_QUOTED),
    ("复制文件名", CMD_NAME),
]


def run_shell_action(command):
    return {
        "action": {
            "AMAccepts": {
                "Container": "List",
                "Optional": True,
                "Types": ["com.apple.cocoa.string"],
            },
            "AMActionVersion": "2.0.3",
            "AMApplication": ["Automator"],
            "AMParameterProperties": {
                "COMMAND_STRING": {},
                "CheckedForUserDefaultShell": {},
                "inputMethod": {},
                "shell": {},
                "source": {},
            },
            "AMProvides": {
                "Container": "List",
                "Types": ["com.apple.cocoa.string"],
            },
            "ActionBundlePath": "/System/Library/Automator/Run Shell Script.action",
            "ActionName": "Run Shell Script",
            "ActionParameters": {
                "COMMAND_STRING": command,
                "CheckedForUserDefaultShell": True,
                "inputMethod": 1,   # 1 = 作为参数 ("$@") 传入
                "shell": "/bin/bash",
                "source": "",
            },
            "BundleIdentifier": "com.apple.RunShellScript",
            "CFBundleVersion": "2.0.3",
            "CanShowSelectedItemsWhenRun": False,
            "CanShowWhenRun": True,
            "Category": ["AMCategoryUtilities"],
            "Class Name": "RunShellScriptAction",
            "InputUUID": str(uuid.uuid4()).upper(),
            "Keywords": ["Shell", "Script", "Command", "Run", "Unix"],
            "OutputUUID": str(uuid.uuid4()).upper(),
            "UUID": str(uuid.uuid4()).upper(),
            "UnlocalizedApplications": ["Automator"],
            "arguments": {
                "0": {"default value": 0, "name": "inputMethod", "required": "0", "type": "0", "uuid": "0"},
                "1": {"default value": "", "name": "source", "required": "0", "type": "0", "uuid": "1"},
                "2": {"default value": False, "name": "CheckedForUserDefaultShell", "required": "0", "type": "0", "uuid": "2"},
                "3": {"default value": "", "name": "COMMAND_STRING", "required": "0", "type": "0", "uuid": "3"},
                "4": {"default value": "/bin/sh", "name": "shell", "required": "0", "type": "0", "uuid": "4"},
            },
            "isViewVisible": True,
            "location": "449.000000:305.000000",
            "nibPath": "/System/Library/Automator/Run Shell Script.action/Contents/Resources/Base.lproj/main.nib",
        },
        "isViewVisible": True,
    }


def document_wflow(command):
    return {
        "AMApplicationBuild": "523",
        "AMApplicationVersion": "2.10",
        "AMDocumentVersion": "2",
        "actions": [run_shell_action(command)],
        "connectors": {},
        "workflowMetaData": {
            "applicationBundleID": "com.apple.finder",
            "applicationBundleIDsByPath": {
                "/System/Library/CoreServices/Finder.app": "com.apple.finder"
            },
            "applicationPath": "/System/Library/CoreServices/Finder.app",
            "applicationPaths": ["/System/Library/CoreServices/Finder.app"],
            "inputTypeIdentifier": "com.apple.Automator.fileSystemObject",
            "outputTypeIdentifier": "com.apple.Automator.nothing",
            "presentationMode": 15,
            "processesInput": 0,
            "serviceApplicationBundleID": "com.apple.finder",
            "serviceApplicationPath": "/System/Library/CoreServices/Finder.app",
            "serviceInputTypeIdentifier": "com.apple.Automator.fileSystemObject",
            "serviceOutputTypeIdentifier": "com.apple.Automator.nothing",
            "serviceProcessesInput": 0,
            "useAutomaticInputType": 0,
            "workflowTypeIdentifier": "com.apple.Automator.servicesMenu",
        },
    }


def info_plist(menu_title):
    return {
        "NSServices": [
            {
                "NSMenuItem": {"default": menu_title},
                "NSMessage": "runWorkflowAsService",
                "NSRequiredContext": {"NSApplicationIdentifier": "com.apple.finder"},
                # public.item 同时涵盖文件与文件夹
                "NSSendFileTypes": ["public.item"],
            }
        ]
    }


def build(out_dir):
    os.makedirs(out_dir, exist_ok=True)
    made = []
    for menu_title, command in WORKFLOWS:
        bundle = os.path.join(out_dir, menu_title + ".workflow")
        contents = os.path.join(bundle, "Contents")
        os.makedirs(contents, exist_ok=True)
        with open(os.path.join(contents, "Info.plist"), "wb") as f:
            plistlib.dump(info_plist(menu_title), f)
        with open(os.path.join(contents, "document.wflow"), "wb") as f:
            plistlib.dump(document_wflow(command), f)
        made.append(bundle)
        print("已生成:", bundle)
    return made


if __name__ == "__main__":
    out = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "build")
    build(out)
