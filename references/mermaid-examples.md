# Mermaid 图表示例参考

本文件包含视频笔记中常用的 Mermaid 图表示例，供生成笔记时参考。

---

## 脑图 (Mindmap) 示例

### 基础脑图

```mermaid
mindmap
  root((机器学习基础))
    (监督学习)
      [分类]
        二分类
        多分类
      [回归]
        线性回归
        多项式回归
    (无监督学习)
      [聚类]
        K-Means
        层次聚类
      [降维]
        PCA
        t-SNE
    (强化学习)
      [策略梯度]
      [Q-Learning]
```

### 圆形脑图

```mermaid
mindmap
  root((Web开发))
    前端
      HTML
      CSS
      JavaScript
        React
        Vue
    后端
      Node.js
      Python
      数据库
        MySQL
        MongoDB
    DevOps
      Docker
      CI/CD
```

---

## 流程图 (Flowchart) 示例

### 垂直流程图

```mermaid
flowchart TD
    A[用户输入] --> B[数据验证]
    B --> C{数据是否有效?}
    C -->|是| D[处理数据]
    C -->|否| E[返回错误信息]
    D --> F[存储结果]
    F --> G[返回成功]
    E --> H[用户修正]
    H --> B
```

### 水平流程图

```mermaid
flowchart LR
    A[需求分析] --> B[系统设计]
    B --> C[编码实现]
    C --> D[单元测试]
    D --> E[集成测试]
    E --> F[部署上线]
```

### 泳道图

```mermaid
flowchart TD
    subgraph 前端
        A[用户操作] --> B[发送请求]
    end
    subgraph 后端
        B --> C[接收请求]
        C --> D[业务处理]
        D --> E[数据库操作]
    end
    subgraph 数据库
        E --> F[数据存取]
    end
    F --> G[返回结果]
    G --> A
```

---

## 序列图 (Sequence Diagram) 示例

### 请求响应流程

```mermaid
sequenceDiagram
    participant U as 用户
    participant C as 客户端
    participant S as 服务器
    participant DB as 数据库

    U->>C: 发起请求
    C->>S: HTTP Request
    S->>DB: 查询数据
    DB-->>S: 返回数据
    S-->>C: HTTP Response
    C-->>U: 展示结果
```

### 认证流程

```mermaid
sequenceDiagram
    actor User
    participant App as 应用
    participant Auth as 认证服务

    User->>App: 输入账号密码
    App->>Auth: 验证请求
    Auth-->>App: 返回Token
    App->>App: 存储Token
    App-->>User: 登录成功
    User->>App: 访问受保护资源
    App->>Auth: 验证Token
    Auth-->>App: Token有效
    App-->>User: 返回资源
```

---

## 甘特图 (Gantt) 示例

```mermaid
gantt
    title 项目开发计划
    dateFormat  YYYY-MM-DD
    section 设计阶段
        需求分析     :done, des1, 2024-01-01, 2024-01-07
        UI设计       :active, des2, 2024-01-08, 2024-01-14
    section 开发阶段
        前端开发     :dev1, 2024-01-15, 2024-02-05
        后端开发     :dev2, 2024-01-15, 2024-02-05
    section 测试阶段
        集成测试     :test1, 2024-02-06, 2024-02-12
        用户测试     :test2, 2024-02-13, 2024-02-19
```

---

## 图表选择指南

| 内容类型 | 推荐图表 | 方向/格式 |
|---------|---------|----------|
| 知识体系/概念关系 | mindmap | root → 子节点 |
| 操作步骤/流程 | flowchart TD | 从上到下 |
| 时间线/阶段流程 | flowchart LR | 从左到右 |
| 系统交互 | sequenceDiagram | 时序 |
| 项目计划 | gantt | 时间轴 |
| 决策逻辑 | flowchart TD | 含条件分支 |
| 对比分析 | 表格或子图 | - |
