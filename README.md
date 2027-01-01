<div align="center">
  <img src="./fortune.svg" width="146" alt="抱着红包的拾福猫">
  <h1>拾福 · Shifu</h1>
  <p>在 BNB Smart Chain 上，用一个红包把 BNB 或代币分给多位朋友。</p>
  <p><a href="https://github.com/qibao0405-sudo/Shifu">qibao0405-sudo / Shifu</a></p>
  <p><img alt="v4.1.0" src="https://img.shields.io/badge/v4.1.0-665198"> <img alt="BSC 主网 · 56" src="https://img.shields.io/badge/BSC-mainnet%2056-F3BA2F"> <img alt="Solidity 0.8.26" src="https://img.shields.io/badge/Solidity-0.8.26-394153"></p>
  <p><b>简体中文</b> · <a href="README_EN.md">English</a> · <a href="DEPLOY.md">部署与复核</a> · <a href="SECURITY.md">安全说明</a> · <a href="CHANGELOG.md">版本记录</a></p>
</div>

> [!WARNING]
> 仅适用于 **BSC 主网（链 ID 56）**。合约未经独立安全审计。主网操作涉及真实资产，不能撤销。不要把币直接转到红包合约，也不要向网页或他人提供私钥、助记词。

## 选哪种红包？

| 方式 | 谁能领取 | 手续费 |
| --- | --- | --- |
| 指定好友 | 只有名单内的地址，名单会公开上链 | 默认各自支付；符合条件的红包可选代付 |
| 公开抢领 | 任何地址，**不需要等你分享链接** | 各自支付，机器人也可能先领走 |

每个地址每包限领一次。每份按剩余金额除以剩余份数计算，整数余数留在后续份额中。过期后由发包人手动退回余额，不会自动退款。

## 使用前先了解

- **资产**：BNB、预设 USDT / USDC、手动输入的标准 BEP-20。核对链、完整合约地址、小数位和余额；名称和图标不能证明币种真实。可变余额、扣税、限制转出等代币可能无法领取或退款。
- **发红包**：用钱包内的 DApp 浏览器打开自己信任的站点。发包人可以加载匹配的 V4 合约或自行部署；单纯领取不需要部署。授权与发包是两次独立操作，发包后可在详情核对剩余额度。
- **领取和退款**：使用原红包码或链接，核对钱包弹窗。领取、退款和签名代付不需要代币授权。自费操作需要 BNB。代付由独立服务提供，受资格、余额、次数和手续费上限约束。
- **本机记录**：「我的红包」按钱包保存在本机。换机后，可用原发包钱包和成功交易编号或原红包码逐笔找回；不能恢复丢失的代付凭证。不要公开完整代付链接。
- **兼容性**：V3 只处理 BNB；V4 可使用多币种。切换合约不会迁移资产。旧合约地址和待处理交易请妥善保留。

## 本地查看与开发

下载源码并解压，打开 `index.html` 可预览。只看页面不需要配置钱包或任何密钥。要启用服务端代付，请按 [Cloudflare Pages 部署指南](DEPLOY.md) 操作；GitHub 本身仅用于管理源文件。

| 文件 | 用途 |
| --- | --- |
| [index.html](index.html) | 自包含网页。三个内联脚本依次为 ethers、红包业务和导航；图片与字体已嵌入 |
| [_worker.js](_worker.js) | 原站点打包后的 Pages Worker，包含依赖和两版代付路由；不是未压缩的原始服务端工程 |
| [ShifuV4.sol](ShifuV4.sol) | V4 可读合约源码，未包含旧版 V3 的 Solidity 源文件 |
| [ShifuV4.standard.json](ShifuV4.standard.json) | 编译器标准输入，含依赖源码和编译设置 |
| [verify.cjs](verify.cjs) | 离线复核网页脚本、CSP、V4 ABI、创建代码和运行时代码 |
| [fortune.svg](fortune.svg) | 本版新绘福猫插画。只编辑此文件不会改变内嵌图像 |

## 许可

本项目自有部分采用 [MIT 许可](LICENSE)。保留第三方许可、署名及免责声明；字体和第三方代码按各自许可使用，详见 [NOTICE.txt](NOTICE.txt)。本项目不代表相关钱包、代币发行方或网络运营者。
