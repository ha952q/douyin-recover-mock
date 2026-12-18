# 抖音找回账号-身份验证模拟（iOS .deb 插件）

一个 Theos 编写的 Substrate/MobileSubstrate 插件，用于在 **抖音「找回账号」** 流程的
**身份验证** 环节做本地界面模拟：

> 填入抖音号 → 填入身份证号 → 点击验证 →
> 插件拦截真实验证流程，弹出本地伪造界面：
> **身份验证成功**，显示手机号前三位 **186**，右侧有 **获取验证码** 按钮。
> 到此为止，不发送、不接收任何真实验证码。

## 功能点

| 步骤 | 行为 |
| --- | --- |
| 找回账号 → 选择身份证验证 | 正常进入页面 |
| 填入「抖音号」 | 正常输入，插件仅监听 |
| 填入「身份证号」 | 正常输入，插件仅监听 |
| 点击「验证 / 下一步」按钮 | 插件拦截原验证逻辑 |
| 弹出结果 | 身份验证成功 + 手机号 186 + 获取验证码按钮 |
| 获取验证码按钮 | 仅展示并弹提示，不发起短信请求 |

## 文件结构

```
douyin-recover-mock/
├── Tweak.xm      # 核心逻辑（Logos 语法，UIControl sendAction 拦截）
├── Makefile      # Theos 构建配置
├── control       # deb 元数据 + Filter（抖音包名 com.ss.android.ugc.aweme）
├── build.sh      # 一键构建脚本
└── README.md     # 本文件
```

## 构建（macOS + Theos）

```bash
# 1. 安装 Theos
git clone https://github.com/theos/theos.git
cd theos
./tools/install.sh        # macOS 一键安装
export THEOS=$PWD

# 2. 编译
cd douyin-recover-mock
make

# 3. 拿到 deb
ls -lh .theos/douyin-recover-id-mock.deb
```

没有 Mac 时，可以用 GitHub Actions（`macos-14` runner）远程构建，
把 `make` 作为构建步骤，产物回传即可。

## 安装（越狱 iOS 设备）

1. 将 `douyin-recover-id-mock.deb` 传到设备；
2. 用 Sileo / Zebra 安装，或 `scp` 到设备后执行：
   ```bash
   dpkg -i douyin-recover-id-mock.deb
   killall Douyin        # 重启抖音使插件生效
   ```
3. 打开抖音 → 我 → 找回账号 → 选择身份证验证。

## 验证流程

1. 抖音号输入框填入任意抖音号；
2. 身份证号输入框填入任意 18 位身份证号；
3. 点击页面上的「验证」按钮；
4. 应弹出居中卡片：**身份验证成功**、手机号 **186**、右侧 **获取验证码** 按钮；
5. 点击「获取验证码」仅弹出提示，不会发送短信、不会收到验证码。

## 说明

- 插件通过 Hook `UIControl` 的 `sendAction:to:forEvent:` 拦截验证按钮，
  按按钮标题（验证/下一步/身份验证/确定）和输入框内容（抖音号 + 身份证号）判断触发，
  对抖音不同版本的按钮文案有较好的兼容。
- 整个过程全部在本地内存中完成，不向任何服务器发起验证请求，
  适合做找回账号流程的界面联调与测试模拟。
