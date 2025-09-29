/**
 * 主题定制页面
 * 提供主题切换、个性化设置、颜色定制等功能
 */

import { ThemeManager, ThemeMode, ThemeType, FontSizeType, ColorTheme, FontConfig, ThemeConfig } from '../../services/theme/ThemeManager';
import { UIConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct ThemeCustomizationPage {
  @State currentTheme: ThemeConfig | null = null;
  @State availableColorThemes: ColorTheme[] = [];
  @State availableFonts: FontConfig[] = [];
  @State selectedThemeMode: ThemeMode = ThemeMode.LIGHT;
  @State selectedThemeType: ThemeType = ThemeType.DEFAULT;
  @State selectedFontSize: FontSizeType = FontSizeType.NORMAL;
  @State showColorPicker: boolean = false;
  @State showCustomDialog: boolean = false;
  @State customPrimaryColor: string = '#2196F3';
  @State customSecondaryColor: string = '#FF9800';
  @State customBackgroundColor: string = '#F5F5F5';
  @State previewMode: boolean = false;

  // 个性化选项状态
  @State enableGradients: boolean = true;
  @State enableShadows: boolean = true;
  @State enableBlur: boolean = false;
  @State borderRadius: number = 8;
  @State cardElevation: number = 2;
  @State iconStyle: 'filled' | 'outlined' | 'rounded' = 'filled';
  @State animationEnabled: boolean = true;
  @State animationDuration: number = 300;

  private themeManager = ThemeManager.getInstance();

  aboutToAppear() {
    this.initializePage();
  }

  /**
   * 初始化页面
   */
  async initializePage() {
    try {
      // 获取当前主题配置
      this.currentTheme = this.themeManager.getCurrentTheme();
      
      // 获取可用主题和字体
      this.availableColorThemes = this.themeManager.getAvailableColorThemes();
      this.availableFonts = this.themeManager.getAvailableFontConfigs();
      
      // 设置当前选择状态
      if (this.currentTheme) {
        this.selectedThemeMode = this.currentTheme.mode;
        this.selectedThemeType = this.currentTheme.type;
        this.enableGradients = this.currentTheme.customizations.enableGradients;
        this.enableShadows = this.currentTheme.customizations.enableShadows;
        this.enableBlur = this.currentTheme.customizations.enableBlur;
        this.borderRadius = this.currentTheme.customizations.borderRadius;
        this.cardElevation = this.currentTheme.customizations.cardElevation;
        this.iconStyle = this.currentTheme.customizations.iconStyle;
        this.animationEnabled = this.currentTheme.animationConfig.enabled;
        this.animationDuration = this.currentTheme.animationConfig.duration;
      }
      
    } catch (error) {
      console.error('Failed to initialize theme page:', error);
    }
  }

  /**
   * 切换主题模式
   */
  async onThemeModeChange(mode: ThemeMode) {
    try {
      this.selectedThemeMode = mode;
      await this.themeManager.setThemeMode(mode);
      this.currentTheme = this.themeManager.getCurrentTheme();
    } catch (error) {
      console.error('Failed to change theme mode:', error);
    }
  }

  /**
   * 切换主题类型
   */
  async onThemeTypeChange(type: ThemeType) {
    try {
      this.selectedThemeType = type;
      await this.themeManager.setThemeType(type);
      this.currentTheme = this.themeManager.getCurrentTheme();
    } catch (error) {
      console.error('Failed to change theme type:', error);
    }
  }

  /**
   * 切换字体大小
   */
  async onFontSizeChange(size: FontSizeType) {
    try {
      this.selectedFontSize = size;
      await this.themeManager.setFontSize(size);
      this.currentTheme = this.themeManager.getCurrentTheme();
    } catch (error) {
      console.error('Failed to change font size:', error);
    }
  }

  /**
   * 应用自定义颜色
   */
  async applyCustomColors() {
    try {
      await this.themeManager.setCustomColorTheme({
        primary: this.customPrimaryColor,
        secondary: this.customSecondaryColor,
        background: this.customBackgroundColor
      });
      this.currentTheme = this.themeManager.getCurrentTheme();
      this.showCustomDialog = false;
    } catch (error) {
      console.error('Failed to apply custom colors:', error);
    }
  }

  /**
   * 更新个性化设置
   */
  async updateCustomizations() {
    try {
      await this.themeManager.setCustomizations({
        enableGradients: this.enableGradients,
        enableShadows: this.enableShadows,
        enableBlur: this.enableBlur,
        borderRadius: this.borderRadius,
        cardElevation: this.cardElevation,
        iconStyle: this.iconStyle
      });
      
      await this.themeManager.setAnimationConfig({
        enabled: this.animationEnabled,
        duration: this.animationDuration
      });
      
      this.currentTheme = this.themeManager.getCurrentTheme();
    } catch (error) {
      console.error('Failed to update customizations:', error);
    }
  }

  /**
   * 重置为默认主题
   */
  async resetToDefault() {
    try {
      await this.themeManager.resetToDefault();
      await this.initializePage();
    } catch (error) {
      console.error('Failed to reset theme:', error);
    }
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Button() {
          Image($r('app.media.ic_back'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          // 返回上一页
        })

        Text('主题定制')
          .fontSize(UIConstants.FONT_SIZE_TITLE)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button() {
          Image($r('app.media.ic_preview'))
            .width('20vp')
            .height('20vp')
            .fillColor(this.previewMode ? $r('app.color.primary') : $r('app.color.text_primary'))
        }
        .type(ButtonType.Circle)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.previewMode = !this.previewMode;
        })
      }
      .width('100%')
      .height('56vp')
      .padding({
        left: UIConstants.DEFAULT_PADDING,
        right: UIConstants.DEFAULT_PADDING
      })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      Scroll() {
        Column({ space: UIConstants.LARGE_PADDING }) {
          // 主题预览卡片
          if (this.currentTheme) {
            this.buildThemePreview()
          }

          // 主题模式选择
          this.buildThemeModeSection()

          // 主题类型选择
          this.buildThemeTypeSection()

          // 字体设置
          this.buildFontSection()

          // 个性化设置
          this.buildCustomizationSection()

          // 动画设置
          this.buildAnimationSection()

          // 操作按钮
          this.buildActionButtons()
        }
        .width('100%')
        .padding(UIConstants.DEFAULT_PADDING)
      }
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    // 自定义颜色对话框
    .bindSheet($$this.showCustomDialog, this.buildCustomColorDialog(), {
      height: 400,
      dragBar: true
    })
  }

  /**
   * 构建主题预览
   */
  @Builder
  buildThemePreview() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Row() {
          Text('主题预览')
            .fontSize(UIConstants.FONT_SIZE_HEADING)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Text(this.currentTheme?.colorTheme.name || '')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')

        // 颜色预览
        Row({ space: UIConstants.SMALL_PADDING }) {
          this.buildColorPreview('主色', this.currentTheme?.colorTheme.colors.primary || '#2196F3')
          this.buildColorPreview('辅色', this.currentTheme?.colorTheme.colors.secondary || '#FF9800')
          this.buildColorPreview('背景', this.currentTheme?.colorTheme.colors.background || '#F5F5F5')
          this.buildColorPreview('表面', this.currentTheme?.colorTheme.colors.surface || '#FFFFFF')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)

        // 示例界面预览
        Column({ space: UIConstants.SMALL_PADDING }) {
          Row() {
            Circle({ width: 32, height: 32 })
              .fill(this.currentTheme?.colorTheme.colors.primary || '#2196F3')
            
            Column({ space: 2 }) {
              Text('示例联系人')
                .fontSize(UIConstants.FONT_SIZE_BODY)
                .fontColor($r('app.color.text_primary'))
              
              Text('今天生日')
                .fontSize(UIConstants.FONT_SIZE_CAPTION)
                .fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: UIConstants.SMALL_PADDING })

            Button('祝福')
              .type(ButtonType.Normal)
              .backgroundColor(this.currentTheme?.colorTheme.colors.secondary || '#FF9800')
              .fontColor(Color.White)
              .fontSize(UIConstants.FONT_SIZE_CAPTION)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          }
          .width('100%')
          .padding(UIConstants.SMALL_PADDING)
          .backgroundColor($r('app.color.card_background'))
          .borderRadius(this.borderRadius)
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建颜色预览
   */
  @Builder
  buildColorPreview(label: string, color: string) {
    Column({ space: 4 }) {
      Circle({ width: 32, height: 32 })
        .fill(color)
        .border({
          width: 1,
          color: $r('app.color.divider')
        })
      
      Text(label)
        .fontSize(UIConstants.FONT_SIZE_CAPTION)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建主题模式选择
   */
  @Builder
  buildThemeModeSection() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Text('主题模式')
          .fontSize(UIConstants.FONT_SIZE_HEADING)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        Row({ space: UIConstants.SMALL_PADDING }) {
          ForEach([
            { mode: ThemeMode.LIGHT, name: '浅色', icon: $r('app.media.ic_light_mode') },
            { mode: ThemeMode.DARK, name: '深色', icon: $r('app.media.ic_dark_mode') },
            { mode: ThemeMode.AUTO, name: '自动', icon: $r('app.media.ic_auto_mode') }
          ], (item) => {
            Column({ space: UIConstants.SMALL_PADDING }) {
              Button() {
                Image(item.icon)
                  .width('24vp')
                  .height('24vp')
                  .fillColor(this.selectedThemeMode === item.mode ? Color.White : $r('app.color.text_primary'))
              }
              .type(ButtonType.Circle)
              .width('48vp')
              .height('48vp')
              .backgroundColor(this.selectedThemeMode === item.mode ? $r('app.color.primary') : $r('app.color.background'))
              .onClick(() => this.onThemeModeChange(item.mode))

              Text(item.name)
                .fontSize(UIConstants.FONT_SIZE_CAPTION)
                .fontColor($r('app.color.text_secondary'))
            }
            .alignItems(HorizontalAlign.Center)
            .layoutWeight(1)
          })
        }
        .width('100%')
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建主题类型选择
   */
  @Builder
  buildThemeTypeSection() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Row() {
          Text('主题风格')
            .fontSize(UIConstants.FONT_SIZE_HEADING)
            .fontWeight(FontWeight.Medium)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Button('自定义')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.secondary'))
            .fontColor(Color.White)
            .fontSize(UIConstants.FONT_SIZE_CAPTION)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .onClick(() => {
              this.showCustomDialog = true;
            })
        }
        .width('100%')

        Grid() {
          ForEach(this.availableColorThemes.filter(t => !t.isDark), (theme: ColorTheme) => {
            GridItem() {
              Column({ space: UIConstants.SMALL_PADDING }) {
                Circle({ width: 40, height: 40 })
                  .fill(theme.colors.primary)
                  .border({
                    width: this.selectedThemeType === this.getThemeTypeByColorTheme(theme) ? 3 : 1,
                    color: this.selectedThemeType === this.getThemeTypeByColorTheme(theme) 
                      ? $r('app.color.primary') 
                      : $r('app.color.divider')
                  })

                Text(theme.name)
                  .fontSize(UIConstants.FONT_SIZE_CAPTION)
                  .fontColor($r('app.color.text_secondary'))
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
              .onClick(() => {
                const themeType = this.getThemeTypeByColorTheme(theme);
                if (themeType) {
                  this.onThemeTypeChange(themeType);
                }
              })
            }
          })
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(UIConstants.DEFAULT_PADDING)
        .columnsGap(UIConstants.DEFAULT_PADDING)
        .width('100%')
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建字体设置
   */
  @Builder
  buildFontSection() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Text('字体设置')
          .fontSize(UIConstants.FONT_SIZE_HEADING)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        // 字体大小
        Row() {
          Text('字体大小')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Row({ space: UIConstants.SMALL_PADDING }) {
            ForEach([
              { size: FontSizeType.SMALL, name: '小' },
              { size: FontSizeType.NORMAL, name: '标准' },
              { size: FontSizeType.LARGE, name: '大' },
              { size: FontSizeType.EXTRA_LARGE, name: '特大' }
            ], (item) => {
              Button(item.name)
                .type(ButtonType.Normal)
                .backgroundColor(this.selectedFontSize === item.size ? $r('app.color.primary') : $r('app.color.background'))
                .fontColor(this.selectedFontSize === item.size ? Color.White : $r('app.color.text_primary'))
                .fontSize(UIConstants.FONT_SIZE_CAPTION)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .onClick(() => this.onFontSizeChange(item.size))
            })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 字体预览
        Text('这是字体效果预览文字 Aa Bb Cc 123')
          .fontSize(UIConstants.FONT_SIZE_BODY * (this.currentTheme?.fontConfig.sizeMultiplier || 1.0))
          .fontColor($r('app.color.text_primary'))
          .fontFamily(this.currentTheme?.fontConfig.fontFamily || 'HarmonyHeiTi')
          .letterSpacing(this.currentTheme?.fontConfig.letterSpacing || 0)
          .lineHeight(this.currentTheme?.fontConfig.lineHeight || 1.4)
          .width('100%')
          .padding(UIConstants.DEFAULT_PADDING)
          .backgroundColor($r('app.color.background'))
          .borderRadius(UIConstants.BORDER_RADIUS)
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建个性化设置
   */
  @Builder
  buildCustomizationSection() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Text('个性化设置')
          .fontSize(UIConstants.FONT_SIZE_HEADING)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        // 视觉效果开关
        Column({ space: UIConstants.SMALL_PADDING }) {
          this.buildSwitchItem('渐变效果', this.enableGradients, (value: boolean) => {
            this.enableGradients = value;
            this.updateCustomizations();
          })
          
          this.buildSwitchItem('阴影效果', this.enableShadows, (value: boolean) => {
            this.enableShadows = value;
            this.updateCustomizations();
          })
          
          this.buildSwitchItem('模糊效果', this.enableBlur, (value: boolean) => {
            this.enableBlur = value;
            this.updateCustomizations();
          })
        }

        // 圆角设置
        Row() {
          Text('圆角大小')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Slider({
            value: this.borderRadius,
            min: 0,
            max: 20,
            style: SliderStyle.OutSet
          })
          .width('120vp')
          .onChange((value: number) => {
            this.borderRadius = Math.round(value);
            this.updateCustomizations();
          })

          Text(`${this.borderRadius}px`)
            .fontSize(UIConstants.FONT_SIZE_CAPTION)
            .fontColor($r('app.color.text_secondary'))
            .width('40vp')
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 卡片阴影
        Row() {
          Text('卡片阴影')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Slider({
            value: this.cardElevation,
            min: 0,
            max: 8,
            style: SliderStyle.OutSet
          })
          .width('120vp')
          .onChange((value: number) => {
            this.cardElevation = Math.round(value);
            this.updateCustomizations();
          })

          Text(`${this.cardElevation}dp`)
            .fontSize(UIConstants.FONT_SIZE_CAPTION)
            .fontColor($r('app.color.text_secondary'))
            .width('40vp')
            .textAlign(TextAlign.End)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 图标样式
        Row() {
          Text('图标样式')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Row({ space: UIConstants.SMALL_PADDING }) {
            ForEach([
              { style: 'filled', name: '实心' },
              { style: 'outlined', name: '线条' },
              { style: 'rounded', name: '圆润' }
            ], (item) => {
              Button(item.name)
                .type(ButtonType.Normal)
                .backgroundColor(this.iconStyle === item.style ? $r('app.color.primary') : $r('app.color.background'))
                .fontColor(this.iconStyle === item.style ? Color.White : $r('app.color.text_primary'))
                .fontSize(UIConstants.FONT_SIZE_CAPTION)
                .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                .onClick(() => {
                  this.iconStyle = item.style as any;
                  this.updateCustomizations();
                })
            })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建动画设置
   */
  @Builder
  buildAnimationSection() {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Text('动画设置')
          .fontSize(UIConstants.FONT_SIZE_HEADING)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))

        this.buildSwitchItem('启用动画', this.animationEnabled, (value: boolean) => {
          this.animationEnabled = value;
          this.updateCustomizations();
        })

        if (this.animationEnabled) {
          Row() {
            Text('动画速度')
              .fontSize(UIConstants.FONT_SIZE_BODY)
              .fontColor($r('app.color.text_primary'))
              .layoutWeight(1)

            Slider({
              value: this.animationDuration,
              min: 100,
              max: 800,
              style: SliderStyle.OutSet
            })
            .width('120vp')
            .onChange((value: number) => {
              this.animationDuration = Math.round(value);
              this.updateCustomizations();
            })

            Text(`${this.animationDuration}ms`)
              .fontSize(UIConstants.FONT_SIZE_CAPTION)
              .fontColor($r('app.color.text_secondary'))
              .width('50vp')
              .textAlign(TextAlign.End)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建操作按钮
   */
  @Builder
  buildActionButtons() {
    Row({ space: UIConstants.DEFAULT_PADDING }) {
      Button('重置默认')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.divider'))
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
        .onClick(() => this.resetToDefault())

      Button('保存设置')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .layoutWeight(1)
        .onClick(() => {
          // 设置已实时保存，这里可以显示成功提示
          console.log('Theme settings saved');
        })
    }
    .width('100%')
  }

  /**
   * 构建开关项
   */
  @Builder
  buildSwitchItem(label: string, value: boolean, onChange: (value: boolean) => void) {
    Row() {
      Text(label)
        .fontSize(UIConstants.FONT_SIZE_BODY)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)

      Toggle({ type: ToggleType.Switch, isOn: value })
        .onChange(onChange)
    }
    .width('100%')
    .height('40vp')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建自定义颜色对话框
   */
  @Builder
  buildCustomColorDialog() {
    Column({ space: UIConstants.LARGE_PADDING }) {
      Text('自定义颜色')
        .fontSize(UIConstants.FONT_SIZE_HEADING)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      Column({ space: UIConstants.DEFAULT_PADDING }) {
        // 主色
        Row() {
          Text('主色调')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Row({ space: UIConstants.SMALL_PADDING }) {
            Circle({ width: 32, height: 32 })
              .fill(this.customPrimaryColor)
              .border({ width: 1, color: $r('app.color.divider') })

            TextInput({ text: this.customPrimaryColor })
              .width('80vp')
              .height('32vp')
              .fontSize(UIConstants.FONT_SIZE_CAPTION)
              .onChange((value: string) => {
                if (this.isValidColor(value)) {
                  this.customPrimaryColor = value;
                }
              })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 辅色
        Row() {
          Text('辅色调')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Row({ space: UIConstants.SMALL_PADDING }) {
            Circle({ width: 32, height: 32 })
              .fill(this.customSecondaryColor)
              .border({ width: 1, color: $r('app.color.divider') })

            TextInput({ text: this.customSecondaryColor })
              .width('80vp')
              .height('32vp')
              .fontSize(UIConstants.FONT_SIZE_CAPTION)
              .onChange((value: string) => {
                if (this.isValidColor(value)) {
                  this.customSecondaryColor = value;
                }
              })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 背景色
        Row() {
          Text('背景色')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Row({ space: UIConstants.SMALL_PADDING }) {
            Circle({ width: 32, height: 32 })
              .fill(this.customBackgroundColor)
              .border({ width: 1, color: $r('app.color.divider') })

            TextInput({ text: this.customBackgroundColor })
              .width('80vp')
              .height('32vp')
              .fontSize(UIConstants.FONT_SIZE_CAPTION)
              .onChange((value: string) => {
                if (this.isValidColor(value)) {
                  this.customBackgroundColor = value;
                }
              })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)
      }

      Row({ space: UIConstants.DEFAULT_PADDING }) {
        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.divider'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showCustomDialog = false;
          })

        Button('应用')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.applyCustomColors())
      }
      .width('100%')
    }
    .width('100%')
    .padding(UIConstants.LARGE_PADDING)
  }

  // 辅助方法

  private getThemeTypeByColorTheme(colorTheme: ColorTheme): ThemeType | null {
    const typeMap: Record<string, ThemeType> = {
      'default_light': ThemeType.DEFAULT,
      'spring_light': ThemeType.SPRING,
      'summer_light': ThemeType.SUMMER,
      'autumn_light': ThemeType.AUTUMN,
      'winter_light': ThemeType.WINTER,
      'birthday_light': ThemeType.BIRTHDAY
    };

    return typeMap[colorTheme.id] || null;
  }

  private isValidColor(color: string): boolean {
    return /^#[0-9A-Fa-f]{6}$/.test(color);
  }
}