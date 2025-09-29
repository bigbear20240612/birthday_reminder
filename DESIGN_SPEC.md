# 生日提醒助手 - 设计规范文档

## 1. 设计策略概览

### 1.1 设计理念
**温暖关怀 · 简约智能**
- 以温暖的情感连接为核心，体现对人际关系的珍视
- 简约现代的界面设计，突出功能的易用性和清晰度
- 智能化的交互体验，减少用户操作负担

### 1.2 视觉风格定位
- **风格：** 简约现代，温暖亲和（参考小红书设计风格）
- **调性：** 专业可靠，温馨贴心
- **特色：** 清晰层次，情感化设计，年轻化表达

### 1.3 设计原则
- **情感化：** 融入生日庆祝元素，营造温馨氛围
- **一致性：** 保持视觉元素的统一性和识别性
- **易用性：** 简化操作流程，降低学习成本
- **响应式：** 适配多种设备尺寸和屏幕方向

## 2. 色彩方案

### 2.1 主色调系统（红绿蓝白四色体系）

#### 浅色模式
```css
/* 主品牌色 - 蓝色系 */
--primary-color: #6366F1;           /* 温和的紫蓝色，专业且温暖 */
--primary-hover: #4F46E5;           /* 主色悬浮态 */
--primary-light: #E0E7FF;           /* 主色浅色背景 */
--primary-dark: #4338CA;            /* 主色深色版本 */

/* 红色系 - 生日庆祝和提醒 */
--red-primary: #EF4444;             /* 主红色，用于重要提醒和生日 */
--red-hover: #DC2626;               /* 红色悬浮态 */
--red-light: #FEE2E2;               /* 红色浅色背景 */
--red-dark: #B91C1C;                /* 红色深色版本 */

/* 绿色系 - 成功和确认 */
--green-primary: #10B981;           /* 主绿色，用于成功状态 */
--green-hover: #059669;             /* 绿色悬浮态 */
--green-light: #D1FAE5;             /* 绿色浅色背景 */
--green-dark: #047857;              /* 绿色深色版本 */

/* 白色系 - 背景和卡片 */
--white-primary: #FFFFFF;           /* 纯白背景 */
--white-secondary: #F9FAFB;         /* 近白背景 */
--white-tertiary: #F3F4F6;          /* 灰白背景 */

/* 辅助色彩 - 橙色系 */
--orange-primary: #F59E0B;          /* 温暖橙色，用于生日提醒 */
--orange-hover: #D97706;            /* 橙色悬浮态 */
--orange-light: #FEF3C7;            /* 橙色浅色背景 */
--orange-dark: #B45309;             /* 橙色深色版本 */

/* 中性色系 */
--gray-50: #F9FAFB;                 /* 极浅灰 */
--gray-100: #F3F4F6;                /* 浅灰 */
--gray-200: #E5E7EB;                /* 中浅灰 */
--gray-300: #D1D5DB;                /* 中灰 */
--gray-400: #9CA3AF;                /* 深中灰 */
--gray-500: #6B7280;                /* 深灰 */
--gray-600: #4B5563;                /* 更深灰 */
--gray-700: #374151;                /* 深灰蓝 */
--gray-800: #1F2937;                /* 近黑灰 */
--gray-900: #111827;                /* 深黑灰 */

/* 背景色系 */
--bg-primary: #FFFFFF;              /* 主背景 */
--bg-secondary: #F9FAFB;            /* 次要背景 */
--bg-tertiary: #F3F4F6;             /* 三级背景 */
--surface-color: #FFFFFF;           /* 表面颜色 */
--overlay-color: rgba(0, 0, 0, 0.5); /* 遮罩颜色 */
```

#### 深色模式
```css
/* 主品牌色（深色模式调整） */
--primary-color: #818CF8;           /* 深色模式下稍微提亮 */
--primary-hover: #6366F1;
--primary-light: #312E81;
--primary-dark: #4F46E5;

/* 红色系（深色模式） */
--red-primary: #F87171;             /* 深色模式红色 */
--red-hover: #EF4444;
--red-light: #7F1D1D;
--red-dark: #DC2626;

/* 绿色系（深色模式） */
--green-primary: #34D399;           /* 深色模式绿色 */
--green-hover: #10B981;
--green-light: #064E3B;
--green-dark: #059669;

/* 白色系（深色模式） */
--white-primary: #1F2937;            /* 深色模式主背景 */
--white-secondary: #111827;          /* 深色模式次要背景 */
--white-tertiary: #374151;           /* 深色模式三级背景 */

/* 背景色系（深色） */
--bg-primary: #111827;              /* 深色主背景 */
--bg-secondary: #1F2937;            /* 深色次要背景 */
--bg-tertiary: #374151;             /* 深色三级背景 */
--surface-color: #1F2937;            /* 深色表面颜色 */
--overlay-color: rgba(0, 0, 0, 0.7); /* 深色遮罩颜色 */

/* 文字色调整 */
--text-primary: #F9FAFB;            /* 主要文字 */
--text-secondary: #D1D5DB;          /* 次要文字 */
--text-tertiary: #9CA3AF;           /* 三级文字 */
--text-disabled: #6B7280;           /* 禁用文字 */
```

### 2.2 语义化色彩系统

#### 生日相关色彩
```css
/* 生日状态 */
--birthday-today: #F59E0B;           /* 今日生日-温暖橙 */
--birthday-today-bg: #FEF3C7;       /* 今日生日背景 */
--birthday-soon: #6366F1;           /* 即将到来-主色 */
--birthday-soon-bg: #E0E7FF;        /* 即将到来背景 */
--birthday-passed: #9CA3AF;         /* 已过生日-中性灰 */
--birthday-passed-bg: #F3F4F6;      /* 已过生日背景 */

/* 生日倒计时 */
--countdown-1day: #EF4444;          /* 1天内-红色 */
--countdown-3days: #F59E0B;         /* 3天内-橙色 */
--countdown-7days: #6366F1;         /* 7天内-蓝色 */
--countdown-30days: #10B981;        /* 30天内-绿色 */
```

#### 关系亲密度色彩
```css
/* 亲密度等级 */
--intimacy-high: #EF4444;           /* 高亲密度-暖红 */
--intimacy-high-bg: #FEE2E2;        /* 高亲密度背景 */
--intimacy-medium: #F59E0B;         /* 中亲密度-橙色 */
--intimacy-medium-bg: #FEF3C7;      /* 中亲密度背景 */
--intimacy-low: #6B7280;            /* 低亲密度-中性 */
--intimacy-low-bg: #F3F4F6;         /* 低亲密度背景 */
```

#### 功能状态色彩
```css
/* 成功状态 */
--success-color: #10B981;           /* 成功绿色 */
--success-bg: #D1FAE5;              /* 成功背景 */
--success-border: #059669;          /* 成功边框 */

/* 警告状态 */
--warning-color: #F59E0B;           /* 警告橙色 */
--warning-bg: #FEF3C7;              /* 警告背景 */
--warning-border: #D97706;          /* 警告边框 */

/* 错误状态 */
--error-color: #EF4444;             /* 错误红色 */
--error-bg: #FEE2E2;                /* 错误背景 */
--error-border: #DC2626;            /* 错误边框 */

/* 信息状态 */
--info-color: #6366F1;              /* 信息蓝色 */
--info-bg: #E0E7FF;                 /* 信息背景 */
--info-border: #4F46E5;             /* 信息边框 */
```

### 2.3 色彩应用规范

#### 主要场景色彩应用
```css
/* 导航栏 */
--nav-bg: var(--white-primary);
--nav-border: var(--gray-200);
--nav-text: var(--gray-700);
--nav-text-hover: var(--primary-color);

/* 卡片 */
--card-bg: var(--white-primary);
--card-border: var(--gray-200);
--card-shadow: rgba(0, 0, 0, 0.1);

/* 按钮 */
--btn-primary-bg: var(--primary-color);
--btn-primary-text: var(--white-primary);
--btn-secondary-bg: var(--white-secondary);
--btn-secondary-text: var(--primary-color);
--btn-secondary-border: var(--primary-color);

/* 输入框 */
--input-bg: var(--white-primary);
--input-border: var(--gray-300);
--input-focus-border: var(--primary-color);
--input-text: var(--gray-800);
--input-placeholder: var(--gray-400);

/* 文字 */
--text-primary: var(--gray-800);
--text-secondary: var(--gray-600);
--text-tertiary: var(--gray-400);
--text-inverse: var(--white-primary);
```

#### 特殊效果色彩
```css
/* 渐变色 */
--gradient-primary: linear-gradient(135deg, #6366F1 0%, #8B5CF6 100%);
--gradient-warm: linear-gradient(135deg, #F59E0B 0%, #EF4444 100%);
--gradient-cool: linear-gradient(135deg, #6366F1 0%, #10B981 100%);
--gradient-birthday: linear-gradient(135deg, #F59E0B 0%, #EF4444 50%, #8B5CF6 100%);

/* 生日主题色 */
--birthday-theme-1: #FF6B6B;        /* 生日红 */
--birthday-theme-2: #4ECDC4;        /* 生日青 */
--birthday-theme-3: #45B7D1;        /* 生日蓝 */
--birthday-theme-4: #F7DC6F;        /* 生日黄 */
--birthday-theme-5: #BB8FCE;        /* 生日紫 */
```

## 3. 字体规范

### 3.1 字体系统
```css
/* 主字体栈 - 中英文兼顾 */
--font-primary: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', 'Helvetica Neue', sans-serif;

/* 中文专用字体栈 */
--font-chinese: 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', 'Source Han Sans SC', 'Noto Sans CJK SC', sans-serif;

/* 英文专用字体栈 */
--font-english: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'Helvetica Neue', sans-serif;

/* 等宽字体栈 */
--font-mono: 'JetBrains Mono', 'Fira Code', 'Consolas', 'Monaco', 'Courier New', monospace;

/* 装饰字体栈 */
--font-display: 'Playfair Display', 'Georgia', 'Times New Roman', serif;
```

### 3.2 字号体系（响应式）
```css
/* 移动端字号体系 */
:root {
  /* 超大标题 */
  --text-7xl: 48px;    /* 7倍大小 - 特殊标题 */
  --text-6xl: 40px;    /* 6倍大小 - 主页面标题 */
  --text-5xl: 36px;    /* 5倍大小 - 大标题 */
  --text-4xl: 30px;    /* 4倍大小 - 二级标题 */
  --text-3xl: 24px;    /* 3倍大小 - 三级标题 */
  --text-2xl: 20px;    /* 2倍大小 - 四级标题 */
  --text-xl: 18px;     /* 1倍大小 - 大号文本 */
  --text-lg: 16px;     /* 大号文本 */
  --text-base: 14px;   /* 基础正文 */
  --text-sm: 12px;     /* 小号正文 */
  --text-xs: 10px;     /* 辅助信息 */
  --text-9xs: 8px;     /* 微小文字 */
}

/* 平板端字号体系 */
@media (min-width: 768px) {
  :root {
    --text-7xl: 56px;
    --text-6xl: 48px;
    --text-5xl: 42px;
    --text-4xl: 36px;
    --text-3xl: 30px;
    --text-2xl: 24px;
    --text-xl: 22px;
    --text-lg: 20px;
    --text-base: 16px;
    --text-sm: 14px;
    --text-xs: 12px;
    --text-9xs: 10px;
  }
}

/* 桌面端字号体系 */
@media (min-width: 1024px) {
  :root {
    --text-7xl: 64px;
    --text-6xl: 56px;
    --text-5xl: 48px;
    --text-4xl: 42px;
    --text-3xl: 36px;
    --text-2xl: 30px;
    --text-xl: 26px;
    --text-lg: 24px;
    --text-base: 18px;
    --text-sm: 16px;
    --text-xs: 14px;
    --text-9xs: 12px;
  }
}
```

### 3.3 行高规范
```css
/* 紧凑行高 */
--leading-tight: 1.25;          /* 标题和短文本 */
--leading-snug: 1.375;          /* 副标题 */
--leading-normal: 1.5;          /* 正文阅读 */
--leading-relaxed: 1.625;       /* 宽松文本 */
--leading-loose: 1.75;          /* 引用和说明 */

/* 响应式行高调整 */
@media (min-width: 768px) {
  :root {
    --leading-tight: 1.2;
    --leading-snug: 1.3;
    --leading-normal: 1.4;
    --leading-relaxed: 1.5;
    --leading-loose: 1.6;
  }
}
```

### 3.4 字重规范
```css
/* 超细字体 */
--font-weight-thin: 100;

/* 细字体 */
--font-weight-extralight: 200;

/* 轻字体 */
--font-weight-light: 300;

/* 常规字体 */
--font-weight-normal: 400;

/* 中等字体 */
--font-weight-medium: 500;

/* 半粗字体 */
--font-weight-semibold: 600;

/* 粗字体 */
--font-weight-bold: 700;

/* 超粗字体 */
--font-weight-extrabold: 800;

/* 黑体字体 */
--font-weight-black: 900;
```

### 3.5 字间距规范
```css
/* 字间距 */
--tracking-tighter: -0.025em;    /* 紧凑字间距 */
--tracking-tight: -0.01em;       /* 较紧字间距 */
--tracking-normal: 0;            /* 正常字间距 */
--tracking-wide: 0.025em;        /* 宽松字间距 */
--tracking-wider: 0.05em;        /* 更宽字间距 */
--tracking-widest: 0.1em;        /* 最宽字间距 */
```

### 3.6 字体应用规范

#### 标题字体应用
```css
/* 主页面标题 */
.heading-page {
  font-family: var(--font-primary);
  font-size: var(--text-4xl);
  font-weight: var(--font-weight-bold);
  line-height: var(--leading-tight);
  letter-spacing: var(--tracking-tight);
  color: var(--text-primary);
}

/* 区块标题 */
.heading-section {
  font-family: var(--font-primary);
  font-size: var(--text-2xl);
  font-weight: var(--font-weight-semibold);
  line-height: var(--leading-snug);
  letter-spacing: var(--tracking-normal);
  color: var(--text-primary);
}

/* 卡片标题 */
.heading-card {
  font-family: var(--font-primary);
  font-size: var(--text-lg);
  font-weight: var(--font-weight-medium);
  line-height: var(--leading-normal);
  letter-spacing: var(--tracking-normal);
  color: var(--text-primary);
}

/* 标签标题 */
.heading-label {
  font-family: var(--font-primary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  line-height: var(--leading-normal);
  letter-spacing: var(--tracking-wide);
  color: var(--text-secondary);
  text-transform: uppercase;
}
```

#### 正文字体应用
```css
/* 主要正文 */
.body-primary {
  font-family: var(--font-primary);
  font-size: var(--text-base);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-normal);
  letter-spacing: var(--tracking-normal);
  color: var(--text-primary);
}

/* 次要正文 */
.body-secondary {
  font-family: var(--font-primary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-relaxed);
  letter-spacing: var(--tracking-normal);
  color: var(--text-secondary);
}

/* 辅助文字 */
.body-tertiary {
  font-family: var(--font-primary);
  font-size: var(--text-xs);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-normal);
  letter-spacing: var(--tracking-normal);
  color: var(--text-tertiary);
}
```

#### 特殊字体应用
```css
/* 生日祝福文字 */
.body-birthday {
  font-family: var(--font-display);
  font-size: var(--text-lg);
  font-weight: var(--font-weight-medium);
  line-height: var(--leading-relaxed);
  letter-spacing: var(--tracking-wide);
  color: var(--birthday-today);
  font-style: italic;
}

/* 代码文字 */
.body-code {
  font-family: var(--font-mono);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-normal);
  letter-spacing: var(--tracking-tight);
  color: var(--text-primary);
  background: var(--gray-100);
  padding: 2px 6px;
  border-radius: 4px;
}
```

### 3.7 排版层次结构

#### 排版金字塔
```css
/* 第一层：页面标题 */
.typography-h1 {
  font-size: var(--text-4xl);
  font-weight: var(--font-weight-bold);
  line-height: var(--leading-tight);
  margin-bottom: var(--space-6);
}

/* 第二层：区块标题 */
.typography-h2 {
  font-size: var(--text-3xl);
  font-weight: var(--font-weight-semibold);
  line-height: var(--leading-snug);
  margin-bottom: var(--space-5);
}

/* 第三层：子区块标题 */
.typography-h3 {
  font-size: var(--text-2xl);
  font-weight: var(--font-weight-semibold);
  line-height: var(--leading-snug);
  margin-bottom: var(--space-4);
}

/* 第四层：小标题 */
.typography-h4 {
  font-size: var(--text-xl);
  font-weight: var(--font-weight-medium);
  line-height: var(--leading-normal);
  margin-bottom: var(--space-3);
}

/* 第五层：段落文字 */
.typography-paragraph {
  font-size: var(--text-base);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-normal);
  margin-bottom: var(--space-4);
}

/* 第六层：辅助文字 */
.typography-small {
  font-size: var(--text-sm);
  font-weight: var(--font-weight-normal);
  line-height: var(--leading-relaxed);
  margin-bottom: var(--space-2);
}
```

#### 文字颜色层次
```css
/* 主要文字 */
.text-primary {
  color: var(--text-primary);
}

/* 次要文字 */
.text-secondary {
  color: var(--text-secondary);
}

/* 三级文字 */
.text-tertiary {
  color: var(--text-tertiary);
}

/* 反白文字 */
.text-inverse {
  color: var(--text-inverse);
}

/* 禁用文字 */
.text-disabled {
  color: var(--text-disabled);
}

/* 链接文字 */
.text-link {
  color: var(--primary-color);
  text-decoration: underline;
  text-underline-offset: 2px;
}

.text-link:hover {
  color: var(--primary-hover);
  text-decoration-thickness: 2px;
}
```

## 4. 间距系统

### 4.1 基础间距网格（8px系统）
```css
/* 8px基础网格系统 */
--space-px: 1px;          /* 1px - 极细边框 */
--space-0-5: 2px;        /* 0.25个单位 */
--space-1: 4px;          /* 0.5个单位 */
--space-2: 8px;          /* 1个单位 */
--space-3: 12px;         /* 1.5个单位 */
--space-4: 16px;         /* 2个单位 */
--space-5: 20px;         /* 2.5个单位 */
--space-6: 24px;         /* 3个单位 */
--space-7: 28px;         /* 3.5个单位 */
--space-8: 32px;         /* 4个单位 */
--space-9: 36px;         /* 4.5个单位 */
--space-10: 40px;        /* 5个单位 */
--space-11: 44px;        /* 5.5个单位 */
--space-12: 48px;        /* 6个单位 */
--space-14: 56px;        /* 7个单位 */
--space-16: 64px;        /* 8个单位 */
--space-20: 80px;        /* 10个单位 */
--space-24: 96px;        /* 12个单位 */
--space-28: 112px;       /* 14个单位 */
--space-32: 128px;       /* 16个单位 */
--space-40: 160px;       /* 20个单位 */
--space-48: 192px;       /* 24个单位 */
--space-56: 224px;       /* 28个单位 */
--space-64: 256px;       /* 32个单位 */
```

### 4.2 响应式间距调整
```css
/* 移动端间距基准 */
:root {
  --page-padding: var(--space-4);      /* 页面边距 */
  --card-padding: var(--space-6);      /* 卡片内边距 */
  --element-gap: var(--space-4);       /* 元素间距 */
  --section-gap: var(--space-8);       /* 区块间距 */
  --button-padding: var(--space-3) var(--space-6); /* 按钮内边距 */
}

/* 平板端间距调整 */
@media (min-width: 768px) {
  :root {
    --page-padding: var(--space-6);
    --card-padding: var(--space-8);
    --element-gap: var(--space-6);
    --section-gap: var(--space-10);
    --button-padding: var(--space-4) var(--space-8);
  }
}

/* 桌面端间距调整 */
@media (min-width: 1024px) {
  :root {
    --page-padding: var(--space-8);
    --card-padding: var(--space-10);
    --element-gap: var(--space-8);
    --section-gap: var(--space-12);
    --button-padding: var(--space-5) var(--space-10);
  }
}
```

### 4.3 组件间距规范

#### 页面布局间距
```css
/* 页面容器 */
.page-container {
  padding: var(--page-padding);
  max-width: 100%;
  margin: 0 auto;
}

/* 内容区块 */
.content-section {
  margin-bottom: var(--section-gap);
}

/* 卡片容器 */
.card-container {
  padding: var(--card-padding);
  background: var(--surface-color);
  border-radius: var(--radius-md);
  box-shadow: var(--shadow-base);
}
```

#### 元素间距规范
```css
/* 内边距 */
.padding-xs { padding: var(--space-2); }
.padding-sm { padding: var(--space-4); }
.padding-md { padding: var(--space-6); }
.padding-lg { padding: var(--space-8); }
.padding-xl { padding: var(--space-10); }

/* 外边距 */
.margin-xs { margin: var(--space-2); }
.margin-sm { margin: var(--space-4); }
.margin-md { margin: var(--space-6); }
.margin-lg { margin: var(--space-8); }
.margin-xl { margin: var(--space-10); }

/* 间距控制 */
.gap-xs { gap: var(--space-2); }
.gap-sm { gap: var(--space-4); }
.gap-md { gap: var(--space-6); }
.gap-lg { gap: var(--space-8); }
.gap-xl { gap: var(--space-10); }
```

#### 按钮间距规范
```css
/* 按钮尺寸 */
.btn-sm {
  padding: var(--space-2) var(--space-4);
  font-size: var(--text-sm);
  border-radius: var(--radius-sm);
}

.btn-md {
  padding: var(--space-3) var(--space-6);
  font-size: var(--text-base);
  border-radius: var(--radius-base);
}

.btn-lg {
  padding: var(--space-4) var(--space-8);
  font-size: var(--text-lg);
  border-radius: var(--radius-md);
}

.btn-xl {
  padding: var(--space-5) var(--space-10);
  font-size: var(--text-xl);
  border-radius: var(--radius-lg);
}
```

### 4.4 间距应用场景

#### 垂直间距规范
```css
/* 标题间距 */
h1 { margin-bottom: var(--space-6); }
h2 { margin-bottom: var(--space-5); }
h3 { margin-bottom: var(--space-4); }
h4 { margin-bottom: var(--space-3); }
h5 { margin-bottom: var(--space-2); }

/* 段落间距 */
p { margin-bottom: var(--space-4); }
p:last-child { margin-bottom: 0; }

/* 列表间距 */
ul, ol { margin-bottom: var(--space-4); }
li { margin-bottom: var(--space-2); }
li:last-child { margin-bottom: 0; }
```

#### 水平间距规范
```css
/* Flexbox布局间距 */
.flex-row {
  display: flex;
  gap: var(--space-4);
  align-items: center;
}

.flex-column {
  display: flex;
  flex-direction: column;
  gap: var(--space-4);
}

/* Grid布局间距 */
.grid-2-cols {
  display: grid;
  grid-template-columns: repeat(2, 1fr);
  gap: var(--space-4);
}

.grid-3-cols {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: var(--space-4);
}
```

### 4.5 特殊间距场景

#### 表单间距
```css
/* 表单元素 */
.form-group {
  margin-bottom: var(--space-6);
}

.form-label {
  margin-bottom: var(--space-2);
  display: block;
}

.form-input {
  margin-bottom: var(--space-1);
}

.form-hint {
  margin-top: var(--space-1);
  font-size: var(--text-sm);
  color: var(--text-tertiary);
}
```

#### 卡片间距
```css
/* 卡片内部 */
.card-header {
  margin-bottom: var(--space-4);
  padding-bottom: var(--space-4);
  border-bottom: 1px solid var(--gray-200);
}

.card-body {
  margin-bottom: var(--space-4);
}

.card-footer {
  margin-top: var(--space-4);
  padding-top: var(--space-4);
  border-top: 1px solid var(--gray-200);
}
```

#### 列表间距
```css
/* 列表项 */
.list-item {
  padding: var(--space-4) 0;
  border-bottom: 1px solid var(--gray-200);
}

.list-item:last-child {
  border-bottom: none;
}

.list-item-compact {
  padding: var(--space-3) 0;
}

.list-item-spacious {
  padding: var(--space-6) 0;
}
```

## 5. 圆角与阴影

### 5.1 圆角系统
```css
--radius-sm: 6px;     /* 小元素 */
--radius-base: 8px;   /* 基础圆角 */
--radius-md: 12px;    /* 卡片圆角 */
--radius-lg: 16px;    /* 大卡片 */
--radius-xl: 20px;    /* 特殊容器 */
--radius-full: 9999px; /* 圆形元素 */
```

### 5.2 阴影系统
```css
/* 浅色模式阴影 */
--shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
--shadow-base: 0 1px 3px 0 rgba(0, 0, 0, 0.1), 0 1px 2px 0 rgba(0, 0, 0, 0.06);
--shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
--shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);

/* 深色模式阴影 */
--shadow-dark: 0 4px 6px -1px rgba(0, 0, 0, 0.3), 0 2px 4px -1px rgba(0, 0, 0, 0.2);
```

## 6. 组件设计规范

### 6.1 按钮组件系统

#### 基础按钮样式
```css
/* 按钮基础样式 */
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  border: 1px solid transparent;
  border-radius: var(--radius-base);
  font-weight: var(--font-weight-medium);
  text-decoration: none;
  cursor: pointer;
  transition: all 0.2s ease;
  user-select: none;
  white-space: nowrap;
  position: relative;
  overflow: hidden;
}

/* 主要按钮 */
.btn-primary {
  background: var(--primary-color);
  color: var(--white-primary);
  border-color: var(--primary-color);
}

.btn-primary:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
  transform: translateY(-1px);
  box-shadow: var(--shadow-md);
}

.btn-primary:active {
  transform: translateY(0);
  box-shadow: var(--shadow-base);
}

/* 次要按钮 */
.btn-secondary {
  background: var(--white-primary);
  color: var(--primary-color);
  border-color: var(--primary-color);
}

.btn-secondary:hover {
  background: var(--primary-light);
  color: var(--primary-hover);
  border-color: var(--primary-hover);
}

/* 文本按钮 */
.btn-text {
  background: transparent;
  color: var(--primary-color);
  border: none;
  padding: var(--space-2) var(--space-4);
}

.btn-text:hover {
  background: var(--primary-light);
  color: var(--primary-hover);
}

/* 成功按钮 */
.btn-success {
  background: var(--green-primary);
  color: var(--white-primary);
  border-color: var(--green-primary);
}

.btn-success:hover {
  background: var(--green-hover);
  border-color: var(--green-hover);
}

/* 警告按钮 */
.btn-warning {
  background: var(--warning-color);
  color: var(--white-primary);
  border-color: var(--warning-color);
}

.btn-warning:hover {
  background: var(--orange-hover);
  border-color: var(--orange-hover);
}

/* 错误按钮 */
.btn-error {
  background: var(--error-color);
  color: var(--white-primary);
  border-color: var(--error-color);
}

.btn-error:hover {
  background: var(--red-hover);
  border-color: var(--red-hover);
}
```

#### 按钮尺寸变体
```css
/* 超小按钮 */
.btn-xs {
  padding: var(--space-1) var(--space-3);
  font-size: var(--text-xs);
  border-radius: var(--radius-sm);
}

/* 小按钮 */
.btn-sm {
  padding: var(--space-2) var(--space-4);
  font-size: var(--text-sm);
  border-radius: var(--radius-sm);
}

/* 中等按钮 */
.btn-md {
  padding: var(--space-3) var(--space-6);
  font-size: var(--text-base);
  border-radius: var(--radius-base);
}

/* 大按钮 */
.btn-lg {
  padding: var(--space-4) var(--space-8);
  font-size: var(--text-lg);
  border-radius: var(--radius-md);
}

/* 超大按钮 */
.btn-xl {
  padding: var(--space-5) var(--space-10);
  font-size: var(--text-xl);
  border-radius: var(--radius-lg);
}
```

#### 按钮状态变体
```css
/* 禁用状态 */
.btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  pointer-events: none;
}

/* 加载状态 */
.btn-loading {
  color: transparent;
}

.btn-loading::after {
  content: '';
  position: absolute;
  width: 16px;
  height: 16px;
  top: 50%;
  left: 50%;
  margin-left: -8px;
  margin-top: -8px;
  border: 2px solid var(--white-primary);
  border-radius: 50%;
  border-top-color: transparent;
  animation: spinner 0.8s linear infinite;
}

/* 块级按钮 */
.btn-block {
  display: flex;
  width: 100%;
}

/* 圆形按钮 */
.btn-circle {
  border-radius: var(--radius-full);
  width: 40px;
  height: 40px;
  padding: 0;
}

.btn-circle-sm {
  width: 32px;
  height: 32px;
}

.btn-circle-lg {
  width: 48px;
  height: 48px;
}
```

#### 按钮图标组合
```css
/* 带图标的按钮 */
.btn-icon {
  display: inline-flex;
  align-items: center;
  gap: var(--space-2);
}

.btn-icon-left {
  flex-direction: row;
}

.btn-icon-right {
  flex-direction: row-reverse;
}

/* 仅图标按钮 */
.btn-icon-only {
  width: 40px;
  height: 40px;
  padding: 0;
  justify-content: center;
}
```

### 6.2 卡片组件系统

#### 基础卡片样式
```css
/* 卡片基础样式 */
.card {
  background: var(--surface-color);
  border-radius: var(--radius-md);
  box-shadow: var(--shadow-base);
  border: 1px solid var(--gray-200);
  overflow: hidden;
  transition: all 0.3s ease;
}

/* 卡片悬浮效果 */
.card-hover {
  cursor: pointer;
}

.card-hover:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-lg);
  border-color: var(--primary-color);
}

/* 卡片内边距变体 */
.card-padding-sm { padding: var(--space-4); }
.card-padding-md { padding: var(--space-6); }
.card-padding-lg { padding: var(--space-8); }
.card-padding-xl { padding: var(--space-10); }
```

#### 卡片结构组件
```css
/* 卡片头部 */
.card-header {
  padding: var(--space-6);
  border-bottom: 1px solid var(--gray-200);
  background: var(--white-primary);
}

.card-header-title {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin: 0;
}

.card-header-subtitle {
  font-size: var(--text-sm);
  color: var(--text-secondary);
  margin-top: var(--space-1);
}

/* 卡片主体 */
.card-body {
  padding: var(--space-6);
}

.card-body-title {
  font-size: var(--text-base);
  font-weight: var(--font-weight-medium);
  color: var(--text-primary);
  margin-bottom: var(--space-4);
}

.card-body-content {
  color: var(--text-secondary);
  line-height: var(--leading-normal);
}

/* 卡片底部 */
.card-footer {
  padding: var(--space-6);
  border-top: 1px solid var(--gray-200);
  background: var(--white-secondary);
  display: flex;
  justify-content: space-between;
  align-items: center;
}
```

#### 特殊卡片变体
```css
/* 生日卡片 */
.card-birthday {
  background: linear-gradient(135deg, var(--birthday-theme-1), var(--birthday-theme-3));
  color: var(--white-primary);
  border: none;
}

.card-birthday .card-header,
.card-birthday .card-footer {
  background: transparent;
  border-color: rgba(255, 255, 255, 0.2);
}

/* 提醒卡片 */
.card-reminder {
  border-left: 4px solid var(--warning-color);
  background: var(--warning-bg);
}

.card-reminder-today {
  border-left-color: var(--birthday-today);
  background: var(--birthday-today-bg);
}

/* 状态卡片 */
.card-success {
  border-left: 4px solid var(--success-color);
  background: var(--success-bg);
}

.card-error {
  border-left: 4px solid var(--error-color);
  background: var(--error-bg);
}

.card-info {
  border-left: 4px solid var(--info-color);
  background: var(--info-bg);
}
```

#### 卡片布局变体
```css
/* 水平卡片 */
.card-horizontal {
  display: flex;
  align-items: stretch;
}

.card-horizontal .card-image {
  flex: 0 0 200px;
  background-size: cover;
  background-position: center;
}

.card-horizontal .card-content {
  flex: 1;
  padding: var(--space-6);
}

/* 网格卡片 */
.card-grid {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
  gap: var(--space-6);
}

/* 列表卡片 */
.card-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-4);
}
```

### 6.3 输入框组件系统

#### 基础输入框样式
```css
/* 输入框基础样式 */
.input {
  width: 100%;
  padding: var(--space-3) var(--space-4);
  border: 1px solid var(--gray-300);
  border-radius: var(--radius-base);
  font-size: var(--text-base);
  font-weight: var(--font-weight-normal);
  color: var(--text-primary);
  background: var(--white-primary);
  transition: all 0.2s ease;
  outline: none;
}

.input:focus {
  border-color: var(--primary-color);
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
}

.input:hover {
  border-color: var(--gray-400);
}

/* 输入框标签 */
.input-label {
  display: block;
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  color: var(--text-secondary);
  margin-bottom: var(--space-2);
}

/* 输入框提示 */
.input-hint {
  font-size: var(--text-xs);
  color: var(--text-tertiary);
  margin-top: var(--space-1);
}

/* 输入框错误 */
.input-error {
  border-color: var(--error-color);
}

.input-error:focus {
  box-shadow: 0 0 0 3px rgba(239, 68, 68, 0.1);
}

.input-error-message {
  font-size: var(--text-xs);
  color: var(--error-color);
  margin-top: var(--space-1);
}
```

#### 输入框尺寸变体
```css
/* 小输入框 */
.input-sm {
  padding: var(--space-2) var(--space-3);
  font-size: var(--text-sm);
  border-radius: var(--radius-sm);
}

/* 大输入框 */
.input-lg {
  padding: var(--space-4) var(--space-6);
  font-size: var(--text-lg);
  border-radius: var(--radius-md);
}
```

#### 特殊输入框类型
```css
/* 文本域 */
.textarea {
  min-height: 100px;
  resize: vertical;
  font-family: var(--font-primary);
}

/* 选择框 */
.select {
  appearance: none;
  background-image: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='12' height='12' viewBox='0 0 12 12'%3E%3Cpath fill='%236B7280' d='M10.293 3.293L6 7.586 1.707 3.293A1 1 0 00.293 4.707l5 5a1 1 0 001.414 0l5-5a1 1 0 10-1.414-1.414z'/%3E%3C/svg%3E");
  background-repeat: no-repeat;
  background-position: right var(--space-4) center;
  padding-right: var(--space-10);
}

/* 复选框 */
.checkbox {
  width: 20px;
  height: 20px;
  border: 2px solid var(--gray-300);
  border-radius: var(--radius-sm);
  position: relative;
  cursor: pointer;
  transition: all 0.2s ease;
}

.checkbox:checked {
  background: var(--primary-color);
  border-color: var(--primary-color);
}

.checkbox:checked::after {
  content: '✓';
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  color: var(--white-primary);
  font-size: 14px;
}

/* 单选框 */
.radio {
  width: 20px;
  height: 20px;
  border: 2px solid var(--gray-300);
  border-radius: 50%;
  position: relative;
  cursor: pointer;
  transition: all 0.2s ease;
}

.radio:checked {
  border-color: var(--primary-color);
}

.radio:checked::after {
  content: '';
  position: absolute;
  top: 50%;
  left: 50%;
  transform: translate(-50%, -50%);
  width: 10px;
  height: 10px;
  background: var(--primary-color);
  border-radius: 50%;
}
```

#### 输入框组合
```css
/* 输入框组 */
.input-group {
  display: flex;
  align-items: stretch;
  border: 1px solid var(--gray-300);
  border-radius: var(--radius-base);
  overflow: hidden;
}

.input-group .input {
  border: none;
  border-radius: 0;
}

.input-group-addon {
  display: flex;
  align-items: center;
  padding: var(--space-3) var(--space-4);
  background: var(--gray-100);
  color: var(--text-secondary);
  font-size: var(--text-sm);
  white-space: nowrap;
}

.input-group-btn {
  display: flex;
  align-items: center;
  padding: var(--space-2) var(--space-4);
  background: var(--gray-100);
  border: none;
  cursor: pointer;
  transition: background 0.2s ease;
}

.input-group-btn:hover {
  background: var(--gray-200);
}
```

### 6.4 徽章组件系统

#### 基础徽章样式
```css
/* 徽章基础样式 */
.badge {
  display: inline-flex;
  align-items: center;
  padding: var(--space-1) var(--space-3);
  border-radius: var(--radius-full);
  font-size: var(--text-xs);
  font-weight: var(--font-weight-medium);
  line-height: 1;
  white-space: nowrap;
}

/* 主要徽章 */
.badge-primary {
  background: var(--primary-light);
  color: var(--primary-color);
}

/* 次要徽章 */
.badge-secondary {
  background: var(--gray-200);
  color: var(--gray-700);
}

/* 成功徽章 */
.badge-success {
  background: var(--green-light);
  color: var(--green-primary);
}

/* 警告徽章 */
.badge-warning {
  background: var(--warning-bg);
  color: var(--warning-color);
}

/* 错误徽章 */
.badge-error {
  background: var(--error-bg);
  color: var(--error-color);
}

/* 信息徽章 */
.badge-info {
  background: var(--info-bg);
  color: var(--info-color);
}
```

#### 徽章尺寸变体
```css
/* 小徽章 */
.badge-sm {
  padding: 2px 8px;
  font-size: 10px;
}

/* 大徽章 */
.badge-lg {
  padding: 6px 16px;
  font-size: 14px;
}
```

#### 特殊徽章
```css
/* 数字徽章 */
.badge-number {
  min-width: 20px;
  height: 20px;
  padding: 0 6px;
  border-radius: var(--radius-full);
  display: inline-flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: var(--font-weight-bold);
}

/* 状态徽章 */
.badge-status {
  position: relative;
  padding-left: 16px;
}

.badge-status::before {
  content: '';
  position: absolute;
  left: 6px;
  top: 50%;
  transform: translateY(-50%);
  width: 6px;
  height: 6px;
  border-radius: 50%;
}

.badge-status-online::before {
  background: var(--success-color);
}

.badge-status-offline::before {
  background: var(--gray-400);
}

.badge-status-busy::before {
  background: var(--error-color);
}
```

### 6.5 头像组件系统

#### 基础头像样式
```css
/* 头像基础样式 */
.avatar {
  width: 40px;
  height: 40px;
  border-radius: var(--radius-full);
  overflow: hidden;
  display: inline-flex;
  align-items: center;
  justify-content: center;
  background: var(--gray-200);
  color: var(--text-secondary);
  font-weight: var(--font-weight-medium);
  font-size: var(--text-base);
  user-select: none;
  position: relative;
}

/* 头像图片 */
.avatar img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

/* 头像尺寸变体 */
.avatar-xs {
  width: 24px;
  height: 24px;
  font-size: 10px;
}

.avatar-sm {
  width: 32px;
  height: 32px;
  font-size: 12px;
}

.avatar-md {
  width: 40px;
  height: 40px;
  font-size: 14px;
}

.avatar-lg {
  width: 48px;
  height: 48px;
  font-size: 16px;
}

.avatar-xl {
  width: 64px;
  height: 64px;
  font-size: 20px;
}

.avatar-2xl {
  width: 80px;
  height: 80px;
  font-size: 24px;
}
```

#### 特殊头像变体
```css
/* 方形头像 */
.avatar-square {
  border-radius: var(--radius-base);
}

/* 带边框头像 */
.avatar-bordered {
  border: 2px solid var(--white-primary);
  box-shadow: var(--shadow-base);
}

/* 生日头像 */
.avatar-birthday {
  background: linear-gradient(135deg, var(--birthday-theme-1), var(--birthday-theme-3));
  color: var(--white-primary);
}

/* 状态指示器 */
.avatar-status {
  position: relative;
}

.avatar-status::after {
  content: '';
  position: absolute;
  bottom: 0;
  right: 0;
  width: 12px;
  height: 12px;
  border-radius: 50%;
  border: 2px solid var(--white-primary);
}

.avatar-status-online::after {
  background: var(--success-color);
}

.avatar-status-busy::after {
  background: var(--error-color);
}

.avatar-status-away::after {
  background: var(--warning-color);
}
```

#### 头像组
```css
/* 头像组 */
.avatar-group {
  display: flex;
  align-items: center;
}

.avatar-group .avatar {
  border: 2px solid var(--white-primary);
  margin-left: -8px;
}

.avatar-group .avatar:first-child {
  margin-left: 0;
}

/* 头像堆叠 */
.avatar-stack {
  display: flex;
  align-items: center;
}

.avatar-stack .avatar {
  border: 2px solid var(--white-primary);
  margin-left: -12px;
}

.avatar-stack .avatar:first-child {
  margin-left: 0;
}

/* 更多头像指示器 */
.avatar-more {
  width: 40px;
  height: 40px;
  border-radius: var(--radius-full);
  background: var(--gray-200);
  border: 2px solid var(--white-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 12px;
  font-weight: var(--font-weight-medium);
  color: var(--text-secondary);
  margin-left: -12px;
}
```

## 7. 页面布局设计

### 7.1 整体布局结构

#### 基础页面布局
```css
/* 页面基础容器 */
.page {
  min-height: 100vh;
  background: var(--bg-primary);
  display: flex;
  flex-direction: column;
}

/* 头部导航 */
.header {
  background: var(--white-primary);
  border-bottom: 1px solid var(--gray-200);
  padding: var(--space-4) var(--page-padding);
  position: sticky;
  top: 0;
  z-index: 100;
  backdrop-filter: blur(10px);
  background: rgba(255, 255, 255, 0.95);
}

/* 主内容区域 */
.main {
  flex: 1;
  padding: var(--page-padding);
  max-width: 100%;
  margin: 0 auto;
}

/* 底部导航 */
.footer {
  background: var(--white-primary);
  border-top: 1px solid var(--gray-200);
  padding: var(--space-4) var(--page-padding);
}
```

#### 响应式容器
```css
/* 容器系统 */
.container {
  width: 100%;
  margin: 0 auto;
  padding: 0 var(--page-padding);
}

.container-sm {
  max-width: 640px;
}

.container-md {
  max-width: 768px;
}

.container-lg {
  max-width: 1024px;
}

.container-xl {
  max-width: 1280px;
}

.container-2xl {
  max-width: 1536px;
}
```

### 7.2 首页布局设计

#### 首页整体结构
```css
/* 首页容器 */
.home-page {
  display: flex;
  flex-direction: column;
  gap: var(--space-8);
}

/* 欢迎区域 */
.welcome-section {
  text-align: center;
  padding: var(--space-8) 0;
}

.welcome-title {
  font-size: var(--text-3xl);
  font-weight: var(--font-weight-bold);
  color: var(--text-primary);
  margin-bottom: var(--space-2);
}

.welcome-subtitle {
  font-size: var(--text-lg);
  color: var(--text-secondary);
  margin-bottom: var(--space-6);
}
```

#### 今日生日区域
```css
/* 今日生日容器 */
.today-birthdays {
  background: linear-gradient(135deg, var(--birthday-theme-1), var(--birthday-theme-3));
  border-radius: var(--radius-lg);
  padding: var(--space-8);
  color: var(--white-primary);
  position: relative;
  overflow: hidden;
}

.today-birthdays::before {
  content: '🎂';
  position: absolute;
  top: 20px;
  right: 20px;
  font-size: 60px;
  opacity: 0.3;
}

.today-birthdays-title {
  font-size: var(--text-xl);
  font-weight: var(--font-weight-semibold);
  margin-bottom: var(--space-6);
  display: flex;
  align-items: center;
  gap: var(--space-2);
}

.today-birthdays-count {
  background: rgba(255, 255, 255, 0.2);
  padding: var(--space-1) var(--space-3);
  border-radius: var(--radius-full);
  font-size: var(--text-sm);
}

/* 生日卡片网格 */
.birthday-grid {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
  gap: var(--space-4);
}

.birthday-card {
  background: rgba(255, 255, 255, 0.1);
  border-radius: var(--radius-md);
  padding: var(--space-6);
  backdrop-filter: blur(10px);
  border: 1px solid rgba(255, 255, 255, 0.2);
  transition: all 0.3s ease;
}

.birthday-card:hover {
  background: rgba(255, 255, 255, 0.2);
  transform: translateY(-2px);
}
```

#### 即将到来的生日
```css
/* 即将到来容器 */
.upcoming-birthdays {
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  padding: var(--space-8);
  box-shadow: var(--shadow-base);
}

.upcoming-birthdays-title {
  font-size: var(--text-xl);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin-bottom: var(--space-6);
  display: flex;
  align-items: center;
  justify-content: space-between;
}

/* 倒计时列表 */
.countdown-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-4);
}

.countdown-item {
  display: flex;
  align-items: center;
  gap: var(--space-4);
  padding: var(--space-4);
  border-radius: var(--radius-md);
  transition: all 0.2s ease;
}

.countdown-item:hover {
  background: var(--gray-100);
}

.countdown-avatar {
  flex-shrink: 0;
}

.countdown-info {
  flex: 1;
}

.countdown-name {
  font-weight: var(--font-weight-medium);
  color: var(--text-primary);
  margin-bottom: var(--space-1);
}

.countdown-details {
  font-size: var(--text-sm);
  color: var(--text-secondary);
}

.countdown-days {
  text-align: right;
  flex-shrink: 0;
}

.countdown-number {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-bold);
  color: var(--primary-color);
}

.countdown-label {
  font-size: var(--text-xs);
  color: var(--text-tertiary);
}
```

#### 快捷操作区域
```css
/* 快捷操作容器 */
.quick-actions {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
  gap: var(--space-4);
  padding: var(--space-6);
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-base);
}

.quick-action-btn {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: var(--space-2);
  padding: var(--space-4);
  border-radius: var(--radius-md);
  text-decoration: none;
  color: var(--text-primary);
  transition: all 0.2s ease;
  border: 1px solid transparent;
}

.quick-action-btn:hover {
  background: var(--gray-100);
  border-color: var(--gray-200);
  transform: translateY(-1px);
}

.quick-action-icon {
  width: 48px;
  height: 48px;
  background: var(--primary-light);
  border-radius: var(--radius-full);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 24px;
  color: var(--primary-color);
}

.quick-action-text {
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  text-align: center;
}
```

### 7.3 日历页面布局

#### 日历容器
```css
/* 日历页面 */
.calendar-page {
  display: flex;
  flex-direction: column;
  gap: var(--space-6);
}

/* 日历头部 */
.calendar-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--space-4);
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-base);
}

.calendar-month-selector {
  display: flex;
  align-items: center;
  gap: var(--space-4);
}

.calendar-month {
  font-size: var(--text-xl);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
}

.calendar-nav-btn {
  width: 40px;
  height: 40px;
  border-radius: var(--radius-full);
  border: 1px solid var(--gray-300);
  background: var(--white-primary);
  display: flex;
  align-items: center;
  justify-content: center;
  cursor: pointer;
  transition: all 0.2s ease;
}

.calendar-nav-btn:hover {
  background: var(--gray-100);
  border-color: var(--gray-400);
}

/* 日历网格 */
.calendar-grid {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 1px;
  background: var(--gray-200);
  border-radius: var(--radius-lg);
  overflow: hidden;
  box-shadow: var(--shadow-base);
}

/* 星期标题 */
.calendar-weekdays {
  display: grid;
  grid-template-columns: repeat(7, 1fr);
  gap: 1px;
  background: var(--gray-200);
  border-radius: var(--radius-lg);
  overflow: hidden;
  margin-bottom: var(--space-2);
}

.calendar-weekday {
  background: var(--white-primary);
  padding: var(--space-3);
  text-align: center;
  font-weight: var(--font-weight-medium);
  color: var(--text-secondary);
  font-size: var(--text-sm);
}

/* 日期单元格 */
.calendar-day {
  background: var(--white-primary);
  min-height: 80px;
  padding: var(--space-2);
  position: relative;
  cursor: pointer;
  transition: all 0.2s ease;
}

.calendar-day:hover {
  background: var(--gray-100);
}

.calendar-day-number {
  font-weight: var(--font-weight-medium);
  color: var(--text-primary);
  margin-bottom: var(--space-1);
}

.calendar-day-today {
  background: var(--primary-light);
}

.calendar-day-today .calendar-day-number {
  color: var(--primary-color);
  font-weight: var(--font-weight-bold);
}

/* 生日标记 */
.calendar-day-birthday {
  position: relative;
}

.calendar-day-birthday::after {
  content: '';
  position: absolute;
  bottom: 4px;
  left: 50%;
  transform: translateX(-50%);
  width: 6px;
  height: 6px;
  background: var(--birthday-today);
  border-radius: 50%;
}

/* 生日弹窗 */
.birthday-popup {
  position: absolute;
  bottom: 100%;
  left: 50%;
  transform: translateX(-50%);
  background: var(--white-primary);
  border: 1px solid var(--gray-200);
  border-radius: var(--radius-md);
  padding: var(--space-3);
  box-shadow: var(--shadow-lg);
  z-index: 1000;
  min-width: 200px;
}

.birthday-popup-name {
  font-weight: var(--font-weight-medium);
  color: var(--text-primary);
  margin-bottom: var(--space-1);
}

.birthday-popup-age {
  font-size: var(--text-sm);
  color: var(--text-secondary);
}
```

### 7.4 联系人管理页面布局

#### 联系人页面容器
```css
/* 联系人页面 */
.contacts-page {
  display: flex;
  flex-direction: column;
  gap: var(--space-6);
}

/* 搜索和筛选区域 */
.contacts-toolbar {
  display: flex;
  flex-direction: column;
  gap: var(--space-4);
  padding: var(--space-6);
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  box-shadow: var(--shadow-base);
}

/* 搜索框 */
.contacts-search {
  position: relative;
}

.contacts-search-input {
  width: 100%;
  padding: var(--space-3) var(--space-4) var(--space-3) var(--space-12);
  border: 1px solid var(--gray-300);
  border-radius: var(--radius-md);
  font-size: var(--text-base);
  transition: all 0.2s ease;
}

.contacts-search-input:focus {
  outline: none;
  border-color: var(--primary-color);
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
}

.contacts-search-icon {
  position: absolute;
  left: var(--space-4);
  top: 50%;
  transform: translateY(-50%);
  color: var(--text-tertiary);
}

/* 分组筛选 */
.contacts-filters {
  display: flex;
  gap: var(--space-2);
  flex-wrap: wrap;
}

.filter-chip {
  padding: var(--space-2) var(--space-4);
  border-radius: var(--radius-full);
  border: 1px solid var(--gray-300);
  background: var(--white-primary);
  color: var(--text-secondary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.filter-chip:hover {
  border-color: var(--primary-color);
  color: var(--primary-color);
}

.filter-chip.active {
  background: var(--primary-color);
  border-color: var(--primary-color);
  color: var(--white-primary);
}
```

#### 联系人列表
```css
/* 联系人列表 */
.contacts-list {
  display: flex;
  flex-direction: column;
  gap: var(--space-4);
}

/* 联系人卡片 */
.contact-card {
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  padding: var(--space-6);
  box-shadow: var(--shadow-base);
  border: 1px solid var(--gray-200);
  transition: all 0.2s ease;
  position: relative;
}

.contact-card:hover {
  transform: translateY(-1px);
  box-shadow: var(--shadow-md);
  border-color: var(--primary-color);
}

/* 联系人基本信息 */
.contact-header {
  display: flex;
  align-items: center;
  gap: var(--space-4);
  margin-bottom: var(--space-4);
}

.contact-info {
  flex: 1;
}

.contact-name {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin-bottom: var(--space-1);
}

.contact-relation {
  font-size: var(--text-sm);
  color: var(--text-secondary);
  display: flex;
  align-items: center;
  gap: var(--space-2);
}

/* 联系人详细信息 */
.contact-details {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
  gap: var(--space-4);
  margin-bottom: var(--space-4);
}

.contact-detail {
  display: flex;
  align-items: center;
  gap: var(--space-2);
  font-size: var(--text-sm);
  color: var(--text-secondary);
}

.contact-detail-icon {
  width: 16px;
  height: 16px;
  color: var(--text-tertiary);
}

/* 亲密度评分 */
.intimacy-rating {
  display: flex;
  align-items: center;
  gap: var(--space-1);
}

.intimacy-star {
  width: 20px;
  height: 20px;
  color: var(--gray-300);
  cursor: pointer;
  transition: color 0.2s ease;
}

.intimacy-star.filled {
  color: var(--intimacy-high);
}

.intimacy-star:hover {
  color: var(--intimacy-medium);
}

/* 联系人操作 */
.contact-actions {
  display: flex;
  gap: var(--space-2);
  justify-content: flex-end;
}

.contact-action-btn {
  padding: var(--space-2) var(--space-4);
  border-radius: var(--radius-md);
  border: 1px solid var(--gray-300);
  background: var(--white-primary);
  color: var(--text-secondary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.contact-action-btn:hover {
  background: var(--gray-100);
  border-color: var(--gray-400);
}

.contact-action-btn.primary {
  background: var(--primary-color);
  border-color: var(--primary-color);
  color: var(--white-primary);
}

.contact-action-btn.primary:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
}
```

### 7.5 添加联系人页面布局

#### 表单页面容器
```css
/* 添加联系人页面 */
.add-contact-page {
  max-width: 600px;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: var(--space-6);
}

/* 表单容器 */
.form-container {
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  padding: var(--space-8);
  box-shadow: var(--shadow-base);
}

/* 表单分组 */
.form-section {
  margin-bottom: var(--space-8);
}

.form-section:last-child {
  margin-bottom: 0;
}

.form-section-title {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin-bottom: var(--space-4);
  padding-bottom: var(--space-4);
  border-bottom: 1px solid var(--gray-200);
}

/* 头像上传区域 */
.avatar-upload {
  display: flex;
  align-items: center;
  gap: var(--space-6);
  margin-bottom: var(--space-6);
}

.avatar-preview {
  width: 80px;
  height: 80px;
  border-radius: var(--radius-full);
  background: var(--gray-200);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 32px;
  color: var(--text-tertiary);
  overflow: hidden;
  position: relative;
}

.avatar-preview img {
  width: 100%;
  height: 100%;
  object-fit: cover;
}

.avatar-upload-btn {
  padding: var(--space-3) var(--space-6);
  border-radius: var(--radius-md);
  border: 1px solid var(--gray-300);
  background: var(--white-primary);
  color: var(--text-secondary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.avatar-upload-btn:hover {
  background: var(--gray-100);
  border-color: var(--gray-400);
}

/* 表单行 */
.form-row {
  display: grid;
  grid-template-columns: repeat(auto-fit, minmax(250px, 1fr));
  gap: var(--space-4);
  margin-bottom: var(--space-4);
}

/* 标签选择 */
.tag-selector {
  display: flex;
  flex-wrap: wrap;
  gap: var(--space-2);
  margin-bottom: var(--space-4);
}

.tag-option {
  padding: var(--space-2) var(--space-4);
  border-radius: var(--radius-full);
  border: 1px solid var(--gray-300);
  background: var(--white-primary);
  color: var(--text-secondary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.tag-option:hover {
  border-color: var(--primary-color);
  color: var(--primary-color);
}

.tag-option.selected {
  background: var(--primary-color);
  border-color: var(--primary-color);
  color: var(--white-primary);
}

/* 自定义标签输入 */
.custom-tag-input {
  display: flex;
  gap: var(--space-2);
  align-items: center;
}

.custom-tag-input .input {
  flex: 1;
}

.add-tag-btn {
  padding: var(--space-3) var(--space-6);
  border-radius: var(--radius-md);
  border: 1px solid var(--primary-color);
  background: var(--primary-color);
  color: var(--white-primary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.add-tag-btn:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
}

/* 表单操作按钮 */
.form-actions {
  display: flex;
  gap: var(--space-4);
  justify-content: flex-end;
  padding-top: var(--space-6);
  border-top: 1px solid var(--gray-200);
}

.form-actions .btn {
  min-width: 120px;
}
```

### 7.6 设置页面布局

#### 设置页面容器
```css
/* 设置页面 */
.settings-page {
  max-width: 800px;
  margin: 0 auto;
  display: flex;
  flex-direction: column;
  gap: var(--space-6);
}

/* 设置分组 */
.settings-section {
  background: var(--white-primary);
  border-radius: var(--radius-lg);
  padding: var(--space-6);
  box-shadow: var(--shadow-base);
}

.settings-section-title {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin-bottom: var(--space-4);
  padding-bottom: var(--space-4);
  border-bottom: 1px solid var(--gray-200);
}

/* 设置项 */
.setting-item {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: var(--space-4) 0;
  border-bottom: 1px solid var(--gray-100);
}

.setting-item:last-child {
  border-bottom: none;
}

.setting-info {
  flex: 1;
}

.setting-label {
  font-weight: var(--font-weight-medium);
  color: var(--text-primary);
  margin-bottom: var(--space-1);
}

.setting-description {
  font-size: var(--text-sm);
  color: var(--text-secondary);
}

/* 开关组件 */
.toggle-switch {
  position: relative;
  width: 48px;
  height: 24px;
  background: var(--gray-300);
  border-radius: var(--radius-full);
  cursor: pointer;
  transition: background 0.3s ease;
}

.toggle-switch.active {
  background: var(--primary-color);
}

.toggle-switch::before {
  content: '';
  position: absolute;
  top: 2px;
  left: 2px;
  width: 20px;
  height: 20px;
  background: var(--white-primary);
  border-radius: 50%;
  transition: transform 0.3s ease;
}

.toggle-switch.active::before {
  transform: translateX(24px);
}

/* 选择器 */
.setting-select {
  padding: var(--space-2) var(--space-4);
  border: 1px solid var(--gray-300);
  border-radius: var(--radius-md);
  background: var(--white-primary);
  color: var(--text-primary);
  font-size: var(--text-sm);
  font-weight: var(--font-weight-medium);
  cursor: pointer;
  transition: all 0.2s ease;
}

.setting-select:hover {
  border-color: var(--gray-400);
}

.setting-select:focus {
  outline: none;
  border-color: var(--primary-color);
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
}
```

## 8. 交互规范

### 8.1 交互反馈
- **按钮点击：** 轻微下沉效果 + 颜色变化
- **卡片悬浮：** 上移2px + 阴影加深
- **表单聚焦：** 边框高亮 + 阴影光圈
- **加载状态：** 骨架屏 + 渐显动画

### 8.2 过渡动画
```css
/* 标准过渡 */
.transition-standard {
  transition: all 0.2s cubic-bezier(0.4, 0, 0.2, 1);
}

/* 缓入过渡 */
.transition-ease-in {
  transition: all 0.3s cubic-bezier(0.4, 0, 1, 1);
}

/* 弹性过渡 */
.transition-bounce {
  transition: all 0.3s cubic-bezier(0.68, -0.55, 0.265, 1.55);
}
```

### 8.3 手势交互
- **左滑删除：** 联系人列表项支持左滑显示删除按钮
- **下拉刷新：** 首页支持下拉刷新更新生日信息
- **长按操作：** 长按联系人头像快速编辑

### 8.4 状态反馈
```css
/* 成功状态 */
.status-success {
  background: #D1FAE5;
  color: #065F46;
  border-left: 4px solid var(--success-color);
}

/* 警告状态 */
.status-warning {
  background: #FEF3C7;
  color: #92400E;
  border-left: 4px solid var(--warning-color);
}

/* 错误状态 */
.status-error {
  background: #FEE2E2;
  color: #991B1B;
  border-left: 4px solid var(--error-color);
}
```

## 9. 响应式设计

### 9.1 断点系统
```css
/* 移动端优先的断点 */
--breakpoint-sm: 640px;   /* 大手机 */
--breakpoint-md: 768px;   /* 平板 */
--breakpoint-lg: 1024px;  /* 小桌面 */
--breakpoint-xl: 1280px;  /* 大桌面 */
```

### 9.2 响应式规则
```css
/* 移动端 (默认) */
.container {
  padding: 16px;
  max-width: 100%;
}

/* 平板端 */
@media (min-width: 768px) {
  .container {
    padding: 24px;
    max-width: 720px;
    margin: 0 auto;
  }
  
  .grid-2-cols {
    display: grid;
    grid-template-columns: repeat(2, 1fr);
    gap: 20px;
  }
}

/* 桌面端 */
@media (min-width: 1024px) {
  .container {
    padding: 32px;
    max-width: 960px;
  }
  
  .grid-3-cols {
    grid-template-columns: repeat(3, 1fr);
    gap: 24px;
  }
}
```

### 9.3 移动端适配
- **触摸区域：** 最小44px × 44px
- **字体大小：** 移动端最小16px避免缩放
- **输入框：** 足够大的触摸区域，避免误触
- **导航：** 底部导航或汉堡菜单

## 10. 图标系统

### 10.1 图标规范
- **风格：** 线性图标，2px描边
- **大小：** 16px / 20px / 24px / 32px
- **色彩：** 跟随文本颜色或使用主题色

### 10.2 常用图标清单
```
🎂 生日 - birthday
👤 联系人 - person
📅 日历 - calendar
⚙️ 设置 - settings
➕ 添加 - add
✏️ 编辑 - edit
🗑️ 删除 - delete
🔍 搜索 - search
📝 备注 - note
❤️ 收藏 - favorite
🔔 提醒 - notification
📲 分享 - share
```

## 11. 微交互细节

### 11.1 生日提醒卡片
- **今日生日：** 闪烁动画 + 彩色边框
- **即将到来：** 倒计时数字跳动效果
- **生日头像：** 圆形头像 + 生日帽装饰

### 11.2 表单验证
- **实时验证：** 输入时即时反馈
- **错误提示：** 红色边框 + 下方错误文本
- **成功提示：** 绿色勾号 + 成功文本

### 11.3 加载动画
```css
/* 骨架屏动画 */
.skeleton {
  background: linear-gradient(90deg, #f0f0f0 25%, #e0e0e0 50%, #f0f0f0 75%);
  background-size: 200% 100%;
  animation: loading 1.5s infinite;
}

@keyframes loading {
  0% { background-position: 200% 0; }
  100% { background-position: -200% 0; }
}
```

## 12. 深浅主题切换

### 12.1 主题切换组件
```css
.theme-toggle {
  position: relative;
  width: 60px;
  height: 30px;
  background: var(--gray-300);
  border-radius: 15px;
  cursor: pointer;
  transition: background 0.3s ease;
}

.theme-toggle.dark {
  background: var(--primary-color);
}

.theme-toggle::before {
  content: '';
  position: absolute;
  top: 2px;
  left: 2px;
  width: 26px;
  height: 26px;
  background: white;
  border-radius: 50%;
  transition: transform 0.3s ease;
}

.theme-toggle.dark::before {
  transform: translateX(30px);
}
```

### 12.2 主题适配规则
- **文本色彩：** 深浅模式下自动反转
- **背景层次：** 保持相对层次关系
- **强调色彩：** 语义化颜色保持一致
- **阴影效果：** 深色模式下适当加深

## 13. 完整CSS代码示例

### 13.1 主CSS文件结构

#### 根CSS变量定义
```css
/* styles/tokens/root.css */
:root {
  /* 色彩系统 */
  --primary-color: #6366F1;
  --primary-hover: #4F46E5;
  --primary-light: #E0E7FF;
  --primary-dark: #4338CA;
  
  --red-primary: #EF4444;
  --red-hover: #DC2626;
  --red-light: #FEE2E2;
  --red-dark: #B91C1C;
  
  --green-primary: #10B981;
  --green-hover: #059669;
  --green-light: #D1FAE5;
  --green-dark: #047857;
  
  --white-primary: #FFFFFF;
  --white-secondary: #F9FAFB;
  --white-tertiary: #F3F4F6;
  
  --orange-primary: #F59E0B;
  --orange-hover: #D97706;
  --orange-light: #FEF3C7;
  --orange-dark: #B45309;
  
  /* 中性色系 */
  --gray-50: #F9FAFB;
  --gray-100: #F3F4F6;
  --gray-200: #E5E7EB;
  --gray-300: #D1D5DB;
  --gray-400: #9CA3AF;
  --gray-500: #6B7280;
  --gray-600: #4B5563;
  --gray-700: #374151;
  --gray-800: #1F2937;
  --gray-900: #111827;
  
  /* 背景色系 */
  --bg-primary: #FFFFFF;
  --bg-secondary: #F9FAFB;
  --bg-tertiary: #F3F4F6;
  --surface-color: #FFFFFF;
  --overlay-color: rgba(0, 0, 0, 0.5);
  
  /* 文字色系 */
  --text-primary: #1F2937;
  --text-secondary: #6B7280;
  --text-tertiary: #9CA3AF;
  --text-inverse: #FFFFFF;
  --text-disabled: #D1D5DB;
  
  /* 间距系统 */
  --space-1: 4px;
  --space-2: 8px;
  --space-3: 12px;
  --space-4: 16px;
  --space-5: 20px;
  --space-6: 24px;
  --space-8: 32px;
  --space-10: 40px;
  --space-12: 48px;
  --space-16: 64px;
  
  /* 圆角系统 */
  --radius-sm: 6px;
  --radius-base: 8px;
  --radius-md: 12px;
  --radius-lg: 16px;
  --radius-xl: 20px;
  --radius-full: 9999px;
  
  /* 阴影系统 */
  --shadow-sm: 0 1px 2px 0 rgba(0, 0, 0, 0.05);
  --shadow-base: 0 1px 3px 0 rgba(0, 0, 0, 0.1), 0 1px 2px 0 rgba(0, 0, 0, 0.06);
  --shadow-md: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
  --shadow-lg: 0 10px 15px -3px rgba(0, 0, 0, 0.1), 0 4px 6px -2px rgba(0, 0, 0, 0.05);
  
  /* 字体系统 */
  --font-primary: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', sans-serif;
  --font-chinese: 'PingFang SC', 'Hiragino Sans GB', 'Microsoft YaHei', 'Source Han Sans SC', 'Noto Sans CJK SC', sans-serif;
  --font-mono: 'JetBrains Mono', 'Fira Code', 'Consolas', monospace;
  
  /* 字号系统 */
  --text-xs: 12px;
  --text-sm: 14px;
  --text-base: 16px;
  --text-lg: 18px;
  --text-xl: 20px;
  --text-2xl: 24px;
  --text-3xl: 30px;
  --text-4xl: 36px;
  
  /* 字重系统 */
  --font-weight-light: 300;
  --font-weight-normal: 400;
  --font-weight-medium: 500;
  --font-weight-semibold: 600;
  --font-weight-bold: 700;
  
  /* 行高系统 */
  --leading-tight: 1.25;
  --leading-normal: 1.5;
  --leading-relaxed: 1.75;
  
  /* 响应式断点 */
  --breakpoint-sm: 640px;
  --breakpoint-md: 768px;
  --breakpoint-lg: 1024px;
  --breakpoint-xl: 1280px;
  
  /* 过渡动画 */
  --transition-fast: 0.15s ease;
  --transition-normal: 0.2s ease;
  --transition-slow: 0.3s ease;
}

/* 深色模式变量 */
@media (prefers-color-scheme: dark) {
  :root {
    --bg-primary: #111827;
    --bg-secondary: #1F2937;
    --bg-tertiary: #374151;
    --surface-color: #1F2937;
    --overlay-color: rgba(0, 0, 0, 0.7);
    
    --text-primary: #F9FAFB;
    --text-secondary: #D1D5DB;
    --text-tertiary: #9CA3AF;
    --text-inverse: #111827;
    
    --primary-color: #818CF8;
    --primary-hover: #6366F1;
    --primary-light: #312E81;
    
    --gray-50: #F9FAFB;
    --gray-100: #F3F4F6;
    --gray-200: #E5E7EB;
    --gray-300: #D1D5DB;
    --gray-400: #9CA3AF;
    --gray-500: #6B7280;
    --gray-600: #4B5563;
    --gray-700: #374151;
    --gray-800: #1F2937;
    --gray-900: #111827;
  }
}
```

#### 全局样式重置
```css
/* styles/base/reset.css */
*,
*::before,
*::after {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}

html {
  font-size: 16px;
  line-height: 1.5;
  -webkit-text-size-adjust: 100%;
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

body {
  font-family: var(--font-primary);
  background: var(--bg-primary);
  color: var(--text-primary);
  line-height: var(--leading-normal);
  -webkit-font-smoothing: antialiased;
  -moz-osx-font-smoothing: grayscale;
}

/* 移除默认链接样式 */
a {
  color: inherit;
  text-decoration: none;
  background-color: transparent;
}

/* 移除按钮默认样式 */
button {
  background: none;
  border: none;
  padding: 0;
  margin: 0;
  font: inherit;
  color: inherit;
  cursor: pointer;
}

/* 移除列表默认样式 */
ul,
ol {
  list-style: none;
}

/* 移除输入框默认样式 */
input,
textarea,
select {
  font: inherit;
  color: inherit;
  background: transparent;
  border: none;
  outline: none;
}

/* 图片样式 */
img {
  max-width: 100%;
  height: auto;
  display: block;
}

/* 表格样式 */
table {
  border-collapse: collapse;
  border-spacing: 0;
}
```

#### 通用工具类
```css
/* styles/utilities/helpers.css */
/* 布局工具类 */
.container {
  width: 100%;
  max-width: 1200px;
  margin: 0 auto;
  padding: 0 var(--space-4);
}

.flex {
  display: flex;
}

.flex-col {
  flex-direction: column;
}

.items-center {
  align-items: center;
}

.justify-center {
  justify-content: center;
}

.justify-between {
  justify-content: space-between;
}

.gap-2 { gap: var(--space-2); }
.gap-4 { gap: var(--space-4); }
.gap-6 { gap: var(--space-6); }
.gap-8 { gap: var(--space-8); }

/* 间距工具类 */
.p-2 { padding: var(--space-2); }
.p-4 { padding: var(--space-4); }
.p-6 { padding: var(--space-6); }
.p-8 { padding: var(--space-8); }

.m-2 { margin: var(--space-2); }
.m-4 { margin: var(--space-4); }
.m-6 { margin: var(--space-6); }
.m-8 { margin: var(--space-8); }

.mt-2 { margin-top: var(--space-2); }
.mt-4 { margin-top: var(--space-4); }
.mt-6 { margin-top: var(--space-6); }
.mt-8 { margin-top: var(--space-8); }

.mb-2 { margin-bottom: var(--space-2); }
.mb-4 { margin-bottom: var(--space-4); }
.mb-6 { margin-bottom: var(--space-6); }
.mb-8 { margin-bottom: var(--space-8); }

/* 文字工具类 */
.text-left { text-align: left; }
.text-center { text-align: center; }
.text-right { text-align: right; }

.text-xs { font-size: var(--text-xs); }
.text-sm { font-size: var(--text-sm); }
.text-base { font-size: var(--text-base); }
.text-lg { font-size: var(--text-lg); }
.text-xl { font-size: var(--text-xl); }
.text-2xl { font-size: var(--text-2xl); }
.text-3xl { font-size: var(--text-3xl); }
.text-4xl { font-size: var(--text-4xl); }

.font-light { font-weight: var(--font-weight-light); }
.font-normal { font-weight: var(--font-weight-normal); }
.font-medium { font-weight: var(--font-weight-medium); }
.font-semibold { font-weight: var(--font-weight-semibold); }
.font-bold { font-weight: var(--font-weight-bold); }

.text-primary { color: var(--text-primary); }
.text-secondary { color: var(--text-secondary); }
.text-tertiary { color: var(--text-tertiary); }

/* 颜色工具类 */
.bg-primary { background: var(--primary-color); }
.bg-white { background: var(--white-primary); }
.bg-gray-100 { background: var(--gray-100); }
.bg-gray-200 { background: var(--gray-200); }

/* 边框工具类 */
.border { border: 1px solid var(--gray-300); }
.border-t { border-top: 1px solid var(--gray-300); }
.border-b { border-bottom: 1px solid var(--gray-300); }

.rounded { border-radius: var(--radius-base); }
.rounded-lg { border-radius: var(--radius-lg); }
.rounded-full { border-radius: var(--radius-full); }

/* 阴影工具类 */
.shadow { box-shadow: var(--shadow-base); }
.shadow-md { box-shadow: var(--shadow-md); }
.shadow-lg { box-shadow: var(--shadow-lg); }

/* 显示工具类 */
.hidden { display: none; }
.block { display: block; }
.inline-block { display: inline-block; }
.inline { display: inline; }

/* 定位工具类 */
.relative { position: relative; }
.absolute { position: absolute; }
.fixed { position: fixed; }

/* 溢出工具类 */
.overflow-hidden { overflow: hidden; }
.overflow-auto { overflow: auto; }

/* 光标工具类 */
.cursor-pointer { cursor: pointer; }
.cursor-default { cursor: default; }

/* 用户选择工具类 */
.select-none { user-select: none; }
.select-text { user-select: text; }

/* 过渡动画工具类 */
.transition { transition: var(--transition-normal); }
.transition-fast { transition: var(--transition-fast); }
.transition-slow { transition: var(--transition-slow); }

/* 变换工具类 */
.transform { transform: translateZ(0); }
.hover\:transform:hover { transform: translateZ(0); }
.hover\:scale-105:hover { transform: scale(1.05); }
.hover\:scale-110:hover { transform: scale(1.1); }
```

### 13.2 组件CSS实现

#### 按钮组件完整实现
```css
/* styles/components/buttons.css */
.btn {
  display: inline-flex;
  align-items: center;
  justify-content: center;
  gap: var(--space-2);
  padding: var(--space-3) var(--space-6);
  border-radius: var(--radius-base);
  font-weight: var(--font-weight-medium);
  font-size: var(--text-base);
  line-height: 1.5;
  text-decoration: none;
  border: 1px solid transparent;
  cursor: pointer;
  transition: all var(--transition-normal);
  white-space: nowrap;
  position: relative;
  overflow: hidden;
  user-select: none;
  -webkit-tap-highlight-color: transparent;
}

.btn:focus {
  outline: none;
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1);
}

.btn:disabled {
  opacity: 0.5;
  cursor: not-allowed;
  pointer-events: none;
}

.btn:active {
  transform: scale(0.98);
}

/* 主要按钮 */
.btn-primary {
  background: var(--primary-color);
  color: var(--white-primary);
  border-color: var(--primary-color);
}

.btn-primary:hover {
  background: var(--primary-hover);
  border-color: var(--primary-hover);
  transform: translateY(-1px);
  box-shadow: var(--shadow-md);
}

.btn-primary:focus {
  box-shadow: 0 0 0 3px rgba(99, 102, 241, 0.1), var(--shadow-md);
}

/* 次要按钮 */
.btn-secondary {
  background: var(--white-primary);
  color: var(--primary-color);
  border-color: var(--primary-color);
}

.btn-secondary:hover {
  background: var(--primary-light);
  color: var(--primary-hover);
  border-color: var(--primary-hover);
}

/* 文本按钮 */
.btn-text {
  background: transparent;
  color: var(--primary-color);
  border: none;
  padding: var(--space-2) var(--space-4);
}

.btn-text:hover {
  background: var(--primary-light);
  color: var(--primary-hover);
}

/* 成功按钮 */
.btn-success {
  background: var(--green-primary);
  color: var(--white-primary);
  border-color: var(--green-primary);
}

.btn-success:hover {
  background: var(--green-hover);
  border-color: var(--green-hover);
}

/* 警告按钮 */
.btn-warning {
  background: var(--warning-color);
  color: var(--white-primary);
  border-color: var(--warning-color);
}

.btn-warning:hover {
  background: var(--orange-hover);
  border-color: var(--orange-hover);
}

/* 错误按钮 */
.btn-error {
  background: var(--error-color);
  color: var(--white-primary);
  border-color: var(--error-color);
}

.btn-error:hover {
  background: var(--red-hover);
  border-color: var(--red-hover);
}

/* 按钮尺寸 */
.btn-sm {
  padding: var(--space-2) var(--space-4);
  font-size: var(--text-sm);
  border-radius: var(--radius-sm);
}

.btn-lg {
  padding: var(--space-4) var(--space-8);
  font-size: var(--text-lg);
  border-radius: var(--radius-md);
}

.btn-xl {
  padding: var(--space-5) var(--space-10);
  font-size: var(--text-xl);
  border-radius: var(--radius-lg);
}

/* 块级按钮 */
.btn-block {
  display: flex;
  width: 100%;
}

/* 圆形按钮 */
.btn-circle {
  width: 40px;
  height: 40px;
  padding: 0;
  border-radius: var(--radius-full);
  justify-content: center;
}

.btn-circle-sm {
  width: 32px;
  height: 32px;
}

.btn-circle-lg {
  width: 48px;
  height: 48px;
}

/* 加载状态 */
.btn-loading {
  color: transparent;
  pointer-events: none;
}

.btn-loading::after {
  content: '';
  position: absolute;
  width: 16px;
  height: 16px;
  top: 50%;
  left: 50%;
  margin-left: -8px;
  margin-top: -8px;
  border: 2px solid var(--white-primary);
  border-radius: 50%;
  border-top-color: transparent;
  animation: spin 0.8s linear infinite;
}

@keyframes spin {
  0% { transform: rotate(0deg); }
  100% { transform: rotate(360deg); }
}
```

#### 卡片组件完整实现
```css
/* styles/components/cards.css */
.card {
  background: var(--surface-color);
  border-radius: var(--radius-md);
  border: 1px solid var(--gray-200);
  box-shadow: var(--shadow-base);
  overflow: hidden;
  transition: all var(--transition-normal);
}

.card-hover:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-lg);
  border-color: var(--primary-color);
}

.card-header {
  padding: var(--space-6);
  border-bottom: 1px solid var(--gray-200);
  background: var(--white-primary);
}

.card-body {
  padding: var(--space-6);
}

.card-footer {
  padding: var(--space-6);
  border-top: 1px solid var(--gray-200);
  background: var(--white-secondary);
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.card-title {
  font-size: var(--text-lg);
  font-weight: var(--font-weight-semibold);
  color: var(--text-primary);
  margin: 0;
}

.card-subtitle {
  font-size: var(--text-sm);
  color: var(--text-secondary);
  margin-top: var(--space-1);
}

.card-content {
  color: var(--text-secondary);
  line-height: var(--leading-normal);
}

/* 卡片变体 */
.card-compact {
  padding: var(--space-4);
}

.card-compact .card-header,
.card-compact .card-body,
.card-compact .card-footer {
  padding: var(--space-4);
}

.card-bordered {
  border: 2px solid var(--gray-200);
}

.card-shadowless {
  box-shadow: none;
  border: 1px solid var(--gray-200);
}

/* 生日卡片 */
.card-birthday {
  background: linear-gradient(135deg, var(--birthday-theme-1), var(--birthday-theme-3));
  color: var(--white-primary);
  border: none;
}

.card-birthday .card-header,
.card-birthday .card-footer {
  background: transparent;
  border-color: rgba(255, 255, 255, 0.2);
}

.card-birthday .card-title,
.card-birthday .card-subtitle,
.card-birthday .card-content {
  color: var(--white-primary);
}

/* 状态卡片 */
.card-success {
  border-left: 4px solid var(--success-color);
  background: var(--success-bg);
}

.card-warning {
  border-left: 4px solid var(--warning-color);
  background: var(--warning-bg);
}

.card-error {
  border-left: 4px solid var(--error-color);
  background: var(--error-bg);
}

.card-info {
  border-left: 4px solid var(--info-color);
  background: var(--info-bg);
}
```

### 13.3 主CSS文件组织

```css
/* styles/main.css */
@import './tokens/root.css';
@import './base/reset.css';
@import './utilities/helpers.css';
@import './components/buttons.css';
@import './components/cards.css';
@import './components/forms.css';
@import './components/badges.css';
@import './components/avatar.css';
@import './layouts/grid.css';
@import './layouts/responsive.css';

/* 页面特定样式 */
@import './pages/home.css';
@import './pages/calendar.css';
@import './pages/contacts.css';
@import './pages/settings.css';

/* 主题样式 */
@import './themes/light.css';
@import './themes/dark.css';

/* 动画样式 */
@import './animations/transitions.css';
@import './animations/keyframes.css';

/* 响应式样式 */
@import './responsive/mobile.css';
@import './responsive/tablet.css';
@import './responsive/desktop.css';
```

## 14. 设计Token完整清单

### 14.1 色彩Token
```javascript
// 设计Token - 色彩
const colorTokens = {
  // 主品牌色
  primary: {
    50: '#E0E7FF',
    100: '#C7D2FE',
    200: '#A5B4FC',
    300: '#818CF8',
    400: '#6366F1',
    500: '#4F46E5',
    600: '#4338CA',
    700: '#3730A3',
    800: '#312E81',
    900: '#23215E'
  },
  
  // 红色系
  red: {
    50: '#FEF2F2',
    100: '#FEE2E2',
    200: '#FECACA',
    300: '#FCA5A5',
    400: '#F87171',
    500: '#EF4444',
    600: '#DC2626',
    700: '#B91C1C',
    800: '#991B1B',
    900: '#7F1D1D'
  },
  
  // 绿色系
  green: {
    50: '#F0FDF4',
    100: '#DCFCE7',
    200: '#BBF7D0',
    300: '#86EFAC',
    400: '#4ADE80',
    500: '#22C55E',
    600: '#16A34A',
    700: '#15803D',
    800: '#166534',
    900: '#14532D'
  },
  
  // 中性色
  gray: {
    50: '#F9FAFB',
    100: '#F3F4F6',
    200: '#E5E7EB',
    300: '#D1D5DB',
    400: '#9CA3AF',
    500: '#6B7280',
    600: '#4B5563',
    700: '#374151',
    800: '#1F2937',
    900: '#111827'
  },
  
  // 生日主题色
  birthday: {
    theme1: '#FF6B6B',
    theme2: '#4ECDC4',
    theme3: '#45B7D1',
    theme4: '#F7DC6F',
    theme5: '#BB8FCE'
  }
};
```

### 14.2 间距Token
```javascript
// 设计Token - 间距
const spacingTokens = {
  px: '1px',
  0.5: '2px',
  1: '4px',
  2: '8px',
  3: '12px',
  4: '16px',
  5: '20px',
  6: '24px',
  7: '28px',
  8: '32px',
  9: '36px',
  10: '40px',
  11: '44px',
  12: '48px',
  14: '56px',
  16: '64px',
  20: '80px',
  24: '96px',
  28: '112px',
  32: '128px',
  40: '160px',
  48: '192px',
  56: '224px',
  64: '256px'
};
```

### 14.3 字体Token
```javascript
// 设计Token - 字体
const typographyTokens = {
  fontFamily: {
    primary: 'Inter, -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Hiragino Sans GB", "Microsoft YaHei", sans-serif',
    chinese: 'PingFang SC, Hiragino Sans GB, Microsoft YaHei, Source Han Sans SC, Noto Sans CJK SC, sans-serif',
    mono: 'JetBrains Mono, Fira Code, Consolas, Monaco, "Courier New", monospace',
    display: 'Playfair Display, Georgia, "Times New Roman", serif'
  },
  
  fontSize: {
    xs: '12px',
    sm: '14px',
    base: '16px',
    lg: '18px',
    xl: '20px',
    '2xl': '24px',
    '3xl': '30px',
    '4xl': '36px',
    '5xl': '48px',
    '6xl': '60px',
    '7xl': '72px',
    '8xl': '96px'
  },
  
  fontWeight: {
    thin: '100',
    extralight: '200',
    light: '300',
    normal: '400',
    medium: '500',
    semibold: '600',
    bold: '700',
    extrabold: '800',
    black: '900'
  },
  
  lineHeight: {
    tight: '1.25',
    snug: '1.375',
    normal: '1.5',
    relaxed: '1.625',
    loose: '1.75'
  },
  
  letterSpacing: {
    tighter: '-0.025em',
    tight: '-0.01em',
    normal: '0',
    wide: '0.025em',
    wider: '0.05em',
    widest: '0.1em'
  }
};
```

## 15. 设计交付清单

### 15.1 设计资产 ✅
- [x] 完整的设计规范文档
- [x] 色彩系统和设计token
- [x] 组件库设计规范
- [x] 关键页面布局设计
- [x] 响应式适配方案
- [x] 交互动效规范

### 15.2 开发支持 ✅
- [x] CSS代码架构指导
- [x] 组件实现规范
- [x] 浏览器兼容性说明
- [x] 无障碍访问指导
- [x] 性能优化建议
- [x] 完整的CSS代码示例

### 15.3 设计原则回顾
- **情感化设计：** 融入生日庆祝元素，营造温馨氛围
- **一致性：** 保持视觉元素的统一性和识别性
- **易用性：** 简化操作流程，降低学习成本
- **响应式：** 适配多种设备尺寸和屏幕方向
- **可访问性：** 确保所有用户都能正常使用

### 15.4 技术实现要点
- **CSS变量系统：** 使用CSS变量实现主题切换和设计token
- **组件化架构：** 采用BEM命名规范，确保代码可维护性
- **移动优先：** 从小屏幕开始设计，渐进增强
- **性能优化：** 合理使用CSS动画，避免重排重绘
- **兼容性：** 支持现代浏览器，提供优雅降级方案

---

**设计规范版本：** v1.0  
**最后更新：** 2025-08-31  
**适用平台：** Web端（响应式）、移动端  
**设计风格：** 简约现代、温暖亲和（参考小红书风格）

该设计规范为生日提醒助手提供了完整的设计系统指导，涵盖了从色彩、字体、间距到组件、布局、交互的全方位设计规范。所有设计元素都经过精心设计，既体现了现代简约的设计趋势，又融入了温暖贴心的情感化设计理念，为用户提供愉悦的使用体验。

设计规范包含了可直接用于开发的CSS代码示例和设计token，确保设计到开发的无缝衔接，同时保持了高度的灵活性和可扩展性。