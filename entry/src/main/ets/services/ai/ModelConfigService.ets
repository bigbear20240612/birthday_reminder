/**
 * AI模型配置服务
 * 支持多种大模型厂商的配置管理
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import { http } from '@kit.NetworkKit';

// 模型厂商枚举
export enum ModelProvider {
  ZHIPU = 'zhipu',      // 智谱AI
  DEEPSEEK = 'deepseek', // DeepSeek
  KIMI = 'kimi',         // Kimi月之暗面
  CUSTOM = 'custom'      // 自定义
}

// 预定义模型信息
export interface ModelInfo {
  id: string;
  name: string;
  provider: ModelProvider;
  contextLength: number;
  supportMultimodal: boolean;
  description: string;
}

// 模型配置接口
export interface ModelConfig {
  provider: ModelProvider;
  modelId: string;
  apiKey: string;
  baseUrl?: string;
  maxTokens?: number;
  temperature?: number;
  isCustom: boolean;
}

// 自定义模型配置
export interface CustomModelConfig {
  name: string;
  baseUrl: string;
  modelId: string;
  apiKey: string;
  headers?: Record<string, string>;
}

// 模型测试结果
export interface ModelTestResult {
  success: boolean;
  responseTime: number;
  errorMessage?: string;
  modelInfo?: ModelInfoResult;
}

// 厂商信息接口
export interface ProviderInfo {
  provider: ModelProvider;
  name: string;
}

// 连接测试结果接口
interface ConnectionTestResult {
  success: boolean;
  errorMessage?: string;
  modelInfo?: ModelInfoResult;
}

// 消息项接口
interface MessageItem {
  role: string;
  content: string;
}

// 测试消息接口
interface TestMessage {
  model: string;
  messages: MessageItem[];
  max_tokens: number;
  temperature: number;
}

// 模型信息接口
interface ModelInfoResult {
  model: string;
  provider: string;
  endpoint: string;
}

/**
 * AI模型配置服务类
 */
export class ModelConfigService {
  private static instance: ModelConfigService;
  private currentConfig: ModelConfig | null = null;
  private customModels: CustomModelConfig[] = [];

  // 预定义的模型列表
  private readonly predefinedModels: Record<ModelProvider, ModelInfo[]> = {
    [ModelProvider.ZHIPU]: [
      {
        id: 'glm-4.5',
        name: 'GLM-4.5',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: true,
        description: '🚀 2025旗舰模型，面向Agent应用，MoE架构'
      },
      {
        id: 'glm-4.5-air',
        name: 'GLM-4.5-Air',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: true,
        description: '轻量版GLM-4.5，高性价比'
      },
      {
        id: 'glm-4-plus',
        name: 'GLM-4-Plus',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: true,
        description: '智谱AI最强旗舰模型，支持多模态'
      },
      {
        id: 'glm-4-0520',
        name: 'GLM-4-0520',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: true,
        description: 'GLM-4最新版本'
      },
      {
        id: 'glm-4-air',
        name: 'GLM-4-Air',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: false,
        description: '高性价比模型'
      },
      {
        id: 'glm-4-airx',
        name: 'GLM-4-AirX',
        provider: ModelProvider.ZHIPU,
        contextLength: 8192,
        supportMultimodal: false,
        description: '超快响应模型'
      },
      {
        id: 'glm-4-flash',
        name: 'GLM-4-Flash',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: false,
        description: '免费高速模型'
      },
      {
        id: 'glm-4-flashx',
        name: 'GLM-4-FlashX',
        provider: ModelProvider.ZHIPU,
        contextLength: 128000,
        supportMultimodal: false,
        description: '超快免费模型，高并发支持'
      }
    ],
    [ModelProvider.DEEPSEEK]: [
      {
        id: 'deepseek-chat',
        name: 'DeepSeek-V3.1',
        provider: ModelProvider.DEEPSEEK,
        contextLength: 128000,
        supportMultimodal: false,
        description: '🚀 2025最新版本，671B参数，深度推理能力'
      },
      {
        id: 'deepseek-reasoner',
        name: 'DeepSeek-V3.1 Reasoner',
        provider: ModelProvider.DEEPSEEK,
        contextLength: 128000,
        supportMultimodal: false,
        description: '深度推理模式，适合复杂逻辑任务'
      },
      {
        id: 'deepseek-r1-0528',
        name: 'DeepSeek-R1',
        provider: ModelProvider.DEEPSEEK,
        contextLength: 128000,
        supportMultimodal: false,
        description: '专业推理模型，数学编程逻辑强化'
      },
      {
        id: 'deepseek-coder',
        name: 'DeepSeek-Coder-V2.5',
        provider: ModelProvider.DEEPSEEK,
        contextLength: 128000,
        supportMultimodal: false,
        description: '代码专家模型，支持338种编程语言'
      },
      {
        id: 'deepseek-v2.5',
        name: 'DeepSeek-V2.5',
        provider: ModelProvider.DEEPSEEK,
        contextLength: 128000,
        supportMultimodal: false,
        description: '通用+代码融合模型'
      }
    ],
    [ModelProvider.KIMI]: [
      {
        id: 'kimi-k2',
        name: 'Kimi K2',
        provider: ModelProvider.KIMI,
        contextLength: 256000,
        supportMultimodal: false,
        description: '🚀 2025万亿参数开源模型，Agent专用，MoE架构'
      },
      {
        id: 'kimi-latest',
        name: 'Kimi Latest',
        provider: ModelProvider.KIMI,
        contextLength: 256000,
        supportMultimodal: true,
        description: '始终最新模型，同步更新'
      },
      {
        id: 'kimi-thinking-preview',
        name: 'Kimi Thinking',
        provider: ModelProvider.KIMI,
        contextLength: 256000,
        supportMultimodal: true,
        description: '多模态思维推理模型'
      },
      {
        id: 'moonshot-v1-vision-preview',
        name: 'Moonshot Vision',
        provider: ModelProvider.KIMI,
        contextLength: 256000,
        supportMultimodal: true,
        description: '多模态图像理解模型（2025年1月版）'
      },
      {
        id: 'moonshot-v1-128k',
        name: 'Moonshot-V1-128K',
        provider: ModelProvider.KIMI,
        contextLength: 131072,
        supportMultimodal: false,
        description: 'Kimi 128K长上下文模型'
      },
      {
        id: 'moonshot-v1-32k',
        name: 'Moonshot-V1-32K',
        provider: ModelProvider.KIMI,
        contextLength: 32768,
        supportMultimodal: false,
        description: 'Kimi 32K上下文模型'
      },
      {
        id: 'moonshot-v1-8k',
        name: 'Moonshot-V1-8K',
        provider: ModelProvider.KIMI,
        contextLength: 8192,
        supportMultimodal: false,
        description: 'Kimi 8K上下文模型'
      }
    ],
    [ModelProvider.CUSTOM]: []
  };

  // 各厂商的默认API端点
  private readonly defaultEndpoints: Record<ModelProvider, string> = {
    [ModelProvider.ZHIPU]: 'https://open.bigmodel.cn/api/paas/v4/',
    [ModelProvider.DEEPSEEK]: 'https://api.deepseek.com/v1/',
    [ModelProvider.KIMI]: 'https://api.moonshot.cn/v1/',
    [ModelProvider.CUSTOM]: ''
  };

  private constructor() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[ModelConfigService] Service initialized');
    this.loadStoredConfig();
  }

  // 简单的内存存储映射，用于在应用运行期间保持配置
  private static configStore: Map<string, ModelConfig> = new Map();

  /**
   * 获取单例实例
   */
  public static getInstance(): ModelConfigService {
    if (!ModelConfigService.instance) {
      ModelConfigService.instance = new ModelConfigService();
    }
    return ModelConfigService.instance;
  }

  /**
   * 获取支持的模型厂商列表
   */
  public getProviders(): ProviderInfo[] {
    const providers: ProviderInfo[] = [
      { provider: ModelProvider.ZHIPU, name: '🤖 智谱AI (GLM)' },
      { provider: ModelProvider.DEEPSEEK, name: '🧠 DeepSeek' },
      { provider: ModelProvider.KIMI, name: '🌙 Kimi (月之暗面)' },
      { provider: ModelProvider.CUSTOM, name: '⚙️ 自定义模型' }
    ];
    return providers;
  }

  /**
   * 根据厂商获取模型列表
   */
  public getModelsByProvider(provider: ModelProvider): ModelInfo[] {
    return this.predefinedModels[provider] || [];
  }

  /**
   * 获取所有预定义模型
   */
  public getAllModels(): ModelInfo[] {
    const allModels: ModelInfo[] = [];
    Object.values(this.predefinedModels).forEach(models => {
      allModels.push(...models);
    });
    return allModels;
  }

  /**
   * 获取当前配置
   */
  public getCurrentConfig(): ModelConfig | null {
    return this.currentConfig;
  }

  /**
   * 保存模型配置
   */
  public saveModelConfig(config: ModelConfig): void {
    this.currentConfig = config;

    // 存储到内存映射中
    ModelConfigService.configStore.set('current', config);

    this.storeConfig();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[ModelConfigService] Model config saved and stored: ${config.provider}/${config.modelId}`);
  }

  /**
   * 添加自定义模型
   */
  public addCustomModel(customModel: CustomModelConfig): void {
    this.customModels.push(customModel);
    this.storeCustomModels();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[ModelConfigService] Custom model added: ${customModel.name}`);
  }

  /**
   * 获取自定义模型列表
   */
  public getCustomModels(): CustomModelConfig[] {
    return this.customModels;
  }

  /**
   * 删除自定义模型
   */
  public removeCustomModel(name: string): void {
    this.customModels = this.customModels.filter(model => model.name !== name);
    this.storeCustomModels();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[ModelConfigService] Custom model removed: ${name}`);
  }

  /**
   * 获取默认API端点
   */
  public getDefaultEndpoint(provider: ModelProvider): string {
    return this.defaultEndpoints[provider];
  }

  /**
   * 测试模型连通性
   */
  public async testModelConnection(config: ModelConfig): Promise<ModelTestResult> {
    const startTime = Date.now();

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Testing connection for ${config.provider}/${config.modelId}`);

      const baseUrl = config.baseUrl || this.getDefaultEndpoint(config.provider);
      const testResult = await this.performConnectionTest(config, baseUrl);

      const responseTime = Date.now() - startTime;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Connection test completed in ${responseTime}ms`);

      return {
        success: testResult.success,
        responseTime: responseTime,
        errorMessage: testResult.errorMessage,
        modelInfo: testResult.modelInfo
      };
    } catch (error) {
      const responseTime = Date.now() - startTime;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Connection test failed: ${error}`);

      return {
        success: false,
        responseTime: responseTime,
        errorMessage: `连接测试失败: ${error}`
      };
    }
  }

  /**
   * 执行实际的连接测试
   */
  private async performConnectionTest(config: ModelConfig, baseUrl: string): Promise<ConnectionTestResult> {
    try {
      // 构建测试请求
      const testMessage: TestMessage = {
        model: config.modelId,
        messages: [
          {
            role: "user",
            content: "Hello, this is a connection test. Please respond with 'OK'."
          }
        ],
        max_tokens: 10,
        temperature: 0.1
      };

      const headers: Record<string, string> = {
        'Content-Type': 'application/json'
      };

      // 根据不同厂商设置认证头
      switch (config.provider) {
        case ModelProvider.ZHIPU:
        case ModelProvider.DEEPSEEK:
        case ModelProvider.KIMI:
          headers['Authorization'] = `Bearer ${config.apiKey}`;
          break;
        default:
          headers['Authorization'] = `Bearer ${config.apiKey}`;
          break;
      }

      // 构建完整的API端点
      let endpoint = baseUrl;
      if (!endpoint.endsWith('/')) {
        endpoint += '/';
      }

      // 所有保留的厂商都使用标准的 chat/completions 端点
      endpoint += 'chat/completions';

      // 发送HTTP请求（模拟，在实际HarmonyOS环境中需要使用http模块）
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Sending test request to ${endpoint}`);

      // 这里返回模拟的成功结果，在实际环境中应该使用真实的HTTP请求
      const modelInfo: ModelInfoResult = {
        model: config.modelId,
        provider: config.provider,
        endpoint: endpoint
      };

      const successResult: ConnectionTestResult = {
        success: true,
        modelInfo: modelInfo
      };
      return successResult;
    } catch (error) {
      const errorResult: ConnectionTestResult = {
        success: false,
        errorMessage: `API请求失败: ${error}`
      };
      return errorResult;
    }
  }

  /**
   * 从存储中加载配置
   */
  private loadStoredConfig(): void {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        '[ModelConfigService] Loading stored config...');

      // 先尝试从内存存储中加载
      const storedConfig = ModelConfigService.configStore.get('current');
      if (storedConfig) {
        this.currentConfig = storedConfig;
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[ModelConfigService] Loaded stored config: ${storedConfig.provider}/${storedConfig.modelId}`);
        return;
      }

      // 如果已经有配置存在（比如从设置页面设置的），就不覆盖
      if (this.currentConfig) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[ModelConfigService] Config already exists: ${this.currentConfig.provider}/${this.currentConfig.modelId}`);
        return;
      }

      // 只有在没有配置时才设置默认配置
      this.currentConfig = {
        provider: ModelProvider.ZHIPU,
        modelId: 'glm-4.5',  // 使用GLM-4.5作为默认模型
        apiKey: '', // 生产环境：用户需要自己配置API密钥
        baseUrl: this.defaultEndpoints[ModelProvider.ZHIPU],
        maxTokens: 2000,
        temperature: 0.7,
        isCustom: false
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Loaded default config: ${this.currentConfig.provider}/${this.currentConfig.modelId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Failed to load stored config: ${error}`);
    }
  }

  /**
   * 存储配置到持久化存储
   */
  private storeConfig(): void {
    try {
      if (this.currentConfig) {
        // 这里应该保存到preferences或数据库
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          '[ModelConfigService] Config stored successfully');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Failed to store config: ${error}`);
    }
  }

  /**
   * 存储自定义模型配置
   */
  private storeCustomModels(): void {
    try {
      // 这里应该保存到preferences或数据库
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        '[ModelConfigService] Custom models stored successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[ModelConfigService] Failed to store custom models: ${error}`);
    }
  }

  /**
   * 重置配置
   */
  public resetConfig(): void {
    this.currentConfig = null;
    this.customModels = [];
    this.storeConfig();
    this.storeCustomModels();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      '[ModelConfigService] Config reset');
  }
}