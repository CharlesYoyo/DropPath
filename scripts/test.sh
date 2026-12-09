#!/bin/bash
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"
mkdir -p .build/checks
swiftc Sources/DropPath/PathPayload.swift Tests/ClipboardTests.swift -o .build/checks/ClipboardTests
.build/checks/ClipboardTests
swiftc Sources/DropPath/DropAssistState.swift Tests/DropAssistTests.swift -o .build/checks/DropAssistTests
.build/checks/DropAssistTests

# Every key used in the sources must exist in every language, and vice versa.
used="$(grep -oh 'L("[^"]*"' Sources/DropPath/*.swift | sed 's/^L("//; s/"$//' | sort -u)"
for strings in Resources/*.lproj/Localizable.strings; do
    plutil -lint -s "$strings"
    defined="$(grep -o '^"[^"]*" *=' "$strings" | sed 's/^"//; s/" *=$//' | sort -u)"
    if [[ "$used" != "$defined" ]]; then
        printf '本地化键不一致：%s\n' "$strings" >&2
        diff <(printf '%s\n' "$used") <(printf '%s\n' "$defined") >&2 || true
        exit 1
    fi
done
printf '通过：%s 个界面字符串在所有语言中齐全。\n' "$(printf '%s\n' "$used" | wc -l | tr -d ' ')"
