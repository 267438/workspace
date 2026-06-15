# 记账助手 — 前端对接提示词模板

> 适用场景：将此提示词给 AI 助手（如 Cursor / Claude Code / Copilot）或前端开发者，自动生成前端的 API 对接层代码  
> 生效接口版本：P0 功能补全（2026-05-17）  
> 后端技术栈：Spring Boot 3.2 + MyBatis-Plus + JWT 认证  
> 推荐前端技术栈：Vue 3 + TypeScript + Axios + Pinia

---

## 一、对接须知

### 1.1 认证方式

所有接口（除登录/注册外）均需在请求头携带 JWT Token：
```
Authorization: Bearer <token>
```

登录接口 `POST /api/auth/login` 返回的 `token` 字段即为 JWT Token，存储到前端 localStorage 中，后续每次请求带上。

### 1.2 统一响应格式

```typescript
// 成功响应
interface ResponseVO<T> {
  code: 200;
  msg: "success";
  data: T;
}

// 失败响应
interface ResponseVO<T> {
  code: 400 | 401 | 403 | 500;
  msg: string;           // 错误描述
  data: null;
}
```

- `200` = 成功
- `400` = 请求参数错误
- `401` = 未登录/Token过期
- `403` = 无权限
- `500` = 服务器内部错误

### 1.3 通用操作

- 登录后所有接口自动携带 `Authorization` 头
- Token 过期后拦截 401 响应，跳转登录页
- 所有时间参数统一使用 `yyyy-MM-dd` 格式
- 金额字段统一为 `number` 类型，保留两位小数

---

## 二、认证模块（Auth）

### 2.1 登录

```
POST /api/auth/login
Content-Type: application/json

Request:
{
  "username": string,
  "password": string,
  "verifyId": string,      // 滑块验证码ID
  "captchaToken": string   // 滑块验证通过的token
}

Response:
{
  "code": 200,
  "data": {
    "token": "eyJhbGciOiJIUzI1NiJ9...",   // JWT Token，存储到localStorage
    "user": {
      "id": number,
      "username": string,
      "email": string | null
    }
  }
}
```

### 2.2 获取滑块验证码

```
GET /api/auth/slide-captcha

Response:
{
  "code": 200,
  "data": { /* 滑块验证码数据，按 AJ-Captcha 标准格式处理 */ }
}
```

---

## 三、账单模块（DailyBill）

### 3.1 新增账单

```
POST /api/daily-bill
Content-Type: application/json

Request:
{
  "billDate": "2026-05-17",            // 账单日期，必填
  "type": "expense",                   // income-收入，expense-支出
  "amount": 28.50,                     // 金额，必填
  "category": "餐饮",                   // 分类名称，必填（保留旧字段）
  "categoryId": 1,                     // 分类ID（新增，关联bill_category表）
  "description": "星巴克拿铁",           // 明细描述
  "remark": "和同事一起"                 // 备注
}

Response: { "code": 200, "data": { /* 创建的账单对象 */ } }
```

### 3.2 获取账单列表（分页+多条件筛选）

```
GET /api/daily-bill?page=1&size=10&month=2026-05&category=餐饮&type=expense&keyword=星巴克

Query Parameters:
- page:     number  (默认1)
- size:     number  (默认10)
- month:    string  (可选，格式：2026-05)
- category: string  (可选，分类名称)
- type:     string  (可选，income/expense)
- keyword:  string  (可选，匹配description和remark)

Response:
{
  "code": 200,
  "data": {
    "list": [
      {
        "id": number,
        "userId": number,
        "billDate": "2026-05-17",
        "type": "expense",
        "amount": 28.50,
        "category": "餐饮",
        "categoryId": number,
        "description": "星巴克拿铁",
        "remark": string | null,
        "createTime": "2026-05-17T12:00:00"
      }
    ],
    "total": number  // 总记录数
  }
}
```

### 3.3 获取单条账单

```
GET /api/daily-bill/{id}

Response: { "code": 200, "data": { /* DailyBill对象 */ } }
```

### 3.4 更新账单

```
PUT /api/daily-bill/{id}
Content-Type: application/json

Request: { /* 同新增，需要修改的字段 */ }
Response: { "code": 200, "msg": "更新成功" }
```

### 3.5 删除账单

```
DELETE /api/daily-bill/{id}

Response: { "code": 200, "msg": "删除成功" }
```

### 3.6 上传Excel

```
POST /api/daily-bill/upload
Content-Type: multipart/form-data

Request:
- file: File  // .xlsx 或 .xls

Response:
{
  "code": 200,
  "data": {
    "uploadTaskId": string,         // 上传任务唯一ID
    "successCount": number,         // 成功导入条数
    "errorCount": number,           // 失败条数
    "errors": [                     // 失败详情（可能为空）
      {
        "rowNum": number,
        "data": { /* 行数据 */ },
        "error": string
      }
    ],
    "fieldCheckResult": { /* 动态字段检测结果 */ }
  }
}
```

---

## 四、📊 统计分析模块（统计增强 - P0-3）

### 4.1 月度收支总览

```
GET /api/daily-bill/statistics?month=2026-05

Response:
{
  "code": 200,
  "data": {
    "month": "2026-05",
    "totalIncome": 8000.00,       // 总收入
    "totalExpense": 3200.50,      // 总支出
    "balance": 4799.50,           // 结余
    "incomeCount": 2,             // 收入笔数
    "expenseCount": 35,           // 支出笔数
    "totalCount": 37              // 总笔数
  }
}
```

### 4.2 分类聚合统计（饼图数据）

```
GET /api/daily-bill/stats/category?month=2026-05&type=expense

Response:
{
  "code": 200,
  "data": [
    {
      "category": "餐饮",
      "total": 1200.00,           // 该分类总金额
      "count": 15,                // 该分类笔数
      "percentage": 37.5          // 占总支出百分比，保留1位小数
    },
    {
      "category": "交通",
      "total": 500.00,
      "count": 8,
      "percentage": 15.6
    }
  ]
}
```
→ **前端用途**：用 ECharts 饼图展示各分类支出占比，每个 item 的 category 为图例名称，total 为值，percentage 可展示在 tooltip 中。

### 4.3 月度每日趋势（折线图数据）

```
GET /api/daily-bill/stats/trend?month=2026-05

Response:
{
  "code": 200,
  "data": [
    {
      "date": "2026-05-01",
      "income": 0.00,              // 该日收入
      "expense": 120.50            // 该日支出
    },
    {
      "date": "2026-05-02",
      "income": 0.00,
      "expense": 85.00
    }
    // ... 当月每一天（含无数据的日期，值为0.00）
  ]
}
```
→ **前端用途**：用 ECharts 双轴折线图或面积图展示每日收支变化曲线。date 为 X 轴，expense/income 为双 Y 轴。

### 4.4 月度对比分析（环比）

```
GET /api/daily-bill/stats/compare?month=2026-05

Response:
{
  "code": 200,
  "data": {
    "currentMonth": {              // 当月数据
      "month": "2026-05",
      "totalIncome": 8000.00,
      "totalExpense": 3200.50,
      "balance": 4799.50,
      "incomeCount": 2,
      "expenseCount": 35,
      "totalCount": 37
    },
    "lastMonth": {                 // 上月数据
      "month": "2026-04",
      "totalIncome": 7500.00,
      "totalExpense": 3800.00,
      "balance": 3700.00,
      "incomeCount": 1,
      "expenseCount": 40,
      "totalCount": 41
    },
    "changes": {                   // 环比变化
      "expenseChange": -15.8,      // 支出变化百分比（负数=减少，正数=增加）
      "incomeChange": 6.7,         // 收入变化百分比
      "expenseDiff": -599.50,      // 支出差额
      "incomeDiff": 500.00         // 收入差额
    }
  }
}
```
→ **前端用途**：本月 vs 上月对比卡片，"省钱打败了 X%" 等趣味化展示，`changes.expenseChange` 为负值时显示绿色省钱趋势。

---

## 五、🏷️ 分类管理模块（BillCategory - P0-2）

### 5.1 获取分类树（一级+子分类嵌套）

```
GET /api/bill-category/tree?type=expense

Query Parameters:
- type: string (可选，income-收入/expense-支出/不传则返回全部)

Response:
{
  "code": 200,
  "data": [
    {
      "id": 1,
      "userId": null,           // null=系统预置，非null=用户自定义
      "name": "餐饮",
      "icon": "🍜",
      "type": "expense",
      "parentId": null,          // null=一级分类
      "sortOrder": 1,
      "status": 1,
      "children": [              // 子分类列表
        {
          "id": 11,
          "name": "午餐",
          "icon": "🍱",
          "type": "expense",
          "parentId": 1,
          "sortOrder": 2,
          "status": 1,
          "children": []         // 三级分类（目前无，但支持无限级）
        }
      ]
    }
  ]
}
```
→ **前端用途**：级联选择器（Cascader）、分类菜单树、分类管理页面展示。

### 5.2 获取平铺分类列表

```
GET /api/bill-category/list?type=expense

Response:
{
  "code": 200,
  "data": [
    { "id": 1, "name": "餐饮", "icon": "🍜", "type": "expense", "parentId": null },
    { "id": 11, "name": "午餐", "icon": "🍱", "type": "expense", "parentId": 1 }
    // ... 所有可见分类（含系统和用户自定义），平铺不分层
  ]
}
```
→ **前端用途**：下拉选择框（Select）、快捷记账分类按钮组。

### 5.3 获取子分类

```
GET /api/bill-category/{parentId}/children

Response: { "code": 200, "data": [ /* BillCategory[] 子分类列表 */ ] }
```

### 5.4 获取分类详情

```
GET /api/bill-category/detail/{id}

Response: { "code": 200, "data": { /* BillCategory对象 */ } }
```

### 5.5 新增分类

```
POST /api/bill-category
Content-Type: application/json

Request:
{
  "name": "咖啡",               // 分类名称，必填
  "icon": "☕",                 // 图标
  "type": "expense",           // income/expense，必填
  "parentId": 1,               // 父分类ID（为空则为一级分类）
  "sortOrder": 7               // 排序序号
}

Response: { "code": 200, "data": { /* 创建的BillCategory对象 */ } }
```

### 5.6 更新分类

```
PUT /api/bill-category/{id}
Content-Type: application/json

Request: { /* 同新增 */ }
Response: { "code": 200, "msg": "更新成功" }
```

### 5.7 删除分类

```
DELETE /api/bill-category/{id}

Response: { "code": 200, "msg": "删除成功" }
// 注意：有子分类时改为禁用而非物理删除
Student。
> 提示：删除时如果有子分类，系统会自动转为禁用状态而非物理删除。
```

---

## 六、🎯 建议的 API 层代码结构

```typescript
// src/api/types.ts — 通用类型定义
export interface ResponseVO<T> {
  code: number;
  msg: string;
  data: T;
}

export interface PageResult<T> {
  list: T[];
  total: number;
}

// src/api/dailyBill.ts — 账单相关接口
export const dailyBillApi = {
  add(data: DailyBillCreateDTO): Promise<DailyBill>,
  list(params: BillListParams): Promise<PageResult<DailyBill>>,
  getById(id: number): Promise<DailyBill>,
  update(id: number, data: Partial<DailyBill>): Promise<string>,
  delete(id: number): Promise<string>,
  uploadExcel(file: File): Promise<ExcelUploadResult>,
  // 统计相关
  getStatistics(month?: string): Promise<MonthStatistics>,
  getCategoryStats(month?: string, type?: string): Promise<CategoryStatsItem[]>,
  getDailyTrend(month?: string): Promise<DailyTrendItem[]>,
  getMonthCompare(month?: string): Promise<MonthCompareResult>,
}

// src/api/billCategory.ts — 分类相关接口
export const billCategoryApi = {
  getTree(type?: string): Promise<BillCategoryNode[]>,
  getList(type?: string): Promise<BillCategory[]>,
  getChildren(parentId: number): Promise<BillCategory[]>,
  getDetail(id: number): Promise<BillCategory>,
  add(data: BillCategoryCreateDTO): Promise<BillCategory>,
  update(id: number, data: Partial<BillCategory>): Promise<string>,
  delete(id: number): Promise<string>,
}

// src/api/auth.ts — 认证相关接口
export const authApi = {
  login(data: LoginRequest): Promise<LoginResult>,
  getSlideCaptcha(): Promise<any>,
}
```

---

## 七、📦 推荐的前端页面结构（仅供参考）

```
src/views/
  login.vue                 — 登录页（滑块验证码+账号密码）
  layout.vue                — 主布局（侧边栏+顶栏）
  dashboard.vue             — 首页概览（月度收支卡片+趋势图+分类饼图）
  bills/
    bill-list.vue           — 账单列表（分页+多条件筛选+搜索）
    bill-add.vue            — 新增账单（表单+级联分类选择器）
    bill-detail.vue         — 账单详情
    bill-import.vue         — Excel导入
  categories/
    category-manage.vue     — 分类管理（树形展示+增删改）
  statistics/
    statistics.vue          — 统计分析页（切换月度+饼图+折线图+环比卡片）
    compare.vue             — 月度对比页
```

---

## 八、📌 注意事项

1. **Token 失效处理**：Axios 响应拦截器捕获 `code === 401`，清空 localStorage 并跳转登录页
2. **金额格式化**：所有金额字段为 `number`，前端统一用 `¥0.00` 格式展示，可使用 `toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 })`
3. **分类缓存**：`GET /api/bill-category/list` 数据可缓存在 Pinia store 中，新增账单时直接从缓存加载
4. **空数据状态**：统计接口在无数据时返回空数组 `[]` 而非 null，前端无需额外判空
5. **本月默认值**：所有统计接口的 `month` 参数不传时默认当月，前端可直接不传
6. **分类图标**：`icon` 字段为 emoji 字符串，前端 `<span>{{ item.icon }}</span>` 即可渲染

---

> 本模板覆盖了 P0 阶段三个功能（用户隔离、分类管理、统计分析增强）的全部新增/变更接口  
> 开发者可直接将此提示词输入 AI 工具，生成 Vue3 + TypeScript + Axios + Pinia 的完整前端 API 对接层
