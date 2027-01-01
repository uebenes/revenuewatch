---
title: "隐私政策"
description: "RevenueWatch 和本网站如何处理数据——没有自己的后端，收入数据留在你的设备上，仅免费版显示广告。"
---

## 1. 数据控制者

SmartDeer GmbH\
Liesel-Bach-Str. 30\
71034 Böblingen\
德国\
电子邮件：[info@smartdeer.org](mailto:info@smartdeer.org)

本隐私政策适用于 iOS 和 Android 版应用 RevenueWatch（"应用"）以及网站 revenuewatch.smartdeer.de 和 revenuewatch.smartdeer.org（"网站"）。

## 2. 要点

- RevenueWatch **没有自己的后端**。你来自 RevenueCat 和 AdMob 的收入数据直接在你的设备与相应提供商之间传输，并且只保存在你的设备上。我们不会收到这些数据。
- 你的凭据（RevenueCat 密钥、Google 登录）只保存在设备的安全存储中。
- **免费版**通过 Google AdMob 显示广告。个性化广告和跟踪只有在你同意后才会进行。使用 **Premium** 时，应用不会加载任何广告 SDK。
- 我们通过 RevenueCat 使用匿名标识符管理 Premium 购买。
- 网站不使用 Cookie，也不进行跟踪。

## 3. 应用中的数据处理

### 3.1 连接 RevenueCat

连接 RevenueCat 项目时，你需要输入一个密钥（只读）和项目 ID。应用使用它们直接通过 RevenueCat API 获取你项目的指标和交易。数据只传输给 RevenueCat, Inc.。就此处理而言，RevenueCat 是你的合同相对方，适用你 RevenueCat 账户的条款。 为提供客户视图，应用还会获取你的付费客户的订阅和订阅事件（例如取消、到期、付款问题）。在此过程中，应用会处理你的应用在 RevenueCat 中分配的客户 ID（`app_user_id`）；不会保存电子邮件地址和订阅者属性。当你在应用中打开某个客户时，应用还会获取该客户上次打开你的应用的时间、所在国家/地区、应用版本和平台（含系统版本）。不会获取比国家/地区更精确的位置。

你可以连接多个 RevenueCat 项目，每个项目使用各自的密钥。每个密钥只用于获取其所属项目的数据。移除某个项目时，应用会从你的设备中删除该项目的密钥、图标和数据。

应用从 RevenueCat 提供的互联网地址加载项目图标，包括可能的重定向（例如指向 Apple 的服务器），并将其保存在你的设备上。出于技术原因，这些服务器的运营者会收到你的 IP 地址。在此过程中不会传输密钥、收入数据或客户数据。

### 3.2 连接 AdMob

连接 AdMob 账户时，你使用 Google 登录并授予应用只读访问权限（`admob.readonly`）。应用使用该权限直接通过 AdMob API 获取你 AdMob 账户的报告。登录和所有请求只在你的设备与 Google 之间进行。你可以随时在应用中断开账户，或在你的 Google 账户中撤销访问权限。

### 3.3 本地存储

应用将指标、报告、交易和设置保存在设备上的数据库中，以便离线使用。其中包括一个客户列表，内含你的付费客户的客户 ID（`app_user_id`）、订阅和订阅事件。对于你打开过详情的客户，还包括其上次打开你的应用的时间、国家/地区、应用版本和平台（含系统版本）。该列表不会离开设备；只有当你在客户详情中选择"在 RevenueCat 中打开"时，浏览器才会打开地址中包含客户 ID 的 RevenueCat 控制台。断开 RevenueCat 连接、选择"删除所有本地数据"或卸载应用时，客户列表会被删除。凭据保存在 iOS 钥匙串或 Android Keystore 中，并排除在设备备份之外。在设置中选择"删除所有本地数据"或卸载应用，即可删除所有这些数据。可选的应用锁使用设备的生物识别或密码；我们不会因此收到任何数据。

提供这些功能的法律依据是履行使用合同（GDPR 第 6 条第 1 款 b 项）。由于数据只会从你的设备发往相应提供商，SmartDeer GmbH 不处理你的任何收入数据或凭据。

### 3.4 免费版中的广告（Google AdMob）

免费版显示一个横幅广告。为此我们使用 Google Ireland Limited（Gordon House, Barrow Street, Dublin 4, Ireland，"Google"）的 Google Mobile Ads SDK。

- **同意：**在显示第一条广告之前，应用会通过 Google 的 User Messaging Platform（UMP）征求你的同意（在欧洲经济区、英国和瑞士）。在 iOS 上，应用还会通过 App Tracking Transparency（ATT）询问是否可以使用广告标识符（IDFA）。你可以随时在设置的"广告隐私选项"或 iOS 设置中更改你的选择。
- **处理的数据：**IP 地址（及由此推断的大致位置）、设备和应用信息、与广告的互动、SDK 诊断数据，以及——仅在你同意时——设备的广告 ID（IDFA 或 Google 广告 ID）。
- **目的：**投放和衡量广告、经同意的个性化广告、防止欺诈和滥用。
- **法律依据：**你对访问设备信息和个性化广告的同意（TDDDG 第 25 条第 1 款，GDPR 第 6 条第 1 款 a 项）。未经同意时，Google 可能会显示非个性化或受限广告；为此在技术上必要的处理基于我们通过广告为免费版提供资金的正当利益（GDPR 第 6 条第 1 款 f 项）。
- 你的收入数据、凭据或你自己 RevenueCat 和 AdMob 账户的标识符**不会**传递给广告系统。

Google 自行负责处理部分数据。更多信息：[policies.google.com/privacy](https://policies.google.com/privacy) 和 [policies.google.com/technologies/partner-sites](https://policies.google.com/technologies/partner-sites)。

### 3.5 Premium 购买（RevenueCat）

Premium 是通过 App Store 或 Google Play 进行的一次性购买。为管理购买，我们在一个独立于你的 RevenueCat 项目的自有项目中使用 RevenueCat, Inc.（1032 E Brandon Blvd #3003, Brandon, FL 33511, USA）。处理的数据包括随机生成的匿名应用用户 ID、商店的购买收据，以及应用版本、操作系统和商店国家等技术信息。我们不会收到你的姓名或电子邮件地址。付款本身由 Apple 或 Google 处理。法律依据是履行合同（GDPR 第 6 条第 1 款 b 项）。RevenueCat 作为我们的数据处理者行事。

### 3.6 反馈

如果你在应用中选择"发送反馈"，你的邮件应用会打开一封预先填好应用版本、平台和语言的邮件。我们只会收到你实际发送的内容，并用于处理你的请求（GDPR 第 6 条第 1 款 f 项）。除非有保留义务，处理完毕后我们会删除邮件。

## 4. 网站

网站由 IONOS SE（Elgendorfer Str. 57, 56410 Montabaur, Germany）托管。每次访问页面时，Web 服务器会自动处理连接数据：IP 地址、日期和时间、访问的地址、传输的数据量、状态码、来源页面和浏览器标识。这是提供网站并确保其安全所必需的（GDPR 第 6 条第 1 款 f 项）。IONOS 会在短时间后自动删除或匿名化这些日志。IONOS 作为我们的数据处理者行事。

网站不使用 Cookie、分析或跟踪服务，也不加载第三方内容。字体由我们自己的服务器提供。

## 5. 向第三国传输

Google 和 RevenueCat 可能会将数据传输到美国。如果相应提供商已获认证，依据是 EU-U.S. Data Privacy Framework；否则依据欧盟委员会的标准合同条款（GDPR 第 46 条第 2 款 c 项）。

## 6. 存储期限

- 应用中的数据：直到你断开连接、在设置中删除数据或卸载应用。
- Premium 购买：在购买有效且存在法定保留义务期间。
- 广告：按照 Google 的期限；你可以随时撤回同意。
- 网站服务器日志：在 IONOS 保存几天。

## 7. 你的权利

你享有访问权（GDPR 第 15 条）、更正权（GDPR 第 16 条）、删除权（GDPR 第 17 条）、限制处理权（GDPR 第 18 条）和数据可携带权（GDPR 第 20 条）。你可以随时撤回已作出的同意，对未来生效（GDPR 第 7 条第 3 款）；在应用中可通过"广告隐私选项"撤回。

如果我们基于正当利益处理数据（GDPR 第 6 条第 1 款 f 项），你可以随时基于与你特定情况相关的理由提出反对（GDPR 第 21 条）。

如需行使你的权利，只需发送电子邮件至 [info@smartdeer.org](mailto:info@smartdeer.org)。由于我们不会收到你的应用数据，因此无法就其提供信息；你可以随时在应用中自行查看和删除这些数据。

你还有权向数据保护监管机构投诉，例如巴登-符腾堡州数据保护与信息自由专员。

我们不进行 GDPR 第 22 条所指的自动化决策。本应用不面向 16 岁以下的儿童。

## 8. 变更

当应用、网站或法律状况发生变化时，我们会更新本隐私政策。以此处发布的版本为准。
