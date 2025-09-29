/**
 * 全局类型定义
 * 包含应用级别的通用类型接口和枚举
 */
import { common } from '@kit.AbilityKit';

/**
 * 通用API响应接口
 */
export interface ApiResponse<T = Record<string, Object>> {
  code: number;
  message: string;
  data?: T;
  timestamp: number;
  success: boolean;
}

/**
 * 分页响应接口
 */
export interface PagedResponse<T> extends ApiResponse<T[]> {
  total: number;
  page: number;
  pageSize: number;
  hasMore: boolean;
}

/**
 * 错误信息接口
 */
export interface AppError {
  code: number;
  message: string;
  details?: Record<string, Object>;
  timestamp: number;
  stack?: string;
}

/**
 * 通用回调函数类型
 */
export type SuccessCallback<T = Record<string, Object>> = (data: T) => void;
export type ErrorCallback = (error: AppError) => void;
export type VoidCallback = () => void;

/**
 * 加载状态枚举
 */
export enum LoadingStatus {
  IDLE = 'idle',
  LOADING = 'loading',
  SUCCESS = 'success',
  ERROR = 'error'
}

/**
 * 主题类型枚举
 */
export enum ThemeMode {
  LIGHT = 'light',
  DARK = 'dark',
  SYSTEM = 'system'
}

/**
 * 性别枚举
 */
export enum Gender {
  MALE = 'male',
  FEMALE = 'female',
  OTHER = 'other'
}

/**
 * 通知类型枚举
 */
export enum NotificationType {
  BIRTHDAY = 'birthday',
  ANNIVERSARY = 'anniversary',
  REMINDER = 'reminder',
  SYSTEM = 'system'
}

/**
 * 文件上传配置接口
 */
export interface FileUploadConfig {
  maxSize: number;
  allowedTypes: string[];
  quality?: number;
  width?: number;
  height?: number;
}

/**
 * 键值对接口
 */
export interface KeyValuePair<K = string, V = Object> {
  key: K;
  value: V;
}

/**
 * 选择项接口
 */
export interface SelectOption<T = string> {
  label: string;
  value: T;
  disabled?: boolean;
  selected?: boolean;
}

/**
 * 坐标接口
 */
export interface Position {
  x: number;
  y: number;
}

/**
 * 尺寸接口
 */
export interface Size {
  width: number;
  height: number;
}

/**
 * 区域接口
 */
export interface Area extends Position, Size {}

/**
 * 日期范围接口
 */
export interface DateRange {
  startDate: Date;
  endDate: Date;
}

/**
 * 搜索条件接口
 */
export interface SearchCondition {
  keyword?: string;
  category?: string;
  startDate?: Date;
  endDate?: Date;
  filters?: Record<string, Object>;
}

/**
 * 统计数据接口
 */
export interface StatisticsData {
  total: number;
  today: number;
  thisWeek: number;
  thisMonth: number;
  thisYear: number;
}

/**
 * AI模型配置接口
 */
export interface AIModelConfig {
  apiKey: string;
  baseUrl: string;
  model: string;
  temperature?: number;
  maxTokens?: number;
  timeout?: number;
}

/**
 * AI对话消息接口
 */
export interface AIMessage {
  role: 'user' | 'assistant' | 'system';
  content: string;
  timestamp: number;
}

/**
 * 权限状态接口
 */
export interface PermissionStatus {
  granted: boolean;
  shouldShowRationale?: boolean;
  canRequest?: boolean;
}

/**
 * 应用上下文类型
 */
export type AppContext = common.UIAbilityContext;
