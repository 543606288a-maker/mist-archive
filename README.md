# 迷雾档案（Mist Archive）

《鸿蒙高级应用开发工程师认证》期末大作业，选题**主题一：迷雾档案——校园线索推理与多结局探索 App**。项目为**独立完成**，使用 HarmonyOS ArkTS / ArkUI 开发，单 `entry` 模块，包名 `com.mistarchive.app`。

> GitHub 仓库地址：`<待推送后填写>`　｜　GitHub 账号：`<待填写>`　｜　学号/姓名：`<待填写>`

## 一、功能

玩家以调查者身份进入校园古籍调包疑案，在 3 个场景中调查 14 个事件节点、收集 6 条线索、完成 3 条有先后依赖的推理链，最后指认嫌疑人、事件性质并提交关键物证，触发 2 个不同条件的结局。

- **标题页**：开始调查 / 继续调查 / 重新开始（带二次确认）；展示存档摘要与玩法说明。
- **调查现场**：阶段进度条与百分比动画、关键状态标签、三场景横向切换、当前场景主视觉与描述、热点列表（已调查 / 可调查 / 未解锁 / 已被毁）、最近三条调查手记、自动存档时间。
- **事件对话**：底部弹层自下滑入；展示事件类型、说话人、段落与条件选项；选择后即时结算线索、标记、场景解锁、打草惊蛇值并给出结果横幅。
- **线索板**：6 条线索双列展示；`@Observed + @ObjectLink` 实现卡片与详情面板联动；未获得线索展示锁定文案。
- **推理验证**：三条推理链按顺序解锁，多选已持有线索验证；失败时区分“缺失”“混入无关证据”“既有缺口又混入无关证据”并记录失败次数。
- **终局判断**：线索 ≥ 3 条后可提交；嫌疑人单选、性质单选、关键物证多选（最多 2 份）；AlertDialog 确认后进入对应结局。
- **结局反馈**：结局徽章、标题、判定依据、正文、线索/推理链/尝试/失败/打草惊蛇统计；支持重新调查或返回标题。
- **核心规则**：打草惊蛇值 0–3；警觉值 ≥ 2 时钟楼旧磁带被毁，`ded_witness` 无法完成，只能进入遗憾结局；林晚信任 + 周启敌对时可通过调解恢复周启线。
- **持久化与恢复**：每次行动后自动写入 Preferences（`mist_archive_store` / `save_slot_main`）；存档带版本号与 FNV-1a 校验；启动时恢复场景、线索、标记、推理链、结局及进行中的事件弹层；损坏存档降级提示且不崩溃。

## 二、开发环境

| 项目 | 版本/说明 |
| --- | --- |
| 操作系统 | Windows 10/11 |
| IDE | DevEco Studio 5.0.13.230 |
| HarmonyOS SDK | 5.0.5(17)（`compileSdkVersion` / `compatibleSdkVersion` 均为 5.0.5(17)） |
| 开发语言 | ArkTS / ArkUI（Stage 模型） |
| 包管理 | ohpm，测试框架 `@ohos/hypium` 1.0.21 |
| 构建工具 | hvigorw（DevEco Studio 内置） |
| Node | 18.20.1（DevEco Studio 内置，`tools/node/node.exe`） |
| 目标设备 | Phone，竖屏，深色主题 |

## 三、架构与流程

![系统整体架构](docs/diagrams/architecture.png)

![核心玩法流程与状态依赖](docs/diagrams/gameplay-flow.png)

详细需求、接口、数据模型与验收方式见 [`docs/软件需求说明书.md`](docs/软件需求说明书.md)。

### 目录结构

```
mist-archive/
├─ AppScope/                         # 应用级配置与图标
├─ entry/
│  ├─ src/main/ets/
│  │  ├─ entryability/EntryAbility.ets      # 启动时绑定存档仓库、深色模式
│  │  ├─ pages/Index.ets                    # 总控：路由、状态刷新、自动存档、弹层
│  │  ├─ views/                             # 标题/调查/线索板/推理/终局/结局视图
│  │  ├─ components/                        # EventSheet、ClueToast
│  │  ├─ common/Theme.ets                   # 主题色与度量
│  │  ├─ model/                             # ContentModels、GameState、GameViews
│  │  ├─ data/GameContent.ets               # 剧情、线索、推理链、结局配置
│  │  ├─ engine/CaseEngine.ets              # 推理引擎与规则
│  │  └─ service/                           # SaveCodec、SaveRepository、SaveStore 及实现
│  ├─ src/test/                             # 29 条 Hypium 用例源码
│  └─ build/                                # 构建产物（已 gitignore）
├─ docs/
│  ├─ 软件需求说明书.md
│  ├─ diagrams/                             # 架构图、玩法流程图（svg + png）
│  └─ 鸿蒙高级应用开发工程师认证-学号-姓名-期末大作业报告.docx
└─ tools/
   ├─ run-tests.js                          # Node 校验执行 Hypium 用例
   ├─ test-results.txt                      # 29/29 通过的原始输出
   └─ build_report.py                       # 报告生成脚本（可填真实学号姓名重生成）
```

## 四、运行方法

### 1. 用 DevEco Studio 打开

1. 安装 DevEco Studio 5.0.13 及以上，确认已安装 HarmonyOS SDK 5.0.5(17)。
2. 打开 DevEco Studio，选择 `File > Open`，打开本仓库根目录 `mist-archive`。
3. 等待 Sync 完成；如 `oh_modules` 缺失，在工程根目录执行：

   ```powershell
   & "C:\Program Files\Huawei\DevEco Studio\tools\ohpm\bin\ohpm.bat" install --all
   ```

4. 在 DevEco Studio 中打开 `File > Project Structure > Signing Configs`，使用华为账号自动签名（或配置已有签名）。
5. 启动模拟器（Device Manager 下载 Phone 镜像）或用 USB 连接 HarmonyOS 真机，点击 Run `entry`。
6. 进入标题页后点击“开始调查”，按“序厅 → 地下闭架区 → 钟楼播音室”的顺序调查，在底部导航“推理”“终局”完成推理链并提交判断。

### 2. 命令行构建 HAP（无需模拟器）

在 PowerShell 中执行：

```powershell
cd C:\Users\x\Doubao\chats\2026-12-17\new-chat-1\mist-archive
$env:DEVECO_SDK_HOME="C:\Program Files\Huawei\DevEco Studio\sdk"
$env:JAVA_HOME="C:\Program Files\Huawei\DevEco Studio\jbr"
$env:Path="C:\Program Files\Huawei\DevEco Studio\tools\node;$env:Path"
& "C:\Program Files\Huawei\DevEco Studio\tools\hvigor\bin\hvigorw.bat" assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

成功标志：输出 `BUILD SUCCESSFUL`，产物位于 `entry/build/default/outputs/default/entry-default-unsigned.hap`（未签名，仅用于验证可构建；真机安装需在 DevEco Studio 中签名后运行）。

> 说明：PowerShell 调用 `hvigorw.bat` 时可能额外打印 `NativeCommandError` 字样，这是批处理输出到 stderr 被 PowerShell 包装所致；以 `BUILD SUCCESSFUL` 与实际产物为准。

## 五、测试方法

### 1. 用例清单（共 29 条）

- `entry/src/test/MistContent.test.ets`（3 条）：内容规模、引用完整性、双结局条件差异。
- `entry/src/test/MistEngine.test.ets`（15 条）：`引擎_Case01`–`引擎_Case15`，覆盖真相线、三类遗憾结局、推理顺序、线索不足、非法参数、未满足条件拦截、空选择、错误组合、重复调查、终局参数、林晚调解、打草惊蛇毁证、进行中事件恢复。
- `entry/src/test/MistPersistence.test.ets`（10 条）：`存储_Case01`–`存储_Case10`，覆盖往返一致、仓库读写、空仓库、空/损坏 JSON、篡改校验、版本不兼容、未知线索、损坏返回 corrupted、清档、旧存档补默认值。
- `entry/src/test/LocalUnit.test.ets`（1 条）：框架断言冒烟。

### 2. 执行方式

当前开发机没有可用模拟器镜像或连接的真机，`hvigor` 也未提供本地 test 任务，因此使用 `tools/run-tests.js`：通过 DevEco Studio 自带 TypeScript 转译纯 ArkTS 逻辑层（`model / data / engine / service` 中除平台实现 `PreferencesSaveStore.ets` 外的文件）与上述同一份 Hypium 用例源码，在 Node 18 中执行。

```powershell
cd C:\Users\x\Doubao\chats\2026-12-17\new-chat-1\mist-archive
& "C:\Program Files\Huawei\DevEco Studio\tools\node\node.exe" tools/run-tests.js
```

最近一次实际输出保存在 [`tools/test-results.txt`](tools/test-results.txt)：**总计 29 条，通过 29，失败 0**。

> 诚实说明：该结果是 Node 校验器执行同一份 Hypium 用例源码所得，证明的是纯逻辑层与用例逻辑正确；不等同于真机/模拟器上的 Hypium 运行结果，也未覆盖 ArkUI 渲染与 Preferences 平台调用。提交前请在 DevEco Studio 中复核本地测试与真机运行。

## 六、截图与录屏

本机当前没有安装模拟器镜像，也没有连接 HarmonyOS 真机，`hdc list targets` 为空，因此**真实运行截图与录屏需在模拟器/真机运行后补拍**。待补充清单如下（建议放入 `docs/screenshots/` 并在本节插入）：

| 文件名建议 | 内容 |
| --- | --- |
| `01-home.png` | 标题页（含“继续调查/开始调查”与玩法说明） |
| `02-investigate-hall.png` | 序厅调查现场（进度条、状态标签、热点列表、手记） |
| `03-event-sheet.png` | 事件底部弹层与选项 |
| `04-clue-board.png` | 线索板卡片与详情联动 |
| `05-deduction.png` | 推理验证通过/失败反馈 |
| `06-final-judgment.png` | 终局判断选择与确认弹窗 |
| `07-ending-truth.png` | 结局一“雾散见真章” |
| `08-ending-mist.png` | 结局二“雾锁钟楼”（含打草惊蛇毁证） |
| `09-restore-after-kill.png` | 杀进程重开后恢复进度/事件弹层 |
| `demo.mp4`（或网盘链接） | 2–3 分钟完整操作录屏：开始调查 → 搜证 → 推理 → 终局 → 结局 → 重开恢复 |

补拍步骤：

1. 启动模拟器或连接真机，运行应用。
2. 按上表顺序操作并截图；录屏可用 DevEco Studio 的 `Screen Recorder` 或 `hdc shell screenrecord`。
3. 验证持久化：调查到一半（可停留在事件弹层）后用最近任务划掉应用或执行 `hdc shell aa force-stop com.mistarchive.app`，重新打开，确认恢复进度。
4. 将图片/视频放入 `docs/screenshots/`，在 README 本节用 `![说明](docs/screenshots/xxx.png)` 插入，并提交到 Git。

## 七、Git 提交记录

仓库按功能分阶段提交，每个提交对应一个可说明的模块：

| 提交 | 说明 |
| --- | --- |
| `3d11a35` | chore: 初始化鸿蒙工程骨架与模块资源 |
| `4daf300` | feat(model,data): 建立推理业务数据模型与《迷雾档案》剧情内容 |
| `6ac35e8` | feat(engine): 实现线索推理引擎与多结局判定规则 |
| `02f2242` | feat(persistence): 实现存档编解码校验与 Preferences 持久化 |
| `66fcd5b` | feat(ui): 实现调查、线索板、推理验证、终局判断与结局视图 |
| `cf77098` | feat(app): 组装主入口状态编排、自动存档与动画反馈 |
| `c6e73b2` | test: 新增 29 条自动化测试与本地校验脚本 |
| 后续 docs 提交 | docs: 软件需求说明书、README、架构图、个人报告 |

### 推送到 GitHub 前

本地仓库已初始化并完成提交，但尚未推送。提交前请把 Git 作者改为本人 GitHub 账号与邮箱，再推送（如果在推送前改了作者信息，commit hash 会变化，可运行 `tools/build_report.py` 重新生成报告以同步引用）：

```powershell
cd C:\Users\x\Doubao\chats\2026-12-17\new-chat-1\mist-archive
git config user.name "<你的 GitHub 用户名>"
git config user.email "<你的 GitHub 邮箱>"
# 可选：将已有提交作者改为本人（会改写全部 commit hash）
# git rebase --root --exec "git commit --amend --reset-author --no-edit"
git remote add origin https://github.com/<你的用户名>/<仓库名>.git
git branch -M main
git push -u origin main
```

推送后请把 `README.md` 第一行的仓库链接、GitHub 账号、学号姓名和报告封面的占位信息替换为真实信息。

## 八、已知限制

1. 无模拟器/真机环境，未产出真实运行截图与录屏，未做真机签名与安装验证；仅验证 `assembleHap` 构建成功与纯逻辑层测试通过。
2. 29 条自动化测试由 Node 校验器执行，未在设备上运行 Hypium；`PreferencesSaveStore` 与 ArkUI 页面未纳入自动化覆盖。
3. 仓库本地提交作者为占位身份 `Mist Archive <mistarchive@users.noreply.github.com>`，需按上节改为本人账号后推送。
4. 应用未接入网络、云同步、多存档槽位与 AI 剧情生成，符合课程“不要求在线服务器”的范围。