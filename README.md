# Cumulo Reel in Calcit

Cumulo 的 Reel 状态、操作记录与重放库。

## 0.3.21 候选

配套 Calcit / `@calcit/procs` 0.61.0（保持现有已发布依赖标签）；升级时重新安装依赖并生成 JS，已发布的 0.3.20 使用 Calcit 0.60.1，0.3.19 使用 Calcit 0.60.0。

## 0.3.19

配套 Calcit / `@calcit/procs` 0.60.0 与 Recollect 0.3.22（保持 `cumulo-util 0.0.60`、`respo-*`、`js-ffi 0.2.34` 与 `ws-edn.calcit 0.3.12`）。新增纯 Static Core 命名空间 `cumulo-reel.realtime`，提供面向 WASI 实时服务与 Cumulo 应用的闭合数据结构与视图投影辅助函数。

## 0.3.17 候选：使用者需要注意

配套 Calcit / `@calcit/procs` 0.53.0、Cumulo Util 0.0.58、Recollect 0.3.18、Respo 0.20.5、Respo UI 0.16.11、Message 0.4.15、WS-EDN 0.3.10 与 JS-FFI 0.2.31；升级时统一依赖图并重新生成前后端 JS。事件、存档和 wire 协议保持；正式标签发布前为候选。

## 0.3.16：使用者需要注意

配套 Calcit / `@calcit/procs` 0.52.0、Cumulo Util 0.0.57、Recollect 0.3.17、Respo 0.20.3、Respo UI 0.16.9、Message 0.4.14、WS-EDN 0.3.9 与 JS-FFI 0.2.29；升级时请重新安装依赖并生成前后端 JS。上述依赖均使用正式标签。备份路径显式读取日期提供函数保证存在的月份和日期；正常路径保持不变，缺失字段时直接报错。为 8 处蓄意开放的编码/存储/重放/泛型反射边界补全 `(:open :decode)` / `(:open :reflect)` 签名标注，并将 `apply-server-patch` 测试中多余的 `string?` 替换为 `not (empty? detail)`，事件、存档和 wire 协议行为不变。

## 0.3.15 候选：使用者需要注意

配套正式 Calcit / `@calcit/procs` 0.47.1、Cumulo Util 0.0.54、Recollect 0.3.15、Respo 0.20.1、Respo UI 0.16.7、Message 0.4.13、WS-EDN 0.3.5 与 JS-FFI 0.2.26；升级时请统一依赖图并重新生成前后端 JS。已将遗留 `either`、`nil?`、`list?`/`tag?`/`map?` 运行时检查及值类型别名迁移为 `nil->option` 与 `try-decode-map-as`，事件、存档和 wire 协议保持原行为。当前仍是候选，请在本库正式标签发布后升级。

## 0.3.14 候选：使用者需要注意

使用 Calcit / `@calcit/procs` 0.46.0，并将 Recollect 固定为其 0.46 维护线的预发布标签 `0.3.15-calcit.0.46.0`；它与需要 Calcit 0.47.1 的 Recollect 0.3.15 不可混用。升级时请统一依赖图并重新生成前后端 JS；事件、存档和 wire 协议保持原行为。当前仍是候选，请在本库正式标签发布后升级。

## 0.3.13 候选：使用者需要注意

配套正式 Calcit / `@calcit/procs` 0.45.1、Cumulo Util 0.0.52、WS-EDN 0.3.2、Recollect 0.3.14、Message 0.4.11 及对应 Respo 依赖；升级时需统一依赖图并重新生成前后端 JS。事件、存档和 wire 协议沿用原行为。`encode-client-user` 返回类型收紧为 `Map<Tag, JsNullish<String>>`，直接调用方可用精确类型接收；`encode-optional-wire` 用泛型保留编码结果类型，`twig-container` 只读取记录数并接受泛型列表。请在正式标签发布后升级。

## 0.3.12 候选：使用者需要注意

配套正式 Calcit / `@calcit/procs` 0.45.0、Cumulo Util 0.0.51、WS-EDN 0.3.1、Recollect 0.3.13 和对应 Respo 依赖图；升级后需重新安装依赖并生成前后端 JS。本库事件、存档及 wire 协议不变。直接构造 WS-EDN `WsClient` 的下游需要按其 0.3.0 合同补充 `:callbacks`，通常应使用现有连接函数。请在正式标签发布后升级。

## 0.3.11 使用说明

配对正式 Calcit 0.44.0、Cumulo Util 0.0.50、WS-EDN 0.2.11、Recollect 0.3.12 及 Respo 正式依赖图；使用者需统一依赖并重新生成前后端 JS。事件、存档、wire 和本库公开 API 保持不变。直接调用 WS-EDN 的 `maintain-socket!` 或 `maintain-host-socket!` 的函数需声明 `:io` effect；正式标签发布前为候选。

## 0.3.9 使用说明

依赖 WS-EDN 0.2.7，使用者需统一完整模块图并重新生成前后端 JS。原有事件、存档和协议保持不变；WS-EDN 新增的类型化配置可按需采用。

## 0.3.8 候选使用说明

配对 Calcit 0.44.0、Cumulo Util 0.0.46、WS-EDN 0.2.6 与 Recollect 0.3.10，统一 Respo 依赖后重新生成前后端 JS。存档、wire 和公开 API 保持不变。

## 0.3.7 候选使用说明

使用已发布 Cumulo Util 0.0.45 与 WS-EDN 0.2.5，前后端仍配对 Calcit / `@calcit/procs` 0.44.0。下游需对齐依赖图并重新生成两端 JS；存档、wire 和公开 API 保持不变，请在正式 Git tag 发布后升级。

## 0.3.6 候选使用说明

前后端需配对 Calcit 和 `@calcit/procs` 0.44.0，统一 `deps.cirru` 中的正式依赖并重新生成 JS。
Recollect 使用 0.3.9，WS-EDN 使用 0.2.4；存档与 wire 合同保持原有行为。
`reel-reducer`、`play-records` 和 `refresh-reel` 的 updater 回调允许 `:io`，
严格检查时，调用这三个函数的代码都需声明 `:io`，即使 updater 本身是纯函数；
memo 入口也声明了已有的 `:state` 效果。

## 0.3.3 候选使用说明

请配套升级 Calcit 与 `@calcit/procs` 至正式 0.42.1，按 `deps.cirru` 重新安装并生成前后端 JS。正式依赖包括 Recollect 0.3.4、Message 0.4.0 和 WS-EDN 0.2.0。登录输入和消息回调使用明确类型，旧事件、混合状态游标及存档仍可读取。Node 服务端使用 ws-edn 的具名消息监听，保留文本、二进制和连接生命周期的行为。

## 0.3.1 候选：使用者影响

配对正式 Calcit CLI / `@calcit/procs` **0.35.1**。消费者需同步完整精确图并重新生成两端 JS：
Util **0.0.40**、WS-EDN **0.0.56**、Message **0.3.1**、Recollect **0.3.2**、UI **0.15.1**、
Respo **0.19.4**、JS-FFI **0.2.13**，传递 Value **0.7.3** / Router **0.12.1**。
相对 #87 main，Snapshot、公开状态和操作、wire、存档、HUD 及原部署路径保持。
保留 `merge-styles` 泛型和 `link` 样式 union，不把真实异构数据收窄为有限 union。
原双入口 strict、native / JS、运行时回归与门禁不变；精确 PR / main 验收后再发布。
原工作流仅部署 Demo 前端 COS，不部署或启动生产后端。

## 历史 0.3.0 配对

配对正式 Calcit CLI / `@calcit/procs` **0.35.0**。消费者需同步完整精确图并重新生成
两端 JS：Util **0.0.39**、WS-EDN **0.0.55**、Message **0.3.0**、Recollect **0.3.0**、
UI **0.15.0**、Respo **0.19.3**、JS-FFI **0.2.12**，传递 Value **0.7.1** / Router **0.12.0**。
本库正式 tag 发布前仍是候选，不引用 main/hash 代替。

`cumulo-reel.style/merge-styles` 的 Map 值改用同一泛型 V；单独声明为不同值类型的 Map
需先提供共同 union 类型。固定 `link` 样式使用 UI 既有 `StyleValue`（String / Number / Tag），
不再是 Dynamic。两项声明共移除四处 Dynamic；这是 minor 的静态合同变化。
函数体、覆盖顺序和固定样式值不变。开放 wire、异构 key、状态与存档仍保留真实边界，
不以有限 union 冒充已经验证的外部业务数据，HUD 保留。

官方 0.35.0 格式化后逐定义对照：155 个项目定义（排除生成的 `$meta`）全部执行代码、
附带测试、doc 和其他元数据相同，仅上述两个 schema 变化。原双入口检查与完整 strict、
63 项 native、原共享 native / JS 各 35 项（零排除）、原七组 Node 回归、两端构建、
九模块 Caps strict / toolchain、immutable 和 canonical 检查通过。
本轮未进行账户或浏览器存档交互验收；默认全网卡监听按原 runner 仅在 CI 验证。
工作流、类型门禁、测试和预算均未修改；原工作流只部署 Demo 前端 COS，不部署后端。

## 历史 0.2.0：现代 Respo 依赖图与事件边界

使用者需配对正式 Calcit CLI / `@calcit/procs` **0.34.3**，同步完整精确依赖图并
重新生成两端 JS：Util 0.0.38、WS-EDN 0.0.54、Message 0.2.1、Recollect 0.2.2、
UI 0.14.1、Respo 0.19.2、JS-FFI 0.2.10，传递 Value 0.7.0 / Router 0.11.2。
这些依赖已发布正式 Git tag；本库 0.2.0 仍是候选，不能以 main/hash 或关闭 Caps strict 代替。

Respo 的 EventHandler 现在接收名义 RespoEvent。登录事件保留旧 Tag-keyed Map
字段语义与错误拒绝，通过一个内部受检边界兼容新事件；Map decoder 可能重建容器，
不承诺 JS Map 对象身份。组件状态游标对象、无效文本拒绝、dispatch 异常和回调顺序保持。
输入 handler 改为派发单一具名 `Op :states`，renderer 回调收紧为 `Fn<Op,Unit>`，
与现代 Respo 的单参数事件合同一致。两个 states payload 对应原 raw cursor/state，仍由
原客户端入口检查游标后再修改状态，不伪装成已验证的业务模型。原外部 `dispatch!`
兼容入口保持；本地 states 操作不会发送到服务端，原 wire decoder 仍拒绝它。

组件构建与 renderer 调用放在同一 managed memo frame，覆盖原 render/SSR 入口。
Bool/List 等非 nil 异构数据 key 保持，不用 CoordKey 收窄 wire 数据或原存档；
Value 查看器的既有 nil Map key 限制不扩展为 Recollect 核心 diff/patch 的限制。
11 处 spacer 保持原尺寸：7 处横向 8px，4 处纵向 8/8/16/48px；两处文本省略旧 nil style。
Op / SocketEvent 的定义值 schema 从误写的 Enum 修正为 EnumDef。Op 增加仅客户端消费的
`:states` 变体；wire decoder 的允许集合、协议和 payload 解析不变。

原 154 个定义全部保留：7 个代码体、5 个导入变化，3 处 schema 元数据修正；
原附带测试、doc、examples 和其他 schema 保持，新增一个 internal 事件边界。
原 Node 测试在已有输入组适配单参数状态 Op，补充名义 RespoEvent 和本地状态 wire 拒绝；
旧 Map、字段/游标身份、异常和非法值断言全部保留，不增加测试组。
无新永久脚本、框架、预算或强转；不以 union 伪装开放 wire/状态已被闭合验证。

本地候选图已通过双入口完整 strict、原 63 项 native、原共享 native/JS 各35项和
原七组 Node；实际隔离页面覆盖访客连接、中文/emoji 输入保留到导航重绘、单操作派发和
刷新重连，无控制台错误。未注册或登录，不作为账户/存档恢复验收。
正式根 Caps strict/toolchain 与 immutable 安装也已通过；最终精确 CI 结果以本 PR 为准；不合并部署下游业务应用，不发布 npm。
原工作流只上传 Demo 前端 COS（action 内置 verify），不部署后端。

## 历史 0.1.1：Calcit 0.34.3 与 Respo 0.18.1 兼容线

配对正式 Calcit CLI / `@calcit/procs` **0.34.3**。依赖全部换成 Respo 0.18.1 兼容线上的正式 tag：Respo 0.18.1、UI 0.12.1、Message 0.1.4、Recollect 0.2.1、cumulo-util 0.0.37、ws-edn 0.0.53、JS-FFI 0.2.9，`caps --strict` 下是一张一致的图。不能与要求 Respo 0.19.1 / JS-FFI 0.2.10 的 UI 0.14.0 混装（Recollect 依赖的 Respo Value 仍在 0.18.1，见 Respo/respo.calcit#341）。

代码只改了一处：容器里开发模式下的 Store 检查面板和 Reel 计数，从没有 else 的 `when` 改为 `Option :some` / `Option :none`，以通过 0.34 的 `E_IMPLICIT_NIL_BRANCH`；`edit format` 迁移旧 `::` 类型写法。下游使用者需同步升级整张依赖图并重新生成 JS。

## 历史 0.1.0 正式版候选：对使用者的影响

配对正式 Calcit CLI / `@calcit/procs` **0.32.1**，下游须同步升级整张依赖图、
重新生成两端 JS 并刷新。仅更新模块版本不能完成迁移；0.30 消费者继续使用原维护线。

本候选将 Message **0.1.0-alpha.4 → 0.1.0**、Recollect **0.1.0-alpha.5 → 0.1.0**，
解除消费者另行使用正式 Message 时的 strict Caps 版本冲突。其余依赖保持 Util 0.0.35、
UI 0.9.0、Respo 0.17.1、JS-FFI 0.2.9、WS-EDN 0.0.51，传递 Value 0.6.0 与
UI 固定的 Router 0.9.0-alpha.4；全部为已发布精确 tag，不引用 main/hash。

相对当前 main，本候选仅调整 deps/package 模块版本与说明；Snapshot、公开 schema、
原63项附带测试及断言、七组 Node 回归、协议、存档、监听、派发、reload 与页面错误展示
均保持。Message 正式版相对 alpha.4 只有 Demo config 返回 schema 变化；Recollect
正式版相对 alpha.5 只有17处 Demo/bench/历史探针返回 schema 收紧，执行代码不变。
这不代表开放 wire、路由和异构状态已成为闭合业务模型，也不宣称修复依赖的既有显示限制。

官方 Calcit 0.32.1 release binary 下，Caps 九模块 strict/toolchain、原两入口公开检查
103/125项、两份完整 strict（空 diagnostics）、原生63/63、原共享 native/JS 各35项（零排除）、
原七组 Node 回归及两端构建均通过。154个完整定义视图前后相同，canonical 无变化；
实际回环页面验证双访客、断开和刷新重连，控制台无 warning/error，未创建账户或读取真实数据。
本机默认全网卡监听测试仍按原流程留给隔离 CI，不把本地配置断言当作监听验收。

候选仍需精确 CI/评审及合并 main 验证，完成后才创建 Git tag。保留一小时 npm 隔离、
全部原门禁与 COS 内置校验，不增加验证脚本或预算；不发布 npm，不合并或部署下游业务应用。
原项目在 main push 时上传 Demo 前端到 COS；同一工作流对同仓库非 Draft PR
也会上传带 PR 专属前缀的 Demo 前端。两种路径都不部署后端。

以下为历史迁移记录，不代替当前候选的验收。

## 0.0.62 候选：对使用者的影响

保持正式 Calcit CLI / `@calcit/procs` **0.30.1**，同步完整正式依赖图：Util 0.0.32、
Message 0.0.39、UI 0.8.1、Respo 0.16.126、JS-FFI 0.2.6、Recollect 0.0.68、
WS-EDN 0.0.48，传递 Router 0.8.38、Value 0.5.22。下游也须整体更新并保留
Caps strict，不能只改根版本、混用旧图或 main/hash/alpha。

迁移 7 处旧 Result 判定、12 处旧 Struct 构造、7 处 foldl 和 1 处 concat，
保留原 63 项测试的名字、标签、断言与执行顺序。Date、process、WebSocket server/socket
的 4 处 unsafe 转换改用已有 js-cast 成员检查；真实宿主语义不变，无效宿主替身
可能更早失败，成员形状不证明参数、返回值或 payload。Node Buffer 不属于 js-cast
宿主，仍由 WS-EDN 原窄适配负责，不能机械替换。协议、存档、监听、SID 和
原有回调/派发行为不改；开放 Router.data/pages/记录合同不伪装成已证明闭合模型。

原 Node runner 的 5 处 JS Option 构造改为公开 nil->option，输入已知为非 nil 的
ClientStore/String 或明确的 null，保留全部原断言；生成 ABI `option_$o_unwrap`
仍是实际 .unwrap 实现，不机械改名。没有新测试组、检查脚本、迁移框架或预算放宽。
双入口 strict 继续要求 passed，并明确要求空 diagnostics。
消息 Map 已由原 decoder 检查 String key，按公开 `.keys` / `.to-list` 投影；
其 fold reducer 明确 `Result<Map<String,Message>,String>` 累积器与 String key 合同，
不靠断言把 Dynamic key 冒充 String，也不改变错误顺序、错误文本或解码次数。

正式 CLI 的临时完整验收与首轮 PR 原门禁已通过，原 63 项 native、协议/分区/成员
同 AST 双后端回放（无排除）及原七组 Node 回归保留。隔离合成账户已验证注册、
Unicode 资料、刷新自动登录、退出重登、SIGINT 正常持久化及服务重启恢复。
实际验收加载原 CI JS/CSS，仅用本地忽略 HTML 重定向资产 URL，不代表生产 CDN
已部署。本候选仍需最终精确 CI 与评审；不自动合并、部署 Demo 或创建正式 tag。

## 已合并的后续清理（尚未配对新 tag）

CLI/runtime 和已发布依赖图保持正式 0.30.1，不改变协议、存档、监听、公开函数行为
或原测试断言。仅把分区链原附带测试里的两处 `option:unwrap` 改为 `.unwrap`，并将
Demo 的单一字符串 `:padding` 样式合同从 `Map<Tag,Dynamic>` 收紧为 `Map<Tag,String>`；
不改样式值，不把混合状态或 wire 数据强行收窄。现有 JS 入口与 reload 行为不改，
不删除错误展示入口，也不以 raise 替换它。

盘点覆盖 23 namespace /156 定义与全部63个附带测试（无 examples）。项目程序本身
旧 Option helper 为0，真实遗留是上述测试2处；此前全来源查询的28命中属于内置
`calcit.core`，不能算作项目债务，也不能作为删除编译器兼容入口的证据。
生成 JS 和原 JS 回归中的 `option_$o_unwrap` 属于 runtime ABI，编译器也会用它
实现新的 `.unwrap`，不是应机械改名的 Calcit 源码调用。

本清理不自动合并或部署 Demo，不创建未验收正式 tag；消费者继续引用已发布版本，
不要改指 main/hash。没有新增永久检查脚本、测试框架或质量预算。

## 已发布 0.0.61：使用者影响

CLI / `@calcit/procs` 成对使用精确正式 **0.30.1**。依赖更新为 Util 0.0.31、
Message 0.0.38、UI 0.8.0、Respo 0.16.124、js-ffi 0.2.5、Recollect 0.0.67、
WS-EDN 0.0.47，传递 Router 0.8.37；全部为已发布正式 tag，不用 alpha/hash。
消费者应同时升级 CLI/runtime 和依赖图，重启开发服务并刷新；公开 Reel/partition、
协议、存档和监听默认值不变，0.0.61 的配对升级不改业务函数。UI 0.8 基础样式可能影响外观。
Message 的已知长文本裁切仍见其 #53，不宣称本候选修复。

原附着测试、负向类型探针及七组 Node 回归保留，native/JS 附着测试改用 Calcit
已发布共享 runner，不再手工提取并拼接新的测试函数。没有新验证脚本、框架或预算。
0.0.61 已正式发布，使用时仍须同步升级依赖图，不能只切换 CLI/runtime 或引用 main/hash。
发布提交的原完整 CI 与隔离合成账户/刷新/SIGINT持久化验收通过；这些历史证据不自动
覆盖上方后续清理，需要按该 PR 的精确提交重新验收。
既有 Demo 仅上传前端 COS，不部署业务应用或服务端，本轮不自动合并或发版。

## 使用

服务端新建 `ReelState`，在定义 schema 中声明 `Ref<ReelState<Db>>`。
下面是应用接线示意，需要由应用提供 initial-db、updater、操作和元数据，并非独立程序：

```cirru.no-check
defref *reel $ cumulo-reel.core/ReelState
  :base initial-db
  :db initial-db
  :records $ []
  :merged? false

; dev? 为 true 时记录操作，便于调试和重放
cumulo-reel.core/reel-reducer @*reel updater op sid op-id op-time dev?

; 重载时用新的 updater 重放已有记录
reset! *reel (cumulo-reel.core/refresh-reel @*reel initial-db replay-updater)
```

客户端在已解码的 ClientStore 上读取记录数量，交给 Respo 的 JS 渲染环境：

```cirru.no-check
cumulo-reel.comp.reel/comp-reel store.:reel-length ({})
```

`ReelState<Db>` 的 base/db 使用同一类型，实时 updater 也必须返回 Db。
历史记录仍为四项 List；replay-updater 在使用操作和元数据前负责验证。
`reel-schema` 是 `ReelState<Nil>` 空模板。需要具名数据库
合同时使用新的构造器与明确的 schema，不能把空模板断言成已验证状态。

重放与重载细节见 [实时 Reel 状态与重放](docs/realtime-reel.md)。

分区同步引擎 `cumulo-reel.partition`（每个分区每个 revision 只 diff 一次、epoch 化的 ACK 进度、
连接发送规划、客户端原子应用 delta 链，key 与视图类型泛型）见 [分区同步引擎](docs/partition-sync.md)。
应用模板见 [cumulo-workflow](https://github.com/Cumulo/cumulo-workflow)。

## 开发与依赖

先安装发布版本模块，再检查两个入口：

```bash
caps --strict --ci
corepack enable
yarn install --immutable
caps verify --toolchain
calcit calcit.cirru --check-only --warn-dyn-method
calcit calcit.cirru --entry server --check-only --warn-dyn-method
yarn check-types
calcit calcit.cirru fix --workflow strict --verify --format edn
calcit calcit.cirru --entry server fix --workflow strict --verify --format edn
calcit calcit.cirru test --require-match

yarn compile-page
yarn vite build
yarn compile-server
CALCIT_BIN="$(command -v calcit)" node --test scripts/server-runtime.test.mjs
```

Vite 8 构建使用 Node 24，与 Actions 保持一致。客户端生成到 `js-out/`。
Node 回归前按 [CI 的共享 runner 准备步骤](.github/workflows/compile.yaml) 下载当前
Calcit 发布 tag 的四个 runner/协议/元数据文件到忽略的 `.calcit/calcit-tests/`，
不复制为项目源码、不安装或构建另一份编译器。零匹配或后端失败仍阻断；不承诺 WASM。
默认入口为 JS 模式：直接运行 `calcit` 会生成浏览器页面，`calcit -w` 持续编译；
不会尝试在 native 中执行 `document` 或 DOM 渲染。
服务端生成到 `js-server-out/`，避免不同入口裁剪共享模块时覆盖另一入口的
导出。两个生成目录均不入库。开发模式启动服务端：

```bash
mode=dev node --input-type=module -e 'const app = await import("./js-server-out/cumulo-reel.app.server.mjs"); app.main_$x_();'
```

本机开发或隔离验收可为同一入口设置 `WSS_BIND_ADDRESS=127.0.0.1`：

```bash
WSS_BIND_ADDRESS=127.0.0.1 mode=dev node --input-type=module -e 'const app = await import("./js-server-out/cumulo-reel.app.server.mjs"); app.main_$x_();'
```

地址从现有 `get-env` 的 `Option<String>` 读取，设置后原样传给 Node WebSocket 的
`host`；未设置时仍仅传 `port`，保留原宿主默认监听行为。空字符串明确报错，
其他地址是否合法由 Node 判断，不静默回退到全网卡。`serve!(port, on-event)`、
session ID、事件与协议均不变，不增加平行启动入口或修改生产配置。
原网络回归显式绑定回环并断言实际 socket 地址；缺失地址的默认配置另作精确断言，
默认 `serve!` 的真实监听路径只在隔离 CI runner 验证，并明确记录执行结果，
不为验证默认值而在本机开放所有网卡。

`0.0.58` 的验收基线在正式 alpha.5 配对下通过双入口完整 strict、原63项附着测试、
103/125项 browser/node 公开定义、原7组 Node 网络/持久化/SIGINT回归与构建。
真实隔离浏览器验证双访客人数2→1→2的断开/重连增量和Unicode输入，未创建账号，
未触及生产存储，控制台无warning/error。后续源码修改仍须通过最新提交审查、CI
与精确 main 验证；历史版本的验收不自动覆盖新提交。

`deps.cirru :calcit-version` 与 `package.json @calcit/procs` 保持同一版本。
Actions 使用 `calcit-lang/setup-calcit@v1.5.2`，显式安装 `calcit,caps`。

`caps --strict --ci` 检查传递依赖的版本冲突。冲突应在对应上游模块升级并
发布后修复；原有普通 `caps --ci` 会显示版本差异并选择兼容的最高 SemVer。
非 strict 下载成功不能作为其他消费者严格依赖解析通过的证据。

## 应用模板的类型边界

客户端使用 `Ref<Option<ClientStore>>` 表达离线与已连接状态；Session、Router、
用户和头像的缺失值使用 Option。网络投影仍兼容原 nil/String 与具名/Map wire，
输入先解码为具名值，非法增量 patch 不更新 Ref。持久化读取检查 Database/User
字段和 Map key，写入时清空 sessions；pages 和 Router.data 保持开放边界。

profile 读取路由数据时验证 Number session key 和 nil/String 用户名，再交给
`Map<Number,Option<String>>` 的显示逻辑。访客条目保留，显示“访客”；已登录
用户名（包括空字符串）原样保留，非法 key 或用户名拒绝，不改 wire 格式。
通过 `map-entries` 保留 key/value 类型，而不是拆解异构 pair 后加断言。

登录状态和事件文本在实际使用前解码。浏览器挂载使用 Respo 的类型化 DOM
查询入口；应用层不把另一个库的 host 类型直接断言为 Respo DomElement。
dispatch 成功返回 Unit，不把底层连接 handle 或 `reset!` 的新状态泄漏给 callback。
状态树使用受检 cursor 和 `update-state-tree`，保留 Tag/String/Number 混合路径。

`decode-open` 保留输入/输出的泛型关系，不证明开放 payload；`decode-field` 保留
Map 值与 decoder 参数关系，String 专用 decoder 不能接收 Number Map。协议、
历史记录和开放路由字段在具体使用时检查，不依赖 Dynamic 数量预算。

### 历史迁移记录（不代替当前候选验收）

工具链按 `deps.cirru :calcit-version` 和 `package.json @calcit/procs` 配对固定；
已发布的 `0.0.58` 配对预发布版 `0.30.1-alpha.5`，将 Recollect 0.0.63、
WS-EDN 0.0.43、Message 0.0.37、Util 0.0.29、UI 0.7.41 和 Respo 0.16.122
统一到同一依赖图，不混用 hash。稳定 0.30.0 消费者继续使用 0.0.54，不能只更新
模块而保留旧 CLI/runtime。当时 0.30.1 尚未正式发布，当前正式组合见文首。

此前源码继续使用 alpha.5 CLI/runtime，依赖升级到已发布的 Recollect **0.0.65**，
消费其 diff/patch 的 Option 边界修复与类型收敛；其他模块和 npm runtime 不变。
已发布 0.0.58 的依赖图不会随源码改变，当前声明须在下一模块版本正式发布后才能作为
下游升级目标。剩余 wire、兼容派发与缓存编码的 nil 合同见 [Option 与 wire 边界](docs/option-wire-boundaries.md)。
0.0.57 仅更新对正式 WS-EDN 0.0.42 的依赖声明，使下游可以使用 strict Caps
安装该 Option 配置读取补丁；库源码、公开 schema、协议和原测试不变。
以下为先前迁移记录，不代表本次重新改写了这些实现。
先前迁移收紧 `render-app!` 接受的 renderer 首参为 DomElement，
与已有先解包的 `mount-target` 及 Respo SSR 入口一致。实际渲染、协议及附带测试不变；
原 Node 回归的三处容器拒绝断言兼容 alpha.4 的通用 `&get` 错误文本，
保留原输入、拒绝、cursor 身份与不派发断言，不增加检查或测试组；
安装不覆盖本地开发模块或共享缓存。候选版本号不表示已发布，正式 tag 必须等
最新 CI/review、真实消费者和精确合并 main 验收后创建。
依赖的正式版本以 `deps.cirru` 为准，模块发布状态以同名 tag/Release 为准。
语义测试放在定义 `:tests`，原 Node harness 重放同一 AST，并验证真实 WebSocket、
持久化与 SIGINT；浏览器回归使用隔离存储，不接触生产数据。

为 0.30.1 迁移的 12 处程序读取及 4 处原测试读取使用公开 `get` 与 Option 匹配，
保留缺失和存在 nil 的原结果、惰性 fallback、字段解码及原断言。登录与事件入口继续
拒绝非 Map，由既有 typed get lowering 保留 Map 专用访问，不叠加重复解码；
容器仍在原分支先执行 nil state fallback，不提前拒绝离线状态。
登录文本、删除消息的 ID 和消息协议读取在 Option 分支内直接调用原解码器，
分支结果分别为 String 与 Result<Message,String>，不先恢复开放 nil 中间值。
数据库 users/sessions/pages 也在分支内直接解码；备份路径在分支内转为 String，
保留原 nil 文本与日期目录行为，不选择新的默认路径。
缺失字段仍在原位置交给同一个 nil 解码分支，保留完整错误文本、字段检查顺序与
失败时不派发的行为；不将缺失值当作空字符串。附带协议回归由原 Node harness
重放同一 AST，登录宿主回归还核对缺失/nil/false/数字的精确错误。
旧 cursor 派发、state fallback 和 wire 可空字段仍按既有边界处理，
这些改动不表示所有开放数据已成为闭合模型。
登录初值在 Option 分支内解码为 LoginState，保留缺失/nil 的原初值、旧具名
Struct 输入与精确错误；cursor 内部保留 Option，缺失 cursor 时使用根 cursor `[]`，
已存在的 cursor 原值仍交给原 dispatch 边界，不把混合 key 路径转成字符串。
父容器仍执行原 Map 读取检查，不生成未使用的 nil payload。
原 61 项定义测试、完整 strict 及现有 7 项 Node 回归在旧 alpha.3 配对上通过；
混合 cursor 引用身份、空字符串/Unicode 输入、非法事件不派发及错误传播均有宿主回放。
正式 0.30.0 配对和上述正式图已复跑完整 strict、原 61 项定义测试、原 7 项
Node 回归、103/124 项 browser/node 公开定义及两入口构建。真实隔离浏览器验证
双访客人数增量、断开/重连和 Unicode 输入，未创建账号或接触原存储。
Tabletwo 的独立消费者副本完成完整 strict、51+2 项测试、构建和实际 WSS/持久化回放。
这些是候选验收，不替代最新远端 CI/review、精确 main 或正式 tag 安装证据。
额外通用 JS replay 不能在 Node 中加载浏览器 DOM 入口，不作为通过记录；
原 target-specific Node harness 和真实浏览器分别覆盖对应宿主。
此前 review 在既有 Node 用例补齐空白默认值与调用方预填登录字段断言，
保留 cursor 身份、非法输入拒绝和事件断言；不增加测试组、脚本或框架。
上述 0.30.0 验收是历史基线，不代替本次 0.30.1 配对的真实消费者与远端验收。
开发 watch 直接使用入口的 `-w` 持续模式，保留 browser / Node 各自输出目录。

### 限制

- Router.data、pages、事件与传输输入不是已证明的闭合业务模型，具体消费前必须检查。
- 完整升级验收还包括发布版 strict workflow 与实际业务，不以局部类型检查或源码零命中替代。

迁移经过与验证范围见：

- [类型边界与协议交付记录](history/20261004-type-boundary-delivery.md)
- [发布依赖与宿主回调回归](history/20261005-published-dependencies-and-host-callbacks.md)
- [Respo alpha.7 正式依赖下游回归](history/20261005-respo-alpha7-published-consumer.md)
- [Calcit alpha.16 与 Recollect 0.0.56](history/20261007-alpha16.md)
- [空 Reel 模板的真实类型与静态检查限制](history/20261005-empty-reel-nil-contract.md)

COS Actions 只上传前端 `dist`，不部署服务端。生产前缀仍为
`Cumulo/cumulo-reel.calcit/`；PR 使用 `pr/<number>/<run-id>/<attempt>/`，
避免不同 PR 或重跑覆盖资源。draft 与 fork PR 不上传；同一 PR 的运行排队，
不同 PR 使用独立前缀。上传校验仅使用 Action 内置 `public-base-url`，无额外脚本。

## License

MIT
