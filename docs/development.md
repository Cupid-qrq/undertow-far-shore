# 构建与测试

[返回首页](../README.md) · [操作手册](PLAY.txt) · [声音制作](../dev/shore/dub/README.md)

## 运行项目

用 Godot **4.5.1 标准版**导入 [game/project.godot](../game/project.godot)，首次导入完成后按 F5。项目使用 Forward+，游戏所需的模型、贴图、字体、音乐和对白都随源码提供。第一次导入可能需要几分钟，编辑器已配置串行导入以避免多份字体同时导入时偶发退出。

## 导出 Windows x64

以下命令从仓库根目录运行，使用 PowerShell 和 Python 3.11 或更新版本。首次配置需要联网，脚本会下载并校验 Godot 编辑器、Windows 发布模板和 rcedit。工具保存在 `.tools/`，与本机已有的编辑器分开。

```powershell
python -m pip install requests
python -X utf8 dev/check.py
.\dev\build.ps1 -Bootstrap
```

运行 `build/windows/UNDERTOW.exe`。后续导出可省略 `-Bootstrap`。默认只生成可运行目录，添加 `-Archive` 才会在 `build/` 下打包。程序为未签名的本地构建，分发时请保留同目录的 PCK、操作手册与许可文件。

## 验证改动

`dev/check.py` 只使用 Python 标准库，检查导入配置、静态资源路径、glTF 依赖，以及 299 句对白的校验值和字幕对应关系。动态加载的地图和交互由引擎测试覆盖。

```powershell
$app = "build/windows/UNDERTOW.exe"
.\dev\verify.ps1
python -X utf8 dev/shore/verify.py --app $app --jobs 3 --stress
```

第一条验证命令覆盖前传、无尽与夜航等 11 项场景。第二条执行 80 项远岸测试，包括多帧率切刀、主线连续通关、回信、救援和水下外传。测试以脚本驱动，保存到独立的测试目录。只检查装备和节拍可用 `--only petrel recital` 替换 `--stress`。

单独运行画面检查或性能采样时，先关闭其他占用显卡的任务。

```powershell
python -X utf8 dev/shore/renderqa.py --app $app --force
python -X utf8 dev/shore/performance.py --app $app
```

<p align="center">
  <img src="assets/sailing.jpg" width="32%" alt="白鹭号，鲸群跃出海面">
  <img src="assets/whalefall.jpg" width="32%" alt="鲸眠港，海底邮局">
  <img src="assets/observatory.jpg" width="32%" alt="凝海天文台，极光与观测阵列">
</p>

渲染检查用 13 组脚本输入验证菜单、视野比例、摄影、潜游和节拍等场景。性能工具独立运行，不使用固定帧率。两者都把结果写到 `qa/shore/`。实机演示片使用编排输入和离线录制，帧率以独立性能采样为准。

### 2.0 本机测试记录

| 设备 | 画质与分辨率 | 六段实战的平均帧率范围 |
|---|---|---:|
| GeForce RTX 4060 Laptop | 极致 · 1920 × 1080 | 90.8–135.0 FPS |
| Radeon 780M | 流畅 · 1280 × 720 | 54.0–73.8 FPS |

两种配置取自同一台笔记本。每种配置记录 48 个固定机位和六段实战，共 17,820 帧。实战每段连续采样 1,050 帧，启用完整界面、机体与特效。关闭垂直同步和帧率上限，内部比例 100%，排除加载与预热。采用屏幕外渲染和虚拟音频，未测量真实显示、手柄和音频设备延迟。

## 项目索引

| 入口 | 用途 |
|---|---|
| [game/src](../game/src) | 程序入口、输入、存档、基础渲染和七号站前传 |
| [game/shore](../game/shore) | 主线、地图、角色、装备、音频和界面 |
| [game/shore/qa](../game/shore/qa) | 测试输入、关卡回归和帧时间采样 |
| [dev/shore/studio](../dev/shore/studio) | 离线模型生成 |
| [dev/shore/dub](../dev/shore/dub) | 配音台本、选段、重混和字幕工具 |
| [dev/shore/foyer](../dev/shore/foyer) | 离线放映室和浏览器检查 |
| [licenses](../licenses) | 引擎、字体、采样和素材的来源与许可 |

游戏封面、天空和部分平面插画使用了生成式图像工具，详见[素材来源与署名](../licenses/SHORE.md)。

美术制作、模型生成、录片和重混有各自的开发依赖。它们按需使用，通常需另备原始素材、模型权重或音频干声。FFmpeg 可放在系统 PATH 或项目内的 `.tools/ffmpeg.exe`。源码仓库不含本地发行目录、录制母片、历史构建、模型权重和测试缓存。
