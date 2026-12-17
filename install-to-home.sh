#!/usr/bin/env bash
# 在家里电脑执行：把仓库里的 Claude Code 配置装到 ~/.claude / ~/.claude.json
set -euo pipefail
cd "$(dirname "$0")"

mkdir -p "$HOME/.claude"
cp -R .claude/. "$HOME/.claude/"
cp .claude/.claude.json "$HOME/.claude.json"

python3 - <<'PYEOF'
import json, os, shutil

home = os.path.expanduser('~')

# 1) 路径重写：本机用户名是 dojee，家里可能不同，统一换成当前 $HOME
for rel in ('settings.json',
            'plugins/installed_plugins.json',
            'plugins/known_marketplaces.json'):
    p = os.path.join(home, '.claude', rel)
    if os.path.isfile(p):
        with open(p) as f:
            txt = f.read()
        txt = txt.replace('/home/dojee', home)
        with open(p, 'w') as f:
            f.write(txt)

# 2) dcg 缺失时摘掉 PreToolUse hook（否则每次 Bash 调用都会被 hook 拦死）
sp = os.path.join(home, '.claude', 'settings.json')
has_dcg = bool(shutil.which('dcg')) or os.path.isfile(os.path.join(home, '.local', 'bin', 'dcg'))
if os.path.isfile(sp) and not has_dcg:
    d = json.load(open(sp))
    h = d.get('hooks', {}).get('PreToolUse')
    if isinstance(h, list):
        kept = [e for e in h
                if not (isinstance(e, dict) and e.get('matcher') == 'Bash|PowerShell|Monitor')]
        if kept != h:
            if kept:
                d['hooks']['PreToolUse'] = kept
            else:
                d['hooks'].pop('PreToolUse', None)
            with open(sp, 'w') as f:
                json.dump(d, f, indent=2, ensure_ascii=False)
                f.write('\n')
            print('⚠️  本机没有 dcg，已移除 PreToolUse hook（装好 dcg 后可手动恢复）')
PYEOF

cat <<'EOF'
安装完成。接下来：
  1. 运行 claude，/login 登录（凭证不随仓库同步，必须重新登录）
  2. 状态栏 statusline 依赖 jq（brew install jq / dnf install jq）
  3. postgres-dev-ai / postgres-test-ai 两个 MCP 是公司内网数据库，
     家里连不上属正常；chrome-devtools MCP 可用
  4. skills 未随仓库同步，需要的自己放到 ~/.claude/skills/
EOF
