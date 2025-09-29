/**
 * 农历工具类
 * 提供农历与公历转换、农历日期格式化等功能
 * 支持1900-2100年的农历公历转换
 */

export class LunarUtils {
  
  // 农历数据表（1900-2100年）
  // 每个数值的低12位表示12个月的大小月，最高4位表示闰月月份，0表示无闰月
  private static readonly LUNAR_INFO: number[] = [
    0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2,
    0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977,
    0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970,
    0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950,
    0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557,
    0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5d0, 0x14573, 0x052d0, 0x0a9a8, 0x0e950, 0x06aa0,
    0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0,
    0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b5a0, 0x195a6,
    0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570,
    0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x05ac0, 0x0ab60, 0x096d5, 0x092e0,
    0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5,
    0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930,
    0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530,
    0x05aa0, 0x076a3, 0x096d0, 0x04bd7, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45,
    0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0
  ];
  
  // 农历月份名称
  private static readonly LUNAR_MONTHS = [
    '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];
  
  // 农历日期名称
  private static readonly LUNAR_DAYS = [
    '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];
  
  // 天干
  private static readonly HEAVENLY_STEMS = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  
  // 地支
  private static readonly EARTHLY_BRANCHES = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
  
  // 生肖
  private static readonly ZODIAC_ANIMALS = ['鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'];
  
  // 农历基础日期（1900年1月31日，农历1900年正月初一）
  private static readonly BASE_SOLAR_DATE = new Date(1900, 0, 31);
  private static readonly BASE_LUNAR_YEAR = 1900;
  
  /**
   * 获取农历年份的信息
   * @param year 农历年份
   * @returns 年份信息
   */
  private static getLunarYearInfo(year: number): { 
    leapMonth: number; 
    monthDays: number[]; 
    totalDays: number; 
  } {
    if (year < 1900 || year > 2100) {
      return { leapMonth: 0, monthDays: [], totalDays: 0 };
    }
    
    const info = LunarUtils.LUNAR_INFO[year - 1900];
    const leapMonth = (info & 0xf0000) >> 16; // 闰月月份
    const monthDays: number[] = [];
    let totalDays = 0;
    
    // 计算12个月的天数
    for (let i = 1; i <= 12; i++) {
      const days = (info & (1 << (16 - i))) ? 30 : 29;
      monthDays.push(days);
      totalDays += days;
    }
    
    // 如果有闰月，添加闰月天数
    if (leapMonth > 0) {
      const leapDays = (info & 0x10000) ? 30 : 29;
      monthDays.splice(leapMonth, 0, leapDays);
      totalDays += leapDays;
    }
    
    return { leapMonth, monthDays, totalDays };
  }
  
  /**
   * 公历转农历
   * @param solarDate 公历日期（YYYY-MM-DD格式或Date对象）
   * @returns 农历日期信息
   */
  static solarToLunar(solarDate: string | Date): {
    year: number;
    month: number;
    day: number;
    leapMonth: boolean;
    yearName: string;
    monthName: string;
    dayName: string;
    zodiac: string;
    ganzhi: string;
  } | null {
    const solar = typeof solarDate === 'string' ? new Date(solarDate) : solarDate;
    
    if (isNaN(solar.getTime())) {
      return null;
    }
    
    // 计算与基础日期的天数差
    const daysDiff = Math.floor((solar.getTime() - LunarUtils.BASE_SOLAR_DATE.getTime()) / (24 * 60 * 60 * 1000));
    
    if (daysDiff < 0) {
      return null;
    }
    
    let lunarYear = LunarUtils.BASE_LUNAR_YEAR;
    let remainingDays = daysDiff;
    
    // 找到对应的农历年份
    while (remainingDays >= 0) {
      const yearInfo = LunarUtils.getLunarYearInfo(lunarYear);
      if (remainingDays < yearInfo.totalDays) {
        break;
      }
      remainingDays -= yearInfo.totalDays;
      lunarYear++;
    }
    
    // 找到对应的农历月份和日期
    const yearInfo = LunarUtils.getLunarYearInfo(lunarYear);
    let lunarMonth = 1;
    let isLeapMonth = false;
    
    for (let i = 0; i < yearInfo.monthDays.length; i++) {
      if (remainingDays < yearInfo.monthDays[i]) {
        if (yearInfo.leapMonth > 0 && i === yearInfo.leapMonth) {
          isLeapMonth = true;
        } else if (yearInfo.leapMonth > 0 && i > yearInfo.leapMonth) {
          lunarMonth = i;
        } else {
          lunarMonth = i + 1;
        }
        break;
      }
      remainingDays -= yearInfo.monthDays[i];
    }
    
    const lunarDay = remainingDays + 1;
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      leapMonth: isLeapMonth,
      yearName: LunarUtils.getYearName(lunarYear),
      monthName: LunarUtils.getMonthName(lunarMonth, isLeapMonth),
      dayName: LunarUtils.getDayName(lunarDay),
      zodiac: LunarUtils.getZodiac(lunarYear),
      ganzhi: LunarUtils.getGanZhi(lunarYear)
    };
  }
  
  /**
   * 农历转公历
   * @param lunarYear 农历年份
   * @param lunarMonth 农历月份
   * @param lunarDay 农历日期
   * @param isLeapMonth 是否闰月
   * @returns 公历日期字符串（YYYY-MM-DD格式）
   */
  static lunarToSolar(lunarYear: number, lunarMonth: number, lunarDay: number, isLeapMonth: boolean = false): string | null;
  static lunarToSolar(lunarDate: string): string | null;
  static lunarToSolar(
    lunarYearOrDate: number | string, 
    lunarMonth?: number, 
    lunarDay?: number, 
    isLeapMonth: boolean = false
  ): string | null {
    let year: number, month: number, day: number, leap: boolean;
    
    if (typeof lunarYearOrDate === 'string') {
      // 解析农历日期字符串
      const parsed = LunarUtils.parseLunarDate(lunarYearOrDate);
      if (!parsed) return null;
      
      year = parsed.year;
      month = parsed.month;
      day = parsed.day;
      leap = parsed.isLeapMonth;
    } else {
      year = lunarYearOrDate;
      month = lunarMonth!;
      day = lunarDay!;
      leap = isLeapMonth;
    }
    
    if (year < 1900 || year > 2100 || month < 1 || month > 12 || day < 1 || day > 30) {
      return null;
    }
    
    let totalDays = 0;
    
    // 计算从基础年份到目标年份前一年的总天数
    for (let y = LunarUtils.BASE_LUNAR_YEAR; y < year; y++) {
      const yearInfo = LunarUtils.getLunarYearInfo(y);
      totalDays += yearInfo.totalDays;
    }
    
    // 计算目标年份中从正月到目标月份前一月的天数
    const yearInfo = LunarUtils.getLunarYearInfo(year);
    for (let m = 1; m < month; m++) {
      if (yearInfo.leapMonth > 0 && m === yearInfo.leapMonth) {
        // 闰月
        totalDays += yearInfo.monthDays[m];
      }
      totalDays += yearInfo.monthDays[m - 1];
    }
    
    // 如果是闰月，需要加上正月的天数
    if (leap && yearInfo.leapMonth === month) {
      totalDays += yearInfo.monthDays[month - 1];
    }
    
    // 加上目标日期
    totalDays += day - 1;
    
    // 计算公历日期
    const solarDate = new Date(LunarUtils.BASE_SOLAR_DATE.getTime() + totalDays * 24 * 60 * 60 * 1000);
    
    const year_str = solarDate.getFullYear().toString();
    const month_str = (solarDate.getMonth() + 1).toString().padStart(2, '0');
    const day_str = solarDate.getDate().toString().padStart(2, '0');
    
    return `${year_str}-${month_str}-${day_str}`;
  }
  
  /**
   * 解析农历日期字符串
   * @param lunarDateString 农历日期字符串（如：2024-02-15 或 农历2024年二月十五）
   * @returns 解析结果
   */
  static parseLunarDate(lunarDateString: string): {
    year: number;
    month: number;
    day: number;
    isLeapMonth: boolean;
  } | null {
    // 简单的YYYY-MM-DD格式解析
    const dateMatch = lunarDateString.match(/(\d{4})-(\d{1,2})-(\d{1,2})/);
    if (dateMatch) {
      return {
        year: parseInt(dateMatch[1], 10),
        month: parseInt(dateMatch[2], 10),
        day: parseInt(dateMatch[3], 10),
        isLeapMonth: false
      };
    }
    
    // TODO: 实现更复杂的中文格式解析
    return null;
  }
  
  /**
   * 格式化农历日期
   * @param lunarDate 农历日期字符串或农历日期对象
   * @param format 格式（简单格式化）
   * @returns 格式化后的农历日期字符串
   */
  static formatLunarDate(lunarDate: string | {
    year: number;
    month: number;
    day: number;
    leapMonth?: boolean;
  }, format: 'short' | 'long' = 'short'): string {
    let lunar: {
      year: number;
      month: number;
      day: number;
      leapMonth?: boolean;
    };
    
    if (typeof lunarDate === 'string') {
      // 解析字符串格式的农历日期
      const parsed = LunarUtils.parseLunarDate(lunarDate);
      if (!parsed) return '';
      
      // 获取详细信息
      const solarDate = LunarUtils.lunarToSolar(parsed.year, parsed.month, parsed.day, parsed.isLeapMonth);
      if (!solarDate) return '';
      
      lunar = LunarUtils.solarToLunar(solarDate);
      if (!lunar) return '';
    } else {
      lunar = {
        ...lunarDate,
        monthName: LunarUtils.getMonthName(lunarDate.month, lunarDate.leapMonth || false),
        dayName: LunarUtils.getDayName(lunarDate.day),
        yearName: LunarUtils.getYearName(lunarDate.year),
        zodiac: LunarUtils.getZodiac(lunarDate.year),
        ganzhi: LunarUtils.getGanZhi(lunarDate.year)
      };
    }
    
    if (format === 'long') {
      return `${lunar.yearName}年${lunar.monthName}${lunar.dayName}`;
    } else {
      return `${lunar.monthName}${lunar.dayName}`;
    }
  }
  
  /**
   * 获取农历年份名称（干支纪年）
   * @param year 农历年份
   * @returns 年份名称
   */
  static getYearName(year: number): string {
    const stemIndex = (year - 4) % 10;
    const branchIndex = (year - 4) % 12;
    return LunarUtils.HEAVENLY_STEMS[stemIndex] + LunarUtils.EARTHLY_BRANCHES[branchIndex];
  }
  
  /**
   * 获取农历月份名称
   * @param month 农历月份
   * @param isLeapMonth 是否闰月
   * @returns 月份名称
   */
  static getMonthName(month: number, isLeapMonth: boolean = false): string {
    const monthName = LunarUtils.LUNAR_MONTHS[month - 1] || '';
    return isLeapMonth ? `闰${monthName}` : monthName;
  }
  
  /**
   * 获取农历日期名称
   * @param day 农历日期
   * @returns 日期名称
   */
  static getDayName(day: number): string {
    return LunarUtils.LUNAR_DAYS[day - 1] || '';
  }
  
  /**
   * 获取生肖
   * @param year 农历年份
   * @returns 生肖名称
   */
  static getZodiac(year: number): string {
    return LunarUtils.ZODIAC_ANIMALS[(year - 4) % 12];
  }
  
  /**
   * 获取干支纪年
   * @param year 农历年份
   * @returns 干支
   */
  static getGanZhi(year: number): string {
    return LunarUtils.getYearName(year);
  }
  
  /**
   * 判断是否为农历闰年
   * @param year 农历年份
   * @returns 是否为闰年
   */
  static isLunarLeapYear(year: number): boolean {
    const yearInfo = LunarUtils.getLunarYearInfo(year);
    return yearInfo.leapMonth > 0;
  }
  
  /**
   * 获取农历闰月
   * @param year 农历年份
   * @returns 闰月月份，0表示无闰月
   */
  static getLunarLeapMonth(year: number): number {
    const yearInfo = LunarUtils.getLunarYearInfo(year);
    return yearInfo.leapMonth;
  }
  
  /**
   * 获取农历某月的天数
   * @param year 农历年份
   * @param month 农历月份
   * @param isLeapMonth 是否闰月
   * @returns 天数
   */
  static getLunarMonthDays(year: number, month: number, isLeapMonth: boolean = false): number {
    const yearInfo = LunarUtils.getLunarYearInfo(year);
    
    if (isLeapMonth && yearInfo.leapMonth === month) {
      return yearInfo.monthDays[month];
    } else {
      return yearInfo.monthDays[month - 1];
    }
  }
  
  /**
   * 获取当前农历日期
   * @returns 当前农历日期信息
   */
  static getCurrentLunarDate() {
    return LunarUtils.solarToLunar(new Date());
  }
  
  /**
   * 计算农历生日对应的公历日期（用于提醒计算）
   * @param birthYear 出生年份（农历）
   * @param birthMonth 出生月份（农历）
   * @param birthDay 出生日期（农历）
   * @param isLeapMonth 是否闰月
   * @param targetYear 目标年份（公历）
   * @returns 目标年份的公历生日日期
   */
  static getLunarBirthdaySolarDate(
    birthYear: number,
    birthMonth: number,
    birthDay: number,
    isLeapMonth: boolean,
    targetYear: number
  ): string | null {
    // 将目标公历年份转换为农历年份
    const targetYearStart = new Date(targetYear, 0, 1);
    const lunarInfo = LunarUtils.solarToLunar(targetYearStart);
    
    if (!lunarInfo) return null;
    
    let targetLunarYear = lunarInfo.year;
    
    // 尝试当前农历年份和下一农历年份
    for (let year of [targetLunarYear, targetLunarYear + 1]) {
      const solarDate = LunarUtils.lunarToSolar(year, birthMonth, birthDay, isLeapMonth);
      
      if (solarDate) {
        const solar = new Date(solarDate);
        if (solar.getFullYear() === targetYear) {
          return solarDate;
        }
      }
    }
    
    return null;
  }
}