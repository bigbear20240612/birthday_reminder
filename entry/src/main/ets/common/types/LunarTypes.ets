/**
 * 农历相关类型定义
 */
import { Contact } from './ContactTypes';

/**
 * 农历日期信息
 */
export interface LunarDate {
  // 农历年份
  year: number;
  // 农历月份
  month: number;
  // 农历日期
  day: number;
  // 是否闰月
  isLeapMonth: boolean;
  // 农历年份文字描述（如：二○二五年）
  yearText: string;
  // 农历月份文字描述（如：正月、腊月）
  monthText: string;
  // 农历日期文字描述（如：初一、十五）
  dayText: string;
  // 完整农历描述
  fullText: string;
  // 生肖
  zodiac: string;
  // 干支纪年
  ganZhi: string;
}

/**
 * 节日信息
 */
export interface Festival {
  // 节日名称
  name: string;
  // 节日类型：legal(法定节假日)、traditional(传统节日)、solar(节气)
  type: 'legal' | 'traditional' | 'solar' | 'international';
  // 节日描述
  description?: string;
  // 是否放假
  isHoliday: boolean;
  // 节日重要程度 1-5
  importance: number;
}

/**
 * 二十四节气
 */
export interface SolarTerm {
  // 节气名称
  name: string;
  // 节气时间
  time: string;
  // 节气描述
  description: string;
}

/**
 * 日期详细信息
 */
export interface DateDetail {
  // 公历日期
  gregorianDate: Date;
  // 农历信息
  lunarDate: LunarDate;
  // 节日列表
  festivals: Festival[];
  // 二十四节气
  solarTerm?: SolarTerm;
  // 星期几
  weekday: string;
  // 是否工作日
  isWorkday: boolean;
  // 生日列表
  birthdays: Contact[];
  // 纪念日列表
  anniversaries: Anniversary[];
  // 待办事项
  todos: TodoItem[];
}

/**
 * 纪念日类型
 */
export interface Anniversary {
  id: string;
  // 纪念日名称
  title: string;
  // 纪念日描述
  description?: string;
  // 关联的联系人ID
  contactId: string;
  // 关联的联系人名称
  contactName: string;
  // 纪念日日期
  date: Date;
  // 纪念日类型
  type: 'birthday' | 'wedding' | 'graduation' | 'work' | 'meet' | 'custom';
  // 纪念日类型显示名称
  typeName: string;
  // 年份（用于计算周年）
  startYear: number;
  // 提醒时间（提前几天）
  reminderDays: number;
  // 创建时间
  createTime: Date;
  // 是否启用提醒
  reminderEnabled: boolean;
  // 纪念事项列表
  achievements: AnniversaryAchievement[];
}

/**
 * 纪念事项（完成的事情）
 */
export interface AnniversaryAchievement {
  id: string;
  // 事项内容
  content: string;
  // 添加时间
  addTime: Date;
  // 是否重要
  isImportant: boolean;
}

/**
 * 待办事项
 */
export interface TodoItem {
  id: string;
  title: string;
  description?: string;
  isCompleted: boolean;
  priority: 'low' | 'medium' | 'high';
  // 到期日期
  dueDate?: Date;
  // 提醒时间（提前几分钟）
  reminderMinutes: number;
  // 是否启用提醒
  reminderEnabled: boolean;
  // 创建时间
  createTime: Date;
  // 完成时间
  completeTime?: Date;
  // 待办事项分类
  category: 'work' | 'personal' | 'health' | 'study' | 'other';
}

/**
 * API响应格式
 */
export interface LunarApiResponse {
  code: number;
  msg: string;
  data: LunarApiData;
}

export interface LunarApiData {
  // 农历信息
  lunar: string;
  // 节日信息
  festival: string[];
  // 节气信息
  term: string;
  // 干支
  ganzhi: string;
  // 生肖
  zodiac: string;
  // 是否闰月
  isLeap: boolean;
}

/**
 * 假期API响应格式
 */
export interface HolidayApiResponse {
  code: number;
  holiday: HolidayApiData;
}

export interface HolidayApiData {
  // 假期名称
  holiday: boolean;
  // 假期名称
  name: string;
  // 工资倍数
  wage: number;
  // 日期
  date: string;
}