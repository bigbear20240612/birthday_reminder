/**
 * 祝福语相关类型定义
 * 定义祝福语生成和管理功能中使用的类型和接口
 */

import { GreetingStyle, NotificationMethod } from './CommonTypes';
import { Contact } from './ContactTypes';

// 重新导出GreetingStyle枚举供其他模块使用
export { GreetingStyle };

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

// 祝福语完整接口
export interface Greeting extends GreetingInfo {
  usageCount: number;     // 使用次数
  rating: number;         // 评分
  authorId?: string;      // 作者ID
  isPublic: boolean;      // 是否公开
  metadata?: Record<string, string | number | boolean>;
}

// 祝福场合枚举
export enum GreetingOccasion {
  BIRTHDAY = 'birthday',           // 生日
  ANNIVERSARY = 'anniversary',     // 纪念日
  HOLIDAY = 'holiday',             // 节日
  NEW_YEAR = 'new_year',          // 新年
  SPRING_FESTIVAL = 'spring_festival', // 春节
  VALENTINE = 'valentine',         // 情人节
  MOTHER_DAY = 'mother_day',       // 母亲节
  FATHER_DAY = 'father_day',       // 父亲节
  CHRISTMAS = 'christmas',         // 圣诞节
  GRADUATION = 'graduation',       // 毕业
  WEDDING = 'wedding',             // 婚礼
  OTHER = 'other',                 // 其他
  CUSTOM = 'custom'                // 自定义
}

// 祝福语言枚举
export enum GreetingLanguage {
  ZH_CN = 'zh_CN',        // 中文简体
  EN_US = 'en_US'         // 英文
}

// 祝福语发送方法枚举
export enum GreetingMethod {
  SMS = 'sms',                    // 短信
  WECHAT = 'wechat',             // 微信
  EMAIL = 'email',               // 邮件
  PHONE = 'phone',               // 电话
  MANUAL = 'manual',             // 手动
  COPY = 'copy',                 // 复制
  SHARE = 'share',               // 分享
  MESSAGE = 'message',           // 消息
  CALL = 'call',                 // 电话
  OTHER = 'other'                // 其他
}

// 祝福语状态枚举
export enum GreetingStatus {
  DRAFT = 'draft',               // 草稿
  ACTIVE = 'active',             // 活跃
  SENT = 'sent',                 // 已发送
  DELIVERED = 'delivered',       // 已送达
  READ = 'read',                 // 已读
  FAILED = 'failed',             // 发送失败
  ARCHIVED = 'archived'          // 已归档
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
  ZHIPU = 'zhipu',      // 智谱AI
  DEEPSEEK = 'deepseek', // DeepSeek
  KIMI = 'kimi',         // Kimi月之暗面
  CUSTOM = 'custom'      // 自定义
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
  greetingDescription?: string; // 用户输入的相关描述
  targetWordCount?: number; // 用户指定的字数
  language?: 'zh_CN' | 'en_US';
  additionalInfo?: Record<string, string | number | boolean>;
}

// AI祝福语生成请求接口
export interface AIGreetingRequest {
  occasion: GreetingOccasion;
  style: GreetingStyle;
  contactName: string;
  contactRelation: string;
  contactAge?: number;
  language: GreetingLanguage;
  customRequirements?: string;
  prompt?: string;
  contactInfo?: ContactInfoForAI;
  requirements?: GreetingRequirements;
}

// AI祝福语生成响应接口
export interface AIGreetingResponse {
  success: boolean;
  candidates: string[];
  content: string;
  alternativeContents?: string[];
  confidence: number;
  processingTime: number;
  tokensUsed?: number;
  model?: string;
}

// 祝福语发送请求接口
export interface GreetingSendRequest {
  contactId: string;
  greetingId?: string;
  content: string;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  method: NotificationMethod;
}

// 祝福语发送结果接口
export interface GreetingSendResult {
  success: boolean;
  message?: string;
  sentAt?: string;
  historyId?: string;
  error?: string;
}

// 创建祝福语参数接口
export interface CreateGreetingParams {
  content: string;
  style: GreetingStyle;
  occasion: GreetingOccasion;
  language?: GreetingLanguage;
  tags?: string[];
  isCustom?: boolean;
}

// 更新祝福语参数接口
export interface UpdateGreetingParams {
  id: string;
  content?: string;
  style?: GreetingStyle;
  occasion?: GreetingOccasion;
  language?: GreetingLanguage;
  tags?: string[];
  isCustom?: boolean;
  rating?: number;
}

// 创建祝福语历史参数接口
export interface CreateGreetingHistoryParams {
  contactId: string;
  greetingId?: string;
  content: string;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  method: GreetingMethod;
  status: GreetingStatus;
  sentAt?: string;
  metadata?: Record<string, string | number | boolean>;
}

// 祝福语统计接口
export interface GreetingStatistics {
  total: number;
  totalGenerated: number;
  totalUsed: number;
  averageRating: number;
  byStyle: Record<string, number>;
  byOccasion: Record<string, number>;
  byLanguage: Record<string, number>;
  customCount: number;
  presetCount: number;
  popularGreetings: Greeting[];
  topRatedGreetings: Greeting[];
  popularStyles: string[];
  popularOccasions: string[];
  recentActivity: GreetingHistory[];
  mostUsedGreetings: Greeting[];
}

// 祝福语导出数据接口
export interface GreetingExportData {
  greetings: Greeting[];
  history: GreetingHistory[];
  statistics: GreetingStatistics;
  exportDate: string;
}

// 数据库记录接口
export interface DbRecord {
  id: string;
  content: string;
  style: string;
  occasion: string;
  language: string;
  tags: string;
  isCustom: number;
  usageCount: number;
  rating: number;
  authorId: string;
  isPublic: number;
  metadata: string;
  createdAt: string;
  updatedAt: string;
}

// 历史记录数据库接口
export interface HistoryDbRecord {
  id: string;
  contact_id: string;
  greeting_id: string;
  content: string;
  occasion: string;
  style: string;
  method: string;
  status: string;
  sent_at: string;
  metadata: string;
  created_at: string;
  updated_at: string;
}

// 历史更新数据接口
export interface HistoryUpdateData {
  status: string;
  sent_at?: string;
  metadata?: string;
  updated_at: string;
}

// 祝福语评分更新数据接口
export interface GreetingRatingUpdateData {
  rating: number;
  updated_at: string;
}

// 统计项接口
export interface StatItem {
  name: string;
  count: number;
  percentage: number;
}

// 导出的祝福语条目接口（重新定义以匹配使用）
export interface ExportedGreeting {
  id: string;
  content: string;
  style: string;
  occasion: string;
  language: string;
  tags: string[];
  isCustom: boolean;
  usageCount: number;
  rating: number;
  createdAt: string;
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
  language?: GreetingLanguage;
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
  page?: number;
  pageSize?: number;
  language?: GreetingLanguage;
}

// 祝福语排序字段枚举
export enum GreetingSortField {
  CREATED_AT = 'createdAt',
  SENT_AT = 'sentAt',
  RATING = 'rating',
  USAGE = 'usage',
  RELEVANCE = 'relevance',
  CONTENT = 'content',
  USAGE_COUNT = 'usage_count',
  CREATED_AT_DB = 'created_at'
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

// AI模型配置接口
export interface AIModelConfig {
  id: string;
  name: string;
  provider: AIProvider;
  apiKey: string;
  apiUrl?: string;
  model: string;
  maxTokens: number;
  temperature: number;
  topP?: number;
  frequencyPenalty?: number;
  presencePenalty?: number;
  isDefault: boolean;
  enabled: boolean;
  createdAt: string;
  updatedAt: string;
}

// 流式输出模式枚举
export enum StreamMode {
  NONE = 'none',
  TYPING = 'typing',
  WORD_BY_WORD = 'word_by_word',
  SENTENCE = 'sentence'
}

// AI生成配置接口
export interface AIGenerationConfig {
  modelConfig: AIModelConfig;
  streamMode: StreamMode;
  enableStreamDelay: boolean;
  streamDelayMs: number;
  maxRetries: number;
  timeout: number;
}

// 礼物类型枚举
export enum GiftType {
  BOOK = 'book',
  ELECTRONICS = 'electronics',
  CLOTHING = 'clothing',
  JEWELRY = 'jewelry',
  FLOWERS = 'flowers',
  FOOD = 'food',
  EXPERIENCE = 'experience',
  HANDMADE = 'handmade',
  DIGITAL = 'digital',
  OTHER = 'other'
}

// 礼物价格范围枚举
export enum PriceRange {
  UNDER_50 = 'under_50',
  RANGE_50_100 = '50_100',
  RANGE_100_300 = '100_300',
  RANGE_300_500 = '300_500',
  RANGE_500_1000 = '500_1000',
  OVER_1000 = 'over_1000'
}

// 礼物推荐接口
export interface GiftRecommendation {
  id: string;
  name: string;
  description: string;
  type: GiftType;
  priceRange: PriceRange;
  estimatedPrice: string;
  reasoning: string;
  suitability: number; // 1-10评分
  tags: string[];
  imageUrl?: string;
  purchaseLinks?: string[];
  alternatives?: string[];
  personalizedNote: string;
  createdAt: string;
}

// 礼物推荐请求接口
export interface GiftRecommendationRequest {
  contactId: string;
  occasion: GreetingOccasion;
  budget?: PriceRange;
  preferences?: string[];
  interests?: string[];
  relationship: string;
  age?: number;
  gender?: string;
  customRequirements?: string;
}

// 流式输出状态接口
export interface StreamState {
  isStreaming: boolean;
  currentText: string;
  fullText: string;
  progress: number;
  wordIndex: number;
  estimatedTimeRemaining: number;
}

// AI生成历史记录接口
export interface AIGenerationHistory {
  id: string;
  type: 'greeting' | 'gift';
  contactId: string;
  prompt: string;
  response: string;
  modelUsed: string;
  tokensUsed: number;
  responseTime: number;
  isStreamed: boolean;
  rating?: number;
  isFavorited: boolean;
  createdAt: string;
}

// 收藏夹接口
export interface Favorite {
  id: string;
  type: 'greeting' | 'gift';
  contentId: string;
  content: string;
  contactId?: string;
  tags: string[];
  notes?: string;
  createdAt: string;
}

// 祝福语统计接口
export interface GreetingStats {
  totalGenerated: number;
  totalFavorited: number;
  averageRating: number;
  mostUsedStyle: GreetingStyle;
  styleDistribution: Record<GreetingStyle, number>;
  occasionDistribution: Record<GreetingOccasion, number>;
  monthlyTrend: MonthlyGreetingStats[];
}

// 礼物统计接口
export interface GiftStats {
  totalRecommended: number;
  totalSaved: number;
  averageSuitability: number;
  mostRecommendedType: GiftType;
  typeDistribution: Record<GiftType, number>;
  priceRangeDistribution: Record<PriceRange, number>;
}

// 模型使用统计接口
export interface ModelUsage {
  totalCalls: number;
  totalTokens: number;
  averageResponseTime: number;
  providerDistribution: Record<AIProvider, number>;
  costEstimate: number;
}

// 收藏分析接口
export interface FavoriteAnalytics {
  totalFavorites: number;
  greetingFavorites: number;
  giftFavorites: number;
  topTags: string[];
  contactDistribution: Record<string, number>;
}

// 统计分析接口
export interface AnalyticsData {
  greetingStats: GreetingStats;
  giftStats: GiftStats;
  modelUsage: ModelUsage;
  favoriteAnalytics: FavoriteAnalytics;
}

// 定价信息接口
export interface PricingInfo {
  inputTokenPrice: number;
  outputTokenPrice: number;
  currency: string;
}

// AI提供商扩展配置
export interface AIProviderExtendedConfig {
  provider: AIProvider;
  displayName: string;
  supportedModels: string[];
  defaultModel: string;
  requiresApiKey: boolean;
  apiKeyFormat: string;
  supportsStreaming: boolean;
  maxTokensLimit: number;
  pricingInfo?: PricingInfo;
}

// 生成会话接口
export interface GenerationSession {
  id: string;
  contactId: string;
  type: 'greeting' | 'gift';
  occasion: GreetingOccasion;
  iterations: GenerationIteration[];
  currentIteration: number;
  startedAt: string;
  lastActiveAt: string;
  isCompleted: boolean;
}

// 生成迭代接口
export interface GenerationIteration {
  id: string;
  prompt: string;
  response: string;
  rating?: number;
  feedback?: string;
  regenerationReason?: string;
  createdAt: string;
  tokensUsed: number;
  responseTime: number;
}