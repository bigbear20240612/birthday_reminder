/**
 * 设置页面
 * 应用的各种设置和配置选项
 */

import { AppHeader } from '../components/common/AppHeader';
import { PageLoadingView } from '../components/common/LoadingView';
import { appRouter, RoutePaths } from '../common/router/AppRouter';
import { SettingsService } from '../services/settings/SettingsService';
import { ContactService } from '../services/data/ContactService';
import { LLMService } from '../services/llm/LLMService';
import { DatabaseService } from '../services/database/DatabaseService';
import { AppSettings, ThemeSettings, NotificationSettings } from '../common/types/SettingsTypes';
import { ThemeMode } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants, AppInfo } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';

interface SettingsItem {
  title: string;
  description?: string;
  icon: Resource;
  value?: string;
  showArrow?: boolean;
  showSwitch?: boolean;
  switchValue?: boolean;
  onTap?: () => void;
  onSwitchChange?: (value: boolean) => void;
}

interface SettingsGroup {
  title: string;
  items: SettingsItem[];
}

@Entry
@Component
struct SettingsPage {
  @State settings: AppSettings | null = null;
  @State loading: boolean = true;
  @State contactsCount: number = 0;
  @State greetingsCount: number = 0;

  private settingsService = SettingsService.getInstance();
  private contactService = ContactService.getInstance();
  private llmService = LLMService.getInstance();
  private databaseService = DatabaseService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SettingsPage aboutToAppear');
    this.loadSettings();
  }

  /**
   * 加载设置数据
   */
  private async loadSettings(): Promise<void> {
    try {
      this.loading = true;
      
      // 加载应用设置
      this.settings = await this.settingsService.getSettings();
      
      // 加载统计数据
      const contactStats = await this.contactService.getContactStatistics();
      this.contactsCount = contactStats.total;
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load settings: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 更新主题模式
   */
  private async updateThemeMode(mode: ThemeMode): Promise<void> {
    try {
      await this.settingsService.updateThemeSettings({ mode });
      // 重新加载设置
      this.settings = await this.settingsService.getSettings();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update theme: ${error}`);
    }
  }

  /**
   * 更新通知设置
   */
  private async updateNotificationEnabled(enabled: boolean): Promise<void> {
    try {
      await this.settingsService.updateNotificationSettings({ enabled });
      this.settings = await this.settingsService.getSettings();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update notification: ${error}`);
    }
  }

  /**
   * 显示清空数据确认对话框
   */
  private showClearDataDialog(): void {
    AlertDialog.show({
      title: '清空所有数据',
      message: '此操作将删除所有联系人、纪念日和祝福历史记录，且无法恢复。确定要继续吗？',
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '取消',
        action: () => {
          // 取消操作
        }
      },
      secondaryButton: {
        value: '确认清空',
        fontColor: '#ff6b6b',
        action: () => {
          this.clearAllData();
        }
      }
    });
  }

  /**
   * 清空所有数据
   */
  private async clearAllData(): Promise<void> {
    try {
      // 显示加载提示
      promptAction.showToast({
        message: '正在清空数据...',
        duration: 2000
      });

      // 清空数据库中的所有数据
      await this.databaseService.clearAllData();

      // 重新加载联系人统计数据
      this.contactsCount = 0;

      // 显示成功提示
      promptAction.showToast({
        message: '数据清空成功',
        duration: 3000
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'All data cleared successfully');

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to clear data: ${error}`);
      promptAction.showToast({
        message: '数据清空失败，请重试',
        duration: 3000
      });
    }
  }

  /**
   * 获取设置分组
   */
  private getSettingsGroups(): SettingsGroup[] {
    if (!this.settings) return [];

    return [
      // 外观设置
      {
        title: '外观',
        items: [
          {
            title: '深色模式',
            description: this.getThemeModeDescription(this.settings.theme.mode),
            icon: $r('app.media.ic_theme'),
            showSwitch: true,
            switchValue: this.settings.theme.mode === ThemeMode.DARK,
            onSwitchChange: (value: boolean) => {
              this.updateThemeMode(value ? ThemeMode.DARK : ThemeMode.LIGHT);
            }
          },
          {
            title: '主题设置',
            description: '颜色、字体大小等',
            icon: $r('app.media.ic_palette'),
            showArrow: true,
            onTap: () => {
              appRouter.push(RoutePaths.THEME_SETTINGS);
            }
          }
        ]
      },
      
      // 通知设置
      {
        title: '通知与提醒',
        items: [
          {
            title: '生日提醒',
            description: '开启生日推送通知',
            icon: $r('app.media.ic_notification'),
            showSwitch: true,
            switchValue: this.settings.notification.enabled,
            onSwitchChange: (value: boolean) => {
              this.updateNotificationEnabled(value);
            }
          },
          {
            title: '通知设置',
            description: '声音、震动、免打扰等',
            icon: $r('app.media.ic_notification_settings'),
            showArrow: true,
            onTap: () => {
              appRouter.push(RoutePaths.SETTINGS);
            }
          }
        ]
      },
      
      // 数据管理
      {
        title: '数据管理',
        items: [
          {
            title: '联系人管理',
            description: `${this.contactsCount}位联系人`,
            icon: $r('app.media.ic_contacts'),
            showArrow: true,
            onTap: () => {
              appRouter.goContacts();
            }
          },
          {
            title: '清空所有数据',
            description: '删除所有联系人、纪念日和祝福记录',
            icon: $r('app.media.ic_error'),
            showArrow: true,
            onTap: () => {
              this.showClearDataDialog();
            }
          }
        ]
      },
      
      // AI功能
      {
        title: 'AI功能',
        items: [
          {
            title: 'AI祝福语',
            description: this.settings.ai.enabled ? '已开启' : '已关闭',
            icon: $r('app.media.ic_ai'),
            showSwitch: true,
            switchValue: this.settings.ai.enabled,
            onSwitchChange: async (value: boolean) => {
              await this.settingsService.updateAISettings({ enabled: value });
              this.settings = await this.settingsService.getSettings();
            }
          },
          {
            title: 'AI个性化',
            description: '根据关系定制祝福语',
            icon: $r('app.media.ic_personalize'),
            showSwitch: true,
            switchValue: this.settings.ai.personalization,
            onSwitchChange: async (value: boolean) => {
              await this.settingsService.updateAISettings({ personalization: value });
              this.settings = await this.settingsService.getSettings();
            }
          },
          {
            title: '大模型配置',
            description: this.getLLMConfigDescription(),
            icon: $r('app.media.ic_ai'),
            showArrow: true,
            onTap: () => {
              appRouter.push('pages/settings/LLMConfigPage');
            }
          }
        ]
      },
      
      // 隐私安全
      {
        title: '隐私与安全',
        items: [
          {
            title: '隐私设置',
            description: '数据收集、分析等',
            icon: $r('app.media.ic_privacy'),
            showArrow: true,
            onTap: () => {
              appRouter.push(RoutePaths.SETTINGS);
            }
          },
          {
            title: '应用锁',
            description: '生物识别或密码保护',
            icon: $r('app.media.ic_lock'),
            showSwitch: true,
            switchValue: this.settings.security.appLock,
            onSwitchChange: async (value: boolean) => {
              await this.settingsService.updateSecuritySettings({ appLock: value });
              this.settings = await this.settingsService.getSettings();
            }
          }
        ]
      },
      
      // 其他设置
      {
        title: '其他',
        items: [
          {
            title: '语言设置',
            description: '简体中文',
            icon: $r('app.media.ic_language'),
            showArrow: true,
            onTap: () => {
              // TODO: 语言设置
            }
          },
          {
            title: '无障碍',
            description: '辅助功能设置',
            icon: $r('app.media.ic_accessibility'),
            showArrow: true,
            onTap: () => {
              // TODO: 无障碍设置
            }
          },
          {
            title: '意见反馈',
            description: '帮助我们改进',
            icon: $r('app.media.ic_feedback'),
            showArrow: true,
            onTap: () => {
              // TODO: 意见反馈
            }
          },
          {
            title: '关于应用',
            description: `版本 ${AppInfo.APP_VERSION}`,
            icon: $r('app.media.ic_info'),
            showArrow: true,
            onTap: () => {
              appRouter.push(RoutePaths.SETTINGS);
            }
          }
        ]
      }
    ];
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      if (this.loading) {
        PageLoadingView({ message: '加载设置中...' })
      } else {
        this.buildContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建页面头部
   */
  @Builder
  buildHeader() {
    AppHeader({
      title: '设置',
      showBack: false,
      showAction: false
    })
  }

  /**
   * 构建页面内容
   */
  @Builder
  buildContent() {
    Scroll() {
      Column({ space: 16 }) {
        // 用户信息卡片
        this.buildUserInfoCard()
        
        // 设置分组
        ForEach(this.getSettingsGroups(), (group: SettingsGroup) => {
          this.buildSettingsGroup(group)
        })
        
        // 底部信息
        this.buildFooterInfo()
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  /**
   * 构建用户信息卡片
   */
  @Builder
  buildUserInfoCard() {
    Row({ space: 16 }) {
      // 头像
      Image($r('app.media.ic_user_avatar'))
        .width('60vp')
        .height('60vp')
        .borderRadius(30)
        .objectFit(ImageFit.Cover)
      
      // 用户信息
      Column({ space: 4 }) {
        Text('生日提醒用户')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Text(`管理了${this.contactsCount}位联系人的生日`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 统计按钮
      Button('统计')
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#007AFF')
        .fontColor('#ffffff')
        .width('60vp')
        .height('32vp')
        .onClick(() => {
          appRouter.goStatistics();
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建设置分组
   */
  @Builder
  buildSettingsGroup(group: SettingsGroup) {
    Column({ space: 1 }) {
      // 分组标题
      Text(group.title)
        .fontSize(14)
        .fontColor('#666666')
        .alignSelf(ItemAlign.Start)
        .margin({ left: 16, bottom: 8 })
      
      // 设置项
      Column() {
        ForEach(group.items, (item: SettingsItem, index: number) => {
          this.buildSettingsItem(item, index === group.items.length - 1)
        })
      }
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 2
      })
    }
    .width('100%')
  }

  /**
   * 构建设置项
   */
  @Builder
  buildSettingsItem(item: SettingsItem, isLast: boolean) {
    Row({ space: 16 }) {
      // 图标
      Image(item.icon)
        .width('24vp')
        .height('24vp')
        .fillColor('#666666')
      
      // 标题和描述
      Column({ space: 2 }) {
        Text(item.title)
          .fontSize(16)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        if (item.description) {
          Text(item.description)
            .fontSize(12)
            .fontColor('#999999')
            .alignSelf(ItemAlign.Start)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 右侧控件
      if (item.showSwitch) {
        Toggle({ type: ToggleType.Switch, isOn: item.switchValue || false })
          .width('44vp')
          .height('24vp')
          .selectedColor('#007AFF')
          .onChange((isOn: boolean) => {
            if (item.onSwitchChange) {
              item.onSwitchChange(isOn);
            }
          })
      } else if (item.value) {
        Text(item.value)
          .fontSize(14)
          .fontColor('#666666')
      }
      
      if (item.showArrow) {
        Image($r('app.media.ic_arrow_right'))
          .width('16vp')
          .height('16vp')
          .fillColor('#cccccc')
      }
    }
    .width('100%')
    .height('60vp')
    .padding({ left: 16, right: 16 })
    .onClick(() => {
      if (item.onTap) {
        item.onTap();
      }
    })
    
    // 分割线
    if (!isLast) {
      Divider()
        .strokeWidth(1)
        .color('#f0f0f0')
        .margin({ left: 56, right: 16 })
    }
  }

  /**
   * 构建底部信息
   */
  @Builder
  buildFooterInfo() {
    Column({ space: 8 }) {
      Text(`生日提醒 v${AppInfo.APP_VERSION}`)
        .fontSize(12)
        .fontColor('#999999')
      
      Text('让每个生日都被记住')
        .fontSize(12)
        .fontColor('#cccccc')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Center)
    .padding(20)
  }

  /**
   * 获取主题模式描述
   */
  private getThemeModeDescription(mode: ThemeMode): string {
    switch (mode) {
      case ThemeMode.LIGHT:
        return '浅色主题';
      case ThemeMode.DARK:
        return '深色主题';
      case ThemeMode.SYSTEM:
        return '跟随系统';
      default:
        return '跟随系统';
    }
  }

  /**
   * 获取大模型配置描述
   */
  private getLLMConfigDescription(): string {
    const llmStatus = this.llmService.getStatus();
    if (llmStatus.configured && llmStatus.provider) {
      const providerInfo = this.llmService.getProviderInfo(llmStatus.provider);
      return providerInfo ? `已配置: ${providerInfo.name}` : '已配置';
    }
    return '未配置';
  }
}