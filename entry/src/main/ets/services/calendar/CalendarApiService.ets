/**
 * 农历万年历API服务
 * 集成多个免费API，确保数据准确性
 */
import { LunarDate, Festival, SolarTerm, DateDetail, LunarApiResponse, HolidayApiResponse } from '../../common/types/LunarTypes';
import { Contact } from '../../common/types/ContactTypes';
import { http } from '@kit.NetworkKit';
import { BusinessError } from '@ohos.base';

export interface ApiConfig {
  sojson: string;
  holiday: string;
  backup: string;
}

export interface CalendarInfo {
  lunar: LunarDate;
  festivals: Festival[];
  solarTerm?: SolarTerm;
  isHoliday: boolean;
}

export interface HolidayInfo {
  isHoliday: boolean;
  name: string;
  description: string;
}

export interface LunarDateKnown {
  year: number;
  month: number;
  day: number;
  monthText: string;
  dayText: string;
}

export class CalendarApiService {
  private static instance: CalendarApiService;

  // API配置
  private readonly APIs: ApiConfig = {
    // SOJSON万年历API（主要）
    sojson: 'https://www.sojson.com/api/lunar/',
    // 免费节假日API
    holiday: 'https://timor.tech/api/holiday/info/',
    // 备用万年历API
    backup: 'https://api.oick.cn/lunar/api'
  };

  public static getInstance(): CalendarApiService {
    if (!CalendarApiService.instance) {
      CalendarApiService.instance = new CalendarApiService();
    }
    return CalendarApiService.instance;
  }

  /**
   * 获取完整的日期信息（农历+节日+节气）
   */
  async getCompleteCalendarInfo(date: Date): Promise<CalendarInfo> {
    try {
      // 并行获取农历和节假日信息
      const lunarInfoPromise = this.getLunarInfoFromApi(date);
      const holidayInfoPromise = this.getHolidayInfo(date);

      const lunarInfo = await lunarInfoPromise;
      const holidayInfo = await holidayInfoPromise;

      const festivals: Festival[] = [];

      // 添加节假日信息
      if (holidayInfo.isHoliday) {
        festivals.push({
          name: holidayInfo.name,
          type: 'legal',
          description: holidayInfo.description,
          isHoliday: true,
          importance: 5
        });
      }

      // 添加传统节日
      const traditionalFestivals = this.getTraditionalFestivals(date, lunarInfo);
      festivals.push(...traditionalFestivals);

      // 获取节气信息
      const solarTerm = this.getSolarTermForDate(date);

      return {
        lunar: lunarInfo,
        festivals,
        solarTerm,
        isHoliday: holidayInfo.isHoliday
      };
    } catch (error) {
      console.error('获取日历信息失败:', error);
      // 返回本地计算的信息
      return this.getFallbackCalendarInfo(date);
    }
  }

  /**
   * 从API获取农历信息
   */
  private async getLunarInfoFromApi(date: Date): Promise<LunarDate> {
    try {
      const dateStr = this.formatDate(date);
      const url = `${this.APIs.sojson}?date=${dateStr}`;

      const request = http.createHttp();
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'User-Agent': 'BirthdayReminder/1.0'
        },
        connectTimeout: 10000,
        readTimeout: 10000
      });

      request.destroy();

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString()) as Record<string, Object>;

        if ((data.status as number) === 200 && data.data) {
          return this.parseSojsonResponse(data.data as Record<string, string | boolean>);
        }
      }

      // 如果主API失败，尝试备用API
      return await this.getBackupLunarInfo(date);
    } catch (error) {
      console.error('SOJSON API调用失败:', error);
      return await this.getBackupLunarInfo(date);
    }
  }

  /**
   * 备用农历API
   */
  private async getBackupLunarInfo(date: Date): Promise<LunarDate> {
    try {
      const dateStr = this.formatDate(date);
      const url = `${this.APIs.backup}?date=${dateStr}`;

      const request = http.createHttp();
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        },
        connectTimeout: 5000,
        readTimeout: 5000
      });

      request.destroy();

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString()) as Record<string, string | number | boolean>;
        return this.parseBackupApiResponse(data);
      }

      // 如果所有API都失败，使用本地计算
      return this.calculateLunarLocally(date);
    } catch (error) {
      console.error('备用API也失败:', error);
      return this.calculateLunarLocally(date);
    }
  }

  /**
   * 获取节假日信息
   */
  private async getHolidayInfo(date: Date): Promise<HolidayInfo> {
    try {
      const dateStr = this.formatDate(date);
      const url = `${this.APIs.holiday}${dateStr}`;

      const request = http.createHttp();
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        },
        connectTimeout: 5000,
        readTimeout: 5000
      });

      request.destroy();

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString()) as HolidayApiResponse;

        if (data.code === 0 && data.holiday) {
          return {
            isHoliday: data.holiday.holiday,
            name: data.holiday.name || '',
            description: data.holiday.name || ''
          };
        }
      }

      return { isHoliday: false, name: '', description: '' };
    } catch (error) {
      console.error('获取节假日信息失败:', error);
      return { isHoliday: false, name: '', description: '' };
    }
  }

  /**
   * 解析SOJSON API响应
   */
  private parseSojsonResponse(data: Record<string, string | boolean>): LunarDate {
    // 解析农历字符串，如"二○二五年正月初一"
    const lunarStr = (data.lunar as string) || '';

    // 提取年月日信息
    let year = 2025;
    let month = 1;
    let day = 1;
    let monthText = '正月';
    let dayText = '初一';
    let isLeapMonth = false;

    // 解析农历年份
    const yearMatch = lunarStr.match(/([二○一三四五六七八九零]{4})年/);
    if (yearMatch) {
      year = this.chineseToNumber(yearMatch[1]);
    }

    // 解析月份
    const monthMatch = lunarStr.match(/年(.+?)月/) || lunarStr.match(/(正月|二月|三月|四月|五月|六月|七月|八月|九月|十月|冬月|腊月|闰.+?)(?:月|[初十廿三])/);
    if (monthMatch) {
      monthText = monthMatch[1];
      if (monthText.includes('闰')) {
        isLeapMonth = true;
        monthText = monthText.replace('闰', '');
      }
      month = this.getMonthNumber(monthText);
    }

    // 解析日期
    const dayMatch = lunarStr.match(/(初.+?|十.+?|廿.+?|三十)$/);
    if (dayMatch) {
      dayText = dayMatch[1];
      day = this.getDayNumber(dayText);
    }

    // 获取干支和生肖
    const ganZhi = (data.ganzhi as string) || this.calculateGanZhi(year);
    const zodiac = (data.zodiac as string) || this.calculateZodiac(year);

    return {
      year,
      month,
      day,
      isLeapMonth,
      yearText: this.numberToChinese(year) + '年',
      monthText: isLeapMonth ? '闰' + monthText : monthText,
      dayText,
      fullText: `${isLeapMonth ? '闰' : ''}${monthText}${dayText}`,
      zodiac,
      ganZhi
    };
  }

  /**
   * 解析备用API响应
   */
  private parseBackupApiResponse(data: Record<string, string | number | boolean>): LunarDate {
    return {
      year: (data.lunarYear as number) || 2025,
      month: (data.lunarMonth as number) || 1,
      day: (data.lunarDay as number) || 1,
      isLeapMonth: (data.isLeapMonth as boolean) || false,
      yearText: (data.lunarYearText as string) || '二○二五年',
      monthText: (data.lunarMonthText as string) || '正月',
      dayText: (data.lunarDayText as string) || '初一',
      fullText: (data.lunarText as string) || '正月初一',
      zodiac: (data.zodiac as string) || '蛇',
      ganZhi: (data.ganZhi as string) || '乙巳年'
    };
  }

  /**
   * 本地农历计算（基于已知的重要日期）
   */
  private calculateLunarLocally(date: Date): LunarDate {
    const year = date.getFullYear();
    const month = date.getMonth() + 1;
    const day = date.getDate();

    // 2025年的重要农历日期对照表（基于天文台数据）
    const lunarDates2025: Record<string, LunarDateKnown> = {
      '2025-01-29': { year: 2025, month: 1, day: 1, monthText: '正月', dayText: '初一' },   // 春节
      '2025-02-12': { year: 2025, month: 1, day: 15, monthText: '正月', dayText: '十五' }, // 元宵节
      '2025-05-31': { year: 2025, month: 5, day: 5, monthText: '五月', dayText: '初五' },  // 端午节
      '2025-10-06': { year: 2025, month: 8, day: 15, monthText: '八月', dayText: '十五' }, // 中秋节
    };

    const dateKey = this.formatDate(date);

    // 如果是已知的准确日期，直接返回
    if (lunarDates2025[dateKey]) {
      const known = lunarDates2025[dateKey];
      return {
        year: known.year,
        month: known.month,
        day: known.day,
        isLeapMonth: false,
        yearText: this.numberToChinese(known.year) + '年',
        monthText: known.monthText,
        dayText: known.dayText,
        fullText: `${known.monthText}${known.dayText}`,
        zodiac: this.calculateZodiac(known.year),
        ganZhi: this.calculateGanZhi(known.year)
      };
    }

    // 对于其他日期，使用简化计算（基于春节日期推算）
    const springFestival2025 = new Date(2025, 0, 29); // 2025年1月29日为春节
    const diffDays = Math.floor((date.getTime() - springFestival2025.getTime()) / (24 * 60 * 60 * 1000));

    let lunarYear = 2025;
    let lunarMonth = 1;
    let lunarDay = 1 + diffDays;

    // 简单的月份调整（30天一个月的近似）
    while (lunarDay > 30) {
      lunarDay -= 30;
      lunarMonth++;
      if (lunarMonth > 12) {
        lunarMonth = 1;
        lunarYear++;
      }
    }

    while (lunarDay < 1) {
      lunarDay += 30;
      lunarMonth--;
      if (lunarMonth < 1) {
        lunarMonth = 12;
        lunarYear--;
      }
    }

    // 确保在合理范围内
    lunarMonth = Math.max(1, Math.min(12, lunarMonth));
    lunarDay = Math.max(1, Math.min(30, lunarDay));

    const monthNames = ['', '正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '冬月', '腊月'];
    const dayNames = ['', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                     '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                     '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];

    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeapMonth: false,
      yearText: this.numberToChinese(lunarYear) + '年',
      monthText: monthNames[lunarMonth],
      dayText: dayNames[lunarDay],
      fullText: `${monthNames[lunarMonth]}${dayNames[lunarDay]}`,
      zodiac: this.calculateZodiac(lunarYear),
      ganZhi: this.calculateGanZhi(lunarYear)
    };
  }

  /**
   * 获取传统节日
   */
  private getTraditionalFestivals(date: Date, lunar: LunarDate): Festival[] {
    const festivals: Festival[] = [];

    // 农历节日
    const lunarKey = `${lunar.month.toString().padStart(2, '0')}-${lunar.day.toString().padStart(2, '0')}`;
    const lunarFestivals = this.getLunarFestivals(lunarKey);
    festivals.push(...lunarFestivals);

    // 公历节日
    const gregorianKey = `${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
    const gregorianFestivals = this.getGregorianFestivals(gregorianKey);
    festivals.push(...gregorianFestivals);

    return festivals;
  }

  /**
   * 获取农历节日
   */
  private getLunarFestivals(key: string): Festival[] {
    const lunarFestivals: Record<string, Festival[]> = {
      '01-01': [{ name: '春节', type: 'legal', description: '农历新年', isHoliday: true, importance: 5 }],
      '01-15': [{ name: '元宵节', type: 'traditional', description: '正月十五', isHoliday: false, importance: 4 }],
      '02-02': [{ name: '龙抬头', type: 'traditional', description: '二月二', isHoliday: false, importance: 2 }],
      '05-05': [{ name: '端午节', type: 'legal', description: '农历五月初五', isHoliday: true, importance: 4 }],
      '07-07': [{ name: '七夕节', type: 'traditional', description: '中国情人节', isHoliday: false, importance: 3 }],
      '07-15': [{ name: '中元节', type: 'traditional', description: '鬼节', isHoliday: false, importance: 2 }],
      '08-15': [{ name: '中秋节', type: 'legal', description: '农历八月十五', isHoliday: true, importance: 5 }],
      '09-09': [{ name: '重阳节', type: 'traditional', description: '敬老节', isHoliday: false, importance: 3 }],
      '12-08': [{ name: '腊八节', type: 'traditional', description: '腊月初八', isHoliday: false, importance: 2 }],
      '12-23': [{ name: '小年', type: 'traditional', description: '腊月二十三', isHoliday: false, importance: 3 }]
    };

    return lunarFestivals[key] || [];
  }

  /**
   * 获取公历节日
   */
  private getGregorianFestivals(key: string): Festival[] {
    const gregorianFestivals: Record<string, Festival[]> = {
      '01-01': [{ name: '元旦', type: 'legal', description: '新年', isHoliday: true, importance: 4 }],
      '02-14': [{ name: '情人节', type: 'international', description: '西方情人节', isHoliday: false, importance: 3 }],
      '03-08': [{ name: '妇女节', type: 'international', description: '国际妇女节', isHoliday: false, importance: 3 }],
      '03-12': [{ name: '植树节', type: 'traditional', description: '植树造林', isHoliday: false, importance: 2 }],
      '04-01': [{ name: '愚人节', type: 'international', description: '西方愚人节', isHoliday: false, importance: 2 }],
      '05-01': [{ name: '劳动节', type: 'legal', description: '国际劳动节', isHoliday: true, importance: 4 }],
      '05-04': [{ name: '青年节', type: 'traditional', description: '五四青年节', isHoliday: false, importance: 3 }],
      '06-01': [{ name: '儿童节', type: 'international', description: '国际儿童节', isHoliday: false, importance: 3 }],
      '08-01': [{ name: '建军节', type: 'traditional', description: '中国人民解放军建军节', isHoliday: false, importance: 3 }],
      '09-10': [{ name: '教师节', type: 'traditional', description: '尊师重教', isHoliday: false, importance: 3 }],
      '10-01': [{ name: '国庆节', type: 'legal', description: '中华人民共和国国庆节', isHoliday: true, importance: 5 }],
      '12-25': [{ name: '圣诞节', type: 'international', description: '西方圣诞节', isHoliday: false, importance: 3 }]
    };

    return gregorianFestivals[key] || [];
  }

  /**
   * 获取节气信息
   */
  private getSolarTermForDate(date: Date): SolarTerm | undefined {
    // 2025年二十四节气精确时间（示例数据，实际应该从API获取）
    const solarTerms2025: Record<string, SolarTerm> = {
      '2025-01-05': { name: '小寒', time: '11:20', description: '小寒时节，天气寒冷' },
      '2025-01-20': { name: '大寒', time: '04:30', description: '大寒时节，一年中最冷的时候' },
      '2025-02-03': { name: '立春', time: '22:10', description: '立春时节，春天开始' },
      '2025-02-18': { name: '雨水', time: '19:06', description: '雨水时节，降水增多' },
      '2025-03-05': { name: '惊蛰', time: '15:07', description: '惊蛰时节，春雷唤醒蛰虫' },
      '2025-03-20': { name: '春分', time: '09:01', description: '春分时节，昼夜平分' },
      '2025-04-04': { name: '清明', time: '21:48', description: '清明时节，踏青扫墓' },
      '2025-04-20': { name: '谷雨', time: '03:55', description: '谷雨时节，雨水充沛' }
      // ... 更多节气数据
    };

    const dateKey = this.formatDate(date);
    return solarTerms2025[dateKey];
  }

  /**
   * 获取备用日历信息
   */
  private getFallbackCalendarInfo(date: Date): CalendarInfo {
    const lunar = this.calculateLunarLocally(date);
    const festivals = this.getTraditionalFestivals(date, lunar);
    const solarTerm = this.getSolarTermForDate(date);

    // 简单判断是否节假日
    const isWeekend = date.getDay() === 0 || date.getDay() === 6;
    const hasLegalHoliday = festivals.some(f => f.type === 'legal' && f.isHoliday);
    const isHoliday = isWeekend || hasLegalHoliday;

    return { lunar, festivals, solarTerm, isHoliday };
  }

  // 工具方法
  private formatDate(date: Date): string {
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  private chineseToNumber(chinese: string): number {
    const map: Record<string, number> = { '○': 0, '零': 0, '一': 1, '二': 2, '三': 3, '四': 4, '五': 5, '六': 6, '七': 7, '八': 8, '九': 9 };
    const result = parseInt(chinese.split('').map(c => (map[c] || 0).toString()).join(''));
    return isNaN(result) ? 0 : result;
  }

  private numberToChinese(num: number): string {
    const map = ['○', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
    return num.toString().split('').map(d => map[parseInt(d)]).join('');
  }

  private getMonthNumber(monthText: string): number {
    const months = ['', '正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '冬月', '腊月'];
    return months.indexOf(monthText) || 1;
  }

  private getDayNumber(dayText: string): number {
    const days = ['', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                 '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                 '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];
    return days.indexOf(dayText) || 1;
  }

  private calculateZodiac(year: number): string {
    const zodiacs = ['鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'];
    return zodiacs[(year - 4) % 12];
  }

  private calculateGanZhi(year: number): string {
    const tianGan = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];
    const diZhi = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];
    return tianGan[(year - 4) % 10] + diZhi[(year - 4) % 12] + '年';
  }
}