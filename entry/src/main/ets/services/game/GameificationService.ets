/**
 * 游戏化服务
 * 提供积分系统、成就系统、等级系统、任务系统等游戏化功能
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { LogConstants, StorageKeys } from '../../common/constants/AppConstants';

/**
 * 游戏化动作类型枚举
 */
export enum GameAction {
  ADD_CONTACT = 'add_contact',
  SEND_GREETING = 'send_greeting',
  CREATE_AR_CARD = 'create_ar_card',
  SHARE_BIRTHDAY = 'share_birthday',
  DAILY_CHECK_IN = 'daily_check_in',
  CONTINUOUS_DAYS = 'continuous_days',
  INVITE_FRIEND = 'invite_friend',
  COMPLETE_PROFILE = 'complete_profile',
  USE_VOICE_GREETING = 'use_voice_greeting',
  CUSTOMIZE_THEME = 'customize_theme',
  BACKUP_DATA = 'backup_data',
  EARLY_REMINDER = 'early_reminder',
  MULTIPLE_GREETINGS = 'multiple_greetings',
  SOCIAL_SHARE = 'social_share',
  FEEDBACK_PROVIDED = 'feedback_provided'
}

/**
 * 成就类型枚举
 */
export enum AchievementType {
  MILESTONE = 'milestone',      // 里程碑成就
  STREAK = 'streak',           // 连续性成就
  COLLECTION = 'collection',   // 收集类成就
  SOCIAL = 'social',          // 社交类成就
  SPECIAL = 'special',        // 特殊成就
  SEASONAL = 'seasonal'       // 季节性成就
}

/**
 * 成就稀有度枚举
 */
export enum AchievementRarity {
  COMMON = 'common',
  UNCOMMON = 'uncommon',
  RARE = 'rare',
  EPIC = 'epic',
  LEGENDARY = 'legendary'
}

/**
 * 用户等级接口
 */
export interface UserLevel {
  level: number;
  title: string;
  description: string;
  requiredExp: number;
  nextLevelExp: number;
  benefits: LevelBenefit[];
  icon: string;
  color: string;
}

/**
 * 等级福利接口
 */
export interface LevelBenefit {
  type: BenefitType;
  description: string;
  value: number;
}

/**
 * 福利类型枚举
 */
export enum BenefitType {
  EXTRA_POINTS = 'extra_points',
  SPECIAL_THEMES = 'special_themes',
  PRIORITY_SUPPORT = 'priority_support',
  ADVANCED_FEATURES = 'advanced_features',
  EXCLUSIVE_CONTENT = 'exclusive_content'
}

/**
 * 成就接口
 */
export interface Achievement {
  id: string;
  name: string;
  description: string;
  type: AchievementType;
  rarity: AchievementRarity;
  icon: string;
  points: number;
  requirements: AchievementRequirement[];
  isUnlocked: boolean;
  unlockedAt?: string;
  progress: number;
  maxProgress: number;
  isHidden: boolean;
  category: string;
}

/**
 * 成就要求接口
 */
export interface AchievementRequirement {
  action: GameAction;
  target: number;
  operator: 'equals' | 'greater' | 'less' | 'contains';
  timeframe?: TimeFrame;
  conditions?: Record<string, any>;
}

/**
 * 时间范围接口
 */
export interface TimeFrame {
  type: 'day' | 'week' | 'month' | 'year' | 'all_time';
  value?: number;
}

/**
 * 用户积分记录接口
 */
export interface PointsRecord {
  id: string;
  userId: string;
  action: GameAction;
  points: number;
  reason: string;
  metadata: Record<string, any>;
  timestamp: string;
  multiplier?: number;
}

/**
 * 每日任务接口
 */
export interface DailyTask {
  id: string;
  name: string;
  description: string;
  action: GameAction;
  target: number;
  points: number;
  progress: number;
  isCompleted: boolean;
  expiresAt: string;
  icon: string;
  difficulty: TaskDifficulty;
}

/**
 * 任务难度枚举
 */
export enum TaskDifficulty {
  EASY = 'easy',
  MEDIUM = 'medium',
  HARD = 'hard'
}

/**
 * 用户游戏数据接口
 */
export interface UserGameData {
  userId: string;
  totalPoints: number;
  availablePoints: number;
  level: UserLevel;
  experience: number;
  achievements: Achievement[];
  dailyTasks: DailyTask[];
  streaks: Map<string, StreakData>;
  statistics: GameStatistics;
  preferences: GamePreferences;
  lastCheckIn: string;
  createdAt: string;
  updatedAt: string;
}

/**
 * 连击数据接口
 */
export interface StreakData {
  type: string;
  current: number;
  best: number;
  lastActionDate: string;
  isActive: boolean;
}

/**
 * 游戏统计接口
 */
export interface GameStatistics {
  totalActions: Map<GameAction, number>;
  dailyActivity: Map<string, number>;
  weeklyActivity: Map<string, number>;
  monthlyActivity: Map<string, number>;
  favoriteActions: GameAction[];
  averageDailyPoints: number;
  longestStreak: number;
  totalAchievements: number;
}

/**
 * 游戏偏好接口
 */
export interface GamePreferences {
  enableNotifications: boolean;
  enableSounds: boolean;
  enableAnimations: boolean;
  difficultyLevel: TaskDifficulty;
  autoClaimRewards: boolean;
  showProgressBars: boolean;
  celebrationStyle: CelebrationStyle;
}

/**
 * 庆祝风格枚举
 */
export enum CelebrationStyle {
  MINIMAL = 'minimal',
  STANDARD = 'standard',
  FESTIVE = 'festive'
}

/**
 * 排行榜条目接口
 */
export interface LeaderboardEntry {
  userId: string;
  username: string;
  avatar?: string;
  level: number;
  points: number;
  rank: number;
  change: number;
  achievements: number;
}

export class GameificationService {
  private static instance: GameificationService;
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private userGameData: UserGameData | null = null;
  
  // 积分配置
  private readonly pointsConfig: Map<GameAction, number> = new Map([
    [GameAction.ADD_CONTACT, 10],
    [GameAction.SEND_GREETING, 5],
    [GameAction.CREATE_AR_CARD, 15],
    [GameAction.SHARE_BIRTHDAY, 8],
    [GameAction.DAILY_CHECK_IN, 3],
    [GameAction.CONTINUOUS_DAYS, 2],
    [GameAction.INVITE_FRIEND, 50],
    [GameAction.COMPLETE_PROFILE, 20],
    [GameAction.USE_VOICE_GREETING, 12],
    [GameAction.CUSTOMIZE_THEME, 6],
    [GameAction.BACKUP_DATA, 25],
    [GameAction.EARLY_REMINDER, 4],
    [GameAction.MULTIPLE_GREETINGS, 10],
    [GameAction.SOCIAL_SHARE, 7],
    [GameAction.FEEDBACK_PROVIDED, 30]
  ]);

  // 等级配置
  private readonly levelConfig: UserLevel[] = [
    { level: 1, title: '新手', description: '刚开始的生日管家', requiredExp: 0, nextLevelExp: 100, benefits: [], icon: 'novice', color: '#9E9E9E' },
    { level: 2, title: '生日助手', description: '积极的生日提醒者', requiredExp: 100, nextLevelExp: 250, benefits: [{ type: BenefitType.EXTRA_POINTS, description: '获得额外5%积分', value: 5 }], icon: 'helper', color: '#4CAF50' },
    { level: 3, title: '祝福达人', description: '经验丰富的祝福者', requiredExp: 250, nextLevelExp: 500, benefits: [{ type: BenefitType.SPECIAL_THEMES, description: '解锁特殊主题', value: 1 }], icon: 'expert', color: '#2196F3' },
    { level: 4, title: '庆祝专家', description: '生日庆祝的专家', requiredExp: 500, nextLevelExp: 1000, benefits: [{ type: BenefitType.ADVANCED_FEATURES, description: '高级功能优先体验', value: 1 }], icon: 'specialist', color: '#FF9800' },
    { level: 5, title: '生日大师', description: '生日管理的大师', requiredExp: 1000, nextLevelExp: 2000, benefits: [{ type: BenefitType.PRIORITY_SUPPORT, description: '优先客服支持', value: 1 }], icon: 'master', color: '#9C27B0' },
    { level: 6, title: '传奇管家', description: '传说中的生日管家', requiredExp: 2000, nextLevelExp: -1, benefits: [{ type: BenefitType.EXCLUSIVE_CONTENT, description: '独家内容访问', value: 1 }], icon: 'legend', color: '#F44336' }
  ];

  private constructor() {}

  public static getInstance(): GameificationService {
    if (!GameificationService.instance) {
      GameificationService.instance = new GameificationService();
    }
    return GameificationService.instance;
  }

  /**
   * 初始化游戏化服务
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.GAME_PREFS);
      
      // 加载或创建用户游戏数据
      await this.loadUserGameData();
      
      // 初始化每日任务
      await this.initializeDailyTasks();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'GameificationService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize GameificationService: ${error}`);
      throw error;
    }
  }

  /**
   * 记录用户行为并奖励积分
   */
  async recordAction(
    action: GameAction, 
    metadata: Record<string, any> = {},
    userId: string = 'default'
  ): Promise<PointsRecord> {
    try {
      const basePoints = this.pointsConfig.get(action) || 1;
      const multiplier = this.calculateMultiplier(action, metadata);
      const finalPoints = Math.round(basePoints * multiplier);

      const pointsRecord: PointsRecord = {
        id: `points_${Date.now()}`,
        userId,
        action,
        points: finalPoints,
        reason: this.getActionDescription(action),
        metadata,
        timestamp: new Date().toISOString(),
        multiplier: multiplier > 1 ? multiplier : undefined
      };

      // 更新用户积分和经验
      await this.updateUserPoints(pointsRecord);
      
      // 检查等级提升
      await this.checkLevelUp();
      
      // 更新连击记录
      await this.updateStreaks(action);
      
      // 检查成就解锁
      await this.checkAchievements(action, metadata);
      
      // 更新每日任务进度
      await this.updateDailyTaskProgress(action);
      
      // 保存数据
      await this.saveUserGameData();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Action recorded: ${action}, Points: ${finalPoints}`);

      return pointsRecord;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to record action: ${error}`);
      throw error;
    }
  }

  /**
   * 每日签到
   */
  async dailyCheckIn(userId: string = 'default'): Promise<PointsRecord> {
    try {
      const now = new Date();
      const today = now.toDateString();
      
      if (!this.userGameData) {
        throw new Error('User game data not initialized');
      }

      // 检查是否已经签到
      if (this.userGameData.lastCheckIn === today) {
        throw new Error('Already checked in today');
      }

      // 计算连续签到天数
      const yesterday = new Date(now.getTime() - 24 * 60 * 60 * 1000).toDateString();
      const isConsecutive = this.userGameData.lastCheckIn === yesterday;
      
      const streakData = this.userGameData.streaks.get('check_in') || {
        type: 'check_in',
        current: 0,
        best: 0,
        lastActionDate: '',
        isActive: false
      };

      if (isConsecutive) {
        streakData.current++;
      } else {
        streakData.current = 1;
      }

      streakData.best = Math.max(streakData.best, streakData.current);
      streakData.lastActionDate = today;
      streakData.isActive = true;
      this.userGameData.streaks.set('check_in', streakData);

      this.userGameData.lastCheckIn = today;

      // 记录签到积分
      const checkInRecord = await this.recordAction(GameAction.DAILY_CHECK_IN, { 
        streak: streakData.current,
        isConsecutive 
      });

      // 连续签到额外奖励
      if (streakData.current > 1) {
        await this.recordAction(GameAction.CONTINUOUS_DAYS, { 
          days: streakData.current 
        });
      }

      return checkInRecord;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to check in: ${error}`);
      throw error;
    }
  }

  /**
   * 获取用户游戏数据
   */
  getUserGameData(): UserGameData | null {
    return this.userGameData;
  }

  /**
   * 获取用户等级信息
   */
  getUserLevel(): UserLevel {
    if (!this.userGameData) {
      return this.levelConfig[0];
    }
    return this.userGameData.level;
  }

  /**
   * 获取成就列表
   */
  getAchievements(includeHidden: boolean = false): Achievement[] {
    if (!this.userGameData) {
      return [];
    }
    
    return this.userGameData.achievements.filter(achievement => 
      includeHidden || !achievement.isHidden || achievement.isUnlocked
    );
  }

  /**
   * 获取每日任务
   */
  getDailyTasks(): DailyTask[] {
    if (!this.userGameData) {
      return [];
    }
    return this.userGameData.dailyTasks;
  }

  /**
   * 获取排行榜数据
   */
  async getLeaderboard(type: 'points' | 'level' | 'achievements' = 'points', limit: number = 10): Promise<LeaderboardEntry[]> {
    try {
      // TODO: 实现真实的排行榜数据查询
      // 这里提供模拟数据
      const mockData: LeaderboardEntry[] = [
        { userId: '1', username: '生日达人', level: 5, points: 1250, rank: 1, change: 0, achievements: 15 },
        { userId: '2', username: '祝福小王子', level: 4, points: 980, rank: 2, change: 1, achievements: 12 },
        { userId: '3', username: '庆祝专家', level: 4, points: 875, rank: 3, change: -1, achievements: 10 }
      ];

      return mockData.slice(0, limit);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get leaderboard: ${error}`);
      return [];
    }
  }

  /**
   * 使用积分兑换奖励
   */
  async redeemReward(rewardId: string, cost: number): Promise<boolean> {
    try {
      if (!this.userGameData || this.userGameData.availablePoints < cost) {
        return false;
      }

      this.userGameData.availablePoints -= cost;
      await this.saveUserGameData();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Reward redeemed: ${rewardId}, Cost: ${cost}`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to redeem reward: ${error}`);
      return false;
    }
  }

  // 私有方法

  /**
   * 加载用户游戏数据
   */
  private async loadUserGameData(): Promise<void> {
    try {
      const savedData = await this.preferences?.get(StorageKeys.USER_GAME_DATA, null);
      
      if (savedData) {
        this.userGameData = JSON.parse(savedData as string);
        // 转换Map数据
        if (this.userGameData?.streaks) {
          this.userGameData.streaks = new Map(Object.entries(this.userGameData.streaks));
        }
        if (this.userGameData?.statistics?.totalActions) {
          this.userGameData.statistics.totalActions = new Map(Object.entries(this.userGameData.statistics.totalActions));
        }
      } else {
        this.userGameData = await this.createDefaultUserGameData();
      }
      
      // 更新今日任务
      await this.refreshDailyTasks();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load user game data: ${error}`);
      this.userGameData = await this.createDefaultUserGameData();
    }
  }

  /**
   * 创建默认用户游戏数据
   */
  private async createDefaultUserGameData(): Promise<UserGameData> {
    return {
      userId: 'default',
      totalPoints: 0,
      availablePoints: 0,
      level: this.levelConfig[0],
      experience: 0,
      achievements: await this.initializeAchievements(),
      dailyTasks: [],
      streaks: new Map(),
      statistics: {
        totalActions: new Map(),
        dailyActivity: new Map(),
        weeklyActivity: new Map(),
        monthlyActivity: new Map(),
        favoriteActions: [],
        averageDailyPoints: 0,
        longestStreak: 0,
        totalAchievements: 0
      },
      preferences: {
        enableNotifications: true,
        enableSounds: true,
        enableAnimations: true,
        difficultyLevel: TaskDifficulty.MEDIUM,
        autoClaimRewards: false,
        showProgressBars: true,
        celebrationStyle: CelebrationStyle.STANDARD
      },
      lastCheckIn: '',
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };
  }

  /**
   * 保存用户游戏数据
   */
  private async saveUserGameData(): Promise<void> {
    try {
      if (!this.userGameData) return;

      this.userGameData.updatedAt = new Date().toISOString();
      
      // 转换Map为Object以便序列化
      const dataToSave = {
        ...this.userGameData,
        streaks: Object.fromEntries(this.userGameData.streaks),
        statistics: {
          ...this.userGameData.statistics,
          totalActions: Object.fromEntries(this.userGameData.statistics.totalActions),
          dailyActivity: Object.fromEntries(this.userGameData.statistics.dailyActivity),
          weeklyActivity: Object.fromEntries(this.userGameData.statistics.weeklyActivity),
          monthlyActivity: Object.fromEntries(this.userGameData.statistics.monthlyActivity)
        }
      };
      
      await this.preferences?.put(StorageKeys.USER_GAME_DATA, JSON.stringify(dataToSave));
      await this.preferences?.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save user game data: ${error}`);
    }
  }

  /**
   * 计算积分倍数
   */
  private calculateMultiplier(action: GameAction, metadata: Record<string, any>): number {
    let multiplier = 1.0;

    // 等级奖励
    if (this.userGameData) {
      const levelBonus = this.userGameData.level.benefits
        .find(b => b.type === BenefitType.EXTRA_POINTS);
      if (levelBonus) {
        multiplier += levelBonus.value / 100;
      }
    }

    // 连击奖励
    if (metadata.streak && metadata.streak > 3) {
      multiplier += Math.min((metadata.streak - 3) * 0.1, 1.0);
    }

    // 特殊条件奖励
    if (metadata.isEarly) {
      multiplier += 0.2;
    }

    if (metadata.isFirstTime) {
      multiplier += 0.5;
    }

    return Math.round(multiplier * 100) / 100;
  }

  /**
   * 更新用户积分
   */
  private async updateUserPoints(record: PointsRecord): Promise<void> {
    if (!this.userGameData) return;

    this.userGameData.totalPoints += record.points;
    this.userGameData.availablePoints += record.points;
    this.userGameData.experience += record.points;

    // 更新统计数据
    const currentCount = this.userGameData.statistics.totalActions.get(record.action) || 0;
    this.userGameData.statistics.totalActions.set(record.action, currentCount + 1);

    // 更新日活跃度
    const today = new Date().toDateString();
    const todayPoints = this.userGameData.statistics.dailyActivity.get(today) || 0;
    this.userGameData.statistics.dailyActivity.set(today, todayPoints + record.points);
  }

  /**
   * 检查等级提升
   */
  private async checkLevelUp(): Promise<boolean> {
    if (!this.userGameData) return false;

    const currentLevel = this.userGameData.level;
    const newLevel = this.calculateUserLevel(this.userGameData.experience);

    if (newLevel.level > currentLevel.level) {
      this.userGameData.level = newLevel;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Level up! New level: ${newLevel.level} - ${newLevel.title}`);
      
      return true;
    }

    return false;
  }

  /**
   * 计算用户等级
   */
  private calculateUserLevel(experience: number): UserLevel {
    for (let i = this.levelConfig.length - 1; i >= 0; i--) {
      if (experience >= this.levelConfig[i].requiredExp) {
        return this.levelConfig[i];
      }
    }
    return this.levelConfig[0];
  }

  /**
   * 更新连击记录
   */
  private async updateStreaks(action: GameAction): Promise<void> {
    if (!this.userGameData) return;

    const streakKey = action.toString();
    const today = new Date().toDateString();
    
    const streak = this.userGameData.streaks.get(streakKey) || {
      type: streakKey,
      current: 0,
      best: 0,
      lastActionDate: '',
      isActive: false
    };

    if (streak.lastActionDate === today) {
      // 今天已经有记录，不更新连击
      return;
    }

    const yesterday = new Date(Date.now() - 24 * 60 * 60 * 1000).toDateString();
    if (streak.lastActionDate === yesterday) {
      streak.current++;
    } else {
      streak.current = 1;
    }

    streak.best = Math.max(streak.best, streak.current);
    streak.lastActionDate = today;
    streak.isActive = true;

    this.userGameData.streaks.set(streakKey, streak);
    this.userGameData.statistics.longestStreak = Math.max(
      this.userGameData.statistics.longestStreak, 
      streak.current
    );
  }

  /**
   * 检查成就解锁
   */
  private async checkAchievements(action: GameAction, metadata: Record<string, any>): Promise<Achievement[]> {
    if (!this.userGameData) return [];

    const unlockedAchievements: Achievement[] = [];

    for (const achievement of this.userGameData.achievements) {
      if (achievement.isUnlocked) continue;

      let progress = 0;
      let canUnlock = true;

      for (const requirement of achievement.requirements) {
        if (requirement.action !== action) continue;

        const currentValue = this.getCurrentValueForRequirement(requirement);
        
        switch (requirement.operator) {
          case 'equals':
            if (currentValue === requirement.target) {
              progress = requirement.target;
            } else {
              canUnlock = false;
            }
            break;
          case 'greater':
            progress = Math.min(currentValue, requirement.target);
            if (currentValue < requirement.target) {
              canUnlock = false;
            }
            break;
          case 'less':
            if (currentValue <= requirement.target) {
              progress = requirement.target;
            } else {
              canUnlock = false;
            }
            break;
        }

        if (!canUnlock) break;
      }

      achievement.progress = progress;

      if (canUnlock && !achievement.isUnlocked) {
        achievement.isUnlocked = true;
        achievement.unlockedAt = new Date().toISOString();
        this.userGameData.availablePoints += achievement.points;
        this.userGameData.statistics.totalAchievements++;
        
        unlockedAchievements.push(achievement);

        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Achievement unlocked: ${achievement.name}`);
      }
    }

    return unlockedAchievements;
  }

  /**
   * 获取要求的当前值
   */
  private getCurrentValueForRequirement(requirement: AchievementRequirement): number {
    if (!this.userGameData) return 0;

    switch (requirement.action) {
      case GameAction.ADD_CONTACT:
        return this.userGameData.statistics.totalActions.get(GameAction.ADD_CONTACT) || 0;
      case GameAction.SEND_GREETING:
        return this.userGameData.statistics.totalActions.get(GameAction.SEND_GREETING) || 0;
      case GameAction.DAILY_CHECK_IN:
        const checkInStreak = this.userGameData.streaks.get('check_in');
        return checkInStreak?.current || 0;
      default:
        return this.userGameData.statistics.totalActions.get(requirement.action) || 0;
    }
  }

  /**
   * 初始化成就系统
   */
  private async initializeAchievements(): Promise<Achievement[]> {
    return [
      // 里程碑成就
      {
        id: 'first_contact',
        name: '第一位朋友',
        description: '添加你的第一个联系人',
        type: AchievementType.MILESTONE,
        rarity: AchievementRarity.COMMON,
        icon: 'first_contact',
        points: 50,
        requirements: [{ action: GameAction.ADD_CONTACT, target: 1, operator: 'equals' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 1,
        isHidden: false,
        category: 'contacts'
      },
      {
        id: 'social_butterfly',
        name: '社交达人',
        description: '添加50个联系人',
        type: AchievementType.MILESTONE,
        rarity: AchievementRarity.RARE,
        icon: 'social_butterfly',
        points: 200,
        requirements: [{ action: GameAction.ADD_CONTACT, target: 50, operator: 'greater' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 50,
        isHidden: false,
        category: 'contacts'
      },
      // 连续性成就
      {
        id: 'week_streak',
        name: '一周坚持',
        description: '连续签到7天',
        type: AchievementType.STREAK,
        rarity: AchievementRarity.UNCOMMON,
        icon: 'week_streak',
        points: 100,
        requirements: [{ action: GameAction.DAILY_CHECK_IN, target: 7, operator: 'greater' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 7,
        isHidden: false,
        category: 'checkin'
      },
      {
        id: 'month_streak',
        name: '月度坚持者',
        description: '连续签到30天',
        type: AchievementType.STREAK,
        rarity: AchievementRarity.EPIC,
        icon: 'month_streak',
        points: 500,
        requirements: [{ action: GameAction.DAILY_CHECK_IN, target: 30, operator: 'greater' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 30,
        isHidden: false,
        category: 'checkin'
      },
      // 社交成就
      {
        id: 'greeting_sender',
        name: '祝福使者',
        description: '发送100条生日祝福',
        type: AchievementType.SOCIAL,
        rarity: AchievementRarity.RARE,
        icon: 'greeting_sender',
        points: 300,
        requirements: [{ action: GameAction.SEND_GREETING, target: 100, operator: 'greater' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 100,
        isHidden: false,
        category: 'greetings'
      },
      // 特殊成就
      {
        id: 'ar_pioneer',
        name: 'AR先锋',
        description: '创建你的第一张AR生日卡片',
        type: AchievementType.SPECIAL,
        rarity: AchievementRarity.EPIC,
        icon: 'ar_pioneer',
        points: 150,
        requirements: [{ action: GameAction.CREATE_AR_CARD, target: 1, operator: 'equals' }],
        isUnlocked: false,
        progress: 0,
        maxProgress: 1,
        isHidden: false,
        category: 'ar_cards'
      }
    ];
  }

  /**
   * 初始化每日任务
   */
  private async initializeDailyTasks(): Promise<void> {
    if (!this.userGameData) return;

    const today = new Date().toDateString();
    const tasksNeedRefresh = this.userGameData.dailyTasks.length === 0 || 
      this.userGameData.dailyTasks.some(task => new Date(task.expiresAt).toDateString() !== today);

    if (tasksNeedRefresh) {
      await this.generateDailyTasks();
    }
  }

  /**
   * 生成每日任务
   */
  private async generateDailyTasks(): Promise<void> {
    if (!this.userGameData) return;

    const today = new Date();
    const tomorrow = new Date(today.getTime() + 24 * 60 * 60 * 1000);

    const taskTemplates = [
      {
        name: '每日签到',
        description: '完成今日签到',
        action: GameAction.DAILY_CHECK_IN,
        target: 1,
        points: 10,
        icon: 'daily_checkin',
        difficulty: TaskDifficulty.EASY
      },
      {
        name: '发送祝福',
        description: '发送2条生日祝福',
        action: GameAction.SEND_GREETING,
        target: 2,
        points: 20,
        icon: 'send_greeting',
        difficulty: TaskDifficulty.MEDIUM
      },
      {
        name: '分享生日',
        description: '分享1个生日信息',
        action: GameAction.SHARE_BIRTHDAY,
        target: 1,
        points: 15,
        icon: 'share_birthday',
        difficulty: TaskDifficulty.EASY
      },
      {
        name: '创建AR卡片',
        description: '制作1张AR生日卡片',
        action: GameAction.CREATE_AR_CARD,
        target: 1,
        points: 30,
        icon: 'create_ar',
        difficulty: TaskDifficulty.HARD
      }
    ];

    // 随机选择3个任务
    const selectedTasks = taskTemplates
      .sort(() => Math.random() - 0.5)
      .slice(0, 3)
      .map((template, index) => ({
        id: `daily_task_${today.getTime()}_${index}`,
        name: template.name,
        description: template.description,
        action: template.action,
        target: template.target,
        points: template.points,
        progress: 0,
        isCompleted: false,
        expiresAt: tomorrow.toISOString(),
        icon: template.icon,
        difficulty: template.difficulty
      }));

    this.userGameData.dailyTasks = selectedTasks;
    await this.saveUserGameData();
  }

  /**
   * 刷新每日任务
   */
  private async refreshDailyTasks(): Promise<void> {
    const today = new Date().toDateString();
    
    if (this.userGameData && this.userGameData.dailyTasks.length > 0) {
      const taskExpired = new Date(this.userGameData.dailyTasks[0].expiresAt).toDateString() !== today;
      
      if (taskExpired) {
        await this.generateDailyTasks();
      }
    }
  }

  /**
   * 更新每日任务进度
   */
  private async updateDailyTaskProgress(action: GameAction): Promise<void> {
    if (!this.userGameData) return;

    for (const task of this.userGameData.dailyTasks) {
      if (task.action === action && !task.isCompleted) {
        task.progress = Math.min(task.progress + 1, task.target);
        
        if (task.progress >= task.target) {
          task.isCompleted = true;
          this.userGameData.availablePoints += task.points;
          
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
            `Daily task completed: ${task.name}`);
        }
      }
    }
  }

  /**
   * 获取动作描述
   */
  private getActionDescription(action: GameAction): string {
    const descriptions: Record<GameAction, string> = {
      [GameAction.ADD_CONTACT]: '添加联系人',
      [GameAction.SEND_GREETING]: '发送生日祝福',
      [GameAction.CREATE_AR_CARD]: '创建AR生日卡片',
      [GameAction.SHARE_BIRTHDAY]: '分享生日信息',
      [GameAction.DAILY_CHECK_IN]: '每日签到',
      [GameAction.CONTINUOUS_DAYS]: '连续签到奖励',
      [GameAction.INVITE_FRIEND]: '邀请好友',
      [GameAction.COMPLETE_PROFILE]: '完善个人资料',
      [GameAction.USE_VOICE_GREETING]: '使用语音祝福',
      [GameAction.CUSTOMIZE_THEME]: '自定义主题',
      [GameAction.BACKUP_DATA]: '备份数据',
      [GameAction.EARLY_REMINDER]: '提前提醒',
      [GameAction.MULTIPLE_GREETINGS]: '发送多条祝福',
      [GameAction.SOCIAL_SHARE]: '社交分享',
      [GameAction.FEEDBACK_PROVIDED]: '提供反馈'
    };

    return descriptions[action] || '未知动作';
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      await this.saveUserGameData();
      this.userGameData = null;
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'GameificationService cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup GameificationService: ${error}`);
    }
  }
}