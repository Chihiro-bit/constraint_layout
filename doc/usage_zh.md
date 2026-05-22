# Flutter ConstraintLayout 使用指南

一个适用于 Flutter 的约束布局引擎，完整还原 Android `ConstraintLayout` 的开发体验。基于 Flutter 原生 `RenderObject` 体系实现，不依赖 Stack/Positioned 层叠技巧。

---

## 目录

1. [概述](#1-概述)
2. [安装与引入](#2-安装与引入)
3. [快速入门](#3-快速入门)
4. [核心概念](#4-核心概念)
5. [水平约束](#5-水平约束)
6. [垂直约束](#6-垂直约束)
7. [外边距](#7-外边距)
8. [偏移（Bias）](#8-偏移bias)
9. [尺寸模式](#9-尺寸模式)
10. [宽高比](#10-宽高比)
11. [Z 轴层级](#11-z-轴层级)
12. [Gone（隐藏并移除占位）](#12-gone隐藏并移除占位)
13. [辅助线（Guideline）](#13-辅助线guideline)
14. [链式布局（Chain）](#14-链式布局chain)
15. [滚动支持](#15-滚动支持)
16. [调试工具](#16-调试工具)
17. [错误处理](#17-错误处理)
18. [完整示例](#18-完整示例)
19. [API 速查](#19-api-速查)

---

## 1. 概述

Flutter 内置的 Row、Column、Stack 能覆盖大多数布局场景，但当需要表达"控件 A 水平居中于控件 B 的右边缘与父容器右边缘之间"时，往往需要多层嵌套加手动偏移计算。`ConstraintLayout` 解决了这个问题——每个子控件通过具名锚点（兄弟控件或父容器的边缘）声明自己的位置，逻辑清晰，修改方便。

**为什么不用 Stack + Positioned？**

| | Stack + Positioned | ConstraintLayout |
|---|---|---|
| 兄弟关系表达 | 手动计算，容易出错 | 声明式，自动推导 |
| 动态尺寸适配 | 每次变化都要重新算 | 自动重排 |
| 双向文字（RTL）| 需手动处理 | 内置 start/end 支持 |
| 布局依赖排序 | 开发者自行保证 | 拓扑排序自动处理 |
| 循环依赖检测 | 静默产生错误布局 | 运行时抛出 FlutterError |

**核心优势**

- 使用 `MultiChildRenderObjectWidget` + `RenderBox`，无额外组合开销
- 拓扑排序（Kahn BFS 算法）保证子控件始终按正确顺序布局
- 辅助线（Guideline）可在比例或固定位置创建不可见的锚定线
- 链式布局（Chain）用多种分布样式排列一组控件
- 无缝滚动：包裹在 `SingleChildScrollView` 中可自动切换为包裹内容高度模式

---

## 2. 安装与引入

将包添加到 `pubspec.yaml`：

```yaml
dependencies:
  flutter:
    sdk: flutter
  constraint_layout:
    path: ../constraint_layout   # 根据实际路径调整
```

在 Dart 文件中引入：

```dart
import 'package:constraint_layout/constraint_layout.dart';
```

---

## 3. 快速入门

```dart
import 'package:flutter/material.dart';
import 'package:constraint_layout/constraint_layout.dart';

// 第一步：声明类型安全的 ID
const _title  = ConstraintId('title');
const _button = ConstraintId('button');

class MyPage extends StatelessWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstraintLayout(
        children: [
          // 第二步：用 ConstraintItem 包裹每个子控件
          ConstraintItem(
            id: _title,
            topToTop: parent,       // 上边缘 → 父容器上边缘
            startToStart: parent,   // 起始边缘 → 父容器起始边缘
            endToEnd: parent,       // 结束边缘 → 父容器结束边缘
            marginTop: 40,
            child: const Text('你好，ConstraintLayout！',
                style: TextStyle(fontSize: 24)),
          ),

          ConstraintItem(
            id: _button,
            topToBottom: _title,    // 上边缘 → title 的下边缘
            startToStart: parent,
            endToEnd: parent,
            marginTop: 24,
            child: ElevatedButton(
              onPressed: () {},
              child: const Text('开始使用'),
            ),
          ),
        ],
      ),
    );
  }
}
```

**布局效果：**

```
┌─────────────────────────┐
│   你好，ConstraintLayout！  │  ← 水平居中，距顶部 40px
│                         │
│        [ 开始使用 ]       │  ← 水平居中，距 title 底部 24px
│                         │
└─────────────────────────┘
```

---

## 4. 核心概念

### 4.1 ConstraintId

`ConstraintLayout` 中每个控件都需要一个唯一标识符：

```dart
// 方式一：顶层 const 常量（推荐，编译时安全）
const _myWidget = ConstraintId('myWidget');

// 方式二：cId() 简写（等价，更简洁）
final id = cId('myWidget');

// 方式三：行内创建（偶尔使用时可接受）
ConstraintItem(id: ConstraintId('myWidget'), ...)
```

`ConstraintId` 是不可变值类型，相等性基于字符串名称。

### 4.2 parent 占位符

`parent` 是指向 `ConstraintLayout` 自身的保留 ID，用于将子控件约束到布局的四条边：

```dart
import 'package:constraint_layout/constraint_layout.dart';

// parent 是库导出的顶层常量
ConstraintItem(
  id: _myId,
  topToTop: parent,       // 与布局顶部对齐
  endToEnd: parent,       // 与布局末端对齐
  child: ...,
)
```

### 4.3 ConstraintItem — 包装器

`ConstraintLayout` 的每个直接子控件必须是 `ConstraintItem`。它是 `ParentDataWidget`，本身不添加渲染对象，仅将约束元数据附加到子控件上。

```dart
// 简单构造函数——将约束作为命名参数传入
ConstraintItem(
  id: _myId,
  topToTop: parent,
  startToStart: parent,
  child: Text('你好'),
)

// data 构造函数——传入预构建的 ConstraintData 对象
ConstraintItem.data(
  id: _myId,
  data: ConstraintData(topToTop: parent, startToStart: parent),
  child: Text('你好'),
)
```

### 4.4 布局算法

1. **收集**所有子控件，验证 ID 唯一性。
2. **构建依赖图**——边 A→B 表示 B 的位置/尺寸依赖于 A 的解算结果。
3. **拓扑排序**（Kahn BFS 算法）——确定安全的布局顺序；检测循环依赖。
4. **依序测量并定位**每个子控件。
5. **计算自身尺寸**——来自父容器约束，或（滚动模式下）来自子控件的最大底部坐标。
6. **按 zIndex 绘制**（相同 zIndex 则按插入顺序，稳定排序）。

---

## 5. 水平约束

优先使用感知 RTL 的 `start`/`end` 系列。仅当始终表示物理左/右时才使用 `left`/`right`。两者同时设置时，`start`/`end` 优先。

### 5.1 约束字段

| 字段 | 含义 |
|---|---|
| `startToStart: X` | 我的**起始**边与 X 的**起始**边对齐 |
| `startToEnd: X` | 我的**起始**边与 X 的**结束**边对齐（我在 X 的右侧） |
| `endToEnd: X` | 我的**结束**边与 X 的**结束**边对齐 |
| `endToStart: X` | 我的**结束**边与 X 的**起始**边对齐（我在 X 的左侧） |
| `leftToLeft: X` | 我的**左**边与 X 的**左**边对齐（物理方向） |
| `leftToRight: X` | 我的**左**边与 X 的**右**边对齐 |
| `rightToRight: X` | 我的**右**边与 X 的**右**边对齐 |
| `rightToLeft: X` | 我的**右**边与 X 的**左**边对齐 |

### 5.2 图示

**`startToStart: parent`** — 贴左边缘：
```
┌─── parent ───────────────────┐
│[A]                           │
└──────────────────────────────┘
 A.start == parent.start
```

**`endToEnd: parent`** — 贴右边缘：
```
┌─── parent ───────────────────┐
│                          [A] │
└──────────────────────────────┘
 A.end == parent.end
```

**`startToEnd: B`** — A 位于 B 的右侧：
```
┌─── parent ───────────────────┐
│ [B]  [A]                     │
└──────────────────────────────┘
 A.start == B.end
```

**同时设置 `startToStart` + `endToEnd`** — 水平居中（bias 默认 0.5）：
```
┌─── parent ───────────────────┐
│          [  A  ]             │
└──────────────────────────────┘
 两端都约束 → bias 控制位置（默认居中）
```

### 5.3 代码示例

```dart
// 左对齐
ConstraintItem(
  id: cId('left'),
  startToStart: parent,
  topToTop: parent,
  child: const Text('左对齐'),
)

// 右对齐
ConstraintItem(
  id: cId('right'),
  endToEnd: parent,
  topToTop: parent,
  child: const Text('右对齐'),
)

// A 紧贴 B 右侧，间距 8px
ConstraintItem(
  id: cId('b'),
  startToEnd: cId('a'),
  topToTop: cId('a'),
  marginStart: 8,
  child: const Text('B'),
)

// 图标固定在父容器右上角，各留 16px
ConstraintItem(
  id: cId('badge'),
  endToEnd: parent,
  topToTop: parent,
  marginEnd: 16,
  marginTop: 16,
  child: const Icon(Icons.star),
)
```

---

## 6. 垂直约束

| 字段 | 含义 |
|---|---|
| `topToTop: X` | 我的**顶部**边与 X 的**顶部**边对齐 |
| `topToBottom: X` | 我的**顶部**边与 X 的**底部**边对齐（我在 X 下方） |
| `bottomToBottom: X` | 我的**底部**边与 X 的**底部**边对齐 |
| `bottomToTop: X` | 我的**底部**边与 X 的**顶部**边对齐（我在 X 上方） |

### 6.1 图示

**`topToBottom: A`** — B 位于 A 下方：
```
┌─── parent ───────────────────┐
│ [      A      ]              │
│ [      B      ]              │  B.top == A.bottom
└──────────────────────────────┘
```

**`topToTop: A` + `bottomToBottom: A`** — B 垂直居中于 A 的高度范围内：
```
┌─── parent ───────────────────┐
│ [   A（较高）              ]  │
│      [B]                     │  B.top→A.top, B.bottom→A.bottom → 居中
└──────────────────────────────┘
```

### 6.2 代码示例

```dart
// B 在 A 下方，间距 16px
ConstraintItem(
  id: cId('b'),
  topToBottom: cId('a'),
  marginTop: 16,
  startToStart: parent,
  child: const Text('B'),
)

// 评分文字与星级图标垂直居中对齐
ConstraintItem(
  id: cId('label'),
  topToTop: cId('stars'),
  bottomToBottom: cId('stars'),
  startToEnd: cId('stars'),
  marginStart: 8,
  child: const Text('4.5 (1.2k)'),
)

// 页脚距底部 40px
ConstraintItem(
  id: cId('footer'),
  bottomToBottom: parent,
  startToStart: parent,
  endToEnd: parent,
  marginBottom: 40,
  child: const Text('页脚'),
)
```

---

## 7. 外边距

外边距将控件推离其锚定边缘，仅对已约束的一侧生效。

| 参数 | 作用侧 |
|---|---|
| `marginStart` | 控件起始侧（RTL 感知） |
| `marginEnd` | 控件结束侧（RTL 感知） |
| `marginLeft` | 物理左侧（marginStart == 0 时生效） |
| `marginRight` | 物理右侧（marginEnd == 0 时生效） |
| `marginTop` | 顶部 |
| `marginBottom` | 底部 |

**优先级规则**：`marginStart`/`marginEnd` 非零时覆盖 `marginLeft`/`marginRight`。

```dart
// 起始侧留 16px，顶部留 24px
ConstraintItem(
  id: _myId,
  startToStart: parent,
  topToTop: parent,
  marginStart: 16,
  marginTop: 24,
  child: ...,
)

// A 与 B 之间留 12px 间距（A 在 B 左侧）
ConstraintItem(
  id: cId('b'),
  startToEnd: cId('a'),
  marginStart: 12,
  topToTop: cId('a'),
  child: ...,
)
```

---

## 8. 偏移（Bias）

当控件在某轴上**两侧都有约束**时，bias 控制剩余空间的分配比例：

```
bias = 0.0 → 贴起始/顶部边
bias = 0.5 → 居中（默认）
bias = 1.0 → 贴结束/底部边
```

**计算公式：**

```
resolvedLeft = leftAnchor + marginStart
             + max(0, 可用空间) × horizontalBias
```

其中 `可用空间 = rightAnchor − marginEnd − leftAnchor − marginStart − 控件宽度`。

### 8.1 示例——五个圆点展示不同 bias 效果

```dart
for (final (id, bias) in [
  (cId('dot0'),   0.00),
  (cId('dot25'),  0.25),
  (cId('dot50'),  0.50),
  (cId('dot75'),  0.75),
  (cId('dot100'), 1.00),
])
  ConstraintItem(
    id: id,
    startToStart: parent,
    endToEnd: parent,
    topToTop: parent,
    bottomToBottom: parent,
    horizontalBias: bias,
    child: const SizedBox(width: 12, height: 12, child: ...),
  ),
```

```
┌──────────────────────────────────────────────────┐
│●        ●         ●          ●                  ●│
│0.0     0.25      0.5        0.75               1.0│
└──────────────────────────────────────────────────┘
```

---

## 9. 尺寸模式

通过 `ConstraintItem` 的 `width:` 和 `height:` 参数设置。

| 模式 | 常量 | 行为 |
|---|---|---|
| 包裹内容 | `ConstraintDimension.wrapContent` | 子控件自行测量（默认） |
| 匹配父容器 | `ConstraintDimension.matchParent` | 填充父容器该维度的全部空间 |
| 匹配约束 | `ConstraintDimension.matchConstraint` | 填充两个锚点之间的空间（减去外边距） |
| 固定尺寸 | `ConstraintDimension.fixed(px)` | 精确的逻辑像素尺寸 |

### 9.1 wrapContent（默认）

```dart
ConstraintItem(
  id: _id,
  startToStart: parent,
  topToTop: parent,
  // width 和 height 默认为 wrapContent
  child: const Text('我自己决定尺寸'),
)
```

### 9.2 matchParent

```dart
ConstraintItem(
  id: _id,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.matchParent,   // 占满父容器宽度
  height: ConstraintDimension.matchParent,  // 占满父容器高度
  child: Container(color: Colors.blue),
)
```

### 9.3 matchConstraint（等同于 0dp）

需要同一轴上**两端都有锚点**。控件填充锚点之间的空间（减去外边距）。

```dart
// 两侧各留 16px 的全宽输入框
ConstraintItem(
  id: _input,
  topToBottom: _title,
  startToStart: parent,
  endToEnd: parent,
  marginTop: 16,
  marginStart: 16,
  marginEnd: 16,
  width: ConstraintDimension.matchConstraint,
  child: const TextField(),
)
```

```
┌─── parent ───────────────────────┐
│ [         TextField         ]    │
│ ←16→                      ←16→  │
└──────────────────────────────────┘
```

### 9.4 fixed（固定尺寸）

```dart
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.fixed(64),
  height: ConstraintDimension.fixed(64),
  child: CircleAvatar(...),
)
```

---

## 10. 宽高比

`aspectRatio` 强制执行 `宽 / 高` 的比例，需与某一轴的固定尺寸配合使用：

```dart
// 16:9 缩略图——宽度由 matchConstraint 决定，高度按比例计算
ConstraintItem(
  id: _thumbnail,
  topToTop: parent,
  startToStart: parent,
  endToEnd: parent,
  width: ConstraintDimension.matchConstraint,
  aspectRatio: 16 / 9,   // height = width / (16/9)
  child: Image.network('...'),
)

// 正方形头像——宽 80px，高度按 1:1 比例计算
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  width: ConstraintDimension.fixed(80),
  aspectRatio: 1.0,
  child: CircleAvatar(...),
)
```

---

## 11. Z 轴层级

默认情况下，子控件按 `children: [...]` 中的顺序绘制（先加入的在下层）。使用 `zIndex` 可覆盖绘制顺序：

```dart
ConstraintLayout(
  children: [
    // 缩略图——先绘制（底层）
    ConstraintItem(
      id: _thumbnail,
      topToTop: parent,
      startToStart: parent,
      endToEnd: parent,
      width: ConstraintDimension.matchConstraint,
      aspectRatio: 16 / 9,
      child: Container(color: Colors.grey),
    ),

    // 价格标签——绘制在顶层（zIndex: 10）
    ConstraintItem(
      id: _price,
      topToTop: _thumbnail,
      endToEnd: parent,
      marginTop: 12,
      marginEnd: 12,
      zIndex: 10,   // 绘制在所有其他控件之上
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        color: Colors.red,
        child: const Text('¥299', style: TextStyle(color: Colors.white)),
      ),
    ),
  ],
)
```

**规则：**
- `zIndex` 值越大，绘制层级越高（越靠前）。
- 未设置 `zIndex` 的控件以插入顺序作为其有效 z 值。
- `zIndex` 相同时，按插入顺序排列（稳定排序）。

---

## 12. Gone（隐藏并移除占位）

`gone: true` 使控件不可见且从布局中移除——它占据 (0, 0) 处 0×0 的空间。依赖该控件的兄弟控件会将其视为位于原点的零尺寸控件。

```dart
ConstraintItem(
  id: _avatar,
  topToTop: parent,
  startToStart: parent,
  gone: true,               // 不可见，不占空间，位于 (0, 0)
  child: CircleAvatar(...),
)

// 此控件现在从父容器顶部开始（如同 _avatar 不存在）
ConstraintItem(
  id: _name,
  topToBottom: _avatar,     // 解算为 y = 0（avatar 的 gone 底部）
  startToStart: parent,
  marginTop: 8,
  child: const Text('张三'),
)
```

**与 `Visibility(visible: false)` 的区别：**
`Visibility` 保留控件在布局树中（空间保留）。`gone: true` 完全移除布局占位。

---

## 13. 辅助线（Guideline）

`Guideline` 是一个不可见的零尺寸锚定控件，其他子控件可约束到它的边缘。常用于将布局分隔为多个区域（如两列表单）。

### 13.1 竖向辅助线（按 x 定位）

```dart
Guideline(
  id: cId('vGuide'),
  orientation: Axis.vertical,
  fraction: 0.4,   // x = 父容器宽度的 40%
)

// 标签填充左列（parent.start → 辅助线）
ConstraintItem(
  id: cId('label'),
  startToStart: parent,
  endToEnd: cId('vGuide'),     // 标签在辅助线处结束
  topToBottom: cId('prevRow'),
  marginTop: 16,
  child: const Text('邮箱'),
)

// 值填充右列（辅助线 → parent.end）
ConstraintItem(
  id: cId('value'),
  startToEnd: cId('vGuide'),   // 值从辅助线处开始
  endToEnd: parent,
  topToTop: cId('label'),      // 与标签垂直对齐
  child: const Text('zhang@example.com'),
)
```

```
┌──────────────── parent ──────────────────┐
│           40%     │                      │
│  [标签]           │  [值]                │
│                   │                      │
└──────────────────────────────────────────┘
                  辅助线
```

### 13.2 横向辅助线（按 y 定位）

```dart
// 距顶部 200px
Guideline(
  id: cId('hGuide'),
  orientation: Axis.horizontal,
  begin: 200,
)

// 距底部 80px
Guideline(
  id: cId('footer'),
  orientation: Axis.horizontal,
  end: 80,
)

// 距顶部 30% 处
Guideline(
  id: cId('mid'),
  orientation: Axis.horizontal,
  fraction: 0.3,
)
```

### 13.3 定位方式

| 参数 | 行为 |
|---|---|
| `begin: px` | 距起始/顶部边缘固定的逻辑像素数 |
| `end: px` | 距结束/底部边缘固定的逻辑像素数 |
| `fraction: f` | 位置 = 父容器对应维度 × f（0.0–1.0） |

`begin`、`end`、`fraction` 三者中**必须且只能**设置一个。

### 13.4 滚动模式限制

当 `ConstraintLayout` 处于 `SingleChildScrollView` 内时，父容器高度为无穷大。使用 `fraction:` 或 `end:` 的横向辅助线会解算到 `y = 0`，因为没有已知的总高度可供计算。请改用 `begin:` 指定固定像素偏移：

```dart
// 滚动模式中：横向辅助线请用 begin: 而非 fraction:
Guideline(
  id: cId('hGuide'),
  orientation: Axis.horizontal,
  begin: 300,   // ✅ 距顶部 300px，在滚动模式中正常工作
  // fraction: 0.3  ← ❌ 在滚动模式中会解算为 y=0
)
```

---

## 14. 链式布局（Chain）

链式布局沿某轴分布一组控件，支持多种间距样式。使用 `chainItems()` 函数并将其结果展开到 `ConstraintLayout.children` 中。

### 14.1 ChainStyle.spread（均匀分布，含外间距）

各控件独立定位，bias 值为 `(2i+1)/(2n)`，包含首尾外间距。

```
┌──────────────────────────────────────────────────┐
│    [A]       [B]       [C]       [D]    │
│  ← 间距 → ← 间距 → ← 间距 → ← 间距 → ← 间距→│
└──────────────────────────────────────────────────┘
```

```dart
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.spread,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: parent,
  bottomAnchor: parent,
  ids: [cId('a'), cId('b'), cId('c')],
  children: [
    _box('A', Colors.blue),
    _box('B', Colors.green),
    _box('C', Colors.orange),
  ],
),
```

### 14.2 ChainStyle.spreadInside（均匀分布，无外间距）

首项紧贴 `startAnchor`，末项紧贴 `endAnchor`，各项之间间距相等。

```
┌──────────────────────────────────────────────────┐
│[A]          [B]          [C]          [D]│
│ ←── 间距 ──→ ←── 间距 ──→ ←── 间距 ──→   │
└──────────────────────────────────────────────────┘
```

```dart
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.spreadInside,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: parent,
  ids: [cId('a'), cId('b'), cId('c')],
  children: [...],
),
```

### 14.3 ChainStyle.packed（紧凑排列）

各项紧密排列，无间距（或只有 `itemMargin` 间距），从 `startAnchor` 开始。

**单项** packed 链：两端都设置锚点，`bias` 实现居中：

```
┌──────────────────────────────────────────────────┐
│               [  A  ]                            │  bias=0.5 → 居中
└──────────────────────────────────────────────────┘
```

**多项** packed 链：各项从 `startAnchor` 开始依次排列：

```
┌──────────────────────────────────────────────────┐
│[A][B][C][D]                                      │
└──────────────────────────────────────────────────┘
```

> **已知限制**：多项整体居中需要在布局前知道总宽度，而单遍布局引擎不支持此特性。如果需要居中排列的一组控件，请使用 `ChainStyle.spread` 并设置对称的 `startAnchor`/`endAnchor`。

```dart
// 取消+确认按钮组，使用 packed 链
...chainItems(
  axis: Axis.horizontal,
  style: ChainStyle.packed,
  startAnchor: parent,
  endAnchor: parent,
  topAnchor: _divider,
  itemMargin: 12,        // 按钮间距 12px
  ids: [_cancelBtn, _submitBtn],
  children: [
    OutlinedButton(onPressed: () {}, child: const Text('取消')),
    FilledButton(onPressed: () {}, child: const Text('提交')),
  ],
),
```

### 14.4 竖向链

```dart
// 竖向均匀分布链
...chainItems(
  axis: Axis.vertical,
  style: ChainStyle.spread,
  startAnchor: parent,   // 作为 topAnchor
  endAnchor: parent,     // 作为 bottomAnchor
  ids: [cId('x'), cId('y'), cId('z')],
  children: [...],
),
```

### 14.5 chainItems() 参数说明

| 参数 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `axis` | `Axis` | 必填 | `Axis.horizontal` 或 `Axis.vertical` |
| `ids` | `List<ConstraintId>` | 必填 | 每个子控件对应一个 ID |
| `children` | `List<Widget>` | 必填 | 每个 ID 对应一个控件 |
| `style` | `ChainStyle` | `spread` | 分布样式 |
| `startAnchor` | `ConstraintId?` | null | 起始边界（左端或顶端） |
| `endAnchor` | `ConstraintId?` | null | 结束边界（右端或底端） |
| `topAnchor` | `ConstraintId?` | null | 横向链的顶部锚点 |
| `bottomAnchor` | `ConstraintId?` | null | 横向链的底部锚点 |
| `bias` | `double` | 0.5 | 单项 packed 链的居中偏移 |
| `itemMargin` | `double` | 0 | packed 样式中相邻项的间距 |
| `widthMode` | `ConstraintDimension` | `wrapContent` | 每项的宽度模式 |
| `heightMode` | `ConstraintDimension` | `wrapContent` | 每项的高度模式 |

---

## 15. 滚动支持

将 `ConstraintLayout` 包裹在 `SingleChildScrollView` 中即可实现滚动。布局引擎检测到高度约束为无穷时，会自动将自身高度设置为最低子控件底部坐标（包裹内容高度）。

```dart
SingleChildScrollView(
  child: ConstraintLayout(
    children: [
      ConstraintItem(
        id: _header,
        topToTop: parent,
        startToStart: parent,
        endToEnd: parent,
        width: ConstraintDimension.matchConstraint,
        child: Container(height: 200, color: Colors.indigo),
      ),
      ConstraintItem(
        id: _content,
        topToBottom: _header,
        startToStart: parent,
        endToEnd: parent,
        marginTop: 16,
        width: ConstraintDimension.matchConstraint,
        child: const Text('内容区域...'),
      ),
      // 保存按钮——锚定在最后一个内容控件下方，而非父容器底部
      ConstraintItem(
        id: _saveBtn,
        topToBottom: _content,   // ← 锚定到最后一个内容控件
        startToStart: parent,
        endToEnd: parent,
        marginTop: 32,
        marginBottom: 32,
        // bottomToBottom: parent ← ❌ 错误——父容器底部为无穷大
        child: FilledButton(onPressed: () {}, child: const Text('保存')),
      ),
    ],
  ),
)
```

**滚动模式设计建议：**

| 推荐做法 | 避免做法 |
|---|---|
| 用 `topToBottom` 将最后一个控件锚定到上一个兄弟控件 | 使用 `bottomToBottom: parent`（父容器高度为无穷） |
| 横向辅助线使用 `begin:` 固定像素 | 使用 `fraction:` 或 `end:`（在滚动模式中无效） |
| 全宽控件使用 `width: matchConstraint` | — |
| 最后一个控件设置 `marginBottom` 留出底部间距 | 忘记底部留白（内容紧贴屏幕边缘） |

---

## 16. 调试工具

### debugShowIds

在 `ConstraintLayout` 上设置 `debugShowIds: true`，可在每个子控件包围盒的左上角叠加显示其 `ConstraintId` 标签。**仅在 debug 构建模式下生效。**

```dart
ConstraintLayout(
  debugShowIds: true,   // 在 debug 模式下显示 ID 标签
  children: [
    ConstraintItem(id: cId('header'), ...),
    ConstraintItem(id: cId('body'), ...),
  ],
)
```

标签以紫色文字配深色背景显示，在各种背景下均清晰可见。

---

## 17. 错误处理

布局引擎在运行时检测并报告两类错误：

### 循环依赖

如果控件 A 的位置依赖于 B，而 B 的位置又依赖于 A（直接或间接），拓扑排序会检测到环路并抛出：

```
FlutterError: ConstraintLayout: Circular dependency detected.
Widgets involved in the cycle: id("btnA"), id("btnB")
Ensure no two widgets are mutually constrained to each other.
```

**解决方案：** 移除双向引用中的一个。对于需要对称间距的场景，改用链式布局或 bias。

### 引用了不存在的 ID

如果某控件引用了布局子控件中不存在的 ID：

```
FlutterError: ConstraintLayout: Widget "myWidget" references unknown id "missing".
Available ids: id1, id2, id3
```

**解决方案：** 确保每个被引用的 `ConstraintId` 都对应同一 `ConstraintLayout` 中的一个子控件。

---

## 18. 完整示例

### 18.1 登录表单

包含全宽输入框和右对齐"忘记密码？"链接的经典登录页。

```dart
const _logo       = ConstraintId('logo');
const _emailField = ConstraintId('emailField');
const _passField  = ConstraintId('passField');
const _forgot     = ConstraintId('forgot');
const _loginBtn   = ConstraintId('loginBtn');

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: ConstraintLayout(
        children: [
          // Logo——水平居中，垂直偏移 20%
          ConstraintItem(
            id: _logo,
            topToTop: parent,
            bottomToBottom: parent,
            startToStart: parent,
            endToEnd: parent,
            verticalBias: 0.2,
            child: const Icon(Icons.lock_outline, size: 72, color: Colors.indigo),
          ),

          // 邮箱输入框——全宽，在 logo 下方
          ConstraintItem(
            id: _emailField,
            topToBottom: _logo,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 32,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: const TextField(
              decoration: InputDecoration(
                labelText: '邮箱',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // 密码输入框——全宽，在邮箱框下方
          ConstraintItem(
            id: _passField,
            topToBottom: _emailField,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 16,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: const TextField(
              obscureText: true,
              decoration: InputDecoration(
                labelText: '密码',
                border: OutlineInputBorder(),
              ),
            ),
          ),

          // 忘记密码？——右对齐，在密码框下方
          ConstraintItem(
            id: _forgot,
            topToBottom: _passField,
            endToEnd: parent,
            marginTop: 8,
            marginEnd: 24,
            child: TextButton(
              onPressed: () {},
              child: const Text('忘记密码？'),
            ),
          ),

          // 登录按钮——全宽，在忘记密码？下方
          ConstraintItem(
            id: _loginBtn,
            topToBottom: _forgot,
            startToStart: parent,
            endToEnd: parent,
            marginTop: 8,
            marginStart: 24,
            marginEnd: 24,
            width: ConstraintDimension.matchConstraint,
            child: FilledButton(
              onPressed: () {},
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
              child: const Text('登录'),
            ),
          ),
        ],
      ),
    );
  }
}
```

### 18.2 可滚动个人资料页（辅助线两列布局）

```dart
const _vGuide    = ConstraintId('vGuide');
const _header    = ConstraintId('header');
const _avatar    = ConstraintId('avatar');
const _nameLabel = ConstraintId('name');
const _l1        = ConstraintId('l1');
const _v1        = ConstraintId('v1');
const _saveBtn   = ConstraintId('saveBtn');

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('个人资料')),
      body: SingleChildScrollView(
        child: ConstraintLayout(
          children: [
            // 38% 处的竖向辅助线——左列标签，右列值
            Guideline(
              id: _vGuide,
              orientation: Axis.vertical,
              fraction: 0.38,
            ),

            // 顶部横幅
            ConstraintItem(
              id: _header,
              topToTop: parent,
              startToStart: parent,
              endToEnd: parent,
              width: ConstraintDimension.matchConstraint,
              child: Container(
                height: 160,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),

            // 头像——垂直居中于横幅
            ConstraintItem(
              id: _avatar,
              topToTop: _header,
              bottomToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              child: const CircleAvatar(
                radius: 44,
                child: Icon(Icons.person, size: 48),
              ),
            ),

            // 姓名——在横幅下方居中
            ConstraintItem(
              id: _nameLabel,
              topToBottom: _header,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 56,
              child: const Text('张三',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            ),

            // 邮箱行——标签在辅助线左侧，值在辅助线右侧
            ConstraintItem(
              id: _l1,
              topToBottom: _nameLabel,
              startToStart: parent,
              endToEnd: _vGuide,
              marginTop: 24,
              marginStart: 16,
              child: Text('邮箱',
                  style: TextStyle(color: Colors.grey[600])),
            ),
            ConstraintItem(
              id: _v1,
              topToTop: _l1,
              startToEnd: _vGuide,
              endToEnd: parent,
              marginStart: 8,
              child: const Text('zhang@example.com'),
            ),

            // 保存按钮——锚定在最后一行下方（不能用 parent.bottom）
            ConstraintItem(
              id: _saveBtn,
              topToBottom: _v1,
              startToStart: parent,
              endToEnd: parent,
              marginTop: 32,
              marginBottom: 32,
              marginStart: 24,
              marginEnd: 24,
              width: ConstraintDimension.matchConstraint,
              child: FilledButton(
                onPressed: () {},
                child: const Text('保存'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 18.3 商品卡片（zIndex 叠层）

```dart
const _thumbnail  = ConstraintId('thumbnail');
const _priceBadge = ConstraintId('priceBadge');
const _title      = ConstraintId('title');
const _addBtn     = ConstraintId('addBtn');

ConstraintLayout(
  children: [
    // 16:9 缩略图，全宽
    ConstraintItem(
      id: _thumbnail,
      topToTop: parent,
      startToStart: parent,
      endToEnd: parent,
      width: ConstraintDimension.matchConstraint,
      aspectRatio: 16 / 9,
      child: Image.network('...'),
    ),

    // 价格标签——叠加在缩略图右上角
    ConstraintItem(
      id: _priceBadge,
      topToTop: _thumbnail,
      endToEnd: parent,
      marginTop: 12,
      marginEnd: 12,
      zIndex: 10,   // 绘制在缩略图上方
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Text('¥299', style: TextStyle(color: Colors.white)),
      ),
    ),

    // 商品标题——在缩略图下方
    ConstraintItem(
      id: _title,
      topToBottom: _thumbnail,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 12,
      marginStart: 16,
      marginEnd: 16,
      width: ConstraintDimension.matchConstraint,
      child: const Text('无线降噪耳机',
          style: TextStyle(fontWeight: FontWeight.bold)),
    ),

    // 加入购物车按钮
    ConstraintItem(
      id: _addBtn,
      topToBottom: _title,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 12,
      marginStart: 16,
      marginEnd: 16,
      marginBottom: 16,
      width: ConstraintDimension.matchConstraint,
      child: FilledButton(
        onPressed: () {},
        child: const Text('加入购物车'),
      ),
    ),
  ],
)
```

### 18.4 居中按钮组（packed 链式布局）

```dart
const _cancelBtn = ConstraintId('cancelBtn');
const _submitBtn = ConstraintId('submitBtn');
const _divider   = ConstraintId('divider');

ConstraintLayout(
  children: [
    // ... 上方表单行 ...

    ConstraintItem(
      id: _divider,
      topToBottom: _lastField,
      startToStart: parent,
      endToEnd: parent,
      marginTop: 24,
      width: ConstraintDimension.matchConstraint,
      height: const ConstraintDimension.fixed(1),
      child: const Divider(),
    ),

    // packed 链——取消 + 确认按钮组，两项起始于 startAnchor
    ...chainItems(
      axis: Axis.horizontal,
      style: ChainStyle.packed,
      startAnchor: parent,
      endAnchor: parent,
      topAnchor: _divider,
      itemMargin: 12,
      ids: [_cancelBtn, _submitBtn],
      children: [
        OutlinedButton(
          onPressed: () {},
          style: OutlinedButton.styleFrom(minimumSize: const Size(120, 48)),
          child: const Text('取消'),
        ),
        FilledButton(
          onPressed: () {},
          style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
          child: const Text('确认'),
        ),
      ],
    ),
  ],
)
```

---

## 19. API 速查

### 导出符号一览

| 符号 | 类型 | 说明 |
|---|---|---|
| `ConstraintLayout` | Widget | 容器，所有约束子控件放在此处 |
| `ConstraintItem` | Widget | 子控件包装器，持有约束数据 |
| `ConstraintId` | Class | 类型安全的控件标识符 |
| `cId(String)` | Function | `ConstraintId(name)` 的简写 |
| `parent` | Const | 指向布局自身四条边的保留 ID |
| `ConstraintData` | Class | 完整约束配置数据对象 |
| `GuidelineConfig` | Class | 辅助线内部定位配置 |
| `ConstraintDimension` | Class | 尺寸模式值对象 |
| `ConstraintSizeMode` | Enum | `wrapContent`、`matchParent`、`matchConstraint`、`fixed` |
| `Guideline` | Widget | 不可见的零尺寸锚定控件 |
| `chainItems()` | Function | 生成链式布局的 `List<Widget>` |
| `ChainStyle` | Enum | `spread`、`spreadInside`、`packed` |

### ConstraintLayout 属性

| 属性 | 类型 | 默认值 | 说明 |
|---|---|---|---|
| `children` | `List<Widget>` | `[]` | 必须是 `ConstraintItem` 或 `Guideline` |
| `debugShowIds` | `bool` | `false` | 叠加显示 ID 标签（仅 debug 构建） |

### ConstraintDimension 常量

| 常量 | Android 等价 | 说明 |
|---|---|---|
| `ConstraintDimension.wrapContent` | `wrap_content` | 子控件自行决定尺寸 |
| `ConstraintDimension.matchParent` | `match_parent` | 填充父容器该轴的全部尺寸 |
| `ConstraintDimension.matchConstraint` | `0dp` | 填充两个锚点之间的空间 |
| `ConstraintDimension.fixed(px)` | 显式 dp 值 | 精确的逻辑像素尺寸 |

### 约束命名速记

```
startToStart  → 我的起始边  与 X 的起始边  对齐
startToEnd    → 我的起始边  与 X 的结束边  对齐（我在 X 右侧）
endToEnd      → 我的结束边  与 X 的结束边  对齐
endToStart    → 我的结束边  与 X 的起始边  对齐（我在 X 左侧）

topToTop      → 我的顶部    与 X 的顶部    对齐
topToBottom   → 我的顶部    与 X 的底部    对齐（我在 X 下方）
bottomToBottom→ 我的底部    与 X 的底部    对齐
bottomToTop   → 我的底部    与 X 的顶部    对齐（我在 X 上方）
```

---

*本库基于纯 Flutter 实现，无第三方依赖。*
