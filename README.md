<p align="center">
  <img src="docs/assets/cover.jpg" width="100%" alt="逆潮 · 远岸 / UNDERTOW — FAR SHORE">
</p>

<p align="center">
  <a href="https://github.com/Cupid-qrq/undertow-far-shore/releases/tag/v2.0.0"><strong>Windows x64 下载</strong></a> ·
  <a href="docs/PLAY.txt">操作手册</a> ·
  <a href="docs/development.md">构建与测试</a> ·
  <a href="licenses/SHORE.md">素材署名</a>
</p>

**《逆潮 · 远岸》** 是一款基于 Godot 4.5.1 的单人剧情 FPS。游戏记录玩家最近 4.5 秒的移动与射击，让过去的自己在当前场景中协同作战。

## 快速开始

- **游玩**　完整解压发行包，保留同目录的 `UNDERTOW.pck`，双击 `UNDERTOW.exe` 即可离线游玩。
- **开发**　用 Godot 4.5.1 标准版导入 [game/project.godot](game/project.godot)，资源就绪后按 <kbd>F5</kbd> 运行。

## 技术栈与源码导览

| 模块 | 实现 | 代码入口 |
| --- | --- | --- |
| 运行时 | GDScript · Forward+ 渲染 · 120 Hz 物理更新 | [主场景](game/main.tscn) · [主循环](game/src/main.gd) |
| 战斗回声 | 沿原轨迹回放，每次开火重新选取最近的可见目标 | [采样与射击](game/src/afterimage.gd) · [姿态回放](game/shore/crew/shadow.gd) |
| 场景与动画 | 脚本生成关卡，手部与刀身分别插值 | [关卡](game/shore/maps) · [潮刃](game/shore/crew/petrel.gd) · [着色器](game/shore/shaders) |
| 中文配音 | Qwen3-TTS 离线合成，随包提供 299 句成品音频 | [制作记录](dev/shore/dub/README.md) · [字幕校验](dev/voices.py) |
| 构建与测试 | PowerShell 导出 Windows 版本，Python 驱动关卡回归 | [构建](dev/build.ps1) · [资源检查](dev/check.py) · [回归测试](dev/shore/verify.py) |

<p align="center">
  <a href="game/shore/maps/blue_line.gd"><img src="docs/assets/skyway.webp" width="49%" alt="蓝线快车实机演示，点击查看关卡脚本"></a>
  <a href="game/shore/crew/petrel.gd"><img src="docs/assets/petrel.webp" width="49%" alt="潮刃实机演示，点击查看动作插值与衔接"></a>
</p>
<p align="center"><sub>蓝线快车　·　潮刃　｜　点击实机片段查看源码</sub></p>
