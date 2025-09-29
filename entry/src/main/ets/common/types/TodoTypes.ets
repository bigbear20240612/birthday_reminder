/**
 * 代办事项相关类型定义
 */

// 代办事项优先级枚举
export enum TodoPriority {
  LOW = 'low',
  MEDIUM = 'medium',
  HIGH = 'high',
  URGENT = 'urgent'
}

// 代办事项状态枚举
export enum TodoStatus {
  PENDING = 'pending',      // 待办
  IN_PROGRESS = 'in_progress', // 进行中
  COMPLETED = 'completed',  // 已完成
  CANCELLED = 'cancelled'   // 已取消
}

// 代办事项类型枚举
export enum TodoType {
  PERSONAL = 'personal',    // 个人
  WORK = 'work',           // 工作
  BIRTHDAY = 'birthday',   // 生日相关
  HOLIDAY = 'holiday',     // 节日相关
  ANNIVERSARY = 'anniversary', // 纪念日相关
  OTHER = 'other'         // 其他
}

// 代办事项接口
export interface Todo {
  id: string;
  title: string;
  description?: string;
  date: string;           // YYYY-MM-DD格式
  time?: string;          // HH:mm格式（可选）
  type: TodoType;
  priority: TodoPriority;
  status: TodoStatus;
  tags?: string[];
  isAllDay: boolean;      // 是否全天
  reminder?: boolean;     // 是否提醒
  reminderTime?: string;  // 提醒时间（提前多少分钟）
  completedAt?: string;   // 完成时间
  createdAt: string;
  updatedAt: string;
}

// 创建代办事项参数
export interface CreateTodoParams {
  title: string;
  description?: string;
  date: string;
  time?: string;
  type?: TodoType;
  priority?: TodoPriority;
  tags?: string[];
  isAllDay?: boolean;
  reminder?: boolean;
  reminderTime?: string;
}

// 更新代办事项参数
export interface UpdateTodoParams {
  id: string;
  title?: string;
  description?: string;
  date?: string;
  time?: string;
  type?: TodoType;
  priority?: TodoPriority;
  status?: TodoStatus;
  tags?: string[];
  isAllDay?: boolean;
  reminder?: boolean;
  reminderTime?: string;
}

// 代办事项搜索参数
export interface TodoSearchParams {
  keyword?: string;
  date?: string;           // 特定日期
  startDate?: string;     // 开始日期
  endDate?: string;       // 结束日期
  type?: TodoType;
  priority?: TodoPriority;
  status?: TodoStatus;
  tags?: string[];
  isAllDay?: boolean;
  hasReminder?: boolean;
  sortBy?: 'date' | 'priority' | 'createdAt' | 'title';
  sortOrder?: 'asc' | 'desc';
  page?: number;
  pageSize?: number;
}

// 代办事项搜索结果
export interface TodoSearchResult {
  todos: Todo[];
  total: number;
  page: number;
  pageSize: number;
  totalPages: number;
}

// 状态统计接口
export interface StatusStatistics {
  pending: number;
  in_progress: number;
  completed: number;
  cancelled: number;
}

// 优先级统计接口
export interface PriorityStatistics {
  low: number;
  medium: number;
  high: number;
  urgent: number;
}

// 类型统计接口
export interface TypeStatistics {
  personal: number;
  work: number;
  birthday: number;
  holiday: number;
  anniversary: number;
  other: number;
}

// 代办事项统计信息
export interface TodoStatistics {
  total: number;
  byStatus: StatusStatistics;
  byPriority: PriorityStatistics;
  byType: TypeStatistics;
  todayCount: number;
  thisWeekCount: number;
  thisMonthCount: number;
  overdueCount: number;
}

// 日历日期的代办事项
export interface CalendarDayTodos {
  date: string;
  todos: Todo[];
  total: number;
  completedCount: number;
  hasHighPriority: boolean;
  hasReminder: boolean;
}

// 分组项目接口
export interface GroupItem {
  key: string;
  title: string;
  color: string;
  icon?: string;
}

// 按日期分组的代办事项
export interface TodoGroupByDate {
  getDateTodos(date: string): Todo[];
  setDateTodos(date: string, todos: Todo[]): void;
}

// 代办事项分组配置
export interface TodoGroupConfig {
  type: 'date' | 'priority' | 'status' | 'type';
  groups: GroupItem[];
}

// 变更值接口
export interface ChangeValue {
  old: string | number | boolean | TodoPriority | TodoStatus | TodoType | string[] | null | undefined;
  new: string | number | boolean | TodoPriority | TodoStatus | TodoType | string[] | null | undefined;
}

// 变更记录接口
export interface ChangeRecord {
  title?: ChangeValue;
  description?: ChangeValue;
  date?: ChangeValue;
  time?: ChangeValue;
  type?: ChangeValue;
  priority?: ChangeValue;
  status?: ChangeValue;
  tags?: ChangeValue;
  isAllDay?: ChangeValue;
  reminder?: ChangeValue;
  reminderTime?: ChangeValue;
}

// 代办事项操作记录
export interface TodoOperationRecord {
  id: string;
  type: 'create' | 'update' | 'delete' | 'complete' | 'cancel';
  todoId: string;
  changes?: ChangeRecord;
  timestamp: string;
  description?: string;
}