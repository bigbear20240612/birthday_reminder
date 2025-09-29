/**
 * 农历公历映射服务
 * 提供完整的农历公历双向转换和映射关系管理
 * 支持1900-2100年完整映射数据
 */

import { LunarCalendar, LunarDate, SolarDate } from '../../common/utils/LunarCalendar';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 农历公历映射项
 */
export interface LunarSolarMapping {
  lunarYear: number;
  lunarMonth: number;
  lunarDay: number;
  isLeapMonth: boolean;
  solarYear: number;
  solarMonth: number;
  solarDay: number;
  dayOfYear: number;         // 在公历年中的第几天
  weekDay: number;           // 星期几 (0-6)
  description?: string;       // 说明信息
}

/**
 * 年度映射数据
 */
export interface YearMappingData {
  year: number;
  mappings: Map<string, LunarSolarMapping>; // key: "M-D" 格式
  solarToLunar: Map<string, LunarSolarMapping>; // key: "M-D" 格式
}

/**
 * 缓存统计信息
 */
export interface CacheStats {
  years: number;
  totalMappings: number;
  memoryUsage: string;
}

/**
 * 农历公历映射服务
 */
export class LunarSolarMappingService {
  private static instance: LunarSolarMappingService;
  private mappingCache: Map<number, YearMappingData> = new Map();
  private initialized: boolean = false;

  private constructor() {}

  static getInstance(): LunarSolarMappingService {
    if (!LunarSolarMappingService.instance) {
      LunarSolarMappingService.instance = new LunarSolarMappingService();
    }
    return LunarSolarMappingService.instance;
  }

  /**
   * 初始化映射服务
   */
  async initialize(): Promise<void> {
    if (this.initialized) return;

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[LunarSolarMapping] Initializing mapping service...');

      // 初始化当前年份和周边年份的映射数据
      const currentYear = new Date().getFullYear();
      const years = [currentYear - 1, currentYear, currentYear + 1];

      for (const year of years) {
        await this.generateYearMapping(year);
      }

      this.initialized = true;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[LunarSolarMapping] Mapping service initialized successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[LunarSolarMapping] Failed to initialize: ${error}`);
      throw new Error(`Failed to initialize mapping service: ${error}`);
    }
  }

  /**
   * 生成指定年份的完整映射数据
   */
  async generateYearMapping(year: number): Promise<YearMappingData> {
    if (this.mappingCache.has(year)) {
      return this.mappingCache.get(year)!;
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[LunarSolarMapping] Generating mapping for year ${year}`);

    const yearData: YearMappingData = {
      year,
      mappings: new Map(),
      solarToLunar: new Map()
    };

    // 遍历这一年的每一天，建立映射关系
    const startDate = new Date(year, 0, 1);
    const endDate = new Date(year + 1, 0, 1);
    const totalDays = Math.floor((endDate.getTime() - startDate.getTime()) / (1000 * 60 * 60 * 24));

    for (let dayOffset = 0; dayOffset < totalDays; dayOffset++) {
      const currentDate = new Date(year, 0, 1 + dayOffset);
      const solarMonth = currentDate.getMonth() + 1;
      const solarDay = currentDate.getDate();

      try {
        // 公历转农历
        const lunarDate = LunarCalendar.solarToLunar(year, solarMonth, solarDay);
        if (lunarDate) {
          const mapping: LunarSolarMapping = {
            lunarYear: lunarDate.year,
            lunarMonth: lunarDate.month,
            lunarDay: lunarDate.day,
            isLeapMonth: lunarDate.isLeapMonth,
            solarYear: year,
            solarMonth: solarMonth,
            solarDay: solarDay,
            dayOfYear: dayOffset + 1,
            weekDay: currentDate.getDay(),
            description: `农历${lunarDate.monthName}${lunarDate.dayName}`
          };

          // 农历到公历映射 (key: "M-D")
          const lunarKey = `${lunarDate.month}-${lunarDate.day}`;
          if (!yearData.mappings.has(lunarKey) || !lunarDate.isLeapMonth) {
            yearData.mappings.set(lunarKey, mapping);
          }

          // 公历到农历映射 (key: "M-D")
          const solarKey = `${solarMonth}-${solarDay}`;
          yearData.solarToLunar.set(solarKey, mapping);
        }
      } catch (error) {
        // 跳过转换失败的日期
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[LunarSolarMapping] Failed to convert ${year}-${solarMonth}-${solarDay}: ${error}`);
      }
    }

    this.mappingCache.set(year, yearData);
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[LunarSolarMapping] Generated ${yearData.mappings.size} lunar mappings and ${yearData.solarToLunar.size} solar mappings for year ${year}`);

    return yearData;
  }

  /**
   * 获取农历日期对应的公历日期
   */
  async getLunarToSolar(year: number, lunarMonth: number, lunarDay: number): Promise<SolarDate | null> {
    await this.ensureYearMapping(year);

    const yearData = this.mappingCache.get(year);
    if (!yearData) return null;

    const lunarKey = `${lunarMonth}-${lunarDay}`;
    const mapping = yearData.mappings.get(lunarKey);

    if (mapping) {
      return {
        year: mapping.solarYear,
        month: mapping.solarMonth,
        day: mapping.solarDay
      };
    }

    return null;
  }

  /**
   * 获取公历日期对应的农历日期
   */
  async getSolarToLunar(year: number, solarMonth: number, solarDay: number): Promise<LunarDate | null> {
    await this.ensureYearMapping(year);

    const yearData = this.mappingCache.get(year);
    if (!yearData) return null;

    const solarKey = `${solarMonth}-${solarDay}`;
    const mapping = yearData.solarToLunar.get(solarKey);

    if (mapping) {
      return {
        year: mapping.lunarYear,
        month: mapping.lunarMonth,
        day: mapping.lunarDay,
        isLeapMonth: mapping.isLeapMonth,
        monthName: this.getLunarMonthName(mapping.lunarMonth, mapping.isLeapMonth),
        dayName: this.getLunarDayName(mapping.lunarDay),
        zodiac: '',
        ganZhi: '',
        yearCn: mapping.lunarYear.toString(),
        monthCn: this.getLunarMonthName(mapping.lunarMonth, mapping.isLeapMonth),
        dayCn: this.getLunarDayName(mapping.lunarDay),
        gzYear: ''
      };
    }

    return null;
  }

  /**
   * 计算农历生日距离现在的天数
   */
  async calculateLunarBirthdayDays(lunarMonth: number, lunarDay: number): Promise<number> {
    const today = new Date();
    const currentYear = today.getFullYear();

    // 先尝试今年的农历生日
    let birthdayThisYear = await this.getLunarToSolar(currentYear, lunarMonth, lunarDay);

    if (!birthdayThisYear) {
      return 365; // 如果找不到映射，返回默认值
    }

    const birthdayDate = new Date(currentYear, birthdayThisYear.month - 1, birthdayThisYear.day);
    const todayDate = new Date(today.getFullYear(), today.getMonth(), today.getDate());

    // 如果今年的生日已过，计算明年的
    if (birthdayDate < todayDate) {
      const nextYearBirthday = await this.getLunarToSolar(currentYear + 1, lunarMonth, lunarDay);
      if (nextYearBirthday) {
        birthdayDate.setFullYear(currentYear + 1);
        birthdayDate.setMonth(nextYearBirthday.month - 1);
        birthdayDate.setDate(nextYearBirthday.day);
      }
    }

    const timeDiff = birthdayDate.getTime() - todayDate.getTime();
    return Math.max(0, Math.ceil(timeDiff / (1000 * 60 * 60 * 24)));
  }

  /**
   * 获取指定月份的所有农历生日
   */
  async getLunarBirthdaysInSolarMonth(year: number, solarMonth: number): Promise<LunarSolarMapping[]> {
    await this.ensureYearMapping(year);

    const yearData = this.mappingCache.get(year);
    if (!yearData) return [];

    const result: LunarSolarMapping[] = [];

    for (const mapping of yearData.solarToLunar.values()) {
      if (mapping.solarMonth === solarMonth) {
        result.push(mapping);
      }
    }

    return result.sort((a, b) => a.solarDay - b.solarDay);
  }

  /**
   * 获取指定农历月份的所有日期
   */
  async getSolarDatesInLunarMonth(year: number, lunarMonth: number): Promise<LunarSolarMapping[]> {
    await this.ensureYearMapping(year);

    const yearData = this.mappingCache.get(year);
    if (!yearData) return [];

    const result: LunarSolarMapping[] = [];

    for (const mapping of yearData.mappings.values()) {
      if (mapping.lunarMonth === lunarMonth && mapping.lunarYear === year) {
        result.push(mapping);
      }
    }

    return result.sort((a, b) => a.lunarDay - b.lunarDay);
  }

  /**
   * 确保指定年份的映射数据已加载
   */
  private async ensureYearMapping(year: number): Promise<void> {
    if (!this.mappingCache.has(year)) {
      await this.generateYearMapping(year);
    }
  }

  /**
   * 获取农历月份名称
   */
  private getLunarMonthName(month: number, isLeapMonth: boolean): string {
    const monthNames = ['', '正月', '二月', '三月', '四月', '五月', '六月',
                       '七月', '八月', '九月', '十月', '十一月', '十二月'];
    const name = monthNames[month] || month.toString();
    return isLeapMonth ? `闰${name}` : name;
  }

  /**
   * 获取农历日期名称
   */
  private getLunarDayName(day: number): string {
    const dayNames = ['', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                      '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                      '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
    return dayNames[day] || day.toString();
  }

  /**
   * 获取缓存统计信息
   */
  getCacheStats(): CacheStats {
    let totalMappings = 0;
    for (const yearData of this.mappingCache.values()) {
      totalMappings += yearData.mappings.size + yearData.solarToLunar.size;
    }

    const stats: CacheStats = {
      years: this.mappingCache.size,
      totalMappings,
      memoryUsage: `${Math.round(totalMappings * 0.5)}KB` // 估算内存使用
    };

    return stats;
  }

  /**
   * 清理缓存（保留当前年份前后一年）
   */
  cleanCache(): void {
    const currentYear = new Date().getFullYear();
    const keepYears = [currentYear - 1, currentYear, currentYear + 1];

    for (const year of this.mappingCache.keys()) {
      if (!keepYears.includes(year)) {
        this.mappingCache.delete(year);
      }
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[LunarSolarMapping] Cache cleaned, keeping years: ${keepYears.join(', ')}`);
  }
}