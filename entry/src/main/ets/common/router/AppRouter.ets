/**
 * 应用路由管理器
 * 统一管理页面路由和导航逻辑
 */

import { router } from '@kit.ArkUI';
import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

// 路由参数接口
interface RouteParams {
  contactId?: string;
  greetingId?: string;
  searchType?: string;
  date?: string;
  todoId?: string;
  id?: string;
}

export interface RouteOptions {
  params?: RouteParams;
  animated?: boolean;
  mode?: router.RouterMode;
}

/**
 * 路由路径常量
 */
export class RoutePaths {
  // 主要页面
  static readonly INDEX = 'pages/Index';
  static readonly CONTACTS = 'pages/ContactsPage';
  static readonly CALENDAR = 'pages/CalendarPage';
  static readonly GREETINGS = 'pages/GreetingsPage';
  static readonly SETTINGS = 'pages/SettingsPage';
  
  // 联系人相关页面
  static readonly CONTACT_DETAIL = 'pages/contacts/ContactDetailPage';
  static readonly CONTACT_EDIT = 'pages/contacts/ContactEditPage';
  static readonly CONTACT_ADD = 'pages/contacts/ContactEditPage';
  static readonly CONTACT_IMPORT = 'pages/contacts/ContactImportPage';
  
  // 祝福语相关页面
  static readonly GREETING_SEND = 'pages/greetings/GreetingSendPage';
  
  // 日历相关页面
  static readonly BIRTHDAY_LIST = 'pages/calendar/BirthdayListPage';
  
  // 代办事项相关页面
  static readonly TODO_EDIT = 'pages/todo/TodoEditPage';
  
  // 设置相关页面
  static readonly THEME_SETTINGS = 'pages/settings/ThemeCustomizationPage';
  static readonly LANGUAGE_SETTINGS = 'pages/settings/LanguageSettingsPage';
  static readonly ACCESSIBILITY_SETTINGS = 'pages/accessibility/AccessibilitySettingsPage';
  
  // 其他页面
  static readonly SEARCH = 'pages/SearchPage';
  static readonly STATISTICS = 'pages/StatisticsPage';
}

/**
 * 应用路由管理器
 */
export class AppRouter {
  private static instance: AppRouter;
  private navigationStack: string[] = [];
  
  private constructor() {}
  
  /**
   * 获取单例实例
   */
  static getInstance(): AppRouter {
    if (!AppRouter.instance) {
      AppRouter.instance = new AppRouter();
    }
    return AppRouter.instance;
  }
  
  /**
   * 页面跳转
   * @param path 目标页面路径
   * @param options 跳转选项
   */
  async push(path: string, options?: RouteOptions): Promise<void> {
    try {
      const routerOptions: router.RouterOptions = {
        url: path,
        params: options?.params
      };
      
      await router.pushUrl(routerOptions, options?.mode || router.RouterMode.Standard);
      
      // 记录导航栈
      this.navigationStack.push(path);
      
      hilog.info(0x0001, 'BirthdayReminder',
        `Navigated to: ${path}, stack depth: ${this.navigationStack.length}`);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to navigate to ${path}: ${businessError.message}`);
      throw new Error(`Failed to navigate to ${path}: ${businessError.message}`);
    }
  }
  
  /**
   * 页面替换
   * @param path 目标页面路径
   * @param options 替换选项
   */
  async replace(path: string, options?: RouteOptions): Promise<void> {
    try {
      const routerOptions: router.RouterOptions = {
        url: path,
        params: options?.params
      };
      
      await router.replaceUrl(routerOptions, options?.mode || router.RouterMode.Standard);
      
      // 更新导航栈
      if (this.navigationStack.length > 0) {
        this.navigationStack[this.navigationStack.length - 1] = path;
      } else {
        this.navigationStack.push(path);
      }
      
      hilog.info(0x0001, 'BirthdayReminder', `Replaced with: ${path}`);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to replace with ${path}: ${businessError.message}`);
      throw new Error(`Failed to replace with ${path}: ${businessError.message}`);
    }
  }
  
  /**
   * 页面回退
   * @param options 回退选项
   */
  async back(options?: router.RouterOptions): Promise<void> {
    try {
      await router.back(options);
      
      // 更新导航栈
      if (this.navigationStack.length > 0) {
        const removedPath = this.navigationStack.pop();
        hilog.info(0x0001, 'BirthdayReminder',
          `Navigated back from: ${removedPath}, stack depth: ${this.navigationStack.length}`);
      }
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to navigate back: ${businessError.message}`);
      throw new Error(`Failed to navigate back: ${businessError.message}`);
    }
  }
  
  /**
   * 清空栈并跳转到指定页面
   * @param path 目标页面路径
   * @param options 跳转选项
   */
  async clearAndPush(path: string, options?: RouteOptions): Promise<void> {
    try {
      await router.clear();
      await this.push(path, options);
      
      // 重置导航栈
      this.navigationStack = [path];
      
      hilog.info(0x0001, 'BirthdayReminder', `Cleared stack and navigated to: ${path}`);
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to clear and navigate to ${path}: ${businessError.message}`);
      throw new Error(`Failed to clear and navigate to ${path}: ${businessError.message}`);
    }
  }
  
  /**
   * 获取当前页面路径
   */
  getCurrentPath(): string {
    try {
      const state = router.getState();
      return state.path || '';
    } catch (error) {
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to get current path: ${error}`);
      return '';
    }
  }
  
  /**
   * 获取当前页面参数
   */
  getCurrentParams(): RouteParams {
    try {
      const state = router.getState();
      return state.params as RouteParams || {};
    } catch (error) {
      hilog.error(0x0001, 'BirthdayReminder',
        `Failed to get current params: ${error}`);
      return {};
    }
  }
  
  /**
   * 检查是否可以回退
   */
  canGoBack(): boolean {
    return this.navigationStack.length > 1;
  }
  
  /**
   * 获取导航栈深度
   */
  getStackDepth(): number {
    return this.navigationStack.length;
  }
  
  /**
   * 获取导航栈
   */
  getNavigationStack(): string[] {
    return [...this.navigationStack];
  }
  
  // 便捷导航方法
  
  /**
   * 跳转到首页
   */
  async goHome(): Promise<void> {
    await this.clearAndPush(RoutePaths.INDEX);
  }
  
  /**
   * 跳转到联系人页面
   */
  async goContacts(): Promise<void> {
    await this.push(RoutePaths.CONTACTS);
  }
  
  /**
   * 跳转到日历页面
   */
  async goCalendar(): Promise<void> {
    await this.push(RoutePaths.CALENDAR);
  }
  
  /**
   * 跳转到祝福语页面
   */
  async goGreetings(): Promise<void> {
    await this.push(RoutePaths.GREETINGS);
  }
  
  /**
   * 跳转到设置页面
   */
  async goSettings(): Promise<void> {
    await this.push(RoutePaths.SETTINGS);
  }
  
  /**
   * 跳转到联系人详情页面
   * @param contactId 联系人ID
   */
  async goContactDetail(contactId: string): Promise<void> {
    const params: RouteParams = { contactId: contactId };
    const options: RouteOptions = { params: params };
    await this.push(RoutePaths.CONTACT_DETAIL, options);
  }
  
  /**
   * 跳转到联系人编辑页面
   * @param contactId 联系人ID
   */
  async goContactEdit(contactId?: string): Promise<void> {
    const path = contactId ? RoutePaths.CONTACT_EDIT : RoutePaths.CONTACT_ADD;
    const params: RouteParams = contactId ? { contactId: contactId } : {};
    
    const options: RouteOptions = { params: params };
    await this.push(path, options);
  }
  
  /**
   * 跳转到祝福语发送页面
   * @param contactId 联系人ID
   * @param greetingId 祝福语ID（可选）
   */
  async goGreetingSend(contactId: string, greetingId?: string): Promise<void> {
    const params: RouteParams = { contactId: contactId, greetingId: greetingId };
    const options: RouteOptions = { params: params };
    await this.push(RoutePaths.GREETING_SEND, options);
  }
  
  /**
   * 跳转到代办事项编辑页面
   * @param date 日期
   * @param todoId 代办事项ID
   */
  async goTodoEdit(date?: string, todoId?: string): Promise<void> {
    const params: RouteParams = {};
    if (date) params.date = date;
    if (todoId) params.todoId = todoId;
    
    const options: RouteOptions = { params: params };
    await this.push(RoutePaths.TODO_EDIT, options);
  }
  
  /**
   * 跳转到搜索页面
   * @param searchType 搜索类型
   */
  async goSearch(searchType?: string): Promise<void> {
    const params: RouteParams = { searchType: searchType };
    const options: RouteOptions = { params: params };
    await this.push(RoutePaths.SEARCH, options);
  }
  
  /**
   * 跳转到统计页面
   */
  async goStatistics(): Promise<void> {
    await this.push(RoutePaths.STATISTICS);
  }
}

/**
 * 全局路由实例
 */
export const appRouter = AppRouter.getInstance();