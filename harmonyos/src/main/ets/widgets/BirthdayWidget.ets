/**
 * 生日提醒桌面小组件
 * 显示即将到来的生日信息
 */

import { FormExtensionAbility } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { formInfo } from '@kit.FormKit';
import { formBindingData } from '@kit.FormKit';
import { Configuration } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

export default class BirthdayWidget extends FormExtensionAbility {
  
  /**
   * 创建卡片实例
   */
  onAddForm(want: Want): formBindingData.FormBindingData {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'BirthdayWidget onAddForm called');
      
      // 获取卡片配置信息
      const formId = want.parameters?.[formInfo.FormParam.IDENTITY_KEY] as string;
      const formName = want.parameters?.[formInfo.FormParam.NAME_KEY] as string;
      const tempFlag = want.parameters?.[formInfo.FormParam.TEMPORARY_KEY] as boolean;
      
      // 获取卡片数据
      const widgetData = this.getWidgetData(formName);
      
      // 返回卡片数据绑定对象
      return formBindingData.createFormBindingData(widgetData);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to add form: ${error}`);
      return formBindingData.createFormBindingData({});
    }
  }

  /**
   * 删除卡片实例
   */
  onRemoveForm(formId: string): void {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `BirthdayWidget onRemoveForm: ${formId}`);
      
      // 清理卡片相关资源
      this.clearWidgetResources(formId);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to remove form: ${error}`);
    }
  }

  /**
   * 更新卡片
   */
  onUpdateForm(formId: string): void {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `BirthdayWidget onUpdateForm: ${formId}`);
      
      // 获取更新的数据
      const widgetData = this.getUpdatedWidgetData(formId);
      
      // 更新卡片数据
      const formData = formBindingData.createFormBindingData(widgetData);
      this.context.updateForm(formId, formData);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update form: ${error}`);
    }
  }

  /**
   * 卡片可见性变化
   */
  onVisibilityChange(newStatus: { [key: string]: number }): void {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'BirthdayWidget onVisibilityChange');
      
      for (const formId in newStatus) {
        const isVisible = newStatus[formId] === formInfo.VisibilityType.FORM_VISIBLE;
        this.handleVisibilityChange(formId, isVisible);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to handle visibility change: ${error}`);
    }
  }

  /**
   * 卡片事件处理
   */
  onFormEvent(formId: string, message: string): void {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `BirthdayWidget onFormEvent: ${formId}, ${message}`);
      
      const eventData = JSON.parse(message);
      
      switch (eventData.action) {
        case 'refresh':
          this.refreshWidget(formId);
          break;
        case 'viewContact':
          this.openContactDetail(eventData.contactId);
          break;
        case 'openApp':
          this.openMainApp();
          break;
        default:
          break;
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to handle form event: ${error}`);
    }
  }

  /**
   * 配置变更
   */
  onConfigurationUpdate(newConfig: Configuration): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'BirthdayWidget onConfigurationUpdate');
    
    // 处理主题、语言等配置变更
    this.handleConfigurationChange(newConfig);
  }

  // 私有方法

  /**
   * 获取小组件数据
   */
  private getWidgetData(formName: string): any {
    try {
      // 根据不同的卡片类型返回不同的数据
      switch (formName) {
        case 'BirthdayWidget2x2':
          return this.getSmallWidgetData();
        case 'BirthdayWidget2x4':
          return this.getMediumWidgetData();
        case 'BirthdayWidget4x4':
          return this.getLargeWidgetData();
        default:
          return this.getDefaultWidgetData();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get widget data: ${error}`);
      return this.getErrorWidgetData();
    }
  }

  /**
   * 获取小尺寸组件数据 (2x2)
   */
  private getSmallWidgetData(): any {
    const today = new Date();
    const upcomingBirthday = this.getNextBirthday();

    if (upcomingBirthday) {
      const daysUntil = this.calculateDaysUntil(upcomingBirthday.date);
      
      return {
        widgetType: 'small',
        hasData: true,
        contactName: upcomingBirthday.name,
        contactAvatar: upcomingBirthday.avatar || '',
        daysUntil: daysUntil,
        birthdayText: daysUntil === 0 ? '今天生日' : `${daysUntil}天后`,
        dateText: this.formatDate(upcomingBirthday.date),
        isToday: daysUntil === 0,
        isTomorrow: daysUntil === 1,
        themeColor: daysUntil === 0 ? '#FF5722' : '#2196F3',
        updateTime: today.toLocaleTimeString()
      };
    } else {
      return {
        widgetType: 'small',
        hasData: false,
        emptyText: '暂无生日',
        emptySubText: '点击添加联系人',
        updateTime: today.toLocaleTimeString()
      };
    }
  }

  /**
   * 获取中尺寸组件数据 (2x4)
   */
  private getMediumWidgetData(): any {
    const today = new Date();
    const upcomingBirthdays = this.getUpcomingBirthdays(3);

    return {
      widgetType: 'medium',
      hasData: upcomingBirthdays.length > 0,
      birthdayList: upcomingBirthdays.map(birthday => ({
        id: birthday.id,
        name: birthday.name,
        avatar: birthday.avatar || '',
        daysUntil: this.calculateDaysUntil(birthday.date),
        birthdayText: this.getBirthdayText(birthday.date),
        dateText: this.formatDate(birthday.date),
        relation: birthday.relation || '',
        isToday: this.isToday(birthday.date),
        isTomorrow: this.isTomorrow(birthday.date)
      })),
      totalCount: upcomingBirthdays.length,
      todayCount: upcomingBirthdays.filter(b => this.isToday(b.date)).length,
      weekCount: upcomingBirthdays.filter(b => this.isWithinDays(b.date, 7)).length,
      emptyText: '本周无生日',
      emptySubText: '查看更多联系人',
      updateTime: today.toLocaleTimeString()
    };
  }

  /**
   * 获取大尺寸组件数据 (4x4)
   */
  private getLargeWidgetData(): any {
    const today = new Date();
    const upcomingBirthdays = this.getUpcomingBirthdays(6);
    const todayBirthdays = upcomingBirthdays.filter(b => this.isToday(b.date));
    const weekBirthdays = upcomingBirthdays.filter(b => this.isWithinDays(b.date, 7));
    const monthBirthdays = upcomingBirthdays.filter(b => this.isWithinDays(b.date, 30));

    return {
      widgetType: 'large',
      hasData: upcomingBirthdays.length > 0,
      birthdayList: upcomingBirthdays.map(birthday => ({
        id: birthday.id,
        name: birthday.name,
        avatar: birthday.avatar || '',
        daysUntil: this.calculateDaysUntil(birthday.date),
        birthdayText: this.getBirthdayText(birthday.date),
        dateText: this.formatDate(birthday.date),
        relation: birthday.relation || '',
        age: this.calculateAge(birthday.date),
        isToday: this.isToday(birthday.date),
        isTomorrow: this.isTomorrow(birthday.date),
        lunarDate: birthday.lunarDate || ''
      })),
      statistics: {
        todayCount: todayBirthdays.length,
        weekCount: weekBirthdays.length,
        monthCount: monthBirthdays.length,
        totalCount: this.getTotalContactsCount()
      },
      quickActions: [
        { action: 'addContact', title: '添加联系人', icon: 'ic_add_person' },
        { action: 'openCalendar', title: '查看日历', icon: 'ic_calendar' },
        { action: 'openApp', title: '打开应用', icon: 'ic_app' }
      ],
      emptyText: '暂无即将到来的生日',
      emptySubText: '添加联系人生日信息',
      updateTime: today.toLocaleTimeString(),
      greeting: this.getRandomGreeting()
    };
  }

  /**
   * 获取默认组件数据
   */
  private getDefaultWidgetData(): any {
    return {
      widgetType: 'default',
      hasData: false,
      title: '生日提醒助手',
      subtitle: '管理您的重要日期',
      updateTime: new Date().toLocaleTimeString()
    };
  }

  /**
   * 获取错误状态数据
   */
  private getErrorWidgetData(): any {
    return {
      widgetType: 'error',
      hasData: false,
      errorText: '数据加载失败',
      errorSubText: '点击重新加载',
      updateTime: new Date().toLocaleTimeString()
    };
  }

  /**
   * 获取更新的组件数据
   */
  private getUpdatedWidgetData(formId: string): any {
    // 根据formId获取对应的卡片类型
    const formType = this.getFormType(formId);
    return this.getWidgetData(formType);
  }

  /**
   * 刷新组件
   */
  private refreshWidget(formId: string): void {
    try {
      const widgetData = this.getUpdatedWidgetData(formId);
      const formData = formBindingData.createFormBindingData(widgetData);
      this.context.updateForm(formId, formData);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Widget refreshed: ${formId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to refresh widget: ${error}`);
    }
  }

  /**
   * 打开联系人详情
   */
  private openContactDetail(contactId: string): void {
    try {
      const want: Want = {
        bundleName: 'com.harmonyos.birthdayreminder',
        abilityName: 'EntryAbility',
        parameters: {
          action: 'viewContact',
          contactId: contactId
        }
      };

      this.context.startAbility(want);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Opening contact detail: ${contactId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to open contact detail: ${error}`);
    }
  }

  /**
   * 打开主应用
   */
  private openMainApp(): void {
    try {
      const want: Want = {
        bundleName: 'com.harmonyos.birthdayreminder',
        abilityName: 'EntryAbility'
      };

      this.context.startAbility(want);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Opening main app');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to open main app: ${error}`);
    }
  }

  /**
   * 处理可见性变化
   */
  private handleVisibilityChange(formId: string, isVisible: boolean): void {
    if (isVisible) {
      // 卡片变为可见时，刷新数据
      this.refreshWidget(formId);
    } else {
      // 卡片隐藏时，可以暂停一些更新操作
      this.pauseWidgetUpdates(formId);
    }
  }

  /**
   * 处理配置变更
   */
  private handleConfigurationChange(newConfig: Configuration): void {
    // 处理主题变更、语言变更等
    // 更新所有活动的卡片
    const activeFormIds = this.getActiveFormIds();
    
    for (const formId of activeFormIds) {
      this.refreshWidget(formId);
    }
  }

  /**
   * 清理组件资源
   */
  private clearWidgetResources(formId: string): void {
    // 清理定时器、缓存等资源
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Clearing resources for widget: ${formId}`);
  }

  /**
   * 暂停组件更新
   */
  private pauseWidgetUpdates(formId: string): void {
    // 暂停定时更新等操作
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Pausing updates for widget: ${formId}`);
  }

  // 数据获取方法 - 这些方法应该从实际的数据服务获取数据

  /**
   * 获取下一个生日
   */
  private getNextBirthday(): any {
    // TODO: 实际实现应该从ContactService获取数据
    // 这里返回模拟数据
    return {
      id: '1',
      name: '张小明',
      date: '2024-01-15',
      avatar: '',
      relation: '朋友'
    };
  }

  /**
   * 获取即将到来的生日列表
   */
  private getUpcomingBirthdays(limit: number): any[] {
    // TODO: 实际实现应该从ContactService获取数据
    return [
      {
        id: '1',
        name: '张小明',
        date: '2024-01-15',
        avatar: '',
        relation: '朋友',
        lunarDate: '腊月初五'
      },
      {
        id: '2',
        name: '李小红',
        date: '2024-01-18',
        avatar: '',
        relation: '同事',
        lunarDate: '腊月初八'
      }
    ].slice(0, limit);
  }

  /**
   * 获取联系人总数
   */
  private getTotalContactsCount(): number {
    // TODO: 从实际数据服务获取
    return 50;
  }

  /**
   * 获取随机祝福语
   */
  private getRandomGreeting(): string {
    const greetings = [
      '愿你生日快乐，健康幸福！',
      '祝你年年有今日，岁岁有今朝！',
      '生日快乐，愿所有的愿望都成真！',
      '祝你生日快乐，前程似锦！'
    ];
    
    return greetings[Math.floor(Math.random() * greetings.length)];
  }

  // 辅助方法

  private calculateDaysUntil(dateStr: string): number {
    const birthday = new Date(dateStr);
    const today = new Date();
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    let targetDate = thisYearBirthday;
    if (thisYearBirthday < today) {
      targetDate = new Date(thisYear + 1, birthday.getMonth(), birthday.getDate());
    }

    const diffTime = targetDate.getTime() - today.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  private calculateAge(birthdayStr: string): number {
    const birthday = new Date(birthdayStr);
    const today = new Date();
    let age = today.getFullYear() - birthday.getFullYear();
    
    const monthDiff = today.getMonth() - birthday.getMonth();
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthday.getDate())) {
      age--;
    }
    
    return age;
  }

  private formatDate(dateStr: string): string {
    const date = new Date(dateStr);
    return `${date.getMonth() + 1}月${date.getDate()}日`;
  }

  private getBirthdayText(dateStr: string): string {
    const daysUntil = this.calculateDaysUntil(dateStr);
    
    if (daysUntil === 0) return '今天生日';
    if (daysUntil === 1) return '明天生日';
    if (daysUntil <= 7) return `${daysUntil}天后`;
    if (daysUntil <= 30) return `${Math.ceil(daysUntil / 7)}周后`;
    
    return `${Math.ceil(daysUntil / 30)}个月后`;
  }

  private isToday(dateStr: string): boolean {
    return this.calculateDaysUntil(dateStr) === 0;
  }

  private isTomorrow(dateStr: string): boolean {
    return this.calculateDaysUntil(dateStr) === 1;
  }

  private isWithinDays(dateStr: string, days: number): boolean {
    const daysUntil = this.calculateDaysUntil(dateStr);
    return daysUntil <= days;
  }

  private getFormType(formId: string): string {
    // TODO: 实际实现中应该维护formId到formType的映射
    return 'BirthdayWidget2x2';
  }

  private getActiveFormIds(): string[] {
    // TODO: 返回当前活动的卡片ID列表
    return [];
  }
}