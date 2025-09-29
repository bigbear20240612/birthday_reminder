/**
 * 2025年节日数据库（基于权威日历数据更新）
 * 包含中国传统节日、国际节日、法定节假日等
 * 确保农历节日与2025年公历对应准确
 */

/**
 * 节日类型枚举
 */
export enum FestivalType {
  TRADITIONAL = 'traditional',    // 传统节日
  INTERNATIONAL = 'international', // 国际节日
  LEGAL = 'legal',                // 法定节假日
  SOLAR_TERM = 'solar_term',      // 二十四节气
  MEMORIAL = 'memorial',          // 纪念日
  WESTERN = 'western',            // 西方节日
  MODERN = 'modern'               // 现代节日
}

/**
 * 节日信息接口
 */
export interface FestivalInfo {
  id: string;
  name: string;
  type: FestivalType;
  month: number;
  day: number;
  isLunar: boolean;           // 是否农历日期
  isLegal: boolean;           // 是否法定节假日
  emoji: string;              // 节日图标
  color: string;              // 节日颜色
  description?: string;       // 节日描述
  englishName?: string;       // 英文名称
  alias?: string[];           // 别名
}

/**
 * 农历节日数据（基于2025年权威农历数据）
 * 
 * 2025年重要农历节日对应公历日期：
 * - 春节（正月初一）: 2025年1月29日
 * - 元宵节（正月十五）: 2025年2月12日
 * - 龙抬头（二月初二）: 2025年3月1日
 * - 端午节（五月初五）: 2025年5月31日
 * - 七夕节（七月初七）: 2025年8月29日
 * - 中秋节（八月十五）: 2025年10月6日
 * - 重阳节（九月初九）: 2025年10月29日
 */
const LUNAR_FESTIVALS: FestivalInfo[] = [
  { id: 'spring_festival', name: '春节', type: FestivalType.LEGAL, month: 1, day: 1, isLunar: true, isLegal: true, emoji: '🧨', color: '#FF6B6B', englishName: 'Spring Festival', description: '农历正月初一，2025年1月29日' },
  { id: 'yuan_xiao', name: '元宵节', type: FestivalType.TRADITIONAL, month: 1, day: 15, isLunar: true, isLegal: false, emoji: '🏮', color: '#FFB347', englishName: 'Lantern Festival', description: '农历正月十五，2025年2月12日' },
  { id: 'dragon_head', name: '龙抬头', type: FestivalType.TRADITIONAL, month: 2, day: 2, isLunar: true, isLegal: false, emoji: '🐉', color: '#4ECDC4', description: '农历二月初二，2025年3月1日' },
  { id: 'shangsi', name: '上巳节', type: FestivalType.TRADITIONAL, month: 3, day: 3, isLunar: true, isLegal: false, emoji: '🌸', color: '#FF69B4', description: '农历三月初三' },
  { id: 'buddha_birthday', name: '佛诞节', type: FestivalType.TRADITIONAL, month: 4, day: 8, isLunar: true, isLegal: false, emoji: '🪷', color: '#9B59B6', description: '农历四月初八' },
  { id: 'dragon_boat_lunar', name: '端午节', type: FestivalType.TRADITIONAL, month: 5, day: 5, isLunar: true, isLegal: true, emoji: '🛶', color: '#4ECDC4', englishName: 'Dragon Boat Festival', description: '农历五月初五，2025年5月31日' },
  { id: 'qixi_lunar', name: '七夕节', type: FestivalType.TRADITIONAL, month: 7, day: 7, isLunar: true, isLegal: false, emoji: '💕', color: '#FF69B4', englishName: 'Chinese Valentine\'s Day', description: '农历七月初七，2025年8月29日' },
  { id: 'zhongyuan', name: '中元节', type: FestivalType.TRADITIONAL, month: 7, day: 15, isLunar: true, isLegal: false, emoji: '👻', color: '#666666', englishName: 'Ghost Festival', description: '农历七月十五' },
  { id: 'mid_autumn_lunar', name: '中秋节', type: FestivalType.TRADITIONAL, month: 8, day: 15, isLunar: true, isLegal: true, emoji: '🌕', color: '#FFB347', englishName: 'Mid-Autumn Festival', description: '农历八月十五，2025年10月6日' },
  { id: 'chongyang', name: '重阳节', type: FestivalType.TRADITIONAL, month: 9, day: 9, isLunar: true, isLegal: false, emoji: '🏔️', color: '#95E1A3', englishName: 'Double Ninth Festival', description: '农历九月初九，2025年10月29日' },
  { id: 'winter_solstice', name: '冬至', type: FestivalType.TRADITIONAL, month: 11, day: 22, isLunar: true, isLegal: false, emoji: '❄️', color: '#007AFF', englishName: 'Winter Solstice', description: '农历十一月廿二' },
  { id: 'laba_lunar', name: '腊八节', type: FestivalType.TRADITIONAL, month: 12, day: 8, isLunar: true, isLegal: false, emoji: '🍲', color: '#95E1A3', description: '农历十二月初八' },
  { id: 'kitchen_god', name: '小年', type: FestivalType.TRADITIONAL, month: 12, day: 23, isLunar: true, isLegal: false, emoji: '🏠', color: '#FFB347', description: '农历十二月廿三' },
  { id: 'new_year_eve', name: '除夕', type: FestivalType.TRADITIONAL, month: 12, day: 30, isLunar: true, isLegal: false, emoji: '🎆', color: '#FF6B6B', englishName: 'New Year\'s Eve', description: '农历十二月三十（2025年无除夕）' },
];

/**
 * 公历节日数据（2025年更新版）
 */
const SOLAR_FESTIVALS: FestivalInfo[] = [
  // 1月
  { id: 'new_year', name: '元旦', type: FestivalType.LEGAL, month: 1, day: 1, isLunar: false, isLegal: true, emoji: '🎊', color: '#FF6B6B', englishName: 'New Year\'s Day' },
  
  // 2月
  { id: 'valentine', name: '情人节', type: FestivalType.WESTERN, month: 2, day: 14, isLunar: false, isLegal: false, emoji: '💝', color: '#FF69B4', englishName: 'Valentine\'s Day' },
  { id: 'world_wetlands', name: '世界湿地日', type: FestivalType.INTERNATIONAL, month: 2, day: 2, isLunar: false, isLegal: false, emoji: '🌿', color: '#4ECDC4' },
  
  // 3月
  { id: 'womens_day', name: '妇女节', type: FestivalType.INTERNATIONAL, month: 3, day: 8, isLunar: false, isLegal: false, emoji: '👩', color: '#FF6B6B', englishName: 'International Women\'s Day' },
  { id: 'arbor_day', name: '植树节', type: FestivalType.MODERN, month: 3, day: 12, isLunar: false, isLegal: false, emoji: '🌳', color: '#95E1A3' },
  { id: 'consumer_rights', name: '消费者权益日', type: FestivalType.INTERNATIONAL, month: 3, day: 15, isLunar: false, isLegal: false, emoji: '🛡️', color: '#4ECDC4' },
  { id: 'world_water', name: '世界水日', type: FestivalType.INTERNATIONAL, month: 3, day: 22, isLunar: false, isLegal: false, emoji: '💧', color: '#007AFF' },
  
  // 4月
  { id: 'april_fools', name: '愚人节', type: FestivalType.WESTERN, month: 4, day: 1, isLunar: false, isLegal: false, emoji: '😂', color: '#FFB347', englishName: 'April Fool\'s Day' },
  { id: 'qingming', name: '清明节', type: FestivalType.TRADITIONAL, month: 4, day: 4, isLunar: false, isLegal: true, emoji: '🌸', color: '#95E1A3' },
  { id: 'world_health', name: '世界卫生日', type: FestivalType.INTERNATIONAL, month: 4, day: 7, isLunar: false, isLegal: false, emoji: '🏥', color: '#FF6B6B' },
  { id: 'earth_day', name: '地球日', type: FestivalType.INTERNATIONAL, month: 4, day: 22, isLunar: false, isLegal: false, emoji: '🌍', color: '#4ECDC4' },
  
  // 5月
  { id: 'labor_day', name: '劳动节', type: FestivalType.LEGAL, month: 5, day: 1, isLunar: false, isLegal: true, emoji: '⚒️', color: '#FF6B6B', englishName: 'Labor Day' },
  { id: 'youth_day', name: '青年节', type: FestivalType.MODERN, month: 5, day: 4, isLunar: false, isLegal: false, emoji: '🎓', color: '#4ECDC4' },
  { id: 'mothers_day', name: '母亲节', type: FestivalType.WESTERN, month: 5, day: 11, isLunar: false, isLegal: false, emoji: '👩‍👧‍👦', color: '#FF69B4', englishName: 'Mother\'s Day' },
  { id: 'nurses_day', name: '国际护士节', type: FestivalType.INTERNATIONAL, month: 5, day: 12, isLunar: false, isLegal: false, emoji: '👩‍⚕️', color: '#95E1A3' },
  { id: 'family_day', name: '国际家庭日', type: FestivalType.INTERNATIONAL, month: 5, day: 15, isLunar: false, isLegal: false, emoji: '👨‍👩‍👧‍👦', color: '#FFB347' },
  { id: 'museum_day', name: '国际博物馆日', type: FestivalType.INTERNATIONAL, month: 5, day: 18, isLunar: false, isLegal: false, emoji: '🏛️', color: '#9B59B6' },
  { id: 'no_tobacco', name: '世界无烟日', type: FestivalType.INTERNATIONAL, month: 5, day: 31, isLunar: false, isLegal: false, emoji: '🚭', color: '#95E1A3' },
  
  // 6月
  { id: 'childrens_day', name: '儿童节', type: FestivalType.INTERNATIONAL, month: 6, day: 1, isLunar: false, isLegal: false, emoji: '👶', color: '#FFB347', englishName: 'Children\'s Day' },
  { id: 'environment_day', name: '世界环境日', type: FestivalType.INTERNATIONAL, month: 6, day: 5, isLunar: false, isLegal: false, emoji: '🌱', color: '#95E1A3' },
  { id: 'fathers_day', name: '父亲节', type: FestivalType.WESTERN, month: 6, day: 15, isLunar: false, isLegal: false, emoji: '👨‍👧‍👦', color: '#007AFF', englishName: 'Father\'s Day' },
  
  // 7月
  { id: 'party_day', name: '建党节', type: FestivalType.MEMORIAL, month: 7, day: 1, isLunar: false, isLegal: false, emoji: '🎊', color: '#FF6B6B' },
  { id: 'anti_war', name: '抗日战争纪念日', type: FestivalType.MEMORIAL, month: 7, day: 7, isLunar: false, isLegal: false, emoji: '🕊️', color: '#666666' },
  { id: 'world_population', name: '世界人口日', type: FestivalType.INTERNATIONAL, month: 7, day: 11, isLunar: false, isLegal: false, emoji: '👥', color: '#4ECDC4' },
  
  // 8月
  { id: 'army_day', name: '建军节', type: FestivalType.MEMORIAL, month: 8, day: 1, isLunar: false, isLegal: false, emoji: '🎖️', color: '#95E1A3' },
  
  // 9月
  { id: 'teachers_day', name: '教师节', type: FestivalType.MODERN, month: 9, day: 10, isLunar: false, isLegal: false, emoji: '👩‍🏫', color: '#4ECDC4' },
  { id: 'peace_day', name: '国际和平日', type: FestivalType.INTERNATIONAL, month: 9, day: 21, isLunar: false, isLegal: false, emoji: '🕊️', color: '#95E1A3' },
  
  // 10月
  { id: 'national_day', name: '国庆节', type: FestivalType.LEGAL, month: 10, day: 1, isLunar: false, isLegal: true, emoji: '🇨🇳', color: '#FF6B6B', englishName: 'National Day' },
  { id: 'world_elderly', name: '国际老人节', type: FestivalType.INTERNATIONAL, month: 10, day: 1, isLunar: false, isLegal: false, emoji: '👴', color: '#9B59B6' },
  { id: 'teachers_world', name: '世界教师日', type: FestivalType.INTERNATIONAL, month: 10, day: 5, isLunar: false, isLegal: false, emoji: '📚', color: '#4ECDC4' },
  { id: 'mental_health', name: '世界精神卫生日', type: FestivalType.INTERNATIONAL, month: 10, day: 10, isLunar: false, isLegal: false, emoji: '🧠', color: '#95E1A3' },
  { id: 'food_day', name: '世界粮食日', type: FestivalType.INTERNATIONAL, month: 10, day: 16, isLunar: false, isLegal: false, emoji: '🌾', color: '#FFB347' },
  { id: 'halloween', name: '万圣节', type: FestivalType.WESTERN, month: 10, day: 31, isLunar: false, isLegal: false, emoji: '🎃', color: '#FF6B6B', englishName: 'Halloween' },
  
  // 11月
  { id: 'singles_day', name: '光棍节', type: FestivalType.MODERN, month: 11, day: 11, isLunar: false, isLegal: false, emoji: '🛍️', color: '#FF6B6B' },
  { id: 'thanksgiving', name: '感恩节', type: FestivalType.WESTERN, month: 11, day: 27, isLunar: false, isLegal: false, emoji: '🦃', color: '#FFB347', englishName: 'Thanksgiving' },
  
  // 12月
  { id: 'aids_day', name: '世界艾滋病日', type: FestivalType.INTERNATIONAL, month: 12, day: 1, isLunar: false, isLegal: false, emoji: '🎗️', color: '#FF6B6B' },
  { id: 'constitution_day', name: '国家宪法日', type: FestivalType.MEMORIAL, month: 12, day: 4, isLunar: false, isLegal: false, emoji: '⚖️', color: '#4ECDC4' },
  { id: 'human_rights', name: '国际人权日', type: FestivalType.INTERNATIONAL, month: 12, day: 10, isLunar: false, isLegal: false, emoji: '✊', color: '#95E1A3' },
  { id: 'christmas', name: '圣诞节', type: FestivalType.WESTERN, month: 12, day: 25, isLunar: false, isLegal: false, emoji: '🎄', color: '#95E1A3', englishName: 'Christmas' },
];

/**
 * 二十四节气数据（基于2025年天文数据）
 */
const SOLAR_TERMS: FestivalInfo[] = [
  { id: 'lichun', name: '立春', type: FestivalType.SOLAR_TERM, month: 2, day: 4, isLunar: false, isLegal: false, emoji: '🌱', color: '#95E1A3' },
  { id: 'yushui', name: '雨水', type: FestivalType.SOLAR_TERM, month: 2, day: 19, isLunar: false, isLegal: false, emoji: '🌧️', color: '#007AFF' },
  { id: 'jingzhe', name: '惊蛰', type: FestivalType.SOLAR_TERM, month: 3, day: 6, isLunar: false, isLegal: false, emoji: '⚡', color: '#FFB347' },
  { id: 'chunfen', name: '春分', type: FestivalType.SOLAR_TERM, month: 3, day: 21, isLunar: false, isLegal: false, emoji: '⚖️', color: '#4ECDC4' },
  { id: 'qingming_solar', name: '清明', type: FestivalType.SOLAR_TERM, month: 4, day: 5, isLunar: false, isLegal: false, emoji: '🌸', color: '#95E1A3' },
  { id: 'guyu', name: '谷雨', type: FestivalType.SOLAR_TERM, month: 4, day: 20, isLunar: false, isLegal: false, emoji: '🌾', color: '#FFB347' },
  { id: 'lixia', name: '立夏', type: FestivalType.SOLAR_TERM, month: 5, day: 6, isLunar: false, isLegal: false, emoji: '☀️', color: '#FF6B6B' },
  { id: 'xiaoman', name: '小满', type: FestivalType.SOLAR_TERM, month: 5, day: 21, isLunar: false, isLegal: false, emoji: '🌾', color: '#95E1A3' },
  { id: 'mangzhong', name: '芒种', type: FestivalType.SOLAR_TERM, month: 6, day: 6, isLunar: false, isLegal: false, emoji: '🌾', color: '#FFB347' },
  { id: 'xiazhi', name: '夏至', type: FestivalType.SOLAR_TERM, month: 6, day: 22, isLunar: false, isLegal: false, emoji: '☀️', color: '#FF6B6B' },
  { id: 'xiaoshu', name: '小暑', type: FestivalType.SOLAR_TERM, month: 7, day: 7, isLunar: false, isLegal: false, emoji: '🌡️', color: '#FF6B6B' },
  { id: 'dashu', name: '大暑', type: FestivalType.SOLAR_TERM, month: 7, day: 23, isLunar: false, isLegal: false, emoji: '🔥', color: '#FF6B6B' },
  { id: 'liqiu', name: '立秋', type: FestivalType.SOLAR_TERM, month: 8, day: 8, isLunar: false, isLegal: false, emoji: '🍂', color: '#FFB347' },
  { id: 'chushu', name: '处暑', type: FestivalType.SOLAR_TERM, month: 8, day: 23, isLunar: false, isLegal: false, emoji: '🌤️', color: '#4ECDC4' },
  { id: 'bailu', name: '白露', type: FestivalType.SOLAR_TERM, month: 9, day: 8, isLunar: false, isLegal: false, emoji: '💧', color: '#007AFF' },
  { id: 'qiufen', name: '秋分', type: FestivalType.SOLAR_TERM, month: 9, day: 23, isLunar: false, isLegal: false, emoji: '⚖️', color: '#FFB347' },
  { id: 'hanlu', name: '寒露', type: FestivalType.SOLAR_TERM, month: 10, day: 8, isLunar: false, isLegal: false, emoji: '💧', color: '#007AFF' },
  { id: 'shuangjiang', name: '霜降', type: FestivalType.SOLAR_TERM, month: 10, day: 24, isLunar: false, isLegal: false, emoji: '❄️', color: '#4ECDC4' },
  { id: 'lidong', name: '立冬', type: FestivalType.SOLAR_TERM, month: 11, day: 7, isLunar: false, isLegal: false, emoji: '❄️', color: '#007AFF' },
  { id: 'xiaoxue', name: '小雪', type: FestivalType.SOLAR_TERM, month: 11, day: 22, isLunar: false, isLegal: false, emoji: '❄️', color: '#007AFF' },
  { id: 'daxue', name: '大雪', type: FestivalType.SOLAR_TERM, month: 12, day: 7, isLunar: false, isLegal: false, emoji: '❄️', color: '#007AFF' },
  { id: 'dongzhi', name: '冬至', type: FestivalType.SOLAR_TERM, month: 12, day: 22, isLunar: false, isLegal: false, emoji: '☃️', color: '#007AFF' },
  { id: 'xiaohan', name: '小寒', type: FestivalType.SOLAR_TERM, month: 1, day: 6, isLunar: false, isLegal: false, emoji: '🧊', color: '#007AFF' },
  { id: 'dahan', name: '大寒', type: FestivalType.SOLAR_TERM, month: 1, day: 20, isLunar: false, isLegal: false, emoji: '🧊', color: '#007AFF' },
];

/**
 * 节日数据管理类（2025年更新版）
 * 优化版本：添加缓存机制提升查询性能
 */
export class FestivalData2025 {
  // 缓存机制：按日期缓存节日数据（限制缓存大小防止内存泄漏）
  private static festivalCache = new Map<string, FestivalInfo[]>();
  private static legalHolidayCache = new Map<string, boolean>();
  private static readonly MAX_CACHE_SIZE = 1000; // 最大缓存条目数
  
  /**
   * 生成缓存键
   */
  private static getCacheKey(year: number, month: number, day: number, isLunar: boolean): string {
    return `${year}-${month}-${day}-${isLunar}`;
  }
  
  /**
   * 清空缓存（当数据发生变化时调用）
   */
  public static clearCache(): void {
    FestivalData2025.festivalCache.clear();
    FestivalData2025.legalHolidayCache.clear();
  }
  
  /**
   * 获取所有节日数据
   */
  public static getAllFestivals(): FestivalInfo[] {
    return [...SOLAR_FESTIVALS, ...LUNAR_FESTIVALS, ...SOLAR_TERMS];
  }

  /**
   * 获取公历节日
   */
  public static getSolarFestivals(): FestivalInfo[] {
    return SOLAR_FESTIVALS;
  }

  /**
   * 获取农历节日
   */
  public static getLunarFestivals(): FestivalInfo[] {
    return LUNAR_FESTIVALS;
  }

  /**
   * 获取二十四节气
   */
  public static getSolarTerms(): FestivalInfo[] {
    return SOLAR_TERMS;
  }

  /**
   * 获取指定日期的节日
   * 优化版本：使用缓存提升查询性能
   */
  public static getFestivals(year: number, month: number, day: number, isLunar: boolean = false): FestivalInfo[] {
    const cacheKey = FestivalData2025.getCacheKey(year, month, day, isLunar);
    
    // 检查缓存
    if (FestivalData2025.festivalCache.has(cacheKey)) {
      return FestivalData2025.festivalCache.get(cacheKey)!;
    }
    
    // 计算节日
    const festivals = isLunar ? LUNAR_FESTIVALS : SOLAR_FESTIVALS;
    const result = festivals.filter(festival => 
      festival.month === month && festival.day === day && festival.isLunar === isLunar
    );
    
    // 添加二十四节气（仅公历）
    if (!isLunar) {
      const solarTerms = SOLAR_TERMS.filter(term => 
        term.month === month && term.day === day
      );
      result.push(...solarTerms);
    }
    
    // 缓存结果（检查缓存大小限制）
    if (FestivalData2025.festivalCache.size >= FestivalData2025.MAX_CACHE_SIZE) {
      // 删除最旧的缓存条目（LRU策略的简化版本）
      const firstKey: string = FestivalData2025.festivalCache.keys().next().value as string;
      FestivalData2025.festivalCache.delete(firstKey);
    }
    FestivalData2025.festivalCache.set(cacheKey, result);
    
    return result;
  }

  /**
   * 获取指定类型的节日
   */
  public static getFestivalsByType(type: FestivalType): FestivalInfo[] {
    return FestivalData2025.getAllFestivals().filter(festival => festival.type === type);
  }

  /**
   * 获取法定节假日
   */
  public static getLegalHolidays(): FestivalInfo[] {
    return FestivalData2025.getAllFestivals().filter(festival => festival.isLegal);
  }

  /**
   * 判断指定日期是否为节日
   */
  public static isFestival(year: number, month: number, day: number): boolean {
    const solarFestivals = FestivalData2025.getFestivals(year, month, day, false);
    const lunarFestivals = FestivalData2025.getFestivals(year, month, day, true);
    return solarFestivals.length > 0 || lunarFestivals.length > 0;
  }

  /**
   * 判断指定日期是否为法定节假日
   * 优化版本：使用缓存提升查询性能
   */
  public static isLegalHoliday(year: number, month: number, day: number): boolean {
    const cacheKey = `legal-${year}-${month}-${day}`;
    
    // 检查缓存
    if (FestivalData2025.legalHolidayCache.has(cacheKey)) {
      return FestivalData2025.legalHolidayCache.get(cacheKey)!;
    }
    
    // 计算是否为法定节假日
    const festivals = FestivalData2025.getFestivals(year, month, day, false);
    const isLegal = festivals.some(festival => festival.isLegal);
    
    // 缓存结果（检查缓存大小限制）
    if (FestivalData2025.legalHolidayCache.size >= FestivalData2025.MAX_CACHE_SIZE) {
      // 删除最旧的缓存条目
      const firstKey: string = FestivalData2025.legalHolidayCache.keys().next().value as string;
      FestivalData2025.legalHolidayCache.delete(firstKey);
    }
    FestivalData2025.legalHolidayCache.set(cacheKey, isLegal);
    
    return isLegal;
  }

  /**
   * 获取节日优先级（用于显示排序）
   */
  public static getFestivalPriority(festival: FestivalInfo): number {
    if (festival.isLegal) return 1;
    if (festival.type === FestivalType.TRADITIONAL) return 2;
    if (festival.type === FestivalType.INTERNATIONAL) return 3;
    if (festival.type === FestivalType.WESTERN) return 4;
    if (festival.type === FestivalType.SOLAR_TERM) return 5;
    return 6;
  }

  /**
   * 根据ID获取节日信息
   */
  public static getFestivalById(id: string): FestivalInfo | null {
    return FestivalData2025.getAllFestivals().find(festival => festival.id === id) || null;
  }

  /**
   * 搜索节日
   */
  public static searchFestivals(keyword: string): FestivalInfo[] {
    const lowerKeyword = keyword.toLowerCase();
    return FestivalData2025.getAllFestivals().filter(festival => 
      festival.name.toLowerCase().includes(lowerKeyword) ||
      festival.englishName?.toLowerCase().includes(lowerKeyword) ||
      festival.alias?.some(alias => alias.toLowerCase().includes(lowerKeyword))
    );
  }

  /**
   * 获取下一个节日
   */
  public static getNextFestival(currentDate: Date): FestivalInfo | null {
    const currentYear = currentDate.getFullYear();
    const currentMonth = currentDate.getMonth() + 1;
    const currentDay = currentDate.getDate();
    
    // 简化实现：只检查公历节日
    const solarFestivals = SOLAR_FESTIVALS.filter(festival => {
      if (festival.month > currentMonth || 
          (festival.month === currentMonth && festival.day > currentDay)) {
        return true;
      }
      return false;
    });
    
    if (solarFestivals.length > 0) {
      // 按日期排序，返回最近的节日
      solarFestivals.sort((a, b) => {
        if (a.month !== b.month) return a.month - b.month;
        return a.day - b.day;
      });
      return solarFestivals[0];
    }
    
    // 如果当年没有更多节日，返回下年第一个节日
    const nextYearFestivals = SOLAR_FESTIVALS.sort((a, b) => {
      if (a.month !== b.month) return a.month - b.month;
      return a.day - b.day;
    });
    
    return nextYearFestivals[0] || null;
  }

  /**
   * 获取2025年农历节日映射表（用于验证）
   */
  public static get2025LunarFestivalMap(): Map<string, string> {
    const map = new Map<string, string>();
    map.set('春节', '2025年1月29日（农历正月初一）');
    map.set('元宵节', '2025年2月12日（农历正月十五）');
    map.set('龙抬头', '2025年3月1日（农历二月初二）');
    map.set('端午节', '2025年5月31日（农历五月初五）');
    map.set('七夕节', '2025年8月29日（农历七月初七）');
    map.set('中秋节', '2025年10月6日（农历八月十五）');
    map.set('重阳节', '2025年10月29日（农历九月初九）');
    return map;
  }
}

// 兼容性导出（保持与原FestivalData的兼容性）
export { FestivalData2025 as FestivalData };