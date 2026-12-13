<!-- ppt-master-schema: spec-lock/v1 -->
# Execution Lock

## canvas
- viewBox: 0 0 1280 720
- format: PPT 16:9

## communication
- primary_language: zh-CN
- audience: 后端/分布式方向的工程师与架构师，熟悉微服务、Redis/MySQL、gRPC 等常见组件
- objective: 介绍 IM 系统的整体架构与核心链路，使听众能复述服务组成与协作，并说清登录、消息收发、文件上传三条核心链路的完整流程
- core_message: 微服务化 IM 系统：Nginx 统一入口 + Auth/Status/Chat/Resource 多服务 + Redis Sentinel/MySQL 主从存储

## mode
- mode: instructional

## visual_style
- visual_style: swiss-minimal

## colors
- background: #FFFFFF
- secondary_bg: #F4F6F8
- primary: #1565C0
- accent: #1565C0
- secondary_accent: #00ACC1
- body_text: #263238
- secondary_text: #607D8B
- divider: #E0E4E8

## typography
- font_family: Microsoft YaHei, Segoe UI, sans-serif
- title_family: Microsoft YaHei, Segoe UI, sans-serif
- body_family: Microsoft YaHei, Segoe UI, sans-serif
- data_family: Consolas, monospace
- body: 24
- title: 42
- subtitle: 32
- annotation: 18
- data: 18

## icons
- library: none
- inventory: none

## page_rhythm
- P01: anchor
- P02: dense
- P03: dense
- P04: dense
- P05: dense
- P06: dense
- P07: dense
- P08: dense
- P09: dense
- P10: anchor

## pptx_structure
- mode: flat

## forbidden
- `mask`, `<style>`, `class`, external CSS, `<foreignObject>`, `textPath`, `@font-face`, `<animate*>`, `<set>`, `<script>` / event attributes, `<iframe>`
- HTML named entities in text; write typography as raw Unicode and escape XML reserved characters
