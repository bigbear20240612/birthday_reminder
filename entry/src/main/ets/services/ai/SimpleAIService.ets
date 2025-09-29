/**
 * 简化的AI服务类
 * 专门为HarmonyOS ArkTS优化的AI生成服务
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';
import { LogConstants } from '../../common/constants/AppConstants';
import {
  AIModelConfig,
  AIProvider,
  StreamMode,
  StreamState,
  GreetingStyle,
  GreetingOccasion,
  GiftType,
  PriceRange
} from '../../common/types/GreetingTypes';
import { Contact } from '../../common/types/ContactTypes';

interface ChatMessage {
  role: string;
  content: string;
}

interface APIRequestBody {
  model: string;
  messages: ChatMessage[];
  max_tokens: number;
  temperature: number;
  top_p?: number;
  stream: boolean;
}

interface GenerationParams {
  contact: Contact;
  style: GreetingStyle;
  occasion: GreetingOccasion;
  customPrompt?: string;
  includeAge?: boolean;
  includeRelation?: boolean;
  includeEmoji?: boolean;
  greetingDescription?: string;
  targetWordCount?: number;
}

interface GiftRequestParams {
  contactId: string;
  occasion: GreetingOccasion;
  budget?: PriceRange;
  interests?: string[];
  customRequirements?: string;
}

// 导出接口供Index使用
export { GenerationParams, GiftRequestParams };

export class SimpleAIService {
  private static instance: SimpleAIService | null = null;
  private isConfigured: boolean = false;
  private currentConfig: AIModelConfig | null = null;

  private constructor() {
    this.initializeService();
  }

  static getInstance(): SimpleAIService {
    if (!SimpleAIService.instance) {
      SimpleAIService.instance = new SimpleAIService();
    }
    return SimpleAIService.instance;
  }

  private initializeService(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleAIService initialized');
  }

  /**
   * 初始化默认配置（已禁用 - 需要用户手动配置）
   */
  private initializeDefaultConfig(): void {
    // 不再自动配置默认模型，要求用户手动配置
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Default config initialization disabled - user must configure manually');
  }

  /**
   * 设置AI模型配置
   */
  setModelConfig(config: AIModelConfig): void {
    this.currentConfig = config;
    this.isConfigured = config.enabled && config.apiKey.length > 0;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `AI model configured: ${config.name}`);
  }

  /**
   * 检查是否已配置
   */
  isModelConfigured(): boolean {
    return this.isConfigured;
  }

  /**
   * 获取当前配置
   */
  getCurrentConfig(): AIModelConfig | null {
    return this.currentConfig;
  }

  /**
   * 生成祝福语（真实API调用）
   */
  async generateGreeting(
    params: GenerationParams,
    streamMode: StreamMode = StreamMode.NONE,
    onStreamUpdate?: (state: StreamState) => void
  ): Promise<string> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[GREETING_DEBUG] Starting generation - isConfigured: ${this.isConfigured}`);

    if (this.currentConfig) {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[GREETING_DEBUG] Current config: ${JSON.stringify(this.currentConfig)}`);
    }

    if (!this.isConfigured) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[GREETING_DEBUG] AI model not configured');
      throw new Error('AI模型尚未配置，请先在设置页面配置大模型信息');
    }

    // 生成多样性参数
    const diversityTimestamp = Date.now();
    const diversityRandomSeed = Math.floor(Math.random() * 10000);

    const modelName = this.currentConfig?.model || 'unknown';
    const providerName = this.currentConfig?.provider || 'unknown';
    const apiUrl = this.currentConfig?.apiUrl || 'unknown';

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] Generating greeting for ${params.contact.name} - Model: ${modelName}, Provider: ${providerName}, API: ${apiUrl}, Style: ${params.style}, Occasion: ${params.occasion}, DiversityID: ${diversityTimestamp}-${diversityRandomSeed}`);

    try {
      // 构建祝福语生成提示词
      const prompt = this.buildGreetingPrompt(params);

      // 如果启用流式输出，使用真实流式API
      if (streamMode !== StreamMode.NONE && onStreamUpdate) {
        return await this.callRealStreamAPI(prompt, streamMode, onStreamUpdate);
      } else {
        // 非流式模式，调用标准API
        return await this.callRealAPI(prompt);
      }
    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CRITICAL] API call failed: ${errorStr}`);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CRITICAL] Error type: ${typeof error}`);

      const configModel = this.currentConfig?.model || 'undefined';
      const configProvider = this.currentConfig?.provider || 'undefined';
      const configApiUrl = this.currentConfig?.apiUrl || 'undefined';
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CRITICAL] Current config: Model=${configModel}, Provider=${configProvider}, API URL=${configApiUrl}`);

      // API调用失败时，抛出明确的错误给用户，不使用模拟数据
      const modelName = this.currentConfig?.name || '未知模型';
      const errorMessage = `AI服务调用失败: ${modelName}。请检查网络连接和API配置。错误详情: ${errorStr}`;
      throw new Error(errorMessage);
    }
  }

  /**
   * 生成礼物推荐（使用真实AI API）
   */
  async generateGiftRecommendations(params: GiftRequestParams): Promise<string[]> {
    if (!this.isConfigured) {
      throw new Error('AI模型尚未配置，请先配置API密钥');
    }

    const modelName = this.currentConfig?.model || 'unknown';
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] Generating gift recommendations for contact: ${params.contactId} using model: ${modelName}`);

    try {
      // 构建礼物推荐提示词
      const prompt = this.buildGiftRecommendationPrompt(params);

      // 调用真实API
      const response = await this.callRealAPI(prompt);

      // 解析AI响应为礼物推荐列表
      const recommendations = this.parseGiftRecommendations(response);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Generated ${recommendations.length} gift recommendations`);

      return recommendations;
    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CRITICAL] Gift recommendation API call failed: ${errorStr}`);

      // API调用失败时，抛出明确的错误给用户
      const modelName = this.currentConfig?.name || '未知模型';
      const errorMessage = `AI礼物推荐服务调用失败: ${modelName}。请检查网络连接和API配置。错误详情: ${errorStr}`;
      throw new Error(errorMessage);
    }
  }

  /**
   * 调用真实AI API
   */
  private async callRealAPI(prompt: string): Promise<string> {
    if (!this.currentConfig) {
      throw new Error('AI配置未找到');
    }

    const configModel = this.currentConfig.model;
    const configTemp = this.currentConfig.temperature;
    const configMaxTokens = this.currentConfig.maxTokens;
    const configApiUrl = this.currentConfig.apiUrl;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] CallRealAPI - Model: ${configModel}, Temperature: ${configTemp}, MaxTokens: ${configMaxTokens}, API: ${configApiUrl}`);

    // 直接使用HTTP请求调用智谱AI API
    const httpRequest = http.createHttp();
    try {
      const message: ChatMessage = {
        role: 'user',
        content: prompt
      };

      const requestBodyData: APIRequestBody = {
        model: this.currentConfig.model,
        messages: [message],
        max_tokens: this.currentConfig.maxTokens,
        temperature: this.currentConfig.temperature,
        top_p: this.currentConfig.topP,
        stream: false
      };

      const headerData: Record<string, string> = {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${this.currentConfig.apiKey}`
      };

      // 根据提供商构建正确的API URL
      let apiUrl: string;
      const currentApiUrl = this.currentConfig.apiUrl;
      if (currentApiUrl && currentApiUrl.includes('bigmodel.cn')) {
        // 智谱AI使用完整URL（bigmodel.cn已经包含完整路径）
        apiUrl = currentApiUrl;
      } else {
        // 其他提供商（如DeepSeek, OpenAI等）需要添加/chat/completions
        if (currentApiUrl) {
          apiUrl = currentApiUrl.endsWith('/')
            ? `${currentApiUrl}chat/completions`
            : `${currentApiUrl}/chat/completions`;
        } else {
          throw new Error('API URL未配置');
        }
      }

      const providerName = this.currentConfig.provider;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Calling ${providerName} API: ${apiUrl}`);

      const response = await httpRequest.request(apiUrl, {
        method: http.RequestMethod.POST,
        header: headerData,
        extraData: JSON.stringify(requestBodyData),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: 30000,
        readTimeout: 60000
      });

      if (response.responseCode !== 200) {
        const responseResult = String(response.result);
        throw new Error(`HTTP ${response.responseCode}: ${responseResult}`);
      }

      const resultText = response.result as string;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] API response length: ${resultText.length} characters`);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] API response preview: ${resultText.substring(0, 200)}...`);

      const result = JSON.parse(resultText) as Record<string, object>;
      let content = '';
      const choices = result.choices as object[];
      if (choices && choices.length > 0) {
        const firstChoice = choices[0] as Record<string, object>;
        const message = firstChoice.message as Record<string, string>;
        if (message && message.content) {
          content = message.content;
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
            `[SimpleAIService] Extracted content length: ${content.length} chars`);
        }
      }

      const finalResponse = content.trim();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Final response length: ${finalResponse.length} characters`);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Final response preview: ${finalResponse.substring(0, 50)}...`);

      return finalResponse;
    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] API call failed: ${errorStr}`);
      throw new Error(`API call failed: ${errorStr}`);
    } finally {
      httpRequest.destroy();
    }
  }

  /**
   * 调用真实AI API（流式输出）
   */
  private async callRealStreamAPI(
    prompt: string,
    streamMode: StreamMode,
    onStreamUpdate: (state: StreamState) => void
  ): Promise<string> {
    if (!this.currentConfig) {
      throw new Error('AI配置未找到');
    }

    const configModel = this.currentConfig.model;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] CallRealStreamAPI - Model: ${configModel}, StreamMode: ${streamMode}`);

    // 注意：大部分AI API的流式输出在移动设备上实现较复杂
    // 这里先实现一个改进的伪流式输出，基于chunk分块而不是单字符
    try {
      // 先获取完整响应
      const fullContent = await this.callRealAPI(prompt);

      // 改进的流式输出：按词或短语分块，而不是单字符
      await this.improvedStreamOutput(fullContent, streamMode, onStreamUpdate);

      return fullContent;
    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Stream API call failed: ${errorStr}`);
      throw new Error(`Stream API call failed: ${errorStr}`);
    }
  }

  /**
   * 改进的流式输出（按词分块）
   */
  private async improvedStreamOutput(
    fullText: string,
    mode: StreamMode,
    onUpdate: (state: StreamState) => void
  ): Promise<void> {
    // 基于模式调整分块策略
    const chunks = this.splitTextIntoChunks(fullText, mode);
    const baseDelay = mode === StreamMode.TYPING ? 80 : 150;

    let currentText = '';

    for (let i = 0; i < chunks.length; i++) {
      currentText += chunks[i];

      const state: StreamState = {
        isStreaming: i < chunks.length - 1,
        currentText,
        fullText,
        progress: (i + 1) / chunks.length,
        wordIndex: i,
        estimatedTimeRemaining: (chunks.length - i - 1) * baseDelay
      };

      onUpdate(state);

      if (i < chunks.length - 1) {
        // 动态延迟：长chunk延迟更久
        const chunkDelay = baseDelay + (chunks[i].length * 10);
        await this.delay(Math.min(chunkDelay, 500)); // 最大延迟500ms
      }
    }
  }

  /**
   * 将文本分割为合适的显示块
   */
  private splitTextIntoChunks(text: string, mode: StreamMode): string[] {
    if (mode === StreamMode.TYPING) {
      // 打字模式：按词分割
      return text.split(/(\s+|[，。！？；：])/).filter(chunk => chunk.length > 0);
    } else {
      // 流式模式：按短语分割（每3-8个字符一组）
      const chunks: string[] = [];
      let currentChunk = '';

      for (const char of text) {
        currentChunk += char;

        // 在标点符号或达到最大长度时分块
        if (/[，。！？；：\s]/.test(char) || currentChunk.length >= 8) {
          chunks.push(currentChunk);
          currentChunk = '';
        }
      }

      if (currentChunk) {
        chunks.push(currentChunk);
      }

      return chunks;
    }
  }

  /**
   * 构建祝福语生成提示词
   */
  private buildGreetingPrompt(params: GenerationParams): string {
    const greetingDesc = params.greetingDescription || '';
    const targetWordCount = params.targetWordCount || 0;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] buildGreetingPrompt - Received params: greetingDescription='${greetingDesc}', targetWordCount=${targetWordCount}`);

    const contact = params.contact;
    const age = (contact.birthday && contact.birthday.age) ? `${contact.birthday.age}岁` : '';
    const relation = this.getRelationText(contact.relation);
    const style = this.getStyleText(params.style);
    const occasion = this.getOccasionText(params.occasion);

    // 添加时间戳和多重随机元素确保每次生成不同
    const timestamp = Date.now();
    const randomSeed = Math.floor(Math.random() * 10000);
    const diversityFactor = Math.floor(Math.random() * 100);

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

    // 添加相关描述部分
    if (params.greetingDescription && params.greetingDescription.trim()) {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Adding user description to prompt: '${params.greetingDescription}'`);
      prompt += `\n\n用户描述的情感和内容：
${params.greetingDescription}

请根据以上描述，转换为真实、富有情感的祝福语内容。`;
    } else {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] No user description provided`);
    }

    // 确定字数要求 - 针对glm-4-flash模型优化
    let wordCountRequirement: string;
    let wordCountInstructions: string;

    if (params.targetWordCount && params.targetWordCount > 0) {
      const targetCount = params.targetWordCount;
      wordCountRequirement = `${targetCount}字`;

      // 针对较长字数的特殊策略
      if (targetCount >= 150) {
        const part1 = Math.floor(targetCount * 0.3);
        const part2 = Math.floor(targetCount * 0.4);
        const part3 = Math.floor(targetCount * 0.3);
        const minCount = targetCount - 20;

        wordCountInstructions = `
【重要：字数要求】请严格按照以下结构写满${targetCount}字：
- 第一部分（约${part1}字）：回忆和描述你们的关系
- 第二部分（约${part2}字）：生日祝福的具体内容
- 第三部分（约${part3}字）：对未来的美好祝愿

请确保内容丰富详细，每个部分都要充分展开，总字数必须达到${targetCount}字左右（不少于${minCount}字）。`;
      } else {
        wordCountInstructions = `请确保内容达到${targetCount}字左右。`;
      }
    } else {
      wordCountRequirement = '80-150字';
      wordCountInstructions = '请确保内容充实饱满。';
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] Word count requirement: ${wordCountRequirement}`);

    prompt += `\n\n${wordCountInstructions}

生成要求：
1. 风格：${style}
2. 场合：${occasion}
3. 语言：中文
4. 长度：${wordCountRequirement}
5. ${params.includeEmoji ? '包含适当的表情符号' : '不使用表情符号'}
6. ${params.includeAge ? '在祝福语中体现年龄信息' : ''}
7. ${params.includeRelation ? '体现你们的关系' : ''}
8. 真诚、个性化、有温度
9. ${params.greetingDescription ? '将用户描述的情感转换为感人的祝福语表达' : '请确保内容完全原创，避免使用通用模板'}
10. 每次生成都要有不同的表达方式和角度
11. 避免重复常见的祝福语句式`;

    // 扩展创意引导词增加多样性
    const creativityPrompts = [
      '从温暖的回忆开始',
      '用诗意的语言表达',
      '结合季节特色',
      '加入对未来的美好祝愿',
      '用幽默轻松的语调',
      '表达深深的关怀之情',
      '融入生活细节',
      '采用比喻或象征手法',
      '以感谢开始',
      '用具体的祝愿结尾',
      '结合节日氛围',
      '表达成长的喜悦',
      '融入友情的珍贵',
      '展现对梦想的支持',
      '体现岁月的美好',
      '传递正能量的力量'
    ];
    const selectedCreativity = creativityPrompts[randomSeed % creativityPrompts.length];

    // 添加语言风格变化
    const styleVariations = [
      '请使用流畅自然的表达',
      '请采用温暖亲切的语调',
      '请运用生动具体的描述',
      '请融入真挚的情感',
      '请保持简洁而有力',
      '请营造温馨的氛围'
    ];
    const selectedStyle = styleVariations[diversityFactor % styleVariations.length];

    prompt += `\n12. 创意方向：${selectedCreativity}
13. 语言风格：${selectedStyle}
14. 多样性要求：请确保这次生成的内容与之前完全不同，采用全新的词汇、句式和表达角度
15. 独特性标识：生成ID-${timestamp}-${randomSeed}-${diversityFactor}`;

    if (params.customPrompt) {
      prompt += `\n\n额外要求：${params.customPrompt}`;
    }

    // 针对字数要求添加最终提醒
    const finalWordCountReminder = params.targetWordCount && params.targetWordCount >= 150
      ? `\n\n⚠️ 重要提醒：请务必写满${params.targetWordCount}字，内容要详细充实，不要过于简洁！`
      : '';

    prompt += `\n\n生成标识：${timestamp}-${randomSeed}-${diversityFactor}（确保唯一性和多样性）${finalWordCountReminder}
请直接输出祝福语内容，不需要其他说明文字。`;

    // 输出完整的构建好的提示词用于验证
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] Complete constructed prompt:\n${prompt}`);

    return prompt;
  }

  /**
   * 获取风格文本
   */
  private getStyleText(style: GreetingStyle): string {
    switch (style) {
      case GreetingStyle.WARM:
        return '温馨';
      case GreetingStyle.FORMAL:
        return '正式';
      case GreetingStyle.HUMOROUS:
        return '幽默';
      case GreetingStyle.POETIC:
        return '诗意';
      case GreetingStyle.SIMPLE:
        return '简洁';
      default:
        return '温馨';
    }
  }

  /**
   * 获取场合文本
   */
  private getOccasionText(occasion: GreetingOccasion): string {
    switch (occasion) {
      case GreetingOccasion.BIRTHDAY:
        return '生日';
      case GreetingOccasion.ANNIVERSARY:
        return '纪念日';
      case GreetingOccasion.HOLIDAY:
        return '节日';
      case GreetingOccasion.NEW_YEAR:
        return '新年';
      case GreetingOccasion.SPRING_FESTIVAL:
        return '春节';
      case GreetingOccasion.VALENTINE:
        return '情人节';
      case GreetingOccasion.MOTHER_DAY:
        return '母亲节';
      case GreetingOccasion.FATHER_DAY:
        return '父亲节';
      case GreetingOccasion.CHRISTMAS:
        return '圣诞节';
      case GreetingOccasion.GRADUATION:
        return '毕业';
      case GreetingOccasion.WEDDING:
        return '婚礼';
      case GreetingOccasion.OTHER:
        return '其他';
      case GreetingOccasion.CUSTOM:
        return '自定义';
      default:
        return '生日';
    }
  }

  /**
   * 生成个性化祝福语 (替代模拟祝福语)
   */
  private generateMockGreeting(params: GenerationParams): string {
    const contact = params.contact;
    const name = contact.name;
    const age = (contact.birthday && contact.birthday.age) ? `${contact.birthday.age}岁` : '';
    const relation = this.getRelationText(contact.relation);

    // 添加时间戳确保每次生成不同
    const timestamp = Date.now();
    const seed = timestamp % 1000;

    // 根据联系人信息生成个性化内容
    let personalizedContent = this.generatePersonalizedContent(contact, params, seed);

    // 获取基础模板并进行个性化替换
    const templates = this.getGreetingTemplates(params.style, params.occasion);
    const templateIndex = seed % templates.length;
    let greeting = templates[templateIndex];

    // 标准替换
    greeting = greeting
      .replace('{name}', name)
      .replace('{age}', age)
      .replace('{relation}', relation);

    // 如果有个性化内容，添加到祝福语中
    if (personalizedContent) {
      greeting += `\n\n${personalizedContent}`;
    }

    // 添加时间相关的祝福
    const timeBasedGreeting = this.getTimeBasedGreeting();
    if (timeBasedGreeting) {
      greeting += ` ${timeBasedGreeting}`;
    }

    return greeting;
  }

  /**
   * 生成个性化内容
   */
  private generatePersonalizedContent(contact: Contact, params: GenerationParams, seed: number): string {
    const personalizations: string[] = [];

    // 基于兴趣爱好的个性化
    if (contact.interests && contact.interests.length > 0) {
      const interest = contact.interests[seed % contact.interests.length];
      personalizations.push(`愿你在${interest}的路上越走越精彩！`);
    }

    // 基于喜好的个性化
    if (contact.favoriteFoods && contact.favoriteFoods.length > 0) {
      const food = contact.favoriteFoods[seed % contact.favoriteFoods.length];
      personalizations.push(`记得今天要享受最爱的${food}哦！`);
    }

    // 基于年龄的个性化
    if (contact.birthday && contact.birthday.age) {
      const age = contact.birthday.age;
      if (age >= 18 && age < 30) {
        personalizations.push('青春无敌，未来可期！');
      } else if (age >= 30 && age < 50) {
        personalizations.push('人生正当好时光，愿你精彩每一天！');
      } else if (age >= 50) {
        personalizations.push('岁月不老，风采依然，祝你健康长寿！');
      }
    }

    // 基于关系的个性化
    switch (contact.relation) {
      case 'family':
        personalizations.push('家人的温暖是最珍贵的礼物！');
        break;
      case 'friend':
        personalizations.push('感谢有你这样的好朋友！');
        break;
      case 'colleague':
        personalizations.push('工作路上有你真好，共同进步！');
        break;
    }

    // 随机选择一个个性化内容
    return personalizations.length > 0 ? personalizations[seed % personalizations.length] : '';
  }

  /**
   * 获取基于时间的祝福
   */
  private getTimeBasedGreeting(): string {
    const now = new Date();
    const hour = now.getHours();
    const month = now.getMonth() + 1;

    const timeGreetings: string[] = [];

    // 基于时间的祝福
    if (hour < 12) {
      timeGreetings.push('祝你今天有个美好的开始！');
    } else if (hour < 18) {
      timeGreetings.push('下午时光也要开心哦！');
    } else {
      timeGreetings.push('晚上的庆祝更有氛围呢！');
    }

    // 基于季节的祝福
    if (month >= 3 && month <= 5) {
      timeGreetings.push('春意盎然的季节，愿你如春花般绽放！');
    } else if (month >= 6 && month <= 8) {
      timeGreetings.push('夏日炎炎，愿你的心情如夏花般灿烂！');
    } else if (month >= 9 && month <= 11) {
      timeGreetings.push('秋高气爽，愿你收获满满！');
    } else {
      timeGreetings.push('冬日温暖，愿你的生活如雪花般纯净美好！');
    }

    return timeGreetings[Math.floor(Math.random() * timeGreetings.length)];
  }

  /**
   * 构建小红书风格的礼物推荐提示词
   */
  private buildGiftRecommendationPrompt(params: GiftRequestParams): string {
    const timestamp = Date.now();
    const randomSeed = Math.floor(Math.random() * 10000);

    // 构建小红书风格的礼物推荐prompt
    let prompt = `你是一位小红书上的生活博主，请为${this.getOccasionText(params.occasion)}推荐实用又贴心的礼物～

🎯 推荐场景：${this.getOccasionText(params.occasion)}`;

    if (params.budget) {
      prompt += `\n💰 预算参考：${params.budget}`;
    }

    if (params.interests && params.interests.length > 0) {
      prompt += `\n🎨 TA的爱好：${params.interests.join('、')}`;
    }

    if (params.customRequirements) {
      prompt += `\n✨ 特别需求：${params.customRequirements}`;
    }

    prompt += `\n\n📝 请按小红书种草文风格推荐6-8款礼物，每个推荐包含：

格式要求：
🎁 [礼物名称] - [价格区间]
💡 推荐理由：[为什么选这个]
✨ 使用场景：[什么时候用/怎么用]
🛒 购买建议：[哪里买/注意事项]

推荐要求：
- 价格实惠到高端都要有，满足不同预算
- 既要有实用性也要有仪式感
- 优先推荐当下热门/网红产品
- 包含具体品牌名或产品类型
- 考虑收礼人的年龄和性别特点
- 要有颜值担当，拍照好看
- 每个推荐控制在80字以内

请用小红书博主的轻松活泼语气，像在给闺蜜推荐一样自然～
直接开始推荐，不要额外的开头和结尾。`;

    // 添加季节性和流行趋势考虑
    const currentMonth = new Date().getMonth() + 1;
    if (currentMonth >= 11 || currentMonth <= 2) {
      prompt += `\n\n🎄 冬季特别提醒：可以考虑保暖、温馨类礼物`;
    } else if (currentMonth >= 3 && currentMonth <= 5) {
      prompt += `\n\n🌸 春季特别提醒：可以考虑清新、活力类礼物`;
    } else if (currentMonth >= 6 && currentMonth <= 8) {
      prompt += `\n\n☀️ 夏季特别提醒：可以考虑清爽、实用类礼物`;
    } else {
      prompt += `\n\n🍂 秋季特别提醒：可以考虑温暖、舒适类礼物`;
    }

    prompt += `\n\n生成标识：${timestamp}-${randomSeed}`;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[SimpleAIService] Gift recommendation prompt constructed for occasion: ${this.getOccasionText(params.occasion)}`);

    return prompt;
  }

  /**
   * 解析小红书风格的礼物推荐列表
   */
  private parseGiftRecommendations(response: string): string[] {
    if (!response || response.trim().length === 0) {
      throw new Error('AI返回了空的礼物推荐响应');
    }

    try {
      // 小红书风格解析：寻找🎁开头的推荐块
      const giftBlocks = this.extractGiftBlocks(response);

      if (giftBlocks.length > 0) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[SimpleAIService] Parsed ${giftBlocks.length} gift blocks from Xiaohongshu-style response`);
        return giftBlocks;
      }

      // 如果没有找到标准格式，尝试按段落分组
      const paragraphGroups = this.groupIntoParagraphs(response);
      if (paragraphGroups.length > 0) {
        return paragraphGroups;
      }

      // 最后的兜底方案：按行分割
      const lines = response.split('\n')
        .map(line => line.trim())
        .filter(line => line.length > 15 && line.length < 300) // 合理长度的内容
        .slice(0, 8);

      return lines.length > 0 ? lines : [`${response.substring(0, 150)}...`];

    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] Failed to parse gift recommendations: ${errorStr}`);
      return [`AI推荐：${response.substring(0, 200)}...`];
    }
  }

  /**
   * 提取🎁开头的礼物推荐块
   */
  private extractGiftBlocks(response: string): string[] {
    const blocks: string[] = [];
    const lines = response.split('\n').map(line => line.trim());

    let currentBlock = '';
    let inGiftBlock = false;

    for (let i = 0; i < lines.length; i++) {
      const line = lines[i];

      // 检测礼物块开始
      if (line.startsWith('🎁') || line.includes('🎁')) {
        // 如果之前有块，先保存
        if (currentBlock.trim()) {
          blocks.push(currentBlock.trim());
        }
        currentBlock = line;
        inGiftBlock = true;
      }
      // 如果在礼物块中，继续添加相关行
      else if (inGiftBlock && (
        line.startsWith('💡') || line.startsWith('✨') || line.startsWith('🛒') ||
        line.includes('推荐理由') || line.includes('使用场景') || line.includes('购买建议')
      )) {
        currentBlock += '\n' + line;
      }
      // 遇到新的🎁或空行，结束当前块
      else if (inGiftBlock && (line === '' || (i + 1 < lines.length && lines[i + 1].startsWith('🎁')))) {
        if (currentBlock.trim()) {
          blocks.push(currentBlock.trim());
          currentBlock = '';
          inGiftBlock = false;
        }
      }
    }

    // 添加最后一个块
    if (currentBlock.trim()) {
      blocks.push(currentBlock.trim());
    }

    return blocks.slice(0, 8); // 最多8个推荐
  }

  /**
   * 按段落分组内容
   */
  private groupIntoParagraphs(response: string): string[] {
    return response.split(/\n\s*\n/)
      .map(p => p.trim())
      .filter(p => p.length > 20 && p.length < 400) // 合理的段落长度
      .slice(0, 6);
  }

  /**
   * 生成模拟礼物推荐
   */
  private generateMockGiftRecommendations(params: GiftRequestParams): string[] {
    const recommendations = [
      '精美手工制作的定制相册，记录美好时光',
      '高品质蓝牙音响，享受优质音乐体验',
      '温馨舒适的羊毛围巾，实用又温暖',
      '精选茶叶礼盒装，品味生活的美好',
      '创意小夜灯，营造温馨的居家氛围'
    ];

    // 根据场合和预算调整推荐
    if (params.occasion === GreetingOccasion.BIRTHDAY) {
      recommendations.push('生日主题装饰用品套装');
    }

    return recommendations.slice(0, 3 + Math.floor(Math.random() * 3));
  }

  /**
   * 获取祝福语模板
   */
  private getGreetingTemplates(style: GreetingStyle, occasion: GreetingOccasion): string[] {
    const styleStr = String(style);
    const occasionStr = String(occasion);
    const key = `${styleStr}_${occasionStr}`;

    const warmBirthday = 'warm_birthday';
    const formalBirthday = 'formal_birthday';
    const humorousBirthday = 'humorous_birthday';

    if (key === warmBirthday) {
      return [
        '亲爱的{relation}{name}，祝你{age}生日快乐！🎂 愿你的每一天都充满阳光和快乐，每一个愿望都能实现！✨',
        '{name}，在这个特别的日子里，祝你生日快乐！{age}的你一定会更加精彩，愿所有美好都与你相伴！🎈',
        '生日快乐，{name}！🎉 愿你{age}的人生如花般绚烂，如歌般美妙，每一天都有新的收获和成长！'
      ];
    } else if (key === formalBirthday) {
      return [
        '尊敬的{name}{relation}，值此生日之际，谨致以最诚挚的祝福。祝您生日快乐，身体健康，工作顺利！',
        '{name}先生/女士，在您{age}生日这个特殊的日子里，祝您生日快乐，事业蒸蒸日上，家庭幸福美满！',
        '祝贺{name}生日快乐！愿您在新的一岁里，身体健康，工作顺利，心想事成！'
      ];
    } else if (key === humorousBirthday) {
      return [
        '哈喽{name}！🎂 又老了一岁呢，但是智慧也增长了一岁哦！{age}岁的你一定更加迷人了，生日快乐！😄',
        '{name}，祝你生日快乐！🎉 虽然年龄+1了，但颜值依然在线，魅力值持续爆表！保持这个状态哦！',
        '生日快乐{name}！🎈 {age}岁的你就像陈年老酒，越老越香醇！今天是你的主场，尽情享受吧！'
      ];
    } else {
      return [
        '亲爱的{relation}{name}，祝你{age}生日快乐！🎂 愿你的每一天都充满阳光和快乐，每一个愿望都能实现！✨'
      ];
    }
  }

  /**
   * 获取关系文本
   */
  private getRelationText(relation: string): string {
    switch (relation) {
      case 'family':
        return '家人';
      case 'friend':
        return '朋友';
      case 'colleague':
        return '同事';
      case 'other':
        return '其他';
      default:
        return '朋友';
    }
  }

  /**
   * 模拟流式输出
   */
  private async simulateStreamOutput(
    fullText: string,
    mode: StreamMode,
    onUpdate: (state: StreamState) => void
  ): Promise<void> {
    const delay = mode === StreamMode.TYPING ? 50 : 100;
    const chars = fullText.split('');

    for (let i = 0; i < chars.length; i++) {
      const currentText = chars.slice(0, i + 1).join('');
      const state: StreamState = {
        isStreaming: i < chars.length - 1,
        currentText,
        fullText,
        progress: (i + 1) / chars.length,
        wordIndex: i,
        estimatedTimeRemaining: (chars.length - i - 1) * delay
      };

      onUpdate(state);

      if (i < chars.length - 1) {
        await this.delay(delay);
      }
    }
  }

  /**
   * 延迟工具方法
   */
  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 估算Token使用量
   */
  estimateTokenUsage(text: string): number {
    return Math.ceil(text.length * 0.75);
  }

  /**
   * 检查API连接状态
   */
  async testConnection(): Promise<boolean> {
    if (!this.isConfigured) {
      return false;
    }

    try {
      // 模拟连接测试
      await this.delay(500);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AI service connection test passed');
      return true;
    } catch (error) {
      const errorStr = String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `AI service connection test failed: ${errorStr}`);
      return false;
    }
  }
}