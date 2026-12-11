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
3. 等待依赖同步。若命令行缺少构建依赖，可执行：

```bash
npm install --registry=https://repo.harmonyos.com/npm/
```

4. 在 **File > Project Structure > Project > Signing Configs** 中登录华为开发者账号并配置自动签名，或填入自己的 `.p12`、`.cer`、`.p7b`。
5. 选择手机/平板模拟器或真机运行，重点验收：首页、搜索、详情步骤、收藏、计时器、后台返回、暗色模式、横竖屏与平板布局。
6. 将 `AppScope/app.json5` 中的示例包名 `com.howtocook.app` 改成你在 AppGallery Connect 创建的唯一包名；如需正式品牌，请替换应用名称、图标和隐私信息。

## 生成发布包

配置签名后：

```bash
./hvigorw assembleHap --mode module -p product=default -p buildMode=release --no-daemon
./hvigorw assembleApp --mode project -p product=default -p buildMode=release --no-daemon
```

Windows 使用 `hvigorw.bat`。未签名产物位于：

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
