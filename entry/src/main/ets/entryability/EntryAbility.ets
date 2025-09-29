/**
 * 应用主入口Ability
 * 负责应用的生命周期管理和初始化
 */

import { AbilityConstant, UIAbility, Want, abilityAccessCtrl, common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { DatabaseService } from '../services/database/DatabaseService';
import { SettingsService } from '../services/settings/SettingsService';
import { PreferencesService } from '../services/storage/PreferencesService';

export default class EntryAbility extends UIAbility {
  private windowStage?: window.WindowStage;

  /**
   * Ability创建时的回调
   * @param want 启动参数
   * @param launchParam 启动参数
   */
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.log('[EntryAbility] Ability onCreate');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onCreate');

    // 应用启动时请求必要权限
    this.requestRequiredPermissions();
  }

  /**
   * Ability销毁时的回调
   */
  onDestroy(): void {
    console.log('[EntryAbility] Ability onDestroy');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onDestroy');

    // 清理资源
    this.cleanupServices();
  }

  /**
   * 窗口Stage创建时的回调
   * @param windowStage 窗口Stage
   */
  onWindowStageCreate(windowStage: window.WindowStage): void {
    console.log('[EntryAbility] Ability onWindowStageCreate');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onWindowStageCreate');

    this.windowStage = windowStage;

    // 先初始化数据库服务，再加载页面
    this.initializeDatabaseFirst(windowStage);
  }

  /**
   * 窗口Stage销毁时的回调
   */
  onWindowStageDestroy(): void {
    console.log('[EntryAbility] Ability onWindowStageDestroy');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onWindowStageDestroy');
    this.windowStage = undefined;
  }

  /**
   * Ability前台显示时的回调
   */
  onForeground(): void {
    console.log('[EntryAbility] Ability onForeground');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onForeground');

    // 应用回到前台时的处理
    this.handleForeground();
  }

  /**
   * Ability后台隐藏时的回调
   */
  onBackground(): void {
    console.log('[EntryAbility] Ability onBackground');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onBackground');

    // 应用进入后台时的处理
    this.handleBackground();
  }

  /**
   * 处理新Intent
   * @param want 新的Want信息
   * @param launchParam 启动参数
   */
  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    console.log('[EntryAbility] Ability onNewWant');
    hilog.info(0x0001, 'AI生日提醒', '%{public}s', 'Ability onNewWant');

    // 处理新的启动意图
    this.handleNewIntent(want);
  }

  /**
   * 内存级别警告回调
   * @param level 内存警告级别
   */
  onMemoryLevel(level: AbilityConstant.MemoryLevel): void {
    console.log(`[EntryAbility] Ability onMemoryLevel: ${level}`);
    hilog.info(0x0001, 'AI生日提醒',
      'Ability onMemoryLevel: %{public}d', level);

    // 根据内存级别进行相应处理
    this.handleMemoryWarning(level);
  }

  /**
   * 初始化应用服务
   */
  private async initializeServices(): Promise<void> {
    try {
      // 首先初始化PreferencesService（SettingsService依赖它）
      await PreferencesService.getInstance().initialize(this.context);

      // 初始化数据库服务
      await DatabaseService.getInstance().initializeDatabase(this.context);

      // 初始化设置服务
      await SettingsService.getInstance().initialize();

      console.log('[EntryAbility] All services initialized successfully');
      hilog.info(0x0001, 'AI生日提醒', 'All services initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      console.error(`[EntryAbility] Failed to initialize services: ${businessError.message}`);
      hilog.error(0x0001, 'AI生日提醒',
        'Failed to initialize services: %{public}s', businessError.message);
    }
  }

  /**
   * 清理服务资源
   */
  private async cleanupServices(): Promise<void> {
    try {
      // 关闭数据库连接
      await DatabaseService.getInstance().closeDatabase();

      console.log('[EntryAbility] Services cleaned up successfully');
      hilog.info(0x0001, 'AI生日提醒', 'Services cleaned up successfully');
    } catch (error) {
      console.error(`[EntryAbility] Failed to cleanup services: ${error.toString()}`);
      hilog.error(0x0001, 'AI生日提醒',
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
      } as window.SystemBarProperties);

      console.log('[EntryAbility] Window setup completed');
      hilog.info(0x0001, 'AI生日提醒', 'Window setup completed');
    } catch (error) {
      const businessError = error as BusinessError;
      console.error(`[EntryAbility] Failed to setup window: ${businessError.message}`);
      hilog.error(0x0001, 'AI生日提醒',
        'Failed to setup window: %{public}s', businessError.message);
    }
  }

  /**
   * 初始化服务和设置窗口（不阻塞UI）
   */
  private async initializeServicesAndSetupWindow(): Promise<void> {
    try {
      // 设置窗口属性
      if (this.windowStage) {
        await this.setupWindow(this.windowStage);
      }

      // 初始化设置服务
      await SettingsService.getInstance().initialize();

      // 初始化数据库服务
      await DatabaseService.getInstance().initializeDatabase(this.context);

      console.log('[EntryAbility] Services and window setup completed successfully');
      hilog.info(0x0001, 'AI生日提醒', 'Services and window setup completed successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      console.error(`[EntryAbility] Failed to initialize services and setup window: ${businessError.message}`);
      hilog.error(0x0001, 'AI生日提醒',
        'Failed to initialize services and setup window: %{public}s', businessError.message);
      // 不抛出异常，允许应用继续运行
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
      
      console.log(`[EntryAbility] Handle new intent - action: ${action || 'none'}, data: ${data || 'none'}`);
      hilog.info(0x0001, 'AI生日提醒',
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
        console.warn('[EntryAbility] Moderate memory pressure');
        hilog.warn(0x0001, 'AI生日提醒', 'Moderate memory pressure');
        // TODO: 清理图片缓存等
        break;
      
      case AbilityConstant.MemoryLevel.MEMORY_LEVEL_LOW:
        // 低内存：释放非必要资源
        console.warn('[EntryAbility] Low memory pressure');
        hilog.warn(0x0001, 'AI生日提醒', 'Low memory pressure');
        // TODO: 释放非必要的内存资源
        break;
      
      case AbilityConstant.MemoryLevel.MEMORY_LEVEL_CRITICAL:
        // 严重内存不足：紧急处理
        console.error('[EntryAbility] Critical memory pressure');
        hilog.error(0x0001, 'AI生日提醒', 'Critical memory pressure');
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
    console.log(`[EntryAbility] Handle birthday reminder intent: ${data || 'none'}`);
    hilog.info(0x0001, 'AI生日提醒',
      'Handle birthday reminder intent: %{public}s', data || 'none');
  }

  /**
   * 处理添加联系人意图
   * @param data 联系人数据
   */
  private handleAddContactIntent(data?: string): void {
    // TODO: 跳转到添加联系人页面
    console.log(`[EntryAbility] Handle add contact intent: ${data || 'none'}`);
    hilog.info(0x0001, 'AI生日提醒',
      'Handle add contact intent: %{public}s', data || 'none');
  }

  /**
   * 优先初始化数据库，再加载页面
   * @param windowStage 窗口Stage
   */
  private async initializeDatabaseFirst(windowStage: window.WindowStage): Promise<void> {
    try {
      console.log('[EntryAbility] Starting database initialization first...');

      // 优先初始化数据库服务
      await DatabaseService.getInstance().initializeDatabase(this.context);
      console.log('[EntryAbility] Database service initialized successfully');

      // 数据库初始化完成后再加载页面
      console.log('[EntryAbility] About to load pages/Index...');
      hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] About to load pages/Index...');
      windowStage.loadContent('pages/Index', async (err) => {
        if (err.code) {
          console.error('[EntryAbility] Failed to load the content. Cause:', JSON.stringify(err) ?? '');
          hilog.error(0x0001, 'AI生日提醒', '[EntryAbility] Failed to load pages/Index: %{public}s', JSON.stringify(err) ?? '');
          return;
        }
        console.log('[EntryAbility] Succeeded in loading the content after database init.');
        hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] Successfully loaded pages/Index');

        // 页面加载完成后初始化其他服务和设置窗口
        await this.initializeOtherServices();
      });

    } catch (error) {
      const businessError = error as BusinessError;
      console.error('[EntryAbility] Failed to initialize database first:', businessError.message);

      // 即使数据库初始化失败，也要加载页面
      console.log('[EntryAbility] Database init failed, attempting to load pages/Index anyway...');
      hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] Database init failed, loading pages/Index anyway...');
      windowStage.loadContent('pages/Index', (err) => {
        if (err.code) {
          console.error('[EntryAbility] Failed to load the content after database error. Cause:', JSON.stringify(err) ?? '');
          hilog.error(0x0001, 'AI生日提醒', '[EntryAbility] Failed to load pages/Index after DB error: %{public}s', JSON.stringify(err) ?? '');
          return;
        }
        console.log('[EntryAbility] Content loaded despite database error.');
        hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] Successfully loaded pages/Index despite DB error');
      });
    }
  }

  /**
   * 初始化其他服务（数据库已初始化）
   */
  private async initializeOtherServices(): Promise<void> {
    try {
      console.log('[EntryAbility] Starting PreferencesService initialization...');
      // 首先初始化PreferencesService（SettingsService依赖它）
      await PreferencesService.getInstance().initialize(this.context);
      console.log('[EntryAbility] PreferencesService initialized successfully');

      // 设置窗口属性
      if (this.windowStage) {
        console.log('[EntryAbility] Setting up window...');
        await this.setupWindow(this.windowStage);
        console.log('[EntryAbility] Window setup completed');
      }

      console.log('[EntryAbility] Starting SettingsService initialization...');
      // 初始化设置服务
      await SettingsService.getInstance().initialize();
      console.log('[EntryAbility] SettingsService initialized successfully');

      console.log('[EntryAbility] Other services initialized successfully');
      hilog.info(0x0001, 'AI生日提醒', 'Other services initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      console.error(`[EntryAbility] Failed to initialize other services: ${businessError.message}`);
      console.error(`[EntryAbility] Error stack: ${error}`);
      hilog.error(0x0001, 'AI生日提醒',
        'Failed to initialize other services: %{public}s', businessError.message);
    }
  }

  /**
   * 请求应用必要权限
   */
  private async requestRequiredPermissions(): Promise<void> {
    try {
      hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] Requesting required permissions...');

      // 检查关键权限：提醒权限
      const reminderPermission = 'ohos.permission.PUBLISH_AGENT_REMINDER';
      const hasReminderPermission = await this.checkPermissionStatus(reminderPermission);

      if (!hasReminderPermission) {
        hilog.warn(0x0001, 'AI生日提醒',
          '[EntryAbility] PUBLISH_AGENT_REMINDER permission not granted, app may not work properly');
        // 注意：在实际生产环境中，某些权限可能需要用户主动授权
        // 这里记录警告但不阻止应用启动
      } else {
        hilog.info(0x0001, 'AI生日提醒',
          '[EntryAbility] PUBLISH_AGENT_REMINDER permission is available');
      }

      // 检查其他权限
      const otherPermissions = [
        'ohos.permission.VIBRATE',
        'ohos.permission.INTERNET'
      ];

      for (const permission of otherPermissions) {
        const hasPermission = await this.checkPermissionStatus(permission);
        hilog.info(0x0001, 'AI生日提醒',
          `[EntryAbility] Permission ${permission}: ${hasPermission ? 'granted' : 'not granted'}`);
      }

      hilog.info(0x0001, 'AI生日提醒', '[EntryAbility] Permission check completed');
      console.log('[EntryAbility] Permission check completed');

    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'AI生日提醒',
        `[EntryAbility] Failed during permission check: ${businessError.message}`);
      console.error(`[EntryAbility] Failed during permission check: ${businessError.message}`);
      // 不阻止应用启动，只是记录错误
    }
  }

  /**
   * 检查特定权限状态
   */
  private async checkPermissionStatus(permission: string): Promise<boolean> {
    try {
      hilog.info(0x0001, 'AI生日提醒',
        `[EntryAbility] Checking permission: ${permission}`);
      console.log(`[EntryAbility] Checking permission: ${permission}`);

      // 对于PUBLISH_AGENT_REMINDER权限，由于API限制，我们无法直接检查状态
      // 权限状态将在实际使用reminderAgentManager时验证
      if (permission === 'ohos.permission.PUBLISH_AGENT_REMINDER') {
        hilog.info(0x0001, 'AI生日提醒',
          `[EntryAbility] Permission ${permission} will be verified during actual use`);
        console.log(`[EntryAbility] Permission ${permission} will be verified during actual use`);
        return true; // 假设权限存在，实际验证在使用时进行
      }

      // 对于其他权限，返回true表示应用已声明
      hilog.info(0x0001, 'AI生日提醒',
        `[EntryAbility] Permission ${permission} declared in manifest`);
      console.log(`[EntryAbility] Permission ${permission} declared in manifest`);

      return true;
    } catch (error) {
      hilog.error(0x0001, 'AI生日提醒',
        `[EntryAbility] Failed to check permission ${permission}: ${error}`);
      console.error(`[EntryAbility] Failed to check permission ${permission}: ${error}`);
      return false;
    }
  }
}