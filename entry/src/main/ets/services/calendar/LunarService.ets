/**
 * 农历计算和API服务
 */
import { LunarDate, Festival, SolarTerm, DateDetail, LunarApiResponse, HolidayApiResponse, TodoItem } from '../types/LunarTypes';
import { Contact } from '../types/ContactTypes';
import { http } from '@kit.NetworkKit';
import { BusinessError } from '@ohos.base';

export class LunarService {
  private static instance: LunarService;

  // 农历月份名称
  private readonly LUNAR_MONTHS = [
    '', '正月', '二月', '三月', '四月', '五月', '六月',
    '七月', '八月', '九月', '十月', '冬月', '腊月'
  ];

  // 农历日期名称
  private readonly LUNAR_DAYS = [
    '', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  // 生肖
  private readonly ZODIACS = [
    '鼠', '牛', '虎', '兔', '龙', '蛇', '马', '羊', '猴', '鸡', '狗', '猪'
  ];

  // 天干
  private readonly TIAN_GAN = ['甲', '乙', '丙', '丁', '戊', '己', '庚', '辛', '壬', '癸'];

  // 地支
  private readonly DI_ZHI = ['子', '丑', '寅', '卯', '辰', '巳', '午', '未', '申', '酉', '戌', '亥'];

  // 二十四节气
  private readonly SOLAR_TERMS = [
    '小寒', '大寒', '立春', '雨水', '惊蛰', '春分', '清明', '谷雨',
    '立夏', '小满', '芒种', '夏至', '小暑', '大暑', '立秋', '处暑',
    '白露', '秋分', '寒露', '霜降', '立冬', '小雪', '大雪', '冬至'
  ];

  // 传统节日
  private readonly TRADITIONAL_FESTIVALS: Record<string, Festival[]> = {
    '01-01': [{
      name: '元旦',
      type: 'legal',
      description: '新年第一天',
      isHoliday: true,
      importance: 5
    }],
    '02-14': [{
      name: '情人节',
      type: 'international',
      description: '西方情人节',
      isHoliday: false,
      importance: 3
    }],
    '03-08': [{
      name: '妇女节',
      type: 'international',
      description: '国际妇女节',
      isHoliday: false,
      importance: 3
    }],
    '05-01': [{
      name: '劳动节',
      type: 'legal',
      description: '国际劳动节',
      isHoliday: true,
      importance: 4
    }],
    '06-01': [{
      name: '儿童节',
      type: 'international',
      description: '国际儿童节',
      isHoliday: false,
      importance: 3
    }],
    '10-01': [{
      name: '国庆节',
      type: 'legal',
      description: '中华人民共和国国庆节',
      isHoliday: true,
      importance: 5
    }]
  };

  // 农历传统节日
  private readonly LUNAR_FESTIVALS: Record<string, Festival[]> = {
    '01-01': [{
      name: '春节',
      type: 'legal',
      description: '农历新年',
      isHoliday: true,
      importance: 5
    }],
    '01-15': [{
      name: '元宵节',
      type: 'traditional',
      description: '正月十五',
      isHoliday: false,
      importance: 4
    }],
    '05-05': [{
      name: '端午节',
      type: 'legal',
      description: '农历五月初五',
      isHoliday: true,
      importance: 4
    }],
    '07-07': [{
      name: '七夕节',
      type: 'traditional',
      description: '中国传统情人节',
      isHoliday: false,
      importance: 3
    }],
    '08-15': [{
      name: '中秋节',
      type: 'legal',
      description: '农历八月十五',
      isHoliday: true,
      importance: 5
    }],
    '09-09': [{
      name: '重阳节',
      type: 'traditional',
      description: '农历九月九日',
      isHoliday: false,
      importance: 3
    }]
  };

  public static getInstance(): LunarService {
    if (!LunarService.instance) {
      LunarService.instance = new LunarService();
    }
    return LunarService.instance;
  }

  /**
   * 获取农历信息（通过API）
   */
  async getLunarInfo(date: Date): Promise<LunarDate> {
    try {
      const dateStr = this.formatDate(date);
      const url = `https://www.sojson.com/api/lunar/?date=${dateStr}`;

      const request = http.createHttp();
      const response = await request.request(url, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json'
        }
      });

      if (response.responseCode === 200 && response.result) {
        const data = JSON.parse(response.result.toString()) as LunarApiResponse;
        if (data.code === 200 && data.data) {
          return this.parseLunarResponse(data.data);
        }
      }

      // API失败时使用本地计算
      return this.calculateLunarLocal(date);
    } catch (error) {
      console.error('获取农历信息失败:', error);
      // fallback到本地计算
      return this.calculateLunarLocal(date);
    }
  }

  /**
   * 本地农历计算（简化版）
   */
  private calculateLunarLocal(date: Date): LunarDate {
    // 使用1900年为基准年进行计算
    const baseYear = 1900;
    const baseDate = new Date(1900, 0, 31); // 1900年1月31日是农历1900年正月初一

    const diffDays = Math.floor((date.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));

    // 简化的农历计算（这是一个近似算法）
    let year = baseYear;
    let month = 1;
    let day = 1;

    // 计算年份
    const yearApprox = Math.floor(diffDays / 365.25) + baseYear;
    year = Math.max(baseYear, Math.min(2100, yearApprox));

    // 计算月份和日期（简化）
    const yearStart = new Date(year, 0, 1);
    const dayOfYear = Math.floor((date.getTime() - yearStart.getTime()) / (24 * 60 * 60 * 1000));
    month = Math.floor(dayOfYear / 30) + 1;
    month = Math.max(1, Math.min(12, month));
    day = (dayOfYear % 30) + 1;
    day = Math.max(1, Math.min(30, day));

    const zodiac = this.ZODIACS[(year - 4) % 12];
    const ganZhi = this.TIAN_GAN[(year - 4) % 10] + this.DI_ZHI[(year - 4) % 12];

    return {
      year,
      month,
      day,
      isLeapMonth: false,
      yearText: this.numberToChinese(year) + '年',
      monthText: this.LUNAR_MONTHS[month],
      dayText: this.LUNAR_DAYS[day],
      fullText: `${this.LUNAR_MONTHS[month]}${this.LUNAR_DAYS[day]}`,
      zodiac,
      ganZhi: ganZhi + '年'
    };
  }

  /**
   * 解析API响应
   */
  private parseLunarResponse(data: any): LunarDate {
    // 解析农历数据
    const lunarStr = data.lunar || '';
    const parts = lunarStr.match(/(\d+)年(.+?)月(.+)/);

    let year = 2025;
    let month = 1;
    let day = 1;
    let monthText = '正月';
    let dayText = '初一';

    if (parts) {
      year = parseInt(parts[1]) || 2025;
      monthText = parts[2] || '正月';
      dayText = parts[3] || '初一';

      // 转换月份
      month = this.LUNAR_MONTHS.indexOf(monthText);
      if (month === -1) month = 1;

      // 转换日期
      day = this.LUNAR_DAYS.indexOf(dayText);
      if (day === -1) day = 1;
    }

    const zodiac = data.zodiac || this.ZODIACS[(year - 4) % 12];
    const ganZhi = data.ganzhi || '';

    return {
      year,
      month,
      day,
      isLeapMonth: data.isLeap || false,
      yearText: this.numberToChinese(year) + '年',
      monthText,
      dayText,
      fullText: `${monthText}${dayText}`,
      zodiac,
      ganZhi
    };
  }

  /**
   * 获取日期的详细信息
   */
  async getDateDetail(date: Date, birthdays: Contact[] = [], todos: TodoItem[] = []): Promise<DateDetail> {
    const lunarDate = await this.getLunarInfo(date);
    const festivals = this.getFestivals(date, lunarDate);
    const solarTerm = await this.getSolarTerm(date);

    const weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    const weekday = weekdays[date.getDay()];

    // 简单判断是否工作日（周一到周五，排除节假日）
    const isWeekend = date.getDay() === 0 || date.getDay() === 6;
    const hasLegalHoliday = festivals.some(f => f.type === 'legal' && f.isHoliday);
    const isWorkday = !isWeekend && !hasLegalHoliday;

    return {
      gregorianDate: date,
      lunarDate,
      festivals,
      solarTerm,
      weekday,
      isWorkday,
      birthdays,
      todos
    };
  }

  /**
   * 获取节日信息
   */
  private getFestivals(date: Date, lunarDate: LunarDate): Festival[] {
    const festivals: Festival[] = [];

    // 公历节日
    const gregorianKey = this.formatDateKey(date);
    if (this.TRADITIONAL_FESTIVALS[gregorianKey]) {
      festivals.push(...this.TRADITIONAL_FESTIVALS[gregorianKey]);
    }

    // 农历节日
    const lunarKey = this.formatLunarDateKey(lunarDate);
    if (this.LUNAR_FESTIVALS[lunarKey]) {
      festivals.push(...this.LUNAR_FESTIVALS[lunarKey]);
    }

    return festivals;
  }

  /**
   * 获取节气信息
   */
  private async getSolarTerm(date: Date): Promise<SolarTerm | undefined> {
    // 这里可以调用节气API或使用本地计算
    // 简化实现：只在特定日期返回节气
    const month = date.getMonth() + 1;
    const day = date.getDate();

    // 大致的节气日期（实际应该更精确）
    const solarTermDates: Record<string, string> = {
      '01-05': '小寒',
      '01-20': '大寒',
      '02-04': '立春',
      '02-19': '雨水',
      '03-05': '惊蛰',
      '03-20': '春分',
      '04-05': '清明',
      '04-20': '谷雨',
      '05-05': '立夏',
      '05-21': '小满',
      '06-05': '芒种',
      '06-21': '夏至',
      '07-07': '小暑',
      '07-22': '大暑',
      '08-07': '立秋',
      '08-23': '处暑',
      '09-07': '白露',
      '09-23': '秋分',
      '10-08': '寒露',
      '10-23': '霜降',
      '11-07': '立冬',
      '11-22': '小雪',
      '12-07': '大雪',
      '12-22': '冬至'
    };

    const dateKey = `${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')}`;
    const termName = solarTermDates[dateKey];

    if (termName) {
      return {
        name: termName,
        time: `${month}月${day}日`,
        description: `二十四节气：${termName}`
      };
    }

    return undefined;
  }

  /**
   * 工具方法：格式化日期
   */
  private formatDate(date: Date): string {
    const year = date.getFullYear();
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${year}-${month}-${day}`;
  }

  /**
   * 工具方法：格式化日期键
   */
  private formatDateKey(date: Date): string {
    const month = (date.getMonth() + 1).toString().padStart(2, '0');
    const day = date.getDate().toString().padStart(2, '0');
    return `${month}-${day}`;
  }

  /**
   * 工具方法：格式化农历日期键
   */
  private formatLunarDateKey(lunarDate: LunarDate): string {
    const month = lunarDate.month.toString().padStart(2, '0');
    const day = lunarDate.day.toString().padStart(2, '0');
    return `${month}-${day}`;
  }

  /**
   * 工具方法：数字转中文
   */
  private numberToChinese(num: number): string {
    const digits = ['○', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
    return num.toString().split('').map(d => digits[parseInt(d)]).join('');
  }
}