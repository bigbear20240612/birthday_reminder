/**
 * 语言检测器
 * 提供系统语言检测、用户偏好分析、智能语言推荐功能
 */

import { systemParameter } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { SupportedLanguage, LanguageInfo } from './I18nManager';
import { LogConstants } from '../constants/AppConstants';

/**
 * 语言检测结果接口
 */
export interface LanguageDetectionResult {
  detectedLanguage: SupportedLanguage;
  confidence: number;
  source: DetectionSource;
  alternatives: SupportedLanguage[];
  systemLanguage?: string;
  region?: string;
}

/**
 * 检测源枚举
 */
export enum DetectionSource {
  SYSTEM_LOCALE = 'system_locale',
  USER_PREFERENCE = 'user_preference',
  REGION_BASED = 'region_based',
  FALLBACK = 'fallback'
}

/**
 * 用户语言偏好接口
 */
export interface UserLanguagePreference {
  preferredLanguages: SupportedLanguage[];
  regionPreference: string;
  lastUsedLanguage?: SupportedLanguage;
  usageHistory: LanguageUsageRecord[];
}

/**
 * 语言使用记录接口
 */
export interface LanguageUsageRecord {
  language: SupportedLanguage;
  timestamp: string;
  duration: number; // 使用时长（分钟）
  source: DetectionSource;
}

export class LanguageDetector {
  private static instance: LanguageDetector;
  private context: Context | null = null;

  // 语言映射表 - 系统语言代码到应用支持语言的映射
  private languageMapping: Map<string, SupportedLanguage> = new Map([
    // 中文
    ['zh-CN', SupportedLanguage.ZH_CN],
    ['zh-Hans', SupportedLanguage.ZH_CN],
    ['zh-Hans-CN', SupportedLanguage.ZH_CN],
    ['zh-TW', SupportedLanguage.ZH_TW],
    ['zh-Hant', SupportedLanguage.ZH_TW],
    ['zh-Hant-TW', SupportedLanguage.ZH_TW],
    ['zh-HK', SupportedLanguage.ZH_TW],
    ['zh-MO', SupportedLanguage.ZH_TW],

    // 英语
    ['en', SupportedLanguage.EN_US],
    ['en-US', SupportedLanguage.EN_US],
    ['en-GB', SupportedLanguage.EN_GB],
    ['en-UK', SupportedLanguage.EN_GB],
    ['en-AU', SupportedLanguage.EN_GB],
    ['en-CA', SupportedLanguage.EN_US],
    ['en-NZ', SupportedLanguage.EN_GB],

    // 日语
    ['ja', SupportedLanguage.JA_JP],
    ['ja-JP', SupportedLanguage.JA_JP],

    // 韩语
    ['ko', SupportedLanguage.KO_KR],
    ['ko-KR', SupportedLanguage.KO_KR],

    // 法语
    ['fr', SupportedLanguage.FR_FR],
    ['fr-FR', SupportedLanguage.FR_FR],
    ['fr-CA', SupportedLanguage.FR_FR],
    ['fr-BE', SupportedLanguage.FR_FR],
    ['fr-CH', SupportedLanguage.FR_FR],

    // 德语
    ['de', SupportedLanguage.DE_DE],
    ['de-DE', SupportedLanguage.DE_DE],
    ['de-AT', SupportedLanguage.DE_DE],
    ['de-CH', SupportedLanguage.DE_DE],

    // 西班牙语
    ['es', SupportedLanguage.ES_ES],
    ['es-ES', SupportedLanguage.ES_ES],
    ['es-MX', SupportedLanguage.ES_ES],
    ['es-AR', SupportedLanguage.ES_ES],

    // 意大利语
    ['it', SupportedLanguage.IT_IT],
    ['it-IT', SupportedLanguage.IT_IT],

    // 俄语
    ['ru', SupportedLanguage.RU_RU],
    ['ru-RU', SupportedLanguage.RU_RU],

    // 葡萄牙语
    ['pt', SupportedLanguage.PT_PT],
    ['pt-PT', SupportedLanguage.PT_PT],
    ['pt-BR', SupportedLanguage.PT_PT],

    // 阿拉伯语
    ['ar', SupportedLanguage.AR_SA],
    ['ar-SA', SupportedLanguage.AR_SA],
    ['ar-AE', SupportedLanguage.AR_SA],
    ['ar-EG', SupportedLanguage.AR_SA],

    // 印地语
    ['hi', SupportedLanguage.HI_IN],
    ['hi-IN', SupportedLanguage.HI_IN],

    // 泰语
    ['th', SupportedLanguage.TH_TH],
    ['th-TH', SupportedLanguage.TH_TH]
  ]);

  // 地区到语言的映射
  private regionMapping: Map<string, SupportedLanguage> = new Map([
    ['CN', SupportedLanguage.ZH_CN],
    ['TW', SupportedLanguage.ZH_TW],
    ['HK', SupportedLanguage.ZH_TW],
    ['MO', SupportedLanguage.ZH_TW],
    ['US', SupportedLanguage.EN_US],
    ['GB', SupportedLanguage.EN_GB],
    ['UK', SupportedLanguage.EN_GB],
    ['AU', SupportedLanguage.EN_GB],
    ['CA', SupportedLanguage.EN_US],
    ['JP', SupportedLanguage.JA_JP],
    ['KR', SupportedLanguage.KO_KR],
    ['FR', SupportedLanguage.FR_FR],
    ['DE', SupportedLanguage.DE_DE],
    ['ES', SupportedLanguage.ES_ES],
    ['IT', SupportedLanguage.IT_IT],
    ['RU', SupportedLanguage.RU_RU],
    ['PT', SupportedLanguage.PT_PT],
    ['BR', SupportedLanguage.PT_PT],
    ['SA', SupportedLanguage.AR_SA],
    ['AE', SupportedLanguage.AR_SA],
    ['IN', SupportedLanguage.HI_IN],
    ['TH', SupportedLanguage.TH_TH]
  ]);

  private constructor() {}

  public static getInstance(): LanguageDetector {
    if (!LanguageDetector.instance) {
      LanguageDetector.instance = new LanguageDetector();
    }
    return LanguageDetector.instance;
  }

  /**
   * 初始化语言检测器
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'LanguageDetector initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize LanguageDetector: ${error}`);
      throw error;
    }
  }

  /**
   * 检测最佳语言
   */
  async detectBestLanguage(): Promise<LanguageDetectionResult> {
    try {
      // 1. 检测系统语言
      const systemResult = await this.detectSystemLanguage();
      
      // 2. 检测地区偏好
      const regionResult = await this.detectRegionLanguage();
      
      // 3. 综合分析
      const finalResult = this.combineDetectionResults([systemResult, regionResult]);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Detected language: ${finalResult.detectedLanguage} (confidence: ${finalResult.confidence})`);
      
      return finalResult;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to detect best language: ${error}`);
      
      // 返回默认结果
      return {
        detectedLanguage: SupportedLanguage.ZH_CN,
        confidence: 0.1,
        source: DetectionSource.FALLBACK,
        alternatives: [SupportedLanguage.EN_US]
      };
    }
  }

  /**
   * 检测系统语言
   */
  async detectSystemLanguage(): Promise<LanguageDetectionResult> {
    try {
      // 获取系统语言设置
      const systemLanguage = await this.getSystemLanguage();
      const systemRegion = await this.getSystemRegion();
      
      // 映射到支持的语言
      const mappedLanguage = this.mapSystemLanguage(systemLanguage);
      
      // 计算置信度
      const confidence = this.calculateConfidence(systemLanguage, mappedLanguage);
      
      // 生成备选语言
      const alternatives = this.generateAlternatives(mappedLanguage, systemRegion);
      
      return {
        detectedLanguage: mappedLanguage,
        confidence,
        source: DetectionSource.SYSTEM_LOCALE,
        alternatives,
        systemLanguage,
        region: systemRegion
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to detect system language: ${error}`);
      
      return {
        detectedLanguage: SupportedLanguage.ZH_CN,
        confidence: 0.1,
        source: DetectionSource.FALLBACK,
        alternatives: [SupportedLanguage.EN_US]
      };
    }
  }

  /**
   * 检测地区语言
   */
  async detectRegionLanguage(): Promise<LanguageDetectionResult> {
    try {
      const region = await this.getSystemRegion();
      const mappedLanguage = this.regionMapping.get(region) || SupportedLanguage.EN_US;
      
      return {
        detectedLanguage: mappedLanguage,
        confidence: 0.6,
        source: DetectionSource.REGION_BASED,
        alternatives: this.generateAlternatives(mappedLanguage, region),
        region
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to detect region language: ${error}`);
      
      return {
        detectedLanguage: SupportedLanguage.EN_US,
        confidence: 0.1,
        source: DetectionSource.FALLBACK,
        alternatives: [SupportedLanguage.ZH_CN]
      };
    }
  }

  /**
   * 检测用户偏好语言
   */
  async detectUserPreferredLanguage(userPreference: UserLanguagePreference): Promise<LanguageDetectionResult> {
    try {
      const preferredLanguage = userPreference.preferredLanguages[0] || SupportedLanguage.ZH_CN;
      const alternatives = userPreference.preferredLanguages.slice(1);
      
      return {
        detectedLanguage: preferredLanguage,
        confidence: 0.9,
        source: DetectionSource.USER_PREFERENCE,
        alternatives
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to detect user preferred language: ${error}`);
      throw error;
    }
  }

  /**
   * 智能语言推荐
   */
  async recommendLanguages(currentLanguage: SupportedLanguage): Promise<SupportedLanguage[]> {
    try {
      const recommendations: SupportedLanguage[] = [];
      
      // 1. 基于系统语言推荐
      const systemResult = await this.detectSystemLanguage();
      if (systemResult.detectedLanguage !== currentLanguage) {
        recommendations.push(systemResult.detectedLanguage);
      }
      
      // 2. 基于地区推荐
      const regionResult = await this.detectRegionLanguage();
      if (regionResult.detectedLanguage !== currentLanguage && 
          !recommendations.includes(regionResult.detectedLanguage)) {
        recommendations.push(regionResult.detectedLanguage);
      }
      
      // 3. 添加通用推荐
      const universalRecommendations = this.getUniversalRecommendations(currentLanguage);
      universalRecommendations.forEach(lang => {
        if (!recommendations.includes(lang)) {
          recommendations.push(lang);
        }
      });
      
      return recommendations.slice(0, 3); // 最多推荐3个语言
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to recommend languages: ${error}`);
      return [];
    }
  }

  /**
   * 验证语言支持
   */
  validateLanguageSupport(language: string): boolean {
    return this.languageMapping.has(language) || 
           Object.values(SupportedLanguage).includes(language as SupportedLanguage);
  }

  /**
   * 获取语言相似度
   */
  calculateLanguageSimilarity(lang1: SupportedLanguage, lang2: SupportedLanguage): number {
    // 相同语言族的相似度较高
    const languageFamilies: SupportedLanguage[][] = [
      [SupportedLanguage.ZH_CN, SupportedLanguage.ZH_TW],
      [SupportedLanguage.EN_US, SupportedLanguage.EN_GB],
      // 可以添加更多语言族
    ];
    
    if (lang1 === lang2) {
      return 1.0;
    }
    
    for (const family of languageFamilies) {
      if (family.includes(lang1) && family.includes(lang2)) {
        return 0.8;
      }
    }
    
    return 0.1; // 不相关语言的默认相似度
  }

  // 私有方法

  /**
   * 获取系统语言
   */
  private async getSystemLanguage(): Promise<string> {
    try {
      // 使用系统参数获取语言设置
      const language = await systemParameter.getSync('const.global.language');
      return language || 'zh-CN';
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get system language: ${error}`);
      return 'zh-CN';
    }
  }

  /**
   * 获取系统地区
   */
  private async getSystemRegion(): Promise<string> {
    try {
      const region = await systemParameter.getSync('const.global.region');
      return region || 'CN';
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get system region: ${error}`);
      return 'CN';
    }
  }

  /**
   * 映射系统语言到支持的语言
   */
  private mapSystemLanguage(systemLanguage: string): SupportedLanguage {
    // 直接匹配
    if (this.languageMapping.has(systemLanguage)) {
      return this.languageMapping.get(systemLanguage)!;
    }
    
    // 模糊匹配 - 只取语言代码部分
    const languageCode = systemLanguage.split('-')[0];
    for (const [key, value] of this.languageMapping.entries()) {
      if (key.startsWith(languageCode)) {
        return value;
      }
    }
    
    // 默认返回中文
    return SupportedLanguage.ZH_CN;
  }

  /**
   * 计算检测置信度
   */
  private calculateConfidence(systemLanguage: string, mappedLanguage: SupportedLanguage): number {
    // 直接匹配的置信度最高
    if (this.languageMapping.get(systemLanguage) === mappedLanguage) {
      return 0.95;
    }
    
    // 语言代码匹配的置信度中等
    const languageCode = systemLanguage.split('-')[0];
    const mappedLanguageCode = mappedLanguage.split('-')[0];
    if (languageCode === mappedLanguageCode) {
      return 0.8;
    }
    
    // 默认匹配的置信度较低
    return 0.3;
  }

  /**
   * 生成备选语言
   */
  private generateAlternatives(primaryLanguage: SupportedLanguage, region?: string): SupportedLanguage[] {
    const alternatives: SupportedLanguage[] = [];
    
    // 基于地区添加备选
    if (region && this.regionMapping.has(region)) {
      const regionLanguage = this.regionMapping.get(region)!;
      if (regionLanguage !== primaryLanguage) {
        alternatives.push(regionLanguage);
      }
    }
    
    // 添加通用备选语言
    const universalAlternatives = [SupportedLanguage.EN_US, SupportedLanguage.ZH_CN];
    universalAlternatives.forEach(lang => {
      if (lang !== primaryLanguage && !alternatives.includes(lang)) {
        alternatives.push(lang);
      }
    });
    
    return alternatives.slice(0, 3); // 最多3个备选
  }

  /**
   * 综合分析检测结果
   */
  private combineDetectionResults(results: LanguageDetectionResult[]): LanguageDetectionResult {
    if (results.length === 0) {
      return {
        detectedLanguage: SupportedLanguage.ZH_CN,
        confidence: 0.1,
        source: DetectionSource.FALLBACK,
        alternatives: [SupportedLanguage.EN_US]
      };
    }
    
    // 按置信度排序
    results.sort((a, b) => b.confidence - a.confidence);
    
    const bestResult = results[0];
    const alternatives: SupportedLanguage[] = [];
    
    // 收集所有备选语言
    results.forEach(result => {
      if (result.detectedLanguage !== bestResult.detectedLanguage && 
          !alternatives.includes(result.detectedLanguage)) {
        alternatives.push(result.detectedLanguage);
      }
      
      result.alternatives.forEach(alt => {
        if (!alternatives.includes(alt) && alt !== bestResult.detectedLanguage) {
          alternatives.push(alt);
        }
      });
    });
    
    return {
      ...bestResult,
      alternatives: alternatives.slice(0, 3)
    };
  }

  /**
   * 获取通用推荐语言
   */
  private getUniversalRecommendations(currentLanguage: SupportedLanguage): SupportedLanguage[] {
    const universalLanguages = [
      SupportedLanguage.EN_US,
      SupportedLanguage.ZH_CN,
      SupportedLanguage.JA_JP,
      SupportedLanguage.KO_KR
    ];
    
    return universalLanguages.filter(lang => lang !== currentLanguage);
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      this.context = null;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'LanguageDetector cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup LanguageDetector: ${error}`);
    }
  }
}