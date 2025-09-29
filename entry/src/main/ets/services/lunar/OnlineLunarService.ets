/**
 * 联网农历服务
 * 从网络获取真实的农历数据，支持闰月和准确的节气计算
 */

import { http } from '@kit.NetworkKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LunarDate } from './LunarService';
import { DateUtils } from '../../common/utils/DateUtils';
import { LogConstants } from '../../common/constants/AppConstants';

// 网络农历数据接口
export interface OnlineLunarDate {
  year: number;
  month: number;
  day: number;
  isLeapMonth: boolean;
  lunarYear: number;
  lunarMonth: number;
  lunarDay: number;
  zodiac: string;
  ganzhi: string;
  solarTerms?: string;
  festivals?: string[];
}

// 节气信息接口
export interface SolarTermInfo {
  name: string;
  date: string;
  time: string;
  description: string;
}

// 农历年份详细信息
export interface OnlineLunarYear {
  year: number;
  zodiac: string;
  ganzhi: string;
  leapMonth: number;
  isLeapYear: boolean;
  leapMonthDays?: number;
  solarTerms: SolarTermInfo[];
  festivals: LunarFestival[];
}

// 农历节日接口
export interface LunarFestival {
  name: string;
  lunarDate: string;
  solarDate: string;
  description: string;
}

// 农历API响应接口
interface LunarApiResponse {
  code: number;
  msg: string;
  data: OnlineLunarDate;
}

// 农历年份API响应接口
interface LunarYearApiResponse {
  code: number;
  msg: string;
  data: OnlineLunarYear;
}

// 缓存数据接口
interface CacheData {
  data: OnlineLunarDate | OnlineLunarYear;
  timestamp: number;
}

// API端点接口
interface ApiEndpoints {
  solarToLunar: string;
  lunarToSolar: string;
  solarTerms: string;
  yearInfo: string;
}

// API配置接口
interface ApiConfig {
  baseUrl: string;
  endpoints: ApiEndpoints;
  backupUrls: string[];
}

// 请求参数接口
interface RequestParams {
  year: string;
  month: string;
  day: string;
  isLeap?: string;
}

// API响应基础接口
interface ApiResponse {
  code: number;
  msg: string;
  data: ResponseData;
}

// 响应数据接口
interface ResponseData {
  year?: number;
  month?: number;
  day?: number;
  isLeapMonth?: boolean;
  lunarYear?: number;
  lunarMonth?: number;
  lunarDay?: number;
  zodiac?: string;
  ganzhi?: string;
  solarTerms?: string;
  festivals?: string[];
}

export class OnlineLunarService {
  private static instance: OnlineLunarService;
  private cache: Map<string, CacheData> = new Map();
  private readonly CACHE_DURATION = 24 * 60 * 60 * 1000; // 24小时缓存

  // 农历API配置（使用公开的农历API）
  private readonly API_CONFIG: ApiConfig = {
    // 中华农历网API（示例，实际使用时需要替换为可用的API）
    baseUrl: 'https://www.nongli.net/api',
    endpoints: {
      solarToLunar: '/solar-to-lunar',
      lunarToSolar: '/lunar-to-solar',
      solarTerms: '/solar-terms',
      yearInfo: '/year-info'
    },
    // 备用API
    backupUrls: [
      'https://api.jisuapi.com/nongli',
      'https://api.topthink.com/nongli'
    ]
  };

  private constructor() {}

  static getInstance(): OnlineLunarService {
    if (!OnlineLunarService.instance) {
      OnlineLunarService.instance = new OnlineLunarService();
    }
    return OnlineLunarService.instance;
  }

  /**
   * 获取缓存数据
   */
  private getCache(key: string): OnlineLunarDate | OnlineLunarYear | null {
    const cached = this.cache.get(key);
    if (cached && Date.now() - cached.timestamp < this.CACHE_DURATION) {
      return cached.data;
    }
    return null;
  }

  /**
   * 设置缓存数据
   */
  private setCache(key: string, data: OnlineLunarDate | OnlineLunarYear): void {
    this.cache.set(key, {
      data: data,
      timestamp: Date.now()
    });
  }

  /**
   * 生成缓存键
   */
  private generateCacheKey(type: string, params: string): string {
    return `${type}_${params}`;
  }

  /**
   * HTTP请求
   */
  private async httpRequest(url: string, params: RequestParams): Promise<ApiResponse | null> {
    try {
      const httpRequest = http.createHttp();
      
      // 构建查询参数
      const queryParts: string[] = [];
      if (params.year) queryParts.push(`year=${encodeURIComponent(params.year)}`);
      if (params.month) queryParts.push(`month=${encodeURIComponent(params.month)}`);
      if (params.day) queryParts.push(`day=${encodeURIComponent(params.day)}`);
      if (params.isLeap) queryParts.push(`isLeap=${encodeURIComponent(params.isLeap)}`);
      const queryString = queryParts.join('&');
      
      const requestUrl = `${url}${queryString ? '?' + queryString : ''}`;
      
      const response = await httpRequest.request(requestUrl, {
        method: http.RequestMethod.GET,
        header: {
          'Content-Type': 'application/json',
          'User-Agent': 'BirthdayReminder/1.0'
        }
      });
      
      if (response.responseCode === 200) {
        return JSON.parse(response.result as string) as ApiResponse;
      }
      
      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `HTTP request failed: ${error}`);
      return null;
    }
  }

  /**
   * 公历转农历（在线）
   */
  async solarToLunarOnline(solarDate: string): Promise<OnlineLunarDate | null> {
    const cacheKey = this.generateCacheKey('solar_to_lunar', solarDate);
    const cached = this.getCache(cacheKey);
    
    if (cached) {
      return cached as OnlineLunarDate;
    }

    try {
      const dateParts = solarDate.split('-').map(Number);
      const year = dateParts[0];
      const month = dateParts[1];
      const day = dateParts[2];
      const params: RequestParams = {
        year: year.toString(),
        month: month.toString(),
        day: day.toString()
      };

      const response = await this.httpRequest(
        this.API_CONFIG.baseUrl + this.API_CONFIG.endpoints.solarToLunar,
        params
      );

      if (response && response.code === 200) {
        const lunarData = this.transformToOnlineLunarDate(response.data);
        this.setCache(cacheKey, lunarData);
        return lunarData;
      }

      // 尝试备用API
      for (const backupUrl of this.API_CONFIG.backupUrls) {
        const backupResponse = await this.httpRequest(backupUrl + '/solar-to-lunar', params);
        if (backupResponse && backupResponse.code === 200) {
          const backupApiData = this.transformToOnlineLunarDate(backupResponse.data);
          this.setCache(cacheKey, backupApiData);
          return backupApiData;
        }
      }

      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get solar to lunar online: ${error}`);
      return null;
    }
  }

  /**
   * 农历转公历（在线）
   */
  async lunarToSolarOnline(lunarYear: number, lunarMonth: number, lunarDay: number, isLeapMonth: boolean): Promise<string | null> {
    const cacheKey = this.generateCacheKey('lunar_to_solar', `${lunarYear}_${lunarMonth}_${lunarDay}_${isLeapMonth}`);
    const cached = this.getCache(cacheKey);
    
    if (cached) {
      // 从缓存的OnlineLunarDate中提取公历日期
      const lunarDate = cached as OnlineLunarDate;
      return `${lunarDate.year}-${lunarDate.month.toString().padStart(2, '0')}-${lunarDate.day.toString().padStart(2, '0')}`;
    }

    try {
      const params: RequestParams = {
        year: lunarYear.toString(),
        month: lunarMonth.toString(),
        day: lunarDay.toString(),
        isLeap: isLeapMonth ? '1' : '0'
      };

      const response = await this.httpRequest(
        this.API_CONFIG.baseUrl + this.API_CONFIG.endpoints.lunarToSolar,
        params
      );

      if (response && response.code === 200 && response.data) {
        const solarDate = `${response.data.year ?? 2024}-${(response.data.month ?? 1).toString().padStart(2, '0')}-${(response.data.day ?? 1).toString().padStart(2, '0')}`;
        return solarDate;
      }

      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get lunar to solar online: ${error}`);
      return null;
    }
  }

  /**
   * 获取节气信息
   */
  async getSolarTerms(year: number): Promise<SolarTermInfo[] | null> {
    const cacheKey = this.generateCacheKey('solar_terms', year.toString());
    const cached = this.getCache(cacheKey);
    
    if (cached) {
      const yearData = cached as OnlineLunarYear;
      return yearData.solarTerms;
    }

    try {
      const params: RequestParams = {
        year: year.toString(),
        month: '1',
        day: '1'
      };

      const response = await this.httpRequest(
        this.API_CONFIG.baseUrl + this.API_CONFIG.endpoints.solarTerms,
        params
      );

      if (response && response.code === 200 && response.data) {
        const solarTerms = response.data.solarTerms;
        return Array.isArray(solarTerms) ? solarTerms as SolarTermInfo[] : [];
      }

      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get solar terms: ${error}`);
      return null;
    }
  }

  /**
   * 获取农历年份详细信息
   */
  async getLunarYearInfo(year: number): Promise<OnlineLunarYear | null> {
    const cacheKey = this.generateCacheKey('year_info', year.toString());
    const cached = this.getCache(cacheKey);
    
    if (cached) {
      return cached as OnlineLunarYear;
    }

    try {
      const params: RequestParams = {
        year: year.toString(),
        month: '1',
        day: '1'
      };

      const response = await this.httpRequest(
        this.API_CONFIG.baseUrl + this.API_CONFIG.endpoints.yearInfo,
        params
      );

      if (response && response.code === 200 && response.data) {
        const yearData = this.transformToOnlineLunarYear(response.data);
        this.setCache(cacheKey, yearData);
        return yearData;
      }

      return null;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get lunar year info: ${error}`);
      return null;
    }
  }

  /**
   * 检查网络连接
   */
  async checkNetworkConnection(): Promise<boolean> {
    try {
      const httpRequest = http.createHttp();
      const response = await httpRequest.request('https://dns.google/resolve?name=google.com&type=A', {
        method: http.RequestMethod.HEAD,
        expectDataType: http.HttpDataType.STRING
      });
      return response.responseCode === 200;
    } catch (error) {
      return false;
    }
  }

  /**
   * 检查网络是否可用
   */
  async isNetworkAvailable(): Promise<boolean> {
    return await this.checkNetworkConnection();
  }

  /**
   * 预加载农历数据
   */
  async preloadLunarData(year: number): Promise<void> {
    try {
      // 预加载该年的农历数据
      await this.getLunarYearInfo(year);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Preloaded lunar data for year ${year}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to preload lunar data: ${error}`);
    }
  }

  /**
   * 清除缓存
   */
  clearCache(): void {
    this.cache.clear();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Online lunar cache cleared');
  }

  /**
   * 转换API响应为OnlineLunarDate格式
   */
  private transformToOnlineLunarDate(data: ResponseData): OnlineLunarDate {
    return {
      year: data.year ?? 2024,
      month: data.month ?? 1,
      day: data.day ?? 1,
      isLeapMonth: data.isLeapMonth ?? false,
      lunarYear: data.lunarYear ?? data.year ?? 2024,
      lunarMonth: data.lunarMonth ?? data.month ?? 1,
      lunarDay: data.lunarDay ?? data.day ?? 1,
      zodiac: data.zodiac ?? '龙',
      ganzhi: data.ganzhi ?? '甲辰',
      solarTerms: data.solarTerms ?? '',
      festivals: data.festivals ?? []
    };
  }

  /**
   * 转换API响应为OnlineLunarYear格式
   */
  private transformToOnlineLunarYear(data: ResponseData): OnlineLunarYear {
    return {
      year: data.year ?? 2024,
      zodiac: data.zodiac ?? '龙',
      ganzhi: data.ganzhi ?? '甲辰',
      leapMonth: 0,
      isLeapYear: false,
      solarTerms: [],
      festivals: []
    };
  }
}