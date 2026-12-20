<div align="center">
  <img src="branding/app-icon.png" width="84" height="84" alt="AntiGravity Switch">
  <h1>AntiGravity Switch · Mac 修复版</h1>
  <p>解决切换器已选中新账号，Antigravity 桌面端仍显示旧邮箱的问题。</p>
  <p><a href="https://github.com/FIONN191/agy-switch/releases/download/macos-pr176-r2/AntiGravity-Switch-PR176-macOS-arm64.zip"><img src="branding/download-mac-zh.svg" width="300" height="68" alt="直接下载 Mac 修复版 · Apple Silicon · ZIP"></a></p>
  <p><a href="https://github.com/FIONN191/agy-switch/releases/download/macos-pr176-r2/AntiGravity-Switch-PR176-macOS-arm64.zip">直接下载 ZIP</a> · <a href="https://github.com/FIONN191/agy-switch/releases/tag/macos-pr176-r2">版本说明</a> · <a href="https://github.com/FIONN191/agy-switch/releases/download/macos-pr176-r2/AntiGravity-Switch-PR176-macOS-arm64.zip.sha256">SHA-256</a> · <a href="README.en.md">English</a></p>
</div>

**适用范围**　Apple 芯片 Mac（M 系列），Antigravity 桌面端 2.42.0。此包基于 AntiGravity Switch 4.10.20 和 [PR #176](https://github.com/anglee0323/agy-switch/pull/176)，由社区独立构建。应用内显示的版本号仍为 4.10.20，访达中的名称是 **AntiGravity Switch PR176**。Intel Mac 用户请勿安装此包。

## 安装与切换

1. 保存 Antigravity 中的工作，退出旧版切换器。已有账号的用户建议先在本机备份 `~/.antigravity_tools`。备份含登录信息，请妥善保管。
2. 解压 ZIP，将 **AntiGravity Switch PR176.app** 拖入「应用程序」。可以保留旧版，两者共用账号库，请一次只运行一个版本。
3. 打开「账号管理」，点击目标账号右侧的 **⇄**。只勾选左侧复选框不会切换客户端。切换过程中 Antigravity 可能会退出并在后台重新打开。
4. 等客户端加载完成，打开 Antigravity 的「设置」，核对左下角的邮箱。以客户端实际显示的账号为准。

> [!IMPORTANT]
> 此构建使用本地临时签名，未经 Apple 公证。若 macOS 阻止打开，请先核对下载来源和校验值，再决定是否信任此版本。也可以从源码自行构建。

<details>
<summary>如何核对下载文件的 SHA-256</summary>

将 ZIP 和上方的 SHA-256 文件下载到同一目录。保留原文件名，在该目录运行以下命令。

```bash
shasum -a 256 -c AntiGravity-Switch-PR176-macOS-arm64.zip.sha256
```

输出文件名和 `OK` 表示校验通过。

</details>

## 修复了什么

- **兼容新版 Google 登录。** 支持 Unified Google Session。若本机保留的统一会话与目标账号邮箱匹配，切换器会优先恢复该会话。
- **保留原有登录。** 切回旧版登录方式时，保留系统中的统一会话，并将原标记移到 `~/Library/Application Support/AGY Switch Local Backups/markers`。该目录只保存标记，不能用于恢复账号凭证。
- **改用 macOS 原生接口。** 使用 Security.framework 更新登录信息，避免把登录凭证放在外部命令参数里。重新打开 Antigravity 时保持后台启动。

## 遇到问题

| 现象 | 建议 |
| --- | --- |
| 切换后又回到登录页，日志提示缺少 `aicode` | 在 Antigravity 内通过 Google 重新授权该账号。导入旧账号不能补齐缺失权限。 |
| 切换超时或邮箱未变 | 核对系统授权提示，退出其他切号工具，保存工作后再试。不要把密码、登录文件或回调链接发给他人。 |
| 客户端反复打开 | 暂停其他工具的自动代理接管或自动重启功能，只保留一个工具管理客户端启动。 |
| 安装更新后修复消失 | 应用内更新仍指向上游。需要此修复时，请从本页重新下载对应版本。 |

已有的统一会话可能过期或被其他客户端替换。修复版不能保证所有旧账号都可免登录切换。每个 Mac 用户的账号数据保存在本机，安装包不附带账号。

## 源码与许可

- [上游项目 anglee0323/agy-switch](https://github.com/anglee0323/agy-switch) · [W1nge 的 PR #176](https://github.com/anglee0323/agy-switch/pull/176) · [基线提交 7013aec](https://github.com/anglee0323/agy-switch/commit/7013aec01810775e209c489be8b93577ec2b07dd)
- [本分支的 macOS 改动](https://github.com/FIONN191/agy-switch/commit/bde7e36) · [构建步骤](docs/macos-pr176.md) · [中文功能指南](README.zh-CN.md) · [命令行文档](docs/cli.md)
- 本分支沿用 [CC BY-NC-SA 4.0](LICENSE)。感谢 anglee0323、W1nge 及上游贡献者。使用与分享需署名、限非商业用途，并以相同方式共享。
