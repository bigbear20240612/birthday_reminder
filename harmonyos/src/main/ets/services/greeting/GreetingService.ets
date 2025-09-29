/**
 * 祝福语服务
 * 提供祝福语的CRUD操作、AI生成、模板管理等功能
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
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
  GreetingExportData
} from '../../common/types/GreetingTypes';
import { Contact } from '../../common/types/ContactTypes';
import { ValidationResult, ErrorCode } from '../../common/types/CommonTypes';
import { StorageConstants, LogConstants, BusinessConstants } from '../../common/constants/AppConstants';
import { DateUtils } from '../../common/utils/DateUtils';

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
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      };

      // 转换数据格式用于数据库存储
      const dbData = this.greetingToDbData(greeting);

      // 插入数据库
      await this.databaseService.insert(StorageConstants.TABLE_GREETINGS, dbData);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting created: ${greeting.id}`);
      return greeting;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create greeting: ${businessError.message}`);
      throw businessError;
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
      const existingGreeting = await this.getGreetingById(params.id);
      if (!existingGreeting) {
        throw new Error('祝福语不存在');
      }

      // 更新祝福语对象
      const updatedGreeting: Greeting = {
        ...existingGreeting,
        content: params.content !== undefined ? params.content.trim() : existingGreeting.content,
        style: params.style !== undefined ? params.style : existingGreeting.style,
        occasion: params.occasion !== undefined ? params.occasion : existingGreeting.occasion,
        language: params.language !== undefined ? params.language : existingGreeting.language,
        tags: params.tags !== undefined ? params.tags : existingGreeting.tags,
        rating: params.rating !== undefined ? params.rating : existingGreeting.rating,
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
        dbData,
        'id = ?',
        [params.id]
      );

      if (rowsAffected === 0) {
        throw new Error('祝福语更新失败');
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting updated: ${params.id}`);
      return updatedGreeting;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update greeting: ${businessError.message}`);
      throw businessError;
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
      const existingGreeting = await this.getGreetingById(greetingId);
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
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to delete greeting: ${businessError.message}`);
      throw businessError;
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

      return this.dbDataToGreeting(dbData);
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
      const limit = params.pageSize || BusinessConstants.DEFAULT_PAGE_SIZE;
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

      return dbResults.map(dbData => this.dbDataToGreeting(dbData));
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
        sortBy: 'usage_count',
        sortOrder: 'desc',
        pageSize: 10
      });

      // 最高评分的祝福语
      const topRatedGreetings = await this.searchGreetings({
        sortBy: 'rating',
        sortOrder: 'desc',
        pageSize: 10
      });

      // 平均评分
      const ratingResult = await this.databaseService.query(
        StorageConstants.TABLE_GREETINGS,
        ['AVG(rating) as avg_rating']
      );
      const averageRating = ratingResult.length > 0 ? (ratingResult[0].avg_rating as number) || 0 : 0;

      return {
        total,
        byStyle: this.arrayToRecord(styleStats),
        byOccasion: this.arrayToRecord(occasionStats),
        byLanguage: this.arrayToRecord(languageStats),
        customCount,
        presetCount,
        popularGreetings,
        topRatedGreetings,
        averageRating: Math.round(averageRating * 10) / 10
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get greeting statistics: ${error}`);
      
      // 返回默认统计信息
      return {
        total: 0,
        byStyle: {},
        byOccasion: {},
        byLanguage: {},
        customCount: 0,
        presetCount: 0,
        popularGreetings: [],
        topRatedGreetings: [],
        averageRating: 0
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
        confidence: 0.85 + Math.random() * 0.1, // 模拟置信度
        templateUsed: template.id,
        generatedAt: new Date().toISOString()
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `AI greeting generated for occasion: ${request.occasion}`);
      return response;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate greeting: ${businessError.message}`);
      
      return {
        success: false,
        candidates: [],
        confidence: 0,
        error: businessError.message,
        generatedAt: new Date().toISOString()
      };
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
        status: params.status || 'draft',
        sentAt: params.sentAt,
        metadata: params.metadata,
        createdAt: new Date().toISOString()
      };

      // 转换数据格式用于数据库存储
      const dbData = this.greetingHistoryToDbData(history);

      // 插入数据库
      await this.databaseService.insert(StorageConstants.TABLE_GREETING_HISTORY, dbData);

      // 如果关联了祝福语，增加使用次数
      if (params.greetingId) {
        await this.incrementGreetingUsage(params.greetingId);
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting history created: ${history.id}`);
      return history;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create greeting history: ${businessError.message}`);
      throw businessError;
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

      return dbResults.map(dbData => this.dbDataToGreetingHistory(dbData));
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
        method: request.method,
        status: 'sending'
      });

      // TODO: 实际的发送逻辑（短信、邮件等）
      // 这里提供模拟实现
      const success = Math.random() > 0.1; // 90%成功率

      if (success) {
        // 更新历史记录为已发送
        await this.databaseService.update(
          StorageConstants.TABLE_GREETING_HISTORY,
          {
            status: 'sent',
            sent_at: new Date().toISOString()
          },
          'id = ?',
          [history.id]
        );

        return {
          success: true,
          historyId: history.id,
          sentAt: new Date().toISOString()
        };
      } else {
        // 更新历史记录为发送失败
        await this.databaseService.update(
          StorageConstants.TABLE_GREETING_HISTORY,
          { status: 'failed' },
          'id = ?',
          [history.id]
        );

        return {
          success: false,
          historyId: history.id,
          error: '发送失败，请稍后重试'
        };
      }
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to send greeting: ${businessError.message}`);
      
      return {
        success: false,
        error: businessError.message
      };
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

      const rowsAffected = await this.databaseService.update(
        StorageConstants.TABLE_GREETINGS,
        {
          rating,
          updated_at: new Date().toISOString()
        },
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
  async exportGreetings(greetingIds?: string[]): Promise<GreetingExportData[]> {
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
        });
      }

      const exportData: GreetingExportData[] = greetings.map(greeting => ({
        id: greeting.id,
        content: greeting.content,
        style: greeting.style,
        occasion: greeting.occasion,
        language: greeting.language,
        tags: greeting.tags,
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
  private greetingToDbData(greeting: Greeting): Record<string, any> {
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
      updated_at: greeting.updatedAt
    };
  }

  /**
   * 将数据库数据格式转换为祝福语对象
   * @param dbData 数据库数据
   * @returns 祝福语对象
   */
  private dbDataToGreeting(dbData: Record<string, any>): Greeting {
    return {
      id: dbData.id,
      content: dbData.content,
      style: dbData.style,
      occasion: dbData.occasion,
      language: dbData.language,
      tags: dbData.tags ? JSON.parse(dbData.tags) : [],
      isCustom: dbData.is_custom === 1,
      usageCount: dbData.usage_count,
      rating: dbData.rating,
      createdAt: dbData.created_at,
      updatedAt: dbData.updated_at
    };
  }

  /**
   * 将祝福语历史记录对象转换为数据库数据格式
   * @param history 祝福语历史记录对象
   * @returns 数据库数据格式
   */
  private greetingHistoryToDbData(history: GreetingHistory): Record<string, any> {
    return {
      id: history.id,
      contact_id: history.contactId,
      greeting_id: history.greetingId,
      content: history.content,
      occasion: history.occasion,
      style: history.style,
      method: history.method,
      status: history.status,
      sent_at: history.sentAt,
      metadata: history.metadata ? JSON.stringify(history.metadata) : undefined,
      created_at: history.createdAt
    };
  }

  /**
   * 将数据库数据格式转换为祝福语历史记录对象
   * @param dbData 数据库数据
   * @returns 祝福语历史记录对象
   */
  private dbDataToGreetingHistory(dbData: Record<string, any>): GreetingHistory {
    return {
      id: dbData.id,
      contactId: dbData.contact_id,
      greetingId: dbData.greeting_id,
      content: dbData.content,
      occasion: dbData.occasion,
      style: dbData.style,
      method: dbData.method,
      status: dbData.status,
      sentAt: dbData.sent_at,
      metadata: dbData.metadata ? JSON.parse(dbData.metadata) : undefined,
      createdAt: dbData.created_at
    };
  }

  /**
   * 将统计结果数组转换为记录对象
   * @param stats 统计结果数组
   * @returns 记录对象
   */
  private arrayToRecord(stats: Array<{ [key: string]: any }>): Record<string, number> {
    const result: Record<string, number> = {};
    stats.forEach(item => {
      const key = Object.keys(item).find(k => k !== 'count');
      if (key && item[key]) {
        result[item[key]] = item.count;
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
    const variations: Record<string, string[]> = {
      [GreetingStyle.WARM]: ['温馨', '亲切', '暖心'],
      [GreetingStyle.FORMAL]: ['诚挚', '恭敬', '正式'],
      [GreetingStyle.HUMOROUS]: ['幽默', '轻松', '诙谐'],
      [GreetingStyle.POETIC]: ['诗意', '优美', '文雅'],
      [GreetingStyle.SIMPLE]: ['简洁', '朴素', '真诚']
    };

    const styleWords = variations[style] || ['真诚'];
    const randomWord = styleWords[Math.floor(Math.random() * styleWords.length)];

    // 简单的变体处理
    return original.replace(/祝/, `${randomWord}地祝`).substring(0, BusinessConstants.MAX_GREETING_LENGTH);
  }

  /**
   * 获取预设模板
   * @returns 预设模板列表
   */
  private getPresetTemplates(): GreetingTemplate[] {
    return [
      // 生日祝福模板
      {
        id: 'birthday_warm_1',
        content: '祝{name}生日快乐，愿你的每一天都充满快乐和阳光！',
        style: GreetingStyle.WARM,
        occasion: GreetingOccasion.BIRTHDAY,
        language: GreetingLanguage.ZH_CN,
        variables: ['name']
      },
      {
        id: 'birthday_formal_1',
        content: '在你的生日之际，向你致以最诚挚的祝福，祝生日快乐，工作顺利！',
        style: GreetingStyle.FORMAL,
        occasion: GreetingOccasion.BIRTHDAY,
        language: GreetingLanguage.ZH_CN,
        variables: []
      },
      // 节日祝福模板
      {
        id: 'holiday_warm_1',
        content: '节日快乐！愿你和家人度过一个温馨美好的假期！',
        style: GreetingStyle.WARM,
        occasion: GreetingOccasion.HOLIDAY,
        language: GreetingLanguage.ZH_CN,
        variables: []
      },
      // 其他模板...
    ];
  }
}