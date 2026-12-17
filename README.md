# agent-skills

本仓库有两块内容：**Claude Code 配置同步**（`.claude/` + 两个脚本，家里电脑用）和 **DD Agent Skills**（原仓库内容，通用测试技能）。

> ⚠️ 这个仓库在 GitHub 上是公开的。配置里含有公司内网信息（hostname、namespace、Nacos 等）。密码类密钥已全部脱敏（见下），但如果你在意，建议把仓库设为 private，或把 `.claude/CLAUDE.md` 和 `.claude/settings.json` 里的 autoMode 环境描述单独处理。

## Claude Code 配置同步

把本机 `~/.claude` 的配置同步到这个仓库，家里电脑拉下来一键安装，两边 Claude Code 行为一致。

### 同步了什么

| 路径 | 内容 |
|------|------|
| `.claude/CLAUDE.md` | 全局记忆文件 |
| `.claude/agents/` | 自定义 agents（builder / code-explorer / code-reviewer / schema-reviewer / tester 等） |
| `.claude/rules/` | 全局规则（context7.md） |
| `.claude/settings.json` | 全部 Claude Code 设置（权限、env、hooks、状态栏、autoMode、模型设置、主题） |
| `.claude/settings.local.json` | 本地权限白名单 |
| `.claude/plugins/*.json` | 插件注册表（installed / known_marketplaces / up-to-date-pins） |
| `.claude/.claude.json` | 全局状态配置（脱敏版） |

### 刻意不同步的

| 内容 | 原因 |
|------|------|
| `.credentials.json` / 登录态 | 凭证，家里用 `/login` 重新登录即可 |
| `projects/`（~600M） | 各项目对话历史和状态，路径机器相关 |
| `history.jsonl`、`file-history/`、`cache/`、`shell-snapshots/`、`telemetry/` 等 | 本地缓存/历史，与行为无关 |
| `newapi-key.sh` | 含 API key，不进仓库 |
| plugins 的 `marketplaces/`、`cache/`（~136M） | Claude 启动时会按注册表自动重新拉取 |

### 用法

- **本机（改完配置后刷新仓库）**：`./sync-from-local.sh`
- **家里电脑（首次安装）**：`./install-to-home.sh`，然后运行 `claude` 执行 `/login`

### 家里装完要注意的机器差异

1. **Claude 登录**：凭证不随仓库走，装完必须 `/login`。
2. **dcg**（PreToolUse hook 用的本机二进制）：家里没有的话 install 脚本会自动摘掉这个 hook，避免每次 Bash 调用被拦。装好 dcg 后可手动恢复。
3. **postgres-dev-ai / postgres-test-ai 两个 MCP**：公司内网数据库，家里连不上属正常（密码已脱敏为 `__REDACTED__`，需要时自己填）。
4. **statusline** 依赖 `jq`，家里先 `brew install jq`（或 dnf/apt）。
5. **skillopt-sleep**：settings.json 里的 marketplace 路径在本机已不存在（死引用），不影响启动。
6. **skills 暂不同步**：skills（h-diagnos、d-sync-api 等）暂时不随仓库走，家里按需自己放到 `~/.claude/skills/`。
7. **CLAUDE_CODE_TMPDIR**：install 脚本会把 `/home/dojee` 重写成家里的 `$HOME`。

## DD Agent Skills

Portable skills for AI coding assistants. All skills use the `dd-` prefix convention.

**Works with**: Codex/OpenAI skills, Claude Code, Cursor, Hermes, and GitHub Copilot. Skill instructions avoid agent-specific tool calls unless an installing agent adds its own wrapper.

### `dd-web-full-test`

Comprehensive web application testing across 6 dimensions. Tell your agent *"test my app thoroughly"* and get a complete audit.

| Phase | Output |
|-------|--------|
| 0. Scope | Target app, tested URL, credentials/data needs, report-only boundary |
| 1. Pre-flight | Framework, build tool, server status, installed tools, missing deps |
| 2. Dependency gate | Install request or skipped dimensions recorded |
| 3. Coverage plan | Dimension-by-dimension plan, test files, commands, artifacts |
| 4. Surface discovery | Routes, flows, selectors, APIs, visual states, breakpoints |
| 5. Test build | Focused test files under `e2e/`, `tests/`, or existing test paths |
| 6. Execute | Functional → visual → a11y → security → compatibility → performance |
| 7. Report | `TEST-REPORT.html` with evidence, failures, skips, recommendations |
| 8. Handoff | Chat summary with top findings and cleanup recommendation |

| # | Dimension | What it tests |
|---|-----------|---------------|
| 1 | **Functional** | Unit tests, component tests, E2E flows, API contract validation |
| 2 | **Visual** | Screenshot regression, dark mode, responsive breakpoints (24 scenarios) |
| 3 | **Accessibility** | axe-core scans, keyboard navigation, focus management, ARIA labels |
| 4 | **Security** | HTML output safety, input validation, header checks, sensitive data leaks |
| 5 | **Compatibility** | Multi-browser, offline/slow network, multi-language rendering |
| 6 | **Performance** | Core Web Vitals, bundle analysis, API latency, CLS, Long Tasks, cache |

> **Provider note**: Some LLM providers or enterprise gateways may flag security test content. The skill handles this gracefully — skips affected tests, notes it in the report, and continues normally.

**Stack**: Playwright + Vitest + React Testing Library + axe-core.

**Files**: [`dd-web-full-test/SKILL.md`](dd-web-full-test/SKILL.md), `agents/openai.yaml`, 3 pre-flight scripts, 3 checklist references, 1 report template, and optional security payload data.

### Critical Rules (agent-enforced)

The skill instructs agents to follow three hard rules:

1. **Never modify business code** — write tests to `e2e/`, write results to `TEST-REPORT.html`. Never touch application logic, components, styles, or config. All issues go into the report; the user decides what to fix.
2. **Test results are facts** — `PASS`, `FAIL`, or `SKIP` only. No "this is fine" judgments.
3. **Ask before installing** — never `npm install` without explicit user confirmation.

### Pre-flight Scripts

Three fallback scripts auto-detect your stack. The agent tries each in order:

| Script | Runtime | When |
|--------|---------|------|
| `scripts/preflight.mjs` | Node.js | Always works (Playwright needs Node) |
| `scripts/preflight.py` | Python 3 | Fallback |
| `scripts/preflight.sh` | Bash | Unix/macOS fallback (timeout-safe) |

Output: JSON with framework, build tool, installed tools, missing dependencies.

### Supported Frameworks

Auto-detected and pattern-adapted: React, Next.js, Vue 2/3, Angular, Svelte, SolidJS, Vanilla HTML/JS.

---

## Installation

### Install via Agent

Tell your agent:

> "Install `dd-web-full-test` from https://github.com/dojeee/agent-skills"

The agent should execute:

```bash
# Clone the repo
git clone https://github.com/dojeee/agent-skills /tmp/agent-skills

# Copy to the correct location for YOUR agent:
# Claude Code (per-project):
mkdir -p .claude/skills
cp -r /tmp/agent-skills/dd-web-full-test .claude/skills/

# Hermes (per-user):
mkdir -p ~/.hermes/skills
cp -r /tmp/agent-skills/dd-web-full-test ~/.hermes/skills/

# Codex / Cursor (per-project):
mkdir -p .codex/skills
cp -r /tmp/agent-skills/dd-web-full-test .codex/skills/

# Verify
ls .claude/skills/dd-web-full-test/SKILL.md  # or your agent's path
ls .claude/skills/dd-web-full-test/references/

# Cleanup
rm -rf /tmp/agent-skills
```

### Agent-Specific Paths

| Agent | Skills Directory | Discovery |
|-------|-----------------|-----------|
| **Claude Code** | `<project>/.claude/skills/` | Referenced from `CLAUDE.md` |
| **Hermes** | `~/.hermes/skills/` | Auto-discovered by triggers |
| **Codex / Cursor** | `<project>/.codex/skills/` | Referenced from `AGENTS.md` |
| **GitHub Copilot** | `<project>/.github/copilot/` | `.github/copilot-instructions.md` |

### Verify Installation

```bash
cat .claude/skills/dd-web-full-test/SKILL.md | head -6
# Should show:
# ---
# name: dd-web-full-test
# description: Comprehensive report-only web application QA...
```

### Post-Install — Reference in Project Config

After installing, the agent will ask whether to add a reference to `CLAUDE.md` or `AGENTS.md`. If accepted, it appends:

```markdown
## Testing

Run comprehensive tests with the dd-web-full-test skill:

- "test my app thoroughly" — runs 6-dimension audit (functional, visual, a11y, security, compatibility, performance)
- "run all 6 test dimensions" — same
- "comprehensive test" — same
- "security scan" — dimension 4 only

Skill location: `.claude/skills/dd-web-full-test/SKILL.md` (or your agent's skill directory).
Tests are written to `e2e/`. Results in `TEST-REPORT.html`.
```

## Naming Convention

All skills use the `dd-` prefix:

```
dd-<skill-name>/
├── SKILL.md              # Main instructions and resource map
├── agents/openai.yaml    # OpenAI/Codex platform display metadata
├── scripts/              # Pre-flight checks, helpers
└── references/           # Detailed checklists, templates, metric definitions
```

## Contributing

Guidelines:
- Prefix with `dd-`
- Keep `SKILL.md` concise; move long templates and checklists into `references/`
- Put all trigger guidance in the frontmatter `description`
- Use only `name` and `description` in `SKILL.md` frontmatter for Codex/OpenAI compatibility
- Include `agents/openai.yaml` for platform display metadata
- Use pure English instructions; examples may contain non-English content for rendering tests
- Avoid agent-specific tool calls in the skill body
- Include a pitfalls section with common mistakes
- Include hard rules that forbid agents from modifying business code
- Test your skill against a deliberately buggy app to verify it catches issues
- Be mindful of LLM content filters; keep raw security payloads out of `SKILL.md` and load `data/` files only when needed

## License

MIT
