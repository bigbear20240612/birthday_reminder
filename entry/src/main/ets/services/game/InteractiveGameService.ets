/**
 * 互动游戏服务
 * 提供生日相关的小游戏，增加用户参与度和趣味性
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { preferences } from '@kit.ArkData';
import { LogConstants, StorageKeys } from '../../common/constants/AppConstants';
import { GameAction, GameificationService } from './GameificationService';
import { Contact } from '../../common/types/ContactTypes';

/**
 * 游戏类型枚举
 */
export enum GameType {
  BIRTHDAY_QUIZ = 'birthday_quiz',        // 生日知识问答
  MEMORY_MATCH = 'memory_match',          // 记忆匹配游戏
  GREETING_CREATOR = 'greeting_creator',  // 祝福语创作
  DATE_CHALLENGE = 'date_challenge',      // 日期挑战
  FRIENDSHIP_TEST = 'friendship_test',    // 友谊测试
  LUCKY_WHEEL = 'lucky_wheel',           // 幸运转盘
  PUZZLE_GAME = 'puzzle_game',           // 拼图游戏
  WORD_CHAIN = 'word_chain'              // 词语接龙
}

/**
 * 游戏难度枚举
 */
export enum GameDifficulty {
  EASY = 'easy',
  MEDIUM = 'medium',
  HARD = 'hard',
  EXPERT = 'expert'
}

/**
 * 游戏状态枚举
 */
export enum GameState {
  NOT_STARTED = 'not_started',
  PLAYING = 'playing',
  PAUSED = 'paused',
  COMPLETED = 'completed',
  FAILED = 'failed'
}

/**
 * 游戏配置接口
 */
export interface GameConfig {
  id: string;
  type: GameType;
  name: string;
  description: string;
  difficulty: GameDifficulty;
  icon: string;
  maxTime: number;          // 最大游戏时间(秒)
  maxAttempts: number;      // 最大尝试次数
  pointsReward: number;     // 积分奖励
  energyCost: number;       // 能量消耗
  unlockLevel: number;      // 解锁等级
  rules: string[];          // 游戏规则
  tips: string[];           // 游戏提示
}

/**
 * 游戏会话接口
 */
export interface GameSession {
  id: string;
  userId: string;
  config: GameConfig;
  state: GameState;
  score: number;
  attempts: number;
  timeSpent: number;        // 已用时间(秒)
  startTime: string;
  endTime?: string;
  data: Record<string, any>; // 游戏特定数据
  achievements: string[];    // 本次游戏获得的成就
}

/**
 * 游戏结果接口
 */
export interface GameResult {
  session: GameSession;
  isWin: boolean;
  finalScore: number;
  performance: GamePerformance;
  rewards: GameReward[];
  statistics: GameStatistics;
}

/**
 * 游戏表现接口
 */
export interface GamePerformance {
  accuracy: number;         // 准确率
  speed: number;           // 速度得分
  efficiency: number;      // 效率得分
  streak: number;          // 连击数
  perfectRounds: number;   // 完美回合数
  rating: PerformanceRating;
}

/**
 * 表现评级枚举
 */
export enum PerformanceRating {
  S = 'S',    // 完美
  A = 'A',    // 优秀
  B = 'B',    // 良好
  C = 'C',    // 一般
  D = 'D'     // 较差
}

/**
 * 游戏奖励接口
 */
export interface GameReward {
  type: 'points' | 'currency' | 'item' | 'achievement';
  id: string;
  amount: number;
  description: string;
}

/**
 * 游戏统计接口
 */
export interface GameStatistics {
  totalGames: number;
  totalWins: number;
  totalScore: number;
  bestScore: number;
  averageScore: number;
  totalTimePlayed: number;
  favoriteGame: GameType;
  perfectGames: number;
  currentStreak: number;
  bestStreak: number;
}

/**
 * 问答题目接口
 */
export interface QuizQuestion {
  id: string;
  question: string;
  options: string[];
  correctAnswer: number;
  explanation: string;
  difficulty: GameDifficulty;
  category: string;
  points: number;
}

/**
 * 记忆卡片接口
 */
export interface MemoryCard {
  id: string;
  content: string;
  image?: string;
  isFlipped: boolean;
  isMatched: boolean;
  position: number;
}

export class InteractiveGameService {
  private static instance: InteractiveGameService;
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private gameService = GameificationService.getInstance();
  
  // 游戏配置
  private gameConfigs: Map<GameType, GameConfig> = new Map();
  
  // 活跃的游戏会话
  private activeSessions: Map<string, GameSession> = new Map();
  
  // 游戏统计数据
  private gameStatistics: GameStatistics | null = null;

  private constructor() {
    this.initializeGameConfigs();
  }

  public static getInstance(): InteractiveGameService {
    if (!InteractiveGameService.instance) {
      InteractiveGameService.instance = new InteractiveGameService();
    }
    return InteractiveGameService.instance;
  }

  /**
   * 初始化互动游戏服务
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.GAME_PREFS);
      
      // 加载游戏统计
      await this.loadGameStatistics();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'InteractiveGameService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize InteractiveGameService: ${error}`);
      throw error;
    }
  }

  /**
   * 获取可用游戏列表
   */
  getAvailableGames(userLevel: number = 1): GameConfig[] {
    return Array.from(this.gameConfigs.values())
      .filter(config => config.unlockLevel <= userLevel)
      .sort((a, b) => a.unlockLevel - b.unlockLevel);
  }

  /**
   * 开始游戏
   */
  async startGame(gameType: GameType, userId: string = 'default'): Promise<GameSession> {
    try {
      const config = this.gameConfigs.get(gameType);
      if (!config) {
        throw new Error(`Game config not found: ${gameType}`);
      }

      // 检查能量是否足够
      // TODO: 检查虚拟货币中的能量

      const session: GameSession = {
        id: `game_${Date.now()}`,
        userId,
        config,
        state: GameState.PLAYING,
        score: 0,
        attempts: 0,
        timeSpent: 0,
        startTime: new Date().toISOString(),
        data: this.initializeGameData(gameType),
        achievements: []
      };

      this.activeSessions.set(session.id, session);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Game started: ${gameType}, Session: ${session.id}`);

      return session;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to start game: ${error}`);
      throw error;
    }
  }

  /**
   * 结束游戏
   */
  async endGame(sessionId: string): Promise<GameResult> {
    try {
      const session = this.activeSessions.get(sessionId);
      if (!session) {
        throw new Error(`Game session not found: ${sessionId}`);
      }

      session.state = GameState.COMPLETED;
      session.endTime = new Date().toISOString();
      session.timeSpent = this.calculateTimeSpent(session);

      // 计算游戏表现
      const performance = this.calculateGamePerformance(session);
      
      // 计算奖励
      const rewards = this.calculateGameRewards(session, performance);
      
      // 发放奖励
      await this.grantRewards(rewards, session.userId);

      // 更新统计数据
      await this.updateGameStatistics(session, performance);

      const result: GameResult = {
        session,
        isWin: this.isGameWon(session, performance),
        finalScore: session.score,
        performance,
        rewards,
        statistics: this.gameStatistics!
      };

      // 清理会话
      this.activeSessions.delete(sessionId);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Game ended: ${session.config.type}, Score: ${session.score}`);

      return result;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to end game: ${error}`);
      throw error;
    }
  }

  /**
   * 暂停游戏
   */
  pauseGame(sessionId: string): boolean {
    try {
      const session = this.activeSessions.get(sessionId);
      if (!session || session.state !== GameState.PLAYING) {
        return false;
      }

      session.state = GameState.PAUSED;
      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to pause game: ${error}`);
      return false;
    }
  }

  /**
   * 恢复游戏
   */
  resumeGame(sessionId: string): boolean {
    try {
      const session = this.activeSessions.get(sessionId);
      if (!session || session.state !== GameState.PAUSED) {
        return false;
      }

      session.state = GameState.PLAYING;
      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to resume game: ${error}`);
      return false;
    }
  }

  /**
   * 获取游戏会话
   */
  getGameSession(sessionId: string): GameSession | null {
    return this.activeSessions.get(sessionId) || null;
  }

  /**
   * 更新游戏数据
   */
  updateGameData(sessionId: string, data: Record<string, any>): boolean {
    try {
      const session = this.activeSessions.get(sessionId);
      if (!session) {
        return false;
      }

      session.data = { ...session.data, ...data };
      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update game data: ${error}`);
      return false;
    }
  }

  /**
   * 获取生日问答题目
   */
  getBirthdayQuizQuestions(difficulty: GameDifficulty, count: number = 10): QuizQuestion[] {
    const allQuestions = this.generateBirthdayQuestions();
    const filteredQuestions = allQuestions.filter(q => q.difficulty === difficulty);
    
    // 随机选择指定数量的题目
    const shuffled = filteredQuestions.sort(() => Math.random() - 0.5);
    return shuffled.slice(0, count);
  }

  /**
   * 获取记忆匹配卡片
   */
  getMemoryCards(contacts: Contact[], pairs: number = 8): MemoryCard[] {
    const cards: MemoryCard[] = [];
    const selectedContacts = contacts.slice(0, pairs);

    selectedContacts.forEach((contact, index) => {
      // 创建一对卡片
      cards.push({
        id: `card_${index}_1`,
        content: contact.name,
        isFlipped: false,
        isMatched: false,
        position: index * 2
      });

      cards.push({
        id: `card_${index}_2`,
        content: this.formatBirthday(contact.birthday.date),
        isFlipped: false,
        isMatched: false,
        position: index * 2 + 1
      });
    });

    // 随机打乱卡片位置
    return cards.sort(() => Math.random() - 0.5).map((card, index) => ({
      ...card,
      position: index
    }));
  }

  /**
   * 获取祝福语创作挑战
   */
  getGreetingCreatorChallenge(): { theme: string; requirements: string[]; examples: string[] } {
    const themes = ['温馨', '搞笑', '诗意', '现代', '传统', '创意'];
    const requirements = [
      '包含生日祝福',
      '字数在20-50字之间',
      '使用积极正面的词汇',
      '体现主题特色'
    ];
    const examples = [
      '愿你的生日充满无穷的快乐，愿你今天的回忆温馨，愿你今天的梦想甜美，愿你这一年称心如意！',
      '生日快乐！愿你的人生道路永远充满阳光，每一天都有新的希望和快乐！'
    ];

    return {
      theme: themes[Math.floor(Math.random() * themes.length)],
      requirements,
      examples
    };
  }

  /**
   * 获取游戏统计数据
   */
  getGameStatistics(): GameStatistics | null {
    return this.gameStatistics;
  }

  // 私有方法

  /**
   * 初始化游戏配置
   */
  private initializeGameConfigs(): void {
    // 生日知识问答
    this.gameConfigs.set(GameType.BIRTHDAY_QUIZ, {
      id: 'birthday_quiz',
      type: GameType.BIRTHDAY_QUIZ,
      name: '生日知识问答',
      description: '测试你的生日相关知识',
      difficulty: GameDifficulty.MEDIUM,
      icon: 'quiz',
      maxTime: 300,
      maxAttempts: 1,
      pointsReward: 50,
      energyCost: 10,
      unlockLevel: 1,
      rules: [
        '回答10道生日相关问题',
        '每题有4个选项',
        '答对得分，答错不扣分',
        '时间限制5分钟'
      ],
      tips: [
        '仔细阅读题目',
        '不确定时可以猜测',
        '注意时间限制'
      ]
    });

    // 记忆匹配游戏
    this.gameConfigs.set(GameType.MEMORY_MATCH, {
      id: 'memory_match',
      type: GameType.MEMORY_MATCH,
      name: '记忆匹配',
      description: '匹配联系人和生日',
      difficulty: GameDifficulty.EASY,
      icon: 'memory',
      maxTime: 180,
      maxAttempts: 20,
      pointsReward: 30,
      energyCost: 5,
      unlockLevel: 1,
      rules: [
        '翻开卡片找到匹配对',
        '匹配联系人姓名和生日',
        '尽量减少翻卡次数',
        '时间越短得分越高'
      ],
      tips: [
        '记住已翻开的卡片位置',
        '先翻开不同区域的卡片',
        '集中注意力记忆'
      ]
    });

    // 祝福语创作
    this.gameConfigs.set(GameType.GREETING_CREATOR, {
      id: 'greeting_creator',
      type: GameType.GREETING_CREATOR,
      name: '祝福语创作',
      description: '创作独特的生日祝福',
      difficulty: GameDifficulty.HARD,
      icon: 'creativity',
      maxTime: 600,
      maxAttempts: 1,
      pointsReward: 80,
      energyCost: 15,
      unlockLevel: 3,
      rules: [
        '根据主题创作祝福语',
        '符合字数要求',
        '内容积极正面',
        '体现创意和个性'
      ],
      tips: [
        '发挥想象力',
        '参考示例祝福语',
        '注意语言表达',
        '检查拼写和语法'
      ]
    });

    // 幸运转盘
    this.gameConfigs.set(GameType.LUCKY_WHEEL, {
      id: 'lucky_wheel',
      type: GameType.LUCKY_WHEEL,
      name: '幸运转盘',
      description: '转动转盘获得奖励',
      difficulty: GameDifficulty.EASY,
      icon: 'wheel',
      maxTime: 60,
      maxAttempts: 3,
      pointsReward: 20,
      energyCost: 3,
      unlockLevel: 1,
      rules: [
        '每天可转3次',
        '获得随机奖励',
        '奖励包括积分、道具等',
        '连续转动有额外奖励'
      ],
      tips: [
        '每天都来转一转',
        '连续参与获得更多奖励',
        '运气也是实力的一部分'
      ]
    });
  }

  /**
   * 初始化游戏数据
   */
  private initializeGameData(gameType: GameType): Record<string, any> {
    switch (gameType) {
      case GameType.BIRTHDAY_QUIZ:
        return {
          questions: this.getBirthdayQuizQuestions(GameDifficulty.MEDIUM),
          currentQuestionIndex: 0,
          correctAnswers: 0,
          wrongAnswers: 0
        };

      case GameType.MEMORY_MATCH:
        return {
          cards: [],
          flippedCards: [],
          matchedPairs: 0,
          totalPairs: 8,
          moves: 0
        };

      case GameType.GREETING_CREATOR:
        return {
          challenge: this.getGreetingCreatorChallenge(),
          userGreeting: '',
          wordCount: 0,
          creativity: 0
        };

      case GameType.LUCKY_WHEEL:
        return {
          spinsToday: 0,
          maxSpins: 3,
          rewards: []
        };

      default:
        return {};
    }
  }

  /**
   * 生成生日问答题目
   */
  private generateBirthdayQuestions(): QuizQuestion[] {
    return [
      {
        id: 'q1',
        question: '世界上第一首生日歌是什么时候创作的？',
        options: ['1893年', '1901年', '1912年', '1925年'],
        correctAnswer: 0,
        explanation: 'Happy Birthday to You是在1893年由Patty Hill和Mildred J. Hill姐妹创作的。',
        difficulty: GameDifficulty.MEDIUM,
        category: '历史',
        points: 10
      },
      {
        id: 'q2',
        question: '中国传统生日庆祝中，长寿面的寓意是什么？',
        options: ['健康长寿', '财源广进', '学业进步', '家庭和睦'],
        correctAnswer: 0,
        explanation: '长寿面象征着健康长寿，是中国传统生日庆祝的重要食物。',
        difficulty: GameDifficulty.EASY,
        category: '文化',
        points: 5
      },
      {
        id: 'q3',
        question: '生日蛋糕上插蜡烛的传统起源于哪个古代文明？',
        options: ['古埃及', '古希腊', '古罗马', '古巴比伦'],
        correctAnswer: 1,
        explanation: '古希腊人在庆祝月亮女神阿耳忒弥斯生日时会在蛋糕上插蜡烛。',
        difficulty: GameDifficulty.HARD,
        category: '历史',
        points: 15
      },
      {
        id: 'q4',
        question: '按照传统，吹灭生日蜡烛时要做什么？',
        options: ['大声唱歌', '许愿', '鼓掌', '拍照'],
        correctAnswer: 1,
        explanation: '传统上，过生日的人要在吹灭蜡烛前许一个愿望。',
        difficulty: GameDifficulty.EASY,
        category: '传统',
        points: 5
      },
      {
        id: 'q5',
        question: '十二生肖中，哪个生肖被认为最长寿？',
        options: ['龟', '龙', '猴', '鸡'],
        correctAnswer: 0,
        explanation: '龟被认为是长寿的象征，"龟龄鹤寿"是常见的祝寿词。',
        difficulty: GameDifficulty.MEDIUM,
        category: '文化',
        points: 10
      }
    ];
  }

  /**
   * 计算游戏时间
   */
  private calculateTimeSpent(session: GameSession): number {
    if (!session.endTime) return 0;
    
    const startTime = new Date(session.startTime).getTime();
    const endTime = new Date(session.endTime).getTime();
    return Math.floor((endTime - startTime) / 1000);
  }

  /**
   * 计算游戏表现
   */
  private calculateGamePerformance(session: GameSession): GamePerformance {
    const config = session.config;
    
    // 基础计算
    let accuracy = 0;
    let speed = 0;
    let efficiency = 0;
    let streak = 0;
    let perfectRounds = 0;

    switch (config.type) {
      case GameType.BIRTHDAY_QUIZ:
        const quizData = session.data;
        const totalQuestions = quizData.questions?.length || 10;
        const correctAnswers = quizData.correctAnswers || 0;
        accuracy = correctAnswers / totalQuestions;
        speed = Math.max(0, (config.maxTime - session.timeSpent) / config.maxTime);
        efficiency = accuracy * speed;
        perfectRounds = correctAnswers === totalQuestions ? 1 : 0;
        break;

      case GameType.MEMORY_MATCH:
        const memoryData = session.data;
        const totalMoves = memoryData.moves || 0;
        const optimalMoves = (memoryData.totalPairs || 8) * 2;
        efficiency = Math.max(0, (optimalMoves / Math.max(totalMoves, 1)));
        accuracy = efficiency;
        speed = Math.max(0, (config.maxTime - session.timeSpent) / config.maxTime);
        perfectRounds = efficiency > 0.9 ? 1 : 0;
        break;

      default:
        accuracy = 0.5;
        speed = 0.5;
        efficiency = 0.5;
    }

    // 计算评级
    const overallScore = (accuracy + speed + efficiency) / 3;
    let rating: PerformanceRating;
    
    if (overallScore >= 0.9) rating = PerformanceRating.S;
    else if (overallScore >= 0.8) rating = PerformanceRating.A;
    else if (overallScore >= 0.7) rating = PerformanceRating.B;
    else if (overallScore >= 0.6) rating = PerformanceRating.C;
    else rating = PerformanceRating.D;

    return {
      accuracy,
      speed,
      efficiency,
      streak,
      perfectRounds,
      rating
    };
  }

  /**
   * 计算游戏奖励
   */
  private calculateGameRewards(session: GameSession, performance: GamePerformance): GameReward[] {
    const rewards: GameReward[] = [];
    const basePoints = session.config.pointsReward;
    
    // 基础积分奖励
    let finalPoints = Math.floor(basePoints * performance.efficiency);
    
    // 表现加成
    switch (performance.rating) {
      case PerformanceRating.S:
        finalPoints = Math.floor(finalPoints * 1.5);
        break;
      case PerformanceRating.A:
        finalPoints = Math.floor(finalPoints * 1.2);
        break;
      case PerformanceRating.B:
        finalPoints = Math.floor(finalPoints * 1.1);
        break;
    }

    rewards.push({
      type: 'points',
      id: 'game_points',
      amount: finalPoints,
      description: `游戏积分奖励`
    });

    // 完美表现额外奖励
    if (performance.rating === PerformanceRating.S) {
      rewards.push({
        type: 'currency',
        id: 'perfect_bonus',
        amount: 5,
        description: '完美表现奖励'
      });
    }

    return rewards;
  }

  /**
   * 发放奖励
   */
  private async grantRewards(rewards: GameReward[], userId: string): Promise<void> {
    try {
      for (const reward of rewards) {
        switch (reward.type) {
          case 'points':
            await this.gameService.recordAction(
              GameAction.COMPLETE_PROFILE, 
              { gameReward: true, points: reward.amount },
              userId
            );
            break;
          // TODO: 处理其他类型的奖励
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to grant rewards: ${error}`);
    }
  }

  /**
   * 判断游戏是否获胜
   */
  private isGameWon(session: GameSession, performance: GamePerformance): boolean {
    switch (session.config.type) {
      case GameType.BIRTHDAY_QUIZ:
        return performance.accuracy >= 0.6; // 60%正确率
      case GameType.MEMORY_MATCH:
        return performance.efficiency > 0.5; // 50%效率
      case GameType.GREETING_CREATOR:
        return session.data.creativity >= 60; // 创意分60分以上
      default:
        return performance.accuracy >= 0.5;
    }
  }

  /**
   * 更新游戏统计
   */
  private async updateGameStatistics(session: GameSession, performance: GamePerformance): Promise<void> {
    try {
      if (!this.gameStatistics) {
        this.gameStatistics = this.createDefaultStatistics();
      }

      const stats = this.gameStatistics;
      const isWin = this.isGameWon(session, performance);

      stats.totalGames++;
      if (isWin) {
        stats.totalWins++;
        stats.currentStreak++;
        stats.bestStreak = Math.max(stats.bestStreak, stats.currentStreak);
      } else {
        stats.currentStreak = 0;
      }

      stats.totalScore += session.score;
      stats.bestScore = Math.max(stats.bestScore, session.score);
      stats.averageScore = stats.totalScore / stats.totalGames;
      stats.totalTimePlayed += session.timeSpent;

      if (performance.rating === PerformanceRating.S) {
        stats.perfectGames++;
      }

      await this.saveGameStatistics();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update game statistics: ${error}`);
    }
  }

  /**
   * 加载游戏统计
   */
  private async loadGameStatistics(): Promise<void> {
    try {
      const savedData = await this.preferences?.get(StorageKeys.GAME_PREFS, null);
      
      if (savedData) {
        this.gameStatistics = JSON.parse(savedData as string);
      } else {
        this.gameStatistics = this.createDefaultStatistics();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load game statistics: ${error}`);
      this.gameStatistics = this.createDefaultStatistics();
    }
  }

  /**
   * 保存游戏统计
   */
  private async saveGameStatistics(): Promise<void> {
    try {
      if (this.gameStatistics) {
        await this.preferences?.put(StorageKeys.GAME_PREFS, JSON.stringify(this.gameStatistics));
        await this.preferences?.flush();
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save game statistics: ${error}`);
    }
  }

  /**
   * 创建默认统计数据
   */
  private createDefaultStatistics(): GameStatistics {
    return {
      totalGames: 0,
      totalWins: 0,
      totalScore: 0,
      bestScore: 0,
      averageScore: 0,
      totalTimePlayed: 0,
      favoriteGame: GameType.BIRTHDAY_QUIZ,
      perfectGames: 0,
      currentStreak: 0,
      bestStreak: 0
    };
  }

  /**
   * 格式化生日日期
   */
  private formatBirthday(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    } catch {
      return dateStr;
    }
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      await this.saveGameStatistics();
      this.activeSessions.clear();
      this.gameConfigs.clear();
      this.gameStatistics = null;
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'InteractiveGameService cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup InteractiveGameService: ${error}`);
    }
  }
}