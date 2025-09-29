/**
 * AI智能助手服务
 * 提供自然语言对话、智能建议、个性化助手功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { preferences } from '@kit.ArkData';
import { Context } from '@kit.AbilityKit';
import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { ContactService } from '../data/ContactService';
import { GreetingService } from '../greeting/GreetingService';
import { LogConstants, StorageKeys } from '../../common/constants/AppConstants';

/**
 * 对话消息接口
 */
export interface ChatMessage {
  id: string;
  content: string;
  type: MessageType;
  sender: MessageSender;
  timestamp: string;
  metadata?: Record<string, string | number | boolean>;
  attachments?: MessageAttachment[];
  replyTo?: string;
  reactions?: MessageReaction[];
}

/**
 * 消息类型枚举
 */
export enum MessageType {
  TEXT = 'text',
  IMAGE = 'image',
  AUDIO = 'audio',
  VIDEO = 'video',
  CARD = 'card',
  ACTION = 'action',
  SUGGESTION = 'suggestion',
  GREETING = 'greeting',
  REMINDER = 'reminder'
}

/**
 * 消息发送者枚举
 */
export enum MessageSender {
  USER = 'user',
  ASSISTANT = 'assistant',
  SYSTEM = 'system'
}

/**
 * 消息附件接口
 */
export interface MessageAttachment {
  id: string;
  type: AttachmentType;
  url: string;
  filename: string;
  size: number;
  thumbnail?: string;
}

/**
 * 附件类型枚举
 */
export enum AttachmentType {
  IMAGE = 'image',
  AUDIO = 'audio',
  VIDEO = 'video',
  DOCUMENT = 'document',
  CONTACT = 'contact'
}

/**
 * 消息反应接口
 */
export interface MessageReaction {
  emoji: string;
  count: number;
  users: string[];
}

/**
 * AI对话上下文接口
 */
export interface ConversationContext {
  sessionId: string;
  userId: string;
  currentTopic?: string;
  lastIntent?: string;
  entities: Record<string, string | number | boolean>;
  history: ChatMessage[];
  userProfile: UserProfile;
  preferences: ConversationPreferences;
}

/**
 * 用户档案接口
 */
export interface UserProfile {
  name: string;
  preferences: UserPreferences;
  behavior: UserBehavior;
  relationships: ContactRelationship[];
  interests: string[];
  communicationStyle: CommunicationStyle;
}

/**
 * 用户偏好接口
 */
export interface UserPreferences {
  language: string;
  timezone: string;
  reminderTime: string;
  communicationFrequency: 'low' | 'medium' | 'high';
  personalityType: 'formal' | 'casual' | 'friendly' | 'professional';
  topicPreferences: string[];
}

/**
 * 用户行为接口
 */
export interface UserBehavior {
  activeHours: string[];
  responseTime: number;
  messageLength: 'short' | 'medium' | 'long';
  emojiUsage: 'none' | 'minimal' | 'moderate' | 'frequent';
  questionAsking: number; // 问题频率
  helpSeeking: number;   // 寻求帮助频率
}

/**
 * 联系人关系接口
 */
export interface ContactRelationship {
  contactId: string;
  relationship: string;
  intimacyLevel: number;
  interactionFrequency: number;
  lastInteraction: string;
}

/**
 * 沟通风格枚举
 */
export enum CommunicationStyle {
  FORMAL = 'formal',
  CASUAL = 'casual', 
  FRIENDLY = 'friendly',
  PROFESSIONAL = 'professional',
  HUMOROUS = 'humorous'
}

/**
 * 对话偏好接口
 */
export interface ConversationPreferences {
  maxHistoryLength: number;
  contextRetention: number; // 小时数
  personalizationLevel: 'low' | 'medium' | 'high';
  proactiveMode: boolean;
  learningEnabled: boolean;
}

/**
 * AI意图识别结果接口
 */
export interface IntentResult {
  intent: string;
  confidence: number;
  entities: Record<string, string | number | boolean>;
  sentiment: SentimentAnalysis;
  suggestedActions: SuggestedAction[];
}

/**
 * 情感分析接口
 */
export interface SentimentAnalysis {
  polarity: 'positive' | 'neutral' | 'negative';
  confidence: number;
  emotions: Record<string, number>;
}

/**
 * 建议动作接口
 */
export interface SuggestedAction {
  id: string;
  type: ActionType;
  title: string;
  description: string;
  priority: number;
  parameters?: Record<string, string | number | boolean>;
}

/**
 * 动作类型枚举
 */
export enum ActionType {
  ADD_CONTACT = 'add_contact',
  VIEW_BIRTHDAYS = 'view_birthdays',
  SEND_GREETING = 'send_greeting',
  SET_REMINDER = 'set_reminder',
  SEARCH_CONTACT = 'search_contact',
  GENERATE_GREETING = 'generate_greeting',
  VIEW_STATISTICS = 'view_statistics',
  OPEN_CALENDAR = 'open_calendar'
}

/**
 * AI生成响应接口
 */
export interface AIGeneratedResponse {
  content: string;
  type?: MessageType;
  metadata?: Record<string, string | number | boolean>;
  attachments?: MessageAttachment[];
}

/**
 * AI响应接口
 */
export interface AIResponse {
  message: ChatMessage;
  intent: IntentResult;
  suggestions: SuggestedAction[];
  followUpQuestions: string[];
  context: Partial<ConversationContext>;
}

export class AIAssistantService {
  private static instance: AIAssistantService;
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  
  // 对话管理
  private conversations: Map<string, ConversationContext> = new Map();
  private currentSessionId: string = '';
  
  // AI配置
  private aiConfig = {
    model: 'birthday-assistant-v3',
    maxTokens: 500,
    temperature: 0.7,
    topP: 0.9,
    presencePenalty: 0.1,
    frequencyPenalty: 0.1
  };

  // 意图识别模式
  private intentPatterns = new Map([
    ['add_contact', [
      /添加联系人|新增联系人|加一个联系人|录入联系人/i,
      /add.*contact|new.*contact|create.*contact/i,
      /我想添加|我要添加|帮我添加/i
    ]],
    ['view_birthdays', [
      /查看生日|看看生日|今天生日|本周生日|生日列表/i,
      /view.*birthday|show.*birthday|list.*birthday/i,
      /谁过生日|有谁生日|生日提醒/i
    ]],
    ['send_greeting', [
      /发送祝福|送祝福|祝福语|生日祝福/i,
      /send.*greeting|birthday.*wish|happy.*birthday/i,
      /祝.*生日快乐|为.*送祝福/i
    ]],
    ['search_contact', [
      /查找联系人|搜索联系人|找联系人/i,
      /search.*contact|find.*contact|look.*for/i,
      /.*在哪|.*联系方式/i
    ]]
  ]);

  private constructor() {
    this.initializeAI();
  }

  public static getInstance(): AIAssistantService {
    if (!AIAssistantService.instance) {
      AIAssistantService.instance = new AIAssistantService();
    }
    return AIAssistantService.instance;
  }

  /**
   * 初始化AI服务
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.AI_ASSISTANT_PREFS);
      
      // 加载AI配置
      await this.loadAIConfig();
      
      // 初始化默认会话
      await this.startNewConversation();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AIAssistantService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize AIAssistantService: ${error}`);
      throw error;
    }
  }

  /**
   * 开始新对话
   */
  async startNewConversation(userId: string = 'default'): Promise<string> {
    try {
      const sessionId = `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
      
      const context: ConversationContext = {
        sessionId,
        userId,
        entities: {},
        history: [],
        userProfile: await this.getUserProfile(userId),
        preferences: {
          maxHistoryLength: 50,
          contextRetention: 24,
          personalizationLevel: 'high',
          proactiveMode: true,
          learningEnabled: true
        }
      };

      this.conversations.set(sessionId, context);
      this.currentSessionId = sessionId;
      
      // 发送欢迎消息
      await this.sendWelcomeMessage(sessionId);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `New conversation started: ${sessionId}`);
      return sessionId;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to start conversation: ${error}`);
      throw error;
    }
  }

  /**
   * 发送消息并获取AI响应
   */
  async sendMessage(message: string, sessionId?: string): Promise<AIResponse> {
    try {
      const currentSessionId = sessionId || this.currentSessionId;
      const context = this.conversations.get(currentSessionId);
      
      if (!context) {
        throw new Error('会话不存在');
      }

      // 创建用户消息
      const userMessage: ChatMessage = {
        id: `msg_${Date.now()}_user`,
        content: message,
        type: MessageType.TEXT,
        sender: MessageSender.USER,
        timestamp: new Date().toISOString(),
        metadata: {}
      };

      // 添加到历史记录
      context.history.push(userMessage);
      
      // 意图识别
      const intent = await this.recognizeIntent(message, context);
      
      // 生成AI响应
      const aiResponse = await this.generateResponse(message, intent, context);
      
      // 创建AI消息
      const assistantMessage: ChatMessage = {
        id: `msg_${Date.now()}_ai`,
        content: aiResponse.content,
        type: aiResponse.type || MessageType.TEXT,
        sender: MessageSender.ASSISTANT,
        timestamp: new Date().toISOString(),
        metadata: aiResponse.metadata || {},
        attachments: aiResponse.attachments
      };

      // 添加到历史记录
      context.history.push(assistantMessage);
      
      // 更新上下文
      context.lastIntent = intent.intent;
      Object.assign(context.entities, intent.entities);
      
      // 限制历史记录长度
      if (context.history.length > context.preferences.maxHistoryLength) {
        context.history = context.history.slice(-context.preferences.maxHistoryLength);
      }
      
      // 学习用户行为
      await this.learnUserBehavior(message, context);
      
      const response: AIResponse = {
        message: assistantMessage,
        intent,
        suggestions: intent.suggestedActions,
        followUpQuestions: await this.generateFollowUpQuestions(intent, context),
        context: {
          currentTopic: intent.intent,
          entities: context.entities
        }
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `AI response generated for intent: ${intent.intent}`);
      
      return response;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to process message: ${error}`);
      throw error;
    }
  }

  /**
   * 获取对话历史
   */
  getConversationHistory(sessionId?: string): ChatMessage[] {
    const currentSessionId = sessionId || this.currentSessionId;
    const context = this.conversations.get(currentSessionId);
    return context ? context.history : [];
  }

  /**
   * 清除对话历史
   */
  clearConversationHistory(sessionId?: string): void {
    const currentSessionId = sessionId || this.currentSessionId;
    const context = this.conversations.get(currentSessionId);
    if (context) {
      context.history = [];
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Conversation history cleared for session: ${currentSessionId}`);
    }
  }

  /**
   * 获取智能建议
   */
  async getSmartSuggestions(context?: ConversationContext): Promise<SuggestedAction[]> {
    try {
      const currentContext = context || this.conversations.get(this.currentSessionId);
      if (!currentContext) {
        return [];
      }

      const suggestions: SuggestedAction[] = [];
      
      // 基于当前时间的建议
      const now = new Date();
      const todayBirthdays = await this.getTodayBirthdays();
      
      if (todayBirthdays.length > 0) {
        suggestions.push({
          id: 'today_birthdays',
          type: ActionType.VIEW_BIRTHDAYS,
          title: '查看今日生日',
          description: `今天有${todayBirthdays.length}位朋友过生日`,
          priority: 10
        });
      }

      // 基于用户行为的建议
      if (currentContext.userProfile.behavior.helpSeeking > 3) {
        suggestions.push({
          id: 'tutorial',
          type: ActionType.OPEN_CALENDAR,
          title: '查看使用教程',
          description: '了解更多功能和使用技巧',
          priority: 5
        });
      }

      // 基于最近活动的建议
      const recentContacts = await this.getRecentActiveContacts();
      if (recentContacts.length > 0) {
        suggestions.push({
          id: 'recent_activity',
          type: ActionType.VIEW_STATISTICS,
          title: '查看活动统计',
          description: '了解最近的生日活动',
          priority: 7
        });
      }

      return suggestions.sort((a, b) => b.priority - a.priority);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get smart suggestions: ${error}`);
      return [];
    }
  }

  /**
   * 设置AI个性化配置
   */
  async updatePersonalization(config: Partial<ConversationPreferences>): Promise<void> {
    try {
      const context = this.conversations.get(this.currentSessionId);
      if (context) {
        Object.assign(context.preferences, config);
        await this.saveConversationContext(context);
      }
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AI personalization updated');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update personalization: ${error}`);
      throw error;
    }
  }

  // 私有方法

  /**
   * 初始化AI
   */
  private async initializeAI(): Promise<void> {
    try {
      // TODO: 初始化AI模型
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AI model initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize AI: ${error}`);
    }
  }

  /**
   * 加载AI配置
   */
  private async loadAIConfig(): Promise<void> {
    try {
      if (!this.preferences) return;

      const savedConfig = await this.preferences.get('ai_config', JSON.stringify(this.aiConfig)) as string;
      this.aiConfig = JSON.parse(savedConfig);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load AI config: ${error}`);
    }
  }

  /**
   * 发送欢迎消息
   */
  private async sendWelcomeMessage(sessionId: string): Promise<void> {
    try {
      const context = this.conversations.get(sessionId);
      if (!context) return;

      const welcomeMessage: ChatMessage = {
        id: `msg_${Date.now()}_welcome`,
        content: this.generateWelcomeText(context.userProfile),
        type: MessageType.TEXT,
        sender: MessageSender.ASSISTANT,
        timestamp: new Date().toISOString(),
        metadata: { isWelcome: true }
      };

      context.history.push(welcomeMessage);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to send welcome message: ${error}`);
    }
  }

  /**
   * 生成欢迎文本
   */
  private generateWelcomeText(profile: UserProfile): string {
    const greetings = [
      `你好${profile.name}！我是你的生日助手，有什么可以帮你的吗？`,
      `嗨！我可以帮你管理生日提醒，需要我做什么呢？`,
      `欢迎回来！让我为你查看一下最新的生日信息吧～`,
      `你好！我是AI生日管家，随时为你服务！`
    ];
    
    return greetings[Math.floor(Math.random() * greetings.length)];
  }

  /**
   * 意图识别
   */
  private async recognizeIntent(message: string, context: ConversationContext): Promise<IntentResult> {
    try {
      let bestIntent = 'general_chat';
      let bestConfidence = 0;
      const entities: Record<string, string | number | boolean> = {};

      // 规则匹配
      for (const [intent, patterns] of this.intentPatterns.entries()) {
        for (const pattern of patterns) {
          if (pattern.test(message)) {
            const confidence = this.calculatePatternConfidence(message, pattern);
            if (confidence > bestConfidence) {
              bestIntent = intent;
              bestConfidence = confidence;
            }
          }
        }
      }

      // 实体提取
      await this.extractEntities(message, entities);

      // 情感分析
      const sentiment = this.analyzeSentiment(message);

      // 生成建议动作
      const suggestedActions = await this.generateSuggestedActions(bestIntent, entities);

      return {
        intent: bestIntent,
        confidence: bestConfidence,
        entities,
        sentiment,
        suggestedActions
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Intent recognition failed: ${error}`);
      return {
        intent: 'general_chat',
        confidence: 0.5,
        entities: {},
        sentiment: { polarity: 'neutral', confidence: 0.5, emotions: {} },
        suggestedActions: []
      };
    }
  }

  /**
   * 生成AI响应
   */
  private async generateResponse(message: string, intent: IntentResult, context: ConversationContext): Promise<AIGeneratedResponse> {
    try {
      let content = '';
      let type = MessageType.TEXT;
      let metadata = {};
      let attachments: MessageAttachment[] = [];

      switch (intent.intent) {
        case 'add_contact':
          content = await this.generateAddContactResponse(intent.entities, context);
          break;
        case 'view_birthdays':
          const response = await this.generateViewBirthdaysResponse(intent.entities, context);
          content = response.content;
          attachments = response.attachments || [];
          break;
        case 'send_greeting':
          content = await this.generateSendGreetingResponse(intent.entities, context);
          break;
        case 'search_contact':
          content = await this.generateSearchContactResponse(intent.entities, context);
          break;
        default:
          content = await this.generateGeneralResponse(message, intent, context);
      }

      return {
        content,
        type,
        metadata,
        attachments
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Response generation failed: ${error}`);
      return {
        content: '抱歉，我遇到了一些问题。请稍后再试。',
        type: MessageType.TEXT,
        metadata: { error: true }
      };
    }
  }

  /**
   * 生成添加联系人响应
   */
  private async generateAddContactResponse(entities: Record<string, string | number | boolean>, context: ConversationContext): Promise<string> {
    if (entities.name) {
      return `好的，我来帮你添加联系人"${entities.name}"。请提供更多信息，比如生日日期。`;
    }
    return '我来帮你添加新联系人。请告诉我联系人的姓名和生日信息。';
  }

  /**
   * 生成查看生日响应
   */
  private async generateViewBirthdaysResponse(entities: Record<string, string | number | boolean>, context: ConversationContext): Promise<AIGeneratedResponse> {
    try {
      const todayBirthdays = await this.getTodayBirthdays();
      const upcomingBirthdays = await this.getUpcomingBirthdays(7);

      let content = '';
      const attachments: MessageAttachment[] = [];

      if (entities.timeframe === 'today' || entities.timeframe === '今天') {
        if (todayBirthdays.length > 0) {
          content = `今天有${todayBirthdays.length}位朋友过生日：\n`;
          content += todayBirthdays.map(c => `🎂 ${c.name}`).join('\n');
        } else {
          content = '今天没有人过生日哦～';
        }
      } else {
        content = `接下来7天的生日：\n`;
        if (upcomingBirthdays.length > 0) {
          content += upcomingBirthdays.map(c => `📅 ${c.name} (${this.formatBirthdayDate(c.birthday.date)})`).join('\n');
        } else {
          content += '暂无即将到来的生日。';
        }
      }

      return { content, attachments };
    } catch (error) {
      return { content: '抱歉，获取生日信息时出现问题。', attachments: [] };
    }
  }

  /**
   * 学习用户行为
   */
  private async learnUserBehavior(message: string, context: ConversationContext): Promise<void> {
    try {
      const profile = context.userProfile;
      
      // 更新消息长度偏好
      if (message.length > 100) {
        profile.behavior.messageLength = 'long';
      } else if (message.length > 30) {
        profile.behavior.messageLength = 'medium';
      } else {
        profile.behavior.messageLength = 'short';
      }

      // 统计emoji使用
      const emojiCount = (message.match(/[\u{1F600}-\u{1F64F}]|[\u{1F300}-\u{1F5FF}]|[\u{1F680}-\u{1F6FF}]|[\u{1F1E0}-\u{1F1FF}]|[\u{2600}-\u{26FF}]|[\u{2700}-\u{27BF}]/gu) || []).length;
      if (emojiCount > 3) {
        profile.behavior.emojiUsage = 'frequent';
      } else if (emojiCount > 1) {
        profile.behavior.emojiUsage = 'moderate';
      } else if (emojiCount > 0) {
        profile.behavior.emojiUsage = 'minimal';
      } else {
        profile.behavior.emojiUsage = 'none';
      }

      // 统计问题频率
      if (message.includes('?') || message.includes('？') || message.includes('怎么') || message.includes('如何')) {
        profile.behavior.questionAsking++;
      }

      await this.saveUserProfile(profile);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to learn user behavior: ${error}`);
    }
  }

  /**
   * 辅助方法
   */
  private calculatePatternConfidence(message: string, pattern: RegExp): number {
    const matches = message.match(pattern);
    return matches ? 0.8 + Math.random() * 0.2 : 0;
  }

  private async extractEntities(message: string, entities: Record<string, string | number | boolean>): Promise<void> {
    // 简单的实体提取实现
    const namePattern = /名字是?(.+)|叫(.+)|联系人(.+)/;
    const datePattern = /(\d{4}年)?(\d{1,2})月(\d{1,2})日?/;
    
    const nameMatch = message.match(namePattern);
    if (nameMatch) {
      entities.name = nameMatch[1] || nameMatch[2] || nameMatch[3];
    }

    const dateMatch = message.match(datePattern);
    if (dateMatch) {
      entities.date = dateMatch[0];
    }
  }

  private analyzeSentiment(message: string): SentimentAnalysis {
    // 简单的情感分析实现
    const positiveWords = ['好', '棒', '喜欢', '开心', '谢谢', '满意', '不错'];
    const negativeWords = ['不好', '差', '讨厌', '生气', '抱歉', '失望', '糟糕'];
    
    let positiveCount = 0;
    let negativeCount = 0;
    
    positiveWords.forEach(word => {
      if (message.includes(word)) positiveCount++;
    });
    
    negativeWords.forEach(word => {
      if (message.includes(word)) negativeCount++;
    });
    
    let polarity: 'positive' | 'neutral' | 'negative' = 'neutral';
    let confidence = 0.5;
    
    if (positiveCount > negativeCount) {
      polarity = 'positive';
      confidence = Math.min(0.9, 0.6 + positiveCount * 0.1);
    } else if (negativeCount > positiveCount) {
      polarity = 'negative';
      confidence = Math.min(0.9, 0.6 + negativeCount * 0.1);
    }
    
    return {
      polarity,
      confidence,
      emotions: {
        joy: polarity === 'positive' ? confidence : 0,
        sadness: polarity === 'negative' ? confidence : 0,
        neutral: polarity === 'neutral' ? confidence : 0
      }
    };
  }

  private async generateSuggestedActions(intent: string, entities: Record<string, string | number | boolean>): Promise<SuggestedAction[]> {
    const actions: SuggestedAction[] = [];
    
    switch (intent) {
      case 'add_contact':
        actions.push({
          id: 'add_contact_action',
          type: ActionType.ADD_CONTACT,
          title: '添加联系人',
          description: '打开添加联系人页面',
          priority: 10,
          parameters: entities
        });
        break;
      case 'view_birthdays':
        actions.push({
          id: 'view_birthdays_action',
          type: ActionType.VIEW_BIRTHDAYS,
          title: '查看生日列表',
          description: '显示即将到来的生日',
          priority: 10
        });
        break;
    }
    
    return actions;
  }

  private async generateFollowUpQuestions(intent: IntentResult, context: ConversationContext): Promise<string[]> {
    const questions: string[] = [];
    
    switch (intent.intent) {
      case 'add_contact':
        questions.push('需要我帮你设置生日提醒吗？');
        questions.push('这位朋友与你的关系是什么？');
        break;
      case 'view_birthdays':
        questions.push('需要为他们准备生日祝福吗？');
        questions.push('要查看更多时间范围的生日吗？');
        break;
      case 'general_chat':
        questions.push('还有什么我可以帮你的吗？');
        questions.push('要不要看看今天的生日提醒？');
        break;
    }
    
    return questions;
  }

  private async generateGeneralResponse(message: string, intent: IntentResult, context: ConversationContext): Promise<string> {
    const responses = [
      '我理解了，还有什么需要我帮助的吗？',
      '好的，我会记住这个信息。',
      '明白了，让我为你提供更多帮助。',
      '收到！有其他生日相关的问题吗？'
    ];
    
    return responses[Math.floor(Math.random() * responses.length)];
  }

  private async getUserProfile(userId: string): Promise<UserProfile> {
    // 默认用户档案
    return {
      name: '用户',
      preferences: {
        language: 'zh-CN',
        timezone: 'Asia/Shanghai',
        reminderTime: '09:00',
        communicationFrequency: 'medium',
        personalityType: 'friendly',
        topicPreferences: ['birthday', 'greeting', 'reminder']
      },
      behavior: {
        activeHours: ['09:00', '10:00', '14:00', '19:00', '20:00'],
        responseTime: 30,
        messageLength: 'medium',
        emojiUsage: 'moderate',
        questionAsking: 0,
        helpSeeking: 0
      },
      relationships: [],
      interests: ['生日', '节日', '祝福', '礼物'],
      communicationStyle: CommunicationStyle.FRIENDLY
    };
  }

  private async getTodayBirthdays(): Promise<Contact[]> {
    try {
      const contacts = await this.contactService.searchContacts({ pageSize: 100 });
      const today = new Date();
      
      return contacts.filter(contact => {
        if (!contact.birthday.date) return false;
        const birthday = new Date(contact.birthday.date);
        return birthday.getMonth() === today.getMonth() && 
               birthday.getDate() === today.getDate();
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get today birthdays: ${error}`);
      return [];
    }
  }

  private async getUpcomingBirthdays(days: number): Promise<Contact[]> {
    try {
      const contacts = await this.contactService.searchContacts({ pageSize: 100 });
      const today = new Date();
      const endDate = new Date(today.getTime() + days * 24 * 60 * 60 * 1000);
      
      return contacts.filter(contact => {
        if (!contact.birthday.date) return false;
        const birthday = new Date(contact.birthday.date);
        const thisYearBirthday = new Date(today.getFullYear(), birthday.getMonth(), birthday.getDate());
        
        return thisYearBirthday >= today && thisYearBirthday <= endDate;
      }).sort((a, b) => {
        const dateA = new Date(a.birthday.date);
        const dateB = new Date(b.birthday.date);
        return dateA.getTime() - dateB.getTime();
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get upcoming birthdays: ${error}`);
      return [];
    }
  }

  private async getRecentActiveContacts(): Promise<Contact[]> {
    // TODO: 实现最近活跃联系人逻辑
    return [];
  }

  private formatBirthdayDate(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    } catch {
      return dateStr;
    }
  }

  private async saveConversationContext(context: ConversationContext): Promise<void> {
    try {
      if (!this.preferences) return;
      await this.preferences.put(`conversation_${context.sessionId}`, JSON.stringify(context));
      await this.preferences.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save conversation context: ${error}`);
    }
  }

  private async saveUserProfile(profile: UserProfile): Promise<void> {
    try {
      if (!this.preferences) return;
      await this.preferences.put('user_profile', JSON.stringify(profile));
      await this.preferences.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save user profile: ${error}`);
    }
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      this.conversations.clear();
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AIAssistantService cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to cleanup AIAssistantService: ${error}`);
    }
  }
}