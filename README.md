# 景深计算器 (JSFieldCalu)

跨平台摄影景深计算器。**推荐通过浏览器使用**，同一链接可在 Windows / macOS / iOS / Android 上打开。

在线地址：**https://wantieacid.github.io/JSFieldCalu/**

## 在线使用（推荐）

部署到 GitHub Pages 后，在任意浏览器打开：

```
https://wantieacid.github.io/JSFieldCalu/
```

### 四个 Tab

| Tab | 功能 |
|-----|------|
| 景深计算 | 选画幅、焦距、光圈、对焦距离；查看近界/远界/总景深/超焦距；拖动滑块预览清晰区间 |
| 同景别对比 | 双机位等效匹配 / 多画幅一览 |
| 图表总览 | DOF-距离曲线、清晰区间、适用性分区、多画幅柱状图 |
| 公式说明 | 搜索超焦距、放大率、等效光圈等公式 |

### 添加到主屏幕（PWA）

- **iPhone**：Safari → 分享 → 添加到主屏幕
- **Android**：Chrome → 添加到主屏幕 / 安装应用
- **桌面**：Chrome / Edge 地址栏「安装」图标

---

## 本地运行

### 环境

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.3+（Web 构建**不需要** Android SDK 或 Mac）

```powershell
cd 景深计算器
flutter pub get
flutter run -d chrome
```

### 构建 Web 静态包

```bash
flutter build web --release
```

产物目录：**`build/web/`**

本地预览：

```bash
cd build/web
python -m http.server 8080
```

---

## 部署到 GitHub Pages

1. 推送到 `main` 分支
2. 仓库 **Settings → Pages → Source** 选 **GitHub Actions**
3. [`.github/workflows/deploy-web.yml`](.github/workflows/deploy-web.yml) 会自动测试、构建并发布

---

## 测试

```bash
flutter test
flutter analyze
```

---

## 项目结构

- `lib/core/` — 光学公式与适用性判定
- `lib/features/` — 四个主界面 Tab
- `web/` — Web / PWA 配置
- `assets/formulas_zh.json` — 公式说明文案
