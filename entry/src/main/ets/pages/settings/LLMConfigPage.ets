/**
 * 大模型配置页面
 * 用于配置和管理各种大模型API的设置
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView } from '../../components/common/LoadingView';
import { appRouter } from '../../common/router/AppRouter';
import { LLMService, LLMProvider, LLMConfig, LLMInfo } from '../../services/llm/LLMService';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct LLMConfigPage {
  @State loading: boolean = false;
  @State testing: boolean = false;
  @State selectedProvider: LLMProvider = LLMProvider.ZHIPU;
  @State apiKey: string = '';
  @State baseUrl: string = '';
  @State model: string = '';
  @State maxTokens: number = 1000;
  @State temperature: number = 0.7;
  @State testResult: string = '';
  @State testSuccess: boolean = false;
  @State showAdvanced: boolean = false;

  private llmService = LLMService.getInstance();
  private providers: LLMInfo[] = [];

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'LLMConfigPage aboutToAppear');
    this.loadProviders();
    this.loadCurrentConfig();
  }

  /**
   * 加载提供商列表
   */
  private loadProviders(): void {
    this.providers = this.llmService.getAllProviders();
  }

  /**
   * 加载当前配置
   */
  private loadCurrentConfig(): void {
    const currentConfig = this.llmService.getConfig();
    if (currentConfig) {
      this.selectedProvider = currentConfig.provider;
      this.apiKey = currentConfig.apiKey;
      this.baseUrl = currentConfig.baseUrl || '';
      this.model = currentConfig.model || '';
      this.maxTokens = currentConfig.maxTokens || 1000;
      this.temperature = currentConfig.temperature || 0.7;
    }
  }

  /**
   * 获取当前提供商信息
   */
  private getCurrentProviderInfo(): LLMInfo | null {
    return this.providers.find(p => p.provider === this.selectedProvider) || null;
  }

  /**
   * 检查是否有提供商模型
   */
  private hasProviderModels(): boolean {
    const providerInfo = this.getCurrentProviderInfo();
    return providerInfo !== null && providerInfo.models.length > 0;
  }

  /**
   * 获取提供商模型列表
   */
  private getProviderModels(): string[] {
    const providerInfo = this.getCurrentProviderInfo();
    return providerInfo ? providerInfo.models : [];
  }

  /**
   * 当提供商选择改变时
   */
  private onProviderChange(provider: LLMProvider): void {
    this.selectedProvider = provider;
    const providerInfo = this.getCurrentProviderInfo();
    if (providerInfo) {
      this.baseUrl = providerInfo.baseUrl;
      this.model = providerInfo.defaultModel;
    }
  }

  /**
   * 测试API连接
   */
  private async testConnection(): Promise<void> {
    if (!this.apiKey.trim()) {
      this.testResult = '请输入API密钥';
      this.testSuccess = false;
      return;
    }

    try {
      this.testing = true;
      this.testResult = '正在测试连接...';

      const config: LLMConfig = {
        provider: this.selectedProvider,
        apiKey: this.apiKey.trim(),
        baseUrl: this.baseUrl.trim() || undefined,
        model: this.model.trim(),
        maxTokens: this.maxTokens,
        temperature: this.temperature
      };

      const success = await this.llmService.testConnection(config);
      
      if (success) {
        this.testResult = '连接测试成功！';
        this.testSuccess = true;
      } else {
        this.testResult = '连接测试失败，请检查配置';
        this.testSuccess = false;
      }
    } catch (error) {
      this.testResult = `测试失败: ${error instanceof Error ? error.message : '未知错误'}`;
      this.testSuccess = false;
    } finally {
      this.testing = false;
    }
  }

  /**
   * 保存配置
   */
  private async saveConfig(): Promise<void> {
    if (!this.apiKey.trim()) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'API key is required');
      return;
    }

    try {
      this.loading = true;

      const config: LLMConfig = {
        provider: this.selectedProvider,
        apiKey: this.apiKey.trim(),
        baseUrl: this.baseUrl.trim() || undefined,
        model: this.model.trim(),
        maxTokens: this.maxTokens,
        temperature: this.temperature
      };

      this.llmService.configure(config);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'LLM configuration saved successfully');
      
      // 返回设置页面
      appRouter.back();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save LLM config: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 清除配置
   */
  private clearConfig(): void {
    this.llmService.clearConfig();
    this.apiKey = '';
    this.baseUrl = '';
    this.model = '';
    this.testResult = '配置已清除';
    this.testSuccess = false;
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()

      if (this.loading) {
        this.buildLoadingView()
      } else {
        Scroll() {
          Column({ space: 24 }) {
            // 提供商选择
            this.buildProviderSection()
            
            // 基础配置
            this.buildBasicConfigSection()
            
            // 高级配置
            this.buildAdvancedConfigSection()
            
            // 测试连接
            this.buildTestSection()
            
            // 操作按钮
            this.buildActionButtons()
          }
          .padding(16)
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建提供商选择区域
   */
  @Builder
  buildProviderSection() {
    Column({ space: 16 }) {
      Text('选择大模型提供商')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 提供商选择网格
      Grid() {
        ForEach(this.providers, (provider: LLMInfo) => {
          GridItem() {
            Column({ space: 8 }) {
              Text(provider.name)
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.selectedProvider === provider.provider ? '#007AFF' : '#333333')
              
              Text(provider.description)
                .fontSize(12)
                .fontColor('#666666')
                .maxLines(2)
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .height('80vp')
            .padding(12)
            .backgroundColor(this.selectedProvider === provider.provider ? '#e3f2fd' : '#ffffff')
            .borderRadius(8)
            .border({
              width: 1,
              color: this.selectedProvider === provider.provider ? '#007AFF' : '#e0e0e0'
            })
            .onClick(() => {
              this.onProviderChange(provider.provider);
            })
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .columnsGap(8)
      .rowsGap(8)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建基础配置区域
   */
  @Builder
  buildBasicConfigSection() {
    Column({ space: 16 }) {
      Text('基础配置')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // API密钥
      Column({ space: 8 }) {
        Text('API密钥')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        TextArea({ 
          placeholder: '请输入API密钥',
          text: this.apiKey
        })
          .fontSize(14)
          .backgroundColor('#f8f9fa')
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.apiKey = value;
          })
      }
      .width('100%')

      // 自定义基础URL（可选）
      Column({ space: 8 }) {
        Row() {
          Text('API地址')
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .layoutWeight(1)
          
          Text('可选')
            .fontSize(12)
            .fontColor('#999999')
        }
        .width('100%')
        
        TextInput({ 
          placeholder: '留空使用默认地址',
          text: this.baseUrl
        })
          .fontSize(14)
          .backgroundColor('#f8f9fa')
          .borderRadius(8)
          .padding(12)
          .onChange((value: string) => {
            this.baseUrl = value;
          })
      }
      .width('100%')

      // 模型选择
      Column({ space: 8 }) {
        Text('模型')
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        this.buildModelSelection()
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建高级配置区域
   */
  @Builder
  buildAdvancedConfigSection() {
    Column({ space: 16 }) {
      Row() {
        Text('高级配置')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Button(this.showAdvanced ? '收起' : '展开')
          .type(ButtonType.Normal)
          .fontSize(12)
          .fontColor('#007AFF')
          .backgroundColor('transparent')
          .onClick(() => {
            this.showAdvanced = !this.showAdvanced;
          })
      }
      .width('100%')

      if (this.showAdvanced) {
        Column({ space: 16 }) {
          // 最大令牌数
          Column({ space: 8 }) {
            Row() {
              Text('最大令牌数')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .layoutWeight(1)
              
              Text(`${this.maxTokens}`)
                .fontSize(12)
                .fontColor('#666666')
            }
            .width('100%')
            
            Slider({
              value: this.maxTokens,
              min: 100,
              max: 4000,
              step: 100,
              style: SliderStyle.OutSet
            })
              .width('100%')
              .blockColor('#007AFF')
              .trackColor('#e0e0e0')
              .selectedColor('#007AFF')
              .showTips(false)
              .onChange((value: number) => {
                this.maxTokens = Math.round(value);
              })
          }
          .width('100%')

          // 温度
          Column({ space: 8 }) {
            Row() {
              Text('创造性 (温度)')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .layoutWeight(1)
              
              Text(`${this.temperature.toFixed(1)}`)
                .fontSize(12)
                .fontColor('#666666')
            }
            .width('100%')
            
            Slider({
              value: this.temperature,
              min: 0,
              max: 2,
              step: 0.1,
              style: SliderStyle.OutSet
            })
              .width('100%')
              .blockColor('#007AFF')
              .trackColor('#e0e0e0')
              .selectedColor('#007AFF')
              .showTips(false)
              .onChange((value: number) => {
                this.temperature = Math.round(value * 10) / 10;
              })
          }
          .width('100%')
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建测试连接区域
   */
  @Builder
  buildTestSection() {
    Column({ space: 16 }) {
      Text('测试连接')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 测试结果
      if (this.testResult) {
        Text(this.testResult)
          .fontSize(14)
          .fontColor(this.testSuccess ? '#4caf50' : '#f44336')
          .backgroundColor(this.testSuccess ? '#e8f5e8' : '#ffebee')
          .padding(12)
          .borderRadius(8)
          .width('100%')
      }

      // 测试按钮
      Button(this.testing ? '测试中...' : '测试连接')
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#007AFF')
        .width('100%')
        .height('44vp')
        .enabled(!this.testing && this.apiKey.trim().length > 0)
        .onClick(() => {
          this.testConnection();
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
  }

  /**
   * 构建模型选择区域
   */
  @Builder
  buildModelSelection() {
    if (this.hasProviderModels()) {
      Row() {
        ForEach(this.getProviderModels(), (model: string) => {
          Text(model)
            .fontSize(12)
            .fontColor(this.model === model ? '#ffffff' : '#666666')
            .backgroundColor(this.model === model ? '#007AFF' : '#f0f0f0')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(4)
            .onClick(() => {
              this.model = model;
            })
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)
    }
  }

  /**
   * 构建操作按钮区域
   */
  @Builder
  buildActionButtons() {
    Column({ space: 12 }) {
      // 保存按钮
      Button('保存配置')
        .type(ButtonType.Capsule)
        .fontSize(16)
        .backgroundColor('#4caf50')
        .width('100%')
        .height('48vp')
        .enabled(this.apiKey.trim().length > 0)
        .onClick(() => {
          this.saveConfig();
        })

      // 清除配置按钮
      Button('清除配置')
        .type(ButtonType.Normal)
        .fontSize(14)
        .fontColor('#f44336')
        .backgroundColor('transparent')
        .width('100%')
        .height('40vp')
        .onClick(() => {
          this.clearConfig();
        })
    }
    .width('100%')
  }

  /**
   * 构建页面头部
   */
  @Builder
  buildHeader() {
    AppHeader({
      title: '大模型配置',
      showBack: true,
      showAction: false
    })
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    PageLoadingView({ message: '保存配置中...' })
  }
}