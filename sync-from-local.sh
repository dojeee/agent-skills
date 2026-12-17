#!/usr/bin/env bash
# 在本机执行：把 ~/.claude 的配置刷到本仓库（.claude/）
# 只同步配置，不同步凭证、对话历史、缓存（详见 README）
set -euo pipefail
cd "$(dirname "$0")"

SRC="$HOME/.claude"
DST="$PWD/.claude"
mkdir -p "$DST/plugins"

rsync -a \
  "$SRC/agents" \
  "$SRC/rules" \
  "$SRC/CLAUDE.md" \
  "$SRC/settings.json" \
  "$SRC/settings.local.json" \
  "$DST/"

rsync -a \
  "$SRC/plugins/installed_plugins.json" \
  "$SRC/plugins/known_marketplaces.json" \
  "$SRC/plugins/up-to-date-pins.json" \
  "$DST/plugins/"

# 全局 claude.json：脱敏后写入 .claude/.claude.json
python3 - <<'PYEOF'
import json, os, re, sys

src_path = os.path.expanduser('~/.claude.json')
dst_path = os.path.join(os.getcwd(), '.claude', '.claude.json')
src = json.load(open(src_path))

# 1) 机器相关/含历史的大块
removed = [k for k in ('projects', 'machineID', 'githubRepoPaths') if src.pop(k, None) is not None]

# 2) mcpServers env 里的数据库口令
for name, srv in src.get('mcpServers', {}).items():
    if isinstance(srv, dict) and isinstance(srv.get('env'), dict):
        for k, v in srv['env'].items():
            if isinstance(v, str) and '://' in v and '@' in v:
                srv['env'][k] = re.sub(r'(://[^:/@]+:)[^@]*(@)', r'\1__REDACTED__\2', v)

# 3) customApiKeyResponses.rejected 里的 key 片段
cr = src.get('customApiKeyResponses')
if isinstance(cr, dict) and isinstance(cr.get('rejected'), list):
    cr['rejected'] = [f'__REDACTED_{i}__' for i in range(len(cr['rejected']))]

with open(dst_path, 'w') as f:
    json.dump(src, f, indent=2, ensure_ascii=False)
    f.write('\n')

print(f'claude.json 已脱敏写入 {dst_path}')
print(f'  移除顶层键: {removed}')
print('  脱敏: mcpServers 数据库口令、customApiKeyResponses.rejected')
PYEOF

echo '同步完成。用 git status 检查变更后自行提交。'
