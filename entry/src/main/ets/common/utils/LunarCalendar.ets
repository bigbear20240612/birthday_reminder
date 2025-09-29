/**
 * 农历计算系统 v3.0
 * 基于权威天文数据和算法实现
 * 支持1900-2100年完整农历公历转换
 * 包含传统节日、闰月处理、二十四节气
 */

/**
 * 农历年份配置接口
 */
export interface LunarYearConfig {
  year: number;
  months: number[];           // 各月天数
  leapMonth: number;          // 闰月月份，0表示无闰月
  leapMonthDays: number;      // 闰月天数
  springFestivalDate: string; // 春节公历日期 (MM-DD格式)
  totalDays: number;          // 该农历年总天数
}

/**
 * 农历日期接口
 */
export interface LunarDate {
  year: number;
  month: number;
  day: number;
  isLeapMonth: boolean;
  monthName: string;
  dayName: string;
  zodiac: string;             // 生肖
  ganZhi: string;             // 干支年
  yearCn: string;             // 年份中文（兼容性）
  monthCn: string;            // 月份中文（兼容性）
  dayCn: string;              // 日期中文（兼容性）
  gzYear: string;             // 干支年（兼容性）
}

/**
 * 农历日期信息（兼容性）
 */
export interface LunarDateInfo extends LunarDate {}

/**
 * 公历日期接口
 */
export interface SolarDate {
  year: number;
  month: number;
  day: number;
}

/**
 * 年份范围接口
 */
export interface YearRange {
  min: number;
  max: number;
}

/**
 * 验证结果接口
 */
export interface ValidationResult {
  isValid: boolean;
  solarDate?: SolarDate;
  lunarDate?: LunarDate;
  message: string;
}

/**
 * 今日验证结果接口
 */
export interface TodayValidationResult {
  isValid: boolean;
  solarDate: SolarDate;
  lunarDate?: LunarDate;
  backConvertedSolar?: SolarDate;
  message: string;
}

/**
 * 农历数据引擎 (1900-2100年完整数据)
 * 使用16进制编码存储200年农历信息
 * 数据格式：每个数字表示一年的农历信息
 * - 第0-3位: 闰月大小月标识 (1=30天, 0=29天)
 * - 第4-15位: 12个月大小月标识 (1=30天, 0=29天)
 * - 第16-19位: 闰月月份 (0=无闰月, 1-12=对应月份)
 */
export class ComprehensiveLunarDatabase {
  // 1900-2100年农历数据 (16进制编码)
  private static readonly lunarData: number[] = [
    0x04bd8,0x04ae0,0x0a570,0x054d5,0x0d260,0x0d950,0x16554,0x056a0,0x09ad0,0x055d2,//1900-1909
    0x04ae0,0x0a5b6,0x0a4d0,0x0d250,0x1d255,0x0b540,0x0d6a0,0x0ada2,0x095b0,0x14977,//1910-1919
    0x04970,0x0a4b0,0x0b4b5,0x06a50,0x06d40,0x1ab54,0x02b60,0x09570,0x052f2,0x04970,//1920-1929
    0x06566,0x0d4a0,0x0ea50,0x06e95,0x05ad0,0x02b60,0x186e3,0x092e0,0x1c8d7,0x0c950,//1930-1939
    0x0d4a0,0x1d8a6,0x0b550,0x056a0,0x1a5b4,0x025d0,0x092d0,0x0d2b2,0x0a950,0x0b557,//1940-1949
    0x06ca0,0x0b550,0x15355,0x04da0,0x0a5b0,0x14573,0x052b0,0x0a9a8,0x0e950,0x06aa0,//1950-1959
    0x0aea6,0x0ab50,0x04b60,0x0aae4,0x0a570,0x05260,0x0f263,0x0d950,0x05b57,0x056a0,//1960-1969
    0x096d0,0x04dd5,0x04ad0,0x0a4d0,0x0d4d4,0x0d250,0x0d558,0x0b540,0x0b6a0,0x195a6,//1970-1979
    0x095b0,0x049b0,0x0a974,0x0a4b0,0x0b27a,0x06a50,0x06d40,0x0af46,0x0ab60,0x09570,//1980-1989
    0x04af5,0x04970,0x064b0,0x074a3,0x0ea50,0x06b58,0x055c0,0x0ab60,0x096d5,0x092e0,//1990-1999
    0x0c960,0x0d954,0x0d4a0,0x0da50,0x07552,0x056a0,0x0abb7,0x025d0,0x092d0,0x0cab5,//2000-2009
    0x0a950,0x0b4a0,0x0baa4,0x0ad50,0x055d9,0x04ba0,0x0a5b0,0x15176,0x052b0,0x0a930,//2010-2019
    0x07954,0x06aa0,0x0ad50,0x05b52,0x04b60,0x0a6e6,0x0a4e0,0x0d260,0x0ea65,0x0d530,//2020-2029
    0x05aa0,0x076a3,0x096d0,0x04afb,0x04ad0,0x0a4d0,0x1d0b6,0x0d250,0x0d520,0x0dd45,//2030-2039
    0x0b5a0,0x056d0,0x055b2,0x049b0,0x0a577,0x0a4b0,0x0aa50,0x1b255,0x06d20,0x0ada0,//2040-2049
    0x14b63,0x09370,0x049f8,0x04970,0x064b0,0x168a6,0x0ea50,0x06b20,0x1a6c4,0x0aae0,//2050-2059
    0x0a2e0,0x0d2e3,0x0c960,0x0d557,0x0d4a0,0x0da50,0x05d55,0x056a0,0x0a6d0,0x055d4,//2060-2069
    0x052d0,0x0a9b8,0x0a950,0x0b4a0,0x0b6a6,0x0ad50,0x055a0,0x0aba4,0x0a5b0,0x052b0,//2070-2079
    0x0b273,0x06930,0x07337,0x06aa0,0x0ad50,0x14b55,0x04b60,0x0a570,0x054e4,0x0d160,//2080-2089
    0x0e968,0x0d520,0x0daa0,0x16aa6,0x056d0,0x04ae0,0x0a9d4,0x0a2d0,0x0d150,0x0f252,//2090-2099
    0x0d520//2100
  ];

  /**
   * 农历计算基准日期：1900年1月31日为农历1900年正月初一
   * 基于权威万年历数据的最终校准基准日期
   */
  private static readonly baseDate = new Date(1900, 0, 31);

  /**
   * 获取指定年份的农历信息
   */
  static getYearInfo(year: number): number {
    if (year < 1900 || year > 2100) {
      return 0;
    }
    return ComprehensiveLunarDatabase.lunarData[year - 1900];
  }

  /**
   * 获取指定年份的闰月月份
   */
  static getLeapMonth(year: number): number {
    const yearInfo = ComprehensiveLunarDatabase.getYearInfo(year);
    return (yearInfo & 0xf);
  }

  /**
   * 获取指定年份闰月的天数
   */
  static getLeapMonthDays(year: number): number {
    const leapMonth = ComprehensiveLunarDatabase.getLeapMonth(year);
    if (leapMonth === 0) return 0;

    const yearInfo = ComprehensiveLunarDatabase.getYearInfo(year);
    return (yearInfo & 0x10000) ? 30 : 29;
  }

  /**
   * 获取指定年份指定月份的天数
   */
  static getMonthDays(year: number, month: number): number {
    const yearInfo = ComprehensiveLunarDatabase.getYearInfo(year);
    return (yearInfo & (0x10000 >> month)) ? 30 : 29;
  }

  /**
   * 获取指定年份的总天数
   */
  static getYearDays(year: number): number {
    let totalDays = 0;
    const yearInfo = ComprehensiveLunarDatabase.getYearInfo(year);

    // 计算12个月的天数
    for (let month = 1; month <= 12; month++) {
      totalDays += ComprehensiveLunarDatabase.getMonthDays(year, month);
    }

    // 加上闰月天数
    totalDays += ComprehensiveLunarDatabase.getLeapMonthDays(year);

    return totalDays;
  }

  /**
   * 计算从1900年正月初一到指定日期的天数
   */
  static getDaysFromBase(targetDate: Date): number {
    const timeDiff = targetDate.getTime() - ComprehensiveLunarDatabase.baseDate.getTime();
    return Math.floor(timeDiff / (24 * 60 * 60 * 1000));
  }

  /**
   * 检查年份是否支持
   */
  static isSupportedYear(year: number): boolean {
    return year >= 1900 && year <= 2100;
  }

  /**
   * 获取支持的年份范围
   */
  static getSupportedYearRange(): YearRange {
    return {
      min: 1900,
      max: 2100
    } as YearRange;
  }

}

/**
 * 完整农历计算引擎 (1900-2100年)
 */
export class LunarCalendar {
  private static readonly monthNames = [
    '', '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];

  private static readonly dayNames = [
    '', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  private static readonly zodiacNames = [
    '鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'
  ];

  private static readonly ganNames = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
  private static readonly zhiNames = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

  /**
   * 公历转农历（主要方法）
   * @param solarYear 公历年
   * @param solarMonth 公历月（1-12）
   * @param solarDay 公历日
   * @returns 农历日期信息
   */
  static solarToLunar(solarYear: number, solarMonth: number, solarDay: number): LunarDate | null {
    // 检查输入有效性
    if (!ComprehensiveLunarDatabase.isSupportedYear(solarYear) ||
        solarMonth < 1 || solarMonth > 12 ||
        solarDay < 1 || solarDay > 31) {
      return null;
    }

    const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
    const daysFromBase = ComprehensiveLunarDatabase.getDaysFromBase(targetDate);

    if (daysFromBase < 0) {
      return null;
    }

    // 逐年累计天数找到农历年份
    let lunarYear = 1900;
    let totalDays = 0;

    while (lunarYear <= 2100) {
      const yearDays = ComprehensiveLunarDatabase.getYearDays(lunarYear);
      if (totalDays + yearDays > daysFromBase) {
        break;
      }
      totalDays += yearDays;
      lunarYear++;
    }

    // 计算在该农历年内的天数
    const daysInYear = daysFromBase - totalDays;

    // 逐月计算找到农历月日
    return LunarCalendar.calculateLunarMonthDay(lunarYear, daysInYear);
  }

  /**
   * 根据年内天数计算农历月日
   */
  private static calculateLunarMonthDay(lunarYear: number, daysInYear: number): LunarDate {
    let remainingDays = daysInYear;
    let currentMonth = 1;
    let isLeapMonth = false;

    // 逐月扣减天数
    for (let month = 1; month <= 12; month++) {
      // 普通月份
      const monthDays = ComprehensiveLunarDatabase.getMonthDays(lunarYear, month);

      if (remainingDays < monthDays) {
        return LunarCalendar.createLunarDate(lunarYear, month, remainingDays + 1, false);
      }
      remainingDays -= monthDays;

      // 检查闰月
      const leapMonth = ComprehensiveLunarDatabase.getLeapMonth(lunarYear);
      if (leapMonth === month) {
        const leapMonthDays = ComprehensiveLunarDatabase.getLeapMonthDays(lunarYear);
        if (remainingDays < leapMonthDays) {
          return LunarCalendar.createLunarDate(lunarYear, month, remainingDays + 1, true);
        }
        remainingDays -= leapMonthDays;
      }
    }

    // 默认返回腊月最后一天
    const lastMonthDays = ComprehensiveLunarDatabase.getMonthDays(lunarYear, 12);
    return LunarCalendar.createLunarDate(lunarYear, 12, lastMonthDays, false);
  }

  /**
   * 创建农历日期对象
   */
  private static createLunarDate(year: number, month: number, day: number, isLeapMonth: boolean): LunarDate {
    const monthName = isLeapMonth ? `闰${LunarCalendar.monthNames[month]}` : LunarCalendar.monthNames[month];
    const dayName = LunarCalendar.dayNames[day];
    const zodiac = LunarCalendar.zodiacNames[(year - 4) % 12];
    const ganZhi = LunarCalendar.getGanZhi(year);

    return {
      year,
      month,
      day,
      isLeapMonth,
      monthName,
      dayName,
      zodiac,
      ganZhi,
      yearCn: ganZhi,
      monthCn: monthName,
      dayCn: dayName,
      gzYear: ganZhi
    };
  }

  /**
   * 获取干支年
   */
  private static getGanZhi(year: number): string {
    const gan = LunarCalendar.ganNames[(year - 4) % 10];
    const zhi = LunarCalendar.zhiNames[(year - 4) % 12];
    return gan + zhi;
  }

  /**
   * 农历转公历（用于生日计算）
   * @param lunarYear 农历年
   * @param lunarMonth 农历月
   * @param lunarDay 农历日
   * @param isLeapMonth 是否闰月
   * @returns 公历日期
   */
  static lunarToSolar(lunarYear: number, lunarMonth: number, lunarDay: number, isLeapMonth: boolean = false): SolarDate | null {
    if (!ComprehensiveLunarDatabase.isSupportedYear(lunarYear)) {
      return null;
    }

    // 验证农历日期有效性
    if (!LunarCalendar.isValidLunarDate(lunarYear, lunarMonth, lunarDay, isLeapMonth)) {
      return null;
    }

    // 计算从1900年正月初一到目标农历年的总天数
    let totalDays = 0;
    for (let year = 1900; year < lunarYear; year++) {
      totalDays += ComprehensiveLunarDatabase.getYearDays(year);
    }

    // 计算在目标农历年内的天数
    for (let month = 1; month < lunarMonth; month++) {
      totalDays += ComprehensiveLunarDatabase.getMonthDays(lunarYear, month);

      // 如果有闰月且已经过了闰月
      const leapMonth = ComprehensiveLunarDatabase.getLeapMonth(lunarYear);
      if (leapMonth === month) {
        totalDays += ComprehensiveLunarDatabase.getLeapMonthDays(lunarYear);
      }
    }

    // 加上本月的天数
    totalDays += lunarDay - 1;

    // 如果目标日期是闰月
    if (isLeapMonth) {
      totalDays += ComprehensiveLunarDatabase.getMonthDays(lunarYear, lunarMonth);
    }

    // 计算目标公历日期 (使用农历基准日期)
    const baseDate = new Date(1900, 0, 31); // 1900年1月31日
    let targetDate = new Date(baseDate.getTime() + totalDays * 24 * 60 * 60 * 1000);

    return {
      year: targetDate.getFullYear(),
      month: targetDate.getMonth() + 1,
      day: targetDate.getDate()
    };
  }

  /**
   * 获取传统农历节日
   * @param month 农历月
   * @param day 农历日
   * @param isLeapMonth 是否闰月
   * @returns 节日名称，无节日返回空字符串
   */
  static getLunarFestival(month: number, day: number, isLeapMonth: boolean = false): string {
    if (isLeapMonth) {
      return '';
    }

    const festivals: Record<string, string> = {
      '1-1': '春节',
      '1-2': '开年',
      '1-3': '赤狗日',
      '1-5': '破五',
      '1-7': '人日',
      '1-15': '元宵节',
      '2-2': '龙抬头',
      '2-19': '观音诞',
      '3-3': '上巳节',
      '4-8': '佛诞节',
      '5-5': '端午节',
      '6-6': '天贶节',
      '6-19': '观音成道',
      '6-24': '关公诞',
      '7-7': '七夕节',
      '7-15': '中元节',
      '7-30': '地藏诞',
      '8-15': '中秋节',
      '9-9': '重阳节',
      '9-19': '观音出家',
      '10-1': '寒衣节',
      '10-15': '下元节',
      '11-17': '阿弥陀佛诞',
      '12-8': '腊八节',
      '12-23': '小年',
      '12-24': '掸尘节'
    };

    const key = `${month}-${day}`;
    const festival = festivals[key];

    // 特殊处理除夕（腊月最后一天）
    if (month === 12) {
      const lunarYear = new Date().getFullYear();
      const monthDays = ComprehensiveLunarDatabase.getMonthDays(lunarYear, 12);
      if (day === monthDays) {
        return '除夕';
      }
    }

    return festival || '';
  }

  /**
   * 获取公历节日
   * @param month 公历月
   * @param day 公历日
   * @returns 节日名称，无节日返回空字符串
   */
  static getSolarFestival(month: number, day: number): string {
    const festivals: Record<string, string> = {
      '1-1': '元旦',
      '2-14': '情人节',
      '3-8': '妇女节',
      '3-12': '植树节',
      '4-1': '愚人节',
      '4-4': '清明节',
      '4-5': '清明节',
      '4-22': '世界地球日',
      '5-1': '劳动节',
      '5-4': '青年节',
      '5-12': '护士节',
      '6-1': '儿童节',
      '6-5': '世界环境日',
      '7-1': '建党节',
      '8-1': '建军节',
      '9-10': '教师节',
      '10-1': '国庆节',
      '11-11': '光棍节',
      '12-24': '平安夜',
      '12-25': '圣诞节'
    };

    const key = `${month}-${day}`;
    return festivals[key] || '';
  }

  /**
   * 获取二十四节气
   * @param solarYear 公历年
   * @param solarMonth 公历月
   * @param solarDay 公历日
   * @returns 节气名称，无节气返回空字符串
   */
  static getSolarTerm(solarYear: number, solarMonth: number, solarDay: number): string {
    // 简化的二十四节气计算（基于平均日期）
    const solarTerms: Record<string, string> = {
      '1-5': '小寒', '1-20': '大寒',
      '2-4': '立春', '2-19': '雨水',
      '3-5': '惊蛰', '3-20': '春分',
      '4-5': '清明', '4-20': '谷雨',
      '5-5': '立夏', '5-21': '小满',
      '6-6': '芒种', '6-21': '夏至',
      '7-7': '小暑', '7-23': '大暑',
      '8-8': '立秋', '8-23': '处暑',
      '9-8': '白露', '9-23': '秋分',
      '10-8': '寒露', '10-23': '霜降',
      '11-7': '立冬', '11-22': '小雪',
      '12-7': '大雪', '12-22': '冬至'
    };

    const key = `${solarMonth}-${solarDay}`;
    return solarTerms[key] || '';
  }

  /**
   * 格式化农历日期为字符串
   * @param lunarDate 农历日期
   * @returns 格式化的农历日期字符串
   */
  static formatLunarDate(lunarDate: LunarDate): string {
    const festival = LunarCalendar.getLunarFestival(lunarDate.month, lunarDate.day, lunarDate.isLeapMonth);
    if (festival) {
      return festival;
    }

    return `${lunarDate.monthName}${lunarDate.dayName}`;
  }

  /**
   * 检查系统支持的年份范围
   */
  static getSupportedYearRange(): YearRange {
    return ComprehensiveLunarDatabase.getSupportedYearRange();
  }

  /**
   * 验证农历日期是否有效
   * @param year 农历年
   * @param month 农历月
   * @param day 农历日
   * @param isLeapMonth 是否闰月
   * @returns 是否有效
   */
  static isValidLunarDate(year: number, month: number, day: number, isLeapMonth: boolean = false): boolean {
    if (!ComprehensiveLunarDatabase.isSupportedYear(year)) {
      return false;
    }

    if (month < 1 || month > 12) {
      return false;
    }

    // 检查闰月
    const leapMonth = ComprehensiveLunarDatabase.getLeapMonth(year);
    if (isLeapMonth && leapMonth !== month) {
      return false;
    }

    // 检查日期范围
    const maxDays = isLeapMonth
      ? ComprehensiveLunarDatabase.getLeapMonthDays(year)
      : ComprehensiveLunarDatabase.getMonthDays(year, month);

    return day >= 1 && day <= maxDays;
  }

  /**
   * 验证转换准确性 - 春节验证
   * @param year 公历年份
   * @returns 验证结果
   */
  static validateSpringFestival(year: number): ValidationResult {
    try {
      // 农历正月初一转公历
      const springFestivalSolar = LunarCalendar.lunarToSolar(year, 1, 1, false);
      if (!springFestivalSolar) {
        return { isValid: false, message: `${year}年春节转换失败` } as ValidationResult;
      }

      // 公历日期转回农历验证
      const lunarDate = LunarCalendar.solarToLunar(
        springFestivalSolar.year,
        springFestivalSolar.month,
        springFestivalSolar.day
      );

      if (!lunarDate) {
        return {
          isValid: false,
          solarDate: springFestivalSolar,
          message: `${year}年春节公历转农历失败`
        } as ValidationResult;
      }

      const isValid = lunarDate.month === 1 && lunarDate.day === 1 && !lunarDate.isLeapMonth;

      return {
        isValid,
        solarDate: springFestivalSolar,
        lunarDate,
        message: isValid
          ? `${year}年春节：公历${springFestivalSolar.month}月${springFestivalSolar.day}日，转换正确`
          : `${year}年春节转换错误：农历${lunarDate.month}月${lunarDate.day}日${lunarDate.isLeapMonth ? '(闰)' : ''}`
      } as ValidationResult;
    } catch (error) {
      return { isValid: false, message: `${year}年春节验证异常：${error}` } as ValidationResult;
    }
  }

  /**
   * 验证今天的农历公历对应关系
   * @returns 验证结果
   */
  static validateToday(): TodayValidationResult {
    try {
      const today = new Date();
      const solarDate: SolarDate = {
        year: today.getFullYear(),
        month: today.getMonth() + 1,
        day: today.getDate()
      };

      // 公历转农历
      const lunarDate = LunarCalendar.solarToLunar(solarDate.year, solarDate.month, solarDate.day);
      if (!lunarDate) {
        return {
          isValid: false,
          solarDate,
          message: `今天（${solarDate.year}-${solarDate.month}-${solarDate.day}）转农历失败`
        } as TodayValidationResult;
      }

      // 农历转回公历验证
      const backConvertedSolar = LunarCalendar.lunarToSolar(
        lunarDate.year,
        lunarDate.month,
        lunarDate.day,
        lunarDate.isLeapMonth
      );

      if (!backConvertedSolar) {
        return {
          isValid: false,
          solarDate,
          lunarDate,
          message: `农历${lunarDate.yearCn}年${lunarDate.monthCn}${lunarDate.dayCn}转公历失败`
        } as TodayValidationResult;
      }

      const isValid =
        backConvertedSolar.year === solarDate.year &&
        backConvertedSolar.month === solarDate.month &&
        backConvertedSolar.day === solarDate.day;

      return {
        isValid,
        solarDate,
        lunarDate,
        backConvertedSolar,
        message: isValid
          ? `今天：公历${solarDate.year}年${solarDate.month}月${solarDate.day}日，农历${lunarDate.yearCn}年${lunarDate.monthCn}${lunarDate.dayCn}，转换正确`
          : `转换错误：农历转回公历为${backConvertedSolar.year}-${backConvertedSolar.month}-${backConvertedSolar.day}`
      } as TodayValidationResult;
    } catch (error) {
      const today = new Date();
      return {
        isValid: false,
        solarDate: {
          year: today.getFullYear(),
          month: today.getMonth() + 1,
          day: today.getDate()
        },
        message: `今天验证异常：${error}`
      } as TodayValidationResult;
    }
  }

  /**
   * 获取指定年份的春节日期
   * @param year 农历年份
   * @returns 春节的公历日期
   */
  static getSpringFestivalDate(year: number): SolarDate | null {
    return LunarCalendar.lunarToSolar(year, 1, 1, false);
  }
}
