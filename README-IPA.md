# 自己生成 Reloc 未签名 IPA

官方 Releases **没有** IPA 附件，只能自己编。两条路：

## A. 没有 Xcode（推荐）— GitHub Actions 云端编译

1. 在 GitHub 上 **Fork** `Reukix/Reloc` 到你自己的账号。
2. 在 **fork 的网页界面**新建文件 `.github/workflows/build-ipa.yml`，把本仓库同名文件内容粘进去，Commit。
   （此文件已放在 `.github/workflows/build-ipa.yml`，命令行 `git` 方式也行：`git add .github && git commit && git push`）
3. 进你的 fork → **Actions** → 左侧 `Build unsigned IPA` → **Run workflow**（分支选 main）。
4. 等 5–15 分钟，跑完后在运行详情页底部 **Artifacts** 下载 `Reloc-unsigned-ipa`（zip，里面是 `Reloc-unsigned.ipa`）。

> 公开仓库的 Actions 免费额度不限。失败的话把日志里第一段 `error:` 发我，多半是 Xcode/SDK 版本差异。

## B. 有 Xcode — 本机编译

```bash
cd ~/tools/Reloc
./build-ipa.sh          # 产出 build/Reloc-unsigned.ipa
```

## 自签名（装了才需要）

| 工具 | 平台 | 说明 |
| --- | --- | --- |
| **Sideloadly** | Mac/Win | 拖入 IPA + Apple ID，自动签名安装，免费证书 **7 天**有效，需重签 |
| **AltStore / SideStore** | Mac→手机 / 纯手机 | 首次装好后手机端自动续签（7 天一次，可后台） |
| **Esign / Scarlet** | 手机端 | 需要自备 `.p12` 证书 + 描述文件（付费证书 1 年） |
| **TrollStore** | 手机端 | 仅特定 iOS 版本（17.0 之前的若干版本），当前 iOS 26 不适用 |
| **Xcode** | Mac | 连手机直接 Run，`Cmd+R`，同样 7 天 |

免费 Apple ID 限制：同时最多 3 个自签 App、单个证书 7 天、需要信任开发者证书（设置 → 通用 → VPN与设备管理）。

## 关键前提：没有 MFi 凭据 = 装了也用不了

`Reloc/Core/Swift/CredentialStore.swift:616` 里 `loadBundledMFiSigner()` 会去找 App 包内：

```
Reloc.app/MFi/certificate.p7b
Reloc.app/MFi/identity.pk8
```

仓库这两个文件是空的（`.gitignore`）。缺失时 `mfiSigner == nil`，点「开始定位」直接弹 `error.mfi_unavailable`，**所有定位功能不可用**。

这两个文件是 Apple MFi Program 分配给配件厂商的凭据（企业资质 + NDA + 年费）。没有正式会员资格就拿不到，用别人的属于违规，本仓库不提供、也不做绕过。

如果你有合法的 p7b/pk8，放进 `Reloc/Resources/MFi/` 再构建，IPA 就会把它们一起打进去。
