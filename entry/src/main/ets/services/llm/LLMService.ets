/**
 * 大模型服务
 * 支持多个大模型提供商的统一接口
 */

import { http } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

// 大模型提供商枚举
export enum LLMProvider {
  ZHIPU = 'zhipu',      // 智谱AI
  DEEPSEEK = 'deepseek', // DeepSeek
  KIMI = 'kimi',         // Kimi月之暗面
  CUSTOM = 'custom'      // 自定义
}

// 大模型配置接口
export interface LLMConfig {
  provider: LLMProvider;
  apiKey: string;
  baseUrl?: string;
  model: string;
  maxTokens?: number;
  temperature?: number;
  enabled?: boolean;
  personalization?: boolean;
}

// 聊天消息接口
export interface ChatMessage {
  role: 'system' | 'user' | 'assistant';
  content: string;
}

// 聊天请求接口
export interface ChatRequest {
  messages: ChatMessage[];
  temperature?: number;
  maxTokens?: number;
  stream?: boolean;
}

// 聊天选择项接口
export interface ChatChoice {
  index: number;
  message: ChatMessage;
  finishReason: string;
}

// 聊天使用情况接口
export interface ChatUsage {
  promptTokens: number;
  completionTokens: number;
  totalTokens: number;
}

// 聊天响应接口
export interface ChatResponse {
  id: string;
  object: string;
  created: number;
  model: string;
  choices: ChatChoice[];
  usage?: ChatUsage;
}

// 聊天成功响应接口
export interface ChatSuccessResponse extends ChatResponse {
  success: boolean;
}

// 大模型信息接口
export interface LLMInfo {
  provider: LLMProvider;
  name: string;
  description: string;
  baseUrl: string;
  models: string[];
  defaultModel: string;
  website?: string;
}

// 大模型状态接口
export interface LLMStatus {
  configured: boolean;
  provider?: LLMProvider;
  lastUsed?: string;
  errorCount: number;
}

// HTTP头部类
export class HttpHeaders {
  private headers: Map<string, string> = new Map();
  
  set(key: string, value: string): void {
    this.headers.set(key, value);
  }
  
  get(key: string): string | undefined {
    return this.headers.get(key);
  }
  
  has(key: string): boolean {
    return this.headers.has(key);
  }
  
  delete(key: string): void {
    this.headers.delete(key);
  }
  
  clear(): void {
    this.headers.clear();
  }
  
  entries(): IterableIterator<[string, string]> {
    return this.headers.entries();
  }
}

// 请求体类
export class RequestBody {
  private data: Map<string, string | number | boolean | object> = new Map();
  
  set(key: string, value: string | number | boolean | object): void {
    this.data.set(key, value);
  }
  
  get(key: string): string | number | boolean | object | undefined {
    return this.data.get(key);
  }
  
  has(key: string): boolean {
    return this.data.has(key);
  }
  
  delete(key: string): void {
    this.data.delete(key);
  }
  
  clear(): void {
    this.data.clear();
  }
  
  toObject(): Record<string, string | number | boolean | object> {
    const obj: Record<string, string | number | boolean | object> = {};
    const iterator = this.data.entries();
    let result = iterator.next();
    while (!result.done) {
      const entry = result.value;
      obj[entry[0]] = entry[1];
      result = iterator.next();
    }
    return obj;
  }
}

// 提供商映射类
export class ProviderMap {
  private providers: Map<string, LLMInfo> = new Map();
  
  set(provider: string, info: LLMInfo): void {
    this.providers.set(provider, info);
  }
  
  get(provider: string): LLMInfo | undefined {
    return this.providers.get(provider);
  }
  
  has(provider: string): boolean {
    return this.providers.has(provider);
  }
  
  delete(provider: string): void {
    this.providers.delete(provider);
  }
  
  clear(): void {
    this.providers.clear();
  }
  
  entries(): IterableIterator<[string, LLMInfo]> {
    return this.providers.entries();
  }
}

export class LLMService {
  private static instance: LLMService;
  private config: LLMConfig | null = null;
  private status: LLMStatus = {
    configured: false,
    errorCount: 0
  };

  // 支持的大模型提供商信息
  private readonly providers: ProviderMap = new ProviderMap();

  private constructor() {
    // 初始化提供商信息
    this.providers.set(LLMProvider.ZHIPU, {
      provider: LLMProvider.ZHIPU,
      name: '智谱AI',
      description: '智谱GLM系列模型',
      baseUrl: 'https://open.bigmodel.cn/api/paas/v4/chat/completions',
      models: ['glm-4', 'glm-3-turbo'],
      defaultModel: 'glm-3-turbo',
      website: 'https://open.bigmodel.cn'
    });
    
    this.providers.set(LLMProvider.KIMI, {
      provider: LLMProvider.KIMI,
      name: 'Kimi',
      description: '月之暗面Kimi模型',
      baseUrl: 'https://api.moonshot.cn/v1',
      models: ['moonshot-v1-8k', 'moonshot-v1-32k', 'moonshot-v1-128k'],
      defaultModel: 'moonshot-v1-8k',
      website: 'https://kimi.moonshot.cn'
    });
    
    this.providers.set(LLMProvider.DEEPSEEK, {
      provider: LLMProvider.DEEPSEEK,
      name: 'DeepSeek',
      description: '深度求索DeepSeek系列模型',
      baseUrl: 'https://api.deepseek.com/v1',
      models: ['deepseek-chat', 'deepseek-coder'],
      defaultModel: 'deepseek-chat',
      website: 'https://deepseek.com'
    });
    
    this.providers.set(LLMProvider.CUSTOM, {
      provider: LLMProvider.CUSTOM,
      name: '自定义',
      description: '自定义大模型API',
      baseUrl: '',
      models: [],
      defaultModel: ''
    });
  }

  static getInstance(): LLMService {
    if (!LLMService.instance) {
      LLMService.instance = new LLMService();
    }
    return LLMService.instance;
  }

  /**
   * 初始化配置
   */
  initialize(config: LLMConfig): void {
    this.config = config;
    this.status = {
      configured: true,
      provider: config.provider,
      errorCount: 0
    };
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `LLM service initialized with provider: ${config.provider}`);
  }

  /**
   * 获取状态
   */
  getStatus(): LLMStatus {
    return {
      configured: this.status.configured,
      provider: this.status.provider,
      lastUsed: this.status.lastUsed,
      errorCount: this.status.errorCount
    };
  }

  /**
   * 获取提供商信息
   */
  getProviderInfo(provider: LLMProvider): LLMInfo | null {
    return this.providers.get(provider) || null;
  }

  /**
   * 获取所有支持的提供商
   */
  /**
   * 获取当前配置
   */
  getConfig(): LLMConfig | null {
    return this.config;
  }

  /**
   * 配置LLM服务
   */
  configure(config: LLMConfig): void {
    this.config = config;
    this.status.configured = true;
    this.status.errorCount = 0;
  }

  /**
   * 清除配置
   */
  clearConfig(): void {
    this.config = null;
    this.status.configured = false;
    this.status.errorCount = 0;
  }

  /**
   * 获取所有支持的提供商
   */
  getAllProviders(): LLMInfo[] {
    const providers: LLMInfo[] = [];
    const iterator = this.providers.entries();
    let result = iterator.next();
    while (!result.done) {
      const entry = result.value;
      providers.push(entry[1]);
      result = iterator.next();
    }
    return providers;
  }

  /**
   * 测试连接
   */
  async testConnection(config: LLMConfig): Promise<boolean> {
    try {
      const testRequest: ChatRequest = {
        messages: [
          { role: 'user', content: 'Hello, this is a test message.' }
        ],
        maxTokens: 10
      };

      const response = await this.chat(testRequest, config);
      const success = response.success && response.choices && response.choices.length > 0;
      
      if (success) {
        this.status.errorCount = 0;
      } else {
        this.status.errorCount++;
      }

      return success;
    } catch (error) {
      this.status.errorCount++;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `LLM connection test failed: ${error}`);
      return false;
    }
  }

  /**
   * 发送聊天请求
   */
  async chat(request: ChatRequest, customConfig?: LLMConfig): Promise<ChatSuccessResponse> {
    const config = customConfig || this.config;
    if (!config) {
      return {
        success: false,
        id: '',
        object: '',
        created: 0,
        model: '',
        choices: []
      } as ChatSuccessResponse;
    }

    try {
      const providerInfo = this.providers.get(config.provider);
      if (!providerInfo) {
        throw new Error(`Unsupported provider: ${config.provider}`);
      }

      let url: string;
      if (config.provider === LLMProvider.ZHIPU) {
        // 智谱AI的baseUrl已经包含完整路径
        url = config.baseUrl || providerInfo.baseUrl;
      } else {
        // 其他厂商需要添加/chat/completions路径
        url = `${config.baseUrl || providerInfo.baseUrl}/chat/completions`;
      }
      const headers = this.buildHeaders(config);
      const body = this.buildRequestBody(request, config);

      const httpRequest = http.createHttp();
      const response = await httpRequest.request(url, {
        method: http.RequestMethod.POST,
        header: this.headersToObject(headers),
        extraData: JSON.stringify(body.toObject())
      });

      if (response.responseCode === 200) {
        const result = JSON.parse(response.result as string) as ChatResponse;
        this.status.lastUsed = new Date().toISOString();
        const successResponse: ChatSuccessResponse = {
          success: true,
          id: result.id,
          object: result.object,
          created: result.created,
          model: result.model,
          choices: result.choices,
          usage: result.usage
        };
        return successResponse;
      } else {
        throw new Error(`HTTP ${response.responseCode}: ${response.result}`);
      }
    } catch (error) {
      this.status.errorCount++;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `LLM chat request failed: ${error}`);
      return {
        success: false,
        id: '',
        object: '',
        created: 0,
        model: '',
        choices: []
      } as ChatSuccessResponse;
    }
  }

  /**
   * 生成祝福语
   */
  async generateBirthdayWish(
    contactName: string,
    relationship: string,
    age: number,
    personalization: boolean = false
  ): Promise<string> {
    try {
      let systemPrompt = `你是一个专业的祝福语生成助手。请为${contactName}生成一条生日祝福语。`;
      
      if (personalization) {
        systemPrompt += `关系：${relationship}，年龄：${age}岁。请根据关系和年龄生成个性化的祝福语。`;
      } else {
        systemPrompt += '请生成一条通用的生日祝福语。';
      }

      systemPrompt += '要求：语言温馨真诚，长度在50-100字之间，避免过于俗套的表达。';

      const request: ChatRequest = {
        messages: [
          { role: 'system', content: systemPrompt },
          { role: 'user', content: '请生成生日祝福语。' }
        ],
        temperature: 0.7,
        maxTokens: 200
      };

      const response = await this.chat(request);
      
      if (response.success && response.choices && response.choices.length > 0) {
        return response.choices[0].message.content.trim();
      } else {
        throw new Error('Failed to generate birthday wish');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to generate birthday wish: ${error}`);
      return `生日快乐，${contactName}！愿你的每一天都充满阳光和欢笑。`;
    }
  }

  /**
   * 构建请求头
   */
  private buildHeaders(config: LLMConfig): HttpHeaders {
    const headers = new HttpHeaders();
    headers.set('Content-Type', 'application/json');

    switch (config.provider) {
      case LLMProvider.ZHIPU:
      case LLMProvider.KIMI:
      case LLMProvider.DEEPSEEK:
        headers.set('Authorization', `Bearer ${config.apiKey}`);
        break;
      case LLMProvider.CUSTOM:
        // 自定义提供商的认证方式，默认使用Bearer token
        headers.set('Authorization', `Bearer ${config.apiKey}`);
        break;
    }

    return headers;
  }

  /**
   * 将HttpHeaders转换为普通对象
   */
  private headersToObject(headers: HttpHeaders): Record<string, string> {
    const obj: Record<string, string> = {};
    const iterator = headers.entries();
    let result = iterator.next();
    while (!result.done) {
      const entry = result.value;
      obj[entry[0]] = entry[1];
      result = iterator.next();
    }
    return obj;
  }

  /**
   * 构建请求体
   */
  private buildRequestBody(request: ChatRequest, config: LLMConfig): RequestBody {
    const body = new RequestBody();
    body.set('model', config.model);
    body.set('messages', request.messages);
    body.set('temperature', request.temperature || 0.7);
    body.set('max_tokens', request.maxTokens || 1000);

    return body;
  }

  /**
   * 重置状态
   */
  reset(): void {
    this.config = null;
    this.status = {
      configured: false,
      errorCount: 0
    };
  }

  /**
   * 清理资源
   */
  destroy(): void {
    this.reset();
  }
}