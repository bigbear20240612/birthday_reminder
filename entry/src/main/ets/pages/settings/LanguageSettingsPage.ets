/**
 * 语言设置页面
 * 提供多语言选择、语言检测、个性化语言配置功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { I18nManager, SupportedLanguage, LanguageInfo, LocaleConfig } from '../../common/i18n/I18nManager';
import { LanguageDetector, LanguageDetectionResult } from '../../common/i18n/LanguageDetector';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct LanguageSettingsPage {
  @State private currentLanguage: SupportedLanguage = SupportedLanguage.ZH_CN;
  @State private supportedLanguages: LanguageInfo[] = [];
  @State private detectedLanguages: SupportedLanguage[] = [];
  @State private config: LocaleConfig = {
    language: SupportedLanguage.ZH_CN,
    fallbackLanguage: SupportedLanguage.EN_US,
    autoDetect: true,
    useSystemLocale: true
  };
  @State private isLoading: boolean = false;
  @State private showDetectionDialog: boolean = false;
  @State private detectionResult: LanguageDetectionResult | null = null;

  private i18nManager = I18nManager.getInstance();
  private languageDetector = LanguageDetector.getInstance();

  aboutToAppear() {
    this.loadLanguageData();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 内容区域
      if (this.isLoading) {
        this.buildLoadingView()
      } else {
        this.buildContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
  }

  /**
   * 构建头部
   */
  @Builder
  buildHeader() {
    Row() {
      Button() {
        Image($r('app.media.ic_back'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        router.back();
      })

      Text(this.i18nManager.t('settings.language'))
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 }) // 补偿按钮宽度，使标题居中

      Blank().width('44vp') // 占位
    }
    .width('100%')
    .height('56vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
    .shadow({
      radius: 1,
      color: Color.Black,
      offsetX: 0,
      offsetY: 1
    })
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column({ space: 16 }) {
      LoadingProgress()
        .width('48vp')
        .height('48vp')
        .color($r('app.color.primary'))

      Text(this.i18nManager.t('common.loading'))
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建内容
   */
  @Builder
  buildContent() {
    Scroll() {
      Column({ space: 20 }) {
        // 当前语言信息
        this.buildCurrentLanguageCard()

        // 智能检测语言
        this.buildLanguageDetectionCard()

        // 语言列表
        this.buildLanguageList()

        // 高级设置
        this.buildAdvancedSettings()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建当前语言卡片
   */
  @Builder
  buildCurrentLanguageCard() {
    Column({ space: 12 }) {
      Row() {
        Text('当前语言')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(this.getCurrentLanguageInfo()?.flag || '🌐')
          .fontSize(20)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(this.getCurrentLanguageInfo()?.nativeName || '')
            .fontSize(18)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

          Text(this.getCurrentLanguageInfo()?.name || '')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Column({ space: 4 }) {
          Text(this.getCurrentLanguageInfo()?.region || '')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.End)

          Row({ space: 4 }) {
            if (this.getCurrentLanguageInfo()?.rtl) {
              Text('RTL')
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor('#FF5722')
                .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                .borderRadius(4)
            }

            Text(this.getCurrentLanguageInfo()?.currency || '')
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
          }
          .justifyContent(FlexAlign.End)
        }
        .alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建语言检测卡片
   */
  @Builder
  buildLanguageDetectionCard() {
    Column({ space: 12 }) {
      Row() {
        Text('智能检测')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Button('检测语言')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .fontSize(12)
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })
          .onClick(() => {
            this.detectLanguage();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.detectedLanguages.length > 0) {
        Text('推荐语言')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        ForEach(this.detectedLanguages, (language: SupportedLanguage) => {
          this.buildDetectedLanguageItem(language)
        })
      } else {
        Text('点击"检测语言"获取智能推荐')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .padding({ top: 8, bottom: 8 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建检测到的语言项
   */
  @Builder
  buildDetectedLanguageItem(language: SupportedLanguage) {
    Row({ space: 12 }) {
      Text(this.getLanguageInfo(language)?.flag || '🌐')
        .fontSize(16)

      Column({ space: 2 }) {
        Text(this.getLanguageInfo(language)?.nativeName || '')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Text(this.getLanguageInfo(language)?.name || '')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Button('使用')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .fontSize(10)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .onClick(() => {
          this.switchLanguage(language);
        })
    }
    .width('100%')
    .height('44vp')
    .padding({ left: 8, right: 8 })
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.switchLanguage(language);
    })
  }

  /**
   * 构建语言列表
   */
  @Builder
  buildLanguageList() {
    Column({ space: 12 }) {
      Text('选择语言')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column() {
        ForEach(this.supportedLanguages, (languageInfo: LanguageInfo, index: number) => {
          this.buildLanguageItem(languageInfo, index)
        })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(12)
    }
    .width('100%')
  }

  /**
   * 构建语言项
   */
  @Builder
  buildLanguageItem(languageInfo: LanguageInfo, index: number) {
    Row({ space: 16 }) {
      // 旗帜
      Text(languageInfo.flag)
        .fontSize(24)
        .width('32vp')
        .textAlign(TextAlign.Center)

      // 语言信息
      Column({ space: 4 }) {
        Text(languageInfo.nativeName)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Row({ space: 8 }) {
          Text(languageInfo.name)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))

          if (languageInfo.rtl) {
            Text('RTL')
              .fontSize(10)
              .fontColor(Color.White)
              .backgroundColor('#FF5722')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(2)
          }
        }
        .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 选中标记
      if (languageInfo.code === this.currentLanguage) {
        Image($r('app.media.ic_check'))
          .width('20vp')
          .height('20vp')
          .fillColor($r('app.color.primary'))
      } else {
        Circle({ width: 20, height: 20 })
          .stroke($r('app.color.border'), 1)
          .fill(Color.Transparent)
      }
    }
    .width('100%')
    .height('64vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(languageInfo.code === this.currentLanguage ? 
      $r('app.color.primary_background') : Color.Transparent)
    .onClick(() => {
      if (languageInfo.code !== this.currentLanguage) {
        this.switchLanguage(languageInfo.code);
      }
    })

    // 分隔线
    if (index < this.supportedLanguages.length - 1) {
      Divider()
        .color($r('app.color.divider'))
        .strokeWidth(0.5)
        .margin({ left: 64 })
    }
  }

  /**
   * 构建高级设置
   */
  @Builder
  buildAdvancedSettings() {
    Column({ space: 16 }) {
      Text('高级设置')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 0 }) {
        // 自动检测系统语言
        this.buildSettingItem(
          '自动检测系统语言',
          '跟随系统语言设置自动切换',
          this.config.autoDetect,
          (value: boolean) => {
            this.updateAutoDetect(value);
          }
        )

        Divider().color($r('app.color.divider')).strokeWidth(0.5)

        // 使用系统区域设置
        this.buildSettingItem(
          '使用系统区域设置',
          '日期和时间格式跟随系统区域',
          this.config.useSystemLocale,
          (value: boolean) => {
            this.updateUseSystemLocale(value);
          }
        )

        Divider().color($r('app.color.divider')).strokeWidth(0.5)

        // 回退语言设置
        this.buildFallbackLanguageItem()
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(12)
    }
    .width('100%')
  }

  /**
   * 构建设置项
   */
  @Builder
  buildSettingItem(title: string, description: string, value: boolean, onChanged: (value: boolean) => void) {
    Row({ space: 16 }) {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Text(description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .onChange((isOn: boolean) => {
          onChanged(isOn);
        })
        .selectedColor($r('app.color.primary'))
    }
    .width('100%')
    .height('64vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建回退语言项
   */
  @Builder
  buildFallbackLanguageItem() {
    Row({ space: 16 }) {
      Column({ space: 4 }) {
        Text('回退语言')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })

        Text('翻译缺失时使用的备用语言')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .alignRules({ left: { anchor: '__container__', align: HorizontalAlign.Start } })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Row({ space: 8 }) {
        Text(this.getLanguageInfo(this.config.fallbackLanguage)?.flag || '🌐')
          .fontSize(16)

        Text(this.getLanguageInfo(this.config.fallbackLanguage)?.nativeName || '')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Image($r('app.media.ic_arrow_right'))
          .width('16vp')
          .height('16vp')
          .fillColor($r('app.color.text_secondary'))
      }
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('64vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.showFallbackLanguageDialog();
    })
  }

  // 私有方法

  /**
   * 加载语言数据
   */
  private async loadLanguageData(): Promise<void> {
    try {
      this.isLoading = true;
      
      this.currentLanguage = this.i18nManager.getCurrentLanguage();
      this.supportedLanguages = this.i18nManager.getSupportedLanguages();
      this.config = this.i18nManager.getConfig();
      
      // 获取推荐语言
      this.detectedLanguages = await this.languageDetector.recommendLanguages(this.currentLanguage);
      
      this.isLoading = false;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Language data loaded');
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load language data: ${error}`);
    }
  }

  /**
   * 检测语言
   */
  private async detectLanguage(): Promise<void> {
    try {
      this.detectionResult = await this.languageDetector.detectBestLanguage();
      this.detectedLanguages = [
        this.detectionResult.detectedLanguage,
        ...this.detectionResult.alternatives
      ].filter(lang => lang !== this.currentLanguage);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Language detection completed: ${this.detectionResult.detectedLanguage}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Language detection failed: ${error}`);
    }
  }

  /**
   * 切换语言
   */
  private async switchLanguage(language: SupportedLanguage): Promise<void> {
    try {
      await this.i18nManager.switchLanguage(language);
      this.currentLanguage = language;
      
      // 重新加载推荐语言
      this.detectedLanguages = await this.languageDetector.recommendLanguages(this.currentLanguage);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Language switched to: ${language}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to switch language: ${error}`);
    }
  }

  /**
   * 更新自动检测设置
   */
  private async updateAutoDetect(enabled: boolean): Promise<void> {
    try {
      await this.i18nManager.updateConfig({ autoDetect: enabled });
      this.config.autoDetect = enabled;
      
      if (enabled) {
        // 执行语言检测
        await this.detectLanguage();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update auto detect: ${error}`);
    }
  }

  /**
   * 更新系统区域设置
   */
  private async updateUseSystemLocale(enabled: boolean): Promise<void> {
    try {
      await this.i18nManager.updateConfig({ useSystemLocale: enabled });
      this.config.useSystemLocale = enabled;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update system locale setting: ${error}`);
    }
  }

  /**
   * 显示回退语言对话框
   */
  private showFallbackLanguageDialog(): void {
    // TODO: 实现回退语言选择对话框
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Show fallback language dialog');
  }

  /**
   * 获取当前语言信息
   */
  private getCurrentLanguageInfo(): LanguageInfo | undefined {
    return this.supportedLanguages.find(lang => lang.code === this.currentLanguage);
  }

  /**
   * 获取语言信息
   */
  private getLanguageInfo(language: SupportedLanguage): LanguageInfo | undefined {
    return this.supportedLanguages.find(lang => lang.code === language);
  }
}