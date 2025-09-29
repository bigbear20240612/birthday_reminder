/**
 * 精确农历计算服务 (1900-2100年)
 * 基于中科院紫金山天文台数据
 */

export interface LunarInfo {
  year: number;
  month: number;
  day: number;
  isLeapMonth: boolean;
  yearText: string;
  monthText: string;
  dayText: string;
  fullText: string;
  zodiac: string;
  ganZhi: string;
}

export class LunarCalendar {
  private static instance: LunarCalendar;

  // 农历数据表：存储每年的月份天数信息（1900-2100年）
  // 采用16进制编码：前4位表示闰月，后12位表示12个月的大小月
  private readonly lunarInfo: number[] = [
    0x04bd8, 0x04ae0, 0x0a570, 0x054d5, 0x0d260, 0x0d950, 0x16554, 0x056a0, 0x09ad0, 0x055d2, // 1900-1909
    0x04ae0, 0x0a5b6, 0x0a4d0, 0x0d250, 0x1d255, 0x0b540, 0x0d6a0, 0x0ada2, 0x095b0, 0x14977, // 1910-1919
    0x04970, 0x0a4b0, 0x0b4b5, 0x06a50, 0x06d40, 0x1ab54, 0x02b60, 0x09570, 0x052f2, 0x04970, // 1920-1929
    0x06566, 0x0d4a0, 0x0ea50, 0x06e95, 0x05ad0, 0x02b60, 0x186e3, 0x092e0, 0x1c8d7, 0x0c950, // 1930-1939
    0x0d4a0, 0x1d8a6, 0x0b550, 0x056a0, 0x1a5b4, 0x025d0, 0x092d0, 0x0d2b2, 0x0a950, 0x0b557, // 1940-1949
    0x06ca0, 0x0b550, 0x15355, 0x04da0, 0x0a5b0, 0x14573, 0x052b0, 0x0a9a8, 0x0e950, 0x06aa0, // 1950-1959
    0x0aea6, 0x0ab50, 0x04b60, 0x0aae4, 0x0a570, 0x05260, 0x0f263, 0x0d950, 0x05b57, 0x056a0, // 1960-1969
    0x096d0, 0x04dd5, 0x04ad0, 0x0a4d0, 0x0d4d4, 0x0d250, 0x0d558, 0x0b540, 0x0b6a0, 0x195a6, // 1970-1979
    0x095b0, 0x049b0, 0x0a974, 0x0a4b0, 0x0b27a, 0x06a50, 0x06d40, 0x0af46, 0x0ab60, 0x09570, // 1980-1989
    0x04af5, 0x04970, 0x064b0, 0x074a3, 0x0ea50, 0x06b58, 0x055c0, 0x0ab60, 0x096d5, 0x092e0, // 1990-1999
    0x0c960, 0x0d954, 0x0d4a0, 0x0da50, 0x07552, 0x056a0, 0x0abb7, 0x025d0, 0x092d0, 0x0cab5, // 2000-2009
    0x0a950, 0x0b4a0, 0x0baa4, 0x0ad50, 0x055d9, 0x04ba0, 0x0a5b0, 0x15176, 0x052b0, 0x0a930, // 2010-2019
    0x07954, 0x06aa0, 0x0ad50, 0x05b52, 0x04b60, 0x0a6e6, 0x0a4e0, 0x0d260, 0x0ea65, 0x0d530, // 2020-2029
    0x05aa0, 0x076a3, 0x096d0, 0x04afb, 0x04ad0, 0x0a4d0, 0x1d0b6, 0x0d250, 0x0d520, 0x0dd45, // 2030-2039
    0x0b5a0, 0x056d0, 0x055b2, 0x049b0, 0x0a577, 0x0a4b0, 0x0aa50, 0x1b255, 0x06d20, 0x0ada0, // 2040-2049
    0x14b63, 0x09370, 0x049f8, 0x04970, 0x064b0, 0x168a6, 0x0ea50, 0x06b20, 0x1a6c4, 0x0aae0, // 2050-2059
    0x0a2e0, 0x0d2e3, 0x0c960, 0x0d557, 0x0d4a0, 0x0da50, 0x05d55, 0x056a0, 0x0a6d0, 0x055d4, // 2060-2069
    0x052d0, 0x0a9b8, 0x0a950, 0x0b4a0, 0x0b6a6, 0x0ad50, 0x055a0, 0x0aba4, 0x0a5b0, 0x052b0, // 2070-2079
    0x0b273, 0x06930, 0x07337, 0x06aa0, 0x0ad50, 0x14b55, 0x04b60, 0x0a570, 0x054e4, 0x0d160, // 2080-2089
    0x0e968, 0x0d520, 0x0daa0, 0x16aa6, 0x056d0, 0x04ae0, 0x0a9d4, 0x0a2d0, 0x0d150, 0x0f252, // 2090-2099
    0x0d520 // 2100
  ];

  // 农历月份名称
  private readonly monthNames = [
    '', '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];

  // 农历日期名称
  private readonly dayNames = [
    '', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  // 十二生肖
  private readonly zodiac = ['鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'];

  // 天干
  private readonly tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];

  // 地支
  private readonly diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

  // 农历1900年1月1日的公历日期（1900年1月31日）
  private readonly baseDate = new Date(1900, 0, 31);

  public static getInstance(): LunarCalendar {
    if (!LunarCalendar.instance) {
      LunarCalendar.instance = new LunarCalendar();
    }
    return LunarCalendar.instance;
  }

  /**
   * 将公历日期转换为农历日期
   */
  public solarToLunar(date: Date): LunarInfo {
    // 计算与基准日期的天数差
    const diffDays = Math.floor((date.getTime() - this.baseDate.getTime()) / (24 * 60 * 60 * 1000));

    let lunarYear = 1900;
    let lunarMonth = 1;
    let lunarDay = 1;
    let isLeapMonth = false;

    let remainDays = diffDays;

    // 计算农历年份
    while (remainDays > 0) {
      const yearDays = this.getLunarYearDays(lunarYear);
      if (remainDays >= yearDays) {
        remainDays -= yearDays;
        lunarYear++;
      } else {
        break;
      }
    }

    // 计算农历月份
    const leapMonth = this.getLeapMonth(lunarYear);
    lunarMonth = 1;

    while (remainDays > 0) {
      const monthDays = this.getLunarMonthDays(lunarYear, lunarMonth);

      if (remainDays >= monthDays) {
        remainDays -= monthDays;

        // 处理闰月
        if (lunarMonth === leapMonth) {
          const leapMonthDays = this.getLeapMonthDays(lunarYear);
          if (remainDays >= leapMonthDays) {
            remainDays -= leapMonthDays;
            lunarMonth++;
          } else {
            isLeapMonth = true;
            break;
          }
        } else {
          lunarMonth++;
        }
      } else {
        break;
      }
    }

    lunarDay = remainDays + 1;

    // 生成农历信息
    const zodiacAnimal = this.zodiac[(lunarYear - 4) % 12];
    const ganZhi = this.tianGan[(lunarYear - 4) % 10] + this.diZhi[(lunarYear - 4) % 12];

    const monthText = (isLeapMonth ? '闰' : '') + this.monthNames[lunarMonth];
    const dayText = this.dayNames[lunarDay];
    const yearText = this.numberToChinese(lunarYear) + '年';

    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth,
      yearText,
      monthText,
      dayText,
      fullText: `${monthText}${dayText}`,
      zodiac: zodiacAnimal,
      ganZhi: ganZhi + '年'
    };
  }

  /**
   * 获取农历年的总天数
   */
  private getLunarYearDays(year: number): number {
    if (year < 1900 || year > 2100) return 365;

    const yearInfo = this.lunarInfo[year - 1900];
    let days = 0;

    // 计算12个月的天数
    for (let month = 1; month <= 12; month++) {
      days += this.getLunarMonthDays(year, month);
    }

    // 加上闰月天数
    const leapMonth = this.getLeapMonth(year);
    if (leapMonth > 0) {
      days += this.getLeapMonthDays(year);
    }

    return days;
  }

  /**
   * 获取农历月的天数
   */
  private getLunarMonthDays(year: number, month: number): number {
    if (year < 1900 || year > 2100 || month < 1 || month > 12) return 30;

    const yearInfo = this.lunarInfo[year - 1900];
    return (yearInfo & (0x10000 >> month)) ? 30 : 29;
  }

  /**
   * 获取闰月的月份，0表示无闰月
   */
  private getLeapMonth(year: number): number {
    if (year < 1900 || year > 2100) return 0;

    const yearInfo = this.lunarInfo[year - 1900];
    return yearInfo & 0xf;
  }

  /**
   * 获取闰月的天数
   */
  private getLeapMonthDays(year: number): number {
    if (this.getLeapMonth(year) === 0) return 0;
    if (year < 1900 || year > 2100) return 29;

    const yearInfo = this.lunarInfo[year - 1900];
    return (yearInfo & 0x10000) ? 30 : 29;
  }

  /**
   * 数字转中文
   */
  private numberToChinese(num: number): string {
    const digits = ['○', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
    return num.toString().split('').map(d => digits[parseInt(d)]).join('');
  }

  /**
   * 获取传统节日
   */
  public getFestivals(date: Date, lunarInfo: LunarInfo): string[] {
    const festivals: string[] = [];

    // 公历节日
    const month = date.getMonth() + 1;
    const day = date.getDate();
    const gregorianKey = `${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;

    const gregorianFestivals: Record<string, string> = {
      '01-01': '元旦',
      '02-14': '情人节',
      '03-08': '妇女节',
      '03-12': '植树节',
      '04-01': '愚人节',
      '05-01': '劳动节',
      '05-04': '青年节',
      '06-01': '儿童节',
      '08-01': '建军节',
      '09-10': '教师节',
      '10-01': '国庆节',
      '12-25': '圣诞节'
    };

    if (gregorianFestivals[gregorianKey]) {
      festivals.push(gregorianFestivals[gregorianKey]);
    }

    // 农历节日
    const lunarKey = `${lunarInfo.month.toString().padStart(2, '0')}-${lunarInfo.day.toString().padStart(2, '0')}`;

    const lunarFestivals: Record<string, string> = {
      '01-01': '春节',
      '01-15': '元宵节',
      '02-02': '龙抬头',
      '05-05': '端午节',
      '07-07': '七夕节',
      '07-15': '中元节',
      '08-15': '中秋节',
      '09-09': '重阳节',
      '12-08': '腊八节',
      '12-23': '小年',
      '12-30': '除夕'
    };

    if (lunarFestivals[lunarKey]) {
      festivals.push(lunarFestivals[lunarKey]);
    }

    // 处理除夕的特殊情况（农历年最后一天）
    if (lunarInfo.month === 12) {
      const nextDay = new Date(date.getTime() + 24 * 60 * 60 * 1000);
      const nextLunar = this.solarToLunar(nextDay);
      if (nextLunar.month === 1 && nextLunar.day === 1) {
        festivals.push('除夕');
      }
    }

    return festivals;
  }

  /**
   * 获取二十四节气
   */
  public getSolarTerm(date: Date): string | null {
    // 简化的节气计算，实际应该使用更精确的天文算法
    const year = date.getFullYear();
    const month = date.getMonth() + 1;
    const day = date.getDate();

    // 2025年二十四节气近似日期
    const solarTerms: Record<string, string> = {
      '01-05': '小寒', '01-20': '大寒',
      '02-04': '立春', '02-19': '雨水',
      '03-06': '惊蛰', '03-21': '春分',
      '04-05': '清明', '04-20': '谷雨',
      '05-06': '立夏', '05-21': '小满',
      '06-06': '芒种', '06-21': '夏至',
      '07-07': '小暑', '07-23': '大暑',
      '08-08': '立秋', '08-23': '处暑',
      '09-08': '白露', '09-23': '秋分',
      '10-08': '寒露', '10-24': '霜降',
      '11-08': '立冬', '11-22': '小雪',
      '12-07': '大雪', '12-22': '冬至'
    };

    const dateKey = `${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
    return solarTerms[dateKey] || null;
  }
}