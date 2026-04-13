# 平台支持参考

## YouTube

### URL 格式识别
- 标准格式：`https://www.youtube.com/watch?v={VIDEO_ID}`
- 短链接：`https://youtu.be/{VIDEO_ID}`
- 嵌入格式：`https://www.youtube.com/embed/{VIDEO_ID}`
- Shorts：`https://www.youtube.com/shorts/{VIDEO_ID}`

### 缩略图 API
```
默认：    https://img.youtube.com/vi/{VIDEO_ID}/default.jpg     (120x90)
中等：    https://img.youtube.com/vi/{VIDEO_ID}/mqdefault.jpg   (320x180)
高质量：  https://img.youtube.com/vi/{VIDEO_ID}/hqdefault.jpg   (480x360)
SD：      https://img.youtube.com/vi/{VIDEO_ID}/sddefault.jpg   (640x480)
最高质量：https://img.youtube.com/vi/{VIDEO_ID}/maxresdefault.jpg (1280x720)
```

### 字幕获取
- 通过 webReader 读取视频页面
- 查找页面中的 transcript 数据
- YouTube 自动字幕可能在页面 JSON 数据中
- 如果有章节（chapters），会显示在视频描述中

### 章节信息
- 通常在视频描述中以 `0:00 章节名` 格式列出
- 提取章节可帮助划分笔记结构

---

## Bilibili

### URL 格式识别
- 标准格式：`https://www.bilibili.com/video/BV{BV_ID}`
- AV格式：`https://www.bilibili.com/video/av{AV_ID}`
- 分P格式：`https://www.bilibili.com/video/BV{BV_ID}?p={P号}`

### 信息提取
- 视频标题：`<h1>` 标签或 meta og:title
- 封面图：meta og:image
- 描述/简介：视频详情区域的文本
- UP主信息：页面中的用户名
- 分P列表：如果有多个分P

### 字幕获取
- B站部分视频有CC字幕
- 字幕信息通常嵌入在页面初始数据中
- 查找 window.__playinfo__ 或类似的 JSON 数据
- 如无法获取字幕，基于标题和描述生成框架笔记

---

## 其他平台

### 通用处理流程
1. 使用 webReader 抓取页面
2. 提取 `<title>` 和 `<meta name="description">` 信息
3. 提取 og:image 作为封面图
4. 尽量获取页面中的文本内容
5. 基于可用信息生成笔记框架

### 已知兼容平台
- 优酷、爱奇艺、腾讯视频等国内平台
- Vimeo
- Twitter/X 视频推文
- 其他公开可访问的视频页面

---

## 内容获取失败时的降级策略

| 可获取信息 | 笔记生成策略 |
|-----------|------------|
| 标题 + 描述 | 生成框架笔记，标注需要用户补充 |
| 标题 + 描述 + 章节 | 生成带时间线的框架笔记 |
| 标题 + 描述 + 字幕 | 生成完整笔记 |
| 仅标题 | 生成最简框架，提示用户提供更多信息 |

## 注意事项
- 尊重视频创作者的版权，笔记仅供个人学习使用
- 不对视频内容进行二次分发
- 如果视频有付费内容或 DRM 保护，不尝试绕过
