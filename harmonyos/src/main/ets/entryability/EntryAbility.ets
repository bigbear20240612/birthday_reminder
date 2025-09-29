/**
 * 应用主入口Ability
 * 负责应用的生命周期管理和初始化
 */

import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { DatabaseService } from '../services/storage/DatabaseService';
import { PreferencesService } from '../services/storage/PreferencesService';
import { SettingsService } from '../services/settings/SettingsService';
import { LogConstants } from '../common/constants/AppConstants';

export default class EntryAbility extends UIAbility {
  private windowStage?: window.WindowStage;

  /**
   * Ability创建时的回调
   * @param want 启动参数
   * @param launchParam 启动参数
   */
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onCreate');
    
    // 初始化应用服务
    this.initializeServices();
  }

  /**
   * Ability销毁时的回调
   */
  onDestroy(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onDestroy');
    
    // 清理资源
    this.cleanupServices();
  }

  /**
   * 窗口Stage创建时的回调
   * @param windowStage 窗口Stage
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onWindowStageCreate');

    this.windowStage = windowStage;
    
    // 设置窗口属性
    this.setupWindow(windowStage);

    // 加载主页面
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          'Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
        return;
      }
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Succeeded in loading the content.');
    });
  }

  /**
   * 窗口Stage销毁时的回调
   */
  onWindowStageDestroy(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onWindowStageDestroy');
    this.windowStage = undefined;
  }

  /**
   * Ability前台显示时的回调
   */
  onForeground(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onForeground');
    
    // 应用回到前台时的处理
    this.handleForeground();
  }

  /**
   * Ability后台隐藏时的回调
   */
  onBackground(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onBackground');
    
    // 应用进入后台时的处理
    this.handleBackground();
  }

  /**
   * 处理新Intent
   * @param want 新的Want信息
   * @param launchParam 启动参数
   */
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '%{public}s', 'Ability onNewWant');
    
    // 处理新的启动意图
    this.handleNewIntent(want);
  }

  /**
   * 内存级别警告回调
   * @param level 内存警告级别
   */
  onMemoryLevel(level: AbilityConstant.MemoryLevel): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      'Ability onMemoryLevel: %{public}d', level);
    
    // 根据内存级别进行相应处理
    this.handleMemoryWarning(level);
  }

  /**
   * 初始化应用服务
   */
  private async initializeServices(): Promise<void> {
    try {
      // 初始化数据库服务
      await DatabaseService.getInstance().initialize(this.context);
      
      // 初始化首选项服务
      await PreferencesService.getInstance().initialize(this.context);
      
      // 初始化设置服务
      await SettingsService.getInstance().initialize();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'All services initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        'Failed to initialize services: %{public}s', businessError.message);
    }
  }

  /**
   * 清理服务资源
   */
  private async cleanupServices(): Promise<void> {
    try {
      // 关闭数据库连接
      await DatabaseService.getInstance().close();
      
      // 销毁首选项服务
      PreferencesService.getInstance().destroy();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Services cleaned up successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        'Failed to cleanup services: %{public}s', error.toString());
    }
  }

  /**
   * 设置窗口属性
   * @param windowStage 窗口Stage
   */
  private async setupWindow(windowStage: window.WindowStage): Promise<void> {
    try {
      const windowClass = await windowStage.getMainWindow();
      
      // 设置窗口全屏
      await windowClass.setWindowSystemBarEnable(['status', 'navigation']);
      
      // 设置状态栏样式
      await windowClass.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: '#FF000000',
        navigationBarContentColor: '#FF000000'
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Window setup completed');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        'Failed to setup window: %{public}s', businessError.message);
    }
  }

  /**
   * 处理应用回到前台
   */
  private handleForeground(): void {
    // TODO: 刷新生日提醒数据
    // TODO: 检查通知权限
    // TODO: 更新UI状态
  }

  /**
   * 处理应用进入后台
   */
  private handleBackground(): void {
    // TODO: 保存应用状态
    // TODO: 清理临时数据
    // TODO: 设置后台任务
  }

  /**
   * 处理新的启动意图
   * @param want Want信息
   */
  private handleNewIntent(want: Want): void {
    // 解析启动参数
    if (want.parameters) {
      const action = want.parameters['action'] as string;
      const data = want.parameters['data'] as string;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        'Handle new intent - action: %{public}s, data: %{public}s', action || 'none', data || 'none');
      
      // 根据不同的action处理不同的业务逻辑
      switch (action) {
        case 'birthday_reminder':
          // 处理生日提醒通知点击
          this.handleBirthdayReminderIntent(data);
          break;
        case 'add_contact':
          // 处理添加联系人意图
          this.handleAddContactIntent(data);
          break;
        default:
          // 默认处理
          break;
      }
    }
  }

  /**
   * 处理内存警告
   * @param level 内存警告级别
   */
  private handleMemoryWarning(level: AbilityConstant.MemoryLevel): void {
    switch (level) {
      case AbilityConstant.MemoryLevel.MEMORY_LEVEL_MODERATE:
        // 中等内存压力：清理缓存
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Moderate memory pressure');
        // TODO: 清理图片缓存等
        break;
      
      case AbilityConstant.MemoryLevel.MEMORY_LEVEL_LOW:
        // 低内存：释放非必要资源
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Low memory pressure');
        // TODO: 释放非必要的内存资源
        break;
      
      case AbilityConstant.MemoryLevel.MEMORY_LEVEL_CRITICAL:
        // 严重内存不足：紧急处理
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Critical memory pressure');
        // TODO: 紧急释放所有可释放的内存
        break;
    }
  }

  /**
   * 处理生日提醒意图
   * @param data 提醒数据
   */
  private handleBirthdayReminderIntent(data?: string): void {
    // TODO: 跳转到对应联系人详情或生日列表
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      'Handle birthday reminder intent: %{public}s', data || 'none');
  }

  /**
   * 处理添加联系人意图
   * @param data 联系人数据
   */
  private handleAddContactIntent(data?: string): void {
    // TODO: 跳转到添加联系人页面
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      'Handle add contact intent: %{public}s', data || 'none');
  }
}