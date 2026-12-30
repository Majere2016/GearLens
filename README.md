# GearLens · 配装透镜

**[下载插件 ZIP](https://github.com/Majere2016/GearLens/releases/download/v0.1.0-beta.1/GearLens-0.1.0-beta.1.zip)**　·　[保存安装长图](https://raw.githubusercontent.com/Majere2016/GearLens/main/docs/install.png)　·　[下载离线演示](https://github.com/Majere2016/GearLens/releases/download/v0.1.0-beta.1/GearLens.html)　·　[发布页](https://github.com/Majere2016/GearLens/releases/tag/v0.1.0-beta.1)

《魔兽世界：无限》1.60.1（接口 16001）中文配装插件 · v0.1.0-beta.1 公开测试版

**背包里的装备值得换吗？** 选一件或多件，比较有效治疗 HPS、输出 DPS 或坦克的物理减伤与五系抗性。默认保留可识别的套装部件。插件只在本地模拟，不会自动换装或上传你的角色数据。

<a id="install"></a>

## 安装步骤

1. **退出游戏，下载插件。** 点击上方「下载插件 ZIP」，文件名应为 `GearLens-0.1.0-beta.1.zip`。只想试用界面，可以下载 `GearLens.html` 用桌面浏览器打开。玩家不需要安装 Node.js、Lua 或其他依赖。
2. **找到无限服目录。** 在战网选择《魔兽世界：无限》，点击“进入游戏”旁的齿轮，打开游戏安装位置。在 `World of Warcraft` 下找到 `_forever_`，进入 `Interface` → `AddOns`。
3. **解压并放入文件夹。** 把解压出来的整个 `GearLens` 文件夹复制到 `AddOns`。打开它就能看到 `GearLens.toc`、`Art` 和多个 `.lua` 文件。不要只复制 ZIP 或单个文件。
4. **启用并打开。** 重新启动游戏，在角色选择界面点「插件」，勾选「GearLens 配装透镜」。进入世界后，脱战输入 `/glens`，或点默认小地图左下方附近的金色菱形。图标可以拖动。

[![安装示意图。下载插件 ZIP，解压出 GearLens 放到无限服 AddOns 下，重启并勾选插件，进入游戏输入 /glens。](docs/install.png)](https://raw.githubusercontent.com/Majere2016/GearLens/main/docs/install.png)

### 检查安装目录

从游戏安装位置向下找，最后只能有一层 `GearLens`。

```text
World of Warcraft/
└── _forever_/
    └── Interface/
        └── AddOns/
            └── GearLens/
                ├── GearLens.toc
                ├── Art/
                ├── Main.lua
                └── … 其他 Lua 文件
```

- **Windows / macOS** · 安装位置以战网打开的文件夹为准。Windows 若隐藏扩展名，先在资源管理器中显示文件扩展名，方便确认 `.toc`。
- **Steam Deck** · 切换到桌面模式，用 Dolphin 打开战网安装的 `World of Warcraft` 目录，再按上面的层级复制。若游戏装在兼容环境或存储卡中，父目录可能不同。回到游戏模式后可直接轻点金色菱形。

### 常见问题

| 现象 | 处理方法 |
| --- | --- |
| 下载后有 `README.md`、`tests` 或 `preview` | 这是 GitHub 的源码包。请改用 [GearLens-0.1.0-beta.1.zip](https://github.com/Majere2016/GearLens/releases/download/v0.1.0-beta.1/GearLens-0.1.0-beta.1.zip)。 |
| 角色选择界面找不到插件 | 确认路径以 `_forever_/Interface/AddOns/GearLens/GearLens.toc` 结尾。检查是否多了版本目录或第二层 GearLens。首次安装后请退出整个客户端再启动。 |
| 看不到图标或面板 | 脱战后输入 `/glens`。用 `/glens icon` 切换图标显示。若位置跑偏，`/glens reset` 会重置位置和模拟参数。 |
| 物品尚未加载或没有候选 | 等几秒点「刷新」。确认背包有能穿戴且属性不同的物品，也可切到「掉落目标」查看尚未持有的候选。 |

更多目录说明可查阅[无限服插件安装参考](https://wowhandbook.com/zh/addons/how-to-install/)。

## 第一次试换装备

![使用示例牧师展示配装前后的治疗曲线](docs/preview.webp)

上图来自离线演示。角色、装备差值和背景均为示例。游戏内读取你当前角色的面板和背包。先选职责，点「清空」后单独勾选一件，再点「推荐组合」看整套收益。

[20 件装备与获取途径](TARGETS.md) · [模拟公式和假设](MODEL.md)

- **选职责和场景**。治疗可设过量比例。输出可选法术、近战、远程。坦克选物理与魔法占比，再点下方的火焰、冰霜、自然、暗影或奥术。目标等级从角色同级到高 3 级，时长为 90、180、300 秒。
- **看背包**。左侧按换这一件相对当前整套的收益排序。悬停可看被替换物品、属性差和限制。点击勾选或取消，再点“已选”只看方案。右侧以属性总差重算，不直接相加百分比。同一枚戒指不能分身占两个槽位。
- **决定是否调整**。推荐按单件收益从高到低尝试，每加入一件都检查冲突和整套收益。这是贪心组合，不能保证全局最优。“保留套装”默认开启，自动推荐会避开能识别的现装套装损失。手动仍可试换。修改战斗参数保留勾选，想重新选装请点“推荐组合”。
- **查出处**。“掉落目标”按职业和职责列少量副本、任务、制造候选。已穿戴或背包中已有的同 ID 物品会跳过。背包和目标分开计算，切换来源、职责、套装保护或刷新会重选方案。未检查银行、任务完成状态和全部掉落条件。
- **留意人物状态**。以实际使用的天赋、形态和增益打开面板。换装、切形态时会刷新。背包、增益或天赋变化后请手动刷新。德鲁伊先变熊再看坦克数据。战斗中面板自动关闭，脱战可重新打开。

| 模板 | 主指标 | 判断依据 |
| --- | --- | --- |
| 治疗 | 有效 HPS | 有效治疗、原始治疗、施法次数、连续施法时间、治疗加成 |
| 法术 | 单体 DPS | 法术强度、命中、暴击、耗蓝与回蓝 |
| 近战和远程 | 基础攻击 DPS | 武器秒伤、攻击强度、命中、暴击、急速 |
| 坦克 | 平均有效生命 | 护甲、物理减伤、防御、躲闪与招架、五系抗性和所选法术平均抵抗比例 |

**模拟适合比较装备，不代表实战日志。** 模板以 60 级为基准，低等级只作参考。法系采用单目标直接施法。物理未模拟完整技能循环。坦克的平均有效生命含随机闪避期望，不能保证承受某次爆发。未还原套装断点、主动饰品、触发、宠物和移动。识别部分简中常驻附魔，未识别的效果会提示。假定消耗品与临时增益不变。当前双手武器换单手时，要换装后刷新才能继续比较副手。具体算法见 [MODEL.md](MODEL.md)。

## 操作和数据

| 命令 | 功能 |
| --- | --- |
| `/glens` 或 `/gearlens` | 打开或关闭窗口 |
| `/glens heal`、`/glens caster`、`/glens melee`、`/glens ranged`、`/glens tank` | 直接选择模板 |
| `/glens icon` | 隐藏或显示入口 |
| `/glens reset` | 重置窗口、入口位置和模拟参数 |

插件仅在本地比较。不会装备物品、施法、发送聊天或上传角色资料。每个角色的 SavedVariables 只保留职责、模拟参数及图标偏好。游戏无须安装外部运行库。卸载时删除 AddOns 内的 GearLens 文件夹即可。

## 开发与验证

- 在仓库根目录用 Lua 5.1 运行 `lua tests/model.lua`、`lua tests/scan.lua`、`lua tests/plan.lua`。覆盖独立施法时序、数值边界、附魔、缓存、装备限制、双手占位、筛选与五种模板。
- 只有从源码构建离线演示时才需要 Node.js 22+。执行 `npm ci`、`npm run preview`，生成 `dist/GearLens.html`。安装 Chrome 后运行 `npm run check` 验证页面交互。演示内嵌 Fengari 及所需的许可说明，游戏包不包含浏览器依赖。
- 运行 `python3 tools/package.py` 生成可安装的 ZIP。游戏图标的 TGA 已随源代码提交。如需重绘自制图标，使用安装了 sharp 的 Node 环境运行 `node tools/art.cjs`。
- 已在 Steam Deck 的中文无限服客户端上使用牧师和德鲁伊测试。实机核对了背包、物品比较、常见法杖附魔、套装保护、目标装备、切换模板、猎豹与熊形态。未实测全部职业或用战斗日志校准吞吐量。
