#!/bin/sh
# 提交门禁（AGENTS.md「GATE」）：步骤与 .github/workflows/ci.yml 一致——build → lint → test，改一处须同步另一处。
# 用法：scripts/gate.sh（任意目录下均可执行）
set -e

cd "$(dirname "$0")/.."

# 非交互 shell（agent 会话）不加载 ~/.zshrc，这里显式指向完整 Xcode：纯 CLT 不含 XCTest（ADR-0004 §3）
export DEVELOPER_DIR="${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}"

swift build

# lint 工具未安装则跳过并提示（CI 上必装，不受影响）
lint() {
  if command -v "$1" >/dev/null; then
    "$@"
  else
    echo "gate: 未安装 $1，跳过该步（brew install $1）"
  fi
}
lint swiftlint --strict
lint swiftformat --lint .

swift test
