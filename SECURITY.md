# 安全说明 · Security

拾福只支持 BSC 主网。合约未经过独立安全审计。网页中的预设币种、模拟运行以及源码比对结果都不构成安全保证。

## 钱包使用者

- 页面不需要助记词、私钥、验证码或远程控制权限。连接钱包不需要签名。遇到不匹配的操作，请拒绝并关闭网页。
- 先确认真实域名和网络，逐项核对合约、币种、收款名单、金额、授权对象、额度及手续费。不要直接转币到红包合约地址。
- 公开红包不保密，指定好友的地址也会公开上链。不要用截图、工单或公开链接传播代付签名、红包码或私人记录。
- 待查交易先核实钱包记录与回执，不要重复发包。退款需要主动操作，撤销剩余授权也需要钱包单独确认。

## 维护者

- 不把钱包私钥、私有 RPC 凭据、环境变量文件或浏览器存储交给 GitHub。`.gitignore` 无法保护已被提交的文件，也不能替代人工复核网页上传的文件列表。
- 服务器代付是可选的受信任组件；不要与发红包的主钱包共用密钥。隔离生产环境和预览环境，限制代付余额、次数、费用以及有权修改部署的人员。
- 一旦误发密钥，立即停用相关服务并更换受影响的凭据；已泄露的钱包应视为不再可信。仅删除文件或把仓库改成私有，不能使泄露失效。

## 私下报告 / Private reporting

如果仓库的 **Security → Report a vulnerability** 可用，请通过该入口私下告知维护者。若尚未开启，请先联系维护者索取私密渠道，不要在公开 Issue 发布敏感细节。提供版本、影响范围及脱敏现象即可。不要测试真实用户或主网资金。

Use GitHub private reporting if enabled, otherwise request a private channel from the maintainer. Never include private keys, recovery phrases, full packet links or personal wallet records. Do not test against real funds.
