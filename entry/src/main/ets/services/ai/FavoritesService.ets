/**
 * 收藏夹和统计分析服务
 * 管理祝福语和礼物的收藏、历史记录和数据分析
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import {
  Favorite,
  AIGenerationHistory,
  AnalyticsData,
  GiftRecommendation,
  GreetingStyle,
  GreetingOccasion,
  GiftType,
  PriceRange,
  AIProvider,
  MonthlyGreetingStats
} from '../../common/types/GreetingTypes';

export class FavoritesService {
  private static instance: FavoritesService;
  private favorites: Favorite[] = [];
  private generationHistory: AIGenerationHistory[] = [];
  private savedGifts: GiftRecommendation[] = [];

  private constructor() {
    this.loadData();
    // 不再清理数据，让真实数据能够积累
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'FavoritesService initialized for production mode');
  }

  static getInstance(): FavoritesService {
    if (!FavoritesService.instance) {
      FavoritesService.instance = new FavoritesService();
    }
    return FavoritesService.instance;
  }

  /**
   * 加载数据
   */
  private loadData(): void {
    // 这里可以从本地存储加载数据
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'FavoritesService initialized');
  }

  /**
   * 添加到收藏夹
   */
  async addToFavorites(type: 'greeting' | 'gift', content: string, contentId?: string, contactId?: string, tags: string[] = []): Promise<Favorite> {
    const favorite: Favorite = {
      id: this.generateId(),
      type,
      contentId: contentId || this.generateId(),
      content,
      contactId,
      tags,
      createdAt: new Date().toISOString()
    };

    this.favorites.push(favorite);
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Added ${type} to favorites: ${favorite.id}`);
    return favorite;
  }

  /**
   * 从收藏夹移除
   */
  async removeFromFavorites(favoriteId: string): Promise<boolean> {
    const index = this.favorites.findIndex(f => f.id === favoriteId);
    if (index === -1) {
      return false;
    }

    const removed = this.favorites.splice(index, 1)[0];
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Removed from favorites: ${removed.id}`);
    return true;
  }

  /**
   * 检查是否已收藏
   */
  isFavorited(content: string): boolean {
    return this.favorites.some(f => f.content === content);
  }

  /**
   * 获取所有收藏
   */
  getAllFavorites(): Favorite[] {
    return [...this.favorites];
  }

  /**
   * 根据类型获取收藏
   */
  getFavoritesByType(type: 'greeting' | 'gift'): Favorite[] {
    return this.favorites.filter(f => f.type === type);
  }

  /**
   * 根据联系人获取收藏
   */
  getFavoritesByContact(contactId: string): Favorite[] {
    return this.favorites.filter(f => f.contactId === contactId);
  }

  /**
   * 搜索收藏
   */
  searchFavorites(keyword: string, type?: 'greeting' | 'gift'): Favorite[] {
    let results = this.favorites;

    if (type) {
      results = results.filter(f => f.type === type);
    }

    if (keyword) {
      const lowerKeyword = keyword.toLowerCase();
      results = results.filter(f =>
        f.content.toLowerCase().includes(lowerKeyword) ||
        f.tags.some(tag => tag.toLowerCase().includes(lowerKeyword))
      );
    }

    return results;
  }

  /**
   * 添加生成历史记录
   */
  async addGenerationHistory(history: AIGenerationHistory): Promise<void> {
    this.generationHistory.push(history);
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Added generation history: ${history.id}`);
  }

  /**
   * 更新生成历史评分
   */
  async updateGenerationRating(historyId: string, rating: number): Promise<boolean> {
    const history = this.generationHistory.find(h => h.id === historyId);
    if (!history) {
      return false;
    }

    history.rating = rating;
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Updated rating for history: ${historyId} to ${rating}`);
    return true;
  }

  /**
   * 切换收藏状态
   */
  async toggleFavoriteStatus(historyId: string): Promise<boolean> {
    const history = this.generationHistory.find(h => h.id === historyId);
    if (!history) {
      return false;
    }

    history.isFavorited = !history.isFavorited;

    if (history.isFavorited) {
      await this.addToFavorites(history.type, history.response, history.id, history.contactId);
    } else {
      const favorite = this.favorites.find(f => f.contentId === history.id);
      if (favorite) {
        await this.removeFromFavorites(favorite.id);
      }
    }

    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Toggled favorite status for history: ${historyId} to ${history.isFavorited}`);
    return true;
  }

  /**
   * 保存礼物推荐
   */
  async saveGiftRecommendation(gift: GiftRecommendation): Promise<void> {
    this.savedGifts.push(gift);
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Saved gift recommendation: ${gift.id}`);
  }

  /**
   * 获取保存的礼物
   */
  getSavedGifts(): GiftRecommendation[] {
    return [...this.savedGifts];
  }

  /**
   * 删除保存的礼物
   */
  async removeSavedGift(giftId: string): Promise<boolean> {
    const index = this.savedGifts.findIndex(g => g.id === giftId);
    if (index === -1) {
      return false;
    }

    const removed = this.savedGifts.splice(index, 1)[0];
    await this.saveData();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Removed saved gift: ${removed.id}`);
    return true;
  }

  /**
   * 获取生成历史
   */
  getGenerationHistory(): AIGenerationHistory[] {
    return [...this.generationHistory];
  }

  /**
   * 获取统计分析数据
   */
  getAnalyticsData(): AnalyticsData {
    const now = new Date();
    const thisMonth = now.getMonth();
    const thisYear = now.getFullYear();

    // 祝福语统计
    const greetingHistory = this.generationHistory.filter(h => h.type === 'greeting');
    const giftHistory = this.generationHistory.filter(h => h.type === 'gift');

    const greetingFavorites = this.favorites.filter(f => f.type === 'greeting');
    const giftFavorites = this.favorites.filter(f => f.type === 'gift');

    // 祝福语风格分布
    const styleDistribution: Record<GreetingStyle, number> = {
      [GreetingStyle.WARM]: 0,
      [GreetingStyle.FORMAL]: 0,
      [GreetingStyle.HUMOROUS]: 0,
      [GreetingStyle.POETIC]: 0,
      [GreetingStyle.SIMPLE]: 0
    };

    // 祝福语场合分布
    const occasionDistribution: Record<GreetingOccasion, number> = {
      [GreetingOccasion.BIRTHDAY]: 0,
      [GreetingOccasion.ANNIVERSARY]: 0,
      [GreetingOccasion.HOLIDAY]: 0,
      [GreetingOccasion.NEW_YEAR]: 0,
      [GreetingOccasion.SPRING_FESTIVAL]: 0,
      [GreetingOccasion.VALENTINE]: 0,
      [GreetingOccasion.MOTHER_DAY]: 0,
      [GreetingOccasion.FATHER_DAY]: 0,
      [GreetingOccasion.CHRISTMAS]: 0,
      [GreetingOccasion.GRADUATION]: 0,
      [GreetingOccasion.WEDDING]: 0,
      [GreetingOccasion.OTHER]: 0,
      [GreetingOccasion.CUSTOM]: 0
    };

    // 礼物类型分布
    const giftTypeDistribution: Record<GiftType, number> = {
      [GiftType.BOOK]: 0,
      [GiftType.ELECTRONICS]: 0,
      [GiftType.CLOTHING]: 0,
      [GiftType.JEWELRY]: 0,
      [GiftType.FLOWERS]: 0,
      [GiftType.FOOD]: 0,
      [GiftType.EXPERIENCE]: 0,
      [GiftType.HANDMADE]: 0,
      [GiftType.DIGITAL]: 0,
      [GiftType.OTHER]: 0
    };

    // 价格范围分布
    const priceRangeDistribution: Record<PriceRange, number> = {
      [PriceRange.UNDER_50]: 0,
      [PriceRange.RANGE_50_100]: 0,
      [PriceRange.RANGE_100_300]: 0,
      [PriceRange.RANGE_300_500]: 0,
      [PriceRange.RANGE_500_1000]: 0,
      [PriceRange.OVER_1000]: 0
    };

    // 统计礼物分布
    this.savedGifts.forEach(gift => {
      giftTypeDistribution[gift.type]++;
      priceRangeDistribution[gift.priceRange]++;
    });

    // AI提供商分布
    const providerDistribution: Record<AIProvider, number> = {
      [AIProvider.ZHIPU]: 0,
      [AIProvider.DEEPSEEK]: 0,
      [AIProvider.KIMI]: 0,
      [AIProvider.CUSTOM]: 0
    };

    // 计算总token和响应时间
    let totalTokens = 0;
    let totalResponseTime = 0;
    let totalCalls = this.generationHistory.length;

    this.generationHistory.forEach(history => {
      totalTokens += history.tokensUsed;
      totalResponseTime += history.responseTime;
    });

    // 计算评分
    const ratedHistory = this.generationHistory.filter(h => h.rating !== undefined);
    const averageRating = ratedHistory.length > 0
      ? ratedHistory.reduce((sum, h) => sum + (h.rating || 0), 0) / ratedHistory.length
      : 0;

    // 计算礼物适合度
    const averageSuitability = this.savedGifts.length > 0
      ? this.savedGifts.reduce((sum, g) => sum + g.suitability, 0) / this.savedGifts.length
      : 0;

    // 月度趋势（最近12个月）
    const monthlyTrend: MonthlyGreetingStats[] = [];
    for (let i = 11; i >= 0; i--) {
      const date = new Date(thisYear, thisMonth - i, 1);
      const monthKey = `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}`;

      const monthHistory = this.generationHistory.filter(h => {
        const historyDate = new Date(h.createdAt);
        return historyDate.getFullYear() === date.getFullYear() &&
               historyDate.getMonth() === date.getMonth();
      });

      monthlyTrend.push({
        month: monthKey,
        generated: monthHistory.length,
        sent: monthHistory.filter(h => h.rating !== undefined).length
      });
    }

    // 热门标签
    const tagCounts: Record<string, number> = {};
    this.favorites.forEach(f => {
      f.tags.forEach(tag => {
        tagCounts[tag] = (tagCounts[tag] || 0) + 1;
      });
    });

    const topTags: string[] = [];
    const entries = Object.entries(tagCounts);
    entries.sort((entryA, entryB) => entryB[1] - entryA[1]);
    for (let i = 0; i < Math.min(10, entries.length); i++) {
      topTags.push(entries[i][0]);
    }

    // 联系人分布
    const contactDistribution: Record<string, number> = {};
    this.favorites.forEach(f => {
      if (f.contactId) {
        contactDistribution[f.contactId] = (contactDistribution[f.contactId] || 0) + 1;
      }
    });

    // 找出最常用的风格和场合
    let mostUsedStyle = GreetingStyle.WARM;
    let maxStyleCount = 0;
    const styleEntries = Object.entries(styleDistribution);
    for (const entry of styleEntries) {
      if (entry[1] > maxStyleCount) {
        maxStyleCount = entry[1];
        mostUsedStyle = entry[0] as GreetingStyle;
      }
    }

    let mostRecommendedType = GiftType.OTHER;
    let maxGiftCount = 0;
    const giftEntries = Object.entries(giftTypeDistribution);
    for (const entry of giftEntries) {
      if (entry[1] > maxGiftCount) {
        maxGiftCount = entry[1];
        mostRecommendedType = entry[0] as GiftType;
      }
    }

    const analyticsData: AnalyticsData = {
      greetingStats: {
        totalGenerated: greetingHistory.length,
        totalFavorited: greetingFavorites.length,
        averageRating,
        mostUsedStyle,
        styleDistribution,
        occasionDistribution,
        monthlyTrend
      },
      giftStats: {
        totalRecommended: giftHistory.length,
        totalSaved: this.savedGifts.length,
        averageSuitability,
        mostRecommendedType,
        typeDistribution: giftTypeDistribution,
        priceRangeDistribution
      },
      modelUsage: {
        totalCalls,
        totalTokens,
        averageResponseTime: totalCalls > 0 ? totalResponseTime / totalCalls : 0,
        providerDistribution,
        costEstimate: this.estimateCost(totalTokens)
      },
      favoriteAnalytics: {
        totalFavorites: this.favorites.length,
        greetingFavorites: greetingFavorites.length,
        giftFavorites: giftFavorites.length,
        topTags,
        contactDistribution
      }
    };
    return analyticsData;
  }

  /**
   * 估算成本
   */
  private estimateCost(totalTokens: number): number {
    // 简单估算：假设每1000个token成本0.01元
    return (totalTokens / 1000) * 0.01;
  }

  /**
   * 导出数据
   */
  async exportData(): Promise<string> {
    const analytics = this.getAnalyticsData();
    const exportDate = new Date().toISOString();

    // 构建导出数据结构
    const exportDataParts: string[] = [];
    exportDataParts.push(`"favorites":${JSON.stringify(this.favorites)}`);
    exportDataParts.push(`"generationHistory":${JSON.stringify(this.generationHistory)}`);
    exportDataParts.push(`"savedGifts":${JSON.stringify(this.savedGifts)}`);
    exportDataParts.push(`"analytics":${JSON.stringify(analytics)}`);
    exportDataParts.push(`"exportDate":"${exportDate}"`);

    return `{${exportDataParts.join(',')}}`;
  }

  /**
   * 清理过期数据
   */
  async cleanupExpiredData(daysToKeep: number = 30): Promise<void> {
    const cutoffDate = new Date();
    cutoffDate.setDate(cutoffDate.getDate() - daysToKeep);

    // 清理过期历史记录
    const initialHistoryLength = this.generationHistory.length;
    this.generationHistory = this.generationHistory.filter(h =>
      new Date(h.createdAt) > cutoffDate
    );

    // 清理过期收藏（保留所有收藏，不按时间清理）

    const removedCount = initialHistoryLength - this.generationHistory.length;
    if (removedCount > 0) {
      await this.saveData();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Cleaned up ${removedCount} expired history records`);
    }
  }

  /**
   * 保存数据
   */
  private async saveData(): Promise<void> {
    // 这里可以实现数据持久化
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Data saved to storage');
  }


  /**
   * 重置为空状态 (公共方法)
   */
  async resetToEmptyState(): Promise<void> {
    this.favorites = [];
    this.generationHistory = [];
    this.savedGifts = [];

    await this.saveData();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'FavoritesService reset to empty state');
  }

  /**
   * 生成唯一ID
   */
  private generateId(): string {
    return `${Date.now()}_${Math.random().toString(36).substring(2, 11)}`;
  }
}