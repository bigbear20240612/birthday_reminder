/**
 * 日期工具类
 * 提供日期相关的通用工具方法
 */

/**
 * 日期格式化工具类
 */
export class DateUtils {
  /**
   * 格式化日期
   * @param date 日期对象
   * @param format 格式化字符串，支持: YYYY-MM-DD, MM/DD/YYYY, DD/MM/YYYY等
   * @returns 格式化后的日期字符串
   */
  static formatDate(date: Date, format: string = 'YYYY-MM-DD'): string {
    const year = date.getFullYear();
    const month = date.getMonth() + 1;
    const day = date.getDate();
    const hour = date.getHours();
    const minute = date.getMinutes();
    const second = date.getSeconds();

    const formatMap: Record<string, string> = {
      'YYYY': year.toString(),
      'MM': month.toString().padStart(2, '0'),
      'DD': day.toString().padStart(2, '0'),
      'HH': hour.toString().padStart(2, '0'),
      'mm': minute.toString().padStart(2, '0'),
      'ss': second.toString().padStart(2, '0'),
      'M': month.toString(),
      'D': day.toString()
    };

    let result = format;
    Object.keys(formatMap).forEach(key => {
      result = result.replace(new RegExp(key, 'g'), formatMap[key]);
    });

    return result;
  }

  /**
   * 解析日期字符串
   * @param dateString 日期字符串
   * @param format 日期格式
   * @returns 日期对象或null
   */
  static parseDate(dateString: string, format: string = 'YYYY-MM-DD'): Date | null {
    try {
      // 简化版本，支持常见格式
      if (format === 'YYYY-MM-DD') {
        const parts = dateString.split('-');
        if (parts.length === 3) {
          const year = parseInt(parts[0]);
          const month = parseInt(parts[1]) - 1;
          const day = parseInt(parts[2]);
          return new Date(year, month, day);
        }
      }
      
      // 尝试使用Date构造函数解析
      const date = new Date(dateString);
      return isNaN(date.getTime()) ? null : date;
    } catch {
      return null;
    }
  }

  /**
   * 获取今天日期
   * @returns 今天的日期对象
   */
  static getToday(): Date {
    const now = new Date();
    return new Date(now.getFullYear(), now.getMonth(), now.getDate());
  }

  /**
   * 获取明天日期
   * @returns 明天的日期对象
   */
  static getTomorrow(): Date {
    const today = DateUtils.getToday();
    today.setDate(today.getDate() + 1);
    return today;
  }

  /**
   * 计算两个日期之间的天数差
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 天数差
   */
  static daysBetween(startDate: Date, endDate: Date): number {
    const oneDay = 24 * 60 * 60 * 1000;
    const start = new Date(startDate.getFullYear(), startDate.getMonth(), startDate.getDate());
    const end = new Date(endDate.getFullYear(), endDate.getMonth(), endDate.getDate());
    return Math.round((end.getTime() - start.getTime()) / oneDay);
  }

  /**
   * 判断是否为今天
   * @param date 日期
   * @returns 是否为今天
   */
  static isToday(date: Date): boolean {
    const today = DateUtils.getToday();
    return DateUtils.isSameDay(date, today);
  }

  /**
   * 判断是否为同一天
   * @param date1 日期1
   * @param date2 日期2
   * @returns 是否为同一天
   */
  static isSameDay(date1: Date, date2: Date): boolean {
    return date1.getFullYear() === date2.getFullYear() &&
           date1.getMonth() === date2.getMonth() &&
           date1.getDate() === date2.getDate();
  }

  /**
   * 获取月份的天数
   * @param year 年份
   * @param month 月份（0-11）
   * @returns 该月的天数
   */
  static getDaysInMonth(year: number, month: number): number {
    return new Date(year, month + 1, 0).getDate();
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
   * 获取本周开始日期（周一）
   * @param date 基准日期，默认为今天
   * @returns 本周开始日期
   */
  static getStartOfWeek(date: Date = new Date()): Date {
    const startOfWeek = new Date(date);
    const day = startOfWeek.getDay();
    const diff = startOfWeek.getDate() - day + (day === 0 ? -6 : 1);
    startOfWeek.setDate(diff);
    startOfWeek.setHours(0, 0, 0, 0);
    return startOfWeek;
  }

  /**
   * 获取本月开始日期
   * @param date 基准日期，默认为今天
   * @returns 本月开始日期
   */
  static getStartOfMonth(date: Date = new Date()): Date {
    return new Date(date.getFullYear(), date.getMonth(), 1);
  }

  /**
   * 获取本年开始日期
   * @param date 基准日期，默认为今天
   * @returns 本年开始日期
   */
  static getStartOfYear(date: Date = new Date()): Date {
    return new Date(date.getFullYear(), 0, 1);
  }

  /**
   * 添加天数
   * @param date 基准日期
   * @param days 要添加的天数（可为负数）
   * @returns 新的日期
   */
  static addDays(date: Date, days: number): Date {
    const result = new Date(date);
    result.setDate(result.getDate() + days);
    return result;
  }

  /**
   * 添加月份
   * @param date 基准日期
   * @param months 要添加的月份数（可为负数）
   * @returns 新的日期
   */
  static addMonths(date: Date, months: number): Date {
    const result = new Date(date);
    result.setMonth(result.getMonth() + months);
    return result;
  }

  /**
   * 获取星期几的中文名称
   * @param date 日期
   * @returns 星期几的中文名称
   */
  static getWeekdayName(date: Date): string {
    const weekdays = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return weekdays[date.getDay()];
  }

  /**
   * 获取月份的中文名称
   * @param month 月份（0-11）
   * @returns 月份的中文名称
   */
  static getMonthName(month: number): string {
    const months = ['一月', '二月', '三月', '四月', '五月', '六月',
                   '七月', '八月', '九月', '十月', '十一月', '十二月'];
    return months[month];
  }

  /**
   * 获取相对时间描述
   * @param date 目标日期
   * @param baseDate 基准日期，默认为现在
   * @returns 相对时间描述
   */
  static getRelativeTime(date: Date, baseDate: Date = new Date()): string {
    const diff = DateUtils.daysBetween(baseDate, date);
    
    if (diff === 0) {
      return '今天';
    } else if (diff === 1) {
      return '明天';
    } else if (diff === -1) {
      return '昨天';
    } else if (diff > 0 && diff <= 7) {
      return `${diff}天后`;
    } else if (diff < 0 && diff >= -7) {
      return `${Math.abs(diff)}天前`;
    } else if (diff > 7) {
      return DateUtils.formatDate(date, 'MM-DD');
    } else {
      return DateUtils.formatDate(date, 'YYYY-MM-DD');
    }
  }

  /**
   * 获取生日倒计时天数
   * @param birthdayThisYear 今年的生日日期
   * @returns 倒计时天数
   */
  static getBirthdayCountdown(birthdayThisYear: Date): number {
    const today = DateUtils.getToday();
    let countdown = DateUtils.daysBetween(today, birthdayThisYear);
    
    // 如果今年生日已过，计算到明年生日的天数
    if (countdown < 0) {
      const nextYear = new Date(birthdayThisYear);
      nextYear.setFullYear(nextYear.getFullYear() + 1);
      countdown = DateUtils.daysBetween(today, nextYear);
    }
    
    return countdown;
  }

  /**
   * 计算年龄
   * @param birthDate 出生日期
   * @param referenceDate 参考日期，默认为今天
   * @returns 年龄
   */
  static calculateAge(birthDate: Date, referenceDate: Date = new Date()): number {
    let age = referenceDate.getFullYear() - birthDate.getFullYear();
    const monthDiff = referenceDate.getMonth() - birthDate.getMonth();
    
    if (monthDiff < 0 || (monthDiff === 0 && referenceDate.getDate() < birthDate.getDate())) {
      age--;
    }
    
    return age;
  }

  /**
   * 获取下一个生日
   * @param birthDate 出生日期
   * @param referenceDate 参考日期，默认为今天
   * @returns 下一个生日日期
   */
  static getNextBirthday(birthDate: Date, referenceDate: Date = new Date()): Date {
    const thisYear = referenceDate.getFullYear();
    let nextBirthday = new Date(thisYear, birthDate.getMonth(), birthDate.getDate());
    
    // 如果今年的生日已经过了，返回明年的生日
    if (nextBirthday < referenceDate) {
      nextBirthday.setFullYear(thisYear + 1);
    }
    
    return nextBirthday;
  }

  /**
   * 获取距离下次生日的天数
   * @param birthDate 出生日期
   * @param referenceDate 参考日期，默认为今天
   * @returns 距离生日的天数
   */
  static getDaysUntilBirthday(birthDate: Date, referenceDate: Date = new Date()): number {
    const nextBirthday = DateUtils.getNextBirthday(birthDate, referenceDate);
    return DateUtils.daysBetween(referenceDate, nextBirthday);
  }

  /**
   * 获取两个日期之间的天数差（兼容性方法）
   * @param startDate 开始日期
   * @param endDate 结束日期
   * @returns 天数差
   */
  static getDaysBetween(startDate: Date, endDate: Date): number {
    return DateUtils.daysBetween(startDate, endDate);
  }

  /**
   * 检查是否为有效日期
   * @param year 年
   * @param month 月（1-12）
   * @param day 日
   * @returns 是否有效
   */
  static isValidDate(year: number, month: number, day: number): boolean {
    if (year < 1900 || year > 2100) return false;
    if (month < 1 || month > 12) return false;
    if (day < 1) return false;

    const daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    
    // 闰年检查
    if (DateUtils.isLeapYear(year) && month === 2) {
      return day <= 29;
    }
    
    return day <= daysInMonth[month - 1];
  }
}
