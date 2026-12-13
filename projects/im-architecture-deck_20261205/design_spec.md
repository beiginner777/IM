<!-- ppt-master-schema: design-spec/v1 -->
# IM 即时通讯系统架构 - Design Spec

## I. Project Information

| Item | Value |
| --- | --- |
| Project Name | im-architecture-deck |
| Canvas Format | PPT 16:9 (1280x720) |
| Page Count | 10 |
| Primary Language | zh-CN |
| Target Audience | 后端/分布式方向的工程师与架构师，熟悉微服务、Redis/MySQL、gRPC 等常见组件 |
| Communication Intent | 介绍 IM 系统的整体架构与核心链路：讲清各服务职责、关键时序（登录、消息收发、文件上传），以及背后的技术选型（Nginx、gRPC、Redis Sentinel、MySQL 主从、布隆过滤器、三层限流、JWT 等） |
| Desired Audience Outcome | 听众能复述「系统由哪些服务组成、如何协作」，并说清 2–3 条核心链路（登录+服务发现 / 消息收发+ACK / 文件分片上传）的完整流程 |
| Core Message / Ask / Action | 微服务化 IM 系统：Nginx 统一入口 + Auth/Status/Chat/Resource 多服务 + Redis Sentinel/MySQL 主从存储，支撑登录鉴权、消息分发与文件传输 |
| Delivery Context | 主讲人主导的技术分享/评审，之后可留档供团队查阅 |
| Artifact Afterlife | 技术归档 + 新人 onboarding 参考 |
| Reading Mode | balanced |
| Content Strategy | balanced（重构成叙事，保留全部实质） |
| Design Style | 方向1 — 工程白底·瑞士网格（swiss-minimal + instructional） |
| AI Image Acquisition Path | not applicable |
| Generation Mode | continuous |
| Spec Refinement | disabled |
| Speaker Notes | enabled — final Stage-2 proactive policy |
| Custom Animations | disabled — final Stage-2 proactive policy |
| Narration Audio | disabled — final Stage-2 proactive policy |
| Created Date | 2026-12-05 |

## II. Canvas Specification

| Property | Value |
| --- | --- |
| Format | PPT 16:9 |
| Dimensions | 1280 × 720 |
| viewBox | `0 0 1280 720` |
| Margins | 64 |
| Content Area | 1152 × 592 |

## III. Visual Theme

### Theme Style

- **Mode**: instructional
- **Visual style**: swiss-minimal
- **Theme**: 工程技术蓝图 — 白底灰面 + 科技蓝强调，流程图/组件框 + 箭头流
- **Tone**: 专业、克制、清晰

### Color Scheme

| Role | HEX | Purpose |
| --- | --- | --- |
| Background | #FFFFFF | 页面主底 |
| Secondary background | #F4F6F8 | 卡片/面板底 |
| Primary | #1565C0 | 服务组件框、主流程箭头 |
| Accent | #1565C0 | 关键节点强调 |
| Secondary accent | #00ACC1 | 次流程/存储组件 |
| Body text | #263238 | 正文 |
| Secondary text | #607D8B | 标注、说明 |
| Divider | #E0E4E8 | 分隔线、边框 |

## IV. Typography System

### Font Plan

| Role | Character (Reference) | Primary | English if non-English | Fallback tail |
| --- | --- | --- | --- | --- |
| Title | 无衬线粗体 | Microsoft YaHei | Segoe UI | sans-serif |
| Body | 无衬线正文 | Microsoft YaHei | Segoe UI | sans-serif |
| Data | 等宽（技术标注） | Consolas | Consolas | monospace |

- **Title stack**: Microsoft YaHei, Segoe UI, sans-serif
- **Body stack**: Microsoft YaHei, Segoe UI, sans-serif
- **Data stack**: Consolas, monospace

### Font Size Hierarchy

| Purpose | Anchor Size (px) |
| --- | ---: |
| Body | 24 |
| Title | 42 |
| Subtitle | 32 |
| Annotation | 18 |
| Data | 18 |

## V. Layout Principles

### Deck-wide Direction

- **Hierarchy direction**: 标题置顶 → 主图/主内容居中 → 底部标注或结论
- **Composition tendency**: 每页「一个主结论 + 一张原生 SVG 架构/时序图」
- **Cross-page continuity**: 统一顶部标题栏与页码；组件配色一致（客户端灰框、服务蓝框、存储青框、数据流箭头）
- **Spacing posture**: 图页 dense，封面/收尾 breathing
- **Spacing anchors**: page margin 64 · block gap 24 · column gutter 24 · corner radius 8 · body leading 1.4

## VI. Icon Usage Specification

- **Primary bundled library**: none

| Icon Path | Suitable Scenarios |
| --- | --- |

## VIII. Image Resource List

| Filename | Dimensions | Ratio | Purpose | Type | Image pattern | Crop Policy | Acquire Via | Status | Reference | text_policy | page_role |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |

## IX. Content Outline

### Part 1: 系统总览

#### Slide 01 - 封面

- **Audience move**: 从「不了解这套系统」→「知道这是一套微服务化 IM 系统，理解其规模与要点」
- **Relationships**: none
- **Composition**: 居中大标题 + 副标题 + 一句核心 hook；左下角技术标签，右上角页码
- **Title**: IM 即时通讯系统架构
- **Core message**: 微服务化 IM 系统：Nginx 统一入口 + 多服务协作 + Redis/MySQL 高可用存储
- **Content**:
  - 副标题：核心架构与关键链路设计
  - Hook：一条消息，如何在多台服务器之间完成「收 → 校验 → 转发 → 落库」
  - 三大能力标签：登录鉴权 / 消息分发 / 文件传输

#### Slide 02 - 总体架构

- **Audience move**: 从「零散认知」→「建立全局地图：入口 → 服务 → 存储」
- **Relationships**: 客户端 parent Nginx；Nginx link AuthServer/StatusServer/ChatServer1/ChatServer2/ResourceServer；StatusServer link ChatServer/ResourceServer（服务发现）；服务 membership Redis Sentinel 与 MySQL 主从
- **Composition**: 一张分层总体架构图居中：客户端层 / 入口层 / 服务层 / 存储层，自上而下
- **Title**: 总体架构
- **Core message**: Nginx 统一入口分发请求，StatusServer 做服务发现，各业务服务独立，存储用 Redis Sentinel + MySQL 主从
- **Content**:
  - 客户端（桌面 Qt + Web React）经 Nginx(8100) 统一入口
  - AuthServer(8080)：登录/注册/鉴权（HTTP）
  - StatusServer(50052)：gRPC 服务发现 + 心跳摘除
  - ChatServer1/2(8090/8091)：TCP 长连接消息
  - ResourceServer(9090)：文件分片传输
  - 存储：Redis Sentinel(6380-6382) + MySQL 主从(3307/3308)

#### Slide 03 - 服务拆分与职责

- **Audience move**: 从「知道有这些服务」→「明确每个服务的单一职责与通信协议」
- **Relationships**: 服务列表（Auth/Status/Chat/Resource）各自 membership 职责；协议 contrast HTTP/gRPC/TCP
- **Composition**: 四列卡片并列，每列一个服务：职责 + 协议 + 端口
- **Title**: 服务拆分与职责
- **Core message**: 按职责拆分 4 类服务，控制面用 HTTP/gRPC，数据面用 TCP 长连接
- **Content**:
  - AuthServer：HTTP 短连接，登录/注册/验证码
  - StatusServer：gRPC + TCP 双通道，服务注册/发现/心跳摘除
  - ChatServer：TCP 长连接，消息收发/去重/限流
  - ResourceServer：TCP 长连接，文件分片上传/下载

### Part 2: 核心链路时序

#### Slide 04 - 登录 + 服务发现时序

- **Audience move**: 从「只知道要登录」→「能复述登录链路的每一步」
- **Relationships**: Client link Nginx link AuthServer；AuthServer link BloomFilter link MySQL（预判+校验）；AuthServer link StatusServer（gRPC 取 ChatServer）；AuthServer 返回 JWT link Client
- **Composition**: 横向时序图：Client → Nginx → AuthServer → MySQL/StatusServer，箭头标步骤编号
- **Title**: 登录 + 服务发现时序
- **Core message**: 登录经布隆预判 + bcrypt 校验后，向 StatusServer 取负载最低的 ChatServer，签发 JWT
- **Content**:
  - ① Client POST /loginAddr → Nginx → AuthServer
  - ② BloomFilter 预判用户名是否存在
  - ③ MySQL 读用户名 → bcrypt 校验密码
  - ④ StatusServer gRPC GetChatServer（选 con_count 最低）
  - ⑤ 返回 host/port + JWT token
  - ⑥ 异地登录检测 + 踢旧设备

#### Slide 05 - 消息收发 + ACK 时序

- **Audience move**: 从「以为消息直接入库」→「理解先 ACK 后落库的异步模型」
- **Relationships**: ClientA link ChatServer1；ChatServer1 link 去重 link 限流 link 生成msgId；ChatServer1 返回 ACK link ClientA；ChatServer1 link 本机转发 或 link gRPC link ChatServer2 link ClientB
- **Composition**: 时序图：发送方 → ChatServer → (本机/跨机) → 接收方；ACK 虚线回送
- **Title**: 消息收发 + ACK 时序
- **Core message**: 消息先过限流/去重，立即回 ACK，再异步落库，跨机经 gRPC 转发
- **Content**:
  - ① 三层限流（全局 QPS → 令牌桶 → Redis 分布式）
  - ② generateMsgId + 去重判断
  - ③ 立即回 ACK（发送方确认）
  - ④ 接收方在线：本机直接转发 / 跨机 gRPC NotifyTextChatMsg
  - ⑤ 消息异步入队（msg:queue:pending）

#### Slide 06 - 消息落库（异步批量 + 分表）

- **Audience move**: 从「不知如何扛高频写」→「理解攒批 + 分表的设计」
- **Relationships**: 消息队列 link flushWorker（攒批）link ShardRouter（分表）link MySQL 分表；失败 branch 重试队列 → 死信队列
- **Composition**: 横向流程：队列 → 攒批 → 分表路由 → 批量 INSERT → 失败重试分支
- **Title**: 消息落库（异步批量 + 分表）
- **Core message**: 后台线程攒批 100 条/100ms 批量 INSERT，按 thread_id 分 4 表，失败进重试/死信队列
- **Content**:
  - ① flushWorker RPop 攒批（100 条 或 100ms）
  - ② ShardRouter：thread_id mod 4 → chatmessage_N
  - ③ 批量 INSERT（主库）
  - ④ 失败 → 重试队列（≤3 次）→ 死信队列

#### Slide 07 - 文件分片上传 + 断点续传

- **Audience move**: 从「不知道大文件怎么传」→「理解分片 + 进度续传机制」
- **Relationships**: Client link ChatServer link ResourceServer；ResourceServer link FileWorker link 磁盘；ResourceServer link Redis FileInfo（进度）
- **Composition**: 时序图：Client → ChatServer → ResourceServer → 磁盘；Redis 记录进度，续传分支回读
- **Title**: 文件分片上传 + 断点续传
- **Core message**: 文件分片经 ChatServer 路由到 ResourceServer，进度存 Redis 支持断点续传
- **Content**:
  - ① Client 请求 → 一致性哈希路由到 ResourceServer
  - ② 分片上传（filename/seq/data）
  - ③ FileWorker 写磁盘
  - ④ 更新 Redis FileInfo（进度）
  - ⑤ 断点续传：按 Redis 进度续传

### Part 3: 存储与可靠性

#### Slide 08 - 存储层：Redis Sentinel + MySQL 主从

- **Audience move**: 从「知道用了 Redis/MySQL」→「理解其高可用与读写分离设计」
- **Relationships**: 服务 link Redis Master；Redis Master parent 2 Slave + 3 Sentinel；服务 link MySQL Master；MySQL Master link MySQL Slave（复制）
- **Composition**: 左右分区：左侧 Redis 哨兵集群拓扑，右侧 MySQL 主从拓扑
- **Title**: 存储层：Redis Sentinel + MySQL 主从
- **Core message**: Redis 哨兵主从 + MySQL 主从，读写分离 + 自动故障切换
- **Content**:
  - Redis：1 主 2 从 + 3 哨兵，主写从读，宕机自动切换
  - MySQL：主从复制，写主读从
  - 用途：Redis（会话/token/队列/限流），MySQL（用户/消息/好友）

#### Slide 09 - 三层限流（消息防刷）

- **Audience move**: 从「知道要限流」→「理解三层限流的分工与降级策略」
- **Relationships**: L1 全局QPS order L2 令牌桶 order L3 Redis分布式；全过 link 业务处理；Redis 宕机 branch 降级放行
- **Composition**: 纵向漏斗三层：L1 → L2 → L3 → 业务，逐层收窄
- **Title**: 三层限流（消息防刷）
- **Core message**: 全局 QPS 保护服务器，本地令牌桶快速，Redis 分布式保证跨机公平，Redis 宕机自动降级
- **Content**:
  - L1 全局 QPS（5000 msg/s）保护 Server
  - L2 本地令牌桶（10/s，burst 15）纯内存快速
  - L3 Redis 分布式（INCR + EXPIRE 1s）跨机公平
  - Redis 宕机 → 自动放行，降级 L1+L2

### Part 4: 收尾

#### Slide 10 - 技术栈总结

- **Audience move**: 从「理解了各环节」→「带走一张技术选型全景图与核心结论」
- **Relationships**: 技术栈 membership 分类（网络/通信/存储/自研中间件）
- **Composition**: 四分区技术栈全景 + 底部核心 takeaway
- **Title**: 技术栈总结
- **Core message**: 用成熟组件（Nginx/gRPC/Boost.Asio/Redis/MySQL）+ 自研中间件（布隆/令牌桶/JWT/一致性哈希）构建高可用 IM
- **Content**:
  - 网络：Nginx + Boost.Beast/Asio
  - 通信：gRPC（控制面）+ 自定义 TCP 协议（数据面）
  - 存储：Redis Sentinel + MySQL 主从分表
  - 自研：布隆过滤器 / 令牌桶 / JWT / 一致性哈希 / 消息去重
  - Takeaway：先 ACK 后落库 + 三层限流 + 分表，是扛高并发的三块基石

## X. Speaker Notes Requirements

- **Generation**: enabled
- **Filename**: match each SVG filename under `notes/`
- **Content**: 每页一条讲解脉络：页面主结论 + 图中关键步骤的口播补充；内容源自项目源码与架构文档，不新增外部事实
- **Total duration**: 约 8-10 分钟
- **Notes style**: conversational（口语化技术讲解）
- **Presentation purpose**: 介绍 IM 系统整体架构与核心链路，支撑技术评审与后续 onboarding
