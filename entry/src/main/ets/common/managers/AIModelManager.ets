/**
 * AI大模型集成管理器
 * 支持多种主流AI模型API的统一接口
 */
import { hilog } from '@kit.PerformanceAnalysisKit';
import { http } from '@kit.NetworkKit';
import { AppConstants, CacheConstants } from '../constants/AppConstants';
import { StorageManager } from './StorageManager';
import { AIModelConfig, AIMessage, ApiResponse } from '../types/GlobalTypes';

/**
 * 支持的AI模型提供商
 */
export enum AIProvider {
  ZHIPU = 'zhipu',      // 智谱AI (原CHATGLM)
  DEEPSEEK = 'deepseek', // DeepSeek
  KIMI = 'kimi',         // Kimi月之暗面
  CUSTOM = 'custom'      // 自定义
}

/**
 * AI请求选项
 */
export interface AIRequestOptions {
  model?: string;
  temperature?: number;
  maxTokens?: number;
  stream?: boolean;
  systemPrompt?: string;
  timeout?: number;
}

/**
 * AI响应接口
 */
export interface AIResponse {
  success: boolean;
  content: string;
  usage?: {
    promptTokens: number;
    completionTokens: number;
    totalTokens: number;
  };
  model?: string;
  provider?: AIProvider;
  error?: string;
}

/**
 * AI模型管理器
 */
export class AIModelManager {
  private static readonly TAG = 'AIModelManager';
  private static readonly DOMAIN = 0x0001;

  private static isInitialized: boolean = false;
  private static configs: Map<AIProvider, AIModelConfig> = new Map();
  private static defaultProvider: AIProvider = AIProvider.ZHIPU;

  /**
   * 初始化AI模型管理器
   */
  static async initialize(): Promise<boolean> {
    try {
      // 从存储中加载配置
      await this.loadConfigurations();
      this.isInitialized = true;
      this.logInfo('AI模型管理器初始化成功');
      return true;
    } catch (error) {
      this.logError('AI模型管理器初始化失败', error);
      return false;
    }
  }

  /**
   * 加载配置
   */
  private static async loadConfigurations(): Promise<void> {
    try {
      const result = await StorageManager.getItem<Record<string, AIModelConfig>>(CacheConstants.AI_CONFIG, {});
      if (result.success && result.data) {
        for (const [provider, config] of Object.entries(result.data)) {
          this.configs.set(provider as AIProvider, config);
        }
      }

      // 设置默认配置示例
      if (this.configs.size === 0) {
        await this.initializeDefaultConfigs();
      }
    } catch (error) {
      this.logError('加载AI配置失败', error);
    }
  }

  /**
   * 初始化默认配置
   */
  private static async initializeDefaultConfigs(): Promise<void> {
    const defaultConfigs: Record<AIProvider, Partial<AIModelConfig>> = {
      [AIProvider.ZHIPU]: {
        baseUrl: 'https://open.bigmodel.cn/api/paas/v4/chat/completions',
        model: 'glm-4.5',
        temperature: 0.7,
        maxTokens: 2000,
        timeout: AppConstants.AI_API_TIMEOUT
      },
      [AIProvider.DEEPSEEK]: {
        baseUrl: 'https://api.deepseek.com/v1/chat/completions',
        model: 'deepseek-chat',
        temperature: 0.7,
        maxTokens: 2000,
        timeout: AppConstants.AI_API_TIMEOUT
      },
      [AIProvider.KIMI]: {
        baseUrl: 'https://api.moonshot.cn/v1/chat/completions',
        model: 'kimi-latest',
        temperature: 0.7,
        maxTokens: 2000,
        timeout: AppConstants.AI_API_TIMEOUT
      },
      [AIProvider.CUSTOM]: {
        baseUrl: '',
        model: '',
        temperature: 0.7,
        maxTokens: 2000,
        timeout: AppConstants.AI_API_TIMEOUT
      }
    };

    for (const [provider, config] of Object.entries(defaultConfigs)) {
      this.configs.set(provider as AIProvider, {
        apiKey: '',
        ...config
      } as AIModelConfig);
    }

    await this.saveConfigurations();
  }

  /**
   * 保存配置
   */
  private static async saveConfigurations(): Promise<void> {
    try {
      const configData: Record<string, AIModelConfig> = {};
      for (const [provider, config] of this.configs) {
        configData[provider] = config;
      }
      
      await StorageManager.setSecureItem(CacheConstants.AI_CONFIG, configData);
    } catch (error) {
      this.logError('保存AI配置失败', error);
    }
  }

  /**
   * 设置AI提供商配置
   */
  static async setProviderConfig(provider: AIProvider, config: AIModelConfig): Promise<boolean> {
    try {
      this.configs.set(provider, config);
      await this.saveConfigurations();
      this.logInfo(`AI提供商配置已更新: ${provider}`);
      return true;
    } catch (error) {
      this.logError(`设置AI提供商配置失败: ${provider}`, error);
      return false;
    }
  }

  /**
   * 获取AI提供商配置
   */
  static getProviderConfig(provider: AIProvider): AIModelConfig | null {
    return this.configs.get(provider) || null;
  }

  /**
   * 设置默认提供商
   */
  static setDefaultProvider(provider: AIProvider): void {
    this.defaultProvider = provider;
  }

  /**
   * 获取可用的提供商列表
   */
  static getAvailableProviders(): AIProvider[] {
    return Array.from(this.configs.keys()).filter(provider => {
      const config = this.configs.get(provider);
      return config && config.apiKey && config.baseUrl;
    });
  }

  /**
   * 发送消息到AI模型
   */
  static async sendMessage(
    messages: AIMessage[],
    provider?: AIProvider,
    options?: AIRequestOptions
  ): Promise<AIResponse> {
    try {
      if (!this.isInitialized) {
        throw new Error('AI模型管理器未初始化');
      }

      const targetProvider = provider || this.defaultProvider;
      const config = this.configs.get(targetProvider);
      
      if (!config || !config.apiKey) {
        throw new Error(`AI提供商未配置或缺少API密钥: ${targetProvider}`);
      }

      const requestData = this.buildRequestData(messages, config, options);
      const response = await this.sendHttpRequest(config, requestData, targetProvider);
      
      return this.parseResponse(response, targetProvider);
    } catch (error) {
      this.logError('发送AI消息失败', error);
      return {
        success: false,
        content: '',
        error: error.message
      };
    }
  }

  /**
   * 生成祝福语
   */
  static async generateGreeting(
    occasion: string,
    relationship: string,
    style: string = '温馨',
    provider?: AIProvider
  ): Promise<AIResponse> {
    const systemPrompt = `你是一个专业的祝福语生成助手。请根据场合、关系和风格生成合适的祝福语。
要求：
1. 语言要自然流畅
2. 符合中文表达习惯
3. 内容积极正面
4. 长度适中（50-100字）
5. 避免过于商业化的表达`;

    const userPrompt = `请为以下情况生成一条祝福语：
- 场合：${occasion}
- 关系：${relationship}
- 风格：${style}

请直接输出祝福语内容，不需要其他说明。`;

    const messages: AIMessage[] = [
      { role: 'system', content: systemPrompt, timestamp: Date.now() },
      { role: 'user', content: userPrompt, timestamp: Date.now() }
    ];

    return this.sendMessage(messages, provider, {
      temperature: 0.8,
      maxTokens: 200
    });
  }

  /**
   * 智能联系人信息补全
   */
  static async enhanceContactInfo(
    contactName: string,
    basicInfo: Record<string, Object>,
    provider?: AIProvider
  ): Promise<AIResponse> {
    const systemPrompt = `你是一个智能联系人信息分析助手。根据联系人姓名和基础信息，提供合理的信息补全建议。
注意：
1. 仅提供一般性的信息分类建议
2. 不涉及具体个人隐私
3. 以JSON格式返回建议
4. 包含：可能的关系类型、适合的生日祝福风格、备注建议等`;

    const userPrompt = `联系人信息分析：
- 姓名：${contactName}
- 已知信息：${JSON.stringify(basicInfo)}

请分析并提供信息补全建议。`;

    const messages: AIMessage[] = [
      { role: 'system', content: systemPrompt, timestamp: Date.now() },
      { role: 'user', content: userPrompt, timestamp: Date.now() }
    ];

    return this.sendMessage(messages, provider, {
      temperature: 0.3,
      maxTokens: 500
    });
  }

  /**
   * 构建请求数据
   */
  private static buildRequestData(
    messages: AIMessage[],
    config: AIModelConfig,
    options?: AIRequestOptions
  ): Record<string, Object> {
    const baseData = {
      model: options?.model || config.model,
      messages: messages.map(msg => ({
        role: msg.role,
        content: msg.content
      })),
      temperature: options?.temperature || config.temperature || 0.7,
      max_tokens: options?.maxTokens || config.maxTokens || 2000
    };

    // 添加系统提示
    if (options?.systemPrompt) {
      baseData.messages.unshift({
        role: 'system',
        content: options.systemPrompt
      });
    }

    return baseData;
  }

  /**
   * 发送HTTP请求
   */
  private static async sendHttpRequest(
    config: AIModelConfig,
    requestData: Record<string, Object>,
    provider: AIProvider
  ): Promise<Record<string, Object>> {
    try {
      const httpRequest = http.createHttp();
      
      const headers: Record<string, string> = {
        'Content-Type': 'application/json'
      };

      // 根据不同提供商设置认证头
      switch (provider) {
        case AIProvider.ZHIPU:
        case AIProvider.DEEPSEEK:
        case AIProvider.KIMI:
        default:
          headers['Authorization'] = `Bearer ${config.apiKey}`;
          break;
      }

      const response = await httpRequest.request(config.baseUrl, {
        method: http.RequestMethod.POST,
        header: headers,
        extraData: JSON.stringify(requestData),
        expectDataType: http.HttpDataType.STRING,
        connectTimeout: config.timeout || AppConstants.AI_API_TIMEOUT,
        readTimeout: config.timeout || AppConstants.AI_API_TIMEOUT
      });

      if (response.responseCode === 200) {
        return JSON.parse(response.result as string);
      } else {
        throw new Error(`HTTP请求失败: ${response.responseCode}`);
      }
    } catch (error) {
      throw new Error(`网络请求失败: ${error.message}`);
    }
  }

  /**
   * 解析响应
   */
  private static parseResponse(response: Record<string, Object>, provider: AIProvider): AIResponse {
    try {
      let content = '';
      let usage = undefined;

      switch (provider) {
        case AIProvider.ZHIPU:
        case AIProvider.DEEPSEEK:
        case AIProvider.KIMI:
          if (response.choices && Array.isArray(response.choices) && response.choices.length > 0) {
            content = response.choices[0].message?.content || '';
          }
          if (response.usage) {
            usage = {
              promptTokens: response.usage.prompt_tokens || 0,
              completionTokens: response.usage.completion_tokens || 0,
              totalTokens: response.usage.total_tokens || 0
            };
          }
          break;

        default:
          // 通用解析逻辑
          content = response.content || response.text || response.message || '';
      }

      return {
        success: true,
        content: content.trim(),
        usage,
        model: response.model,
        provider
      };
    } catch (error) {
      return {
        success: false,
        content: '',
        error: `解析响应失败: ${error.message}`
      };
    }
  }

  /**
   * 测试提供商连接
   */
  static async testProvider(provider: AIProvider): Promise<AIResponse> {
    const testMessages: AIMessage[] = [
      { role: 'user', content: '你好，这是一个连接测试', timestamp: Date.now() }
    ];

    return this.sendMessage(testMessages, provider, {
      temperature: 0.1,
      maxTokens: 50
    });
  }

  /**
   * 清理资源
   */
  static async cleanup(): Promise<void> {
    try {
      this.configs.clear();
      this.isInitialized = false;
      this.logInfo('AI模型管理器已清理');
    } catch (error) {
      this.logError('清理AI模型管理器失败', error);
    }
  }

  /**
   * 日志方法
   */
  private static logDebug(message: string): void {
    hilog.debug(this.DOMAIN, this.TAG, `[DEBUG] ${message}`);
  }

  private static logInfo(message: string): void {
    hilog.info(this.DOMAIN, this.TAG, `[INFO] ${message}`);
  }

  private static logError(message: string, error?: Object): void {
    const errorMsg = error ? ` - ${JSON.stringify(error)}` : '';
    hilog.error(this.DOMAIN, this.TAG, `[ERROR] ${message}${errorMsg}`);
  }
}
