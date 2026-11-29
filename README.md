> **AI 生成标识**
>
> 本 README 由 AI 生成初稿（架构梳理与优劣分析部分），作者审阅后发布。文中对项目的所有描述均基于对仓库代码与资源的实际阅读，未使用推测性内容。

# Copy Helltaker

用 **Godot 4.7** 从零复刻 *Helltaker* 的核心玩法：格子推箱、步数限制、对话分支、彩蛋收集，以及第九关的即时制 BOSS 战。

个人求职作品 / 学习项目，2026-08-29 起约 22 天完成主线。
规模：83 个 GDScript（约 150 KB）、66 个场景、304 个对话资源。

> **非官方项目**：不含任何原游戏代码，美术 / 音乐 / 字体素材均来自原版 *Helltaker*，仅用于学习演示，版权归原作者，**请勿商用**。

---

## 目录

- [玩什么](#玩什么)
- [怎么跑](#怎么跑)
- [操作](#操作)
- [技术实现](#技术实现)
- [优点](#优点)
- [缺点 / 待改进](#缺点--待改进)
- [仓库结构](#仓库结构)
- [存档与设置](#存档与设置)
- [致谢](#致谢)

---

## 玩什么

**第 1~8 关：格子推箱**

每关有固定步数，玩家在格子上移动，把石头、骷髅推到合适位置，踩到指定终点即过关。要素包括：

- 地刺 4 种生命周期（常驻 / 随步数起落 / 反向 / 计时消失），踩上去额外扣步数并触发震动
- 钥匙与上锁的门、可踢动的石头、可被砸碎的骷髅敌人
- 每关有提示对话（L 键），通关有收尾对话，部分关卡带分支选项

**第 9 关：即时制 BOSS 战**

从回合制改成实时：地板持续向上滚动、两侧光链追击、地刺按节奏刷新，以 10 帧间隔做碰撞判定，4 个小阶段 + 首尾各一段剧情演绎。

**家园与彩蛋**

和 9 位恶魔对话解锁支线，散落 3 个彩蛋碎片（存档持久化），集齐后开启隐藏章与结局。

**完整闭环**

进入游戏 → 主菜单 → 章节选择 → 关卡 / 家园 → 真结局 / 死亡演绎 → 制作名单，含统一的异步加载转场。

---

## 怎么跑

1. 需要 **Godot 4.7**（Standard 版即可，不需要 .NET）。项目为 `config/features="4.7"`，低版本打开会提示升级。
2. `git clone` 后用 Godot 导入 `project.godot`，首次会导入 1000+ 个资源，等进度条走完。
3. 按 F5 运行。

渲染：`Forward Plus`，Windows 下默认走 `d3d12` 驱动（`rendering_device/driver.windows`），其他平台忽略该项。

---

## 操作

| 操作 | 键位 |
|---|---|
| 移动 / 切换选项 | `WASD` 或方向键 |
| 确认 / 下一句对话 | `空格` 或 `回车` |
| 暂停与设置 | `Esc` |
| 重置本关 | `R` |
| 查看提示 | `L`（第八关刻意没有提示） |

---

## 技术实现

- **数据驱动对话**：`script/resource/cc_data.gd` 定义 `CcData` 资源，每句台词一个 `.tres`，包含说话人、正文、选项、立绘、CG、对错分支、以及一个"特殊演出"枚举。`resource/cc_data/` 下按关卡与场景分目录，共 304 个。加台词不需要改代码。
- **一套对话 UI 复用三处**：`scene/level/l/help.gd` 同时承担关卡提示、过关对话、BOSS 前演绎，靠状态位与来源标志区分行为。
- **信号总线解耦**：`LevelBus` / `CcBus` / `SideImageBus` 三个 autoload，模块之间只发信号，不互相持有引用。
- **统一异步转场**：`system/manager/scene_manager.gd` 用 `ResourceLoader.load_threaded_request` 异步加载，配合 `Loading` 的卷帘黑幕过渡。
- **关卡数据化**：8 个关卡共用 `scene/level/level.gd` + `level_base.tscn`，每关只填 `@export` 字段（步数、石头纹理表、地刺坐标、彩蛋位置、胜负点、对话数组）。
- **地图双索引**：`scene/level/game_tile_map.gd` 同时维护 `{节点: 格子}` 与 `{格子: [节点]}` 两张表，支持一格多物，并带像素↔格子对位校准。
- **第九关复用**：BOSS 战沿用同一套地图与角色代码，改为逐帧滚动 + 固定间隔检测。

---

## 优点

1. **内容与表现分离得比较彻底**。台词、立绘、分支、演出触发全在资源里，改剧情不碰脚本；关卡差异也全部落在 `@export` 数据上，8 个关卡共用同一套关卡脚本（个别关卡的额外演出另有小脚本）。
2. **组件复用度高**。对话 UI、立绘、CG、选项条都是可复用组件，`TextContent` / `SideImage` / `SeleteButtons` 在菜单和关卡内共用。
3. **模块间零直接引用**。跨模块调用一律走信号总线，删改某个模块不容易牵连全局。
4. **游戏闭环完整**。从启动 logo、加载转场、章节选择，到真结局、死亡演绎、制作名单、彩蛋存档，没有半截流程。
5. **即时制改造没有另起炉灶**。第九关在原有地图/角色代码上扩展，而不是复制一份新系统。
6. **注释密度高**。几乎每个文件头都有职责说明，关键 hack 处也写了原因（甚至写了"这里是硬编码"）。
7. **没有第三方依赖**。纯 Godot + 原生资源，克隆下来即可导入。

---

## 缺点 / 待改进

1. **魔法数字散落**。地块像素 `67` 在 `hero.gd`、`box.gd`、`skeleton.gd`、`chain_angle.gd`、`boss_room.gd` 里各写了一次，而 `GameMap.TILE_SIZE` 早就定义了常量却没被复用。
2. **关卡号判断分散**。`[8].find(level_index)`、`level_index == 9`、`level_index == 102` 之类的判断散在 6 个以上文件里，加一关要改多处。
3. **剧情文本有两套来源**。绝大多数台词在 `.tres` 里，但死亡提示写在 `level_manager.gd`、章节名写在 `level_selete.gd`、主菜单三项写在 `menu.gd`，和"数据驱动"的设计自相矛盾。
4. **分支判题是硬编码**。`LevelManager._selete_answer_judge()` 用 `match level_index` 写死每关正确选项的下标，选项顺序一改就会错。
5. **演出编排靠字面量**。`boss_room.gd` 等文件里是几十个字面量坐标与 `set_delay(0.6+0.1+0.075*2)` 这样的时间叠加，可读性全靠注释撑着，改节奏很痛苦。
6. **命名不统一且有拼写错误**。`stoen`(stone)、`selete`(select)、`calrtop`(caltrop)、`sin_psition`(position)、`extra_gg_of_level_*`…其中 `stoen` 是 `@export` 变量名，改名会牵动所有关卡场景，属于历史债。
7. **时序靠约定**。全局状态用 autoload + 信号 + `await` + 延迟混合表达，缺少显式状态机；个别地方还用了 `call_deferred("_set_game_state", ...)` 这种字符串调用，改名不会报错、只会静默失败。
8. **没有测试与 CI**。回归验证全靠手动跑流程，改一处底层逻辑要重玩一遍。
9. **音效系统尚未完成**。目前只有 `SoundManager` + `SoundBus` 一个 BGM 播放框架（仅主菜单触发一次），暂停界面里的音乐 / 音效档位还只是纯 UI，没有接音频总线；移动、踢箱、受伤、翻页等短音效素材也还没落地。
10. **资源未优化**。素材是原游戏的原始文件，约 72 MB，没做裁剪、压缩或图集合并。

---

## 仓库结构

```
asset/helltaker/        原游戏素材：texture / music / font
resource/cc_data/       对话与配置资源（.tres），按关卡、场景分目录
scene/                  场景与挂在场景上的表现脚本
  entity/               英雄、恶魔、骷髅敌人
  level/                关卡、地图、装饰物、第九关 BOSS
  menu/                 主菜单、章节选择、对话 UI 组件
  loading/ pause_ui/ credits/ ...
script/                 CcData 资源定义、Obstacle / Vfx 基类、shader
system/
  manager/              SceneManager / LevelManager / ProgressManager / SoundManager
  bus/                  LevelBus / CcBus / SideImageBus / SoundBus
  helper/               SceneHelper / LevelHelper / TweenHelper / MathHelper
```

---

## 存档与设置

| 内容 | 路径 |
|---|---|
| 彩蛋收集存档 | `user://easter_egg_find_data.tres` |
| 存档实际位置（Windows） | `%APPDATA%\Godot\app_userdata\Copy Helltaker\` |

---

## 致谢

- 原版游戏 **Helltaker** by Łukasz Piskorz（vanripper）
- 音乐 **Mittsies**
- 字体 Amiri / Crimson Pro / Segment 7

素材版权归上述原作者所有，本项目仅作学习与展示用途。
