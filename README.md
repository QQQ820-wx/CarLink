# PengTouch —— 支付宝「碰一下」iOS 14 兼容补丁

## 先说清楚：它能不能解决你的问题

你截图里的文字 **「此轻App要求 iOS 15.0 或更高版本」** 是 **iOS 系统的 App Clip（轻 App）卡片** 弹出来的，不是支付宝自己画的弹窗。支付宝在 iOS 上实现「碰一下支付」依赖 App Clip：手机碰商户设备 → 系统识别 App Clip 码 → 系统弹出轻 App 卡片 → 轻 App 完成支付。

版本校验发生在 **SpringBoard / AppClipFoundation** 一侧，而不是支付宝进程里。因此：

- ✅ 注入支付宝的 `PengTouch.dylib`：可以把支付宝进程看到的系统版本伪装成 15.0，并尝试把本地 App Clip 的 `MinimumOSVersion` 改成 14.0。**巨魔 / TrollFools 可以直接用**。但它**不保证**能绕过系统卡片本身。
- ⚠️ 真正针对系统卡片的 `AppClipBypass.dylib`：需要把 tweak 注入 **SpringBoard / appclipd**。TrollFools 明确**不支持注入系统进程**，这份只适用于你以后有了 Dopamine + ElleKit / palera1n / rootful 等环境时使用。

「有时候能用、有时候提示升级」通常是因为：轻 App 已经被系统缓存过就直接能开；缓存失效、需要重新从 App Store 拉取元数据时，系统读到 `MinimumOSVersion=15.0` 就拒绝启动。本插件尝试把这两个环节都绕过去。

> 免责声明：修改支付类 App 有风险，可能违反服务条款，也可能在支付宝升级后失效。仅供你在自己的设备上做兼容性测试，不要用于任何欺诈或绕过实名/风控的场景。出问题请用 TrollFools「全部推出」恢复。

---

## 工程内容

| 文件 | 作用 |
|---|---|
| `Sources/PengTouch.m` | 注入支付宝：伪装 `UIDevice.systemVersion`、`NSProcessInfo` 版本判断，改写 `NSBundle` 读到的 App Clip `MinimumOSVersion`，并尝试改写本地 plist |
| `Sources/AppClipBypass.m` | 注入 SpringBoard / appclipd：系统级 App Clip 版本绕过 |
| `PengTouch.plist` | 过滤 `com.alipay.iphoneclient`（这个 bundle id 是从你抓包里确认的） |
| `AppClipBypass.plist` | 过滤 `SpringBoard`、`appclipd` |
| `.github/workflows/build.yml` | 传到 GitHub 后自动编译出 deb |

---

## 方法一：GitHub Actions 一键编译（推荐，不用 Mac）

1. 把这个目录里的全部文件（含 `.github` 文件夹）上传到你自己的 GitHub 仓库。
2. 进入仓库 **Actions** → 选择 **Build PengTouch deb** → **Run workflow**。
3. 跑完后在本次运行的 **Artifacts** 下载 `PengTouch-deb`，解压得到 `.deb`。
4. 把 deb 传到手机，用 **TrollFools** 打开：
   - 共享 → TrollFools → 选择 deb；
   - 或在 TrollFools 里选支付宝 → 注入 → 从 deb 里选 `PengTouch.dylib`。
5. 重启支付宝，「碰一下」试几次。

---

## 方法二：本地 Theos 编译

需要 macOS（或 Linux + Theos + iOS SDK）：

```bash
bash -c "$(curl -fsSL https://raw.githubusercontent.com/theos/theos/master/bin/install-theos)"
export THEOS=~/theos
cd PengTouch
make clean
make package FINALPACKAGE=1
```

产物在 `packages/com.pengtouch.alipay_1.0.0_iphoneos-arm.deb`。

---

## 注入后的验证

打开 macOS「控制台」或 `libimobiledevice` 日志，过滤 `PengTouch`，正常会看到：

```
[PengTouch] loaded, spoofing iOS -> 15.0.0
[PengTouch] swizzled UIDevice systemVersion
[PengTouch] swizzled NSBundle objectForInfoDictionaryKey:
[PengTouch] patched .../AppClips/....app/Info.plist -> 14.0
```

如果看到 `patch failed (readonly/signature)`，说明 plist 改写被签名挡住了，但进程内版本伪装仍然生效。

---

## 回滚

TrollFools → 已注入的应用 → 支付宝 → 全部推出 → 重启支付宝。
如果你注入了系统级 dylib，用越狱包管理器卸载 `com.pengtouch.alipay`，然后重启 SpringBoard。

---

## 已知限制

- App Clip 卡片由系统绘制，**支付宝内注入无法 100% 绕过**；如果仍然弹「要求 iOS 15.0」，你需要系统级注入（`AppClipBypass.dylib` + SpringBoard）。
- 即使绕过了版本提示，轻 App 本身若调用了 iOS 15 才有的 API，仍可能闪退或白屏。这属于「只改版本号救不了」的情况。
- 支付宝升级后 bundle id 一般不变，但内部类名/URL scheme 可能变，插件可能需要更新。
