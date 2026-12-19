<p align="center">
  <img src="docs/assets/cover.jpg" width="100%" alt="逆潮 · 远岸 / UNDERTOW — FAR SHORE">
</p>

<p align="center">
  <a href="https://github.com/Cupid-qrq/undertow-far-shore/releases/tag/v2.0.0"><strong>Windows 下载</strong></a> ·
  <a href="docs/PLAY.txt">操作手册</a> ·
  <a href="docs/development.md">开发指南</a> ·
  <a href="licenses/SHORE.md">署名</a>
</p>

**《逆潮 · 远岸》** 是一款单人剧情 FPS。战斗回声会重演你过去 4.5 秒的移动与射击。

## 快速开始

- **游玩**　解压 Windows x64 发行包，运行 `UNDERTOW.exe`。
- **开发**　用 Godot 4.5.1 标准版导入 [game/project.godot](game/project.godot)，资源就绪后按 <kbd>F5</kbd>。

## 技术栈与源码导览

| 模块 | 实现与入口 |
| --- | --- |
| Godot | [主场景](game/main.tscn) · [GDScript](game/src/main.gd) · Forward+ 渲染 · 120 Hz 物理更新 |
| 回声 | [姿态插值](game/shore/crew/shadow.gd)还原动作，[开火时](game/src/afterimage.gd)重新选取最近的可见目标。 |
| 画面 | [关卡脚本](game/shore/maps)搭建场景，[着色器](game/shore/shaders)绘制特效，[潮刃](game/shore/crew/petrel.gd)采用双轨动画。 |
| 配音 | Qwen3-TTS [离线合成](dev/shore/dub/README.md) 299 句普通话对白，游戏内直接播放。 |
| 工具 | PowerShell [构建](dev/build.ps1)，Python 3.11+ 执行[资源检查](dev/check.py)与[回归测试](dev/shore/verify.py)。 |

<p align="center">
  <a href="game/shore/maps/blue_line.gd"><img src="docs/assets/skyway.webp" width="49%" alt="蓝线快车实机演示，点击查看关卡脚本"></a>
  <a href="game/shore/crew/petrel.gd"><img src="docs/assets/petrel.webp" width="49%" alt="潮刃实机演示，点击查看动作插值与衔接"></a>
</p>
<p align="center"><sub>蓝线快车　·　潮刃　｜　点击实机片段查看源码</sub></p>
