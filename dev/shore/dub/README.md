# 逆潮 · 远岸　声音制作记录

[逐句台本](direction.psv)　·　[入选记录](session.json)　·　[构建与测试](../../../docs/development.md)

## 先听哪一段

《那盏灯还亮着》时长两分钟，可在离线收藏版的「放映室 → 电台」中分段收听。短剧取自游戏里的 24 句话，按海岸、码头、船内和风浪重新编排环境、配乐与声像。打开「对白档案」还能按角色、地点、原文或编号检索。完整目录会透露剧情。

|起点|段落|听感重点|
|---|---|---|
|00:00|两张票|小满回忆父亲，录音机里传来小时候的她，街边摊贩隔着人群互相应和。|
|00:26.60|末班车|车站广播声退到远处，父亲弯腰告别，女孩追问，父亲的回答已经在车窗外。|
|00:52.43|十七年后|成年小满和白鹭接到一封信。对讲机、近处的答话与旧录音交替出现。|
|01:14.05|海峡来电|船员呼救、领航员接线，船长先安抚对方。汽笛、发动机和远处的合唱把两段时间接在一起。|

## 从台词到母带

项目在本地用 [Qwen3-TTS](https://github.com/QwenLM/Qwen3-TTS) 生成普通话。没有向模型提供真人样本。语音文件已随游戏保存，播放时不联网，不需要推理模型、麦克风或 Python。角色音色、语言节奏和情绪由合成模型与剪辑共同形成。听者仍可能在短促的喊声、地名和有口音的台词里听到合成痕迹。

- 保留了 299 个游戏事件编号，其中远岸 269 个，七号站前传 30 个。273 句的字幕与上一版有改动，录音全部重制。15 个角色标签将成年小满和童年小满分别记名，车站广播、列车员、灯匠、邮递员、面摊老板、渡轮船员分别有自己的声音。
- [台本](direction.psv)每行依次是编号、情境、字幕。情境交代当时的动作、对话对象和情绪。实际输入中的停顿、读音替换和强弱要求保存在[录音记录](session.json)。林川在车窗边的第一句话是对女儿说的，走远以后才转身喊。两句话的声量、距离和背景不同。
- 六批共产生 1,574 条候选。试音 75 条，两轮完整演绎 598 条，角色设计 100 条，收敛演法 267 条，参考声线续录 298 条，情境补录 236 条。[粗选](pickups.py)依据音节差异、速度、候选时长、音高与声纹接近程度排列，再按上下文试听和修订。[明确指定](edits.json)的 138 条会覆盖排序。其余沿用筛选结果。[最终剪辑单](approved.json)完整记录每句去向。
- 入选声音的引擎分布为 [CustomVoice](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-CustomVoice) 90 条，[VoiceDesign](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-VoiceDesign) 8 条，[Base](https://huggingface.co/Qwen/Qwen3-TTS-12Hz-1.7B-Base) 201 条。Base 只使用本项目生成的 26 段同角色参考音频。声音工作室包里保留入选干声、用到的参考段和参数。重复的参考段只存一份。
- [母带脚本](master.py)在 24 kHz 单声道干声上切除多余留白、调整齿音和动态、均衡音色，随后送入九种立体声环境。它们包括贴身独白、近场、街头、船内通话、海事电台、广播厅、回声大厅、旧磁带和留声信。听众正前方保留直达声。短延时反射和少量底噪按场景加入。母带逐句测量短时能量和整句响度，再用四倍升采样检查解码峰值。
- 游戏的「影院」「对白优先」「夜间」三档独立于语音素材。在「声音与字幕」页可按空格试听、逗号和句号换段。六段开场、关内过场、船舱遗音和回信按实际语音时长推进。设置、实战字幕和章节电台读取成品波形。

## 不需要模型的复核与重混

下列命令均从源码根目录运行。仅核对 299 个语音文件的 SHA-256、台词和人物对应关系时，用 Python 3.10 或更高版本即可。

```powershell
python -X utf8 dev/voices.py
```

如有独立的声音工程包 `UNDERTOW-FarShore-Studio.zip`，请将它解压到源码根目录，确保 `qa/shore/adr` 与 `game` 同在此项目下。该包单独保存，内含 307 个 24 kHz 32 位浮点 WAV、307 份同名生成记录、带表头的录音表、说明与校验清单。安装本次使用的 Python 3.13 音频环境，然后运行以下命令。

```powershell
python -m venv .venv-sound
.\.venv-sound\Scripts\python.exe -m pip install -r dev/shore/dub/requirements.txt
.\.venv-sound\Scripts\python.exe -X utf8 dev/voices.py --render
```

重混文件放在 `qa/shore/adr/mix`，不会覆盖游戏。检查后可以追加 `--apply`，一同更新字幕、时长表、预览和遗音波形，再重新导出游戏。声音表中有最终文件的流编号。[Ogg 分页规则](https://www.xiph.org/ogg/doc/framing.html)允许重算页校验值。母带脚本重用每句的流编号，避免音频相同、封装编号随机导致文件摘要不同。本机使用 libsndfile 1.2.2，从独立解压的干声重混后，299 个文件的 SHA-256 均与游戏一致。不同平台、库版本或改过的参数可能影响结果。

## 补录与自动检查

仅需重混和编译游戏时可以略过。本次语音推理在独立的 Python 3.12 环境上运行，使用 NVIDIA RTX 4060 Laptop GPU、PyTorch 2.8.0+cu128、BF16、SDPA、[Faster Qwen3 TTS](https://github.com/andimarafioti/faster-qwen3-tts) 0.5.4、qwen-tts-hf 0.1.1.post1、transformers 5.15.1、tokenizers 0.22.2。权重和推理环境不随项目分发。将需要的完整模型目录和其中的 speech_tokenizer 放到 `.tools/qwen-ad` 下，沿用模型原名。以一条短句的新录音为例，执行以下命令会在独立目录生成文件。

```powershell
python -X utf8 dev/shore/dub/studio.py revision --model actor --keys h02 --takes 1 2
```

每个 WAV 旁的 JSON 包括台词、角色、模型、输入、提示词、温度、采样参数和种子。若要试配新声音，请用独立的会话名，以免覆盖已批准的源文件。候选文件在 `qa/shore/adr/<会话名>`。修改剪辑单后再重混。模型、CUDA 版本和硬件会影响重新生成的波形，重现交付的混音请直接使用提供的干声。

[回听工具](listenback.py)使用 sherpa-onnx 2.0.4、[SenseVoice](https://k2-fsa.github.io/sherpa/onnx/sense-voice/pretrained.html)、[CAM++](https://huggingface.co/csukuangfj/speaker-embedding-models/blob/main/3dspeaker_speech_campplus_sv_zh-cn_16k-common.onnx)、pypinyin 0.55.0 和 RapidFuzz 3.14.7，所用本地文件为 `.tools/voice-quality/model.int8.onnx`、`tokens.txt`、`campplus.onnx`。它把成品重采样到 16 kHz，分别核对字幕、估计基频并计算同一角色的语音特征相似度。识别文字转成不计声调的音节序列，再按编辑距离标出可疑句。地名、儿化和口音会导致误报。新旧台词有变化，自动分数不能衡量表演质量。

[短剧编辑](shortwave.py)、[影片定位与字幕](timedtext.py)和[声轨比对](slate.py)使用完整制作工作区内的原始实机录制、音乐分轨和 FFmpeg。短剧的 MP3、LRC 和字幕随收藏包提供。游戏和源文件只依赖各自目录中的成品资源。

## 影片里的对白

剪片时把旧录音与新录音分开保存，先对照引擎的触发帧，在原片中寻找每句实际开始和结束的位置。镜头切在两句之间。实录中从 00:51 开始的童年求救与成年小满的回答，来自同一段连续录制。浮灯市的旧放映机播放父亲的留言，对应 01:30 附近。各段的角色标签和字幕从游戏台本读取。

另做一次不知道脚本和时间点的扫描。工具对每条录音选取开头、中间、末尾的有声片段，在解码后的成品中查找相关峰。短音节有时会重复，所以还要在每个候选位置复核整句话，并保留被排除的片段。最后才把位置与字幕表比对。这两项检查会在 `qa/shore/metrics/` 生成 `dialogue-films.json` 和 `film-matches.json`。

在保留原始录屏、旧版素材和完整媒体的制作工作区可运行以下命令。为了防止旧录音进入游戏，发行包不含用于比对的 `qa/shore/adr/old`。

```powershell
python -X utf8 dev/shore/dub/timedtext.py
python -X utf8 dev/shore/dub/slate.py --banks game,old media/FarShore/Voices.mp3 media/FarShore/Gameplay.mp4 media/FarShore/UNDERTOW-FarShore.mp4 media/FarShore/Petrel.mp4 media/FarShore/Motion/Wings.mp4
python -X utf8 dev/shore/dub/reviewfilm.py
```
