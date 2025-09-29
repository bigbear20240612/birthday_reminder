/**
 * 虚拟经济服务
 * 提供虚拟货币、商店、道具、交易等虚拟经济系统功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { LogConstants, StorageKeys } from '../../common/constants/AppConstants';
import { GameAction, GameificationService } from './GameificationService';

/**
 * 虚拟货币类型枚举
 */
export enum CurrencyType {
  GOLD_COIN = 'gold_coin',        // 金币
  SILVER_COIN = 'silver_coin',    // 银币
  DIAMOND = 'diamond',            // 钻石
  ENERGY = 'energy',              // 能量
  EXPERIENCE = 'experience'       // 经验值
}

/**
 * 道具类型枚举
 */
export enum ItemType {
  THEME = 'theme',                // 主题
  GREETING_TEMPLATE = 'greeting_template',  // 祝福模板
  AR_ASSET = 'ar_asset',          // AR资产
  AVATAR_FRAME = 'avatar_frame',   // 头像框
  BACKGROUND = 'background',       // 背景
  STICKER = 'sticker',            // 贴纸
  SOUND_EFFECT = 'sound_effect',  // 音效
  SPECIAL_EFFECT = 'special_effect', // 特效
  BOOST_ITEM = 'boost_item',      // 增益道具
  CONSUMABLE = 'consumable'       // 消耗品
}

/**
 * 道具稀有度枚举
 */
export enum ItemRarity {
  COMMON = 'common',
  UNCOMMON = 'uncommon', 
  RARE = 'rare',
  EPIC = 'epic',
  LEGENDARY = 'legendary',
  MYTHICAL = 'mythical'
}

/**
 * 道具接口
 */
export interface VirtualItem {
  id: string;
  name: string;
  description: string;
  type: ItemType;
  rarity: ItemRarity;
  icon: string;
  preview?: string;
  price: Map<CurrencyType, number>;
  isOwned: boolean;
  isEquipped?: boolean;
  quantity: number;
  maxQuantity: number;
  isLimited: boolean;
  limitedQuantity?: number;
  expiresAt?: string;
  metadata: Record<string, any>;
  tags: string[];
  unlockConditions?: UnlockCondition[];
  effects?: ItemEffect[];
}

/**
 * 解锁条件接口
 */
export interface UnlockCondition {
  type: 'level' | 'achievement' | 'item' | 'currency' | 'time';
  target: string | number;
  operator: 'equals' | 'greater' | 'less' | 'contains';
  description: string;
}

/**
 * 道具效果接口
 */
export interface ItemEffect {
  type: 'boost' | 'discount' | 'unlock' | 'cosmetic';
  target: string;
  value: number;
  duration?: number;
  description: string;
}

/**
 * 商店类别接口
 */
export interface ShopCategory {
  id: string;
  name: string;
  description: string;
  icon: string;
  sortOrder: number;
  items: VirtualItem[];
  isActive: boolean;
  specialOffer?: SpecialOffer;
}

/**
 * 特殊优惠接口
 */
export interface SpecialOffer {
  id: string;
  title: string;
  description: string;
  discountPercentage: number;
  originalPrice: Map<CurrencyType, number>;
  discountedPrice: Map<CurrencyType, number>;
  startTime: string;
  endTime: string;
  isActive: boolean;
  maxPurchases: number;
  purchaseCount: number;
}

/**
 * 交易记录接口
 */
export interface Transaction {
  id: string;
  userId: string;
  type: TransactionType;
  itemId?: string;
  currencyType: CurrencyType;
  amount: number;
  balanceBefore: number;
  balanceAfter: number;
  reason: string;
  metadata: Record<string, any>;
  timestamp: string;
}

/**
 * 交易类型枚举
 */
export enum TransactionType {
  EARN = 'earn',          // 获得
  SPEND = 'spend',        // 消费
  PURCHASE = 'purchase',  // 购买
  SELL = 'sell',         // 出售
  TRADE = 'trade',       // 交易
  GIFT = 'gift',         // 赠送
  REFUND = 'refund'      // 退款
}

/**
 * 用户钱包接口
 */
export interface UserWallet {
  userId: string;
  balances: Map<CurrencyType, number>;
  items: VirtualItem[];
  transactions: Transaction[];
  dailyRewards: DailyReward[];
  lastDailyRewardClaim: string;
  totalSpent: Map<CurrencyType, number>;
  totalEarned: Map<CurrencyType, number>;
  createdAt: string;
  updatedAt: string;
}

/**
 * 每日奖励接口
 */
export interface DailyReward {
  day: number;
  currencyType: CurrencyType;
  amount: number;
  bonusMultiplier?: number;
  isClaimed: boolean;
  claimedAt?: string;
}

/**
 * 商店接口
 */
export interface VirtualShop {
  categories: ShopCategory[];
  featuredItems: VirtualItem[];
  dailyDeals: VirtualItem[];
  specialOffers: SpecialOffer[];
  lastRefresh: string;
  nextRefresh: string;
}

export class VirtualEconomyService {
  private static instance: VirtualEconomyService;
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private userWallet: UserWallet | null = null;
  private virtualShop: VirtualShop | null = null;
  private gameService = GameificationService.getInstance();

  // 货币汇率配置
  private readonly currencyRates: Map<CurrencyType, number> = new Map([
    [CurrencyType.SILVER_COIN, 1],      // 基准货币
    [CurrencyType.GOLD_COIN, 10],       // 1金币 = 10银币
    [CurrencyType.DIAMOND, 100],        // 1钻石 = 100银币
    [CurrencyType.ENERGY, 5],           // 1能量 = 5银币
    [CurrencyType.EXPERIENCE, 1]        // 1经验 = 1银币
  ]);

  // 积分兑换汇率
  private readonly pointsToSilverRate = 2; // 2积分 = 1银币

  private constructor() {}

  public static getInstance(): VirtualEconomyService {
    if (!VirtualEconomyService.instance) {
      VirtualEconomyService.instance = new VirtualEconomyService();
    }
    return VirtualEconomyService.instance;
  }

  /**
   * 初始化虚拟经济服务
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.ECONOMY_PREFS);
      
      // 加载用户钱包
      await this.loadUserWallet();
      
      // 初始化商店
      await this.initializeShop();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'VirtualEconomyService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize VirtualEconomyService: ${error}`);
      throw error;
    }
  }

  /**
   * 获取用户钱包
   */
  getUserWallet(): UserWallet | null {
    return this.userWallet;
  }

  /**
   * 获取货币余额
   */
  getCurrencyBalance(currencyType: CurrencyType): number {
    if (!this.userWallet) return 0;
    return this.userWallet.balances.get(currencyType) || 0;
  }

  /**
   * 添加货币
   */
  async addCurrency(
    currencyType: CurrencyType, 
    amount: number, 
    reason: string,
    metadata: Record<string, any> = {}
  ): Promise<Transaction> {
    try {
      if (!this.userWallet || amount <= 0) {
        throw new Error('Invalid wallet or amount');
      }

      const currentBalance = this.getCurrencyBalance(currencyType);
      const newBalance = currentBalance + amount;
      
      this.userWallet.balances.set(currencyType, newBalance);
      
      // 更新总收入
      const totalEarned = this.userWallet.totalEarned.get(currencyType) || 0;
      this.userWallet.totalEarned.set(currencyType, totalEarned + amount);

      const transaction: Transaction = {
        id: `tx_${Date.now()}_earn`,
        userId: this.userWallet.userId,
        type: TransactionType.EARN,
        currencyType,
        amount,
        balanceBefore: currentBalance,
        balanceAfter: newBalance,
        reason,
        metadata,
        timestamp: new Date().toISOString()
      };

      this.userWallet.transactions.push(transaction);
      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Added ${amount} ${currencyType} to wallet. Reason: ${reason}`);

      return transaction;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to add currency: ${error}`);
      throw error;
    }
  }

  /**
   * 消费货币
   */
  async spendCurrency(
    currencyType: CurrencyType, 
    amount: number, 
    reason: string,
    metadata: Record<string, any> = {}
  ): Promise<Transaction> {
    try {
      if (!this.userWallet || amount <= 0) {
        throw new Error('Invalid wallet or amount');
      }

      const currentBalance = this.getCurrencyBalance(currencyType);
      
      if (currentBalance < amount) {
        throw new Error('Insufficient balance');
      }

      const newBalance = currentBalance - amount;
      this.userWallet.balances.set(currencyType, newBalance);
      
      // 更新总支出
      const totalSpent = this.userWallet.totalSpent.get(currencyType) || 0;
      this.userWallet.totalSpent.set(currencyType, totalSpent + amount);

      const transaction: Transaction = {
        id: `tx_${Date.now()}_spend`,
        userId: this.userWallet.userId,
        type: TransactionType.SPEND,
        currencyType,
        amount: -amount,
        balanceBefore: currentBalance,
        balanceAfter: newBalance,
        reason,
        metadata,
        timestamp: new Date().toISOString()
      };

      this.userWallet.transactions.push(transaction);
      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Spent ${amount} ${currencyType} from wallet. Reason: ${reason}`);

      return transaction;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to spend currency: ${error}`);
      throw error;
    }
  }

  /**
   * 积分兑换货币
   */
  async convertPointsToCurrency(
    points: number, 
    targetCurrency: CurrencyType = CurrencyType.SILVER_COIN
  ): Promise<boolean> {
    try {
      const gameData = this.gameService.getUserGameData();
      if (!gameData || gameData.availablePoints < points) {
        return false;
      }

      // 扣除积分
      const redeemed = await this.gameService.redeemReward('currency_exchange', points);
      if (!redeemed) {
        return false;
      }

      // 计算兑换的货币数量
      const currencyAmount = Math.floor(points / this.pointsToSilverRate);
      const finalAmount = this.convertCurrency(currencyAmount, CurrencyType.SILVER_COIN, targetCurrency);

      // 添加货币
      await this.addCurrency(targetCurrency, finalAmount, 'Points exchange', { 
        pointsSpent: points,
        exchangeRate: this.pointsToSilverRate 
      });

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to convert points to currency: ${error}`);
      return false;
    }
  }

  /**
   * 购买道具
   */
  async purchaseItem(itemId: string): Promise<boolean> {
    try {
      const item = this.findItemById(itemId);
      if (!item || item.isOwned) {
        return false;
      }

      // 检查解锁条件
      if (!this.checkUnlockConditions(item.unlockConditions || [])) {
        return false;
      }

      // 检查余额
      for (const [currencyType, price] of item.price.entries()) {
        if (this.getCurrencyBalance(currencyType) < price) {
          return false;
        }
      }

      // 扣除费用
      for (const [currencyType, price] of item.price.entries()) {
        await this.spendCurrency(currencyType, price, `Purchase ${item.name}`, { itemId });
      }

      // 添加道具到用户物品
      const userItem: VirtualItem = {
        ...item,
        isOwned: true,
        quantity: 1
      };

      if (!this.userWallet) {
        throw new Error('Wallet not initialized');
      }

      this.userWallet.items.push(userItem);
      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Item purchased: ${item.name}`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to purchase item: ${error}`);
      return false;
    }
  }

  /**
   * 装备道具
   */
  async equipItem(itemId: string): Promise<boolean> {
    try {
      if (!this.userWallet) return false;

      const item = this.userWallet.items.find(i => i.id === itemId && i.isOwned);
      if (!item) {
        return false;
      }

      // 取消同类型的其他道具装备
      this.userWallet.items.forEach(i => {
        if (i.type === item.type) {
          i.isEquipped = false;
        }
      });

      // 装备当前道具
      item.isEquipped = true;
      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Item equipped: ${item.name}`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to equip item: ${error}`);
      return false;
    }
  }

  /**
   * 卸下道具
   */
  async unequipItem(itemId: string): Promise<boolean> {
    try {
      if (!this.userWallet) return false;

      const item = this.userWallet.items.find(i => i.id === itemId && i.isOwned);
      if (!item) {
        return false;
      }

      item.isEquipped = false;
      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Item unequipped: ${item.name}`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to unequip item: ${error}`);
      return false;
    }
  }

  /**
   * 领取每日奖励
   */
  async claimDailyReward(): Promise<DailyReward | null> {
    try {
      if (!this.userWallet) return null;

      const today = new Date().toDateString();
      
      // 检查今天是否已经领取
      if (this.userWallet.lastDailyRewardClaim === today) {
        return null;
      }

      // 计算连续签到天数
      const yesterday = new Date(Date.now() - 24 * 60 * 60 * 1000).toDateString();
      const isConsecutive = this.userWallet.lastDailyRewardClaim === yesterday;
      
      let currentDay = 1;
      if (isConsecutive && this.userWallet.dailyRewards.length > 0) {
        const lastReward = this.userWallet.dailyRewards[this.userWallet.dailyRewards.length - 1];
        currentDay = (lastReward.day % 7) + 1; // 7天循环
      }

      // 生成今日奖励
      const dailyReward: DailyReward = {
        day: currentDay,
        currencyType: CurrencyType.SILVER_COIN,
        amount: this.calculateDailyRewardAmount(currentDay),
        bonusMultiplier: currentDay === 7 ? 2 : 1, // 第7天双倍奖励
        isClaimed: true,
        claimedAt: new Date().toISOString()
      };

      const finalAmount = dailyReward.amount * (dailyReward.bonusMultiplier || 1);

      // 添加货币
      await this.addCurrency(dailyReward.currencyType, finalAmount, 'Daily reward', { 
        day: currentDay,
        consecutive: isConsecutive 
      });

      // 记录奖励
      this.userWallet.dailyRewards.push(dailyReward);
      this.userWallet.lastDailyRewardClaim = today;
      
      // 保持最近30天的记录
      if (this.userWallet.dailyRewards.length > 30) {
        this.userWallet.dailyRewards = this.userWallet.dailyRewards.slice(-30);
      }

      await this.saveUserWallet();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Daily reward claimed: Day ${currentDay}, Amount: ${finalAmount}`);

      return dailyReward;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to claim daily reward: ${error}`);
      return null;
    }
  }

  /**
   * 获取商店数据
   */
  getShop(): VirtualShop | null {
    return this.virtualShop;
  }

  /**
   * 刷新商店
   */
  async refreshShop(): Promise<void> {
    try {
      if (!this.virtualShop) return;

      // 刷新每日特价
      this.virtualShop.dailyDeals = this.generateDailyDeals();
      
      // 更新刷新时间
      this.virtualShop.lastRefresh = new Date().toISOString();
      const tomorrow = new Date();
      tomorrow.setDate(tomorrow.getDate() + 1);
      tomorrow.setHours(0, 0, 0, 0);
      this.virtualShop.nextRefresh = tomorrow.toISOString();

      await this.saveShopData();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Shop refreshed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to refresh shop: ${error}`);
    }
  }

  /**
   * 获取用户拥有的道具
   */
  getUserItems(type?: ItemType): VirtualItem[] {
    if (!this.userWallet) return [];
    
    let items = this.userWallet.items.filter(item => item.isOwned);
    
    if (type) {
      items = items.filter(item => item.type === type);
    }
    
    return items;
  }

  /**
   * 获取装备的道具
   */
  getEquippedItems(): VirtualItem[] {
    if (!this.userWallet) return [];
    
    return this.userWallet.items.filter(item => item.isOwned && item.isEquipped);
  }

  // 私有方法

  /**
   * 加载用户钱包
   */
  private async loadUserWallet(): Promise<void> {
    try {
      const savedData = await this.preferences?.get(StorageKeys.USER_WALLET, null);
      
      if (savedData) {
        const data = JSON.parse(savedData as string);
        this.userWallet = {
          ...data,
          balances: new Map(Object.entries(data.balances)),
          totalSpent: new Map(Object.entries(data.totalSpent)),
          totalEarned: new Map(Object.entries(data.totalEarned))
        };
      } else {
        this.userWallet = await this.createDefaultWallet();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load user wallet: ${error}`);
      this.userWallet = await this.createDefaultWallet();
    }
  }

  /**
   * 创建默认钱包
   */
  private async createDefaultWallet(): Promise<UserWallet> {
    const defaultBalances = new Map([
      [CurrencyType.SILVER_COIN, 100],  // 新用户赠送100银币
      [CurrencyType.GOLD_COIN, 0],
      [CurrencyType.DIAMOND, 0],
      [CurrencyType.ENERGY, 50],        // 新用户赠送50能量
      [CurrencyType.EXPERIENCE, 0]
    ]);

    return {
      userId: 'default',
      balances: defaultBalances,
      items: [],
      transactions: [],
      dailyRewards: [],
      lastDailyRewardClaim: '',
      totalSpent: new Map(),
      totalEarned: new Map(),
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
  }

  /**
   * 保存用户钱包
   */
  private async saveUserWallet(): Promise<void> {
    try {
      if (!this.userWallet) return;

      this.userWallet.updatedAt = new Date().toISOString();
      
      const dataToSave = {
        ...this.userWallet,
        balances: Object.fromEntries(this.userWallet.balances),
        totalSpent: Object.fromEntries(this.userWallet.totalSpent),
        totalEarned: Object.fromEntries(this.userWallet.totalEarned)
      };
      
      await this.preferences?.put(StorageKeys.USER_WALLET, JSON.stringify(dataToSave));
      await this.preferences?.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save user wallet: ${error}`);
    }
  }

  /**
   * 初始化商店
   */
  private async initializeShop(): Promise<void> {
    try {
      const savedData = await this.preferences?.get(StorageKeys.VIRTUAL_SHOP, null);
      
      if (savedData) {
        this.virtualShop = JSON.parse(savedData as string);
      } else {
        this.virtualShop = await this.createDefaultShop();
      }
      
      // 检查是否需要刷新
      const now = new Date();
      const nextRefresh = new Date(this.virtualShop.nextRefresh);
      
      if (now >= nextRefresh) {
        await this.refreshShop();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize shop: ${error}`);
      this.virtualShop = await this.createDefaultShop();
    }
  }

  /**
   * 创建默认商店
   */
  private async createDefaultShop(): Promise<VirtualShop> {
    const categories: ShopCategory[] = [
      {
        id: 'themes',
        name: '主题',
        description: '个性化主题装扮',
        icon: 'theme',
        sortOrder: 1,
        items: this.generateThemeItems(),
        isActive: true
      },
      {
        id: 'greetings',
        name: '祝福模板',
        description: '精美祝福语模板',
        icon: 'greeting',
        sortOrder: 2,
        items: this.generateGreetingItems(),
        isActive: true
      },
      {
        id: 'ar_assets',
        name: 'AR素材',
        description: '炫酷AR生日卡片素材',
        icon: 'ar',
        sortOrder: 3,
        items: this.generateARItems(),
        isActive: true
      },
      {
        id: 'boosters',
        name: '增益道具',
        description: '提升游戏体验的道具',
        icon: 'boost',
        sortOrder: 4,
        items: this.generateBoosterItems(),
        isActive: true
      }
    ];

    const featuredItems = categories.flatMap(c => c.items).slice(0, 6);

    return {
      categories,
      featuredItems,
      dailyDeals: this.generateDailyDeals(),
      specialOffers: [],
      lastRefresh: new Date().toISOString(),
      nextRefresh: new Date(Date.now() + 24 * 60 * 60 * 1000).toISOString()
    };
  }

  /**
   * 生成主题道具
   */
  private generateThemeItems(): VirtualItem[] {
    const themes = [
      { name: '春日樱花', rarity: ItemRarity.COMMON, price: 50 },
      { name: '夏日海洋', rarity: ItemRarity.COMMON, price: 50 },
      { name: '秋日枫叶', rarity: ItemRarity.UNCOMMON, price: 100 },
      { name: '冬日雪花', rarity: ItemRarity.UNCOMMON, price: 100 },
      { name: '梦幻星空', rarity: ItemRarity.RARE, price: 200 },
      { name: '赛博朋克', rarity: ItemRarity.EPIC, price: 500 }
    ];

    return themes.map((theme, index) => ({
      id: `theme_${index}`,
      name: theme.name,
      description: `${theme.name}主题装扮`,
      type: ItemType.THEME,
      rarity: theme.rarity,
      icon: `theme_${index}`,
      price: new Map([[CurrencyType.SILVER_COIN, theme.price]]),
      isOwned: false,
      quantity: 0,
      maxQuantity: 1,
      isLimited: false,
      metadata: { themeId: `theme_${index}` },
      tags: ['theme', 'cosmetic']
    }));
  }

  /**
   * 生成祝福模板道具
   */
  private generateGreetingItems(): VirtualItem[] {
    const greetings = [
      { name: '温馨祝福包', rarity: ItemRarity.COMMON, price: 30 },
      { name: '创意祝福包', rarity: ItemRarity.UNCOMMON, price: 80 },
      { name: '诗意祝福包', rarity: ItemRarity.RARE, price: 150 },
      { name: '多语言祝福包', rarity: ItemRarity.EPIC, price: 300 }
    ];

    return greetings.map((greeting, index) => ({
      id: `greeting_${index}`,
      name: greeting.name,
      description: `包含10条精选${greeting.name.replace('包', '')}`,
      type: ItemType.GREETING_TEMPLATE,
      rarity: greeting.rarity,
      icon: `greeting_${index}`,
      price: new Map([[CurrencyType.SILVER_COIN, greeting.price]]),
      isOwned: false,
      quantity: 0,
      maxQuantity: 1,
      isLimited: false,
      metadata: { templateCount: 10 },
      tags: ['greeting', 'template']
    }));
  }

  /**
   * 生成AR素材道具
   */
  private generateARItems(): VirtualItem[] {
    const arAssets = [
      { name: '生日蛋糕3D', rarity: ItemRarity.UNCOMMON, price: 120 },
      { name: '烟花特效', rarity: ItemRarity.RARE, price: 200 },
      { name: '气球束模型', rarity: ItemRarity.UNCOMMON, price: 100 },
      { name: '彩带动画', rarity: ItemRarity.RARE, price: 180 },
      { name: '定制头像框', rarity: ItemRarity.EPIC, price: 400 }
    ];

    return arAssets.map((asset, index) => ({
      id: `ar_${index}`,
      name: asset.name,
      description: `AR生日卡片${asset.name}素材`,
      type: ItemType.AR_ASSET,
      rarity: asset.rarity,
      icon: `ar_${index}`,
      price: new Map([[CurrencyType.GOLD_COIN, Math.floor(asset.price / 10)]]),
      isOwned: false,
      quantity: 0,
      maxQuantity: 1,
      isLimited: false,
      metadata: { assetType: 'ar_model' },
      tags: ['ar', 'asset', '3d']
    }));
  }

  /**
   * 生成增益道具
   */
  private generateBoosterItems(): VirtualItem[] {
    return [
      {
        id: 'double_points_1h',
        name: '双倍积分卡(1小时)',
        description: '1小时内获得的积分翻倍',
        type: ItemType.BOOST_ITEM,
        rarity: ItemRarity.COMMON,
        icon: 'double_points',
        price: new Map([[CurrencyType.DIAMOND, 1]]),
        isOwned: false,
        quantity: 0,
        maxQuantity: 99,
        isLimited: false,
        metadata: { duration: 3600, effect: 'double_points' },
        tags: ['boost', 'consumable'],
        effects: [{ type: 'boost', target: 'points', value: 2, duration: 3600, description: '积分获得翻倍' }]
      },
      {
        id: 'energy_refill',
        name: '能量补充剂',
        description: '立即恢复50点能量',
        type: ItemType.CONSUMABLE,
        rarity: ItemRarity.COMMON,
        icon: 'energy_refill',
        price: new Map([[CurrencyType.SILVER_COIN, 25]]),
        isOwned: false,
        quantity: 0,
        maxQuantity: 99,
        isLimited: false,
        metadata: { energyRestore: 50 },
        tags: ['consumable', 'energy']
      }
    ];
  }

  /**
   * 生成每日特价
   */
  private generateDailyDeals(): VirtualItem[] {
    if (!this.virtualShop) return [];
    
    const allItems = this.virtualShop.categories.flatMap(c => c.items);
    const shuffled = allItems.sort(() => Math.random() - 0.5);
    
    return shuffled.slice(0, 3).map(item => ({
      ...item,
      price: new Map(Array.from(item.price.entries()).map(([type, price]) => 
        [type, Math.floor(price * 0.8)] // 8折优惠
      ))
    }));
  }

  /**
   * 保存商店数据
   */
  private async saveShopData(): Promise<void> {
    try {
      if (!this.virtualShop) return;
      
      await this.preferences?.put(StorageKeys.VIRTUAL_SHOP, JSON.stringify(this.virtualShop));
      await this.preferences?.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save shop data: ${error}`);
    }
  }

  /**
   * 根据ID查找道具
   */
  private findItemById(itemId: string): VirtualItem | null {
    if (!this.virtualShop) return null;
    
    for (const category of this.virtualShop.categories) {
      const item = category.items.find(i => i.id === itemId);
      if (item) return item;
    }
    
    return null;
  }

  /**
   * 检查解锁条件
   */
  private checkUnlockConditions(conditions: UnlockCondition[]): boolean {
    const gameData = this.gameService.getUserGameData();
    
    for (const condition of conditions) {
      switch (condition.type) {
        case 'level':
          if (!gameData || gameData.level.level < (condition.target as number)) {
            return false;
          }
          break;
        case 'currency':
          const [currencyType, amount] = (condition.target as string).split(':');
          if (this.getCurrencyBalance(currencyType as CurrencyType) < parseInt(amount)) {
            return false;
          }
          break;
        // 其他条件检查...
      }
    }
    
    return true;
  }

  /**
   * 货币转换
   */
  private convertCurrency(amount: number, from: CurrencyType, to: CurrencyType): number {
    const fromRate = this.currencyRates.get(from) || 1;
    const toRate = this.currencyRates.get(to) || 1;
    
    const silverValue = amount * fromRate;
    return Math.floor(silverValue / toRate);
  }

  /**
   * 计算每日奖励金额
   */
  private calculateDailyRewardAmount(day: number): number {
    const baseAmount = 20;
    const dayMultiplier = [1, 1, 1.2, 1.2, 1.5, 1.5, 2]; // 第7天双倍
    
    return Math.floor(baseAmount * dayMultiplier[day - 1]);
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      await this.saveUserWallet();
      await this.saveShopData();
      
      this.userWallet = null;
      this.virtualShop = null;
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'VirtualEconomyService cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup VirtualEconomyService: ${error}`);
    }
  }
}