# 北郊 86°F · AC-Fighting

简体中文 · [English](README.en.md)

芝加哥北郊，室温 86°F。房东在客厅练瑜伽。你和清凉之间，只隔着 2.1 秒。

第一人称单人合租生存游戏。熬过第 30 晚可以搬走，续租到第 40 晚有额外结局。退房分数是健康和心态之和，满分 200，任一归零就提前退场。

## 切换语言

在主菜单或按 Esc 暂停后打开 **设置 / Settings**，选择 **简体中文** 或 **English**。按 1、2 也能切换，按 Esc 返回。第一次启动默认使用简体中文。切换后立即更新菜单、地图、房间标牌和已收到的群消息，不消耗时段。偏好写入存档目录下独立的 `settings.cfg`，不会覆盖租约。

## 在 Mac 上试玩

在克隆下来的仓库根目录打开终端，运行 `./macos.sh play`。用压缩包解压后如果没有执行权限，改用 `bash macos.sh play`。

```sh
./macos.sh editor   # 在 Godot 中打开项目，按 F5 运行
./macos.sh test     # 验证规则、存档、场景交互和地图
./macos.sh build    # 先测试，再生成 build/AC-Fighting.app 和 NOTICE.txt
open build/AC-Fighting.app
```

项目使用 [Godot 4.6.3 Standard](https://godotengine.org/download/archive/4.6.3-stable/) 和 GDScript。脚本先查找项目里的 `.tools/Godot.app`、`/Applications/Godot.app` 和 PATH 中的 `godot`。找不到时自动下载官方通用版到 `.tools/`。也可以指定已有的可执行文件。

```sh
GODOT="/Applications/Godot.app/Contents/MacOS/Godot" ./macos.sh play
```

macOS 预设同时支持 Apple Silicon 和 Intel，使用本地临时签名，未做 Apple 公证。直接在 Mac 上运行源码即可试玩。对外分发前请参考 [Godot 的 macOS 导出说明](https://docs.godotengine.org/en/4.6/tutorials/export/exporting_for_macos.html)。预设里的 `games.acfighting.northshore` 仅供开发使用。

## 在 Windows 上试玩

Windows x64 双击 `windows.cmd` 直接运行，或在 PowerShell 中选择命令。脚本使用系统的 PowerShell、curl.exe 和 tar.exe，在 `.tools/` 中安装便携版 Godot。

```powershell
.\windows.cmd play
.\windows.cmd editor
.\windows.cmd test
.\windows.cmd build
```

Windows 打包生成 `build/AC-Fighting.exe` 和带声明的 `build/AC-Fighting-Windows.zip`，未签名。

两个平台都只在 `build` 且缺少发布模板时下载约 1.26 GB 的官方模板包，校验后只解出当前平台所需文件。Mac 的模板保存到 `~/Library/Application Support/Godot/export_templates/4.6.3.stable/`。下载地址使用 Godot 官方 GitHub Releases，版本和 SHA-512 见 [tools/godot.cfg](tools/godot.cfg)。正常试玩不需要模板或 Lean。

## 操作与存档

入住时抽签或自选房间。走动和观察不耗时，每天通常有 3 个行动时段。回到自己房间，对着床按 E 选择过夜。每次结算行动时自动保存，续玩时回到自己的卧室。确认新房间会覆盖同一台电脑上的现有进度。

- macOS 存档在 `~/Library/Application Support/AC-Fighting/lease_v1.save`。
- Windows 存档在 `%APPDATA%\AC-Fighting\lease_v1.save`。

| 按键 | 用途 |
| --- | --- |
| WASD、鼠标 | 移动、转头 |
| E 或左键 | 靠近物件后互动 |
| 温控器前按住左键 | 保持 2.1 秒开机。发现阿姨要转头，提前松手装作看画 |
| 温控器前按 Q | 消耗一次人情，让室友掩护开机 |
| 空格或左键 | 马桶塞指针进绿区时按下 |
| Tab 或 M | 打开、收起合租地图 |
| 地图内 Q / E、左右键、滚轮 | 预览其他楼层，也能用鼠标点楼层标签 |
| 地图内 H | 隐藏或显示地点名称 |
| P、B、Esc | 合租群、购物、返回或暂停 |
| 方向键、R、空格 | 在冰箱挪动、旋转、确认摆放 |
| 数字键或鼠标 | 选择菜单选项 |

## 合租生活

第 1、8、21、31 天起，每晚健康和心态各有 1、2、3、5 点合租疲劳。每留一个时段早睡，最多抵掉 2 点。床边能看到过夜前后的两项数值、逐项原因和提前退租预警。早餐在夜间结算后才生效。

饭盒放进自己的格子能保住一份小早餐，借位能放大份。越界放大份有风险，贴名字可降低被扔的概率。阿姨去澳洲时冰箱没人管，机器人则跟不上脏乱增长的速度。二楼可以先试窗帘和晚风，B01 可提前找室友约好今天不开空调。

机制和后续提案见[设计笔记](docs/DESIGN.md)，数值与模拟方法见[平衡报告](docs/BALANCE.md)。两份文档都包含剧透。

## 合租地图和状态栏

按 Tab 打开所在楼层的俯视图。红色箭头标出你的位置和朝向，金色钥匙标出你的卧室。鼠标悬停在右侧地点列表上可以定位。预览其他楼层不移动角色，也不消耗时段。地毯积水会出现在地下室地图上，阿姨和室友的行踪保密。

左上角显示健康、心态、可用时段、现金和人情。行动后会短暂显示数值增减，绿色代表有利变化，红色代表不利变化。健康或心态降到 25 及以下时会出现警示。睡前可查看夜温和预计损耗。

## 三层住宅

| 楼层 | 房间和设备 |
| --- | --- |
| 2F | 201 画室、202 星空房、卫生间、阅读区。晴天白天更热 |
| 1F | 101 花房、102 琴房、卫生间、开放厨房、客厅、前门。温控器在厨房和客厅之间 |
| B1 | B01 录音间、洗衣房、风机和杂物间。独住，窗外是车道 |

楼梯在地图西侧。一楼餐岛旁的楼梯南口上二楼，厨房旁的北口下地下室。两层都有厕所，轮到你打扫时任意完成一处即可。左上角是你当前所在位置的温度，床边预览用的是卧室夜温。

第一轮建议先住二楼。留意窗台的夹子，试试天气和窗帘对室温的影响。第二轮选 B01，听听风机运转的声音。第 2 天有阵雨，第 5 天有暴雨，之后天气随机变化。

按 P 查看最新消息。暴雨后可以在群里请人帮忙，或答应去 B01 帮忙。两个人到齐后，走到 B01 对准地毯按 E 清积水。清完还有潮气，开空调再做一件消耗时段的事，或者保持制冷过夜。睡前能看到具体损耗。

## 第一晚试试

先听一次瑜伽垫的声音，等阿姨移开视线再开机。帮室友挪一次车，油钱加上初始预算刚好够买风扇。如果还要处理厕所，可以花最后一个时段自己上，也可以留出这个时段去吃饭，付 $10 免值日。

## 项目结构

游戏用 Compatibility 渲染器。主场景 [main.tscn](main.tscn) 在运行时搭起整栋房子，编辑器里按 F5 查看完整场景。

| 路径 | 职责 |
| --- | --- |
| [scripts/main.gd](scripts/main.gd) | 移动、视线、预警、交互、界面切换和存盘 |
| [scripts/lease.gd](scripts/lease.gd) | 每日事件、行动条件、结算和存档字段 |
| [scripts/world/](scripts/world/) | `house.gd` 负责三层住宅、楼梯和雨水，`interior.gd` 生成人物和家具 |
| [scripts/map/](scripts/map/) | `floor_plan.gd` 依照场景坐标缓存底图，`furniture.gd` 绘制家具，`map_view.gd` 叠加动态状态 |
| [scripts/ui/](scripts/ui/) | `hud.gd` 绘制双语界面，`stickers.gd` 提供矢量图标 |
| [scripts/i18n/](scripts/i18n/) | `language.gd` 负责语言偏好和消息显示，`english.gd` 维护中文原文到英文的对照表 |
| [scripts/sound.gd](scripts/sound.gd) | 合成提示音 |
| [tests/](tests/) | 规则、场景测试、模拟和可选的 Lean 数学证明 |
| [tools/](tools/) | 引擎版本、下载校验值和发行声明生成脚本 |

新增家具时，用 `plan.place()` 登记摆放位置，并补上对应的俯视图案。界面使用系统字体。新增文案时请同步维护中英文和格式占位符，提交说明用英文。两端的 `test` 都会检查两种语言。平衡复测可运行 `./macos.sh balance` 或 `.\windows.cmd balance`。如需截取各场景，使用带图形界面的 Godot 可执行文件运行以下命令。

```sh
godot --path . --script tests/scene.gd -- --test --capture
godot --path . --script tests/scene.gd -- --test --capture --english
```

测试存档、截图和模拟 CSV 写入 `test-results/`，与正式存档隔离。引擎、导入缓存、构建产物、测试输出及个人签名文件均不入库。

## 试玩范围与声明

当前为单人原型。室友掩护通过指令触发，挪车在门口结算，叔叔通过事件和消息出现。暂无联机、匹配和支付功能。

楼房、人物和声音均由项目代码生成。真实故事只作灵感，人物与对话经过虚构。引擎采用 [Godot MIT 许可](https://godotengine.org/license/)。分享构建产物时请一并保留 `build/NOTICE.txt`。
