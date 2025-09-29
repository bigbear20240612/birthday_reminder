/**
 * 智能推荐引擎
 * 提供基于机器学习的个性化推荐功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { ContactService } from '../data/ContactService';
import { LogConstants, StorageKeys } from '../../common/constants/AppConstants';

/**
 * 推荐类型枚举
 */
export enum RecommendationType {
  GREETING = 'greeting',           // 祝福语推荐
  GIFT = 'gift',                  // 礼物推荐  
  ACTIVITY = 'activity',          // 活动推荐
  CONTACT = 'contact',            // 联系人推荐
  REMINDER = 'reminder',          // 提醒推荐
  THEME = 'theme',               // 主题推荐
  TEMPLATE = 'template'          // 模板推荐
}

/**
 * 推荐项接口
 */
export interface RecommendationItem {
  id: string;
  type: RecommendationType;
  title: string;
  description: string;
  confidence: number;          // 推荐置信度 (0-1)
  priority: number;            // 优先级 (1-10)
  metadata: Record<string, string | number | boolean>;
  tags: string[];
  imageUrl?: string;
  price?: number;
  rating?: number;
  createdAt: string;
  expiresAt?: string;
}

/**
 * 推荐上下文接口
 */
export interface RecommendationContext {
  userId: string;
  contactId?: string;
  occasion: string;            // 场合 (birthday, anniversary, etc.)
  relationship: string;        // 关系类型
  age: number;
  gender?: string;
  interests: string[];
  budget?: number;
  location?: string;
  weather?: string;
  timeOfDay: string;
  season: string;
  culturalBackground?: string;
  personalityTraits: string[];
}

/**
 * 用户行为数据接口
 */
export interface UserBehaviorData {
  userId: string;
  actions: UserAction[];
  preferences: UserPreferences;
  interactions: InteractionHistory[];
  demographics: UserDemographics;
  contextualFactors: ContextualFactors;
}

/**
 * 用户动作接口
 */
export interface UserAction {
  id: string;
  type: ActionType;
  targetId: string;           // 操作对象ID
  timestamp: string;
  duration?: number;          // 操作持续时间
  rating?: number;           // 用户评分
  context: Record<string, string | number | boolean>;
}

/**
 * 动作类型枚举
 */
export enum ActionType {
  VIEW = 'view',
  LIKE = 'like',
  SHARE = 'share',
  PURCHASE = 'purchase',
  SAVE = 'save',
  CLICK = 'click',
  SEARCH = 'search',
  RATING = 'rating',
  COMMENT = 'comment',
  BOOKMARK = 'bookmark'
}

/**
 * 用户偏好接口
 */
export interface UserPreferences {
  categories: CategoryPreference[];
  priceRange: PriceRange;
  brands: string[];
  styles: string[];
  colors: string[];
  occasions: string[];
  languages: string[];
  themes: string[];
}

/**
 * 类别偏好接口
 */
export interface CategoryPreference {
  category: string;
  weight: number;             // 偏好权重 (0-1)
  subcategories: string[];
}

/**
 * 价格区间接口
 */
export interface PriceRange {
  min: number;
  max: number;
  preferred: number;
}

/**
 * 交互历史接口
 */
export interface InteractionHistory {
  itemId: string;
  type: RecommendationType;
  interactions: UserAction[];
  totalEngagementTime: number;
  lastInteraction: string;
  satisfaction: number;       // 满意度评分
}

/**
 * 用户画像接口
 */
export interface UserDemographics {
  age: number;
  gender?: string;
  location: string;
  occupation?: string;
  educationLevel?: string;
  incomeLevel?: string;
  maritalStatus?: string;
  hasChildren?: boolean;
  interests: string[];
  hobbies: string[];
}

/**
 * 上下文因子接口
 */
export interface ContextualFactors {
  currentSeason: string;
  currentWeather: string;
  timeOfDay: string;
  dayOfWeek: string;
  isHoliday: boolean;
  culturalEvents: string[];
  trendingTopics: string[];
  socialContext: string[];
}

/**
 * 推荐算法接口
 */
export interface RecommendationAlgorithm {
  name: string;
  version: string;
  type: AlgorithmType;
  weight: number;            // 算法权重
  parameters: Record<string, string | number | boolean>;
}

/**
 * 算法类型枚举
 */
export enum AlgorithmType {
  COLLABORATIVE_FILTERING = 'collaborative_filtering',
  CONTENT_BASED = 'content_based',
  HYBRID = 'hybrid',
  DEEP_LEARNING = 'deep_learning',
  KNOWLEDGE_BASED = 'knowledge_based',
  DEMOGRAPHIC = 'demographic'
}

/**
 * 推荐结果接口
 */
export interface RecommendationResult {
  items: RecommendationItem[];
  algorithm: string;
  confidence: number;
  diversity: number;          // 推荐多样性
  novelty: number;           // 新颖性
  explainability: string[];   // 推荐解释
  metadata: Record<string, string | number | boolean>;
  generatedAt: string;
}

export class RecommendationEngine {
  private static instance: RecommendationEngine;
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private contactService = ContactService.getInstance();

  // 推荐算法集合
  private algorithms: Map<string, RecommendationAlgorithm> = new Map();
  
  // 用户行为数据缓存
  private userBehaviorCache: Map<string, UserBehaviorData> = new Map();
  
  // 推荐缓存
  private recommendationCache: Map<string, RecommendationResult> = new Map();
  
  // 物品特征库
  private itemFeatures: Map<string, Record<string, string | number | boolean>> = new Map();

  private constructor() {
    this.initializeAlgorithms();
  }

  public static getInstance(): RecommendationEngine {
    if (!RecommendationEngine.instance) {
      RecommendationEngine.instance = new RecommendationEngine();
    }
    return RecommendationEngine.instance;
  }

  /**
   * 初始化推荐引擎
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.RECOMMENDATION_PREFS);
      
      // 加载用户行为数据
      await this.loadUserBehaviorData();
      
      // 加载物品特征数据
      await this.loadItemFeatures();
      
      // 预热推荐模型
      await this.warmupModels();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'RecommendationEngine initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize RecommendationEngine: ${error}`);
      throw error;
    }
  }

  /**
   * 获取个性化推荐
   */
  async getRecommendations(
    type: RecommendationType,
    context: RecommendationContext,
    count: number = 10
  ): Promise<RecommendationResult> {
    try {
      // 检查缓存
      const cacheKey = this.generateCacheKey(type, context, count);
      if (this.recommendationCache.has(cacheKey)) {
        const cached = this.recommendationCache.get(cacheKey)!;
        // 检查缓存是否过期（30分钟）
        if (Date.now() - new Date(cached.generatedAt).getTime() < 30 * 60 * 1000) {
          return cached;
        }
      }

      // 获取用户行为数据
      const behaviorData = await this.getUserBehaviorData(context.userId);
      
      // 使用混合推荐算法
      const result = await this.generateHybridRecommendations(type, context, behaviorData, count);
      
      // 后处理：多样化和排序
      const processedResult = await this.postProcessRecommendations(result, context);
      
      // 缓存结果
      this.recommendationCache.set(cacheKey, processedResult);
      
      // 记录推荐日志
      await this.logRecommendation(processedResult, context);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Generated ${processedResult.items.length} recommendations for type: ${type}`);
      
      return processedResult;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get recommendations: ${error}`);
      throw error;
    }
  }

  /**
   * 记录用户行为
   */
  async recordUserAction(action: UserAction): Promise<void> {
    try {
      let behaviorData = this.userBehaviorCache.get(action.targetId);
      if (!behaviorData) {
        behaviorData = await this.createDefaultBehaviorData(action.targetId);
      }

      // 添加新动作
      behaviorData.actions.push(action);
      
      // 限制历史记录长度
      if (behaviorData.actions.length > 1000) {
        behaviorData.actions = behaviorData.actions.slice(-1000);
      }

      // 更新缓存
      this.userBehaviorCache.set(action.targetId, behaviorData);
      
      // 异步保存到持久化存储
      this.saveBehaviorDataAsync(behaviorData);
      
      // 清除相关推荐缓存
      this.clearRelatedCache(action.targetId);
      
      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `User action recorded: ${action.type} on ${action.targetId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to record user action: ${error}`);
    }
  }

  /**
   * 获取祝福语推荐
   */
  async getGreetingRecommendations(
    contact: Contact,
    occasion: string = 'birthday',
    count: number = 5
  ): Promise<RecommendationItem[]> {
    try {
      const context: RecommendationContext = {
        userId: 'default',
        contactId: contact.id,
        occasion,
        relationship: contact.relation || 'friend',
        age: this.calculateAge(contact.birthday.date),
        interests: contact.tags || [],
        timeOfDay: this.getCurrentTimeOfDay(),
        season: this.getCurrentSeason(),
        personalityTraits: this.inferPersonalityTraits(contact)
      };

      const result = await this.getRecommendations(RecommendationType.GREETING, context, count);
      return result.items;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get greeting recommendations: ${error}`);
      return [];
    }
  }

  /**
   * 获取礼物推荐
   */
  async getGiftRecommendations(
    contact: Contact,
    budget: number = 0,
    count: number = 10
  ): Promise<RecommendationItem[]> {
    try {
      const context: RecommendationContext = {
        userId: 'default',
        contactId: contact.id,
        occasion: 'birthday',
        relationship: contact.relation || 'friend',
        age: this.calculateAge(contact.birthday.date),
        interests: contact.tags || [],
        budget,
        timeOfDay: this.getCurrentTimeOfDay(),
        season: this.getCurrentSeason(),
        personalityTraits: this.inferPersonalityTraits(contact)
      };

      const result = await this.getRecommendations(RecommendationType.GIFT, context, count);
      return result.items;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get gift recommendations: ${error}`);
      return [];
    }
  }

  /**
   * 获取活动推荐
   */
  async getActivityRecommendations(
    contact: Contact,
    location?: string,
    count: number = 8
  ): Promise<RecommendationItem[]> {
    try {
      const context: RecommendationContext = {
        userId: 'default',
        contactId: contact.id,
        occasion: 'birthday',
        relationship: contact.relation || 'friend',
        age: this.calculateAge(contact.birthday.date),
        interests: contact.tags || [],
        location,
        timeOfDay: this.getCurrentTimeOfDay(),
        season: this.getCurrentSeason(),
        personalityTraits: this.inferPersonalityTraits(contact)
      };

      const result = await this.getRecommendations(RecommendationType.ACTIVITY, context, count);
      return result.items;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get activity recommendations: ${error}`);
      return [];
    }
  }

  /**
   * 更新推荐反馈
   */
  async updateRecommendationFeedback(
    itemId: string,
    feedback: 'like' | 'dislike' | 'neutral',
    userId: string = 'default'
  ): Promise<void> {
    try {
      const action: UserAction = {
        id: `feedback_${Date.now()}`,
        type: feedback === 'like' ? ActionType.LIKE : ActionType.RATING,
        targetId: itemId,
        timestamp: new Date().toISOString(),
        rating: feedback === 'like' ? 5 : (feedback === 'dislike' ? 1 : 3),
        context: { feedback, source: 'recommendation' }
      };

      await this.recordUserAction(action);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Recommendation feedback updated: ${itemId} -> ${feedback}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update recommendation feedback: ${error}`);
    }
  }

  // 私有方法

  /**
   * 初始化算法
   */
  private initializeAlgorithms(): void {
    // 协同过滤算法
    this.algorithms.set('collaborative_filtering', {
      name: 'Collaborative Filtering',
      version: '1.0',
      type: AlgorithmType.COLLABORATIVE_FILTERING,
      weight: 0.3,
      parameters: {
        similarityThreshold: 0.6,
        maxNeighbors: 50,
        minRatings: 5
      }
    });

    // 基于内容的推荐
    this.algorithms.set('content_based', {
      name: 'Content-Based Filtering',
      version: '1.0', 
      type: AlgorithmType.CONTENT_BASED,
      weight: 0.4,
      parameters: {
        featureWeights: {
          category: 0.3,
          tags: 0.2,
          price: 0.1,
          rating: 0.2,
          popularity: 0.2
        }
      }
    });

    // 知识基础推荐
    this.algorithms.set('knowledge_based', {
      name: 'Knowledge-Based Recommendation',
      version: '1.0',
      type: AlgorithmType.KNOWLEDGE_BASED,
      weight: 0.2,
      parameters: {
        rules: [
          { condition: 'age < 18', boost: ['toys', 'games', 'books'] },
          { condition: 'relationship == "family"', boost: ['personal', 'meaningful'] },
          { condition: 'budget < 50', boost: ['affordable', 'DIY'] }
        ]
      }
    });

    // 人口统计学推荐
    this.algorithms.set('demographic', {
      name: 'Demographic Filtering',
      version: '1.0',
      type: AlgorithmType.DEMOGRAPHIC,
      weight: 0.1,
      parameters: {
        ageGroups: {
          'teen': [13, 19],
          'young_adult': [20, 30],
          'adult': [31, 50],
          'senior': [51, 100]
        }
      }
    });
  }

  /**
   * 生成混合推荐
   */
  private async generateHybridRecommendations(
    type: RecommendationType,
    context: RecommendationContext,
    behaviorData: UserBehaviorData,
    count: number
  ): Promise<RecommendationResult> {
    try {
      const algorithmResults: Map<string, RecommendationItem[]> = new Map();
      
      // 运行各个推荐算法
      for (const [name, algorithm] of this.algorithms.entries()) {
        try {
          const items = await this.runAlgorithm(algorithm, type, context, behaviorData, count * 2);
          algorithmResults.set(name, items);
        } catch (error) {
          hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
            `Algorithm ${name} failed: ${error}`);
        }
      }

      // 合并和加权结果
      const combinedItems = this.combineAlgorithmResults(algorithmResults);
      
      // 选择最终推荐项
      const finalItems = combinedItems.slice(0, count);
      
      return {
        items: finalItems,
        algorithm: 'hybrid',
        confidence: this.calculateOverallConfidence(finalItems),
        diversity: this.calculateDiversity(finalItems),
        novelty: this.calculateNovelty(finalItems, behaviorData),
        explainability: this.generateExplanations(finalItems, context),
        metadata: {
          algorithmWeights: Object.fromEntries(
            Array.from(this.algorithms.entries()).map(([name, alg]) => [name, alg.weight])
          ),
          totalCandidates: combinedItems.length
        },
        generatedAt: new Date().toISOString()
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to generate hybrid recommendations: ${error}`);
      throw error;
    }
  }

  /**
   * 运行单个算法
   */
  private async runAlgorithm(
    algorithm: RecommendationAlgorithm,
    type: RecommendationType,
    context: RecommendationContext,
    behaviorData: UserBehaviorData,
    count: number
  ): Promise<RecommendationItem[]> {
    switch (algorithm.type) {
      case AlgorithmType.COLLABORATIVE_FILTERING:
        return await this.runCollaborativeFiltering(type, context, behaviorData, count);
      case AlgorithmType.CONTENT_BASED:
        return await this.runContentBasedFiltering(type, context, behaviorData, count);
      case AlgorithmType.KNOWLEDGE_BASED:
        return await this.runKnowledgeBasedRecommendation(type, context, count);
      case AlgorithmType.DEMOGRAPHIC:
        return await this.runDemographicFiltering(type, context, count);
      default:
        return [];
    }
  }

  /**
   * 协同过滤推荐
   */
  private async runCollaborativeFiltering(
    type: RecommendationType,
    context: RecommendationContext,
    behaviorData: UserBehaviorData,
    count: number
  ): Promise<RecommendationItem[]> {
    // 简化的协同过滤实现
    const items: RecommendationItem[] = [];
    
    // 基于类似用户的偏好生成推荐
    const candidateItems = await this.getCandidateItems(type, context);
    
    for (let i = 0; i < Math.min(count, candidateItems.length); i++) {
      const item = candidateItems[i];
      items.push({
        ...item,
        confidence: 0.7 + Math.random() * 0.2,
        priority: 8,
        metadata: { ...item.metadata, algorithm: 'collaborative_filtering' }
      });
    }
    
    return items;
  }

  /**
   * 基于内容的过滤推荐
   */
  private async runContentBasedFiltering(
    type: RecommendationType,
    context: RecommendationContext,
    behaviorData: UserBehaviorData,
    count: number
  ): Promise<RecommendationItem[]> {
    const items: RecommendationItem[] = [];
    const candidateItems = await this.getCandidateItems(type, context);
    
    // 基于内容相似性评分
    const scoredItems = candidateItems.map(item => ({
      ...item,
      score: this.calculateContentSimilarity(item, context, behaviorData),
      confidence: 0.8 + Math.random() * 0.15,
      priority: 9,
      metadata: { ...item.metadata, algorithm: 'content_based' }
    }));
    
    // 按评分排序并选取前N个
    scoredItems.sort((a, b) => b.score - a.score);
    
    return scoredItems.slice(0, count);
  }

  /**
   * 知识基础推荐
   */
  private async runKnowledgeBasedRecommendation(
    type: RecommendationType,
    context: RecommendationContext,
    count: number
  ): Promise<RecommendationItem[]> {
    const items: RecommendationItem[] = [];
    
    // 根据规则生成推荐
    switch (type) {
      case RecommendationType.GREETING:
        items.push(...await this.generateGreetingsByRules(context, count));
        break;
      case RecommendationType.GIFT:
        items.push(...await this.generateGiftsByRules(context, count));
        break;
      case RecommendationType.ACTIVITY:
        items.push(...await this.generateActivitiesByRules(context, count));
        break;
    }
    
    return items.map(item => ({
      ...item,
      confidence: 0.9,
      priority: 10,
      metadata: { ...item.metadata, algorithm: 'knowledge_based' }
    }));
  }

  /**
   * 人口统计学过滤推荐
   */
  private async runDemographicFiltering(
    type: RecommendationType,
    context: RecommendationContext,
    count: number
  ): Promise<RecommendationItem[]> {
    const items: RecommendationItem[] = [];
    const candidateItems = await this.getCandidateItems(type, context);
    
    // 基于年龄和关系筛选
    const ageGroup = this.getAgeGroup(context.age);
    const filteredItems = candidateItems.filter(item => 
      item.tags.includes(ageGroup) || 
      item.tags.includes(context.relationship)
    );
    
    return filteredItems.slice(0, count).map(item => ({
      ...item,
      confidence: 0.6 + Math.random() * 0.2,
      priority: 6,
      metadata: { ...item.metadata, algorithm: 'demographic' }
    }));
  }

  /**
   * 合并算法结果
   */
  private combineAlgorithmResults(
    algorithmResults: Map<string, RecommendationItem[]>
  ): RecommendationItem[] {
    const itemScores: Map<string, { item: RecommendationItem; totalScore: number; count: number }> = new Map();
    
    // 为每个算法的结果计算加权分数
    for (const [algorithmName, items] of algorithmResults.entries()) {
      const algorithm = this.algorithms.get(algorithmName)!;
      const weight = algorithm.weight;
      
      items.forEach((item, index) => {
        const positionScore = (items.length - index) / items.length; // 位置权重
        const score = item.confidence * weight * positionScore;
        
        if (itemScores.has(item.id)) {
          const existing = itemScores.get(item.id)!;
          existing.totalScore += score;
          existing.count++;
        } else {
          itemScores.set(item.id, {
            item: { ...item },
            totalScore: score,
            count: 1
          });
        }
      });
    }
    
    // 计算最终分数并排序
    const finalItems = Array.from(itemScores.values())
      .map(({ item, totalScore, count }) => ({
        ...item,
        confidence: totalScore / count, // 平均置信度
        priority: Math.round(totalScore * 10)
      }))
      .sort((a, b) => b.confidence - a.confidence);
    
    return finalItems;
  }

  /**
   * 后处理推荐结果
   */
  private async postProcessRecommendations(
    result: RecommendationResult,
    context: RecommendationContext
  ): Promise<RecommendationResult> {
    let items = [...result.items];
    
    // 多样化处理
    items = this.diversifyRecommendations(items);
    
    // 过滤重复项
    items = this.deduplicateItems(items);
    
    // 应用业务规则
    items = await this.applyBusinessRules(items, context);
    
    return {
      ...result,
      items,
      diversity: this.calculateDiversity(items),
      novelty: this.calculateNovelty(items, await this.getUserBehaviorData(context.userId))
    };
  }

  /**
   * 多样化推荐
   */
  private diversifyRecommendations(items: RecommendationItem[]): RecommendationItem[] {
    const diversified: RecommendationItem[] = [];
    const usedCategories: Set<string> = new Set();
    const maxPerCategory = 3;
    
    // 按置信度排序
    const sorted = [...items].sort((a, b) => b.confidence - a.confidence);
    
    for (const item of sorted) {
      const category = item.metadata.category || 'default';
      const categoryCount = Array.from(diversified).filter(
        d => (d.metadata.category || 'default') === category
      ).length;
      
      if (categoryCount < maxPerCategory) {
        diversified.push(item);
        usedCategories.add(category);
      }
      
      if (diversified.length >= items.length) break;
    }
    
    return diversified;
  }

  /**
   * 辅助方法
   */
  private async getCandidateItems(
    type: RecommendationType,
    context: RecommendationContext
  ): Promise<RecommendationItem[]> {
    // 根据类型返回候选项目
    switch (type) {
      case RecommendationType.GREETING:
        return this.getGreetingCandidates(context);
      case RecommendationType.GIFT:
        return this.getGiftCandidates(context);
      case RecommendationType.ACTIVITY:
        return this.getActivityCandidates(context);
      default:
        return [];
    }
  }

  private async getGreetingCandidates(context: RecommendationContext): Promise<RecommendationItem[]> {
    // 祝福语候选项
    const greetings = [
      '生日快乐！愿你的每一天都充满欢声笑语！',
      '祝你生日快乐，心想事成，万事如意！',
      '愿你的生日带来很多快乐，愿你所有的愿望都成真！',
      '生日快乐！愿你的人生道路永远充满阳光！',
      '祝你生日快乐，前程似锦，步步高升！'
    ];

    return greetings.map((greeting, index) => ({
      id: `greeting_${index}`,
      type: RecommendationType.GREETING,
      title: '生日祝福语',
      description: greeting,
      confidence: 0.8,
      priority: 8,
      metadata: { 
        category: 'blessing',
        occasion: context.occasion,
        relationship: context.relationship,
        content: greeting
      },
      tags: ['birthday', 'blessing', context.relationship],
      createdAt: new Date().toISOString()
    }));
  }

  private async getGiftCandidates(context: RecommendationContext): Promise<RecommendationItem[]> {
    const gifts = [
      { name: '生日蛋糕', price: 88, category: 'food' },
      { name: '鲜花花束', price: 128, category: 'flower' },
      { name: '香水礼盒', price: 268, category: 'cosmetic' },
      { name: '手表', price: 888, category: 'accessory' },
      { name: '书籍', price: 45, category: 'book' },
      { name: '音乐专辑', price: 78, category: 'music' },
      { name: '茶叶礼盒', price: 168, category: 'tea' },
      { name: '护肤品套装', price: 298, category: 'skincare' }
    ];

    return gifts.map((gift, index) => ({
      id: `gift_${index}`,
      type: RecommendationType.GIFT,
      title: gift.name,
      description: `精心挑选的${gift.name}，表达你的心意`,
      confidence: 0.7,
      priority: 7,
      metadata: { 
        category: gift.category,
        occasion: context.occasion,
        relationship: context.relationship
      },
      tags: [gift.category, 'gift', context.relationship],
      price: gift.price,
      rating: 4.0 + Math.random(),
      imageUrl: `/images/gifts/${gift.category}.jpg`,
      createdAt: new Date().toISOString()
    }));
  }

  private async getActivityCandidates(context: RecommendationContext): Promise<RecommendationItem[]> {
    const activities = [
      { name: '生日聚餐', category: 'dining' },
      { name: 'KTV唱歌', category: 'entertainment' },
      { name: '看电影', category: 'movie' },
      { name: '游乐园', category: 'amusement' },
      { name: '咖啡厅聊天', category: 'cafe' },
      { name: '户外野餐', category: 'outdoor' },
      { name: '博物馆参观', category: 'culture' },
      { name: '运动健身', category: 'sports' }
    ];

    return activities.map((activity, index) => ({
      id: `activity_${index}`,
      type: RecommendationType.ACTIVITY,
      title: activity.name,
      description: `一起${activity.name}，度过愉快的生日时光`,
      confidence: 0.6,
      priority: 6,
      metadata: { 
        category: activity.category,
        occasion: context.occasion,
        relationship: context.relationship
      },
      tags: [activity.category, 'activity', context.relationship],
      createdAt: new Date().toISOString()
    }));
  }

  private calculateContentSimilarity(
    item: RecommendationItem,
    context: RecommendationContext,
    behaviorData: UserBehaviorData
  ): number {
    let similarity = 0;
    
    // 标签匹配
    const commonTags = item.tags.filter(tag => context.interests.includes(tag));
    similarity += commonTags.length * 0.3;
    
    // 关系匹配
    if (item.tags.includes(context.relationship)) {
      similarity += 0.2;
    }
    
    // 场合匹配
    if (item.tags.includes(context.occasion)) {
      similarity += 0.2;
    }
    
    // 年龄适配
    const ageGroup = this.getAgeGroup(context.age);
    if (item.tags.includes(ageGroup)) {
      similarity += 0.15;
    }
    
    // 历史偏好匹配
    const userPreferences = behaviorData.preferences;
    const itemCategory = item.metadata.category;
    const categoryPreference = userPreferences.categories.find(c => c.category === itemCategory);
    if (categoryPreference) {
      similarity += categoryPreference.weight * 0.15;
    }
    
    return Math.min(1, similarity);
  }

  private async generateGreetingsByRules(
    context: RecommendationContext,
    count: number
  ): Promise<RecommendationItem[]> {
    const templates = [
      '祝${name}生日快乐！',
      '愿${name}的生日充满快乐！',
      '${name}，生日快乐，心想事成！'
    ];

    return templates.slice(0, count).map((template, index) => ({
      id: `rule_greeting_${index}`,
      type: RecommendationType.GREETING,
      title: '个性化祝福',
      description: template,
      confidence: 0.9,
      priority: 10,
      metadata: { 
        category: 'personalized',
        template,
        rules: ['name_personalization']
      },
      tags: ['personalized', 'rule_based'],
      createdAt: new Date().toISOString()
    }));
  }

  private async generateGiftsByRules(
    context: RecommendationContext,
    count: number
  ): Promise<RecommendationItem[]> {
    const rules = [];
    
    // 年龄规则
    if (context.age < 18) {
      rules.push({ name: '学习用品', category: 'education', price: 50 });
      rules.push({ name: '游戏', category: 'game', price: 80 });
    } else if (context.age < 30) {
      rules.push({ name: '时尚配饰', category: 'fashion', price: 150 });
      rules.push({ name: '电子产品', category: 'electronics', price: 300 });
    } else {
      rules.push({ name: '高端茶具', category: 'tea', price: 200 });
      rules.push({ name: '养生保健品', category: 'health', price: 180 });
    }

    // 关系规则
    if (context.relationship === 'family') {
      rules.push({ name: '家庭相框', category: 'home', price: 88 });
    }

    return rules.slice(0, count).map((rule, index) => ({
      id: `rule_gift_${index}`,
      type: RecommendationType.GIFT,
      title: rule.name,
      description: `根据年龄和关系推荐的${rule.name}`,
      confidence: 0.95,
      priority: 10,
      metadata: { 
        category: rule.category,
        rules: ['age_based', 'relationship_based']
      },
      tags: [rule.category, 'rule_based'],
      price: rule.price,
      createdAt: new Date().toISOString()
    }));
  }

  private async generateActivitiesByRules(
    context: RecommendationContext,
    count: number
  ): Promise<RecommendationItem[]> {
    const seasonActivities = {
      'spring': ['踏青', '赏花'],
      'summer': ['游泳', '烧烤'],
      'autumn': ['登山', '摄影'],
      'winter': ['滑雪', '温泉']
    };

    const activities = seasonActivities[context.season] || ['聚餐', '看电影'];

    return activities.slice(0, count).map((activity, index) => ({
      id: `rule_activity_${index}`,
      type: RecommendationType.ACTIVITY,
      title: activity,
      description: `适合${context.season}的活动：${activity}`,
      confidence: 0.88,
      priority: 9,
      metadata: { 
        category: 'seasonal',
        season: context.season,
        rules: ['season_based']
      },
      tags: ['seasonal', 'rule_based'],
      createdAt: new Date().toISOString()
    }));
  }

  // 其他辅助方法
  private generateCacheKey(
    type: RecommendationType,
    context: RecommendationContext,
    count: number
  ): string {
    return `${type}_${context.userId}_${context.contactId}_${context.occasion}_${count}`;
  }

  private calculateAge(birthdayStr: string): number {
    try {
      const birthday = new Date(birthdayStr);
      const today = new Date();
      let age = today.getFullYear() - birthday.getFullYear();
      const monthDiff = today.getMonth() - birthday.getMonth();
      
      if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthday.getDate())) {
        age--;
      }
      
      return age;
    } catch {
      return 25; // 默认年龄
    }
  }

  private getCurrentTimeOfDay(): string {
    const hour = new Date().getHours();
    if (hour < 6) return 'night';
    if (hour < 12) return 'morning';
    if (hour < 18) return 'afternoon';
    return 'evening';
  }

  private getCurrentSeason(): string {
    const month = new Date().getMonth();
    if (month >= 2 && month <= 4) return 'spring';
    if (month >= 5 && month <= 7) return 'summer';
    if (month >= 8 && month <= 10) return 'autumn';
    return 'winter';
  }

  private inferPersonalityTraits(contact: Contact): string[] {
    const traits = [];
    
    // 基于关系推断
    if (contact.relation === 'family') {
      traits.push('caring', 'traditional');
    } else if (contact.relation === 'friend') {
      traits.push('social', 'fun-loving');
    } else if (contact.relation === 'colleague') {
      traits.push('professional', 'ambitious');
    }
    
    // 基于标签推断
    if (contact.tags?.includes('music')) {
      traits.push('artistic');
    }
    if (contact.tags?.includes('sports')) {
      traits.push('active');
    }
    
    return traits;
  }

  private getAgeGroup(age: number): string {
    if (age < 20) return 'teen';
    if (age < 31) return 'young_adult';
    if (age < 51) return 'adult';
    return 'senior';
  }

  private calculateOverallConfidence(items: RecommendationItem[]): number {
    if (items.length === 0) return 0;
    return items.reduce((sum, item) => sum + item.confidence, 0) / items.length;
  }

  private calculateDiversity(items: RecommendationItem[]): number {
    if (items.length === 0) return 0;
    
    const categories = new Set(items.map(item => item.metadata.category));
    return categories.size / items.length;
  }

  private calculateNovelty(items: RecommendationItem[], behaviorData: UserBehaviorData): number {
    // 计算新颖性 - 用户之前没有接触过的项目比例
    const seenItems = new Set(behaviorData.actions.map(action => action.targetId));
    const novelItems = items.filter(item => !seenItems.has(item.id));
    return items.length > 0 ? novelItems.length / items.length : 0;
  }

  private generateExplanations(items: RecommendationItem[], context: RecommendationContext): string[] {
    const explanations = [];
    
    if (items.length > 0) {
      explanations.push('基于你的兴趣偏好推荐');
      explanations.push(`适合${context.relationship}关系的选择`);
      explanations.push(`考虑了年龄${context.age}岁的特点`);
      
      if (context.budget) {
        explanations.push(`符合预算${context.budget}元的要求`);
      }
    }
    
    return explanations;
  }

  private deduplicateItems(items: RecommendationItem[]): RecommendationItem[] {
    const seen = new Set();
    return items.filter(item => {
      if (seen.has(item.id)) {
        return false;
      }
      seen.add(item.id);
      return true;
    });
  }

  private async applyBusinessRules(
    items: RecommendationItem[],
    context: RecommendationContext
  ): Promise<RecommendationItem[]> {
    // 应用业务规则过滤
    let filteredItems = [...items];
    
    // 预算过滤
    if (context.budget && context.budget > 0) {
      filteredItems = filteredItems.filter(item => 
        !item.price || item.price <= context.budget
      );
    }
    
    // 年龄适宜性过滤
    if (context.age < 18) {
      filteredItems = filteredItems.filter(item => 
        !item.tags.includes('adult_only')
      );
    }
    
    return filteredItems;
  }

  private async getUserBehaviorData(userId: string): Promise<UserBehaviorData> {
    if (this.userBehaviorCache.has(userId)) {
      return this.userBehaviorCache.get(userId)!;
    }
    
    return await this.createDefaultBehaviorData(userId);
  }

  private async createDefaultBehaviorData(userId: string): Promise<UserBehaviorData> {
    return {
      userId,
      actions: [],
      preferences: {
        categories: [
          { category: 'gift', weight: 0.5, subcategories: [] },
          { category: 'greeting', weight: 0.3, subcategories: [] },
          { category: 'activity', weight: 0.2, subcategories: [] }
        ],
        priceRange: { min: 0, max: 1000, preferred: 200 },
        brands: [],
        styles: [],
        colors: [],
        occasions: ['birthday'],
        languages: ['zh-CN'],
        themes: []
      },
      interactions: [],
      demographics: {
        age: 25,
        location: '',
        interests: [],
        hobbies: []
      },
      contextualFactors: {
        currentSeason: this.getCurrentSeason(),
        currentWeather: '',
        timeOfDay: this.getCurrentTimeOfDay(),
        dayOfWeek: new Date().toLocaleDateString('zh-CN', { weekday: 'long' }),
        isHoliday: false,
        culturalEvents: [],
        trendingTopics: [],
        socialContext: []
      }
    };
  }

  private async loadUserBehaviorData(): Promise<void> {
    // TODO: 从持久化存储加载用户行为数据
  }

  private async loadItemFeatures(): Promise<void> {
    // TODO: 加载物品特征数据
  }

  private async warmupModels(): Promise<void> {
    // TODO: 预热推荐模型
  }

  private async saveBehaviorDataAsync(behaviorData: UserBehaviorData): Promise<void> {
    // TODO: 异步保存用户行为数据
  }

  private clearRelatedCache(userId: string): void {
    for (const key of this.recommendationCache.keys()) {
      if (key.includes(userId)) {
        this.recommendationCache.delete(key);
      }
    }
  }

  private async logRecommendation(result: RecommendationResult, context: RecommendationContext): Promise<void> {
    // TODO: 记录推荐日志用于后续分析
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      this.userBehaviorCache.clear();
      this.recommendationCache.clear();
      this.itemFeatures.clear();
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'RecommendationEngine cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup RecommendationEngine: ${error}`);
    }
  }
}