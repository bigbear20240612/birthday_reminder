/**
 * 农历服务
 * 提供农历相关的业务逻辑和数据处理
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LunarUtils } from '../../common/utils/LunarUtils';
import { DateUtils } from '../../common/utils/DateUtils';
import { PreferencesService } from '../storage/PreferencesService';
import { OnlineLunarService } from './OnlineLunarService';
import { LogConstants, BusinessConstants } from '../../common/constants/AppConstants';

// 农历节日接口定义
interface InternalLunarHoliday {
  name: string;
  month: number;
  day: number;
  description: string;
}

// 农历年份信息接口
interface LunarYearInfo {
  year: number;
  yearName: string;
  zodiac: string;
  ganzhi: string;
  isLeapYear: boolean;
  leapMonth: number;
}

export interface LunarDate {
  year: number;
  month: number;
  day: number;
  leapMonth: boolean;
  yearName: string;
  monthName: string;
  dayName: string;
  zodiac: string;
  ganzhi: string;
}

export interface LunarBirthdayInfo {
  originalDate: string;
  currentYearDate: string | null;
  nextYearDate: string | null;
  daysUntilBirthday: number;
  age: number;
}

export interface LunarHoliday {
  name: string;
  lunarDate: string;
  solarDate: string;
  description: string;
  isTraditional: boolean;
}

export interface LunarCalendarMonth {
  year: number;
  month: number;
  isLeapMonth: boolean;
  monthName: string;
  days: LunarCalendarDay[];
  totalDays: number;
}

export interface LunarCalendarDay {
  lunarYear: number;
  lunarMonth: number;
  lunarDay: number;
  lunarDayName: string;
  solarDate: string;
  isToday: boolean;
  isLeapMonth: boolean;
  holiday?: string;
  solarTerms?: string;
}

export interface SolarTerm {
  name: string;
  date: string;
  lunarDate: string;
  description: string;
}

// 闰月信息接口
export interface LeapMonthInfo {
  month: number;
  days: number;
}

export class LunarService {
  private static instance: LunarService;
  private preferencesService: PreferencesService;
  private onlineLunarService: OnlineLunarService;
  private useOnlineData: boolean = false; // 默认使用本地数据，确保准确性

  // 农历节日定义
  private static readonly LUNAR_HOLIDAYS: InternalLunarHoliday[] = [
    { name: '春节', month: 1, day: 1, description: '农历新年，中华民族最重要的传统节日' },
    { name: '元宵节', month: 1, day: 15, description: '正月十五元宵节，赏花灯、吃汤圆' },
    { name: '龙抬头', month: 2, day: 2, description: '二月二龙抬头，理发吉日' },
    { name: '上巳节', month: 3, day: 3, description: '三月三上巳节，古代情人节' },
    { name: '端午节', month: 5, day: 5, description: '五月五端午节，纪念屈原' },
    { name: '七夕节', month: 7, day: 7, description: '七月七七夕节，中国情人节' },
    { name: '中元节', month: 7, day: 15, description: '七月十五中元节，祭祖节日' },
    { name: '中秋节', month: 8, day: 15, description: '八月十五中秋节，团圆之节' },
    { name: '重阳节', month: 9, day: 9, description: '九月九重阳节，登高赏菊' },
    { name: '寒衣节', month: 10, day: 1, description: '十月一寒衣节，祭祖送寒衣' },
    { name: '下元节', month: 10, day: 15, description: '十月十五下元节，祈福消灾' },
    { name: '腊八节', month: 12, day: 8, description: '腊月初八腊八节，喝腊八粥' },
    { name: '小年', month: 12, day: 23, description: '腊月二十三小年，祭灶神' },
    { name: '除夕', month: 12, day: 30, description: '腊月三十除夕，守岁迎新' }
  ];

  // 二十四节气
  private static readonly SOLAR_TERMS = [
    '立春', '雨水', '惊蛰', '春分', '清明', '谷雨',
    '立夏', '小满', '芒种', '夏至', '小暑', '大暑',
    '立秋', '处暑', '白露', '秋分', '寒露', '霜降',
    '立冬', '小雪', '大雪', '冬至', '小寒', '大寒'
  ];

  private constructor() {
    this.preferencesService = PreferencesService.getInstance();
    this.onlineLunarService = OnlineLunarService.getInstance();
  }

  /**
   * 获取单例实例
   */
  static getInstance(): LunarService {
    if (!LunarService.instance) {
      LunarService.instance = new LunarService();
    }
    return LunarService.instance;
  }

  /**
   * 公历转农历
   * @param solarDate 公历日期（YYYY-MM-DD格式）
   * @returns 农历日期信息
   */
  async solarToLunar(solarDate: string): Promise<LunarDate | null> {
    try {
      // 优先使用联网数据
      if (this.useOnlineData) {
        const onlineLunar = await this.onlineLunarService.solarToLunarOnline(solarDate);
        if (onlineLunar) {
          // 转换为标准LunarDate格式
          return {
            year: onlineLunar.lunarYear,
            month: onlineLunar.lunarMonth,
            day: onlineLunar.lunarDay,
            leapMonth: onlineLunar.isLeapMonth,
            yearName: onlineLunar.ganzhi,
            monthName: this.getMonthName(onlineLunar.lunarMonth, onlineLunar.isLeapMonth),
            dayName: this.getDayName(onlineLunar.lunarDay),
            zodiac: onlineLunar.zodiac,
            ganzhi: onlineLunar.ganzhi
          };
        }
      }
      
      // 联网失败时使用本地计算
      const lunarInfo = LunarUtils.solarToLunar(solarDate);
      return lunarInfo;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to convert solar to lunar: ${error}`);
      return null;
    }
  }

  /**
   * 农历转公历
   * @param lunarYear 农历年份
   * @param lunarMonth 农历月份
   * @param lunarDay 农历日期
   * @param isLeapMonth 是否闰月
   * @returns 公历日期（YYYY-MM-DD格式）
   */
  async lunarToSolar(lunarYear: number, lunarMonth: number, lunarDay: number, isLeapMonth: boolean = false): Promise<string | null> {
    try {
      return LunarUtils.lunarToSolar(lunarYear, lunarMonth, lunarDay, isLeapMonth);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to convert lunar to solar: ${error}`);
      return null;
    }
  }

  /**
   * 获取当前农历日期
   * @returns 当前农历日期信息
   */
  async getCurrentLunarDate(): Promise<LunarDate | null> {
    try {
      const today = DateUtils.formatDate(new Date());
      return await this.solarToLunar(today);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get current lunar date: ${error}`);
      return null;
    }
  }

  /**
   * 计算农历生日信息
   * @param birthYear 出生年份（农历）
   * @param birthMonth 出生月份（农历）
   * @param birthDay 出生日期（农历）
   * @param isLeapMonth 是否闰月
   * @returns 农历生日信息
   */
  async calculateLunarBirthdayInfo(
    birthYear: number,
    birthMonth: number,
    birthDay: number,
    isLeapMonth: boolean
  ): Promise<LunarBirthdayInfo | null> {
    try {
      const currentYear = new Date().getFullYear();
      const nextYear = currentYear + 1;

      // 获取今年的农历生日对应公历日期
      const currentYearDate = LunarUtils.getLunarBirthdaySolarDate(
        birthYear,
        birthMonth,
        birthDay,
        isLeapMonth,
        currentYear
      );

      // 获取明年的农历生日对应公历日期
      const nextYearDate = LunarUtils.getLunarBirthdaySolarDate(
        birthYear,
        birthMonth,
        birthDay,
        isLeapMonth,
        nextYear
      );

      // 计算距离生日的天数
      let daysUntilBirthday = 365; // 默认值
      let targetBirthdayDate = currentYearDate;

      if (currentYearDate) {
        const today = new Date();
        const birthday = new Date(currentYearDate);
        
        if (birthday >= today) {
          // 今年生日还未过
          daysUntilBirthday = DateUtils.getDaysBetween(today, birthday);
        } else if (nextYearDate) {
          // 今年生日已过，计算到明年生日的天数
          const nextBirthday = new Date(nextYearDate);
          daysUntilBirthday = DateUtils.getDaysBetween(today, nextBirthday);
          targetBirthdayDate = nextYearDate;
        }
      }

      // 计算年龄（按农历计算）
      const currentLunar = await this.getCurrentLunarDate();
      let age = 0;
      if (currentLunar) {
        age = currentLunar.year - birthYear;
        // 如果今年的农历生日还未到，年龄减1
        if (currentLunar.month < birthMonth || 
            (currentLunar.month === birthMonth && currentLunar.day < birthDay)) {
          age--;
        }
      }

      // 原始生日的公历日期
      const originalSolarDate = LunarUtils.lunarToSolar(birthYear, birthMonth, birthDay, isLeapMonth);

      return {
        originalDate: originalSolarDate || '',
        currentYearDate,
        nextYearDate,
        daysUntilBirthday,
        age: Math.max(0, age)
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to calculate lunar birthday info: ${error}`);
      return null;
    }
  }

  /**
   * 获取农历节日
   * @param year 年份（公历）
   * @returns 该年的农历节日列表
   */
  async getLunarHolidays(year: number): Promise<LunarHoliday[]> {
    try {
      const holidays: LunarHoliday[] = [];

      for (const holiday of LunarService.LUNAR_HOLIDAYS) {
        // 处理除夕特殊情况（腊月二十九或三十）
        let targetDay = holiday.day;
        if (holiday.name === '除夕') {
          // 检查腊月是大月还是小月
          const monthDays = LunarUtils.getLunarMonthDays(year, 12, false);
          targetDay = monthDays; // 腊月的最后一天
        }

        const solarDate = await this.lunarToSolar(year, holiday.month, targetDay);
        if (solarDate) {
          // 检查日期是否在指定年份内
          const solarYear = new Date(solarDate).getFullYear();
          if (solarYear === year) {
            holidays.push({
              name: holiday.name,
              lunarDate: `${year}-${holiday.month.toString().padStart(2, '0')}-${targetDay.toString().padStart(2, '0')}`,
              solarDate,
              description: holiday.description,
              isTraditional: true
            });
          }
        }
      }

      // 按公历日期排序
      holidays.sort((a, b) => a.solarDate.localeCompare(b.solarDate));

      return holidays;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get lunar holidays: ${error}`);
      return [];
    }
  }

  /**
   * 获取农历月历
   * @param year 农历年份
   * @param month 农历月份
   * @param isLeapMonth 是否闰月
   * @returns 农历月历信息
   */
  async getLunarCalendarMonth(year: number, month: number, isLeapMonth: boolean = false): Promise<LunarCalendarMonth | null> {
    try {
      const monthDays = LunarUtils.getLunarMonthDays(year, month, isLeapMonth);
      const monthName = LunarUtils.getMonthName(month, isLeapMonth);
      const days: LunarCalendarDay[] = [];
      const today = DateUtils.formatDate(new Date());

      for (let day = 1; day <= monthDays; day++) {
        const solarDate = await this.lunarToSolar(year, month, day, isLeapMonth);
        if (solarDate) {
          const lunarDayName = LunarUtils.getDayName(day);
          
          // 检查是否有节日
          const holiday = this.getLunarHolidayName(month, day);
          
          // 检查是否有节气（简化实现）
          const solarTerms = this.getSolarTermsName(solarDate);

          days.push({
            lunarYear: year,
            lunarMonth: month,
            lunarDay: day,
            lunarDayName,
            solarDate,
            isToday: solarDate === today,
            isLeapMonth,
            holiday,
            solarTerms
          });
        }
      }

      return {
        year,
        month,
        isLeapMonth,
        monthName,
        days,
        totalDays: monthDays
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get lunar calendar month: ${error}`);
      return null;
    }
  }

  /**
   * 获取生肖信息
   * @param year 农历年份
   * @returns 生肖名称
   */
  getZodiac(year: number): string {
    return LunarUtils.getZodiac(year);
  }

  /**
   * 获取干支纪年
   * @param year 农历年份
   * @returns 干支
   */
  getGanZhi(year: number): string {
    return LunarUtils.getGanZhi(year);
  }

  /**
   * 设置是否使用联网数据
   * @param useOnline 是否使用联网数据
   */
  setUseOnlineData(useOnline: boolean): void {
    this.useOnlineData = useOnline;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Online lunar data ${useOnline ? 'enabled' : 'disabled'}`);
  }

  /**
   * 检查网络连接是否可用
   */
  async isNetworkAvailable(): Promise<boolean> {
    return await this.onlineLunarService.isNetworkAvailable();
  }

  /**
   * 预加载农历数据
   * @param year 年份
   */
  async preloadLunarData(year: number): Promise<void> {
    if (this.useOnlineData) {
      await this.onlineLunarService.preloadLunarData(year);
    }
  }

  /**
   * 获取闰月信息（联网版本）
   * @param year 年份
   * @returns 闰月信息
   */
  async getLeapMonthInfo(year: number): Promise<LeapMonthInfo | null> {
    if (this.useOnlineData) {
      const yearInfo = await this.onlineLunarService.getLunarYearInfo(year);
      if (yearInfo && yearInfo.leapMonth > 0) {
        return { 
          month: yearInfo.leapMonth, 
          days: yearInfo.leapMonthDays || 30 
        };
      }
      return null;
    }
    
    // 使用本地数据
    const leapMonth = LunarUtils.getLunarLeapMonth(year);
    if (leapMonth > 0) {
      const days = LunarUtils.getLunarMonthDays(year, leapMonth, true);
      return { month: leapMonth, days };
    }
    return null;
  }

  /**
   * 获取节气信息（联网版本）
   * @param year 年份
   * @returns 节气信息列表
   */
  async getSolarTermsInfo(year: number): Promise<SolarTerm[]> {
    if (this.useOnlineData) {
      const onlineTerms = await this.onlineLunarService.getSolarTerms(year);
      if (onlineTerms) {
        const result: SolarTerm[] = [];
        for (const term of onlineTerms) {
          result.push({
            name: term.name,
            date: term.date,
            lunarDate: '', // 联网API可能不提供农历日期
            description: term.description
          });
        }
        return result;
      }
    }
    
    // 使用本地简化数据
    return this.getLocalSolarTerms(year);
  }

  /**
   * 清除缓存
   */
  clearCache(): void {
    this.onlineLunarService.clearCache();
  }

  /**
   * 获取本地简化节气数据
   * @param year 年份
   * @returns 节气信息列表
   */
  private getLocalSolarTerms(year: number): SolarTerm[] {
    const terms: SolarTerm[] = [];
    const solarTermsList = [
      '立春', '雨水', '惊蛰', '春分', '清明', '谷雨',
      '立夏', '小满', '芒种', '夏至', '小暑', '大暑',
      '立秋', '处暑', '白露', '秋分', '寒露', '霜降',
      '立冬', '小雪', '大雪', '冬至', '小寒', '大寒'
    ];

    // 简化的节气日期计算（实际日期会有小幅变动）
    const termDates = [
      `${year}-02-04`, `${year}-02-19`, `${year}-03-06`, `${year}-03-21`, `${year}-04-05`, `${year}-04-20`,
      `${year}-05-06`, `${year}-05-21`, `${year}-06-06`, `${year}-06-21`, `${year}-07-07`, `${year}-07-23`,
      `${year}-08-08`, `${year}-08-23`, `${year}-09-08`, `${year}-09-23`, `${year}-10-08`, `${year}-10-23`,
      `${year}-11-08`, `${year}-11-22`, `${year}-12-07`, `${year}-12-22`, `${year + 1}-01-06`, `${year + 1}-01-20`
    ];

    for (let i = 0; i < solarTermsList.length; i++) {
      terms.push({
        name: solarTermsList[i],
        date: termDates[i],
        lunarDate: '',
        description: `${solarTermsList[i]}，二十四节气之一`
      });
    }

    return terms;
  }

  /**
   * 判断是否为农历闰年
   * @param year 农历年份
   * @returns 是否为闰年
   */
  isLunarLeapYear(year: number): boolean {
    return LunarUtils.isLunarLeapYear(year);
  }

  /**
   * 获取农历闰月
   * @param year 农历年份
   * @returns 闰月月份，0表示无闰月
   */
  getLunarLeapMonth(year: number): number {
    return LunarUtils.getLunarLeapMonth(year);
  }

  /**
   * 格式化农历日期
   * @param year 农历年份
   * @param month 农历月份
   * @param day 农历日期
   * @param isLeapMonth 是否闰月
   * @param format 格式（short | long）
   * @returns 格式化后的农历日期字符串
   */
  formatLunarDate(year: number, month: number, day: number, isLeapMonth: boolean = false, format: 'short' | 'long' = 'short'): string {
    return LunarUtils.formatLunarDate({
      year,
      month,
      day,
      leapMonth: isLeapMonth
    } as LunarDate, format);
  }

  /**
   * 获取年份信息（包含生肖、干支等）
   * @param year 农历年份
   * @returns 年份信息
   */
  getYearInfo(year: number): LunarYearInfo {
    return {
      year,
      yearName: LunarUtils.getYearName(year),
      zodiac: LunarUtils.getZodiac(year),
      ganzhi: LunarUtils.getGanZhi(year),
      isLeapYear: LunarUtils.isLunarLeapYear(year),
      leapMonth: LunarUtils.getLunarLeapMonth(year)
    } as LunarYearInfo;
  }

  /**
   * 搜索农历日期
   * @param keyword 关键词（支持干支、生肖等）
   * @param startYear 开始年份
   * @param endYear 结束年份
   * @returns 匹配的年份列表
   */
  searchLunarYears(keyword: string, startYear: number = 1900, endYear: number = 2100): number[] {
    const matchedYears: number[] = [];
    
    for (let year = startYear; year <= endYear; year++) {
      const yearInfo = this.getYearInfo(year);
      
      if (yearInfo.yearName.includes(keyword) ||
          yearInfo.zodiac.includes(keyword) ||
          yearInfo.ganzhi.includes(keyword)) {
        matchedYears.push(year);
      }
    }
    
    return matchedYears;
  }

  /**
   * 验证农历日期
   * @param year 农历年份
   * @param month 农历月份
   * @param day 农历日期
   * @param isLeapMonth 是否闰月
   * @returns 是否有效
   */
  validateLunarDate(year: number, month: number, day: number, isLeapMonth: boolean = false): boolean {
    try {
      // 检查年份范围
      if (year < 1900 || year > 2100) {
        return false;
      }

      // 检查月份范围
      if (month < 1 || month > 12) {
        return false;
      }

      // 检查是否为有效的闰月
      if (isLeapMonth) {
        const leapMonth = LunarUtils.getLunarLeapMonth(year);
        if (leapMonth !== month) {
          return false;
        }
      }

      // 检查日期范围
      const monthDays = LunarUtils.getLunarMonthDays(year, month, isLeapMonth);
      if (day < 1 || day > monthDays) {
        return false;
      }

      // 尝试转换为公历，验证转换是否成功
      const solarDate = LunarUtils.lunarToSolar(year, month, day, isLeapMonth);
      return solarDate !== null;
    } catch (error) {
      return false;
    }
  }

  /**
   * 获取月份名称
   */
  private getMonthName(month: number, isLeapMonth: boolean): string {
    return LunarUtils.getMonthName(month, isLeapMonth);
  }

  /**
   * 获取日期名称
   */
  private getDayName(day: number): string {
    return LunarUtils.getDayName(day);
  }

  // 私有辅助方法

  /**
   * 获取农历节日名称
   * @param month 农历月份
   * @param day 农历日期
   * @returns 节日名称（如果有）
   */
  private getLunarHolidayName(month: number, day: number): string | undefined {
    const holiday = LunarService.LUNAR_HOLIDAYS.find((h: InternalLunarHoliday) => h.month === month && h.day === day);
    return holiday?.name;
  }

  /**
   * 获取节气名称（简化实现）
   * @param solarDate 公历日期
   * @returns 节气名称（如果有）
   */
  private getSolarTermsName(solarDate: string): string | undefined {
    // 这里提供简化的节气判断
    // 实际应用中需要更精确的节气计算算法
    const date = new Date(solarDate);
    const month = date.getMonth() + 1;
    const dayOfMonth = date.getDate();

    // 简化的节气日期映射（实际日期会有小幅变动）
    const key = `${month}-${dayOfMonth}`;
    
    // 使用switch语句避免indexed signatures
    switch (key) {
      case '2-4': return '立春';
      case '2-19': return '雨水';
      case '3-6': return '惊蛰';
      case '3-21': return '春分';
      case '4-5': return '清明';
      case '4-20': return '谷雨';
      case '5-6': return '立夏';
      case '5-21': return '小满';
      case '6-6': return '芒种';
      case '6-21': return '夏至';
      case '7-7': return '小暑';
      case '7-23': return '大暑';
      case '8-8': return '立秋';
      case '8-23': return '处暑';
      case '9-8': return '白露';
      case '9-23': return '秋分';
      case '10-8': return '寒露';
      case '10-23': return '霜降';
      case '11-8': return '立冬';
      case '11-22': return '小雪';
      case '12-7': return '大雪';
      case '12-22': return '冬至';
      case '1-6': return '小寒';
      case '1-20': return '大寒';
      default: return undefined;
    }
  }
}