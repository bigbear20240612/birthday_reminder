/**
 * 生日提醒桌面小组件扩展能力
 * 负责处理小组件的生命周期和数据更新
 */

import { FormExtensionAbility, formBindingData } from '@kit.FormKit';
import { Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';

interface WidgetBirthdayItem {
  name: string;
  relation: string;
  isLunar: boolean;
}

interface WidgetData {
  title: string;
  subtitle: string;
  todayCount: number;
  upcomingCount: number;
  todayBirthdays: Array<WidgetBirthdayItem>;
  widgetBackgroundColor: string;
  widgetTextColor: string;
  showLunar: boolean;
  currentDate: string;
}

export default class BirthdayWidgetFormExtension extends FormExtensionAbility {
  /**
   * 小组件创建
   */
  onAddForm(want: Want): formBindingData.FormBindingData {
    hilog.info(0x0001, 'AI生日小组件', 'onAddForm called');

    const formId = want.parameters?.['ohos.extra.param.key.form_identity'] as string;
    const formName = want.parameters?.['ohos.extra.param.key.form_name'] as string;

    // 根据小组件类型返回相应数据
    const widgetData = this.getWidgetData(formName);

    return formBindingData.createFormBindingData(widgetData);
  }

  /**
   * 小组件更新
   */
  onUpdateForm(formId: string): void {
    hilog.info(0x0001, 'AI生日小组件', `onUpdateForm called, formId: ${formId}`);
  }

  /**
   * 小组件删除
   */
  onRemoveForm(formId: string): void {
    hilog.info(0x0001, 'AI生日小组件', `onRemoveForm called, formId: ${formId}`);
  }

  /**
   * 获取小组件数据
   */
  private getWidgetData(formName?: string): WidgetData {
    try {
      const today = new Date();
      const currentDate = `${today.getMonth() + 1}月${today.getDate()}日`;

      const widgetData: WidgetData = {
        title: 'AI生日提醒',
        subtitle: '今天有0人生日',
        todayCount: 0,
        upcomingCount: 0,
        todayBirthdays: [],
        widgetBackgroundColor: '#FFFFFF',
        widgetTextColor: '#333333',
        showLunar: false,
        currentDate: currentDate
      };

      return widgetData;
    } catch (error) {
      hilog.error(0x0001, 'AI生日小组件', `Error getting widget data: ${error}`);

      // 返回默认数据
      return {
        title: 'AI生日提醒',
        subtitle: '暂无生日信息',
        todayCount: 0,
        upcomingCount: 0,
        todayBirthdays: [],
        widgetBackgroundColor: '#FFFFFF',
        widgetTextColor: '#333333',
        showLunar: false,
        currentDate: `${new Date().getMonth() + 1}月${new Date().getDate()}日`
      };
    }
  }
}