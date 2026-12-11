# 发布与构建说明

## 已实现

- HarmonyOS Stage 模型，API 12（5.0.0(12)）配置，设备类型：phone、tablet、2in1。
- 374 篇有效菜谱、19 篇厨房教程，全部随应用离线保存；排除了示例模板。
- 3,535 个操作步骤、3,265 条食材/工具项；357 篇菜谱有封面。
- 首页每日推荐、分类筛选与排序、全文搜索、收藏、已做记录、步骤勾选、专注做菜、计时器、单位换算、暗色模式、跨菜谱/教程链接。
- 手机底部导航、宽屏侧边导航、自适应网格；卡片按压、入场、收藏和步骤完成动画。
- 无网络权限。仅申请 `ohos.permission.VIBRATE`，用于计时结束提醒。

## 本次验证边界

已使用 HarmonyOS API 12 Release SDK（OpenHarmony 公开组件 5.0.0.71）和 Hvigor 5.17.6 完成 ArkTS 严格模式编译，并成功生成：

- debug / release 未签名 HAP。
- release 未签名 APP。
- HAP/APP ZIP 结构完整性检查通过。
- 全量内容与图片路径校验通过：669 个唯一本地图片引用（含封面/详情/缩略图），缺失为 0。

公开 SDK 不包含 DevEco 商业 HarmonyOS 产品所需的全部 HMS 组件，因此本次命令行验证使用临时 OpenHarmony 产品配置及 `default/tablet` 设备声明；验证后已恢复正式的 `HarmonyOS`、`phone/tablet/2in1` 配置。**尚未进行华为真机、模拟器、AppGallery Connect 签名和上架审核验证。**

## 用 DevEco Studio 打开

1. 使用支持 API 12 的 DevEco Studio（建议使用正式 Release 版本；如使用新版，请按 IDE 提示同步 Hvigor/SDK）。
2. 选择 **Open**，打开本 `harmony` 目录，而不是上层 HowToCook 仓库。
3. 等待 DevEco 完成 Sync。工程不在 `hvigor-config.json5` 中固定插件版本，由 DevEco 自带且与当前 Hvigor 配套的 `@ohos/hvigor-ohos-plugin` 构建；不要再执行 `npm install @ohos/hvigor-ohos-plugin@5.17.6`，也不要混用其他版本的 hvigorw。
4. 在 **File > Project Structure > Project > Signing Configs** 中登录华为开发者账号并配置自动签名，或填入自己的 `.p12`、`.cer`、`.p7b`。
5. 选择手机/平板模拟器或真机运行，重点验收：首页、搜索、详情步骤、收藏、计时器、后台返回、暗色模式、横竖屏与平板布局。
6. 将 `AppScope/app.json5` 中的示例包名 `com.howtocook.app` 改成你在 AppGallery Connect 创建的唯一包名；如需正式品牌，请替换应用名称、图标和隐私信息。

### 若升级后仍出现 `error.json is not the correct JSON/JSON5 format`

该报错可能是 Hvigor 6 加载了旧版 5.17.x 插件；旧插件会把自身 `parseJsonText` 不兼容误报为 JSON 格式错误。先确认使用本目录最新的 `hvigor/hvigor-config.json5`（只保留 `modelVersion`），并删除旧的 `package.json` / `package-lock.json`。然后关闭 DevEco，清理以下缓存后重新 Sync：

- 工程目录下的 `.hvigor`、`node_modules`、`oh_modules`（若存在）。
- `C:\Users\<用户名>\.hvigor\project_caches\` 中与本工程对应的缓存目录；不要删除不认识的其他工程缓存。

重新打开工程后使用 **File > Sync and Refresh Project**。若仍失败，请提供 DevEco 的具体版本号及 `D:\Apps\DevEco Studio\tools\hvigor\hvigor\package.json` 中的版本号。

## 生成发布包

配置签名后，可直接使用 DevEco 的 **Build > Build Hap(s)/APP(s)**，或调用 DevEco 自带的 hvigorw（路径以实际安装位置为准）：

```powershell
& "D:\Apps\DevEco Studio\tools\hvigor\bin\hvigorw.js" --mode module -p product=default -p buildMode=release --no-daemon
```

未签名产物位于：

- `entry/build/default/outputs/default/entry-default-unsigned.hap`
- `build/outputs/default/harmony-default-unsigned.app`

正式上架使用签名后的 APP，并在 AppGallery Connect 填写应用介绍、截图、图标、分类、内容分级、隐私政策与版权/来源说明。提交前按 AppGallery 最新审核指南核对 targetSdkVersion、隐私合规及第三方内容授权要求；本工程不提供上架资质或版权承诺。

## 重新生成内容

上层目录需保留原始 `dishes/`、`tips/`：

```bash
python3 scripts/generate_content.py
```

脚本使用 Pillow 压缩封面/步骤图，并在存在 Noto CJK 字体时生成标题字体子集。图片输出到 `entry/src/main/resources/rawfile/images/`，结构化内容写入 `entry/src/main/ets/data/GeneratedContent.ets`。

## 许可与署名

- 菜谱与图片来自 HowToCook 开源社区，原项目采用 Unlicense；见 `LICENSE` 和应用内“查看原文”。
- 标题字体使用 Noto Serif CJK SC 子集，字体许可随包保存在 `resources/rawfile/licenses/`。
- 应用图标与界面代码为本次原生实现，不含远程图片或统计 SDK。
