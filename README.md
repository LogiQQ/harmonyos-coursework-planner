# 课业清单

课业清单是一款离线 HarmonyOS 作业管理应用。它把课程作业、截止时间、优先级和完成状态汇总在一起，并可将需要关注的作业立即发送到系统通知中心。

## 运行工程

- 使用 DevEco Studio 6.0 系列或更新版本打开本目录。Windows 下请将工程置于仅含英文字符的路径，例如 `C:\HarmonyProjects\CourseworkPlanner`。
- 工程使用 Stage 模型和 ArkTS / ArkUI。最低兼容 API 与目标 API 均为 20（HarmonyOS 6.0.0）。已用 HarmonyOS SDK 6.0.2.130（API 22）构建，在 Pura 90 Pro 模拟器的 HarmonyOS 6.0.2 上验证。
- 选择 `entry` 模块和 `default` 产品，连接模拟器后运行。真机调试请在 DevEco Studio 中配置自己的调试签名。
- 本工程无第三方运行依赖。也可用 DevEco Studio 随附的 Hvigor 运行 `hvigorw --mode module -p product=default -p module=entry@default -p buildMode=debug assembleHap`。

## 使用流程

1. 首页点击「新建」，填写标题和课程，选择截止日期、时间、优先级，按需填写备注。
2. 点击列表中的作业打开详情，可编辑、标记完成、恢复待办或删除。列表支持从标题或课程搜索，也可按状态筛选。
3. 点击「查看统计」，核对总完成率和各课程完成数。逾期只统计已经到期且尚未完成的任务。
4. 详情页点击「发送提醒」。首次使用由系统申请通知权限。拒绝后可从详情页打开系统通知设置。授权后点击发送，在系统通知中心查看。
5. 强制停止并重新打开应用，核对已保存的任务、状态和统计。

## 代码结构

| 目录 | 职责 |
| --- | --- |
| `entryability` | Stage 应用入口和主窗口加载 |
| `pages` | 主页、详情、编辑及统计，统一使用 `NavPathStack` |
| `components` | 导航栏、空态、标签与配色 |
| `model` | 作业类型、表单校验、排序、筛选、统计与时间格式 |
| `viewmodel` | 管理加载和写入状态，更新页面共用的作业快照 |
| `data` | RDB 建表、查询、更新及资源释放 |
| `service` | 通知授权检查、设置和发布 |

标题和课程去掉首尾空白后必填。写入成功后才更新界面快照。任务是否逾期由截止时刻和当前时间计算。提醒由用户点击即时发送。

## 参考资料

- [Navigation 页面跳转](https://developer.huawei.com/consumer/en/doc/harmonyos-guides/arkts-navigation-jump/)
- [RDB 数据持久化](https://developer.huawei.com/consumer/en/doc/HarmonyOS-Guides/data-persistence-by-rdb-store/)
- [Notification Manager](https://developer.huawei.com/consumer/en/doc/harmonyos-references/js-apis-notificationmanager/)
