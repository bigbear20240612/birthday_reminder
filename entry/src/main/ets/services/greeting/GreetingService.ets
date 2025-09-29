/**
 * 祝福语服务
 * 提供祝福语的CRUD操作、AI生成、模板管理等功能
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { relationalStore } from '@kit.ArkData';
import { DatabaseService } from '../storage/DatabaseService';
import { PreferencesService } from '../storage/PreferencesService';
import { 
  Greeting, 
  CreateGreetingParams, 
  UpdateGreetingParams,
  GreetingSearchParams,
  GreetingTemplate,
  GreetingHistory,
  CreateGreetingHistoryParams,
  GreetingStatistics,
  GreetingStyle,
  GreetingOccasion,
  GreetingLanguage,
  AIGreetingRequest,
  AIGreetingResponse,
  GreetingSendRequest,
  GreetingSendResult,
  GreetingExportData,
  ExportedGreeting,
  GreetingMethod,
  GreetingStatus,
  HistoryUpdateData,
  GreetingRatingUpdateData,
  GreetingSortField
} from '../../common/types/GreetingTypes';
import { Contact } from '../../common/types/ContactTypes';
import { ValidationResult, ErrorCode, NotificationMethod } from '../../common/types/CommonTypes';
import { StorageConstants, LogConstants, BusinessConstants } from '../../common/constants/AppConstants';
import { DateUtils } from '../../common/utils/DateUtils';

// 统计项接口
interface StatItem {
  key?: string;
  count: number;
}

// 数据库记录类型
interface DbRecord {
  id: string;
  content: string;
  style: string;
  occasion: string;
  language: string;
  tags: string;
  template_id?: string;
  is_custom: number;
  rating: number;
  usage_count: number;
  last_used_at?: string;
  created_at: string;
  updated_at: string;
}

// 历史记录数据库类型
interface HistoryDbRecord {
  id: string;
  contact_id: string;
  greeting_id: string;
  content: string;
  occasion: string;
  style: string;
  method: string;
  status: string;
  sent_at: string;
  metadata?: string;
  created_at: string;
}

export class GreetingService {
  private static instance: GreetingService;
  private databaseService: DatabaseService;
  private preferencesService: PreferencesService;

  private constructor() {
    this.databaseService = DatabaseService.getInstance();
    this.preferencesService = PreferencesService.getInstance();
  }

  /**
   * 获取单例实例
   */
  static getInstance(): GreetingService {
    if (!GreetingService.instance) {
      GreetingService.instance = new GreetingService();
    }
    return GreetingService.instance;
  }

  /**
   * 创建祝福语
   * @param params 创建参数
   * @returns 创建的祝福语
   */
  async createGreeting(params: CreateGreetingParams): Promise<Greeting> {
    try {
      // 验证数据
      const validationResult = this.validateGreetingParams(params);
      if (!validationResult.isValid) {
        throw new Error(`数据验证失败: ${validationResult.errors.join(', ')}`);
      }

      // 检查祝福语数量限制
      const totalCount = await this.databaseService.count(StorageConstants.TABLE_GREETINGS);
      if (totalCount >= BusinessConstants.MAX_GREETINGS) {
        throw new Error(`祝福语数量已达到上限 ${BusinessConstants.MAX_GREETINGS}`);
      }

      // 创建祝福语对象
      const greeting: Greeting = {
        id: `greeting_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        content: params.content.trim(),
        style: params.style,
        occasion: params.occasion,
        language: params.language || GreetingLanguage.ZH_CN,
        tags: params.tags || [],
        isCustom: params.isCustom !== false, // 默认为自定义
        usageCount: 0,
        rating: 0,
        authorId: undefined,
        isPublic: false,
        metadata: undefined,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      };

      // 转换数据格式用于数据库存储
      const dbData = this.greetingToDbData(greeting);

      // 插入数据库
      await this.databaseService.insert(StorageConstants.TABLE_GREETINGS, this.dbRecordToDbData(dbData));

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting created: ${greeting.id}`);
      return greeting;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create greeting: ${errorMessage}`);
      throw new Error(errorMessage);
    }
  }

  /**
   * 更新祝福语
   * @param params 更新参数
   * @returns 更新后的祝福语
   */
  async updateGreeting(params: UpdateGreetingParams): Promise<Greeting> {
    try {
      // 获取原有祝福语数据
      const existingGreeting: Greeting | null = await this.getGreetingById(params.id);
      if (!existingGreeting) {
        throw new Error('祝福语不存在');
      }

      // 更新祝福语对象
      const updatedGreeting: Greeting = {
        id: existingGreeting.id,
        content: params.content !== undefined ? params.content.trim() : existingGreeting.content,
        style: params.style !== undefined ? params.style : existingGreeting.style,
        occasion: params.occasion !== undefined ? params.occasion : existingGreeting.occasion,
        language: params.language !== undefined ? params.language : existingGreeting.language,
        tags: params.tags !== undefined ? params.tags : existingGreeting.tags,
        isCustom: existingGreeting.isCustom,
        usageCount: existingGreeting.usageCount,
        rating: params.rating !== undefined ? params.rating : existingGreeting.rating,
        authorId: existingGreeting.authorId,
        isPublic: existingGreeting.isPublic,
        metadata: existingGreeting.metadata,
        createdAt: existingGreeting.createdAt,
        updatedAt: new Date().toISOString()
      };

      // 验证更新后的数据
      const validationResult = this.validateGreetingData(updatedGreeting);
      if (!validationResult.isValid) {
        throw new Error(`数据验证失败: ${validationResult.errors.join(', ')}`);
      }

      // 转换数据格式用于数据库存储
      const dbData = this.greetingToDbData(updatedGreeting);

      // 更新数据库
      const rowsAffected = await this.databaseService.update(
        StorageConstants.TABLE_GREETINGS,
        this.dbRecordToDbData(dbData),
        'id = ?',
        [params.id]
      );

      if (rowsAffected === 0) {
        throw new Error('祝福语更新失败');
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting updated: ${params.id}`);
      return updatedGreeting;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update greeting: ${errorMessage}`);
      throw new Error(errorMessage);
    }
  }

  /**
   * 删除祝福语
   * @param greetingId 祝福语ID
   * @returns 是否成功
   */
  async deleteGreeting(greetingId: string): Promise<boolean> {
    try {
      // 检查祝福语是否存在
      const existingGreeting: Greeting | null = await this.getGreetingById(greetingId);
      if (!existingGreeting) {
        throw new Error('祝福语不存在');
      }

      await this.databaseService.executeTransaction(async () => {
        // 删除相关的历史记录
        await this.databaseService.delete(
          StorageConstants.TABLE_GREETING_HISTORY,
          'greeting_id = ?',
          [greetingId]
        );

        // 删除祝福语
        const rowsAffected = await this.databaseService.delete(
          StorageConstants.TABLE_GREETINGS,
          'id = ?',
          [greetingId]
        );

        if (rowsAffected === 0) {
          throw new Error('祝福语删除失败');
        }
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting deleted: ${greetingId}`);
      return true;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete greeting: ${errorMessage}`);
      throw new Error(errorMessage);
    }
  }

  /**
   * 根据ID获取祝福语
   * @param greetingId 祝福语ID
   * @returns 祝福语信息
   */
  async getGreetingById(greetingId: string): Promise<Greeting | null> {
    try {
      const dbData = await this.databaseService.queryFirst(
        StorageConstants.TABLE_GREETINGS,
        'id = ?',
        [greetingId]
      );

      if (!dbData) {
        return null;
      }

      return this.dbDataToGreeting(this.recordToDbRecord(dbData));
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get greeting by ID: ${error}`);
      return null;
    }
  }

  /**
   * 搜索祝福语
   * @param params 搜索参数
   * @returns 搜索结果
   */
  async searchGreetings(params: GreetingSearchParams = {}): Promise<Greeting[]> {
    try {
      let whereClause = '1=1';
      const whereArgs: string[] = [];

      // 关键词搜索
      if (params.keyword && params.keyword.trim() !== '') {
        whereClause += ' AND (content LIKE ? OR tags LIKE ?)';
        const keyword = `%${params.keyword.trim()}%`;
        whereArgs.push(keyword, keyword);
      }

      // 样式筛选
      if (params.style) {
        whereClause += ' AND style = ?';
        whereArgs.push(params.style);
      }

      // 场合筛选
      if (params.occasion) {
        whereClause += ' AND occasion = ?';
        whereArgs.push(params.occasion);
      }

      // 语言筛选
      if (params.language) {
        whereClause += ' AND language = ?';
        whereArgs.push(params.language);
      }

      // 自定义筛选
      if (params.isCustom !== undefined) {
        whereClause += ' AND is_custom = ?';
        whereArgs.push(params.isCustom ? '1' : '0');
      }

      // 标签筛选
      if (params.tags && params.tags.length > 0) {
        const tagConditions = params.tags.map(() => 'tags LIKE ?').join(' OR ');
        whereClause += ` AND (${tagConditions})`;
        params.tags.forEach(tag => {
          whereArgs.push(`%"${tag}"%`);
        });
      }

      // 评分筛选
      if (params.minRating !== undefined) {
        whereClause += ' AND rating >= ?';
        whereArgs.push(params.minRating.toString());
      }

      // 排序
      let orderBy = 'created_at DESC';
      if (params.sortBy) {
        const direction = params.sortOrder === 'asc' ? 'ASC' : 'DESC';
        switch (params.sortBy) {
          case 'content':
            orderBy = `content ${direction}`;
            break;
          case 'usage_count':
            orderBy = `usage_count ${direction}`;
            break;
          case 'rating':
            orderBy = `rating ${direction}`;
            break;
          case 'created_at':
            orderBy = `created_at ${direction}`;
            break;
          default:
            orderBy = `created_at ${direction}`;
        }
      }

      // 分页
      const limit: number = params.pageSize || BusinessConstants.DEFAULT_PAGE_SIZE;
      const offset = params.page ? (params.page - 1) * limit : 0;

      const dbResults = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        undefined,
        whereClause,
        whereArgs,
        orderBy,
        limit,
        offset
      );

      return dbResults.map((dbData: Record<string, relationalStore.ValueType>): Greeting => this.dbDataToGreeting(this.recordToDbRecord(dbData)));
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to search greetings: ${error}`);
      return [];
    }
  }

  /**
   * 获取祝福语统计信息
   * @returns 统计信息
   */
  async getGreetingStatistics(): Promise<GreetingStatistics> {
    try {
      // 总数
      const total = await this.databaseService.count(StorageConstants.TABLE_GREETINGS);

      // 按样式分组统计
      const styleStats = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        ['style', 'COUNT(*) as count'],
        undefined,
        undefined,
        'style'
      );

      // 按场合分组统计
      const occasionStats = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        ['occasion', 'COUNT(*) as count'],
        undefined,
        undefined,
        'occasion'
      );

      // 按语言分组统计
      const languageStats = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        ['language', 'COUNT(*) as count'],
        undefined,
        undefined,
        'language'
      );

      // 自定义vs预设
      const customCount = await this.databaseService.count(StorageConstants.TABLE_GREETINGS, 'is_custom = ?', ['1']);
      const presetCount = total - customCount;

      // 最受欢迎的祝福语（按使用次数）
      const popularGreetings = await this.searchGreetings({
        sortBy: GreetingSortField.USAGE,
        sortOrder: 'desc'
      } as GreetingSearchParams);

      // 最高评分的祝福语
      const topRatedGreetings = await this.searchGreetings({
        sortBy: GreetingSortField.RATING,
        sortOrder: 'desc'
      } as GreetingSearchParams);

      // 平均评分
      const ratingResult = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        ['AVG(rating) as avg_rating']
      );
      const averageRating = ratingResult.length > 0 ? (ratingResult[0].avg_rating as number) || 0 : 0;

      return {
        total,
        totalGenerated: total,
        totalUsed: popularGreetings.reduce((sum, g) => sum + g.usageCount, 0),
        byStyle: this.arrayToRecord(this.recordsToStatItems(styleStats)),
        byOccasion: this.arrayToRecord(this.recordsToStatItems(occasionStats)),
        byLanguage: this.arrayToRecord(this.recordsToStatItems(languageStats)),
        customCount,
        presetCount,
        popularGreetings,
        topRatedGreetings,
        averageRating: Math.round(averageRating * 10) / 10,
        popularStyles: Object.keys(this.arrayToRecord(this.recordsToStatItems(styleStats))),
        popularOccasions: Object.keys(this.arrayToRecord(this.recordsToStatItems(occasionStats))),
        recentActivity: [],
        mostUsedGreetings: popularGreetings
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get greeting statistics: ${error}`);
      
      // 返回默认统计信息
      return {
        total: 0,
        totalGenerated: 0,
        totalUsed: 0,
        byStyle: {},
        byOccasion: {},
        byLanguage: {},
        customCount: 0,
        presetCount: 0,
        popularGreetings: [],
        topRatedGreetings: [],
        averageRating: 0,
        popularStyles: [],
        popularOccasions: [],
        recentActivity: [],
        mostUsedGreetings: []
      };
    }
  }

  /**
   * AI生成祝福语
   * @param request 生成请求
   * @returns 生成结果
   */
  async generateGreeting(request: AIGreetingRequest): Promise<AIGreetingResponse> {
    try {
      // TODO: 集成实际的AI服务
      // 这里提供模拟实现
      const startTime = Date.now();
      const templates = await this.getGreetingTemplates(request.occasion, request.style);
      
      if (templates.length === 0) {
        throw new Error('未找到合适的模板');
      }

      // 随机选择一个模板并进行简单的个性化处理
      const template = templates[Math.floor(Math.random() * templates.length)];
      let generatedContent = template.content;

      // 简单的变量替换
      if (request.contactName) {
        generatedContent = generatedContent.replace(/\{name\}/g, request.contactName);
      }

      if (request.contactRelation) {
        // 根据关系调整称呼
        const relationMap: Record<string, string> = {
          'family': '亲爱的',
          'friend': '好友',
          'colleague': '同事',
          'other': '朋友'
        };
        const prefix = relationMap[request.contactRelation] || '';
        if (prefix) {
          generatedContent = `${prefix}${request.contactName || ''}，${generatedContent}`;
        }
      }

      // 模拟AI生成的多个候选结果
      const candidates = [
        generatedContent,
        // 生成变体
        this.generateVariation(generatedContent, request.style),
        this.generateVariation(generatedContent, request.style)
      ].filter(content => content.length > 0);

      const response: AIGreetingResponse = {
        success: true,
        candidates,
        content: generatedContent,
        confidence: 0.85 + Math.random() * 0.1, // 模拟置信度
        processingTime: Date.now() - startTime,
        tokensUsed: Math.floor(Math.random() * 100) + 50,
        model: 'gpt-3.5-turbo'
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `AI greeting generated for occasion: ${request.occasion}`);
      return response;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate greeting: ${errorMessage}`);
      
      return {
        success: false,
        candidates: [],
        content: '',
        confidence: 0,
        processingTime: 0,
        tokensUsed: 0,
        model: 'error'
      } as AIGreetingResponse;
    }
  }

  /**
   * 获取祝福语模板
   * @param occasion 场合
   * @param style 样式
   * @returns 模板列表
   */
  async getGreetingTemplates(occasion?: GreetingOccasion, style?: GreetingStyle): Promise<GreetingTemplate[]> {
    try {
      // 从预设模板中获取
      const presetTemplates = this.getPresetTemplates();
      
      let filteredTemplates = presetTemplates;

      if (occasion) {
        filteredTemplates = filteredTemplates.filter(template => template.occasion === occasion);
      }

      if (style) {
        filteredTemplates = filteredTemplates.filter(template => template.style === style);
      }

      return filteredTemplates;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get greeting templates: ${error}`);
      return [];
    }
  }

  /**
   * 创建祝福语历史记录
   * @param params 创建参数
   * @returns 历史记录
   */
  async createGreetingHistory(params: CreateGreetingHistoryParams): Promise<GreetingHistory> {
    try {
      const history: GreetingHistory = {
        id: `history_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`,
        contactId: params.contactId,
        greetingId: params.greetingId,
        content: params.content,
        occasion: params.occasion,
        style: params.style,
        method: params.method,
        status: params.status,
        sentAt: params.sentAt,
        metadata: params.metadata,
        createdAt: new Date().toISOString()
      };

      // 转换数据格式用于数据库存储
      const dbData = this.greetingHistoryToDbData(history);

      // 插入数据库
      await this.databaseService.insert(StorageConstants.TABLE_GREETING_HISTORY, this.historyDbRecordToDbData(dbData));

      // 如果关联了祝福语，增加使用次数
      if (params.greetingId) {
        await this.incrementGreetingUsage(params.greetingId);
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting history created: ${history.id}`);
      return history;
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create greeting history: ${errorMessage}`);
      throw new Error(errorMessage);
    }
  }

  /**
   * 获取祝福语历史记录
   * @param contactId 联系人ID
   * @param limit 限制数量
   * @returns 历史记录列表
   */
  async getGreetingHistory(contactId: string, limit: number = 50): Promise<GreetingHistory[]> {
    try {
      const dbResults = await this.databaseService.query(
        StorageConstants.TABLE_GREETING_HISTORY,
        undefined,
        'contact_id = ?',
        [contactId],
        'created_at DESC',
        limit
      );

      return dbResults.map(dbData => this.dbDataToGreetingHistory(this.recordToHistoryDbRecord(dbData)));
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get greeting history: ${error}`);
      return [];
    }
  }

  /**
   * 发送祝福语
   * @param request 发送请求
   * @returns 发送结果
   */
  async sendGreeting(request: GreetingSendRequest): Promise<GreetingSendResult> {
    try {
      // 创建历史记录
      const history = await this.createGreetingHistory({
        contactId: request.contactId,
        greetingId: request.greetingId,
        content: request.content,
        occasion: request.occasion,
        style: request.style,
        method: this.convertNotificationMethodToGreetingMethod(request.method),
        status: this.convertStringToGreetingStatus('sending')
      });

      // TODO: 实际的发送逻辑（短信、邮件等）
      // 这里提供模拟实现
      const success = Math.random() > 0.1; // 90%成功率

      if (success) {
        // 更新历史记录为已发送
        const updateData = {
          status: 'sent',
          sent_at: new Date().toISOString()
        } as HistoryUpdateData;
        
        await this.databaseService.update(
          StorageConstants.TABLE_GREETING_HISTORY,
          this.historyUpdateDataToDbData(updateData),
          'id = ?',
          [history.id]
        );

        return {
          success: true,
          historyId: history.id,
          sentAt: new Date().toISOString()
        } as GreetingSendResult;
      } else {
        // 更新历史记录为发送失败
        const failUpdateData = { status: 'failed' } as HistoryUpdateData;
        
        await this.databaseService.update(
          StorageConstants.TABLE_GREETING_HISTORY,
          this.historyUpdateDataToDbData(failUpdateData),
          'id = ?',
          [history.id]
        );

        return {
          success: false,
          historyId: history.id,
          error: '发送失败，请稍后重试'
        } as GreetingSendResult;
      }
    } catch (error) {
      const errorMessage = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to send greeting: ${errorMessage}`);
      
      return {
        success: false,
        error: errorMessage
      } as GreetingSendResult;
    }
  }

  /**
   * 评分祝福语
   * @param greetingId 祝福语ID
   * @param rating 评分
   * @returns 是否成功
   */
  async rateGreeting(greetingId: string, rating: number): Promise<boolean> {
    try {
      if (rating < 0 || rating > 5) {
        throw new Error('评分必须在0-5之间');
      }

      const updateData = {
        rating,
        updated_at: new Date().toISOString()
      } as GreetingRatingUpdateData;

      const rowsAffected = await this.databaseService.update(
        StorageConstants.TABLE_GREETINGS,
        this.dbRecordToDbData({
          id: greetingId,
          rating: updateData.rating,
          updated_at: updateData.updated_at,
          content: '',
          style: '',
          occasion: '',
          language: '',
          tags: '',
          is_custom: 0,
          usage_count: 0,
          last_used_at: '',
          created_at: ''
        }),
        'id = ?',
        [greetingId]
      );

      return rowsAffected > 0;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to rate greeting: ${error}`);
      return false;
    }
  }

  /**
   * 导出祝福语数据
   * @param greetingIds 要导出的祝福语ID数组（可选，不提供则导出全部）
   * @returns 导出数据
   */
  async exportGreetings(greetingIds?: string[]): Promise<ExportedGreeting[]> {
    try {
      let greetings: Greeting[];

      if (greetingIds && greetingIds.length > 0) {
        // 导出指定祝福语
        greetings = [];
        for (const id of greetingIds) {
          const greeting = await this.getGreetingById(id);
          if (greeting) {
            greetings.push(greeting);
          }
        }
      } else {
        // 导出所有祝福语
        greetings = await this.searchGreetings({
          pageSize: BusinessConstants.MAX_EXPORT_RECORDS
        } as GreetingSearchParams);
      }

      const exportData: ExportedGreeting[] = greetings.map((greeting: Greeting): ExportedGreeting => ({
        id: greeting.id,
        content: greeting.content,
        style: greeting.style,
        occasion: greeting.occasion,
        language: greeting.language,
        tags: greeting.tags || [],
        isCustom: greeting.isCustom,
        usageCount: greeting.usageCount,
        rating: greeting.rating,
        createdAt: greeting.createdAt
      }));

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Exported ${exportData.length} greetings`);
      return exportData;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to export greetings: ${error}`);
      return [];
    }
  }

  // 私有辅助方法

  /**
   * 验证祝福语参数
   * @param params 创建参数
   * @returns 验证结果
   */
  private validateGreetingParams(params: CreateGreetingParams): ValidationResult {
    const errors: string[] = [];

    if (!params.content || params.content.trim() === '') {
      errors.push('祝福语内容不能为空');
    } else if (params.content.trim().length > BusinessConstants.MAX_GREETING_LENGTH) {
      errors.push(`祝福语内容长度不能超过${BusinessConstants.MAX_GREETING_LENGTH}个字符`);
    }

    if (!params.style) {
      errors.push('祝福语样式不能为空');
    }

    if (!params.occasion) {
      errors.push('祝福语场合不能为空');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * 验证祝福语数据
   * @param greeting 祝福语对象
   * @returns 验证结果
   */
  private validateGreetingData(greeting: Greeting): ValidationResult {
    const errors: string[] = [];

    if (!greeting.content || greeting.content.trim() === '') {
      errors.push('祝福语内容不能为空');
    }

    if (!greeting.style) {
      errors.push('祝福语样式不能为空');
    }

    if (!greeting.occasion) {
      errors.push('祝福语场合不能为空');
    }

    if (greeting.rating < 0 || greeting.rating > 5) {
      errors.push('评分必须在0-5之间');
    }

    return {
      isValid: errors.length === 0,
      errors
    };
  }

  /**
   * 将祝福语对象转换为数据库数据格式
   * @param greeting 祝福语对象
   * @returns 数据库数据格式
   */
  private dbRecordToDbData(dbData: DbRecord): Record<string, relationalStore.ValueType> {
    const result: Record<string, relationalStore.ValueType> = {};
    
    // 手动映射所有字段，避免使用for...in和Object.prototype.hasOwnProperty.call
    if (dbData.id !== undefined) result['id'] = dbData.id;
    if (dbData.content !== undefined) result['content'] = dbData.content;
    if (dbData.style !== undefined) result['style'] = dbData.style;
    if (dbData.occasion !== undefined) result['occasion'] = dbData.occasion;
    if (dbData.language !== undefined) result['language'] = dbData.language;
    if (dbData.tags !== undefined) result['tags'] = dbData.tags;
    if (dbData.is_custom !== undefined) result['isCustom'] = dbData.is_custom;
    if (dbData.usage_count !== undefined) result['usageCount'] = dbData.usage_count;
    if (dbData.rating !== undefined) result['rating'] = dbData.rating;
    if (dbData.created_at !== undefined) result['createdAt'] = dbData.created_at;
    if (dbData.updated_at !== undefined) result['updatedAt'] = dbData.updated_at;
    
    return result;
  }

  /**
   * 将HistoryDbRecord转换为数据库数据格式
   * @param dbData HistoryDbRecord数据
   * @returns 数据库数据格式
   */
  private historyDbRecordToDbData(dbData: HistoryDbRecord): Record<string, relationalStore.ValueType> {
    const result: Record<string, relationalStore.ValueType> = {};
    
    // 手动映射所有字段，避免使用for...in和Object.prototype.hasOwnProperty.call
    if (dbData.id !== undefined) result['id'] = dbData.id;
    if (dbData.contact_id !== undefined) result['contact_id'] = dbData.contact_id;
    if (dbData.greeting_id !== undefined) result['greeting_id'] = dbData.greeting_id;
    if (dbData.content !== undefined) result['content'] = dbData.content;
    if (dbData.occasion !== undefined) result['occasion'] = dbData.occasion;
    if (dbData.style !== undefined) result['style'] = dbData.style;
    if (dbData.method !== undefined) result['method'] = dbData.method;
    if (dbData.status !== undefined) result['status'] = dbData.status;
    if (dbData.sent_at !== undefined) result['sent_at'] = dbData.sent_at;
    if (dbData.metadata !== undefined) result['metadata'] = dbData.metadata;
    if (dbData.created_at !== undefined) result['createdAt'] = dbData.created_at;
    
    return result;
  }

  private greetingToDbData(greeting: Greeting): DbRecord {
    return {
      id: greeting.id,
      content: greeting.content,
      style: greeting.style,
      occasion: greeting.occasion,
      language: greeting.language,
      tags: JSON.stringify(greeting.tags),
      is_custom: greeting.isCustom ? 1 : 0,
      usage_count: greeting.usageCount,
      rating: greeting.rating,
      created_at: greeting.createdAt,
      updated_at: greeting.updatedAt || greeting.createdAt
    };
  }

  /**
   * 将数据库数据格式转换为祝福语对象
   * @param dbData 数据库数据
   * @returns 祝福语对象
   */
  private dbDataToGreeting(dbData: DbRecord): Greeting {
    return {
      id: dbData.id,
      content: dbData.content,
      style: this.convertStringToGreetingStyle(dbData.style),
      occasion: this.convertStringToGreetingOccasion(dbData.occasion),
      language: this.convertStringToGreetingLanguage(dbData.language),
      tags: dbData.tags ? JSON.parse(dbData.tags) : [],
      isCustom: dbData.is_custom === 1,
      usageCount: dbData.usage_count,
      rating: dbData.rating,
      authorId: undefined,
      isPublic: false,
      metadata: undefined,
      createdAt: dbData.created_at,
      updatedAt: dbData.updated_at
    };
  }

  /**
   * 将祝福语历史记录对象转换为数据库数据格式
   * @param history 祝福语历史记录对象
   * @returns 数据库数据格式
   */
  private greetingHistoryToDbData(history: GreetingHistory): HistoryDbRecord {
    return {
      id: history.id,
      contact_id: history.contactId,
      greeting_id: history.greetingId || '',
      content: history.content,
      occasion: history.occasion,
      style: history.style,
      method: history.method,
      status: history.status,
      sent_at: history.sentAt || '',
      metadata: history.metadata ? JSON.stringify(history.metadata) : undefined,
      created_at: history.createdAt
    };
  }

  /**
   * 将数据库数据格式转换为祝福语历史记录对象
   * @param dbData 数据库数据
   * @returns 祝福语历史记录对象
   */
  private dbDataToGreetingHistory(dbData: HistoryDbRecord): GreetingHistory {
    return {
      id: dbData.id,
      contactId: dbData.contact_id,
      greetingId: dbData.greeting_id,
      content: dbData.content,
      occasion: this.convertStringToGreetingOccasion(dbData.occasion),
      style: this.convertStringToGreetingStyle(dbData.style),
      method: this.convertStringToGreetingMethod(dbData.method),
      status: this.convertStringToGreetingStatus(dbData.status),
      sentAt: dbData.sent_at,
      metadata: dbData.metadata ? JSON.parse(dbData.metadata) : undefined,
      createdAt: dbData.created_at || ''
    };
  }

  /**
   * 将统计结果数组转换为记录对象
   * @param stats 统计结果数组
   * @returns 记录对象
   */
  private arrayToRecord(stats: StatItem[]): Record<string, number> {
    const result: Record<string, number> = {};
    stats.forEach(item => {
      if (item.key !== undefined) {
        result[item.key] = item.count;
      }
    });
    return result;
  }

  /**
   * 增加祝福语使用次数
   * @param greetingId 祝福语ID
   */
  private async incrementGreetingUsage(greetingId: string): Promise<void> {
    try {
      await this.databaseService.executeSql(
        `UPDATE ${StorageConstants.TABLE_GREETINGS} SET usage_count = usage_count + 1, updated_at = ? WHERE id = ?`,
        [new Date().toISOString(), greetingId]
      );
    } catch (error) {
      hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to increment greeting usage: ${error}`);
    }
  }

  /**
   * 生成祝福语变体
   * @param original 原始祝福语
   * @param style 样式
   * @returns 变体祝福语
   */
  private generateVariation(original: string, style: GreetingStyle): string {
    // 简单的变体生成逻辑
    let styleWords: string[] = [];
    
    switch (style) {
      case GreetingStyle.WARM:
        styleWords = ['温馨', '亲切', '暖心'];
        break;
      case GreetingStyle.FORMAL:
        styleWords = ['诚挚', '恭敬', '正式'];
        break;
      case GreetingStyle.HUMOROUS:
        styleWords = ['幽默', '轻松', '诙谐'];
        break;
      case GreetingStyle.POETIC:
        styleWords = ['诗意', '优美', '文雅'];
        break;
      case GreetingStyle.SIMPLE:
        styleWords = ['简洁', '朴素', '真诚'];
        break;
      default:
        styleWords = ['真诚'];
    }

    const randomWord = styleWords[Math.floor(Math.random() * styleWords.length)];

    // 简单的变体处理
    return original.replace(/祝/, `${randomWord}地祝`).substring(0, BusinessConstants.MAX_GREETING_LENGTH);
  }

  /**
   * 获取预设模板
   * @returns 预设模板列表
   */
  private getPresetTemplates(): GreetingTemplate[] {
    const templates: GreetingTemplate[] = [
      // 生日祝福模板
      {
        id: 'birthday_warm_1',
        name: '温馨生日祝福',
        content: '祝{name}生日快乐，愿你的每一天都充满快乐和阳光！',
        style: GreetingStyle.WARM,
        occasion: GreetingOccasion.BIRTHDAY,
        variables: [],
        isSystem: true,
        usage: 0,
        rating: 0,
        tags: ['生日', '温馨']
      },
      {
        id: 'birthday_formal_1',
        name: '正式生日祝福',
        content: '在你的生日之际，向你致以最诚挚的祝福，祝生日快乐，工作顺利！',
        style: GreetingStyle.FORMAL,
        occasion: GreetingOccasion.BIRTHDAY,
        variables: [],
        isSystem: true,
        usage: 0,
        rating: 0,
        tags: ['生日', '正式']
      },
      // 节日祝福模板
      {
        id: 'holiday_warm_1',
        name: '温馨节日祝福',
        content: '节日快乐！愿你和家人度过一个温馨美好的假期！',
        style: GreetingStyle.WARM,
        occasion: GreetingOccasion.HOLIDAY,
        variables: [],
        isSystem: true,
        usage: 0,
        rating: 0,
        tags: ['节日', '温馨']
      }
    ];
    
    return templates;
  }

  /**
   * 将NotificationMethod转换为GreetingMethod
   */
  private convertNotificationMethodToGreetingMethod(method: NotificationMethod): GreetingMethod {
    switch (method) {
      case NotificationMethod.SMS:
        return GreetingMethod.MESSAGE;
      case NotificationMethod.EMAIL:
        return GreetingMethod.EMAIL;
      case NotificationMethod.PUSH:
        return GreetingMethod.COPY;
      default:
        return GreetingMethod.COPY;
    }
  }

  /**
   * 将字符串转换为GreetingStatus
   */
  private convertStringToGreetingStatus(status: string): GreetingStatus {
    switch (status) {
      case 'draft':
        return GreetingStatus.DRAFT;
      case 'sent':
        return GreetingStatus.SENT;
      case 'delivered':
        return GreetingStatus.DELIVERED;
      case 'read':
        return GreetingStatus.READ;
      case 'failed':
        return GreetingStatus.FAILED;
      case 'sending':
        return GreetingStatus.SENT; // 将sending映射到SENT
      default:
        return GreetingStatus.DRAFT;
    }
  }

  /**
   * 将字符串转换为GreetingStyle
   */
  private convertStringToGreetingStyle(style: string): GreetingStyle {
    switch (style) {
      case 'warm':
        return GreetingStyle.WARM;
      case 'formal':
        return GreetingStyle.FORMAL;
      case 'humorous':
        return GreetingStyle.HUMOROUS;
      case 'poetic':
        return GreetingStyle.POETIC;
      case 'simple':
        return GreetingStyle.SIMPLE;
      default:
        return GreetingStyle.SIMPLE;
    }
  }

  /**
   * 将字符串转换为GreetingOccasion
   */
  private convertStringToGreetingOccasion(occasion: string): GreetingOccasion {
    switch (occasion) {
      case 'birthday':
        return GreetingOccasion.BIRTHDAY;
      case 'anniversary':
        return GreetingOccasion.ANNIVERSARY;
      case 'holiday':
        return GreetingOccasion.HOLIDAY;
      case 'new_year':
        return GreetingOccasion.NEW_YEAR;
      case 'spring_festival':
        return GreetingOccasion.SPRING_FESTIVAL;
      case 'valentine':
        return GreetingOccasion.VALENTINE;
      case 'mother_day':
        return GreetingOccasion.MOTHER_DAY;
      case 'father_day':
        return GreetingOccasion.FATHER_DAY;
      case 'christmas':
        return GreetingOccasion.CHRISTMAS;
      case 'graduation':
        return GreetingOccasion.GRADUATION;
      case 'wedding':
        return GreetingOccasion.WEDDING;
      case 'other':
        return GreetingOccasion.OTHER;
      case 'custom':
        return GreetingOccasion.CUSTOM;
      default:
        return GreetingOccasion.OTHER;
    }
  }

  /**
   * 将字符串转换为GreetingLanguage
   */
  private convertStringToGreetingLanguage(language: string): GreetingLanguage {
    switch (language) {
      case 'zh_CN':
        return GreetingLanguage.ZH_CN;
      case 'en_US':
        return GreetingLanguage.EN_US;
      default:
        return GreetingLanguage.ZH_CN;
    }
  }

  /**
   * 将字符串转换为GreetingMethod
   */
  private convertStringToGreetingMethod(method: string): GreetingMethod {
    switch (method) {
      case 'copy':
        return GreetingMethod.COPY;
      case 'share':
        return GreetingMethod.SHARE;
      case 'message':
        return GreetingMethod.MESSAGE;
      case 'wechat':
        return GreetingMethod.WECHAT;
      case 'email':
        return GreetingMethod.EMAIL;
      case 'call':
        return GreetingMethod.CALL;
      default:
        return GreetingMethod.COPY;
    }
  }

  /**
   * 将Record<string, relationalStore.ValueType>转换为DbRecord
   */
  private recordToDbRecord(record: Record<string, relationalStore.ValueType>): DbRecord {
    const dbRecord = {
      id: record['id'] as string,
      content: record['content'] as string,
      style: record['style'] as string,
      occasion: record['occasion'] as string,
      language: record['language'] as string,
      tags: record['tags'] as string,
      is_custom: record['is_custom'] as number,
      usage_count: record['usage_count'] as number,
      rating: record['rating'] as number,
      created_at: record['created_at'] as string,
      updated_at: record['updated_at'] as string
    } as DbRecord;

    // 可选字段
    if (record['template_id'] !== undefined) {
      dbRecord.template_id = record['template_id'] as string;
    }
    if (record['last_used_at'] !== undefined) {
      dbRecord.last_used_at = record['last_used_at'] as string;
    }

    return dbRecord;
  }

  /**
   * 将Record<string, relationalStore.ValueType>转换为HistoryDbRecord
   */
  private recordToHistoryDbRecord(record: Record<string, relationalStore.ValueType>): HistoryDbRecord {
    const historyRecord = {
      id: record['id'] as string,
      contact_id: record['contact_id'] as string,
      greeting_id: record['greeting_id'] as string,
      content: record['content'] as string,
      occasion: record['occasion'] as string,
      style: record['style'] as string,
      method: record['method'] as string,
      status: record['status'] as string,
      sent_at: record['sent_at'] as string,
      created_at: record['created_at'] as string
    } as HistoryDbRecord;

    // 可选字段
    if (record['metadata'] !== undefined) {
      historyRecord.metadata = record['metadata'] as string;
    }

    return historyRecord;
  }

  /**
   * 将数据库查询结果转换为StatItem数组
   */
  private recordsToStatItems(records: Record<string, relationalStore.ValueType>[]): StatItem[] {
    return records.map(record => {
      const statItem: StatItem = {
        count: record.count as number || 0
      };

      // 可选字段
      const key = (record.style || record.occasion || record.language || 'unknown') as string;
      if (key && key !== 'unknown') {
        statItem.key = key;
      }

      return statItem;
    });
  }

  /**
   * 将HistoryUpdateData转换为数据库格式
   */
  private historyUpdateDataToDbData(updateData: HistoryUpdateData): Record<string, relationalStore.ValueType> {
    const result: Record<string, relationalStore.ValueType> = {};
    
    if (updateData.status !== undefined) result['status'] = updateData.status;
    if (updateData.sent_at !== undefined) result['sent_at'] = updateData.sent_at;
    if (updateData.metadata !== undefined) result['metadata'] = updateData.metadata;
    if (updateData.updated_at !== undefined) result['updatedAt'] = updateData.updated_at;
    
    return result;
  }
}