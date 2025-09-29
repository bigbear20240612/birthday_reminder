/**
 * 日期工具类
 * 提供日期处理、格式化、计算等功能
 */

import { DateFormatConstants } from '../constants/AppConstants';

// 时间组件接口
interface TimeComponents {
  hour: number;
  minute: number;
}

// 星座信息接口
interface ZodiacInfo {
  name: string;
  start: number[];
  end: number[];
}

export class DateUtils {
  
  /**
   * 格式化日期
   * @param date 日期字符串或Date对象
   * @param format 格式化字符串
   * @returns 格式化后的日期字符串
   */
  static formatDate(date: string | Date, format: string = DateFormatConstants.DATE_FORMAT_YYYY_MM_DD): string {
    let dateObj: Date;
    
    if (typeof date === 'string') {
      dateObj = new Date(date);
    } else {
      dateObj = date;
    }
    
    if (isNaN(dateObj.getTime())) {
      return '';
    }
    
    const year = dateObj.getFullYear();
    const month = dateObj.getMonth() + 1;
    const day = dateObj.getDate();
    const hours = dateObj.getHours();
    const minutes = dateObj.getMinutes();
    const seconds = dateObj.getSeconds();
    
    const monthStr = month.toString().padStart(2, '0');
    const dayStr = day.toString().padStart(2, '0');
    const hoursStr = hours.toString().padStart(2, '0');
    const minutesStr = minutes.toString().padStart(2, '0');
    const secondsStr = seconds.toString().padStart(2, '0');
    
    let result = format;
    result = result.replace('YYYY', year.toString());
    result = result.replace('MM', monthStr);
    result = result.replace('DD', dayStr);
    result = result.replace('HH', hoursStr);
    result = result.replace('mm', minutesStr);
    result = result.replace('ss', secondsStr);
    
    // 处理12小时制
    if (format.includes('A') || format.includes('a')) {
      const period = hours >= 12 ? 'PM' : 'AM';
      const hour12 = hours % 12 || 12;
      result = result.replace('h', hour12.toString());
      result = result.replace('A', period);
      result = result.replace('a', period.toLowerCase());
    }
    
    return result;
  }
  
  /**
   * 解析日期字符串
   * @param dateString 日期字符串
   * @returns Date对象，如果解析失败返回null
   */
  static parseDate(dateString: string): Date | null {
    if (!dateString || dateString.trim() === '') {
      return null;
    }
    
    const date = new Date(dateString);
    if (isNaN(date.getTime())) {
      return null;
    }
    
    return date;
  }
  
  /**
   * 验证日期格式
   * @param dateString 日期字符串
   * @param format 期望的格式
   * @returns 是否有效
   */
  static isValidDate(dateString: string, format?: string): boolean {
    const date = DateUtils.parseDate(dateString);
    return date !== null;
  }
  
  /**
   * 获取当前日期字符串
   * @param format 格式
   * @returns 格式化的当前日期
   */
  static getCurrentDate(format: string = DateFormatConstants.DATE_FORMAT_YYYY_MM_DD): string {
    return DateUtils.formatDate(new Date(), format);
  }
  
  /**
   * 获取当前时间字符串
   * @param format 格式
   * @returns 格式化的当前时间
   */
  static getCurrentTime(format: string = DateFormatConstants.TIME_FORMAT_HH_MM): string {
    return DateUtils.formatDate(new Date(), format);
  }
  
  /**
   * 获取当前日期时间字符串
   * @param format 格式
   * @returns 格式化的当前日期时间
   */
  static getCurrentDateTime(format: string = DateFormatConstants.DATETIME_FORMAT): string {
    return DateUtils.formatDate(new Date(), format);
  }
  
  /**
   * 计算两个日期之间的天数差
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 天数差（整数）
   */
  static getDaysBetween(startDate: string | Date, endDate: string | Date): number {
    const start = typeof startDate === 'string' ? new Date(startDate) : startDate;
    const end = typeof endDate === 'string' ? new Date(endDate) : endDate;
    
    if (isNaN(start.getTime()) || isNaN(end.getTime())) {
      return 0;
    }
    
    const timeDiff = end.getTime() - start.getTime();
    return Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  }
  
  /**
   * 计算年龄
   * @param birthDate 出生日期
   * @returns 年龄
   */
  static calculateAge(birthDate: string | Date): number {
    const birth = typeof birthDate === 'string' ? new Date(birthDate) : birthDate;
    const today = new Date();
    
    if (isNaN(birth.getTime())) {
      return 0;
    }
    
    let age = today.getFullYear() - birth.getFullYear();
    const monthDiff = today.getMonth() - birth.getMonth();
    
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birth.getDate())) {
      age--;
    }
    
    return Math.max(0, age);
  }
  
  /**
   * 获取下次生日日期
   * @param birthDate 出生日期
   * @param isLunar 是否农历生日
   * @returns 下次生日日期
   */
  static getNextBirthday(birthDate: string | Date, isLunar: boolean = false): string {
    const birth = typeof birthDate === 'string' ? new Date(birthDate) : birthDate;
    const today = new Date();
    
    if (isNaN(birth.getTime())) {
      return '';
    }
    
    // 如果是农历生日，需要特殊处理
    if (isLunar) {
      // TODO: 实现农历生日计算逻辑
      // 这里暂时返回公历计算结果
    }
    
    const thisYear = today.getFullYear();
    let nextBirthday = new Date(thisYear, birth.getMonth(), birth.getDate());
    
    // 如果今年的生日已经过了，计算明年的生日
    if (nextBirthday <= today) {
      nextBirthday = new Date(thisYear + 1, birth.getMonth(), birth.getDate());
    }
    
    return DateUtils.formatDate(nextBirthday);
  }
  
  /**
   * 获取距离生日的天数
   * @param birthDate 出生日期
   * @param isLunar 是否农历生日
   * @returns 距离生日的天数
   */
  static getDaysUntilBirthday(birthDate: string | Date, isLunar: boolean = false): number {
    const nextBirthday = DateUtils.getNextBirthday(birthDate, isLunar);
    if (!nextBirthday) {
      return 365; // 默认值
    }
    
    const today = new Date();
    const next = new Date(nextBirthday);
    
    // 重置时间为00:00:00以获得准确的天数计算
    today.setHours(0, 0, 0, 0);
    next.setHours(0, 0, 0, 0);
    
    return DateUtils.getDaysBetween(today, next);
  }
  
  /**
   * 判断是否为今日生日
   * @param birthDate 出生日期
   * @param isLunar 是否农历生日
   * @returns 是否为今日生日
   */
  static isBirthdayToday(birthDate: string | Date, isLunar: boolean = false): boolean {
    return DateUtils.getDaysUntilBirthday(birthDate, isLunar) === 0;
  }
  
  /**
   * 判断是否为即将到来的生日
   * @param birthDate 出生日期
   * @param days 提前天数
   * @param isLunar 是否农历生日
   * @returns 是否为即将到来的生日
   */
  static isUpcomingBirthday(birthDate: string | Date, days: number = 7, isLunar: boolean = false): boolean {
    const daysUntil = DateUtils.getDaysUntilBirthday(birthDate, isLunar);
    return daysUntil > 0 && daysUntil <= days;
  }
  
  /**
   * 获取月份的天数
   * @param year 年份
   * @param month 月份（1-12）
   * @returns 天数
   */
  static getDaysInMonth(year: number, month: number): number {
    return new Date(year, month, 0).getDate();
  }
  
  /**
   * 获取月份的第一天是星期几
   * @param year 年份
   * @param month 月份（1-12）
   * @returns 星期几（0=周日, 1=周一, ...）
   */
  static getFirstDayOfMonth(year: number, month: number): number {
    return new Date(year, month - 1, 1).getDay();
  }
  
  /**
   * 判断是否为闰年
   * @param year 年份
   * @returns 是否为闰年
   */
  static isLeapYear(year: number): boolean {
    return (year % 4 === 0 && year % 100 !== 0) || (year % 400 === 0);
  }
  
  /**
   * 获取星期几的中文名称
   * @param dayOfWeek 星期几（0=周日, 1=周一, ...）
   * @returns 中文名称
   */
  static getWeekDayName(dayOfWeek: number): string {
    const names = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return names[dayOfWeek] || '';
  }
  
  /**
   * 获取月份的中文名称
   * @param month 月份（1-12）
   * @returns 中文名称
   */
  static getMonthName(month: number): string {
    const names = [
      '', '一月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '十一月', '十二月'
    ];
    return names[month] || '';
  }
  
  /**
   * 解析时间字符串（HH:MM格式）
   * @param timeString 时间字符串
   * @returns {hour, minute} 或 null
   */
  static parseTime(timeString: string): TimeComponents | null {
    if (!timeString || !timeString.includes(':')) {
      return null;
    }
    
    const parts = timeString.split(':');
    if (parts.length !== 2) {
      return null;
    }
    
    const hour = parseInt(parts[0], 10);
    const minute = parseInt(parts[1], 10);
    
    if (isNaN(hour) || isNaN(minute) || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return null;
    }
    
    const result: TimeComponents = { hour, minute };
    return result;
  }
  
  /**
   * 格式化时间（从小时和分钟）
   * @param hour 小时
   * @param minute 分钟
   * @param format24 是否使用24小时制
   * @returns 格式化的时间字符串
   */
  static formatTime(hour: number, minute: number, format24: boolean = true): string {
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
      return '';
    }
    
    if (format24) {
      return `${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`;
    } else {
      const period = hour >= 12 ? 'PM' : 'AM';
      const hour12 = hour % 12 || 12;
      return `${hour12}:${minute.toString().padStart(2, '0')} ${period}`;
    }
  }
  
  /**
   * 添加天数到日期
   * @param date 原始日期
   * @param days 要添加的天数
   * @returns 新的日期
   */
  static addDays(date: string | Date, days: number): Date {
    const result = typeof date === 'string' ? new Date(date) : new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }
  
  /**
   * 减去天数从日期
   * @param date 原始日期
   * @param days 要减去的天数
   * @returns 新的日期
   */
  static subtractDays(date: string | Date, days: number): Date {
    return DateUtils.addDays(date, -days);
  }
  
  /**
   * 获取日期范围内的所有日期
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 日期数组
   */
  static getDateRange(startDate: string | Date, endDate: string | Date): Date[] {
    const start = typeof startDate === 'string' ? new Date(startDate) : startDate;
    const end = typeof endDate === 'string' ? new Date(endDate) : endDate;
    const dates: Date[] = [];
    
    if (start > end) {
      return dates;
    }
    
    const current = new Date(start);
    while (current <= end) {
      dates.push(new Date(current));
      current.setDate(current.getDate() + 1);
    }
    
    return dates;
  }
  
  /**
   * 获取相对时间描述
   * @param date 日期
   * @returns 相对时间描述（如：刚才、5分钟前、昨天等）
   */
  static getRelativeTime(date: string | Date): string {
    const target = typeof date === 'string' ? new Date(date) : date;
    const now = new Date();
    const diffInSeconds = Math.floor((now.getTime() - target.getTime()) / 1000);
    
    if (diffInSeconds < 60) {
      return '刚才';
    } else if (diffInSeconds < 3600) {
      const minutes = Math.floor(diffInSeconds / 60);
      return `${minutes}分钟前`;
    } else if (diffInSeconds < 86400) {
      const hours = Math.floor(diffInSeconds / 3600);
      return `${hours}小时前`;
    } else if (diffInSeconds < 604800) {
      const days = Math.floor(diffInSeconds / 86400);
      return days === 1 ? '昨天' : `${days}天前`;
    } else {
      return DateUtils.formatDate(target, DateFormatConstants.DATE_FORMAT_MM_DD_CN);
    }
  }
  
  /**
   * 获取星座
   * @param month 月份（1-12）
   * @param day 日期
   * @returns 星座名称
   */
  static getZodiacSign(month: number, day: number): string {
    const zodiacSigns: ZodiacInfo[] = [
      { name: '水瓶座', start: [1, 20], end: [2, 18] },
      { name: '双鱼座', start: [2, 19], end: [3, 20] },
      { name: '白羊座', start: [3, 21], end: [4, 19] },
      { name: '金牛座', start: [4, 20], end: [5, 20] },
      { name: '双子座', start: [5, 21], end: [6, 20] },
      { name: '巨蟹座', start: [6, 21], end: [7, 22] },
      { name: '狮子座', start: [7, 23], end: [8, 22] },
      { name: '处女座', start: [8, 23], end: [9, 22] },
      { name: '天秤座', start: [9, 23], end: [10, 22] },
      { name: '天蝎座', start: [10, 23], end: [11, 21] },
      { name: '射手座', start: [11, 22], end: [12, 21] },
      { name: '摩羯座', start: [12, 22], end: [1, 19] }
    ];
    
    for (const sign of zodiacSigns) {
      const startMonth = sign.start[0];
      const startDay = sign.start[1];
      const endMonth = sign.end[0];
      const endDay = sign.end[1];
      
      if (
        (month === startMonth && day >= startDay) ||
        (month === endMonth && day <= endDay) ||
        (startMonth > endMonth && (month === startMonth || month === endMonth))
      ) {
        return sign.name;
      }
    }
    
    return '';
  }
}