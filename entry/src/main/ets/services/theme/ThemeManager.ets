/**
 * 主题管理器
 * 提供主题切换、个性化定制、动态色彩、字体管理等功能
 */

import { PreferencesService } from '../storage/PreferencesService';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants, StorageConstants } from '../../common/constants/AppConstants';

/**
 * 主题模式枚举
 */
export enum ThemeMode {
  LIGHT = 'light',
  DARK = 'dark',
  AUTO = 'auto',
  CUSTOM = 'custom'
}

/**
 * 预设主题类型
 */
export enum ThemeType {
  DEFAULT = 'default',
  SPRING = 'spring',
  SUMMER = 'summer',
  AUTUMN = 'autumn',
  WINTER = 'winter',
  BIRTHDAY = 'birthday',
  ELEGANT = 'elegant',
  VIBRANT = 'vibrant',
  MINIMAL = 'minimal',
  CUSTOM = 'custom'
}

/**
 * 字体大小类型
 */
export enum FontSizeType {
  SMALL = 'small',
  NORMAL = 'normal',
  LARGE = 'large',
  EXTRA_LARGE = 'extra_large'
}

/**
 * 颜色主题接口
 */
export interface ColorTheme {
  id: string;
  name: string;
  description: string;
  preview: string;
  colors: {
    primary: string;
    primaryVariant: string;
    secondary: string;
    secondaryVariant: string;
    surface: string;
    background: string;
    error: string;
    onPrimary: string;
    onSecondary: string;
    onSurface: string;
    onBackground: string;
    onError: string;
  };
  isDark: boolean;
}

/**
 * 字体配置接口
 */
export interface FontConfig {
  id: string;
  name: string;
  displayName: string;
  fontFamily: string;
  sizeMultiplier: number;
  letterSpacing: number;
  lineHeight: number;
}

/**
 * 动画配置接口
 */
export interface AnimationConfig {
  enabled: boolean;
  duration: number;
  curve: string;
  scale: number;
}

/**
 * 主题配置接口
 */
export interface ThemeConfig {
  mode: ThemeMode;
  type: ThemeType;
  colorTheme: ColorTheme;
  fontConfig: FontConfig;
  animationConfig: AnimationConfig;
  customizations: {
    enableGradients: boolean;
    enableShadows: boolean;
    enableBlur: boolean;
    borderRadius: number;
    cardElevation: number;
    iconStyle: 'filled' | 'outlined' | 'rounded';
  };
}

/**
 * 主题事件接口
 */
export interface ThemeEvent {
  type: 'theme_changed' | 'colors_changed' | 'font_changed' | 'animation_changed';
  data: any;
  timestamp: string;
}

export class ThemeManager {
  private static instance: ThemeManager;
  private preferencesService = PreferencesService.getInstance();
  private currentTheme: ThemeConfig | null = null;
  private colorThemes: ColorTheme[] = [];
  private fontConfigs: FontConfig[] = [];
  private themeEventListeners: ((event: ThemeEvent) => void)[] = [];

  private constructor() {
    this.initializeThemeManager();
  }

  public static getInstance(): ThemeManager {
    if (!ThemeManager.instance) {
      ThemeManager.instance = new ThemeManager();
    }
    return ThemeManager.instance;
  }

  /**
   * 初始化主题管理器
   */
  private async initializeThemeManager(): Promise<void> {
    try {
      // 加载预设主题
      await this.loadPresetThemes();
      
      // 加载字体配置
      await this.loadFontConfigs();
      
      // 加载当前主题配置
      await this.loadCurrentTheme();
      
      // 应用主题
      if (this.currentTheme) {
        await this.applyTheme(this.currentTheme);
      }
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ThemeManager initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize ThemeManager: ${error}`);
    }
  }

  /**
   * 获取当前主题配置
   */
  getCurrentTheme(): ThemeConfig | null {
    return this.currentTheme;
  }

  /**
   * 设置主题模式
   */
  async setThemeMode(mode: ThemeMode): Promise<void> {
    try {
      if (this.currentTheme) {
        const oldMode = this.currentTheme.mode;
        this.currentTheme.mode = mode;
        
        // 如果是自动模式，根据系统时间选择主题
        if (mode === ThemeMode.AUTO) {
          const isDark = this.isSystemDarkMode();
          const autoTheme = isDark ? this.getDarkTheme() : this.getLightTheme();
          if (autoTheme) {
            this.currentTheme.colorTheme = autoTheme;
          }
        }
        
        await this.applyTheme(this.currentTheme);
        await this.saveCurrentTheme();
        
        this.emitThemeEvent('theme_changed', {
          oldMode,
          newMode: mode,
          theme: this.currentTheme
        });
        
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Theme mode changed to: ${mode}`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set theme mode: ${error}`);
      throw error;
    }
  }

  /**
   * 设置主题类型
   */
  async setThemeType(type: ThemeType): Promise<void> {
    try {
      if (this.currentTheme) {
        const oldType = this.currentTheme.type;
        this.currentTheme.type = type;
        
        // 根据类型选择对应的颜色主题
        const colorTheme = this.getColorThemeByType(type);
        if (colorTheme) {
          this.currentTheme.colorTheme = colorTheme;
        }
        
        await this.applyTheme(this.currentTheme);
        await this.saveCurrentTheme();
        
        this.emitThemeEvent('theme_changed', {
          oldType,
          newType: type,
          theme: this.currentTheme
        });
        
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Theme type changed to: ${type}`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set theme type: ${error}`);
      throw error;
    }
  }

  /**
   * 设置自定义颜色主题
   */
  async setCustomColorTheme(colors: Partial<ColorTheme['colors']>): Promise<void> {
    try {
      if (this.currentTheme) {
        const customTheme: ColorTheme = {
          id: 'custom_' + Date.now(),
          name: '自定义主题',
          description: '用户自定义颜色主题',
          preview: colors.primary || this.currentTheme.colorTheme.colors.primary,
          colors: {
            ...this.currentTheme.colorTheme.colors,
            ...colors
          },
          isDark: this.isColorDark(colors.background || this.currentTheme.colorTheme.colors.background)
        };

        const oldTheme = this.currentTheme.colorTheme;
        this.currentTheme.colorTheme = customTheme;
        this.currentTheme.type = ThemeType.CUSTOM;
        
        await this.applyTheme(this.currentTheme);
        await this.saveCurrentTheme();
        
        this.emitThemeEvent('colors_changed', {
          oldTheme,
          newTheme: customTheme
        });
        
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Custom color theme applied');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set custom color theme: ${error}`);
      throw error;
    }
  }

  /**
   * 设置字体配置
   */
  async setFontConfig(fontId: string): Promise<void> {
    try {
      const fontConfig = this.fontConfigs.find(f => f.id === fontId);
      if (!fontConfig || !this.currentTheme) {
        throw new Error('字体配置不存在');
      }

      const oldFont = this.currentTheme.fontConfig;
      this.currentTheme.fontConfig = fontConfig;
      
      await this.applyTheme(this.currentTheme);
      await this.saveCurrentTheme();
      
      this.emitThemeEvent('font_changed', {
        oldFont,
        newFont: fontConfig
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Font changed to: ${fontConfig.name}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set font config: ${error}`);
      throw error;
    }
  }

  /**
   * 设置字体大小
   */
  async setFontSize(sizeType: FontSizeType): Promise<void> {
    try {
      if (!this.currentTheme) return;

      const sizeMultipliers = {
        [FontSizeType.SMALL]: 0.9,
        [FontSizeType.NORMAL]: 1.0,
        [FontSizeType.LARGE]: 1.1,
        [FontSizeType.EXTRA_LARGE]: 1.2
      };

      const oldFont = { ...this.currentTheme.fontConfig };
      this.currentTheme.fontConfig.sizeMultiplier = sizeMultipliers[sizeType];
      
      await this.applyTheme(this.currentTheme);
      await this.saveCurrentTheme();
      
      this.emitThemeEvent('font_changed', {
        oldFont,
        newFont: this.currentTheme.fontConfig,
        sizeType
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Font size changed to: ${sizeType}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set font size: ${error}`);
      throw error;
    }
  }

  /**
   * 设置动画配置
   */
  async setAnimationConfig(config: Partial<AnimationConfig>): Promise<void> {
    try {
      if (!this.currentTheme) return;

      const oldAnimation = { ...this.currentTheme.animationConfig };
      this.currentTheme.animationConfig = {
        ...this.currentTheme.animationConfig,
        ...config
      };
      
      await this.applyTheme(this.currentTheme);
      await this.saveCurrentTheme();
      
      this.emitThemeEvent('animation_changed', {
        oldAnimation,
        newAnimation: this.currentTheme.animationConfig
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Animation config updated');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set animation config: ${error}`);
      throw error;
    }
  }

  /**
   * 设置个性化选项
   */
  async setCustomizations(customizations: Partial<ThemeConfig['customizations']>): Promise<void> {
    try {
      if (!this.currentTheme) return;

      this.currentTheme.customizations = {
        ...this.currentTheme.customizations,
        ...customizations
      };
      
      await this.applyTheme(this.currentTheme);
      await this.saveCurrentTheme();
      
      this.emitThemeEvent('theme_changed', {
        type: 'customizations',
        customizations: this.currentTheme.customizations
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Theme customizations updated');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set customizations: ${error}`);
      throw error;
    }
  }

  /**
   * 获取可用的颜色主题
   */
  getAvailableColorThemes(): ColorTheme[] {
    return [...this.colorThemes];
  }

  /**
   * 获取可用的字体配置
   */
  getAvailableFontConfigs(): FontConfig[] {
    return [...this.fontConfigs];
  }

  /**
   * 创建自定义主题
   */
  async createCustomTheme(name: string, baseTheme: ThemeType, customizations: Partial<ThemeConfig>): Promise<string> {
    try {
      const baseColorTheme = this.getColorThemeByType(baseTheme);
      if (!baseColorTheme) {
        throw new Error('基础主题不存在');
      }

      const customTheme: ThemeConfig = {
        mode: ThemeMode.CUSTOM,
        type: ThemeType.CUSTOM,
        colorTheme: {
          ...baseColorTheme,
          id: `custom_${Date.now()}`,
          name,
          description: `基于${baseColorTheme.name}的自定义主题`
        },
        fontConfig: this.fontConfigs[0], // 默认字体
        animationConfig: {
          enabled: true,
          duration: 300,
          curve: 'ease',
          scale: 1.0
        },
        customizations: {
          enableGradients: true,
          enableShadows: true,
          enableBlur: false,
          borderRadius: 8,
          cardElevation: 2,
          iconStyle: 'filled'
        },
        ...customizations
      };

      // 保存自定义主题
      await this.saveCustomTheme(customTheme);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Custom theme created: ${name}`);
      
      return customTheme.colorTheme.id;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create custom theme: ${error}`);
      throw error;
    }
  }

  /**
   * 根据时间自动切换主题
   */
  async enableAutoThemeSwitch(enabled: boolean): Promise<void> {
    try {
      if (enabled) {
        // 启动定时检查
        this.startAutoThemeCheck();
      } else {
        // 停止定时检查
        this.stopAutoThemeCheck();
      }
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Auto theme switch ${enabled ? 'enabled' : 'disabled'}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to set auto theme switch: ${error}`);
    }
  }

  /**
   * 添加主题事件监听器
   */
  addThemeEventListener(listener: (event: ThemeEvent) => void): void {
    this.themeEventListeners.push(listener);
  }

  /**
   * 移除主题事件监听器
   */
  removeThemeEventListener(listener: (event: ThemeEvent) => void): void {
    const index = this.themeEventListeners.indexOf(listener);
    if (index > -1) {
      this.themeEventListeners.splice(index, 1);
    }
  }

  /**
   * 重置为默认主题
   */
  async resetToDefault(): Promise<void> {
    try {
      const defaultTheme = this.createDefaultTheme();
      this.currentTheme = defaultTheme;
      
      await this.applyTheme(this.currentTheme);
      await this.saveCurrentTheme();
      
      this.emitThemeEvent('theme_changed', {
        type: 'reset',
        theme: this.currentTheme
      });
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Theme reset to default');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to reset theme: ${error}`);
      throw error;
    }
  }

  // 私有方法

  /**
   * 加载预设主题
   */
  private async loadPresetThemes(): Promise<void> {
    this.colorThemes = [
      // 默认主题
      {
        id: 'default_light',
        name: '默认浅色',
        description: '清新简约的浅色主题',
        preview: '#2196F3',
        colors: {
          primary: '#2196F3',
          primaryVariant: '#1976D2',
          secondary: '#FF9800',
          secondaryVariant: '#F57C00',
          surface: '#FFFFFF',
          background: '#F5F5F5',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#FFFFFF',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      },
      {
        id: 'default_dark',
        name: '默认深色',
        description: '优雅的深色主题',
        preview: '#2196F3',
        colors: {
          primary: '#2196F3',
          primaryVariant: '#1976D2',
          secondary: '#FF9800',
          secondaryVariant: '#F57C00',
          surface: '#2C2C2C',
          background: '#1A1A1A',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#FFFFFF',
          onSurface: '#E0E0E0',
          onBackground: '#E0E0E0',
          onError: '#FFFFFF'
        },
        isDark: true
      },
      // 春天主题
      {
        id: 'spring_light',
        name: '春日绿意',
        description: '充满生机的春天主题',
        preview: '#4CAF50',
        colors: {
          primary: '#4CAF50',
          primaryVariant: '#388E3C',
          secondary: '#FFEB3B',
          secondaryVariant: '#F57F17',
          surface: '#FFFFFF',
          background: '#F1F8E9',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#333333',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      },
      // 夏天主题
      {
        id: 'summer_light',
        name: '夏日海洋',
        description: '清爽的夏日海洋主题',
        preview: '#00BCD4',
        colors: {
          primary: '#00BCD4',
          primaryVariant: '#0097A7',
          secondary: '#FF5722',
          secondaryVariant: '#D84315',
          surface: '#FFFFFF',
          background: '#E0F2F1',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#FFFFFF',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      },
      // 秋天主题
      {
        id: 'autumn_light',
        name: '秋日暖阳',
        description: '温暖的秋日主题',
        preview: '#FF9800',
        colors: {
          primary: '#FF9800',
          primaryVariant: '#F57C00',
          secondary: '#795548',
          secondaryVariant: '#5D4037',
          surface: '#FFFFFF',
          background: '#FFF8E1',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#FFFFFF',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      },
      // 冬天主题
      {
        id: 'winter_light',
        name: '冬日雪花',
        description: '纯净的冬日主题',
        preview: '#607D8B',
        colors: {
          primary: '#607D8B',
          primaryVariant: '#455A64',
          secondary: '#9C27B0',
          secondaryVariant: '#7B1FA2',
          surface: '#FFFFFF',
          background: '#ECEFF1',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#FFFFFF',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      },
      // 生日主题
      {
        id: 'birthday_light',
        name: '生日快乐',
        description: '欢快的生日庆祝主题',
        preview: '#E91E63',
        colors: {
          primary: '#E91E63',
          primaryVariant: '#C2185B',
          secondary: '#FFEB3B',
          secondaryVariant: '#F57F17',
          surface: '#FFFFFF',
          background: '#FCE4EC',
          error: '#F44336',
          onPrimary: '#FFFFFF',
          onSecondary: '#333333',
          onSurface: '#333333',
          onBackground: '#333333',
          onError: '#FFFFFF'
        },
        isDark: false
      }
    ];
  }

  /**
   * 加载字体配置
   */
  private async loadFontConfigs(): Promise<void> {
    this.fontConfigs = [
      {
        id: 'default',
        name: 'default',
        displayName: '默认字体',
        fontFamily: 'HarmonyHeiTi',
        sizeMultiplier: 1.0,
        letterSpacing: 0,
        lineHeight: 1.4
      },
      {
        id: 'rounded',
        name: 'rounded',
        displayName: '圆润字体',
        fontFamily: 'HarmonyHeiTi-Medium',
        sizeMultiplier: 1.0,
        letterSpacing: 0.5,
        lineHeight: 1.5
      },
      {
        id: 'elegant',
        name: 'elegant',
        displayName: '优雅字体',
        fontFamily: 'HarmonyHeiTi-Light',
        sizeMultiplier: 1.0,
        letterSpacing: 1,
        lineHeight: 1.6
      },
      {
        id: 'bold',
        name: 'bold',
        displayName: '粗体字体',
        fontFamily: 'HarmonyHeiTi-Bold',
        sizeMultiplier: 1.0,
        letterSpacing: 0,
        lineHeight: 1.3
      }
    ];
  }

  /**
   * 创建默认主题
   */
  private createDefaultTheme(): ThemeConfig {
    return {
      mode: ThemeMode.LIGHT,
      type: ThemeType.DEFAULT,
      colorTheme: this.colorThemes[0], // 默认浅色主题
      fontConfig: this.fontConfigs[0], // 默认字体
      animationConfig: {
        enabled: true,
        duration: 300,
        curve: 'ease',
        scale: 1.0
      },
      customizations: {
        enableGradients: true,
        enableShadows: true,
        enableBlur: false,
        borderRadius: 8,
        cardElevation: 2,
        iconStyle: 'filled'
      }
    };
  }

  /**
   * 加载当前主题配置
   */
  private async loadCurrentTheme(): Promise<void> {
    try {
      const themeConfigStr = await this.preferencesService.getString(StorageConstants.THEME_MODE);
      if (themeConfigStr) {
        this.currentTheme = JSON.parse(themeConfigStr);
      } else {
        this.currentTheme = this.createDefaultTheme();
      }
    } catch (error) {
      this.currentTheme = this.createDefaultTheme();
      hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load theme config, using default: ${error}`);
    }
  }

  /**
   * 保存当前主题配置
   */
  private async saveCurrentTheme(): Promise<void> {
    if (this.currentTheme) {
      await this.preferencesService.setString(StorageConstants.THEME_MODE, JSON.stringify(this.currentTheme));
    }
  }

  /**
   * 应用主题
   */
  private async applyTheme(theme: ThemeConfig): Promise<void> {
    // TODO: 实现实际的主题应用逻辑
    // 这里可以通过全局资源管理器或状态管理来应用主题
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Applying theme: ${theme.type}`);
  }

  /**
   * 根据主题类型获取颜色主题
   */
  private getColorThemeByType(type: ThemeType): ColorTheme | null {
    const typeMap = {
      [ThemeType.DEFAULT]: 'default_light',
      [ThemeType.SPRING]: 'spring_light',
      [ThemeType.SUMMER]: 'summer_light',
      [ThemeType.AUTUMN]: 'autumn_light',
      [ThemeType.WINTER]: 'winter_light',
      [ThemeType.BIRTHDAY]: 'birthday_light'
    };

    const themeId = typeMap[type];
    return this.colorThemes.find(t => t.id === themeId) || null;
  }

  /**
   * 获取浅色主题
   */
  private getLightTheme(): ColorTheme | null {
    return this.colorThemes.find(t => !t.isDark) || null;
  }

  /**
   * 获取深色主题
   */
  private getDarkTheme(): ColorTheme | null {
    return this.colorThemes.find(t => t.isDark) || null;
  }

  /**
   * 判断是否为系统深色模式
   */
  private isSystemDarkMode(): boolean {
    const hour = new Date().getHours();
    return hour < 7 || hour >= 19; // 简单的时间判断
  }

  /**
   * 判断颜色是否为深色
   */
  private isColorDark(color: string): boolean {
    // 简单的颜色深度判断
    const hex = color.replace('#', '');
    const r = parseInt(hex.substr(0, 2), 16);
    const g = parseInt(hex.substr(2, 2), 16);
    const b = parseInt(hex.substr(4, 2), 16);
    const brightness = (r * 299 + g * 587 + b * 114) / 1000;
    return brightness < 128;
  }

  /**
   * 发送主题事件
   */
  private emitThemeEvent(type: ThemeEvent['type'], data: any): void {
    const event: ThemeEvent = {
      type,
      data,
      timestamp: new Date().toISOString()
    };

    this.themeEventListeners.forEach(listener => {
      try {
        listener(event);
      } catch (error) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Theme event listener error: ${error}`);
      }
    });
  }

  /**
   * 保存自定义主题
   */
  private async saveCustomTheme(theme: ThemeConfig): Promise<void> {
    // TODO: 实现保存自定义主题到本地存储
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Saving custom theme: ${theme.colorTheme.name}`);
  }

  private autoThemeTimer: any = null;

  /**
   * 启动自动主题检查
   */
  private startAutoThemeCheck(): void {
    // 每小时检查一次
    this.autoThemeTimer = setInterval(async () => {
      if (this.currentTheme && this.currentTheme.mode === ThemeMode.AUTO) {
        const isDark = this.isSystemDarkMode();
        const targetTheme = isDark ? this.getDarkTheme() : this.getLightTheme();
        
        if (targetTheme && targetTheme.id !== this.currentTheme.colorTheme.id) {
          this.currentTheme.colorTheme = targetTheme;
          await this.applyTheme(this.currentTheme);
          await this.saveCurrentTheme();
          
          this.emitThemeEvent('theme_changed', {
            type: 'auto_switch',
            theme: this.currentTheme
          });
        }
      }
    }, 60 * 60 * 1000);
  }

  /**
   * 停止自动主题检查
   */
  private stopAutoThemeCheck(): void {
    if (this.autoThemeTimer) {
      clearInterval(this.autoThemeTimer);
      this.autoThemeTimer = null;
    }
  }
}