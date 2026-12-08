# Premiere BCC 转场中文化预设

让 Boris FX Continuum（BCC）的转场在 Adobe Premiere Pro 里以**中文名称**出现。

纯数据方案：**不修改任何插件二进制**（汉化补丁曾导致 PR 卡死，已放弃），而是生成 PR 原生的「效果预设」，预设名即中文名，拖到时间线即应用对应 BCC 转场。

## 原理

- PR 的效果预设文件 `.prfpset` 是明文 XML（`PremiereData Version="3"`）。
- 每个预设记录：BCC 转场的 `FilterMatchName`（如 `AE.BCC_BLURDISSOLVE`）+ 一份克隆自模板预设的**完整参数**。
- 生成的文件通过 PR 菜单「效果面板 → 预设 bin 右键 → 导入预设…」导入，由 PR 自己写库 —— 外部直接改写预设库 XML 不会生效。

## 目录

| 路径 | 说明 |
| --- | --- |
| `scripts/clone-transition-presets.ps1` | 核心脚本：从你 PR 预设库里的模板预设克隆生成（保留参数） |
| `scripts/gen-bcc-presets.js` | 简易生成器（空参数，仅作格式参考；正式使用请用 clone） |
| `scripts/extract-matchname.ps1` | 从 BCC 插件 `.aex` 中提取 match name（排查用） |
| `scripts/make-table.ps1` | 由 JSON 映射生成中英文对照表 |
| `data/bccplus-28.json` | 新版 BCC+ 转场映射（28 个） |
| `data/obsolete-61.json` | 旧版 Obsolete 转场映射（61 个，中文名带「（旧）」后缀） |
| `data/BCC-transitions-chinese.txt` | 中英文对照表（由脚本生成） |
| `dist/bcc-cn-transitions-77.prfpset` | **成品**：77 个已验证的中文转场预设，导入即用 |

## 使用步骤

**新设备最快恢复（推荐）**：PR 打开效果面板 →「预设」bin（可能在「预设」根下，默认折叠）→ 右键 → 导入预设 → 选择 `dist/bcc-cn-transitions-77.prfpset` → 77 个中文转场一次性恢复，无需手动命名。

**从零自行生成**（可选）：

1. **准备模板**：在 PR 里把一个 BCC 转场拖到时间线（推荐 `BCC+Blur Dissolve`），保存为预设，命名 `BCC-模糊溶解`。
   - 模板必须带参数。空参数的预设拖到剪辑上无效。
2. **生成预设文件**（PowerShell）：

   ```powershell
   .\scripts\clone-transition-presets.ps1 `
     -LibraryPath "$env:USERPROFILE\Documents\Adobe\Premiere Pro\25.0\Profile-Administrator\Effect Presets and Custom Items.prfpset" `
     -TargetsJson ".\data\bccplus-28.json" `
     -OutPath ".\dist\bccplus-28.prfpset"
   ```

   旧版同理，换成 `data\obsolete-61.json`。
3. **导入**：同上面的「导入预设」路径。

## 已知要点

- 手工合并/外部改写预设库 XML 后 PR 会静默拒载（启动后只显示出厂预设），必须走 PR 自带的导入功能。
- 旧版转场与新版区分：中文名加「（旧）」后缀。
- 预设名称、参数均可在 PR 内继续修改，重新保存即可。

## 验证环境

- Windows 10 x64
- Adobe Premiere Pro 25.0
- Boris FX Continuum 18（BCC 2025）

## 免责声明

- 本仓库仅包含生成/转换脚本与预设数据，**不包含任何 Boris FX 二进制或授权文件**。
- 使用需自备正版 BCC 授权。
- 与 Boris FX、Adobe 无关联。

## License

MIT
