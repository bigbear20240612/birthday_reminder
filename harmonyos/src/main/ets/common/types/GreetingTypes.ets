/**
 * 祝福语相关类型定义
 * 定义祝福语生成和管理功能中使用的类型和接口
 */

import { GreetingStyle } from './CommonTypes';
import { Contact } from './ContactTypes';

// AI联系人信息接口
export interface ContactInfoForAI {
  name: string;
  age?: number;
  gender: string;
  relation: string;
}

// 祝福语要求接口
export interface GreetingRequirements {
  length: number;
  includeEmoji: boolean;
  language: string;
  tone: string;
}

// 验证规则接口
export interface ValidationRule {
  pattern?: RegExp;
  min?: number;
  max?: number;
}

// 月度统计接口
export interface MonthlyGreetingStats {
  month: string;
  generated: number;
  sent: number;
}

// 日期范围接口
export interface DateRange {
  start: string;
  end: string;
}

// 选项接口
export interface SelectOption {
  label: string;
  value: string | number | boolean;
}

// 祝福语基础信息接口
export interface GreetingInfo {
  id: string;
  content: string;
  style: GreetingStyle;
  occasion: GreetingOccasion;
  language: 'zh_CN' | 'en_US';
  tags?: string[];
  isCustom: boolean;
  createdAt: string;
  updatedAt?: string;
}

// 祝福场合枚举
export enum GreetingOccasion {
  BIRTHDAY = 'birthday',           // 生日
  ANNIVERSARY = 'anniversary',     // 纪念日
  NEW_YEAR = 'new_year',          // 新年
  SPRING_FESTIVAL = 'spring_festival', // 春节
  VALENTINE = 'valentine',         // 情人节
  MOTHER_DAY = 'mother_day',       // 母亲节
  FATHER_DAY = 'father_day',       // 父亲节
  CHRISTMAS = 'christmas',         // 圣诞节
  GRADUATION = 'graduation',       // 毕业
  WEDDING = 'wedding',             // 婚礼
  CUSTOM = 'custom'                // 自定义
}

// AI祝福语生成配置接口
export interface AIGreetingConfig {
  enabled: boolean;
  apiProvider: AIProvider;
  apiKey: string;
  apiUrl?: string;
  model: string;
  maxTokens: number;
  temperature: number;
  customPrompt?: string;
}

// AI服务提供商枚举
export enum AIProvider {
  OPENAI = 'openai',
  BAIDU = 'baidu',
  ALIBABA = 'alibaba',
  TENCENT = 'tencent',
  CUSTOM = 'custom'
}

// 祝福语生成参数接口
export interface GreetingGenerateParams {
  contact: Contact;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  customPrompt?: string;
  includeAge?: boolean;
  includeRelation?: boolean;
  includeEmoji?: boolean;
  language?: 'zh_CN' | 'en_US';
  additionalInfo?: Record<string, string | number | boolean>;
}

// AI祝福语生成请求接口
export interface AIGreetingRequest {
  prompt: string;
  contactInfo: ContactInfoForAI;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  requirements: GreetingRequirements;
}

// AI祝福语生成响应接口
export interface AIGreetingResponse {
  content: string;
  alternativeContents?: string[];
  confidence: number;
  processingTime: number;
  tokensUsed?: number;
  model?: string;
}

// 祝福语模板接口
export interface GreetingTemplate {
  id: string;
  name: string;
  content: string;
  style: GreetingStyle;
  occasion: GreetingOccasion;
  variables: GreetingVariable[];
  isSystem: boolean;
  usage: number;
  rating: number;
  tags: string[];
}

// 祝福语变量接口
export interface GreetingVariable {
  key: string;
  name: string;
  type: 'string' | 'number' | 'date' | 'select';
  required: boolean;
  defaultValue?: string | number | boolean;
  options?: SelectOption[];
  validation?: ValidationRule;
}

// 祝福语历史记录接口
export interface GreetingHistory {
  id: string;
  contactId: string;
  greetingId?: string;
  content: string;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  method: GreetingMethod;
  status: GreetingStatus;
  sentAt?: string;
  createdAt: string;
  metadata?: Record<string, string | number | boolean>;
}

// 祝福方式枚举
export enum GreetingMethod {
  COPY = 'copy',           // 复制
  SHARE = 'share',         // 分享
  MESSAGE = 'message',     // 短信
  WECHAT = 'wechat',      // 微信
  EMAIL = 'email',         // 邮件
  CALL = 'call'           // 电话
}

// 祝福状态枚举
export enum GreetingStatus {
  DRAFT = 'draft',         // 草稿
  SENT = 'sent',          // 已发送
  DELIVERED = 'delivered', // 已送达
  READ = 'read',          // 已读
  FAILED = 'failed'       // 发送失败
}

// 祝福语分析数据接口
export interface GreetingAnalytics {
  totalGenerated: number;
  totalSent: number;
  mostUsedStyle: GreetingStyle;
  mostUsedOccasion: GreetingOccasion;
  mostUsedMethod: GreetingMethod;
  avgRating: number;
  styleDistribution: Record<GreetingStyle, number>;
  occasionDistribution: Record<GreetingOccasion, number>;
  monthlyStats: MonthlyGreetingStats[];
}

// 祝福语评价接口
export interface GreetingRating {
  id: string;
  greetingId: string;
  contactId: string;
  rating: number; // 1-5
  comment?: string;
  tags?: string[];
  createdAt: string;
}

// 祝福语搜索参数接口
export interface GreetingSearchParams {
  keyword?: string;
  style?: GreetingStyle;
  occasion?: GreetingOccasion;
  contactId?: string;
  method?: GreetingMethod;
  status?: GreetingStatus;
  dateRange?: DateRange;
  isCustom?: boolean;
  minRating?: number;
  tags?: string[];
  sortBy?: GreetingSortField;
  sortOrder?: 'asc' | 'desc';
}

// 祝福语排序字段枚举
export enum GreetingSortField {
  CREATED_AT = 'createdAt',
  SENT_AT = 'sentAt',
  RATING = 'rating',
  USAGE = 'usage',
  RELEVANCE = 'relevance'
}

// 祝福语导出配置接口
export interface GreetingExportConfig {
  includeHistory: boolean;
  includeTemplates: boolean;
  includeRatings: boolean;
  dateRange?: DateRange;
  format: 'json' | 'csv' | 'txt';
  contactIds?: string[];
}

// 祝福语批量操作接口
export interface GreetingBatchOperation {
  type: 'delete' | 'archive' | 'favorite' | 'tag';
  greetingIds: string[];
  params?: Record<string, string | number | boolean>;
}

// 祝福语推荐结果接口
export interface GreetingRecommendation {
  greetings: GreetingTemplate[];
  reason: string;
  confidence: number;
  personalizedFactors: string[];
}

// 祝福语个性化配置接口
export interface PersonalizedGreetingConfig {
  preferredStyles: GreetingStyle[];
  avoidStyles: GreetingStyle[];
  preferredLength: 'short' | 'medium' | 'long';
  includeEmoji: boolean;
  includeAge: boolean;
  includeRelation: boolean;
  customVariables: Record<string, string>;
  blacklistWords: string[];
  favoriteTemplates: string[];
}

// 祝福语发送任务接口
export interface GreetingSendTask {
  id: string;
  contactId: string;
  greetingId: string;
  method: GreetingMethod;
  scheduledAt?: string;
  status: 'pending' | 'processing' | 'completed' | 'failed';
  retryCount: number;
  maxRetries: number;
  errorMessage?: string;
  createdAt: string;
  updatedAt: string;
}