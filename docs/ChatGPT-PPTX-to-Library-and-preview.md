# 将 GitHub 中的 PPT 构建并导入 ChatGPT Library，再从右侧面板查看：实操总结

> 记录一次真实跑通的流程：把仓库中的 `GameIPO.pptx` 通过 GitHub Actions 构建产物导出，下载到 ChatGPT 可访问的文件对象，再导入 Library，最后用文件导航条目从右侧面板打开。  
> 本文记录的是操作经验，不代表所有仓库或账号环境都必然具有相同权限和工具。

## 1. 本次目标与结果

- 源仓库：[`freemya/PPT`](https://github.com/freemya/PPT)
- 源文件：[`GameIPO.pptx`](https://github.com/freemya/PPT/blob/main/GameIPO.pptx)
- 配套 Markdown：[`GameIPO.md`](https://github.com/freemya/PPT/blob/main/GameIPO.md)
- 目标：不改动原 PPT 内容，将构建产物导入 ChatGPT Library，并从右侧面板查看。
- 结果：构建产物成功导出，PPT 文件成功进入 Library，使用文件导航条目可以定位并在右侧打开。
- 已知问题：右侧预览中的中文出现乱码。文件入口和入库流程已打通，但乱码原因尚未诊断；本次没有修改 PPT 原稿。

## 2. 核心流程

整体链路如下：

```text
GitHub 仓库中的 PPTX
        |
        v
GitHub Actions 构建工作流
        |
        v
upload-artifact 导出构建产物
        |
        v
下载 workflow artifact，取得文件对象 ID
        |
        v
通过 Files Library 上传接口导入
        |
        v
检索 / 列出 Library，确认文件已入库
        |
        v
使用 FileNavList 文件导航条目
        |
        v
点击条目，在 ChatGPT 右侧面板查看
```

### 第一步：在 GitHub Actions 中导出 PPTX Artifact

本次修改的文件：

`.github/workflows/build-pptx.yml`

在原有构建步骤之后增加 Artifact 上传步骤：

```yaml
      - name: Export GameIPO PowerPoint
        uses: actions/upload-artifact@v4
        with:
          name: GameIPO-pptx
          path: GameIPO.pptx
          if-no-files-found: error
          retention-days: 7
```

关键点：

- 使用官方 `actions/upload-artifact@v4`。
- `name` 是后续查找 Artifact 时使用的名称。
- `path` 必须指向工作流运行环境中真实生成的 PPTX 文件。
- `if-no-files-found: error` 可以避免文件不存在时仍误以为导出成功。
- `retention-days` 设置构建产物保留期限；需要长期保存的文件应及时下载并另行归档。
- 这次只修改了工作流，没有修改 `GameIPO.pptx` 或 `GameIPO.md` 的内容。

本次工作流变更提交：

- Commit：`58cf061b466cde61ba8dcd528b742209599fe5d4`
- Commit message：`Export GameIPO PowerPoint as workflow artifact`

### 第二步：等待构建完成并确认 Artifact

本次运行记录：

[GitHub Actions 第 5 次运行](https://github.com/freemya/PPT/actions/runs/52702987472)

建议检查顺序：

1. 查询 workflow run 状态，等待 `status=completed`。
2. 检查 `conclusion` 是否为 `success`。
3. 查询该 run 的 artifacts。
4. 确认 Artifact 名称为 `GameIPO-pptx`，且数量不为 0。

不要只看工作流整体显示完成；还要确认 Artifact 确实生成。原工作流之前曾出现“构建成功但 Artifact 数量为 0”的情况，因此这一步很重要。

### 第三步：下载 Artifact，取得文件对象 ID

通过 GitHub Actions Artifact 下载操作，指定：

- 仓库：`freemya/PPT`
- 本次 Artifact：`GameIPO-pptx`
- 下载文件名：`GameIPO-pptx.zip`

下载结果除了下载信息，还会返回可供 Files 操作使用的文件对象 ID（例如结果中的 `file_uri.file_id`）。

**关键经验：** GitHub 仓库文件的二进制内容不一定能通过普通文本读取接口直接变成 Library 文件。此次没有继续尝试把 Base64 文本当成 PPT 上传，而是利用 Actions Artifact 下载操作返回的文件对象 ID，衔接 Files Library 上传流程。

### 第四步：将文件对象导入 ChatGPT Library

使用 Files Library 管理接口执行上传，核心参数结构如下：

```json
{
  "operations": [
    {
      "operation": "upload",
      "source_file_ref": {
        "file_id": "<Artifact 下载结果返回的真实 file_id>"
      },
      "destination_path": "/Game IPO/GameIPO.pptx"
    }
  ]
}
```

注意：

- `file_id` 必须使用本次 Artifact 下载操作实际返回的值，不要自行猜测或复用旧 ID。
- `destination_path` 是 Library 内的目标路径，不是本地磁盘路径。
- 上传后要再用 Library 搜索或目录列出操作核验文件确实存在。
- 如果下载结果是 ZIP，而目标是让 PPTX 能被预览，应确认导入的最终对象确实是 PPTX，而不是只把 ZIP 当成 PPTX。必要时先将 ZIP 物化到工作环境、解压，再上传其中真实的 `.pptx` 文件。

### 第五步：用右侧文件导航条目打开

确认文件已在 Library 中后，使用文件导航组件展示准确的文件引用。形式如下：

```jsx
<FileNavList
  items={[
    {
      ref_id: "<Library 检索或列出结果返回的真实文件引用>",
      description: "游戏公司 IPO 演示文稿，点击后在右侧面板打开预览。"
    }
  ]}
/>
```

经验要点：

- `ref_id` 必须来自本轮 Files 搜索、列出或读取结果中的真实文件引用，不能用文件名代替。
- 如果目标是让用户找到文件并打开，使用文件导航条目比只贴一个 GitHub 链接更直接。
- 文件导航条目负责定位文件；用户点击后即可在右侧面板查看。
- Library 中有文件，不等于预览器一定能正确解析所有字体和字符编码。

## 3. 本次遇到的问题与排查结论

### 问题 A：GitHub 仓库中的 PPTX 不容易直接变成 Library 文件

尝试过的路径及结论：

- GitHub Connector 的文件读取可以拿到二进制 Base64 内容，但没有直接给出可用的 Library 文件对象 ID。
- 普通文本读取接口不适合直接传输 PPTX 这类二进制文件。
- 直接访问 raw 文件或在容器中执行 `git clone`，在当时的网络环境下没有成功。
- GitHub Actions Artifact 是更可靠的中转方式：构建工作流把文件上传为 Artifact，再通过 Artifact 下载操作获得文件对象。

### 问题 B：构建成功不代表一定生成 Artifact

曾经有一次 Actions 构建成功，但 Artifact 数量为 0。解决办法是在 workflow 中明确增加 `actions/upload-artifact@v4`，并设置 `if-no-files-found: error`。完成后还要单独查询 Artifact 列表。

### 问题 C：右侧预览出现中文乱码

本次观察到：

- 文件已入 Library。
- 右侧面板的文件查看入口可以正常找到。
- 预览中的文字显示有乱码。

目前不能据此断定原始 PPT 文件内容损坏。可能涉及预览器对字体、嵌入字体、字符编码或 PPTX 渲染的兼容性。要区分“文件本身乱码”和“预览器显示乱码”，应另行下载原文件，在 PowerPoint 或 LibreOffice 等桌面软件中打开比对。

本次明确选择**不修改原稿**，因此没有做字体替换、重新导出或内容修订。

## 4. 可复用检查清单

- [ ] 确认源仓库、分支和 PPTX 路径。
- [ ] 在 GitHub Actions workflow 中增加 Artifact 上传步骤。
- [ ] 提交 workflow 变更并触发构建。
- [ ] 等待 run 完成，确认结论为成功。
- [ ] 检查 Artifact 数量、名称和文件内容。
- [ ] 下载 Artifact，取得真实文件对象 ID。
- [ ] 必要时解压 ZIP，确认拿到的是 PPTX 本体。
- [ ] 将 PPTX 上传到 Library。
- [ ] 通过 Library 搜索或列出结果核验文件存在。
- [ ] 使用本轮返回的真实文件引用生成 FileNavList。
- [ ] 点击右侧入口，检查预览效果。
- [ ] 若出现乱码，先与桌面 Office 软件打开结果对照，不要未经确认就改动源文件。

## 5. 最重要的经验

1. **用 GitHub Actions Artifact 做二进制文件中转。** 对仓库里的 PPTX、PDF、图片等二进制构建产物，这通常比把二进制内容当普通文本读取更稳妥。
2. **分开验证构建、Artifact、Library、预览四个环节。** 每一步都需要独立确认，不能用“构建成功”推断“文件已经入库并可预览”。
3. **文件引用必须取自实际工具结果。** Artifact 的 `file_id` 和 Library 的文件引用是不同环节的标识，不应混用或猜测。
4. **原稿与预览问题分开处理。** 预览乱码不自动意味着原文件损坏；先比对原文件，再决定是否需要修复。
5. **明确保护源文件。** 如果用户只授权打通构建与入库链路，就只改工作流，不擅自改 PPT 内容。

---

## 本次相关链接

- [源 PPTX](https://github.com/freemya/PPT/blob/main/GameIPO.pptx)
- [构建工作流](https://github.com/freemya/PPT/blob/main/.github/workflows/build-pptx.yml)
- [本次 GitHub Actions 运行记录](https://github.com/freemya/PPT/actions/runs/52702987472)
- [目标总结仓库](https://github.com/freemya/zongjie)

*记录日期：2026-12-30*
