# skills

[![skills.sh](https://skills.sh/b/HashCookie/skills)](https://skills.sh/HashCookie/skills)

遵循 [Agent Skills](https://agentskills.io/) 规范。

## Installation

查看可用 skills：

```bash
npx skills add HashCookie/skills --list
```

安装单个 skill：

```bash
npx skills add HashCookie/skills --skill mac-disk-cleanup
```

全局安装全部：

```bash
npx skills add HashCookie/skills --skill='*' -g
```

## Skills

| Skill | Description |
|-------|-------------|
| [mac-disk-cleanup](skills/mac-disk-cleanup) | 排查和清理 macOS 磁盘缓存与开发产物：全程 `du -shx` 只读扫描、按风险分级确认，避开虚拟挂载点、工具二进制与未云同步的本地数据库 |

## License

MIT
