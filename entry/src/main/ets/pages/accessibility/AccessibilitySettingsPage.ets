/**
 * 无障碍设置页面
 * 提供完整的无障碍功能配置界面，包括视觉辅助、听觉辅助、触觉反馈和适老化设置
 */

/**
 * 模式选项接口
 */
interface ModeOption {
  value: string;
  label: string;
  description?: string;
  icon?: Resource;
}

/**
 * 设置项接口
 */
interface SettingItem {
  key: string;
  label: string;
  value: string | number | boolean;
  type: 'switch' | 'select' | 'slider' | 'text';
  options?: string[];
  min?: number;
  max?: number;
  description?: string;
}

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  AccessibilityService,
  AccessibilityMode,
  FontSizeLevel,
  ContrastLevel,
  SpeechRate,
  HapticIntensity,
  AccessibilitySettings
} from '../../services/accessibility/AccessibilityService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct AccessibilitySettingsPage {
  @State private settings: AccessibilitySettings | null = null;
  @State private isLoading: boolean = true;
  @State private selectedTab: number = 0;
  @State private showPreview: boolean = false;
  @State private testText: string = '这是测试文本，用于预览无障碍设置的效果';

  private accessibilityService = AccessibilityService.getInstance();

  // 标签页配置
  private tabs = [
    { id: 'visual', name: '视觉', icon: 'visibility' },
    { id: 'audio', name: '听觉', icon: 'hearing' },
    { id: 'touch', name: '触觉', icon: 'touch' },
    { id: 'elderly', name: '适老化', icon: 'elderly' },
    { id: 'advanced', name: '高级', icon: 'settings' }
  ];

  // 无障碍模式选项
  private modeOptions = [
    { value: AccessibilityMode.NORMAL, label: '正常模式', description: '默认界面模式' },
    { value: AccessibilityMode.HIGH_CONTRAST, label: '高对比度', description: '提高文字与背景的对比度' },
    { value: AccessibilityMode.LARGE_TEXT, label: '大字体', description: '增大文字和按钮尺寸' },
    { value: AccessibilityMode.ELDERLY_MODE, label: '长者模式', description: '专为长者优化的界面' },
    { value: AccessibilityMode.LOW_VISION, label: '低视力', description: '弱视用户优化模式' },
    { value: AccessibilityMode.COLOR_BLIND, label: '色盲友好', description: '适合色盲用户的配色' },
    { value: AccessibilityMode.VOICE_OVER, label: '语音朗读', description: '屏幕阅读器模式' },
    { value: AccessibilityMode.SIMPLIFIED, label: '简化界面', description: '简化操作的界面模式' }
  ];

  // 字体大小选项
  private fontSizeOptions = [
    { value: FontSizeLevel.SMALL, label: '小', size: 12 },
    { value: FontSizeLevel.NORMAL, label: '标准', size: 14 },
    { value: FontSizeLevel.LARGE, label: '大', size: 18 },
    { value: FontSizeLevel.EXTRA_LARGE, label: '特大', size: 22 },
    { value: FontSizeLevel.HUGE, label: '巨大', size: 28 }
  ];

  // 对比度选项
  private contrastOptions = [
    { value: ContrastLevel.LOW, label: '低对比度' },
    { value: ContrastLevel.NORMAL, label: '标准对比度' },
    { value: ContrastLevel.HIGH, label: '高对比度' },
    { value: ContrastLevel.MAXIMUM, label: '最高对比度' }
  ];

  // 语音速度选项
  private speechRateOptions = [
    { value: SpeechRate.VERY_SLOW, label: '很慢', rate: 0.5 },
    { value: SpeechRate.SLOW, label: '慢', rate: 0.75 },
    { value: SpeechRate.NORMAL, label: '正常', rate: 1.0 },
    { value: SpeechRate.FAST, label: '快', rate: 1.25 },
    { value: SpeechRate.VERY_FAST, label: '很快', rate: 1.5 }
  ];

  // 触觉强度选项
  private hapticOptions = [
    { value: HapticIntensity.OFF, label: '关闭' },
    { value: HapticIntensity.LIGHT, label: '轻微' },
    { value: HapticIntensity.MEDIUM, label: '中等' },
    { value: HapticIntensity.STRONG, label: '强烈' }
  ];

  aboutToAppear() {
    this.loadSettings();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (!this.settings) {
        this.buildErrorView()
      } else {
        Column() {
          // 快速模式选择
          if (this.selectedTab === 0) {
            this.buildQuickModes()
          }
          
          // 标签栏
          this.buildTabBar()
          
          // 内容区域
          this.buildTabContent()
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showPreview ? this.buildPreviewDialog() : null, { align: Alignment.Center })
  }

  /**
   * 构建标题栏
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

      Text('无障碍设置')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Row({ space: 8 }) {
        // 预览按钮
        Button() {
          Image($r('app.media.ic_preview'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.showPreview = true;
        })

        // 重置按钮
        Button() {
          Image($r('app.media.ic_reset'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.resetSettings();
        })
      }
    }
    .width('100%')
    .height('56vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
    .shadow({
      radius: 2,
      color: Color.Black,
      offsetX: 0,
      offsetY: 1
    })
  }

  /**
   * 构建快速模式选择
   */
  @Builder
  buildQuickModes() {
    Column({ space: 12 }) {
      Text('快速设置')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Text('选择预设模式以快速配置无障碍功能')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(16)

      Grid() {
        ForEach(this.modeOptions, (option) => {
          this.buildModeCard(option)
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建模式卡片
   */
  @Builder
  buildModeCard(option: ModeOption) {
    GridItem() {
      Column({ space: 8 }) {
        Circle({ width: 32, height: 32 })
          .fill(this.settings?.currentMode === option.value ? $r('app.color.primary') : $r('app.color.surface'))
          .overlay(
            Image($r(`app.media.ic_${this.getModeIcon(option.value)}`))
              .width('16vp')
              .height('16vp')
              .fillColor(this.settings?.currentMode === option.value ? Color.White : $r('app.color.text_secondary'))
          )

        Text(option.label)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(option.description)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .lineHeight(14)
      }
      .width('100%')
      .padding(12)
      .backgroundColor(this.settings?.currentMode === option.value ? $r('app.color.primary_background') : $r('app.color.surface'))
      .borderRadius(8)
      .border({
        width: 1,
        color: this.settings?.currentMode === option.value ? $r('app.color.primary') : Color.Transparent
      })
      .onClick(() => {
        this.selectMode(option.value);
      })
    }
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Scroll() {
      Row({ space: 0 }) {
        ForEach(this.tabs, (tab, index: number) => {
          Column({ space: 6 }) {
            Image($r(`app.media.ic_${tab.icon}`))
              .width('20vp')
              .height('20vp')
              .fillColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))

            Text(tab.name)
              .fontSize(12)
              .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

            if (this.selectedTab === index) {
              Divider()
                .width('20vp')
                .height('2vp')
                .color($r('app.color.primary'))
            }
          }
          .width('80vp')
          .height('56vp')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.selectedTab = index;
          })
        })
      }
      .padding({ left: 8, right: 8 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建标签内容
   */
  @Builder
  buildTabContent() {
    switch (this.selectedTab) {
      case 0:
        this.buildVisualTab();
        break;
      case 1:
        this.buildAudioTab();
        break;
      case 2:
        this.buildTouchTab();
        break;
      case 3:
        this.buildElderlyTab();
        break;
      case 4:
        this.buildAdvancedTab();
        break;
    }
  }

  /**
   * 构建视觉辅助标签页
   */
  @Builder
  buildVisualTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 字体设置
        this.buildSection('字体设置', [
          this.buildFontSizeSelector(),
          this.buildToggleItem('大按钮', '使用更大的按钮尺寸', this.settings?.largeButtons || false, (value) => {
            this.updateSetting('largeButtons', value);
          })
        ])

        // 颜色和对比度
        this.buildSection('颜色和对比度', [
          this.buildContrastSelector(),
          this.buildToggleItem('高对比度模式', '增强文字与背景的对比度', this.settings?.highContrastMode || false, (value) => {
            this.updateSetting('highContrastMode', value);
          }),
          this.buildToggleItem('色盲友好', '使用色盲友好的配色方案', this.settings?.colorBlindFriendly || false, (value) => {
            this.updateSetting('colorBlindFriendly', value);
          })
        ])

        // 动画和效果
        this.buildSection('动画和效果', [
          this.buildToggleItem('减少动画', '减少界面动画和过渡效果', this.settings?.reduceMotion || false, (value) => {
            this.updateSetting('reduceMotion', value);
          })
        ])

        // 预览区域
        this.buildPreviewSection()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建听觉辅助标签页
   */
  @Builder
  buildAudioTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 语音朗读
        this.buildSection('语音朗读', [
          this.buildToggleItem('启用语音朗读', '屏幕内容语音播报', this.settings?.voiceOverEnabled || false, (value) => {
            this.updateSetting('voiceOverEnabled', value);
          }),
          this.buildSpeechRateSelector(),
          this.buildToggleItem('音频描述', '为图像和视频提供音频描述', this.settings?.audioDescription || false, (value) => {
            this.updateSetting('audioDescription', value);
          })
        ])

        // 声音反馈
        this.buildSection('声音反馈', [
          this.buildToggleItem('声音反馈', '操作时播放提示音', this.settings?.soundFeedback || false, (value) => {
            this.updateSetting('soundFeedback', value);
          })
        ])

        // 测试区域
        this.buildTestSection()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建触觉反馈标签页
   */
  @Builder
  buildTouchTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 触觉反馈
        this.buildSection('触觉反馈', [
          this.buildToggleItem('启用触觉反馈', '操作时提供震动反馈', this.settings?.hapticFeedback || false, (value) => {
            this.updateSetting('hapticFeedback', value);
          }),
          this.buildHapticIntensitySelector()
        ])

        // 触摸辅助
        this.buildSection('触摸辅助', [
          this.buildToggleItem('触摸辅助', '增强触摸操作的反馈', this.settings?.touchAssist || false, (value) => {
            this.updateSetting('touchAssist', value);
          }),
          this.buildToggleItem('轻点辅助', '确认轻点操作', this.settings?.tapAssist || false, (value) => {
            this.updateSetting('tapAssist', value);
          }),
          this.buildLongPressDelaySelector()
        ])
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建适老化标签页
   */
  @Builder
  buildElderlyTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 长者模式
        this.buildSection('长者模式', [
          this.buildToggleItem('启用长者模式', '专为长者优化的界面和功能', this.settings?.elderlyMode || false, (value) => {
            this.updateSetting('elderlyMode', value);
            this.accessibilityService.enableElderlyMode(value);
          }),
          this.buildToggleItem('简化界面', '使用更简洁的界面布局', this.settings?.simplifiedInterface || false, (value) => {
            this.updateSetting('simplifiedInterface', value);
          })
        ])

        // 长者专属功能
        this.buildElderlyFeatures()

        // 紧急功能
        this.buildEmergencyFeatures()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建高级设置标签页
   */
  @Builder
  buildAdvancedTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 导航辅助
        this.buildSection('导航辅助', [
          this.buildToggleItem('导航辅助', '增强页面导航功能', this.settings?.navigationAssist || false, (value) => {
            this.updateSetting('navigationAssist', value);
          }),
          this.buildToggleItem('键盘导航', '支持键盘快捷键导航', this.settings?.keyboardNavigation || false, (value) => {
            this.updateSetting('keyboardNavigation', value);
          })
        ])

        // 开发者选项
        this.buildSection('开发者选项', [
          this.buildActionItem('导出设置', '将当前设置导出为文件', () => {
            this.exportSettings();
          }),
          this.buildActionItem('导入设置', '从文件导入设置配置', () => {
            this.importSettings();
          }),
          this.buildActionItem('重置所有设置', '恢复为默认设置', () => {
            this.resetAllSettings();
          })
        ])

        // 统计信息
        this.buildUsageStats()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建设置区域
   */
  @Builder
  buildSection(title: string, items: SettingItem[]) {
    Column({ space: 12 }) {
      Text(title)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 0 }) {
        ForEach(items, (item, index: number) => {
          if (item) {
            Column() {
              item
              if (index < items.length - 1) {
                Divider()
                  .width('100%')
                  .height('1vp')
                  .color($r('app.color.divider'))
                  .margin({ top: 16 })
              }
            }
          }
        })
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(8)
      .padding(16)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建开关项
   */
  @Builder
  buildToggleItem(title: string, description: string, value: boolean, onChange: (value: boolean) => void) {
    Row() {
      Column({ space: 2 }) {
        Text(title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        Text(description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .lineHeight(16)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .onChange((isOn: boolean) => {
          onChange(isOn);
          if (isOn) {
            this.accessibilityService.hapticFeedback('medium');
            this.accessibilityService.soundFeedback('tap');
          }
        })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
    .padding({ top: 8, bottom: 8 })
  }

  /**
   * 构建操作项
   */
  @Builder
  buildActionItem(title: string, description: string, action: () => void) {
    Button() {
      Row() {
        Column({ space: 2 }) {
          Text(title)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .textAlign(TextAlign.Start)

          Text(description)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
            .textAlign(TextAlign.Start)
            .lineHeight(16)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Image($r('app.media.ic_arrow_right'))
          .width('16vp')
          .height('16vp')
          .fillColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .type(ButtonType.Normal)
    .backgroundColor(Color.Transparent)
    .width('100%')
    .height('56vp')
    .onClick(() => {
      action();
      this.accessibilityService.hapticFeedback('light');
    })
  }

  /**
   * 构建字体大小选择器
   */
  @Builder
  buildFontSizeSelector() {
    Column({ space: 8 }) {
      Text('字体大小')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Row({ space: 8 }) {
        ForEach(this.fontSizeOptions, (option) => {
          Button(option.label)
            .type(ButtonType.Normal)
            .backgroundColor(this.settings?.fontSize === option.value ? $r('app.color.primary') : $r('app.color.surface'))
            .fontColor(this.settings?.fontSize === option.value ? Color.White : $r('app.color.text_primary'))
            .fontSize(option.size / 2)
            .height('40vp')
            .flexGrow(1)
            .onClick(() => {
              this.updateSetting('fontSize', option.value);
            })
        })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建对比度选择器
   */
  @Builder
  buildContrastSelector() {
    Column({ space: 8 }) {
      Text('对比度')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Column({ space: 4 }) {
        ForEach(this.contrastOptions, (option) => {
          Button() {
            Row() {
              Circle({ width: 16, height: 16 })
                .fill(this.settings?.contrast === option.value ? $r('app.color.primary') : Color.Transparent)
                .stroke({ width: 2, color: $r('app.color.primary') })

              Text(option.label)
                .fontSize(12)
                .fontColor($r('app.color.text_primary'))
                .margin({ left: 8 })
            }
            .width('100%')
            .alignItems(VerticalAlign.Center)
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('100%')
          .height('36vp')
          .onClick(() => {
            this.updateSetting('contrast', option.value);
            this.accessibilityService.setContrast(option.value);
          })
        })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建语音速度选择器
   */
  @Builder
  buildSpeechRateSelector() {
    Column({ space: 8 }) {
      Text('语音速度')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Row({ space: 8 }) {
        ForEach(this.speechRateOptions, (option) => {
          Button(option.label)
            .type(ButtonType.Normal)
            .backgroundColor(this.settings?.speechRate === option.value ? $r('app.color.primary') : $r('app.color.surface'))
            .fontColor(this.settings?.speechRate === option.value ? Color.White : $r('app.color.text_primary'))
            .fontSize(10)
            .height('32vp')
            .flexGrow(1)
            .onClick(() => {
              this.updateSetting('speechRate', option.value);
            })
        })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建触觉强度选择器
   */
  @Builder
  buildHapticIntensitySelector() {
    Column({ space: 8 }) {
      Text('触觉强度')
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Row({ space: 8 }) {
        ForEach(this.hapticOptions, (option) => {
          Button(option.label)
            .type(ButtonType.Normal)
            .backgroundColor(this.settings?.hapticIntensity === option.value ? $r('app.color.primary') : $r('app.color.surface'))
            .fontColor(this.settings?.hapticIntensity === option.value ? Color.White : $r('app.color.text_primary'))
            .fontSize(10)
            .height('32vp')
            .flexGrow(1)
            .onClick(() => {
              this.updateSetting('hapticIntensity', option.value);
              if (option.value !== HapticIntensity.OFF) {
                this.accessibilityService.hapticFeedback('medium');
              }
            })
        })
      }
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建长按延迟选择器
   */
  @Builder
  buildLongPressDelaySelector() {
    Column({ space: 8 }) {
      Text(`长按延迟: ${this.settings?.longPressDelay || 500}ms`)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .width('100%')

      Slider({
        value: this.settings?.longPressDelay || 500,
        min: 200,
        max: 2000,
        step: 100,
        style: SliderStyle.OutSet
      })
        .width('100%')
        .trackColor($r('app.color.surface'))
        .selectedColor($r('app.color.primary'))
        .onChange((value: number) => {
          this.updateSetting('longPressDelay', Math.round(value));
        })
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建预览区域
   */
  @Builder
  buildPreviewSection() {
    Column({ space: 12 }) {
      Text('效果预览')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        Text(this.testText)
          .fontSize(14 * (this.accessibilityService.getFontSizeMultiplier() || 1))
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .lineHeight(20)

        Row({ space: 12 }) {
          Button('普通按钮')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.surface'))
            .fontColor($r('app.color.text_primary'))
            .fontSize(12 * (this.accessibilityService.getFontSizeMultiplier() || 1))
            .height(this.settings?.largeButtons ? 48 : 36)
            .onClick(() => {
              this.accessibilityService.speak('点击了普通按钮');
              this.accessibilityService.hapticFeedback('light');
            })

          Button('主要按钮')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .fontSize(12 * (this.accessibilityService.getFontSizeMultiplier() || 1))
            .height(this.settings?.largeButtons ? 48 : 36)
            .onClick(() => {
              this.accessibilityService.speak('点击了主要按钮');
              this.accessibilityService.hapticFeedback('medium');
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建测试区域
   */
  @Builder
  buildTestSection() {
    Column({ space: 12 }) {
      Text('语音测试')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 12 }) {
        TextInput({ text: this.testText, placeholder: '输入要朗读的文字' })
          .width('100%')
          .onChange((value: string) => {
            this.testText = value;
          })

        Row({ space: 8 }) {
          Button('朗读测试')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .flexGrow(1)
            .onClick(() => {
              this.accessibilityService.speak(this.testText);
            })

          Button('停止朗读')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.surface'))
            .fontColor($r('app.color.text_primary'))
            .flexGrow(1)
            .onClick(() => {
              // TODO: 实现停止朗读
              hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Stop speaking');
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建长者专属功能
   */
  @Builder
  buildElderlyFeatures() {
    Column({ space: 12 }) {
      Text('长者专属功能')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        this.buildElderlyFeatureCard('语音助手', '语音操作和问答', 'voice_assistant')
        this.buildElderlyFeatureCard('大字模式', '超大字体显示', 'large_text')
        this.buildElderlyFeatureCard('简化界面', '减少复杂操作', 'simple_ui')
        this.buildElderlyFeatureCard('语音导航', '语音引导操作', 'voice_guide')
      }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(8)
      .padding(16)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建长者功能卡片
   */
  @Builder
  buildElderlyFeatureCard(title: string, description: string, icon: string) {
    Row({ space: 12 }) {
      Image($r(`app.media.ic_${icon}`))
        .width('24vp')
        .height('24vp')
        .fillColor($r('app.color.primary'))

      Column({ space: 2 }) {
        Text(title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Text(description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Image($r('app.media.ic_arrow_right'))
        .width('16vp')
        .height('16vp')
        .fillColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .height('48vp')
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Elderly feature: ${title}`);
    })
  }

  /**
   * 构建紧急功能
   */
  @Builder
  buildEmergencyFeatures() {
    Column({ space: 12 }) {
      Text('紧急功能')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 12 }) {
        Button('一键求助')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.error'))
          .fontColor(Color.White)
          .width('100%')
          .height('48vp')
          .onClick(() => {
            this.triggerEmergency();
          })

        Button('紧急联系人')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .height('40vp')
          .onClick(() => {
            this.openEmergencyContacts();
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建使用统计
   */
  @Builder
  buildUsageStats() {
    const stats = this.accessibilityService.getAccessibilityStats();
    
    Column({ space: 12 }) {
      Text('使用统计')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Grid() {
        this.buildStatCard('总事件', stats.totalEvents.toString())
        this.buildStatCard('语音使用', stats.voiceOverUsage.toString())
        this.buildStatCard('触觉反馈', stats.hapticUsage.toString())
        this.buildStatCard('焦点变化', stats.focusChanges.toString())
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .width('100%')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建统计卡片
   */
  @Builder
  buildStatCard(label: string, value: string) {
    GridItem() {
      Column({ space: 4 }) {
        Text(value)
          .fontSize(18)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Bold)

        Text(label)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .height('60vp')
      .justifyContent(FlexAlign.Center)
      .backgroundColor(Color.White)
      .borderRadius(8)
    }
  }

  /**
   * 构建预览对话框
   */
  @Builder
  buildPreviewDialog() {
    Column({ space: 20 }) {
      Text('设置预览')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 16 }) {
        Text('当前设置效果预览：')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        // 预览内容
        this.buildPreviewContent()
      }

      Row({ space: 12 }) {
        Button('应用设置')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => {
            this.applySettings();
            this.showPreview = false;
          })

        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showPreview = false;
          })
      }
      .width('100%')
    }
    .width('320vp')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: 4
    })
  }

  /**
   * 构建预览内容
   */
  @Builder
  buildPreviewContent() {
    const multiplier = this.accessibilityService.getFontSizeMultiplier();
    const theme = this.accessibilityService.getCurrentTheme();
    
    Column({ space: 12 }) {
      Text('示例文本')
        .fontSize(16 * multiplier)
        .fontColor(theme.textPrimary)
        .fontWeight(FontWeight.Medium)

      Text('这是一段示例描述文字，用于展示当前字体大小和颜色对比度的效果。')
        .fontSize(12 * multiplier)
        .fontColor(theme.textSecondary)
        .lineHeight(16 * multiplier)

      Button('示例按钮')
        .type(ButtonType.Normal)
        .backgroundColor(theme.primary)
        .fontColor(Color.White)
        .fontSize(12 * multiplier)
        .height(this.settings?.largeButtons ? 48 : 36)
        .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(theme.surface)
    .borderRadius(8)
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column({ space: 16 }) {
      LoadingProgress()
        .width('40vp')
        .height('40vp')
        .color($r('app.color.primary'))

      Text('加载无障碍设置...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建错误视图
   */
  @Builder
  buildErrorView() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_error'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('加载设置失败')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))

      Button('重试')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.loadSettings();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  // 私有方法

  /**
   * 加载设置
   */
  private async loadSettings(): Promise<void> {
    try {
      this.isLoading = true;
      this.settings = this.accessibilityService.getSettings();
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load accessibility settings: ${error}`);
    }
  }

  /**
   * 更新设置
   */
  private async updateSetting(key: string, value: string | number | boolean): Promise<void> {
    try {
      if (!this.settings) return;
      
      const newSettings = { ...this.settings, [key]: value };
      await this.accessibilityService.updateSettings({ [key]: value });
      this.settings = newSettings;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update setting: ${error}`);
    }
  }

  /**
   * 选择模式
   */
  private async selectMode(mode: AccessibilityMode): Promise<void> {
    try {
      await this.accessibilityService.enableAccessibilityMode(mode);
      this.settings = this.accessibilityService.getSettings();
      
      // 语音反馈
      await this.accessibilityService.speak(`已切换到${this.getModeLabel(mode)}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to select mode: ${error}`);
    }
  }

  /**
   * 重置设置
   */
  private resetSettings(): void {
    // TODO: 实现设置重置
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Reset settings');
  }

  /**
   * 应用设置
   */
  private async applySettings(): Promise<void> {
    try {
      // 设置已在服务中自动应用
      await this.accessibilityService.speak('设置已应用');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to apply settings: ${error}`);
    }
  }

  /**
   * 导出设置
   */
  private exportSettings(): void {
    // TODO: 实现设置导出
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Export settings');
  }

  /**
   * 导入设置
   */
  private importSettings(): void {
    // TODO: 实现设置导入
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Import settings');
  }

  /**
   * 重置所有设置
   */
  private resetAllSettings(): void {
    // TODO: 实现全部重置
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Reset all settings');
  }

  /**
   * 触发紧急功能
   */
  private triggerEmergency(): void {
    // TODO: 实现紧急功能
    this.accessibilityService.speak('紧急功能已触发');
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Emergency triggered');
  }

  /**
   * 打开紧急联系人
   */
  private openEmergencyContacts(): void {
    // TODO: 打开紧急联系人页面
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Open emergency contacts');
  }

  /**
   * 工具方法
   */
  private getModeIcon(mode: AccessibilityMode): string {
    const icons = {
      [AccessibilityMode.NORMAL]: 'normal',
      [AccessibilityMode.HIGH_CONTRAST]: 'contrast',
      [AccessibilityMode.LARGE_TEXT]: 'text_size',
      [AccessibilityMode.ELDERLY_MODE]: 'elderly',
      [AccessibilityMode.LOW_VISION]: 'low_vision',
      [AccessibilityMode.COLOR_BLIND]: 'color_blind',
      [AccessibilityMode.VOICE_OVER]: 'voice',
      [AccessibilityMode.SIMPLIFIED]: 'simple'
    };
    return icons[mode] || 'normal';
  }

  private getModeLabel(mode: AccessibilityMode): string {
    const option = this.modeOptions.find(opt => opt.value === mode);
    return option?.label || '未知模式';
  }
}