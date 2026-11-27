# skills

我平时整理的 Agent Skills 集合，给 Antigravity、Cursor、Claude Code、Codex 这类支持 Agent Skills 的工具用。后面有顺手的工作流和避坑经验会陆续往这里加。

## 安装

安装仓库里的全部 skill：

```bash
npx skills add HashCookie/skills
```

只安装某一个：

```bash
npx skills add HashCookie/skills --skill mac-disk-cleanup
```

或者克隆到本地后手动软链接：

```bash
git clone https://github.com/HashCookie/skills.git
mkdir -p ~/.agents/skills
ln -s "$(pwd)/skills/skills/mac-disk-cleanup" ~/.agents/skills/mac-disk-cleanup
```

如果用的是 Cursor 或 Claude Code，把 `~/.agents/skills` 换成 `~/.cursor/skills` 或 `~/.claude/skills`。

## Skills 列表

### `mac-disk-cleanup`

位置：[skills/mac-disk-cleanup](skills/mac-disk-cleanup)

给 macOS 开发者用的磁盘排查和清理 skill。

- 先跑一遍只读脚本（`scripts/scan_disk.sh`），全程用 `du -shx` 不跨挂载点，不会把 `CoreDevice/DeviceFS` 这类虚拟挂载目录误算进去。
- 扫描结果按风险分三档列出来，等你确认清哪些之后再动手，清完对比前后 APFS 可用空间。
- 保留 `~/.bun/bin`、`~/.cargo/bin` 和各工具配置/登录态，不整目录删；遇到默认不云同步的本地数据库（比如 Cursor 的 `state.vscdb`）会单独提醒；聊天软件只提示去 App 设置里清。

也可以直接本地跑里面的扫描脚本看看硬盘占用（纯只读）：

```bash
bash skills/mac-disk-cleanup/scripts/scan_disk.sh
```

## 目录结构

```text
skills/
├── README.md
├── LICENSE
└── skills/
    └── mac-disk-cleanup/
        ├── SKILL.md
        ├── reference.md
        └── scripts/
            └── scan_disk.sh
```

## License

MIT
