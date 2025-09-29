/**
 * AI服务类
 * 负责集成大模型API，处理祝福语和礼物推荐生成
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';
import { LogConstants } from '../../common/constants/AppConstants';
import {
  AIModelConfig,
  AIProvider,
  StreamMode,
  AIGenerationConfig,
  GreetingGenerateParams,
  GiftRecommendationRequest,
  GiftRecommendation,
  StreamState,
  AIGenerationHistory,
  GreetingOccasion,
  GreetingStyle,
  GiftType,
  PriceRange,
  GenerationSession,
  GenerationIteration
} from '../../common/types/GreetingTypes';
import { Contact } from '../../common/types/ContactTypes';
import { ModelConfigService, ModelConfig } from './ModelConfigService';

/**
 * AI服务主类
 */
export class AIService {
  private static instance: AIService;
  private modelConfigs: AIModelConfig[] = [];
  private defaultConfig: AIModelConfig | null = null;
  private generationSessions: Map<string, GenerationSession> = new Map();
  private streamStates: Map<string, StreamState> = new Map();
  private generationHistory: AIGenerationHistory[] = [];
  private modelConfigService: ModelConfigService;

  private constructor() {
    this.modelConfigService = ModelConfigService.getInstance();
    this.initializeDefaultConfigs();
  }

  static getInstance(): AIService {
    if (!AIService.instance) {
      AIService.instance = new AIService();
    }
    return AIService.instance;
  }

  /**
   * 初始化默认模型配置
   */
  private initializeDefaultConfigs(): void {
    this.modelConfigs = [
      {
        id: 'zhipu_default',
        name: '智谱AI (GLM-4)',
        provider: AIProvider.CUSTOM,
        apiKey: '',
        apiUrl: 'https://open.bigmodel.cn/api/paas/v4/chat/completions',
        model: 'glm-4',
        maxTokens: 2000,
        temperature: 0.8,
        topP: 0.8,
        isDefault: true,
        enabled: false,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      },
      {
        id: 'openai_gpt35',
        name: 'OpenAI GPT-3.5',
        provider: AIProvider.OPENAI,
        apiKey: '',
        apiUrl: 'https://api.openai.com/v1/chat/completions',
        model: 'gpt-3.5-turbo',
        maxTokens: 1500,
        temperature: 0.7,
        topP: 0.9,
        isDefault: false,
        enabled: false,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      },
      {
        id: 'baidu_ernie',
        name: '百度文心一言',
        provider: AIProvider.BAIDU,
        apiKey: '',
        apiUrl: 'https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions',
        model: 'ERNIE-Bot-turbo',
        maxTokens: 1500,
        temperature: 0.8,
        isDefault: false,
        enabled: false,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      }
    ];

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Initialized ${this.modelConfigs.length} default AI model configs`);
  }

  /**
   * 设置模型配置
   */
  async setModelConfig(config: AIModelConfig): Promise<void> {
    const index = this.modelConfigs.findIndex(c => c.id === config.id);
    if (index >= 0) {
      this.modelConfigs[index] = { ...config, updatedAt: new Date().toISOString() };
    } else {
      this.modelConfigs.push(config);
    }

    if (config.isDefault) {
      this.defaultConfig = config;
      // 将其他配置的默认状态设为false
      this.modelConfigs.forEach(c => {
        if (c.id !== config.id) {
          c.isDefault = false;
        }
      });
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Updated AI model config: ${config.name}`);
  }

  /**
   * 获取所有模型配置
   */
  getModelConfigs(): AIModelConfig[] {
    return [...this.modelConfigs];
  }

  /**
   * 获取默认模型配置
   */
  getDefaultConfig(): AIModelConfig | null {
    // 优先使用ModelConfigService的配置
    const currentConfig = this.modelConfigService.getCurrentConfig();
    if (currentConfig) {
      // 将ModelConfig转换为AIModelConfig格式
      const aiConfig: AIModelConfig = {
        id: `${currentConfig.provider}_${currentConfig.modelId}`,
        name: `${this.getProviderName(currentConfig.provider)} (${currentConfig.modelId})`,
        provider: this.mapProviderToAIProvider(currentConfig.provider),
        apiKey: currentConfig.apiKey,
        apiUrl: currentConfig.baseUrl || this.getDefaultApiUrl(currentConfig.provider),
        model: currentConfig.modelId,
        maxTokens: currentConfig.maxTokens || 2000,
        temperature: currentConfig.temperature || 0.8,
        topP: 0.8,
        isDefault: true,
        enabled: true,
        createdAt: new Date().toISOString(),
        updatedAt: new Date().toISOString()
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[AIService] Using ModelConfigService config: ${aiConfig.name}, Model: ${aiConfig.model}, Provider: ${currentConfig.provider}, API: ${aiConfig.apiUrl}`);
      return aiConfig;
    }

    // 回退到本地配置
    return this.defaultConfig || this.modelConfigs.find(c => c.enabled) || null;
  }

  /**
   * 将ModelProvider映射到AIProvider
   */
  private mapProviderToAIProvider(provider: string): AIProvider {
    switch (provider) {
      case 'zhipu':
        return AIProvider.CUSTOM;
      case 'openai':
        return AIProvider.OPENAI;
      case 'baidu':
        return AIProvider.BAIDU;
      default:
        return AIProvider.CUSTOM;
    }
  }

  /**
   * 获取提供商显示名称
   */
  private getProviderName(provider: string): string {
    switch (provider) {
      case 'zhipu':
        return '智谱AI';
      case 'openai':
        return 'OpenAI';
      case 'baidu':
        return '百度';
      case 'deepseek':
        return 'DeepSeek';
      case 'kimi':
        return 'Kimi';
      case 'claude':
        return 'Claude';
      case 'doubao':
        return '豆包';
      case 'qwen':
        return '通义千问';
      default:
        return '自定义';
    }
  }

  /**
   * 获取默认API地址
   */
  private getDefaultApiUrl(provider: string): string {
    switch (provider) {
      case 'zhipu':
        return 'https://open.bigmodel.cn/api/paas/v4/chat/completions';
      case 'openai':
        return 'https://api.openai.com/v1/chat/completions';
      case 'baidu':
        return 'https://aip.baidubce.com/rpc/2.0/ai_custom/v1/wenxinworkshop/chat/completions';
      case 'deepseek':
        return 'https://api.deepseek.com/v1/chat/completions';
      case 'kimi':
        return 'https://api.moonshot.cn/v1/chat/completions';
      default:
        return '';
    }
  }

  /**
   * 生成祝福语
   */
  async generateGreeting(
    params: GreetingGenerateParams,
    streamMode: StreamMode = StreamMode.NONE,
    onStreamUpdate?: (state: StreamState) => void
  ): Promise<string> {
    const config = this.getDefaultConfig();
    if (!config || !config.enabled) {
      throw new Error('没有可用的AI模型配置');
    }

    const sessionId = this.generateSessionId();
    const startTime = Date.now();

    try {
      // 创建生成会话
      const session = this.createGenerationSession(sessionId, params.contact.id, 'greeting', params.occasion);

      // 构建祝福语生成提示词
      const prompt = this.buildGreetingPrompt(params);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[AIService] Generating greeting - Model: ${config.model}, Provider: ${config.provider}, API: ${config.apiUrl}, Stream: ${streamMode}, Occasion: ${params.occasion}, Style: ${params.style}`);

      let response: string;
      if (streamMode === StreamMode.NONE) {
        response = await this.generateNormalResponse(config, prompt);
      } else {
        response = await this.generateStreamResponse(config, prompt, sessionId, streamMode, onStreamUpdate);
      }

      // 记录生成历史
      const history: AIGenerationHistory = {
        id: this.generateId(),
        type: 'greeting',
        contactId: params.contact.id,
        prompt,
        response,
        modelUsed: config.model,
        tokensUsed: this.estimateTokens(prompt + response),
        responseTime: Date.now() - startTime,
        isStreamed: streamMode !== StreamMode.NONE,
        isFavorited: false,
        createdAt: new Date().toISOString()
      };

      this.generationHistory.push(history);
      this.updateGenerationSession(sessionId, prompt, response, history.tokensUsed, history.responseTime);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Generated greeting successfully in ${history.responseTime}ms`);
      return response;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate greeting: ${error}`);
      throw new Error(`生成祝福语失败: ${error}`);
    } finally {
      this.cleanupStreamState(sessionId);
    }
  }

  /**
   * 生成礼物推荐
   */
  async generateGiftRecommendation(
    request: GiftRecommendationRequest,
    streamMode: StreamMode = StreamMode.NONE,
    onStreamUpdate?: (state: StreamState) => void
  ): Promise<GiftRecommendation[]> {
    const config = this.getDefaultConfig();
    if (!config || !config.enabled) {
      throw new Error('没有可用的AI模型配置');
    }

    const sessionId = this.generateSessionId();
    const startTime = Date.now();

    try {
      // 构建礼物推荐提示词
      const prompt = this.buildGiftRecommendationPrompt(request);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Generating gift recommendations with model: ${config.model}`);

      let response: string;
      if (streamMode === StreamMode.NONE) {
        response = await this.generateNormalResponse(config, prompt);
      } else {
        response = await this.generateStreamResponse(config, prompt, sessionId, streamMode, onStreamUpdate);
      }

      // 解析礼物推荐响应
      const recommendations = this.parseGiftRecommendations(response, request);

      // 记录生成历史
      const history: AIGenerationHistory = {
        id: this.generateId(),
        type: 'gift',
        contactId: request.contactId,
        prompt,
        response,
        modelUsed: config.model,
        tokensUsed: this.estimateTokens(prompt + response),
        responseTime: Date.now() - startTime,
        isStreamed: streamMode !== StreamMode.NONE,
        isFavorited: false,
        createdAt: new Date().toISOString()
      };

      this.generationHistory.push(history);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Generated ${recommendations.length} gift recommendations in ${history.responseTime}ms`);
      return recommendations;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate gift recommendations: ${error}`);
      throw new Error(`生成礼物推荐失败: ${error}`);
    } finally {
      this.cleanupStreamState(sessionId);
    }
  }

  /**
   * 构建祝福语生成提示词
   */
  private buildGreetingPrompt(params: GreetingGenerateParams): string {
    const contact = params.contact;
    const age = contact.birthday?.age ? `${contact.birthday.age}岁` : '年龄未知';
    const relation = this.getRelationText(contact.relation);
    const style = this.getStyleText(params.style);
    const occasion = this.getOccasionText(params.occasion);

    // 添加时间戳和随机元素确保每次生成不同
    const timestamp = Date.now();
    const randomSeed = Math.floor(Math.random() * 1000);

    // 获取历史生成记录数量用于避免重复
    const historyCount = this.generationHistory.filter(h =>
      h.contactId === contact.id && h.type === 'greeting'
    ).length;

    let prompt = `请为以下联系人生成一份${style}的${occasion}祝福语：

联系人信息：
- 姓名：${contact.name}
- 关系：${relation}
- 年龄：${age}
- 性别：${contact.gender || '未知'}`;

    if (contact.interests && contact.interests.length > 0) {
      prompt += `\n- 兴趣爱好：${contact.interests.join('、')}`;
    }

    if (contact.favoriteFoods && contact.favoriteFoods.length > 0) {
      prompt += `\n- 喜好：${contact.favoriteFoods.join('、')}`;
    }

    if (contact.occupation) {
      prompt += `\n- 职业：${contact.occupation}`;
    }

    prompt += `\n\n生成要求：
1. 风格：${style}
2. 场合：${occasion}
3. 语言：中文
4. 长度：80-150字
5. ${params.includeEmoji ? '包含适当的表情符号' : '不使用表情符号'}
6. ${params.includeAge ? '在祝福语中体现年龄信息' : ''}
7. ${params.includeRelation ? '体现你们的关系' : ''}
8. 真诚、个性化、有温度
9. 请确保内容完全原创，避免使用通用模板
10. 每次生成都要有不同的表达方式和角度`;

    // 根据历史记录数量添加多样性要求
    if (historyCount > 0) {
      prompt += `\n11. 这是第${historyCount + 1}次为${contact.name}生成祝福语，请采用全新的表达思路和词汇`;
    }

    // 添加创意引导词
    const creativityPrompts = [
      '从温暖的回忆开始',
      '用诗意的语言表达',
      '结合季节特色',
      '加入对未来的美好祝愿',
      '用幽默轻松的语调',
      '表达深深的关怀之情'
    ];
    const selectedCreativity = creativityPrompts[randomSeed % creativityPrompts.length];
    prompt += `\n12. 创意方向：${selectedCreativity}`;

    if (params.customPrompt) {
      prompt += `\n额外要求：${params.customPrompt}`;
    }

    prompt += `\n\n生成标识：${timestamp}-${randomSeed}（确保唯一性）
请直接输出祝福语内容，不需要其他说明文字。`;

    return prompt;
  }

  /**
   * 构建礼物推荐提示词
   */
  private buildGiftRecommendationPrompt(request: GiftRecommendationRequest): string {
    const age = request.age ? `${request.age}岁` : '年龄未知';
    const budget = this.getPriceRangeText(request.budget);
    const occasion = this.getOccasionText(request.occasion);

    let prompt = `请为以下联系人推荐3-5个${occasion}礼物：

联系人信息：
- 关系：${request.relationship}
- 年龄：${age}
- 性别：${request.gender || '未知'}
- 预算范围：${budget}`;

    if (request.interests && request.interests.length > 0) {
      prompt += `\n- 兴趣爱好：${request.interests.join('、')}`;
    }

    if (request.preferences && request.preferences.length > 0) {
      prompt += `\n- 偏好：${request.preferences.join('、')}`;
    }

    prompt += `\n\n请为每个礼物推荐提供以下信息（使用JSON格式）：
{
  "recommendations": [
    {
      "name": "礼物名称",
      "description": "详细描述（50-80字）",
      "type": "礼物类型",
      "estimatedPrice": "预估价格",
      "reasoning": "推荐理由（80-120字）",
      "suitability": 8,
      "tags": ["标签1", "标签2"],
      "personalizedNote": "个性化说明（40-60字）"
    }
  ]
}

推荐要求：
1. 符合预算范围
2. 适合年龄和关系
3. 考虑兴趣和偏好
4. 实用且有意义
5. 容易购买到

${request.customRequirements ? `\n额外要求：${request.customRequirements}` : ''}`;

    return prompt;
  }

  /**
   * 生成普通响应（非流式）
   */
  private async generateNormalResponse(config: AIModelConfig, prompt: string): Promise<string> {
    const requestBody = this.buildRequestBody(config, prompt, false);

    const httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(config.apiUrl!, {
        method: http.RequestMethod.POST,
        header: this.buildHeaders(config),
        extraData: JSON.stringify(requestBody),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 30000,
        readTimeout: 60000
      });

      if (response.responseCode !== 200) {
        throw new Error(`HTTP ${response.responseCode}: ${response.result}`);
      }

      const result = JSON.parse(response.result as string);
      return this.extractResponseContent(result, config.provider);

    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 生成流式响应
   */
  private async generateStreamResponse(
    config: AIModelConfig,
    prompt: string,
    sessionId: string,
    streamMode: StreamMode,
    onStreamUpdate?: (state: StreamState) => void
  ): Promise<string> {
    // 先获取完整响应
    const fullResponse = await this.generateNormalResponse(config, prompt);

    // 模拟流式输出
    return new Promise((resolve, reject) => {
      this.simulateStreamOutput(fullResponse, sessionId, streamMode, onStreamUpdate)
        .then(resolve)
        .catch(reject);
    });
  }

  /**
   * 模拟流式输出
   */
  private async simulateStreamOutput(
    fullText: string,
    sessionId: string,
    mode: StreamMode,
    onUpdate?: (state: StreamState) => void
  ): Promise<string> {
    const delay = mode === StreamMode.TYPING ? 50 : mode === StreamMode.WORD_BY_WORD ? 100 : 300;
    const units = mode === StreamMode.SENTENCE ? fullText.split(/[。！？]/) : fullText.split('');

    let currentText = '';

    for (let i = 0; i < units.length; i++) {
      const unit = units[i];
      currentText += unit;

      const state: StreamState = {
        isStreaming: i < units.length - 1,
        currentText,
        fullText,
        progress: (i + 1) / units.length,
        wordIndex: i,
        estimatedTimeRemaining: (units.length - i - 1) * delay
      };

      this.streamStates.set(sessionId, state);
      onUpdate?.(state);

      if (i < units.length - 1) {
        await new Promise(resolve => setTimeout(resolve, delay));
      }
    }

    return fullText;
  }

  /**
   * 构建请求体
   */
  private buildRequestBody(config: AIModelConfig, prompt: string, stream: boolean): Record<string, any> {
    const baseBody = {
      model: config.model,
      messages: [
        {
          role: 'user',
          content: prompt
        }
      ],
      max_tokens: config.maxTokens,
      temperature: config.temperature,
      stream
    };

    if (config.topP !== undefined) {
      baseBody['top_p'] = config.topP;
    }

    return baseBody;
  }

  /**
   * 构建请求头
   */
  private buildHeaders(config: AIModelConfig): Record<string, string> {
    const headers: Record<string, string> = {
      'Content-Type': 'application/json'
    };

    switch (config.provider) {
      case AIProvider.OPENAI:
        headers['Authorization'] = `Bearer ${config.apiKey}`;
        break;
      case AIProvider.CUSTOM:
        headers['Authorization'] = `Bearer ${config.apiKey}`;
        break;
      case AIProvider.BAIDU:
        headers['Authorization'] = `Bearer ${config.apiKey}`;
        break;
      default:
        headers['Authorization'] = `Bearer ${config.apiKey}`;
    }

    return headers;
  }

  /**
   * 提取响应内容
   */
  private extractResponseContent(result: any, provider: AIProvider): string {
    try {
      switch (provider) {
        case AIProvider.OPENAI:
        case AIProvider.CUSTOM:
          return result.choices?.[0]?.message?.content || '';
        case AIProvider.BAIDU:
          return result.result || '';
        default:
          return result.choices?.[0]?.message?.content || result.result || '';
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to extract response content: ${error}`);
      return '';
    }
  }

  /**
   * 解析礼物推荐响应
   */
  private parseGiftRecommendations(response: string, request: GiftRecommendationRequest): GiftRecommendation[] {
    try {
      // 尝试从响应中提取JSON
      const jsonMatch = response.match(/\{[\s\S]*\}/);
      if (!jsonMatch) {
        // 如果没有JSON格式，则解析文本格式
        return this.parseTextGiftRecommendations(response, request);
      }

      const parsed = JSON.parse(jsonMatch[0]);
      const recommendations = parsed.recommendations || [];

      return recommendations.map((rec: any, index: number) => ({
        id: this.generateId(),
        name: rec.name || `推荐礼物 ${index + 1}`,
        description: rec.description || '',
        type: this.parseGiftType(rec.type),
        priceRange: request.budget || PriceRange.RANGE_100_300,
        estimatedPrice: rec.estimatedPrice || '未知',
        reasoning: rec.reasoning || '',
        suitability: rec.suitability || 7,
        tags: rec.tags || [],
        personalizedNote: rec.personalizedNote || '',
        createdAt: new Date().toISOString()
      }));

    } catch (error) {
      hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to parse JSON gift recommendations, using text parsing: ${error}`);
      return this.parseTextGiftRecommendations(response, request);
    }
  }

  /**
   * 解析文本格式的礼物推荐
   */
  private parseTextGiftRecommendations(response: string, request: GiftRecommendationRequest): GiftRecommendation[] {
    const lines = response.split('\n').filter(line => line.trim());
    const recommendations: GiftRecommendation[] = [];

    let currentRec: Partial<GiftRecommendation> = {};

    for (const line of lines) {
      if (line.includes('推荐') || line.match(/^\d+\./)) {
        if (currentRec.name) {
          recommendations.push(this.completeGiftRecommendation(currentRec, request));
        }
        currentRec = { name: line.replace(/^\d+\./, '').trim() };
      } else if (line.includes('描述') || line.includes('说明')) {
        currentRec.description = line.split('：')[1]?.trim() || line;
      } else if (line.includes('理由') || line.includes('推荐原因')) {
        currentRec.reasoning = line.split('：')[1]?.trim() || line;
      }
    }

    if (currentRec.name) {
      recommendations.push(this.completeGiftRecommendation(currentRec, request));
    }

    return recommendations.slice(0, 5); // 最多返回5个推荐
  }

  /**
   * 完善礼物推荐信息
   */
  private completeGiftRecommendation(partial: Partial<GiftRecommendation>, request: GiftRecommendationRequest): GiftRecommendation {
    return {
      id: this.generateId(),
      name: partial.name || '未知礼物',
      description: partial.description || '暂无描述',
      type: partial.type || GiftType.OTHER,
      priceRange: request.budget || PriceRange.RANGE_100_300,
      estimatedPrice: partial.estimatedPrice || '待询价',
      reasoning: partial.reasoning || '基于个人偏好推荐',
      suitability: partial.suitability || 7,
      tags: partial.tags || [],
      personalizedNote: partial.personalizedNote || '',
      createdAt: new Date().toISOString()
    };
  }

  /**
   * 解析礼物类型
   */
  private parseGiftType(typeStr: string): GiftType {
    const typeMap: Record<string, GiftType> = {
      '书籍': GiftType.BOOK,
      '电子产品': GiftType.ELECTRONICS,
      '服装': GiftType.CLOTHING,
      '首饰': GiftType.JEWELRY,
      '鲜花': GiftType.FLOWERS,
      '美食': GiftType.FOOD,
      '体验': GiftType.EXPERIENCE,
      '手工': GiftType.HANDMADE,
      '数码': GiftType.DIGITAL
    };

    for (const [key, value] of Object.entries(typeMap)) {
      if (typeStr?.includes(key)) {
        return value;
      }
    }

    return GiftType.OTHER;
  }

  /**
   * 获取关系文本
   */
  private getRelationText(relation: any): string {
    const relationMap: Record<string, string> = {
      'family': '家人',
      'friend': '朋友',
      'colleague': '同事',
      'other': '其他'
    };
    return relationMap[relation] || '朋友';
  }

  /**
   * 获取风格文本
   */
  private getStyleText(style: GreetingStyle): string {
    const styleMap: Record<GreetingStyle, string> = {
      [GreetingStyle.WARM]: '温馨',
      [GreetingStyle.FORMAL]: '正式',
      [GreetingStyle.HUMOROUS]: '幽默',
      [GreetingStyle.POETIC]: '诗意',
      [GreetingStyle.SIMPLE]: '简洁'
    };
    return styleMap[style] || '温馨';
  }

  /**
   * 获取场合文本
   */
  private getOccasionText(occasion: GreetingOccasion): string {
    const occasionMap: Record<GreetingOccasion, string> = {
      [GreetingOccasion.BIRTHDAY]: '生日',
      [GreetingOccasion.ANNIVERSARY]: '纪念日',
      [GreetingOccasion.HOLIDAY]: '节日',
      [GreetingOccasion.NEW_YEAR]: '新年',
      [GreetingOccasion.SPRING_FESTIVAL]: '春节',
      [GreetingOccasion.VALENTINE]: '情人节',
      [GreetingOccasion.MOTHER_DAY]: '母亲节',
      [GreetingOccasion.FATHER_DAY]: '父亲节',
      [GreetingOccasion.CHRISTMAS]: '圣诞节',
      [GreetingOccasion.GRADUATION]: '毕业',
      [GreetingOccasion.WEDDING]: '婚礼',
      [GreetingOccasion.OTHER]: '其他',
      [GreetingOccasion.CUSTOM]: '自定义'
    };
    return occasionMap[occasion] || '生日';
  }

  /**
   * 获取价格范围文本
   */
  private getPriceRangeText(range?: PriceRange): string {
    const rangeMap: Record<PriceRange, string> = {
      [PriceRange.UNDER_50]: '50元以下',
      [PriceRange.RANGE_50_100]: '50-100元',
      [PriceRange.RANGE_100_300]: '100-300元',
      [PriceRange.RANGE_300_500]: '300-500元',
      [PriceRange.RANGE_500_1000]: '500-1000元',
      [PriceRange.OVER_1000]: '1000元以上'
    };
    return range ? rangeMap[range] : '100-300元';
  }

  /**
   * 估算Token数量
   */
  private estimateTokens(text: string): number {
    // 简单估算：中文字符约等于1.5个token，英文单词约等于1个token
    const chineseChars = (text.match(/[\u4e00-\u9fa5]/g) || []).length;
    const englishWords = (text.match(/[a-zA-Z]+/g) || []).length;
    return Math.ceil(chineseChars * 1.5 + englishWords);
  }

  /**
   * 创建生成会话
   */
  private createGenerationSession(sessionId: string, contactId: string, type: 'greeting' | 'gift', occasion: GreetingOccasion): GenerationSession {
    const session: GenerationSession = {
      id: sessionId,
      contactId,
      type,
      occasion,
      iterations: [],
      currentIteration: 0,
      startedAt: new Date().toISOString(),
      lastActiveAt: new Date().toISOString(),
      isCompleted: false
    };

    this.generationSessions.set(sessionId, session);
    return session;
  }

  /**
   * 更新生成会话
   */
  private updateGenerationSession(sessionId: string, prompt: string, response: string, tokensUsed: number, responseTime: number): void {
    const session = this.generationSessions.get(sessionId);
    if (!session) return;

    const iteration: GenerationIteration = {
      id: this.generateId(),
      prompt,
      response,
      createdAt: new Date().toISOString(),
      tokensUsed,
      responseTime
    };

    session.iterations.push(iteration);
    session.currentIteration++;
    session.lastActiveAt = new Date().toISOString();
    session.isCompleted = true;
  }

  /**
   * 清理流式状态
   */
  private cleanupStreamState(sessionId: string): void {
    this.streamStates.delete(sessionId);
  }

  /**
   * 生成会话ID
   */
  private generateSessionId(): string {
    return `session_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`;
  }

  /**
   * 生成唯一ID
   */
  private generateId(): string {
    return `${Date.now()}_${Math.random().toString(36).substring(2, 11)}`;
  }

  /**
   * 获取生成历史
   */
  getGenerationHistory(): AIGenerationHistory[] {
    return [...this.generationHistory];
  }

  /**
   * 清理过期会话
   */
  cleanupExpiredSessions(): void {
    const now = Date.now();
    const expireTime = 30 * 60 * 1000; // 30分钟

    for (const [sessionId, session] of this.generationSessions.entries()) {
      const lastActive = new Date(session.lastActiveAt).getTime();
      if (now - lastActive > expireTime) {
        this.generationSessions.delete(sessionId);
        this.streamStates.delete(sessionId);
      }
    }
  }
}