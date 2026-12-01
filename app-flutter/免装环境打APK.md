# 免装环境打 APK（GitHub 云端构建）

> 你**不用装 Flutter、不用装 Android SDK、不用装 Java**。
> 只要注册一个 GitHub 账号，把代码网页上传，云端自动帮你打出 APK，下载到手机安装即可。

---

## 第 1 步：注册 GitHub 账号（免费，约 2 分钟）

打开 https://github.com ，点右上角 **Sign up**，用邮箱注册、验证。

## 第 2 步：新建仓库

登录后，点右上角 **＋** → **New repository**：

- Repository name 填：`xianfeng-xiaoli`
- 选 **Public**（公开，免费；不想公开可选 Private）
- 点 **Create repository**

## 第 3 步：网页上传代码（不用装 git）

在新建的空仓库页面，点 **uploading an existing file**（或 **Add file → Upload files**），
把 `app-flutter` 文件夹里的内容**整个拖进去**（GitHub 网页支持拖拽文件夹，会递归上传）：

```
pubspec.yaml
.github/workflows/build-apk.yml
lib/  （整个文件夹）
```

拖完点 **Commit changes**。

## 第 4 步：自动构建

代码提交后，GitHub 会自动开始构建（在 Actions 页面能看到进度，约 5~10 分钟）。

如果想手动触发：点 **Actions** 标签 → 左侧 **构建安卓 APK** → **Run workflow**。

## 第 5 步：下载 APK

构建完成后，在 **Actions** 页面点进最近一次成功运行，拉到页面底部 **Artifacts** 区，
点 **xianfeng-xiaoli-release** 下载，解压得到 `app-release.apk`。

把这个 APK 传到手机，点开安装即可（Android 会提示"未知来源"，允许安装即可）。

---

## 常见问题

| 问题 | 解决 |
|------|------|
| 手机安装提示"未通过安全检查/未知来源" | 设置里允许「安装未知应用」或「外部来源应用」 |
| Actions 一直转圈不构建 | 确认第 3 步代码提交成功了，或手动 Run workflow |
| 构建报错 | 把 Actions 里的红色报错截图发我，我帮你改 |
| 国内访问 GitHub 慢 | 挂代理，或用国内镜像（Gitee + GiteeGo 也可以，跟我说我帮你配） |

---

## 如果连 GitHub 账号都不想注册

那最省事的是：把 `app-flutter.zip` 发给任何一个**装了 Flutter 的电脑**（自己或朋友的），
按 `README.md` 里三步就能打出 APK。云端构建只是把"装 Flutter"这一步外包给了 GitHub。
