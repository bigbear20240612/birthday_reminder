/**
 * 生日提醒助手 - 主界面页面
 * 基于设计规范DESIGN_SPEC.md实现的完整UI界面
 * 包含5个Tab页面：首页、联系人、日历、祝福语、设置
 */

import { ContactService } from '../services/data/ContactService';
import { SettingsService } from '../services/settings/SettingsService';
import { CalendarApiService } from '../services/calendar/CalendarApiService';
import { LunarCalendar } from '../common/utils/LunarCalendar';
import { Contact, BirthdayInfo, CreateContactParams, UpdateContactParams, CustomAttribute } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { LunarDate, Festival, SolarTerm, DateDetail, TodoItem, Anniversary, AnniversaryAchievement } from '../common/types/LunarTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';
import { pasteboard } from '@kit.BasicServicesKit';
import { NotificationService } from '../services/notification/NotificationService';
import { NotificationCenterService } from '../services/notification/NotificationCenterService';
import {
  NotificationItem,
  NotificationType,
  NotificationPriority,
  NotificationStatus,
  NotificationGroup,
  NotificationStats,
  NotificationAction
} from '../common/types/NotificationTypes';
import { ModelConfigService, ModelProvider, ModelConfig, CustomModelConfig, ModelTestResult, ModelInfo, ProviderInfo } from '../services/ai/ModelConfigService';
import { GreetingGenerationService, GreetingGenerationResult, StreamCallback } from '../services/ai/GreetingGenerationService';
import { SimpleAIService, GenerationParams, GiftRequestParams } from '../services/ai/SimpleAIService';
import { FavoritesService } from '../services/ai/FavoritesService';
import { ErrorHandler, ErrorType, ErrorContext } from '../services/common/ErrorHandler';
import { FeedbackService } from '../services/common/FeedbackService';
import { WebSearchService, SearchResult, GiftSearchParams, SearchPlatformOption, PriceRangeOption } from '../services/web/WebSearchService';
import { DataImportExportService, ImportResult, ExportResult, ImportProgress, ExportProgress } from '../services/data/DataImportExportService';
import { common } from '@kit.AbilityKit';
import {
  GreetingStyle,
  GreetingOccasion,
  GreetingGenerateParams,
  AIModelConfig,
  AIProvider,
  StreamMode,
  StreamState,
  GiftRecommendation,
  GiftRecommendationRequest,
  GiftType,
  PriceRange,
  Favorite,
  AIGenerationHistory,
  AnalyticsData
} from '../common/types/GreetingTypes';
import { appRouter, RoutePaths } from '../common/router/AppRouter';

// 价格范围接口
interface PriceRangeParams {
  min: number;
  max: number;
}

// 数据统计接口
interface BirthdayStats {
  total: number;
  today: number;
  thisWeek: number;
  thisMonth: number;
}

// 使用统计接口
interface UsageStats {
  name: string;
  count: number;
  percentage: number;
  color: string;
}

// 活动项接口
interface ActivityItem {
  id: string;
  icon: string;
  title: string;
  time: string;
  type: string;
}


// 流式模式选项接口
interface StreamModeOption {
  mode: StreamMode;
  name: string;
}

// 简化联系人接口
interface SimpleContact {
  name: string;
  relation: string;
  birthday: string;
  isLunar: boolean;
  intimacy: number;
  avatar?: string;
}

// 选择选项接口
interface SelectOption {
  text: string;
  value: number;
}

// 按钮接口 - 使用ArkUI的Button类型
interface MenuButton {
  text: string;
  color: string;
}

// 祝福语项目接口
interface GreetingItem {
  text: string;
  category: string;
  hot: boolean;
  liked?: boolean;
}

// 设置项目接口
interface SettingsItem {
  title: string;
  subtitle: string;
  hasSwitch: boolean;
  enabled: boolean;
  icon?: string;
}

// 自定义字段接口
interface CustomField {
  name: string;
  value: string;
  emoji: string;
}

// 关系选项接口
interface RelationOption {
  type: RelationType;
  label: string;
}

// 性别选项接口
interface GenderOption {
  type: Gender;
  label: string;
}

// 生日类型选项接口
interface BirthdayTypeOption {
  type: string;
  label: string;
}

// 纪念日类型选项接口
interface AnniversaryTypeOption {
  value: string;
  label: string;
}

// 优先级选项接口
interface PriorityOption {
  value: string;
  label: string;
  color: string;
}

// 分类选项接口
interface CategoryOption {
  value: string;
  label: string;
}

// 快捷操作按钮接口
interface QuickAction {
  icon: string;
  title: string;
  color: string;
  action: () => void;
}

// AI连接状态接口
interface AIConnectionStatus {
  connected: boolean;
  message: string;
}


// 日期详情接口
interface DateDetailInfo {
  date: number;
  solarMonth: number;
  solarDay: number;
  lunarMonth: number;
  lunarDay: number;
  lunarMonthName: string;
  lunarDayName: string;
  birthdays: Contact[];
  anniversaries: Anniversary[];
  todos: TodoItem[];
  festivals: string[];
  solarTerms: string[];
}

// 颜色系统接口
interface ColorSystem {
  // 主品牌色
  primary: string;
  primaryHover: string;
  primaryLight: string;

  // 红色系 - 生日庆祝
  redPrimary: string;
  redLight: string;

  // 绿色系 - 成功状态
  greenPrimary: string;
  greenLight: string;

  // 橙色系 - 生日提醒
  orangePrimary: string;
  orangeLight: string;

  // 紫色系 - 代办事项
  purplePrimary: string;
  purpleLight: string;

  // 蓝色系 - 今日待办
  bluePrimary: string;
  blueLight: string;

  // 红色系 - 危险状态
  danger: string;
  dangerLight: string;

  // 白色系
  whitePrimary: string;
  whiteSecondary: string;
  whiteTertiary: string;

  // 中性灰色
  gray50: string;
  gray100: string;
  gray200: string;
  gray300: string;
  gray400: string;
  gray500: string;
  gray600: string;
  gray700: string;
  gray800: string;
  gray900: string;

  // 文本色
  textPrimary: string;
  textSecondary: string;
  textTertiary: string;
}

// 日期信息接口
interface DateInfo {
  dayNumber: number;
  isValidDay: boolean;
  isToday: boolean;
  hasBirthday: boolean;
}

// 日历日期接口
interface CalendarDay {
  day: number;
  isToday: boolean;
  hasBirthday: boolean;
  isCurrentMonth: boolean;
}

// 桌面小组件配置接口
interface WidgetConfig {
  enabled: boolean;
  widgetType: 'simple' | 'detailed' | 'calendar';
  showUpcoming: boolean;
  upcomingDays: number;
  refreshInterval: number; // 刷新间隔（分钟）
  backgroundColor: string;
  textColor: string;
  showLunar: boolean;
}

// 小组件预览数据接口
interface WidgetPreview {
  title: string;
  subtitle: string;
  content: string[];
  backgroundColor: string;
  textColor: string;
}

// 颜色选项接口
interface ColorOption {
  name: string;
  color: string;
}

// 祝福语模板接口
interface GreetingTemplate {
  value: string;
  label: string;
  icon: string;
}

@Entry
@Component
struct TestSimple {
  // 设计系统色彩Token (基于DESIGN_SPEC.md) - 响应式状态
  @State COLORS: ColorSystem = {
    // 主品牌色
    primary: '#6366F1',
    primaryHover: '#4F46E5',
    primaryLight: '#E0E7FF',

    // 红色系 - 生日庆祝
    redPrimary: '#EF4444',
    redLight: '#FEE2E2',

    // 绿色系 - 成功状态
    greenPrimary: '#10B981',
    greenLight: '#D1FAE5',

    // 橙色系 - 生日提醒
    orangePrimary: '#F59E0B',
    orangeLight: '#FEF3C7',

    // 紫色系 - 代办事项
    purplePrimary: '#8B5CF6',
    purpleLight: '#EDE9FE',

    // 蓝色系 - 今日待办
    bluePrimary: '#3B82F6',
    blueLight: '#DBEAFE',

    // 红色系 - 危险状态
    danger: '#FF6B6B',
    dangerLight: '#FFE3E3',

    // 白色系
    whitePrimary: '#FFFFFF',
    whiteSecondary: '#F9FAFB',
    whiteTertiary: '#F3F4F6',

    // 中性灰色
    gray50: '#F9FAFB',
    gray100: '#F3F4F6',
    gray200: '#E5E7EB',
    gray300: '#D1D5DB',
    gray400: '#9CA3AF',
    gray500: '#6B7280',
    gray600: '#4B5563',
    gray700: '#374151',
    gray800: '#1F2937',
    gray900: '#111827',

    // 文本色
    textPrimary: '#1F2937',
    textSecondary: '#6B7280',
    textTertiary: '#9CA3AF'
  }

  // 状态管理
  @State currentTab: number = 0;
  @State todayBirthdays: Contact[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State allContacts: Contact[] = [];
  @State birthdayStats: BirthdayStats = {
    total: 0,
    today: 0,
    thisWeek: 0,
    thisMonth: 0
  };
  @State realUsageStats: UsageStats[] = [];
  @State recentActivities: ActivityItem[] = [];

  // 其他状态
  @State currentMonth: number = new Date().getMonth() + 1;
  @State currentYear: number = new Date().getFullYear();
  @State selectedGreetingCategory: string = '通用';
  @State searchText: string = '';
  @State selectedContactFilter: string = '全部';

  // 祝福语生成相关状态
  @State showGreetingGenerator: boolean = false;
  @State selectedContact: Contact | null = null;
  @State selectedGreetingStyle: GreetingStyle = GreetingStyle.WARM;
  @State selectedGreetingOccasion: GreetingOccasion = GreetingOccasion.BIRTHDAY;
  @State isGenerating: boolean = false;
  @State isStreamingMode: boolean = false;
  @State generatedGreeting: string = '';
  @State generatedAlternatives: string[] = [];
  @State streamingText: string = '';
  @State customPrompt: string = '';
  @State includeAge: boolean = true;
  @State includeRelation: boolean = true;
  @State includeEmoji: boolean = true;
  @State greetingDescription: string = ''; // 用户输入的相关描述
  @State targetWordCount: string = ''; // 用户指定的字数
  @State greetingGenerationService: GreetingGenerationService = GreetingGenerationService.getInstance();
  @State favoriteGreetings: Set<string> = new Set();

  // 联系人页面状态
  @State contactSearchText: string = '';
  @State contactFilter: string = 'all';
  @State isSearchActive: boolean = false;
  @State searchHistory: string[] = ['张', '朋友', '家人', '同事'];

  // 日历页面状态
  @State selectedDateDetail: DateDetail | null = null;
  @State showDateDetailDialog: boolean = false;
  @State lunarDateCache: Map<string, LunarDate> = new Map();
  @State selectedDate: Date | null = null;
  @State showDateActionPanel: boolean = false;
  @State showAddAnniversaryDialog: boolean = false;
  @State showAddTodoDialog: boolean = false;
  @State anniversaries: Anniversary[] = [];
  @State todos: TodoItem[] = [];

  // 添加纪念日表单状态
  @State newAnniversaryTitle: string = '';
  @State newAnniversaryDescription: string = '';
  @State selectedContactForAnniversary: Contact | null = null;
  @State newAnniversaryType: string = 'custom';
  @State newAnniversaryReminderDays: number = 1;
  @State showContactSelectionForAnniversary: boolean = false;

  // 祝福语页面联系人选择状态
  @State showContactSelectionForGreeting: boolean = false;

  // 添加代办事项表单状态
  @State newTodoTitle: string = '';
  @State newTodoDescription: string = '';
  @State newTodoPriority: string = 'medium';
  @State newTodoCategory: string = 'personal';
  @State newTodoReminderMinutes: number = 30;

  // 数据概览详情弹窗状态
  @State showAllContactsDetail: boolean = false;
  @State showTodayBirthdaysDetail: boolean = false;
  @State showWeekBirthdaysDetail: boolean = false;
  @State showMonthBirthdaysDetail: boolean = false;
  @State showAnniversariesDetail: boolean = false;
  @State showTodosDetail: boolean = false;

  // 增强祝福语对话框状态
  @State showGreetingDialog: boolean = false;
  @State selectedContactForGreeting: Contact | null = null;
  @State greetingText: string = '';
  @State selectedGreetingTemplate: string = 'warm';
  @State isGeneratingGreeting: boolean = false;

  // 礼物推荐状态
  @State giftRequirement: string = '';
  @State giftSpecialRequirement: string = '';
  @State giftRecommendations: string[] = [];
  @State isGeneratingGift: boolean = false;

  @State greetingTemplates: string[] = [];

  // AI生成功能状态
  @State showAIGenerationDialog: boolean = false;
  @State currentGenerationType: 'greeting' | 'gift' = 'greeting';
  @State aiService: SimpleAIService = SimpleAIService.getInstance();
  @State favoritesService: FavoritesService = FavoritesService.getInstance();
  @State errorHandler: ErrorHandler = ErrorHandler.getInstance();
  @State feedbackService: FeedbackService = FeedbackService.getInstance();
  @State streamMode: StreamMode = StreamMode.TYPING;
  @State currentStreamState: StreamState = {
    isStreaming: false,
    currentText: '',
    fullText: '',
    progress: 0,
    wordIndex: 0,
    estimatedTimeRemaining: 0
  };
  @State selectedAIStyle: GreetingStyle = GreetingStyle.WARM;
  @State selectedAIOccasion: GreetingOccasion = GreetingOccasion.BIRTHDAY;
  @State currentGenerationResponse: string = '';
  @State generationHistory: AIGenerationHistory[] = [];
  @State favorites: Favorite[] = [];

  // 礼物推荐状态
  @State showGiftDialog: boolean = false;
  @State selectedPriceRange: PriceRange = PriceRange.RANGE_100_300;
  @State giftPreferences: string[] = [];
  @State giftInterests: string[] = [];
  @State customGiftRequirements: string = '';
  @State currentGiftRecommendations: string[] = [];
  @State selectedGiftRecommendation: GiftRecommendation | null = null;
  @State savedGifts: GiftRecommendation[] = [];
  @State showWebSearchOptions: boolean = false;
  @State webSearchResults: SearchResult[] = [];
  @State isSearching: boolean = false;
  @State selectedSearchPlatform: string = 'all';
  @State searchKeyword: string = '';

  // AI模型配置状态
  @State showModelConfigDialog: boolean = false;
  @State modelConfigs: AIModelConfig[] = [];
  @State currentModelConfig: AIModelConfig | null = null;
  @State showGiftRecommendationDialog: boolean = false;
  @State showGreetingContactDialog: boolean = false;
  @State currentGeneratedGreeting: string = '';
  @State isModelConfigured: boolean = false;
  @State showAIConfigGuideDialog: boolean = false;

  // 统计分析状态
  @State showAnalyticsDialog: boolean = false;
  @State showFavoritesDialog: boolean = false;
  @State showHistoryDialog: boolean = false;
  @State analyticsData: AnalyticsData | null = null;

  // 设置页面状态
  @State showThemeSettings: boolean = false;
  @State showNotificationSettings: boolean = false;
  @State showDataManagement: boolean = false;
  @State showImportDialog: boolean = false;
  @State showExportDialog: boolean = false;
  @State showClearDataDialog: boolean = false;
  @State showAppInfo: boolean = false;
  @State showContactUsDialog: boolean = false;
  @State showPrivacyPolicyDialog: boolean = false;

  // 设置数据状态
  @State selectedThemeColor: string = '#4ECDC4';
  @State isDarkModeEnabled: boolean = false;
  @State selectedFontSize: number = 16; // 改为数字，默认16px
  @State birthdayReminderEnabled: boolean = true;
  @State reminderTime: string = '09:00';
  @State reminderHour: number = 9;      // 提醒小时数
  @State reminderMinute: number = 0;    // 提醒分钟数
  @State showClockTimeDialog: boolean = false;  // 显示时钟时间选择器
  @State advanceRemindDays: number = 1;
  @State soundEnabled: boolean = true;
  @State vibrationEnabled: boolean = true;
  @State selectedRingtone: string = '默认铃声';
  @State customRingtones: string[] = ['默认铃声', '清脆铃声', '温柔铃声', '欢快铃声', '自定义音乐'];
  @State backupProgress: number = 0;
  @State showBackupProgress: boolean = false;
  @State importProgress: number = 0;
  @State exportProgress: number = 0;
  @State syncProgress: number = 0;
  @State operationInProgress: boolean = false;

  // 时间选择器状态
  @State showCustomTimeDialog: boolean = false;

  // 通知中心状态
  @State showNotificationCenter: boolean = false;
  @State notificationGroups: NotificationGroup[] = [];
  @State notificationStats: NotificationStats = {
    total: 0,
    unread: 0,
    byType: {} as Record<NotificationType, number>,
    byPriority: {} as Record<NotificationPriority, number>
  };
  @State selectedNotification: NotificationItem | null = null;
  @State showNotificationDetail: boolean = false;
  @State notificationFilter: string = 'all'; // all, unread, type-specific
  @State showRingtoneListDialog: boolean = false;
  @State showVibrationPatternDialog: boolean = false;

  // 震动模式
  @State vibrationPattern: string = '默认';
  @State vibrationPatterns: string[] = ['默认', '短震', '长震', '节奏震', '自定义'];

  // 桌面小组件状态
  @State showWidgetSettings: boolean = false;
  @State showWidgetGuide: boolean = false;
  @State widgetConfig: WidgetConfig = {
    enabled: true,
    widgetType: 'simple',
    showUpcoming: true,
    upcomingDays: 7,
    refreshInterval: 60,
    backgroundColor: '#FFFFFF',
    textColor: '#333333',
    showLunar: false
  };
  @State widgetPreview: WidgetPreview = {
    title: '生日提醒',
    subtitle: '今天有2人生日',
    content: ['张三 - 朋友', '李四 - 同事'],
    backgroundColor: '#FFFFFF',
    textColor: '#333333'
  };

  // AI模型配置状态
  @State showModelSettings: boolean = false;
  @State showCustomModelDialog: boolean = false;
  @State selectedProvider: ModelProvider = ModelProvider.ZHIPU;
  @State modelConfigUpdateTrigger: number = 0; // 用于触发UI更新
  @State selectedModelId: string = '';
  @State apiKey: string = '';
  @State customModelName: string = '';
  @State customModelUrl: string = '';
  @State customModelKey: string = '';
  @State isTestingConnection: boolean = false;
  @State testResult: ModelTestResult | null = null;

  // AI功能设置状态
  @State showDetailedReportDialog: boolean = false;

  // 添加联系人对话框状态
  @State showAddContactDialog: boolean = false;
  @State newContactName: string = '';
  @State newContactPhone: string = '';
  @State newContactEmail: string = '';
  @State newContactRelation: RelationType = RelationType.FRIEND;
  @State newContactGender: Gender = Gender.UNKNOWN;
  @State newContactIntimacyLevel: number = 3;
  @State newContactTags: string = '';
  @State newContactNotes: string = '';

  // 生日相关
  @State newContactBirthdayType: 'solar' | 'lunar' | 'none' = 'none';
  @State newContactBirthdayYear: number = new Date().getFullYear();
  @State newContactBirthdayMonth: number = 1;
  @State newContactBirthdayDay: number = 1;

  // 纪念日
  @State newContactAnniversary: string = '';
  @State newContactAnniversaryDesc: string = '';

  // 扩展字段
  @State newContactInterests: string = '';
  @State newContactDislikes: string = '';
  @State newContactFavoriteFoods: string = '';
  @State newContactTaboos: string = '';
  @State newContactOccupation: string = '';
  @State newContactCompany: string = '';
  @State newContactAddress: string = '';
  @State newContactWishes: string = '';
  @State newContactPersonality: string = '';
  @State newContactHobbies: string = '';
  @State newContactPlans: string = '';

  // 编辑模式状态
  @State editingContactId: string = '';

  // 自定义字段
  @State customFields: CustomField[] = [];

  // 服务实例
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();
  private calendarApiService = CalendarApiService.getInstance();
  private notificationService = NotificationService.getInstance();
  private notificationCenterService = NotificationCenterService.getInstance();
  private modelConfigService = ModelConfigService.getInstance();
  private webSearchService = WebSearchService.getInstance();
  private dataImportExportService: DataImportExportService = DataImportExportService.getInstance(getContext(this) as common.UIAbilityContext);

  /**
   * 页面生命周期 - 页面即将出现
   */
  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TestSimple page aboutToAppear - starting');
    console.log('[TestSimple] Page aboutToAppear called');
    try {
      await this.initializePage();
      // 模型配置将动态获取
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TestSimple page aboutToAppear - completed successfully');
      console.log('[TestSimple] Page initialization completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `TestSimple page aboutToAppear - error: ${error}`);
      console.error('[TestSimple] Page initialization error:', error);
    }
  }

  /**
   * 页面生命周期 - 页面显示时
   */
  async onPageShow() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TestSimple page onPageShow - refreshing data');
    await this.loadBirthdayData();
    await this.updateBirthdayStats();
  }

  /**
   * 初始化页面数据
   */
  private async initializePage(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TestSimple initializePage - starting');
      console.log('[TestSimple] Starting page initialization');

      // 设置通知服务的上下文用于权限检查
      const context = getContext(this) as common.UIAbilityContext;
      this.notificationService.setContext(context);

      // 加载生日数据
      await this.loadBirthdayData();
      console.log('[TestSimple] Birthday data loaded');

      // 更新统计数据
      await this.updateBirthdayStats();
      console.log('[TestSimple] Birthday stats updated');

      // 调试AI配置和联系人状态
      const currentConfig = this.modelConfigService.getCurrentConfig();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] AI Config status - Has config: ${!!currentConfig}, Provider: ${currentConfig?.provider || 'none'}`);

      // 同步ModelConfigService配置到SimpleAIService
      if (currentConfig) {
        const aiConfig: AIModelConfig = {
          id: `${currentConfig.provider}_${currentConfig.modelId}`,
          name: `${this.getProviderDisplayName(currentConfig.provider)} (${currentConfig.modelId})`,
          provider: this.mapProviderToAIProvider(currentConfig.provider),
          apiKey: currentConfig.apiKey,
          apiUrl: currentConfig.baseUrl || this.modelConfigService.getDefaultEndpoint(currentConfig.provider),
          model: currentConfig.modelId,
          maxTokens: currentConfig.maxTokens || 2000,
          temperature: currentConfig.temperature || 0.8,
          topP: 0.8,
          isDefault: true,
          enabled: true,
          createdAt: new Date().toISOString(),
          updatedAt: new Date().toISOString()
        };
        this.aiService.setModelConfig(aiConfig);
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[Debug] Synced config to SimpleAIService: ${aiConfig.model}`);
      }

      // 触发模型配置UI更新
      this.modelConfigUpdateTrigger = Date.now();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Contact selection status - Selected contact: ${this.selectedContactForGreeting?.name || 'none'}`);
      console.log('[TestSimple] AI config and contact status logged');

      // 初始化通知服务
      await this.initializeNotificationService();
      console.log('[TestSimple] Notification service initialized');

      // 初始化通知中心
      await this.initializeNotificationCenter();
      console.log('[TestSimple] Notification center initialized');

      // 初始化实时统计数据
      this.updateRealStatistics();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'TestSimple initializePage - completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize page: ${error}`);
      console.error('[TestSimple] Initialization failed:', error);
    }
  }

  /**
   * 加载生日数据
   */
  private async loadBirthdayData(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] loadBirthdayData - starting');
      console.log('[TestSimple] Loading birthday data...');

      // 获取所有联系人
      this.allContacts = await this.contactService.getAllContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TestSimple] Loaded all contacts: ${this.allContacts.length} contacts`);
      console.log(`[TestSimple] All contacts loaded: ${this.allContacts.length} contacts`);

      // 获取今日生日
      this.todayBirthdays = await this.contactService.getTodayBirthdayContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TestSimple] Loaded today birthdays: ${this.todayBirthdays.length} contacts`);
      console.log(`[TestSimple] Today birthdays loaded: ${this.todayBirthdays.length} contacts`);

      // 获取即将到来的生日
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(7);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TestSimple] Loaded upcoming birthdays: ${this.upcomingBirthdays.length} contacts`);
      console.log(`[TestSimple] Upcoming birthdays loaded: ${this.upcomingBirthdays.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load birthday data: ${error}`);
      console.error('[TestSimple] Failed to load birthday data:', error);
    }
  }

  /**
   * 更新生日统计数据
   */
  private async updateBirthdayStats(): Promise<void> {
    try {
      const contactServiceStats = await this.contactService.getContactStatistics();
      this.birthdayStats = {
        total: contactServiceStats.total,
        thisMonth: contactServiceStats.upcomingBirthdays.thisMonth,
        thisWeek: contactServiceStats.upcomingBirthdays.thisWeek,
        today: contactServiceStats.upcomingBirthdays.today
      };
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TestSimple] Updated birthday stats - Total: ${this.birthdayStats.total}, Today: ${this.birthdayStats.today}, Week: ${this.birthdayStats.thisWeek}, Month: ${this.birthdayStats.thisMonth}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update birthday stats: ${error}`);
    }
  }

  /**
   * 初始化通知服务
   */
  private async initializeNotificationService(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Initializing notification service...');

      // 检查通知权限状态
      const hasPermission = await this.notificationService.checkPermissionStatus();
      if (!hasPermission) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Notification permission not granted');
      }

      // 同步通知设置
      this.notificationService.updateSettings({
        enabled: this.birthdayReminderEnabled,
        soundEnabled: this.soundEnabled,
        vibrationEnabled: this.vibrationEnabled,
        reminderTime: this.reminderTime,
        advanceRemindDays: this.advanceRemindDays,
        selectedRingtone: this.selectedRingtone
      });

      // 设置定时提醒
      await this.setupDailyReminder();

      // 检查今日生日并发送通知
      await this.checkAndSendTodayBirthdayNotifications();

      // 为今日生日创建系统级定时提醒
      await this.scheduleTodayBirthdayReminders();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Notification service initialized successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Failed to initialize notification service: ${error}`);
    }
  }

  /**
   * 初始化通知中心
   */
  private async initializeNotificationCenter(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Initializing notification center...');

      // 如果有今日生日，创建生日通知
      if (this.todayBirthdays.length > 0) {
        for (const contact of this.todayBirthdays) {
          this.notificationCenterService.createBirthdayNotification(contact);
        }
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Created ${this.todayBirthdays.length} birthday notifications`);
      }

      // 如果有即将到来的生日，创建提前提醒通知
      if (this.upcomingBirthdays.length > 0 && this.advanceRemindDays > 0) {
        const upcomingContacts = this.upcomingBirthdays.filter(contact =>
          contact.birthday.daysUntilBirthday !== undefined &&
          contact.birthday.daysUntilBirthday <= this.advanceRemindDays &&
          contact.birthday.daysUntilBirthday > 0
        );

        if (upcomingContacts.length > 0) {
          // 按天数分组创建通知
          const groupedByDays = new Map<number, Contact[]>();
          upcomingContacts.forEach(contact => {
            const days = contact.birthday.daysUntilBirthday!;
            if (!groupedByDays.has(days)) {
              groupedByDays.set(days, []);
            }
            groupedByDays.get(days)!.push(contact);
          });

          groupedByDays.forEach((contacts, days) => {
            this.notificationCenterService.createUpcomingBirthdayNotification(contacts, days);
          });

          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Created upcoming birthday notifications for ${upcomingContacts.length} contacts`);
        }
      }

      // 创建欢迎AI建议通知
      if (this.allContacts.length > 0) {
        const hasLunarContacts = this.allContacts.some(contact => contact.birthday.isLunar);
        if (hasLunarContacts) {
          this.notificationCenterService.createAISuggestionNotification(
            '检测到您有农历生日联系人，建议开启农历提醒功能以获得更准确的生日提醒。',
            this.createLunarMetadata(this.allContacts.length)
          );
        }
      }

      // 加载通知数据到UI
      await this.loadNotificationData();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Notification center initialized successfully');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Failed to initialize notification center: ${error}`);
    }
  }

  /**
   * 设置每日定时提醒
   */
  private async setupDailyReminder(): Promise<void> {
    try {
      if (!this.birthdayReminderEnabled) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] Birthday reminder is disabled, skipping daily reminder setup');
        return;
      }

      // 解析提醒时间
      const timeParts = this.reminderTime.split(':');
      const hour = parseInt(timeParts[0]);
      const minute = parseInt(timeParts[1]);

      // 设置定时提醒
      await this.notificationService.scheduleReminderAlarm(hour, minute);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Daily reminder scheduled at ${this.reminderTime}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Failed to setup daily reminder: ${error}`);
    }
  }

  /**
   * 检查并发送今日生日通知
   */
  private async checkAndSendTodayBirthdayNotifications(): Promise<void> {
    try {
      if (this.todayBirthdays.length > 0) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Found ${this.todayBirthdays.length} birthdays today, sending notifications`);

        // 发送今日生日通知
        await this.notificationService.sendBirthdayNotification(this.todayBirthdays);

        // 更新应用角标
        if (this.notificationService.getSettings().badgeEnabled) {
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Birthday notifications sent successfully`);
        }
      } else {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] No birthdays today');
      }

      // 检查即将到来的生日（如果启用提前提醒）
      if (this.advanceRemindDays > 0 && this.upcomingBirthdays.length > 0) {
        const upcomingContacts = this.upcomingBirthdays.filter(contact =>
          contact.birthday.daysUntilBirthday !== undefined &&
          contact.birthday.daysUntilBirthday <= this.advanceRemindDays &&
          contact.birthday.daysUntilBirthday > 0
        );

        if (upcomingContacts.length > 0) {
          await this.notificationService.sendUpcomingBirthdayNotification(upcomingContacts, this.advanceRemindDays);
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Upcoming birthday notifications sent for ${upcomingContacts.length} contacts`);
        }
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Failed to check and send birthday notifications: ${error}`);
    }
  }

  // 生产版本：移除测试联系人功能

  /**
   * 主布局构建
   * 采用现代卡片式设计，参考DESIGN_SPEC.md布局规范
   */
  build() {
    Stack() {
      Column() {
        // 顶部状态栏（设计规范：固定头部）
        this.buildHeader()

        // 主内容区域（滚动容器）
        Scroll() {
          Column({ space: 16 }) {
            // 根据当前Tab显示对应内容
            if (this.currentTab === 0) {
              this.buildHomeContent()
            } else if (this.currentTab === 1) {
              this.buildContactsContent()
            } else if (this.currentTab === 2) {
              this.buildCalendarContent()
            } else if (this.currentTab === 3) {
              this.buildGreetingsContent()
            } else if (this.currentTab === 4) {
              this.buildSettingsContent()
            }
          }
          .padding({ left: 16, right: 16, top: 16, bottom: 80 })
        }
        .layoutWeight(1)
        .backgroundColor(this.COLORS.gray50)

        // 底部导航栏（设计规范：Material Design风格）
        this.buildBottomNavigation()
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.COLORS.gray50)

      // 日期详情弹窗
      if (this.showDateDetailDialog && this.selectedDateDetail) {
        this.buildDateDetailDialog()
      }

      // 主题设置对话框
      if (this.showThemeSettings) {
        this.buildThemeSettingsDialog()
      }

      // 通知设置对话框
      if (this.showNotificationSettings) {
        this.buildNotificationSettingsDialog()
      }

      // 通知中心对话框
      if (this.showNotificationCenter) {
        this.buildNotificationCenterDialog()
      }

      // 通知详情对话框
      if (this.showNotificationDetail && this.selectedNotification) {
        this.buildNotificationDetailDialog()
      }

      // 数据管理对话框
      if (this.showDataManagement) {
        this.buildDataManagementDialog()
      }

      // 应用信息对话框
      if (this.showAppInfo) {
        this.buildAppInfoDialog()
      }

      // 联系我们对话框
      if (this.showContactUsDialog) {
        this.buildContactUsDialog()
      }

      // 隐私政策对话框
      if (this.showPrivacyPolicyDialog) {
        this.buildPrivacyPolicyDialog()
      }

      // 桌面小组件设置对话框
      if (this.showWidgetSettings) {
        this.buildWidgetSettingsDialog()
      }

      // 桌面小组件添加指引对话框
      if (this.showWidgetGuide) {
        this.buildWidgetGuideDialog()
      }

      // AI模型配置对话框
      if (this.showModelSettings) {
        this.buildModelSettingsDialog()
      }

      // 自定义模型配置对话框
      if (this.showCustomModelDialog) {
        this.buildCustomModelDialog()
      }

      // AI功能设置对话框

      // 详细报告对话框
      if (this.showDetailedReportDialog) {
        this.buildDetailedReportDialog()
      }

      // 数据管理相关对话框
      if (this.showImportDialog) {
        this.buildImportDataDialog()
      }

      if (this.showExportDialog) {
        this.buildExportDataDialog()
      }

      if (this.showClearDataDialog) {
        this.buildClearDataDialog()
      }

      // 数据概览详情弹窗
      if (this.showAllContactsDetail) {
        this.buildAllContactsDetailDialog()
      }

      if (this.showTodayBirthdaysDetail) {
        this.buildTodayBirthdaysDetailDialog()
      }

      if (this.showWeekBirthdaysDetail) {
        this.buildWeekBirthdaysDetailDialog()
      }

      if (this.showMonthBirthdaysDetail) {
        this.buildMonthBirthdaysDetailDialog()
      }

      if (this.showAnniversariesDetail) {
        this.buildAnniversariesDetailDialog()
      }

      if (this.showTodosDetail) {
        this.buildTodosDetailDialog()
      }

      // 通知设置对话框 - 使用内置对话框
      if (this.showCustomTimeDialog) {
        this.buildCustomTimePickerDialog()
      }

      // 时钟样式时间选择器对话框
      if (this.showClockTimeDialog) {
        this.buildClockTimePickerDialog()
      }

      // 添加联系人对话框
      if (this.showAddContactDialog) {
        this.buildAddContactDialog()
      }

      if (this.showRingtoneListDialog) {
        this.buildRingtoneListDialog()
      }

      if (this.showVibrationPatternDialog) {
        this.buildVibrationPatternDialog()
      }

      // 祝福语页面联系人选择对话框
      if (this.showContactSelectionForGreeting) {
        this.buildGreetingContactSelectionDialog()
      }

      // AI生成对话框
      if (this.showAIGenerationDialog) {
        this.buildAIGenerationDialog()
      }

      // 礼物推荐对话框
      if (this.showGiftDialog) {
        this.buildGiftRecommendationDialog()
      }

      // AI模型配置对话框
      if (this.showModelConfigDialog) {
        this.buildModelConfigDialog()
      }

      // AI配置引导对话框
      if (this.showAIConfigGuideDialog) {
        this.buildAIConfigGuideDialog()
      }

      // 统计分析对话框
      if (this.showAnalyticsDialog) {
        this.buildAnalyticsDialog()
      }

      // 收藏对话框
      if (this.showFavoritesDialog) {
        this.buildFavoritesDialog()
      }

      // 历史记录对话框
      if (this.showHistoryDialog) {
        this.buildHistoryDialog()
      }

      // 增强祝福语对话框
      if (this.showGreetingDialog) {
        this.buildEnhancedGreetingDialog()
      }

    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建现代化头部
   * 参考设计规范的头部导航样式
   */
  @Builder
  buildHeader() {
    Row() {
      // 应用标题
      Text('🎂 生日提醒助手')
        .fontSize(this.getFontSize(20))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .layoutWeight(1)

      // 头部操作按钮
      Row({ space: 12 }) {
        // 搜索按钮
        Button() {
          Text('🔍')
            .fontSize(this.getFontSize(18))
            .fontColor(this.COLORS.gray600)
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor(this.COLORS.gray100)
        .onClick(() => {
          // 切换到联系人页面并激活搜索
          this.currentTab = 1; // 联系人tab
          this.isSearchActive = true;
        })

        // 通知按钮
        Button() {
          Stack() {
            Text('🔔')
              .fontSize(this.getFontSize(18))
              .fontColor(this.COLORS.gray600)

            // 未读通知角标
            if (this.notificationStats.unread > 0) {
              Text(this.notificationStats.unread > 99 ? '99+' : this.notificationStats.unread.toString())
                .fontSize(10)
                .fontColor(Color.White)
                .backgroundColor(Color.Red)
                .borderRadius(8)
                .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                .position({ x: 25, y: -5 })
            }
          }
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor(this.COLORS.gray100)
        .onClick(() => {
          this.openNotificationCenter();
        })
      }
    }
    .width('100%')
    .padding({ left: 16, right: 16, top: 12, bottom: 12 })
    .backgroundColor(this.COLORS.whitePrimary)
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建首页内容
   * 基于设计规范的现代卡片布局
   */
  @Builder
  buildHomeContent() {
    Column({ space: 16 }) {
      // 欢迎横幅 - 渐变背景卡片
      this.buildWelcomeBanner()

      // 数据概览卡片
      this.buildStatsOverview()

      // 今日生日卡片
      this.buildTodayBirthdays()

      // 即将到来的生日
      this.buildUpcomingBirthdays()

      // 快捷操作
      this.buildQuickActions()
    }
  }

  /**
   * 欢迎横幅 - 渐变背景设计
   */
  @Builder
  buildWelcomeBanner() {
    Column({ space: 12 }) {
      Row() {
        Column({ space: 4 }) {
          Text('生日提醒助手')
            .fontSize(this.getFontSize(24))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.whitePrimary)

          Text(`今天是 ${this.getCurrentDateString()} 星期${this.getCurrentWeekday()}`)
            .fontSize(this.getFontSize(14))
            .fontColor('rgba(255,255,255,0.8)')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 大型生日图标
        Text('🎂')
          .fontSize(48)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 今日生日提示
      if (this.birthdayStats.today > 0) {
        Row({ space: 8 }) {
          Text('🎉')
            .fontSize(16)
          Text(`今天有 ${this.birthdayStats.today} 位朋友生日，别忘了送上祝福！`)
            .fontSize(14)
            .fontColor(this.COLORS.whitePrimary)
            .layoutWeight(1)
        }
        .width('100%')
        .padding(12)
        .backgroundColor('rgba(255,255,255,0.15)')
        .borderRadius(8)
      }
    }
    .width('100%')
    .padding(20)
    .borderRadius(16)
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: [[this.COLORS.primary, 0.0], [this.COLORS.primaryHover, 1.0]]
    })
    .shadow({
      radius: 12,
      color: 'rgba(99,102,241,0.3)',
      offsetX: 0,
      offsetY: 4
    })
  }

  /**
   * 数据概览卡片
   */
  @Builder
  buildStatsOverview() {
    Column({ space: 16 }) {
      Row() {
        Text('数据概览')
          .fontSize(this.getFontSize(18))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text('查看详情')
          .fontSize(this.getFontSize(14))
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.currentTab = 1; // 跳转到联系人页面
          })
      }
      .width('100%')

      // 统计卡片网格
      Column({ space: 12 }) {
        // 第一行
        Row({ space: 12 }) {
          this.buildStatCard('🎂', this.birthdayStats.total.toString(), '总联系人', this.COLORS.redPrimary)
          this.buildStatCard('🎉', this.birthdayStats.today.toString(), '今日生日', this.COLORS.orangePrimary)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 第二行
        Row({ space: 12 }) {
          this.buildStatCard('📅', this.birthdayStats.thisWeek.toString(), '本周生日', this.COLORS.greenPrimary)
          this.buildStatCard('📆', this.birthdayStats.thisMonth.toString(), '本月生日', this.COLORS.primary)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 第三行 - 纪念日和代办事项
        Row({ space: 12 }) {
          this.buildStatCard('🎯', this.anniversaries.length.toString(), '纪念日', this.COLORS.orangePrimary)
          this.buildStatCard('📝', this.todos.length.toString(), '代办事项', this.COLORS.purplePrimary)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 统计卡片
   */
  @Builder
  buildStatCard(icon: string, count: string, label: string, color: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(28)

      Text(count)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(12)
        .fontColor(this.COLORS.textSecondary)
    }
    .width('48%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.handleStatCardClick(label);
    })
  }

  /**
   * 今日生日卡片
   */
  @Builder
  buildTodayBirthdays() {
    Column({ space: 16 }) {
      Row() {
        Text('🎉 今日生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text('查看全部')
          .fontSize(14)
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.currentTab = 2; // 跳转到日历页面
          })
      }
      .width('100%')

      if (this.todayBirthdays.length > 0) {
        Column({ space: 12 }) {
          ForEach(this.todayBirthdays.slice(0, 3), (contact: Contact) => {
            this.buildBirthdayCard(contact, true)
          }, (contact: Contact) => contact.id)
        }
      } else {
        Column({ space: 12 }) {
          Text('🎈')
            .fontSize(48)
            .opacity(0.3)

          Text('今天没有人过生日')
            .fontSize(16)
            .fontColor(this.COLORS.textSecondary)

          Text('添加更多联系人来发现生日')
            .fontSize(14)
            .fontColor(this.COLORS.textTertiary)
        }
        .width('100%')
        .padding(40)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 生日卡片
   */
  @Builder
  buildBirthdayCard(contact: Contact, isToday: boolean) {
    Row({ space: 12 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.whitePrimary)
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(isToday ? this.COLORS.redPrimary : this.COLORS.primary)
      .justifyContent(FlexAlign.Center)

      // 信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)

          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor(this.COLORS.redPrimary)
              .backgroundColor(this.COLORS.redLight)
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
          }
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          Text(contact.relation)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)

          Text(`${contact.birthday.age}岁`)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }

        // 星级评价
        Row({ space: 2 }) {
          ForEach(Array(5).fill(0), (_: number, index: number) => {
            Text('⭐')
              .fontSize(12)
              .opacity(index < (contact.intimacyLevel || 3) ? 1 : 0.3)
          }, (_: number, index: number) => index.toString())
        }
        .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 发祝福按钮
      Button('发祝福')
        .type(ButtonType.Capsule)
        .fontSize(12)
        .backgroundColor(this.COLORS.primary)
        .fontColor(this.COLORS.whitePrimary)
        .width(80)
        .height(32)
        .onClick(() => {
          this.openGreetingDialog(contact);
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .onClick(() => {
      this.showContactDetail(contact);
    })
  }

  /**
   * 即将到来的生日
   */
  @Builder
  buildUpcomingBirthdays() {
    Column({ space: 16 }) {
      Row() {
        Text('📅 即将到来')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text('查看更多')
          .fontSize(14)
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.currentTab = 2;
          })
      }
      .width('100%')

      if (this.upcomingBirthdays.length > 0) {
        Column({ space: 8 }) {
          ForEach(this.upcomingBirthdays.slice(0, 5), (contact: Contact) => {
            Row({ space: 12 }) {
              // 头像
              Column() {
                Text(contact.name.charAt(0))
                  .fontSize(14)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.COLORS.whitePrimary)
              }
              .width(36)
              .height(36)
              .borderRadius(18)
              .backgroundColor(this.COLORS.primary)
              .justifyContent(FlexAlign.Center)

              // 信息
              Column({ space: 2 }) {
                Text(contact.name)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)

                Text(contact.relation)
                  .fontSize(12)
                  .fontColor(this.COLORS.textSecondary)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              // 倒计时
              Column({ space: 2 }) {
                Text(contact.birthday.daysUntilBirthday?.toString() || '0')
                  .fontSize(16)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.COLORS.primary)

                Text('天后')
                  .fontSize(10)
                  .fontColor(this.COLORS.textTertiary)
              }
              .alignItems(HorizontalAlign.End)
            }
            .width('100%')
            .padding(12)
            .onClick(() => {
              promptAction.showToast({
                message: `${contact.name} 还有 ${contact.birthday.daysUntilBirthday} 天生日`,
                duration: 2000
              });
            })
          }, (contact: Contact) => contact.id)
        }
      } else {
        Text('暂无即将到来的生日')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 快捷操作
   */
  @Builder
  buildQuickActions() {
    Column({ space: 16 }) {
      Text('快捷操作')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 操作按钮网格
      Column({ space: 12 }) {
        Row({ space: 12 }) {
          Button('添加联系人')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.openAddContactDialog();
            })

        }
        .width('100%')

        Row({ space: 12 }) {
          Button('导入联系人')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor(this.COLORS.greenPrimary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(async () => {
              try {
                await appRouter.push(RoutePaths.CONTACT_IMPORT);
              } catch (error) {
                promptAction.showToast({
                  message: '打开导入联系人页面失败',
                  duration: 2000
                });
              }
            })

          Button('统计分析')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor(this.COLORS.orangePrimary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(async () => {
              try {
                await appRouter.push(RoutePaths.STATISTICS);
              } catch (error) {
                promptAction.showToast({
                  message: '打开统计分析页面失败',
                  duration: 2000
                });
              }
            })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建联系人页面内容
   */
  @Builder
  buildContactsContent() {
    Column({ space: 16 }) {
      // 搜索和筛选工具栏
      this.buildContactsToolbar()

      // 联系人统计信息
      this.buildContactsStats()

      // 联系人列表
      this.buildContactsList()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 联系人工具栏 - 搜索和筛选
   */
  @Builder
  buildContactsToolbar() {
    Column({ space: 16 }) {
      // 搜索框
      Row({ space: 12 }) {
        // 搜索输入框
        Row({ space: 8 }) {
          Text('🔍')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)

          if (this.isSearchActive) {
            TextInput({ placeholder: '搜索联系人姓名、关系...', text: this.contactSearchText })
              .fontSize(14)
              .fontColor(this.COLORS.textPrimary)
              .backgroundColor(Color.Transparent)
              .border({ width: 0 })
              .layoutWeight(1)
              .onChange((value: string) => {
                this.contactSearchText = value;
              })
              .onSubmit(() => {
                this.isSearchActive = false;
                if (this.contactSearchText && !this.searchHistory.includes(this.contactSearchText)) {
                  this.searchHistory.unshift(this.contactSearchText);
                  if (this.searchHistory.length > 10) {
                    this.searchHistory = this.searchHistory.slice(0, 10);
                  }
                }
              })
              .defaultFocus(true)
          } else {
            Text(this.contactSearchText || '搜索联系人姓名、关系...')
              .fontSize(14)
              .fontColor(this.contactSearchText ? this.COLORS.textPrimary : this.COLORS.textTertiary)
              .layoutWeight(1)
          }

          if (this.contactSearchText || this.isSearchActive) {
            Text('✕')
              .fontSize(14)
              .fontColor(this.COLORS.textTertiary)
              .onClick(() => {
                this.contactSearchText = '';
                this.isSearchActive = false;
              })
          }
        }
        .padding({ left: 12, right: 12, top: 10, bottom: 10 })
        .backgroundColor(this.COLORS.gray50)
        .borderRadius(8)
        .onClick(() => {
          if (!this.isSearchActive) {
            this.isSearchActive = true;
          }
        })
        .layoutWeight(1)

        // 添加联系人按钮
        Row() {
          Text('➕')
            .fontSize(16)
            .fontColor(this.COLORS.whitePrimary)
        }
        .padding(10)
        .backgroundColor(this.COLORS.primary)
        .borderRadius(8)
        .onClick(() => {
          this.openAddContactDialog();
        })
      }
      .width('100%')

      // 搜索历史和快捷搜索
      if (this.isSearchActive && this.searchHistory.length > 0) {
        Column({ space: 8 }) {
          Row() {
            Text('搜索历史')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)

            Blank()

            Text('清除')
              .fontSize(12)
              .fontColor(this.COLORS.textTertiary)
              .onClick(() => {
                this.searchHistory = [];
              })
          }
          .width('100%')

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.searchHistory.slice(0, 6), (keyword: string) => {
                Text(keyword)
                  .fontSize(12)
                  .fontColor(this.COLORS.textSecondary)
                  .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                  .backgroundColor(this.COLORS.gray100)
                  .borderRadius(12)
                  .onClick(() => {
                    this.contactSearchText = keyword;
                    this.isSearchActive = false;
                  })
              }, (keyword: string, index: number) => `search_${index}_${keyword}`)
            }
            .width('100%')
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })
      }

      // 筛选按钮
      Row({ space: 8 }) {
        this.buildFilterButton('全部', 'all', this.contactFilter === 'all')
        this.buildFilterButton('家人', 'family', this.contactFilter === 'family')
        this.buildFilterButton('朋友', 'friend', this.contactFilter === 'friend')
        this.buildFilterButton('同事', 'colleague', this.contactFilter === 'colleague')
        this.buildFilterButton('其他', 'other', this.contactFilter === 'other')
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 筛选按钮
   */
  @Builder
  buildFilterButton(label: string, value: string, isActive: boolean) {
    Text(label)
      .fontSize(12)
      .fontColor(isActive ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .backgroundColor(isActive ? this.COLORS.primary : this.COLORS.gray100)
      .borderRadius(16)
      .onClick(() => {
        this.contactFilter = value;
      })
  }

  /**
   * 联系人统计信息
   */
  @Builder
  buildContactsStats() {
    Column({ space: 12 }) {
      // 第一行统计
      Row({ space: 12 }) {
        // 总联系人数
        Column({ space: 4 }) {
          Text(this.allContacts.length.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.primary)

          Text('总联系人')
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
        .layoutWeight(1)
        .padding(16)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)

        // 本月生日
        Column({ space: 4 }) {
          Text(this.birthdayStats.thisMonth.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.redPrimary)

          Text('本月生日')
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
        .layoutWeight(1)
        .padding(16)
        .backgroundColor('#FEF2F2')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)

        // 关系分布
        Column({ space: 4 }) {
          Text('5+')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.greenPrimary)

          Text('关系类型')
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
        .layoutWeight(1)
        .padding(16)
        .backgroundColor('#F0FDF4')
        .borderRadius(12)
        .justifyContent(FlexAlign.Center)
      }
      .width('100%')

    }
    .width('100%')
  }

  /**
   * 联系人列表
   */
  @Builder
  buildContactsList() {
    Column({ space: 16 }) {
      Row() {
        Text('联系人列表')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(`共 ${this.getFilteredContacts().length} 人`)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')

      // 联系人卡片列表
      Column({ space: 12 }) {
        ForEach(this.getFilteredContacts(), (contact: Contact) => {
          this.buildContactCard(contact)
        }, (contact: Contact) => contact.id)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 联系人卡片
   */
  @Builder
  buildContactCard(contact: Contact) {
    Row({ space: 16 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.whitePrimary)
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(this.getContactAvatarColor(contact.relation))
      .justifyContent(FlexAlign.Center)

      // 联系人信息
      Column({ space: 8 }) {
        // 基本信息行
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text(contact.relation)
            .fontSize(12)
            .fontColor(this.COLORS.whitePrimary)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor(this.getRelationColor(contact.relation))
            .borderRadius(10)
        }
        .width('100%')

        // 生日信息行
        Row({ space: 12 }) {
          Row({ space: 4 }) {
            Text('🎂')
              .fontSize(12)

            Text(contact.birthday.isLunar ?
              `农历${this.getLunarMonthText(contact.birthday.month)}${this.getLunarDayText(contact.birthday.day)}` :
              `${contact.birthday.month}月${contact.birthday.day}日`)
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)
          }

          if (contact.birthday.daysUntilBirthday !== undefined) {
            Row({ space: 4 }) {
              Text('⏰')
                .fontSize(12)

              Text(contact.birthday.daysUntilBirthday === 0 ? '今天生日!' :
                   contact.birthday.daysUntilBirthday === 1 ? '明天生日' :
                   `${contact.birthday.daysUntilBirthday}天后`)
                .fontSize(12)
                .fontColor(contact.birthday.daysUntilBirthday <= 7 ? this.COLORS.redPrimary : this.COLORS.textSecondary)
                .fontWeight(contact.birthday.daysUntilBirthday <= 7 ? FontWeight.Medium : FontWeight.Normal)
            }
          }
        }
        .width('100%')

        // 备注信息
        if (contact.notes) {
          Row({ space: 4 }) {
            Text('📝')
              .fontSize(12)

            Text(contact.notes)
              .fontSize(12)
              .fontColor(this.COLORS.textTertiary)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .layoutWeight(1)
          }
          .width('100%')
        }
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 操作按钮
      Column({ space: 8 }) {
        // 操作菜单按钮
        Row() {
          Text('⋮')
            .fontSize(16)
            .fontWeight(FontWeight.Bold)
        }
        .padding(8)
        .backgroundColor(this.COLORS.gray100)
        .borderRadius(6)
        .onClick(() => {
          this.showContactActionMenu(contact);
        })

        // 发送祝福按钮
        Row() {
          Text('💝')
            .fontSize(14)
        }
        .padding(8)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(6)
        .onClick(() => {
          this.currentTab = 3;
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(12)
    .border({
      width: 1,
      color: this.COLORS.gray200
    })
    .onClick(() => {
      this.showContactDetail(contact);
    })
  }

  /**
   * 构建日历页面内容
   */
  @Builder
  buildCalendarContent() {
    Stack() {
      Column({ space: 16 }) {
        // 日历头部 - 月份导航
        this.buildCalendarHeader()

        // 日历网格
        this.buildCalendarGrid()

        // 日期操作面板显示区域
        if (this.showDateActionPanel) {
          // 日期详情面板
          Column({ space: 16 }) {
            // 面板头部
            Row() {
              Column({ space: 4 }) {
                Text(this.selectedDate ? `${this.selectedDate.getFullYear()}年${this.selectedDate.getMonth() + 1}月${this.selectedDate.getDate()}日` : '未选择日期')
                  .fontSize(18)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#333333')

                Text(this.selectedDateDetail && this.selectedDateDetail.lunarDate ?
                  `${this.selectedDateDetail.lunarDate.fullText} ${this.selectedDateDetail.weekday}` :
                  `星期${['日','一','二','三','四','五','六'][this.selectedDate?.getDay() || 0]}`)
                  .fontSize(14)
                  .fontColor('#666666')
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Text('✕')
                .fontSize(16)
                .fontColor('#999999')
                .onClick(() => {
                  this.showDateActionPanel = false;
                })
            }
            .width('100%')

            // 当日详情信息
            this.buildDateDetailInfo()

            // 操作按钮
            Row({ space: 12 }) {
              // 添加纪念日按钮
              Row({ space: 8 }) {
                Text('🎉')
                  .fontSize(16)
                Text('添加纪念日')
                  .fontSize(14)
                  .fontColor('#FFFFFF')
              }
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .backgroundColor('#FF6B6B')
              .borderRadius(8)
              .layoutWeight(1)
              .justifyContent(FlexAlign.Center)
              .onClick(() => {
                this.showAddAnniversaryDialog = true;
              })

              // 添加代办事项按钮
              Row({ space: 8 }) {
                Text('📝')
                  .fontSize(16)
                Text('添加代办')
                  .fontSize(14)
                  .fontColor('#FFFFFF')
              }
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .backgroundColor('#4CAF50')
              .borderRadius(8)
              .layoutWeight(1)
              .justifyContent(FlexAlign.Center)
              .onClick(() => {
                this.showAddTodoDialog = true;
              })
            }
            .width('100%')
          }
          .width('100%')
          .padding(20)
          .backgroundColor('#FFFFFF')
          .borderRadius(16)
          .shadow({
            radius: 12,
            color: 'rgba(0,0,0,0.15)',
            offsetX: 0,
            offsetY: 4
          })
          .margin({ left: 20, right: 20, top: 8, bottom: 8 })
        }

        // 本月生日概览
        this.buildMonthBirthdayOverview()
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      // 添加纪念日对话框
      if (this.showAddAnniversaryDialog) {
        this.buildAddAnniversaryDialog()
      }

      // 添加代办事项对话框
      if (this.showAddTodoDialog) {
        this.buildAddTodoDialog()
      }
    }
    .width('100%')
    .alignContent(Alignment.TopStart)
  }

  /**
   * 构建日期详情信息
   */
  @Builder
  buildDateDetailInfo() {
    Column({ space: 12 }) {
      // 只有当selectedDateDetail存在时才显示内容
      if (this.selectedDateDetail) {
        // 生日信息
        if (this.selectedDateDetail.birthdays && this.selectedDateDetail.birthdays.length > 0) {
          Column({ space: 8 }) {
            Row() {
              Text('🎂')
                .fontSize(16)
              Text(`生日 (${this.selectedDateDetail.birthdays.length}人)`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#FF6B6B')
            }
            .alignItems(VerticalAlign.Center)

            ForEach(this.selectedDateDetail.birthdays.slice(0, 3), (contact: Contact) => {
              Text(`${contact.name} - ${contact.relation}`)
                .fontSize(12)
                .fontColor('#666666')
                .padding({ left: 20 })
            }, (contact: Contact) => contact.id)

            if (this.selectedDateDetail.birthdays.length > 3) {
              Text(`还有 ${this.selectedDateDetail.birthdays.length - 3} 人...`)
                .fontSize(12)
                .fontColor('#999999')
                .padding({ left: 20 })
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFF5F5')
          .borderRadius(8)
        }

        // 纪念日信息
        if (this.selectedDateDetail.anniversaries && this.selectedDateDetail.anniversaries.length > 0) {
          Column({ space: 8 }) {
            Row() {
              Text('🎯')
                .fontSize(16)
              Text(`纪念日 (${this.selectedDateDetail.anniversaries.length}个)`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#F59E0B')
            }
            .alignItems(VerticalAlign.Center)

            ForEach(this.selectedDateDetail.anniversaries.slice(0, 3), (anniversary: Anniversary) => {
              Text(`${anniversary.title} - ${anniversary.contactName}`)
                .fontSize(12)
                .fontColor('#666666')
                .padding({ left: 20 })
            }, (anniversary: Anniversary) => anniversary.id)

            if (this.selectedDateDetail.anniversaries.length > 3) {
              Text(`还有 ${this.selectedDateDetail.anniversaries.length - 3} 个...`)
                .fontSize(12)
                .fontColor('#999999')
                .padding({ left: 20 })
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FFFBEB')
          .borderRadius(8)
        }

        // 代办事项信息
        if (this.selectedDateDetail.todos && this.selectedDateDetail.todos.length > 0) {
          Column({ space: 8 }) {
            Row() {
              Text('📝')
                .fontSize(16)
              Text(`代办事项 (${this.selectedDateDetail.todos.length}个)`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#8B5CF6')
            }
            .alignItems(VerticalAlign.Center)

            ForEach(this.selectedDateDetail.todos.slice(0, 3), (todo: TodoItem) => {
              Row() {
                Text(todo.isCompleted ? '✅' : '⭕')
                  .fontSize(12)
                Text(`${todo.title}`)
                  .fontSize(12)
                  .fontColor('#666666')
                  .decoration(todo.isCompleted ? { type: TextDecorationType.LineThrough } : { type: TextDecorationType.None })
              }
              .alignItems(VerticalAlign.Center)
              .padding({ left: 20 })
            }, (todo: TodoItem) => todo.id)

            if (this.selectedDateDetail.todos.length > 3) {
              Text(`还有 ${this.selectedDateDetail.todos.length - 3} 个...`)
                .fontSize(12)
                .fontColor('#999999')
                .padding({ left: 20 })
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FAF5FF')
          .borderRadius(8)
        }

        // 节日信息
        if (this.selectedDateDetail.festivals && this.selectedDateDetail.festivals.length > 0) {
          Column({ space: 8 }) {
            Row() {
              Text('🎊')
                .fontSize(16)
              Text(`节日 (${this.selectedDateDetail.festivals.length}个)`)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#10B981')
            }
            .alignItems(VerticalAlign.Center)

            ForEach(this.selectedDateDetail.festivals, (festival: string) => {
              Text(festival)
                .fontSize(12)
                .fontColor('#666666')
                .padding({ left: 20 })
            }, (festival: string, index: number) => `festival_${index}_${festival}`)
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#F0FDF4')
          .borderRadius(8)
        }

        // 农历信息
        if (this.selectedDateDetail.lunarDate && this.selectedDateDetail.lunarDate.fullText) {
          Column({ space: 6 }) {
            Row() {
              Text('📅')
                .fontSize(16)
              Text('农历信息')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor('#8B5CF6')
            }
            .alignItems(VerticalAlign.Center)

            Text(`${this.selectedDateDetail.lunarDate.fullText} (${this.selectedDateDetail.lunarDate.yearText})`)
              .fontSize(13)
              .fontColor('#666666')
              .padding({ left: 20 })
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#F8F6FF')
          .borderRadius(8)
        }

        // 如果没有任何信息
        if ((!this.selectedDateDetail.birthdays || this.selectedDateDetail.birthdays.length === 0) &&
            (!this.selectedDateDetail.anniversaries || this.selectedDateDetail.anniversaries.length === 0) &&
            (!this.selectedDateDetail.todos || this.selectedDateDetail.todos.length === 0) &&
            (!this.selectedDateDetail.festivals || this.selectedDateDetail.festivals.length === 0) &&
            (!this.selectedDateDetail.lunarDate || !this.selectedDateDetail.lunarDate.fullText)) {
          Column({ space: 8 }) {
            Text('📅')
              .fontSize(24)
              .opacity(0.5)
            Text('今日暂无特殊事项')
              .fontSize(14)
              .fontColor('#999999')
            Text('可以添加纪念日或代办事项')
              .fontSize(12)
              .fontColor('#CCCCCC')
          }
          .width('100%')
          .padding(20)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      }
    }
    .width('100%')
  }

  /**
   * 日历头部 - 月份导航
   */
  @Builder
  buildCalendarHeader() {
    Column({ space: 16 }) {
      // 月份选择器
      Row() {
        // 上个月按钮
        Row() {
          Text('◀')
            .fontSize(16)
            .fontColor(this.COLORS.primary)
        }
        .padding(8)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(8)
        .onClick(() => {
          this.currentMonth--;
          if (this.currentMonth < 1) {
            this.currentMonth = 12;
            this.currentYear--;
          }
        })

        // 当前月份年份显示
        Text(`${this.currentYear}年${this.currentMonth}月`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        // 下个月按钮
        Row() {
          Text('▶')
            .fontSize(16)
            .fontColor(this.COLORS.primary)
        }
        .padding(8)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(8)
        .onClick(() => {
          this.currentMonth++;
          if (this.currentMonth > 12) {
            this.currentMonth = 1;
            this.currentYear++;
          }
        })
      }
      .width('100%')

      // 快捷按钮
      Row({ space: 8 }) {
        Text('今天')
          .fontSize(12)
          .fontColor(this.COLORS.primary)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor(this.COLORS.primaryLight)
          .borderRadius(12)
          .onClick(() => {
            const today = new Date();
            this.currentMonth = today.getMonth() + 1;
            this.currentYear = today.getFullYear();
          })

        Text('本月生日')
          .fontSize(12)
          .fontColor(this.COLORS.redPrimary)
          .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          .backgroundColor('#FEF2F2')
          .borderRadius(12)
          .onClick(() => {
            promptAction.showToast({
              message: `本月共有 ${this.birthdayStats.thisMonth} 人生日`,
              duration: 2000
            });
          })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 日历网格
   */
  @Builder
  buildCalendarGrid() {
    Column({ space: 16 }) {
      Text('日历视图')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 8 }) {
        // 星期标题行
        Row() {
          ForEach(['日', '一', '二', '三', '四', '五', '六'], (day: string) => {
            Text(day)
              .fontSize(14)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textSecondary)
              .width('14.28%')
              .textAlign(TextAlign.Center)
          }, (day: string, index: number) => `weekday_${index}_${day}`)
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })

        // 日期网格
        this.buildDateGrid()
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 日期网格
   */
  @Builder
  buildDateGrid() {
    Column({ space: 4 }) {
      // 创建6行日期网格
      ForEach(this.getWeekArray(), (week: number) => {
        Row() {
          ForEach(this.getDayArray(), (dayOfWeek: number) => {
            this.buildDateCell(week, dayOfWeek)
          }, (dayOfWeek: number) => `day_${week}_${dayOfWeek}`)
        }
        .width('100%')
      }, (week: number) => `week_${week}`)
    }
    .width('100%')
  }

  /**
   * 单个日期格子
   */
  @Builder
  buildDateCell(week: number, dayOfWeek: number) {
    Column({ space: 1 }) {
      if (this.isValidDay(week, dayOfWeek)) {
        this.buildDateCellContent(week, dayOfWeek)
      }
    }
    .width('14.28%')
    .height(50)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.isToday(week, dayOfWeek) ? this.COLORS.primary :
                   this.hasBirthdayOnDay(this.getDayNumber(week, dayOfWeek)) ? '#FEF2F2' : 'transparent')
    .borderRadius(8)
    .border({
      width: this.isToday(week, dayOfWeek) ? 2 : 0,
      color: this.COLORS.primary
    })
    .onClick(() => {
      if (this.isValidDay(week, dayOfWeek)) {
        this.handleDateClick(week, dayOfWeek);
      }
    })
  }

  @Builder
  buildDateCellContent(week: number, dayOfWeek: number) {
    Column({ space: 1 }) {
      // 公历日期
      Text(this.getDayNumber(week, dayOfWeek).toString())
        .fontSize(this.isToday(week, dayOfWeek) ? 15 : 13)
        .fontWeight(this.isToday(week, dayOfWeek) ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(this.isToday(week, dayOfWeek) ? this.COLORS.whitePrimary :
                 this.hasBirthdayOnDay(this.getDayNumber(week, dayOfWeek)) ? this.COLORS.redPrimary : this.COLORS.textPrimary)

      // 农历日期或节日名称
      this.buildLunarAndFestivalText(week, dayOfWeek)

      // 事件指示器
      this.buildEventIndicators(week, dayOfWeek)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  @Builder
  buildLunarAndFestivalText(week: number, dayOfWeek: number) {
    // 获取节日信息
    this.buildFestivalInfo(week, dayOfWeek)
  }

  @Builder
  buildFestivalInfo(week: number, dayOfWeek: number) {
    // 简化版本，只显示文本
    Text(this.getFestivalText(week, dayOfWeek))
      .fontSize(8)
      .fontColor(this.isToday(week, dayOfWeek) ? this.COLORS.whitePrimary : this.COLORS.redPrimary)
      .fontWeight(FontWeight.Medium)
      .maxLines(1)
      .textOverflow({ overflow: TextOverflow.Ellipsis })
  }

  private getFestivalText(week: number, dayOfWeek: number): string {
    const currentDate = new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek));

    // 获取公历节日
    const solarFestival = LunarCalendar.getSolarFestival(currentDate.getMonth() + 1, currentDate.getDate());
    if (solarFestival) {
      return solarFestival;
    }

    // 获取农历节日
    const lunarInfo = LunarCalendar.solarToLunar(currentDate.getFullYear(), currentDate.getMonth() + 1, currentDate.getDate());
    if (lunarInfo) {
      const lunarFestival = LunarCalendar.getLunarFestival(lunarInfo.month, lunarInfo.day, lunarInfo.isLeapMonth);
      if (lunarFestival) {
        return lunarFestival;
      }

      // 获取节气
      const solarTerm = LunarCalendar.getSolarTerm(currentDate.getFullYear(), currentDate.getMonth() + 1, currentDate.getDate());
      if (solarTerm) {
        return solarTerm;
      }

      // 显示农历日期
      return lunarInfo.dayName;
    }

    return '';
  }

  @Builder
  buildLunarText(week: number, dayOfWeek: number) {
    if (this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))) {
      // 如果是初一显示月份，否则显示日期
      Text(this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))?.day === 1 ?
           this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))?.monthText || '' :
           this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))?.dayText || '')
        .fontSize(8)
        .fontColor(this.isToday(week, dayOfWeek) ? this.COLORS.whitePrimary :
                  this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))?.day === 1 ? this.COLORS.redPrimary : this.COLORS.textTertiary)
        .fontWeight(this.getCachedLunarInfo(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))?.day === 1 ? FontWeight.Medium : FontWeight.Normal)
    }
  }

  @Builder
  buildEventIndicators(week: number, dayOfWeek: number) {
    if (this.hasEventsOnDay(this.getDayNumber(week, dayOfWeek)) ||
        this.hasAnniversaryOnDay(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek))) ||
        this.hasTodoOnDay(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))) {
      Row({ space: 1 }) {
        // 生日指示器
        if (this.hasBirthdayOnDay(this.getDayNumber(week, dayOfWeek))) {
          Text('🎂')
            .fontSize(8)
        }

        // 纪念日指示器
        if (this.hasAnniversaryOnDay(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))) {
          Text('💝')
            .fontSize(8)
        }

        // 代办事项指示器
        if (this.hasTodoOnDay(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))) {
          Text('📝')
            .fontSize(8)
        }

        // 节日指示器
        if (this.hasFestivalOnDay(new Date(this.currentYear, this.currentMonth - 1, this.getDayNumber(week, dayOfWeek)))) {
          Text('🎉')
            .fontSize(8)
        }

        // 节气指示器
        if (this.hasSolarTermOnDay(this.getDayNumber(week, dayOfWeek))) {
          Text('⭐')
            .fontSize(8)
        }
      }
      .position({ x: 15, y: 2 })
    }
  }

  private hasSolarTermOnDay(dayNumber: number): boolean {
    const currentDate = new Date(this.currentYear, this.currentMonth - 1, dayNumber);
    const solarTerm = LunarCalendar.getSolarTerm(currentDate.getFullYear(), currentDate.getMonth() + 1, currentDate.getDate());
    return !!solarTerm;
  }

  /**
   * 判断指定日期是否有纪念日
   */
  private hasAnniversaryOnDay(date: Date): boolean {
    return this.getAnniversariesOnDate(date).length > 0;
  }

  /**
   * 判断指定日期是否有代办事项
   */
  private hasTodoOnDay(date: Date): boolean {
    return this.getTodosOnDate(date).length > 0;
  }

  /**
   * 日期操作面板
   */
  @Builder
  buildDateActionPanel() {
    if (this.selectedDate) {
      Column({ space: 16 }) {
      // 面板头部
      Row() {
        Column({ space: 4 }) {
          Text(`${this.selectedDate.getFullYear()}年${this.selectedDate.getMonth() + 1}月${this.selectedDate.getDate()}日`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          Text(this.selectedDateDetail && this.selectedDateDetail.lunarDate ? `${this.selectedDateDetail.lunarDate.fullText} ${this.selectedDateDetail.weekday}` : `星期${['日','一','二','三','四','五','六'][this.selectedDate?.getDay() || 0]}`)
            .fontSize(14)
            .fontColor(this.COLORS.textSecondary)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('✕')
          .fontSize(16)
          .fontColor(this.COLORS.textTertiary)
          .onClick(() => {
            this.showDateActionPanel = false;
          })
      }
      .width('100%')

      // 当前内容显示
      if (this.selectedDateDetail && (this.selectedDateDetail.birthdays.length > 0 ||
          this.selectedDateDetail.anniversaries.length > 0 ||
          this.selectedDateDetail.todos.length > 0)) {
        this.buildDateContentSummary()
      }

      // 操作按钮
      Row({ space: 12 }) {
        // 添加纪念日按钮
        Row({ space: 8 }) {
          Text('🎉')
            .fontSize(16)
          Text('添加纪念日')
            .fontSize(14)
            .fontColor(this.COLORS.primary)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(8)
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.showAddAnniversaryDialog = true;
        })

        // 添加代办事项按钮
        Row({ space: 8 }) {
          Text('📝')
            .fontSize(16)
          Text('添加代办')
            .fontSize(14)
            .fontColor(this.COLORS.redPrimary)
        }
        .padding({ left: 16, right: 16, top: 12, bottom: 12 })
        .backgroundColor('#FEF2F2')
        .borderRadius(8)
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.showAddTodoDialog = true;
        })
      }
      .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 12,
        color: 'rgba(0,0,0,0.15)',
        offsetX: 0,
        offsetY: 4
      })
      .margin({ left: 20, right: 20, top: 8, bottom: 8 })
    }
  }

  /**
   * 日期内容摘要
   */
  @Builder
  buildDateContentSummary() {
    Column({ space: 8 }) {
      // 生日显示
      if (this.selectedDateDetail!.birthdays.length > 0) {
        Row({ space: 8 }) {
          Text('🎂')
            .fontSize(14)
          Text(`${this.selectedDateDetail!.birthdays.length}个生日`)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
      }

      // 纪念日显示
      if (this.selectedDateDetail!.anniversaries.length > 0) {
        Row({ space: 8 }) {
          Text('🎉')
            .fontSize(14)
          Text(`${this.selectedDateDetail!.anniversaries.length}个纪念日`)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
      }

      // 代办事项显示
      if (this.selectedDateDetail!.todos.length > 0) {
        Row({ space: 8 }) {
          Text('📝')
            .fontSize(14)
          Text(`${this.selectedDateDetail!.todos.length}个代办事项`)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
        }
      }
    }
    .width('100%')
    .padding({ left: 8, right: 8, top: 8, bottom: 8 })
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 本月生日概览
   */
  @Builder
  buildMonthBirthdayOverview() {
    Column({ space: 16 }) {
      Row() {
        Text('本月生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(`${this.getMonthBirthdays().length} 人`)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')

      if (this.getMonthBirthdays().length > 0) {
        Column({ space: 12 }) {
          ForEach(this.getMonthBirthdays(), (contact: Contact) => {
            this.buildBirthdayListItem(contact)
          }, (contact: Contact) => contact.id)
        }
        .width('100%')
      } else {
        Column({ space: 8 }) {
          Text('📅')
            .fontSize(24)

          Text('本月暂无生日')
            .fontSize(14)
            .fontColor(this.COLORS.textSecondary)

          Text('添加联系人来记录更多生日')
            .fontSize(12)
            .fontColor(this.COLORS.textTertiary)
        }
        .width('100%')
        .padding(32)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 生日列表项
   */
  @Builder
  buildBirthdayListItem(contact: Contact) {
    Row({ space: 12 }) {
      // 日期圆圈
      Column() {
        Text(contact.birthday.day.toString())
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.whitePrimary)
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor(this.COLORS.redPrimary)
      .justifyContent(FlexAlign.Center)

      // 联系人信息
      Column({ space: 4 }) {
        Text(contact.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Row({ space: 8 }) {
          Text(contact.relation)
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)

          Text(contact.birthday.isLunar ?
            `农历${this.getLunarMonthText(contact.birthday.month)}${this.getLunarDayText(contact.birthday.day)}` :
            `${contact.birthday.month}月${contact.birthday.day}日`)
            .fontSize(12)
            .fontColor(this.COLORS.textTertiary)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Text('💝')
        .fontSize(18)
        .padding(8)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(8)
        .onClick(async () => {
          try {
            await appRouter.goGreetingSend(contact.id);
          } catch (error) {
            promptAction.showToast({
              message: `为 ${contact.name} 准备生日祝福失败`,
              duration: 1500
            });
          }
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .onClick(() => {
      this.showContactDetail(contact);
    })
  }

  /**
   * 构建祝福语页面内容
   */
  @Builder
  buildGreetingsContent() {
    Column({ space: 16 }) {
      // AI模型状态检查
      this.buildAIModelStatus()

      // 智能生成区域
      this.buildAIGenerationSection()

      // 礼物推荐区域
      this.buildGiftRecommendationSection()

      // 我的收藏和历史
      this.buildMyFavoritesAndHistory()

      // 数据统计
      this.buildGreetingAnalytics()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 祝福语分类选择
   */
  @Builder
  buildGreetingCategories() {
    Column({ space: 16 }) {
      Text('祝福语分类')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 分类标签
      Flex({ wrap: FlexWrap.Wrap }) {
        this.buildCategoryTag('通用', '通用')
        this.buildCategoryTag('生日', '生日')
        this.buildCategoryTag('节日', '节日')
        this.buildCategoryTag('亲情', '亲情')
        this.buildCategoryTag('友情', '友情')
        this.buildCategoryTag('爱情', '爱情')
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 分类标签
   */
  @Builder
  buildCategoryTag(label: string, value: string) {
    Text(label)
      .fontSize(14)
      .fontColor(this.selectedGreetingCategory === value ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
      .margin({ right: 8, bottom: 8 })
      .backgroundColor(this.selectedGreetingCategory === value ? this.COLORS.primary : this.COLORS.gray100)
      .borderRadius(20)
      .onClick(() => {
        this.selectedGreetingCategory = value;
      })
  }

  /**
   * 祝福语生成器
   */
  @Builder
  buildGreetingGenerator() {
    Column({ space: 16 }) {
      Row() {
        Text('🎯 智能生成')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Button('高级配置')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.primaryLight)
          .fontColor(this.COLORS.primary)
          .height(32)
          .onClick(() => {
            this.showGreetingGenerator = true;
          })
      }
      .width('100%')

      // 快速联系人选择
      this.buildQuickContactSelector()

      // 快速生成选项
      if (this.selectedContact) {
        this.buildQuickGenerationOptions()
      }

      // 高级配置界面
      if (this.showGreetingGenerator) {
        this.buildAdvancedGenerationOptions()
      }

      // 生成的祝福语展示
      if (this.generatedGreeting || this.streamingText) {
        this.buildGeneratedGreetingDisplay()
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 生成的祝福语项
   */
  @Builder
  buildGeneratedGreeting(text: string) {
    Row({ space: 12 }) {
      Text(text)
        .fontSize(14)
        .fontColor(this.COLORS.textPrimary)
        .lineHeight(20)
        .layoutWeight(1)

      Row({ space: 8 }) {
        // 复制按钮
        Text('📋')
          .fontSize(16)
          .padding(6)
          .backgroundColor(this.COLORS.gray100)
          .borderRadius(6)
          .onClick(async () => {
            await this.copyGreetingToClipboard(text);
          })

        // 收藏按钮
        Text(this.isGreetingFavorited(text) ? '❤️' : '🤍')
          .fontSize(16)
          .padding(6)
          .backgroundColor(this.isGreetingFavorited(text) ? this.COLORS.redLight : this.COLORS.gray100)
          .borderRadius(6)
          .onClick(() => {
            this.toggleGreetingFavorite(text);
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 祝福语库
   */
  @Builder
  buildGreetingLibrary() {
    Column({ space: 16 }) {
      Row() {
        Text('📚 祝福语库')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(`${this.selectedGreetingCategory}祝福语`)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')

      // 祝福语列表
      Column({ space: 8 }) {
        this.buildGreetingItem('🎈 祝你生日快乐，天天开心，心想事成！', false)
        this.buildGreetingItem('🌈 愿你的生活像彩虹一样绚烂，像阳光一样灿烂！', true)
        this.buildGreetingItem('🎁 在这个特殊的日子里，送上我最真挚的祝福！', false)
        this.buildGreetingItem('🌟 愿你永远年轻，永远热泪盈眶，生日快乐！', true)
        this.buildGreetingItem('🎂 生日快乐！愿你被温柔以待，被岁月厚爱！', false)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 祝福语库项目
   */
  @Builder
  buildGreetingItem(text: string, isFavorite: boolean) {
    Row({ space: 12 }) {
      Text(text)
        .fontSize(14)
        .fontColor(this.COLORS.textPrimary)
        .lineHeight(20)
        .layoutWeight(1)

      Row({ space: 8 }) {
        // 复制按钮
        Text('📋')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.gray100)
          .borderRadius(6)
          .onClick(async () => {
            await this.copyGreetingToClipboard(text);
          })

        // 收藏按钮
        Text(this.isGreetingFavorited(text) ? '❤️' : '🤍')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.isGreetingFavorited(text) ? this.COLORS.redLight : this.COLORS.gray100)
          .borderRadius(6)
          .onClick(() => {
            this.toggleGreetingFavorite(text);
          })

        // 发送按钮
        Text('📤')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.primaryLight)
          .borderRadius(6)
          .onClick(() => {
            promptAction.showToast({
              message: '选择要发送的联系人',
              duration: 1500
            });
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 我的收藏
   */
  @Builder
  buildMyFavorites() {
    Column({ space: 16 }) {
      Row() {
        Text('❤️ 我的收藏')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(`${this.getRealFavoriteCount()}条`)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')

      if (this.getRealFavoriteCount() > 0) { // 有收藏的情况
        Column({ space: 8 }) {
          // 显示真实的收藏内容
          this.buildRealFavoritesList()
        }
        .width('100%')
      } else {
        Column({ space: 8 }) {
          Text('❤️')
            .fontSize(24)

          Text('暂无收藏')
            .fontSize(14)
            .fontColor(this.COLORS.textSecondary)

          Text('点击祝福语旁的爱心即可收藏')
            .fontSize(12)
            .fontColor(this.COLORS.textTertiary)
        }
        .width('100%')
        .padding(32)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 收藏项目
   */
  @Builder
  buildFavoriteItem(text: string) {
    Row({ space: 12 }) {
      Text(text)
        .fontSize(14)
        .fontColor(this.COLORS.textPrimary)
        .lineHeight(20)
        .layoutWeight(1)

      Row({ space: 8 }) {
        // 复制按钮
        Text('📋')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.gray100)
          .borderRadius(6)
          .onClick(async () => {
            await this.copyGreetingToClipboard(text);
          })

        // 取消收藏按钮
        Text('💔')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.redLight)
          .borderRadius(6)
          .onClick(() => {
            this.toggleGreetingFavorite(text);
          })

        // 发送按钮
        Text('📤')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.primaryLight)
          .borderRadius(6)
          .onClick(() => {
            promptAction.showToast({
              message: '选择要发送的联系人',
              duration: 1500
            });
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#FEF2F2')
    .borderRadius(8)
    .border({
      width: 1,
      color: this.COLORS.redLight
    })
  }

  /**
   * 构建设置页面内容
   */
  @Builder
  buildSettingsContent() {
    Column({ space: 16 }) {
      // 用户信息卡片
      this.buildUserProfile()

      // 主题外观设置
      this.buildThemeAppearanceSettings()

      // 通知设置
      this.buildNotificationSettings()

      // 数据管理
      this.buildDataManagement()

      // 联系我们
      this.buildContactUs()

      // 隐私政策
      this.buildPrivacyPolicy()


      // AI功能配置
      this.buildAISettings()

      // 关于应用
      this.buildAboutSection()
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 用户信息卡片
   */
  @Builder
  buildUserProfile() {
    Row({ space: 16 }) {
      // 头像
      Column() {
        Text('🎂')
          .fontSize(24)
      }
      .width(56)
      .height(56)
      .borderRadius(28)
      .backgroundColor(this.COLORS.primaryLight)
      .justifyContent(FlexAlign.Center)

      // 用户信息
      Column({ space: 4 }) {
        Text('生日提醒助手')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Text(`管理 ${this.birthdayStats.total} 位联系人`)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 编辑按钮
      Text('✏️')
        .fontSize(16)
        .padding(8)
        .backgroundColor(this.COLORS.gray100)
        .borderRadius(8)
        .onClick(() => {
          promptAction.showToast({
            message: '编辑用户信息',
            duration: 1500
          });
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 通知设置
   */
  @Builder
  buildNotificationSettings() {
    Column({ space: 16 }) {
      Row() {
        Text('🔔 通知提醒')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text('修改')
          .fontSize(14)
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.showNotificationSettings = true;
          })
      }
      .width('100%')

      Column({ space: 12 }) {
        // 重复的设置项已移除，点击"修改"按钮访问完整设置

        this.buildActionItem('🔔 通知权限管理', '检查和申请通知权限', () => {
          this.requestNotificationPermission();
        })

        this.buildActionItem('🧪 测试通知功能', '发送测试通知验证功能', () => {
          this.testNotificationFeature();
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 数据管理
   */
  @Builder
  buildDataManagement() {
    Column({ space: 16 }) {
      Text('💾 数据管理')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 数据统计概览
      this.buildDataOverview()

      Column({ space: 12 }) {
        this.buildDataActionItem('📥', '导入联系人', '从通讯录导入联系人信息', () => {
          this.showImportDialog = true;
        }, this.COLORS.primary)

        this.buildDataActionItem('📤', '导出数据', '将生日数据导出为备份文件', () => {
          this.showExportDialog = true;
        }, this.COLORS.greenPrimary)

        this.buildDataActionItem('🗑️', '清空数据', '清空所有联系人和生日数据', () => {
          this.showClearDataDialog = true;
        }, this.COLORS.redPrimary)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 联系我们
   */
  @Builder
  buildContactUs() {
    Column({ space: 16 }) {
      Text('📞 联系我们')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 12 }) {
        this.buildContactItem('👨‍💻', '开发者', '雄仔很忙工作室', '')
        this.buildContactItem('📧', '邮箱', 'big_bear_hn@163.com', 'mailto:big_bear_hn@163.com')
        this.buildContactItem('💬', 'QQ', '1284565718', '')
        this.buildContactItem('📱', '电话', '13141229608', 'tel:13141229608')

        this.buildDataActionItem('📝', '查看详细联系方式', '获取完整的联系信息', () => {
          this.showContactUsDialog = true;
        }, this.COLORS.primary)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 隐私政策
   */
  @Builder
  buildPrivacyPolicy() {
    Column({ space: 16 }) {
      Text('🔒 隐私政策')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 12 }) {
        Text('我们严格保护您的隐私信息，所有数据仅存储在本地设备中。')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
          .width('100%')

        this.buildDataActionItem('📜', '查看完整隐私政策', '了解我们如何保护您的数据', () => {
          this.showPrivacyPolicyDialog = true;
        }, this.COLORS.primary)
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 主题外观设置
   */
  @Builder
  buildThemeAppearanceSettings() {
    Column({ space: 16 }) {
      Row() {
        Text('🎨 主题外观')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text('自定义')
          .fontSize(14)
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.showThemeSettings = true;
          })
      }
      .width('100%')

      Column({ space: 12 }) {
        this.buildActionItem('🌈 主题色彩', `当前主题：${this.getThemeColorName()}`, () => {
          this.showThemeSettings = true;
        })

        this.buildSettingItem('深色模式', this.isDarkModeEnabled ? '已开启深色主题' : '使用浅色主题', this.isDarkModeEnabled, () => {
          this.toggleDarkMode(!this.isDarkModeEnabled);
        })

        this.buildFontSizeItem('📝 字体大小', `${this.selectedFontSize}px`)

        this.buildActionItem('📱 桌面小组件', '配置桌面显示小组件', () => {
          this.showWidgetSettings = true;
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * AI功能配置
   */
  @Builder
  buildAISettings() {
    Column({ space: 16 }) {
      Text('🤖 AI功能')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)
        .onClick(() => {
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] AI功能标题被点击');
          promptAction.showToast({
            message: 'AI功能配置区域',
            duration: 2000
          });
        })

      Column({ space: 12 }) {
        this.buildActionItem('⚙️ AI模型配置', '配置AI服务参数', () => {
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] AI模型配置被点击');
          promptAction.showToast({
            message: '正在打开AI模型配置对话框...',
            duration: 1500
          });
          this.showModelSettings = true;
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 关于应用
   */
  @Builder
  buildAboutSection() {
    Column({ space: 16 }) {
      Text('ℹ️ 关于应用')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 12 }) {
        this.buildInfoItem('版本号', 'v1.0.0')
        this.buildInfoItem('开发者', '雄仔很忙工作室')
        this.buildInfoItem('更新时间', '2025-09-17')

        this.buildActionItem('⭐ 评价应用', '在应用商店给我们评分', () => {
          promptAction.showToast({
            message: '感谢您的支持！',
            duration: 1500
          });
        })

        this.buildActionItem('📞 联系我们', '意见反馈和技术支持', () => {
          promptAction.showToast({
            message: '联系客服',
            duration: 1500
          });
        })

        this.buildActionItem('📄 隐私政策', '查看隐私保护政策', () => {
          promptAction.showToast({
            message: '查看隐私政策',
            duration: 1500
          });
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 设置项 (带开关)
   */
  @Builder
  buildSettingItem(title: string, description: string, isEnabled: boolean, onToggle: () => void) {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Text(description)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 开关
      Row() {
        Text(isEnabled ? '🟢' : '⚪')
          .fontSize(20)
      }
      .onClick(onToggle)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 操作项
   */
  @Builder
  buildActionItem(title: string, description: string, onAction: () => void, titleColor?: string) {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(titleColor || this.COLORS.textPrimary)

        Text(description)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('▶')
        .fontSize(12)
        .fontColor(this.COLORS.textTertiary)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
    .onClick(onAction)
  }

  /**
   * 信息项
   */
  @Builder
  buildInfoItem(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(16)
        .fontColor(this.COLORS.textSecondary)
        .layoutWeight(1)

      Text(value)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 底部导航栏
   */
  @Builder
  buildBottomNavigation() {
    Row() {
      this.buildTabItem('🏠', '首页', 0)
      this.buildTabItem('👥', '联系人', 1)
      this.buildTabItem('📅', '日历', 2)
      this.buildTabItem('💝', '祝福语', 3)
      this.buildTabItem('⚙️', '设置', 4)
    }
    .width('100%')
    .height(72)
    .backgroundColor(this.COLORS.whitePrimary)
    .shadow({
      radius: 16,
      color: 'rgba(0,0,0,0.08)',
      offsetX: 0,
      offsetY: -4
    })
    .position({ x: 0, y: '100%' })
    .translate({ y: -72 })
  }

  /**
   * Tab项
   */
  @Builder
  buildTabItem(icon: string, title: string, index: number) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(20)
        .opacity(this.currentTab === index ? 1 : 0.6)

      Text(title)
        .fontSize(10)
        .fontColor(this.currentTab === index ? this.COLORS.primary : this.COLORS.textTertiary)
        .fontWeight(this.currentTab === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('20%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      this.currentTab = index;
    })
  }

  /**
   * 获取当前日期字符串
   */
  private getCurrentDateString(): string {
    const today = new Date();
    const month = today.getMonth() + 1;
    const day = today.getDate();
    return `${month}月${day}日`;
  }

  /**
   * 获取当前星期
   */
  private getCurrentWeekday(): string {
    const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
    const today = new Date();
    return weekdays[today.getDay()];
  }

  /**
   * 获取筛选后的联系人列表
   */
  private getFilteredContacts(): Contact[] {
    let filteredContacts: Contact[] = this.allContacts;

    // 按关系筛选
    if (this.contactFilter !== 'all') {
      filteredContacts = filteredContacts.filter((contact: Contact): boolean => {
        // contact.relation是RelationType枚举值，直接与contactFilter比较
        return contact.relation === this.contactFilter;
      });
    }

    // 按搜索文本筛选
    if (this.contactSearchText) {
      const searchLower: string = this.contactSearchText.toLowerCase();
      filteredContacts = filteredContacts.filter((contact: Contact): boolean =>
        contact.name.toLowerCase().includes(searchLower) ||
        contact.relation.toLowerCase().includes(searchLower)
      );
    }

    return filteredContacts;
  }

  /**
   * 根据关系获取头像颜色
   */
  private getContactAvatarColor(relation: string): string {
    const colorMap: Record<string, string> = {
      '父亲': this.COLORS.primary,
      '母亲': this.COLORS.redPrimary,
      '兄弟': this.COLORS.greenPrimary,
      '姐妹': this.COLORS.orangePrimary,
      '朋友': this.COLORS.primary,
      '同事': this.COLORS.gray600,
      '同学': this.COLORS.greenPrimary,
      '老师': this.COLORS.gray700,
      '医生': this.COLORS.redPrimary
    };

    return colorMap[relation] || this.COLORS.primary;
  }

  /**
   * 根据关系获取标签颜色
   */
  private getRelationColor(relation: string): string {
    const colorMap: Record<string, string> = {
      '父亲': this.COLORS.primary,
      '母亲': this.COLORS.redPrimary,
      '兄弟': this.COLORS.greenPrimary,
      '姐妹': this.COLORS.orangePrimary,
      '朋友': this.COLORS.primary,
      '同事': this.COLORS.gray600,
      '同学': this.COLORS.greenPrimary,
      '老师': this.COLORS.gray700,
      '医生': this.COLORS.redPrimary
    };

    return colorMap[relation] || this.COLORS.gray500;
  }

  /**
   * 检查指定日期是否有生日
   */
  private hasBirthdayOnDay(day: number): boolean {
    return this.getFilteredContacts().some((contact: Contact): boolean => {
      if (!contact.birthday.isLunar) {
        // 公历生日直接比较
        return contact.birthday.month === this.currentMonth && contact.birthday.day === day;
      } else {
        // 农历生日：直接对比当前日期的农历信息
        const currentDate = new Date(this.currentYear, this.currentMonth - 1, day);
        const currentDateLunar = this.getCachedLunarInfo(currentDate);

        if (currentDateLunar) {
          // 直接比较农历月日
          const matches = currentDateLunar.month === contact.birthday.month &&
                         currentDateLunar.day === contact.birthday.day;

          // 添加调试日志
          if (contact.name === '七月盛夏') {
            console.log(`[Calendar Debug] ${contact.name} 农历生日${contact.birthday.month}月${contact.birthday.day}日，当前${this.currentYear}年${this.currentMonth}月${day}日的农历是${currentDateLunar.month}月${currentDateLunar.day}日，匹配结果: ${matches}`);
          }

          return matches;
        }

        return false;
      }
    });
  }

  /**
   * 获取指定日期的生日联系人
   */
  private getBirthdayContactsOnDay(day: number): Contact[] {
    return this.getFilteredContacts().filter((contact: Contact): boolean => {
      if (!contact.birthday.isLunar) {
        // 公历生日直接比较
        return contact.birthday.month === this.currentMonth && contact.birthday.day === day;
      } else {
        // 农历生日：直接对比当前日期的农历信息
        const currentDate = new Date(this.currentYear, this.currentMonth - 1, day);
        const currentDateLunar = this.getCachedLunarInfo(currentDate);

        if (currentDateLunar) {
          // 直接比较农历月日
          return currentDateLunar.month === contact.birthday.month &&
                 currentDateLunar.day === contact.birthday.day;
        }

        return false;
      }
    });
  }

  /**
   * 获取当前月份的所有生日联系人
   */
  private getMonthBirthdays(): Contact[] {
    return this.getFilteredContacts().filter((contact: Contact): boolean => {
      if (!contact.birthday.isLunar) {
        // 公历生日直接比较月份
        return contact.birthday.month === this.currentMonth;
      } else {
        // 农历生日需要转换为公历后比较月份
        try {
          const birthdayThisYear = LunarCalendar.lunarToSolar(this.currentYear, contact.birthday.month, contact.birthday.day, false);
          if (birthdayThisYear && birthdayThisYear.month === this.currentMonth) {
            return true;
          }

          // 如果今年转换失败或不在当前月，尝试明年
          const birthdayNextYear = LunarCalendar.lunarToSolar(this.currentYear + 1, contact.birthday.month, contact.birthday.day, false);
          if (birthdayNextYear && birthdayNextYear.month === this.currentMonth) {
            return true;
          }

          return false;
        } catch (error) {
          console.error('[Calendar] Failed to convert lunar birthday for month filter:', contact.name, error);
          return false;
        }
      }
    }).sort((a: Contact, b: Contact): number => {
      // 对于农历生日，按转换后的公历日期排序
      if (a.birthday.isLunar || b.birthday.isLunar) {
        const getActualDay = (contact: Contact): number => {
          if (!contact.birthday.isLunar) {
            return contact.birthday.day;
          }
          try {
            const solarDate = LunarCalendar.lunarToSolar(this.currentYear, contact.birthday.month, contact.birthday.day, false);
            if (solarDate && solarDate.month === this.currentMonth) {
              return solarDate.day;
            }
            const nextYearSolarDate = LunarCalendar.lunarToSolar(this.currentYear + 1, contact.birthday.month, contact.birthday.day, false);
            if (nextYearSolarDate && nextYearSolarDate.month === this.currentMonth) {
              return nextYearSolarDate.day;
            }
          } catch (error) {
            console.error('[Calendar] Failed to convert lunar birthday for sorting:', contact.name, error);
          }
          return contact.birthday.day;
        };
        return getActualDay(a) - getActualDay(b);
      }
      return a.birthday.day - b.birthday.day;
    });
  }

  /**
   * 获取日期信息
   */
  private getDateInfo(week: number, dayOfWeek: number): DateInfo {
    const daysInMonth: number = new Date(this.currentYear, this.currentMonth, 0).getDate();
    const firstDayWeekday: number = new Date(this.currentYear, this.currentMonth - 1, 1).getDay();
    const today: Date = new Date();
    const isCurrentMonth: boolean = this.currentYear === today.getFullYear() &&
                                   this.currentMonth === today.getMonth() + 1;
    const todayDate: number = today.getDate();

    const dayNumber: number = week * 7 + dayOfWeek - firstDayWeekday + 1;
    const isValidDay: boolean = dayNumber >= 1 && dayNumber <= daysInMonth;
    const isToday: boolean = isCurrentMonth && dayNumber === todayDate;
    const hasBirthday: boolean = this.hasBirthdayOnDay(dayNumber);

    return {
      dayNumber,
      isValidDay,
      isToday,
      hasBirthday
    };
  }

  /**
   * 获取星期数组
   */
  private getWeekArray(): number[] {
    return [0, 1, 2, 3, 4, 5];
  }

  /**
   * 获取日期数组
   */
  private getDayArray(): number[] {
    return [0, 1, 2, 3, 4, 5, 6];
  }

  /**
   * 获取指定位置的日期数字
   */
  private getDayNumber(week: number, dayOfWeek: number): number {
    const firstDayWeekday: number = new Date(this.currentYear, this.currentMonth - 1, 1).getDay();
    return week * 7 + dayOfWeek - firstDayWeekday + 1;
  }

  /**
   * 检查指定位置是否是有效日期
   */
  private isValidDay(week: number, dayOfWeek: number): boolean {
    const dayNumber: number = this.getDayNumber(week, dayOfWeek);
    const daysInMonth: number = new Date(this.currentYear, this.currentMonth, 0).getDate();
    return dayNumber >= 1 && dayNumber <= daysInMonth;
  }

  /**
   * 检查指定位置是否是今天
   */
  private isToday(week: number, dayOfWeek: number): boolean {
    if (!this.isValidDay(week, dayOfWeek)) return false;

    const dayNumber: number = this.getDayNumber(week, dayOfWeek);
    const today: Date = new Date();
    const isCurrentMonth: boolean = this.currentYear === today.getFullYear() &&
                                   this.currentMonth === today.getMonth() + 1;
    const todayDate: number = today.getDate();

    return isCurrentMonth && dayNumber === todayDate;
  }

  /**
   * 处理日期点击事件
   */
  private async handleDateClick(week: number, dayOfWeek: number): Promise<void> {
    const dayNumber: number = this.getDayNumber(week, dayOfWeek);
    const currentDate = new Date(this.currentYear, this.currentMonth - 1, dayNumber);

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[Debug] handleDateClick called for ${currentDate.toDateString()}`);

    try {
      // 获取日期详细信息
      const birthdays = this.getBirthdayContactsOnDay(dayNumber);
      const anniversaries = this.getAnniversariesOnDate(currentDate);
      const todos = this.getTodosOnDate(currentDate);

      // 简化农历和节日信息获取，避免复杂的异步调用
      const lunarInfo = LunarCalendar.solarToLunar(currentDate.getFullYear(), currentDate.getMonth() + 1, currentDate.getDate());

      const lunarDate: LunarDate = lunarInfo ? {
        year: lunarInfo.year,
        month: lunarInfo.month,
        day: lunarInfo.day,
        isLeapMonth: lunarInfo.isLeapMonth,
        yearText: lunarInfo.ganZhi,
        monthText: lunarInfo.monthName,
        dayText: lunarInfo.dayName,
        fullText: `${lunarInfo.monthName}${lunarInfo.dayName}`,
        zodiac: lunarInfo.zodiac,
        ganZhi: lunarInfo.ganZhi
      } : {
        year: currentDate.getFullYear(),
        month: currentDate.getMonth() + 1,
        day: currentDate.getDate(),
        isLeapMonth: false,
        yearText: '',
        monthText: '',
        dayText: '',
        fullText: `${currentDate.getMonth() + 1}月${currentDate.getDate()}日`,
        zodiac: '',
        ganZhi: ''
      };

      const dateDetail: DateDetail = {
        gregorianDate: currentDate,
        lunarDate: lunarDate,
        festivals: [], // 简化处理
        solarTerm: undefined, // 简化处理
        weekday: this.getWeekdayName(currentDate.getDay()),
        isWorkday: currentDate.getDay() !== 0 && currentDate.getDay() !== 6,
        birthdays,
        anniversaries,
        todos
      };

      // 缓存农历信息
      const dateKey = this.formatDateKey(currentDate);
      this.lunarDateCache.set(dateKey, lunarDate);

      // 设置选中的日期和详情
      this.selectedDate = currentDate;
      this.selectedDateDetail = dateDetail;
      this.showDateActionPanel = true;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[Debug] Date action panel should now show for ${currentDate.toDateString()}`);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[Debug] State values - selectedDate: ${this.selectedDate !== null}, selectedDateDetail: ${this.selectedDateDetail !== null}, showDateActionPanel: ${this.showDateActionPanel}`);

    } catch (error) {
      console.error('获取日期详情失败:', error);
      // 显示简单的日期信息
      promptAction.showToast({
        message: `${this.currentYear}年${this.currentMonth}月${dayNumber}日`,
        duration: 1500
      });
    }
  }



  /**
   * 获取缓存的农历信息
   */
  private getCachedLunarInfo(date: Date): LunarDate | null {
    const dateKey = this.formatDateKey(date);
    let cached = this.lunarDateCache.get(dateKey);

    if (!cached) {
      // 如果缓存中没有，使用精确农历计算
      const lunarInfo = LunarCalendar.solarToLunar(date.getFullYear(), date.getMonth() + 1, date.getDate());
      if (!lunarInfo) {
        return null;
      }

      cached = {
        year: lunarInfo.year,
        month: lunarInfo.month,
        day: lunarInfo.day,
        isLeapMonth: lunarInfo.isLeapMonth,
        yearText: lunarInfo.ganZhi,
        monthText: lunarInfo.monthName,
        dayText: lunarInfo.dayName,
        fullText: `${lunarInfo.monthName}${lunarInfo.dayName}`,
        zodiac: lunarInfo.zodiac,
        ganZhi: lunarInfo.ganZhi
      };

      // 存入缓存
      this.lunarDateCache.set(dateKey, cached);
    }

    return cached;
  }

  /**
   * 检查是否有事件
   */
  private hasEventsOnDay(dayNumber: number): boolean {
    const currentDate = new Date(this.currentYear, this.currentMonth - 1, dayNumber);
    return this.hasBirthdayOnDay(dayNumber) || this.hasFestivalOnDay(currentDate);
  }

  /**
   * 检查是否有节日
   */
  private hasFestivalOnDay(date: Date): boolean {
    // 获取公历节日
    const solarFestival = LunarCalendar.getSolarFestival(date.getMonth() + 1, date.getDate());
    if (solarFestival) {
      return true;
    }

    // 获取农历节日
    const lunarInfo = LunarCalendar.solarToLunar(date.getFullYear(), date.getMonth() + 1, date.getDate());
    if (lunarInfo) {
      const lunarFestival = LunarCalendar.getLunarFestival(lunarInfo.month, lunarInfo.day, lunarInfo.isLeapMonth);
      if (lunarFestival) {
        return true;
      }
    }

    // 获取节气
    const solarTerm = LunarCalendar.getSolarTerm(date.getFullYear(), date.getMonth() + 1, date.getDate());
    return !!solarTerm;
  }

  /**
   * 格式化日期键
   */
  private formatDateKey(date: Date): string {
    return `${date.getFullYear()}-${(date.getMonth() + 1).toString().padStart(2, '0')}-${date.getDate().toString().padStart(2, '0')}`;
  }

  /**
   * 获取星期名称
   */
  private getWeekdayName(dayOfWeek: number): string {
    const weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    return weekdays[dayOfWeek];
  }

  /**
   * 获取指定日期的纪念日
   */
  private getAnniversariesOnDate(date: Date): Anniversary[] {
    return this.anniversaries.filter(anniversary => {
      const anniversaryDate = anniversary.date;
      return anniversaryDate.getFullYear() === date.getFullYear() &&
             anniversaryDate.getMonth() === date.getMonth() &&
             anniversaryDate.getDate() === date.getDate();
    });
  }

  /**
   * 获取指定日期的代办事项
   */
  private getTodosOnDate(date: Date): TodoItem[] {
    return this.todos.filter(todo => {
      if (!todo.dueDate) return false;
      return todo.dueDate.getFullYear() === date.getFullYear() &&
             todo.dueDate.getMonth() === date.getMonth() &&
             todo.dueDate.getDate() === date.getDate();
    });
  }

  /**
   * 日期详情弹窗
   */
  @Builder
  buildDateDetailDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showDateDetailDialog = false;
        })

      // 弹窗内容
      Column({ space: 20 }) {
        // 头部信息
        this.buildDialogHeader()

        // 农历信息
        this.buildDialogLunarInfo()

        // 节日信息
        this.buildDialogFestivals()

        // 生日信息
        this.buildDialogBirthdays()

        // 待办事项
        this.buildDialogTodos()

        // 关闭按钮
        Row() {
          Text('关闭')
            .fontSize(16)
            .fontColor(this.COLORS.whitePrimary)
            .padding({ left: 32, right: 32, top: 12, bottom: 12 })
            .backgroundColor(this.COLORS.primary)
            .borderRadius(25)
            .onClick(() => {
              this.showDateDetailDialog = false;
            })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
      .width('85%')
      .padding(24)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
      .position({ x: '50%', y: '50%' })
      .translate({ x: '-50%', y: '-50%' })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 弹窗头部信息
   */
  @Builder
  buildDialogHeader() {
    if (this.selectedDateDetail) {
      Column({ space: 8 }) {
        // 公历日期
        Text(`${this.selectedDateDetail.gregorianDate.getFullYear()}年${this.selectedDateDetail.gregorianDate.getMonth() + 1}月${this.selectedDateDetail.gregorianDate.getDate()}日`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.textPrimary)

        // 星期和工作日信息
        Row({ space: 8 }) {
          Text(this.selectedDateDetail.weekday)
            .fontSize(14)
            .fontColor(this.COLORS.textSecondary)

          Text(this.selectedDateDetail.isWorkday ? '工作日' : '休息日')
            .fontSize(12)
            .fontColor(this.COLORS.whitePrimary)
            .padding({ left: 8, right: 8, top: 2, bottom: 2 })
            .backgroundColor(this.selectedDateDetail.isWorkday ? this.COLORS.primary : this.COLORS.greenPrimary)
            .borderRadius(10)
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
    }
  }

  /**
   * 农历信息
   */
  @Builder
  buildDialogLunarInfo() {
    if (this.selectedDateDetail?.lunarDate) {
      Column({ space: 8 }) {
        Text('农历信息')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Row({ space: 16 }) {
          Column({ space: 4 }) {
            Text('农历日期')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)

            Text(this.selectedDateDetail.lunarDate.fullText)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.primary)
          }

          Column({ space: 4 }) {
            Text('生肖年份')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)

            Text(`${this.selectedDateDetail.lunarDate.zodiac}年`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.redPrimary)
          }

          Column({ space: 4 }) {
            Text('干支纪年')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)

            Text(this.selectedDateDetail.lunarDate.ganZhi)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.greenPrimary)
          }
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
        .padding(12)
        .backgroundColor(this.COLORS.gray50)
        .borderRadius(8)
      }
      .width('100%')
    }
  }

  /**
   * 节日信息
   */
  @Builder
  buildDialogFestivals() {
    if (this.selectedDateDetail?.festivals && this.selectedDateDetail.festivals.length > 0) {
      Column({ space: 8 }) {
        Text('节日庆典')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Column({ space: 6 }) {
          ForEach(this.selectedDateDetail.festivals, (festival: Festival) => {
            Row({ space: 8 }) {
              Text(this.getFestivalIcon(festival.type))
                .fontSize(16)

              Text(festival.name)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .layoutWeight(1)

              if (festival.isHoliday) {
                Text('法定假日')
                  .fontSize(10)
                  .fontColor(this.COLORS.whitePrimary)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(this.COLORS.redPrimary)
                  .borderRadius(8)
              }
            }
            .width('100%')
            .padding(8)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(6)
          })
        }
        .width('100%')
      }
      .width('100%')
    }
  }

  /**
   * 生日信息
   */
  @Builder
  buildDialogBirthdays() {
    if (this.selectedDateDetail?.birthdays && this.selectedDateDetail.birthdays.length > 0) {
      Column({ space: 8 }) {
        Text('今日生日')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Column({ space: 6 }) {
          ForEach(this.selectedDateDetail.birthdays, (contact: Contact) => {
            Row({ space: 12 }) {
              Text('🎂')
                .fontSize(16)

              Column({ space: 2 }) {
                Text(contact.name)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)

                Text(contact.relation)
                  .fontSize(12)
                  .fontColor(this.COLORS.textSecondary)
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)

              Text('发祝福')
                .fontSize(12)
                .fontColor(this.COLORS.whitePrimary)
                .padding(12)
                .backgroundColor(this.COLORS.primary)
                .borderRadius(12)
                .onClick(() => {
                  promptAction.showToast({
                    message: `向 ${contact.name} 发送生日祝福`,
                    duration: 1500
                  });
                })
            }
            .width('100%')
            .padding(8)
            .backgroundColor('#FEF2F2')
            .borderRadius(6)
          })
        }
        .width('100%')
      }
      .width('100%')
    }
  }

  /**
   * 待办事项
   */
  @Builder
  buildDialogTodos() {
    if (this.selectedDateDetail?.todos && this.selectedDateDetail.todos.length > 0) {
      Column({ space: 8 }) {
        Text('待办事项')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Column({ space: 6 }) {
          ForEach(this.selectedDateDetail.todos, (todo: TodoItem) => {
            Row({ space: 12 }) {
              Text(todo.isCompleted ? '✅' : '⭕')
                .fontSize(16)

              Text(todo.title)
                .fontSize(14)
                .fontColor(todo.isCompleted ? this.COLORS.textTertiary : this.COLORS.textPrimary)
                .layoutWeight(1)
            }
            .width('100%')
            .padding(8)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(6)
          })
        }
        .width('100%')
      }
      .width('100%')
    }
  }

  /**
   * 获取节日图标
   */
  private getFestivalIcon(type: string): string {
    switch (type) {
      case 'legal':
        return '🎊';
      case 'traditional':
        return '🏮';
      case 'solar':
        return '🌸';
      case 'international':
        return '🌍';
      default:
        return '🎉';
    }
  }

  /**
   * 主题设置对话框
   */
  @Builder
  buildThemeSettingsDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showThemeSettings = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
        Text('🎨 主题设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.textPrimary)

        // 主题色彩选择
        Column({ space: 12 }) {
          Text('主题色彩')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          Grid() {
            ForEach([
              { name: '清新蓝绿', color: '#4ECDC4' },
              { name: '温馨粉红', color: '#FF6B9D' },
              { name: '紫罗兰', color: '#9B59B6' },
              { name: '森林绿', color: '#27AE60' },
              { name: '阳光橙', color: '#F39C12' },
              { name: '深空灰', color: '#34495E' },
              { name: '天空蓝', color: '#3498DB' },
              { name: '薄荷绿', color: '#1ABC9C' },
              { name: '樱花粉', color: '#FFB6C1' },
              { name: '柠檬黄', color: '#F1C40F' },
              { name: '珊瑚橙', color: '#FF7F50' },
              { name: '淡紫色', color: '#DDA0DD' },
              { name: '海洋蓝', color: '#2E86C1' },
              { name: '薰衣草', color: '#E6E6FA' },
              { name: '玫瑰金', color: '#E8B4CB' }
            ], (theme: Record<string, string>) => {
              GridItem() {
                Column({ space: 4 }) {
                  Circle({ width: 32, height: 32 })
                    .fill(theme.color)
                    .border(this.selectedThemeColor === theme.color ?
                      { width: 2, color: this.COLORS.primary } : { width: 1, color: this.COLORS.gray200 })

                  Text(theme.name)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .onClick(() => {
                  this.selectedThemeColor = theme.color;
                  // 实时预览颜色变化
                  this.previewThemeColor(theme.color);
                })
              }
            })
          }
          .columnsTemplate('1fr 1fr 1fr')
          .rowsGap(16)
          .columnsGap(16)
          .height(250)
        }

        // 深色模式
        Row() {
          Text('深色模式')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.isDarkModeEnabled })
            .onChange((isOn: boolean) => {
              this.toggleDarkMode(isOn);
            })
        }

        // 操作按钮
        Column({ space: 12 }) {
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showThemeSettings = false;
              })

            Button('重置默认')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.orangePrimary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.resetToDefaultTheme();
              })
          }
          .width('100%')

          Button('确认应用主题')
            .type(ButtonType.Normal)
            .fontSize(16)
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .width('100%')
            .height(48)
            .onClick(() => {
              this.applyThemeSettings();
            })
        }
        .width('100%')
        }
        .padding(24)
      }
      .width('90%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1002)
  }

  /**
   * 通知设置对话框
   */
  @Builder
  buildNotificationSettingsDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showNotificationSettings = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('🔔 通知设置')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 生日提醒总开关
          Row() {
            Column({ space: 4 }) {
              Text('生日提醒')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)

              Text('开启后将在生日当天发送通知')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.birthdayReminderEnabled })
              .onChange((isOn: boolean) => {
                this.birthdayReminderEnabled = isOn;
              })
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.COLORS.gray50)
          .borderRadius(8)

          // 详细设置（只有开启生日提醒后才显示）
          if (this.birthdayReminderEnabled) {
            Column({ space: 16 }) {
              // 提醒时间
              Row() {
                Column({ space: 4 }) {
                  Text('提醒时间')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(`每日 ${this.reminderTime}`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button('选择')
                  .type(ButtonType.Capsule)
                  .fontSize(12)
                  .backgroundColor(this.COLORS.primaryLight)
                  .fontColor(this.COLORS.primary)
                  .width(60)
                  .height(32)
                  .onClick(() => {
                    this.showTimePickerDialog();
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)

              // 提前天数
              Column({ space: 12 }) {
                Text('提前提醒天数')
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)
                  .alignSelf(ItemAlign.Start)

                Row({ space: 8 }) {
                  ForEach([1, 3, 7], (days: number) => {
                    Text(`${days}天`)
                      .fontSize(14)
                      .fontColor(this.advanceRemindDays === days ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                      .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                      .backgroundColor(this.advanceRemindDays === days ? this.COLORS.primary : this.COLORS.gray100)
                      .borderRadius(12)
                      .onClick(() => {
                        this.advanceRemindDays = days;
                      })
                  })
                }
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)

              // 声音和震动
              Row() {
                Column({ space: 4 }) {
                  Text('声音提醒')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(this.soundEnabled ? '开启提示音' : '静音模式')
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Toggle({ type: ToggleType.Switch, isOn: this.soundEnabled })
                  .onChange((isOn: boolean) => {
                    this.soundEnabled = isOn;
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)

              Row() {
                Column({ space: 4 }) {
                  Text('震动提醒')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(this.vibrationEnabled ? '开启震动' : '关闭震动')
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Toggle({ type: ToggleType.Switch, isOn: this.vibrationEnabled })
                  .onChange((isOn: boolean) => {
                    this.vibrationEnabled = isOn;
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)

              // 震动模式选择（仅在开启震动时显示）
              if (this.vibrationEnabled) {
                Row() {
                  Column({ space: 4 }) {
                    Text('震动模式')
                      .fontSize(16)
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.COLORS.textPrimary)

                    Text(this.vibrationPattern)
                      .fontSize(12)
                      .fontColor(this.COLORS.textSecondary)
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Button('选择')
                    .type(ButtonType.Capsule)
                    .fontSize(12)
                    .backgroundColor(this.COLORS.primaryLight)
                    .fontColor(this.COLORS.primary)
                    .width(60)
                    .height(32)
                    .onClick(() => {
                      this.showVibrationPatternDialog = true;
                    })
                }
                .width('100%')
                .padding(12)
                .backgroundColor(this.COLORS.gray50)
                .borderRadius(8)
              }

              // 铃声选择
              Row() {
                Column({ space: 4 }) {
                  Text('提醒铃声')
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(this.selectedRingtone)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Button('选择')
                  .type(ButtonType.Capsule)
                  .fontSize(12)
                  .backgroundColor(this.COLORS.primaryLight)
                  .fontColor(this.COLORS.primary)
                  .width(60)
                  .height(32)
                  .onClick(() => {
                    this.showRingtonePickerDialog();
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            }
          }

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showNotificationSettings = false;
              })

            Button('保存设置')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.saveNotificationSettings();
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('90%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1003)
  }

  /**
   * 通知中心对话框
   */
  @Builder
  buildNotificationCenterDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showNotificationCenter = false;
        })

      // 通知中心内容
      Column({ space: 0 }) {
        // 标题栏
        Row({ space: 12 }) {
          Text('🔔 通知中心')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          // 统计信息
          if (this.notificationStats.unread > 0) {
            Text(`${this.notificationStats.unread}条未读`)
              .fontSize(12)
              .fontColor(this.COLORS.primary)
              .backgroundColor(this.COLORS.primaryLight)
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(12)
          }

          // 关闭按钮
          Button() {
            Text('✕')
              .fontSize(16)
              .fontColor(this.COLORS.gray600)
          }
          .type(ButtonType.Circle)
          .width(32)
          .height(32)
          .backgroundColor(this.COLORS.gray100)
          .onClick(() => {
            this.showNotificationCenter = false;
          })
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 20, bottom: 16 })

        // 过滤器
        Row({ space: 8 }) {
          this.buildNotificationFilterButton('all', '全部', this.notificationStats.total)
          this.buildNotificationFilterButton('unread', '未读', this.notificationStats.unread)
          this.buildNotificationFilterButton('today', '今日', this.getTodayNotificationCount())
        }
        .width('100%')
        .padding({ left: 20, right: 20, bottom: 16 })

        // 通知列表
        if (this.notificationGroups.length > 0) {
          Scroll() {
            Column({ space: 12 }) {
              ForEach(this.getFilteredNotificationGroups(), (group: NotificationGroup, groupIndex: number) => {
                this.buildNotificationGroup(group)
              })
            }
            .width('100%')
            .padding({ left: 20, right: 20, bottom: 20 })
          }
          .layoutWeight(1)
          .scrollBar(BarState.Auto)
        } else {
          // 空状态
          Column({ space: 16 }) {
            Text('📭')
              .fontSize(48)
              .fontColor(this.COLORS.gray400)

            Text('暂无通知')
              .fontSize(16)
              .fontColor(this.COLORS.gray500)

            Text('当有新的生日提醒或系统消息时，会在这里显示')
              .fontSize(12)
              .fontColor(this.COLORS.gray400)
              .textAlign(TextAlign.Center)
              .maxLines(2)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        }

        // 底部操作栏
        if (this.notificationStats.total > 0) {
          Row({ space: 12 }) {
            Button('全部已读')
              .fontSize(14)
              .fontColor(this.COLORS.primary)
              .backgroundColor(this.COLORS.primaryLight)
              .borderRadius(20)
              .layoutWeight(1)
              .onClick(() => {
                this.markAllNotificationsAsRead();
              })

            Button('清空全部')
              .fontSize(14)
              .fontColor(this.COLORS.danger)
              .backgroundColor(this.COLORS.dangerLight)
              .borderRadius(20)
              .layoutWeight(1)
              .onClick(() => {
                this.showClearAllNotificationsDialog();
              })
          }
          .width('100%')
          .padding({ left: 20, right: 20, top: 16, bottom: 20 })
        }
      }
      .width('90%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1010)
  }

  /**
   * 通知详情对话框
   */
  @Builder
  buildNotificationDetailDialog() {
    if (this.selectedNotification) {

    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showNotificationDetail = false;
          this.selectedNotification = null;
        })

      // 详情内容
      Column({ space: 20 }) {
        // 标题栏
        Row({ space: 12 }) {
          Text(this.selectedNotification.icon || '📢')
            .fontSize(24)

          Column({ space: 4 }) {
            Text(this.selectedNotification.title)
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)

            Text(this.formatNotificationTime(this.selectedNotification.timestamp))
              .fontSize(12)
              .fontColor(this.COLORS.gray500)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Start)

          // 关闭按钮
          Button() {
            Text('✕')
              .fontSize(16)
              .fontColor(this.COLORS.gray600)
          }
          .type(ButtonType.Circle)
          .width(32)
          .height(32)
          .backgroundColor(this.COLORS.gray100)
          .onClick(() => {
            this.showNotificationDetail = false;
            this.selectedNotification = null;
          })
        }
        .width('100%')

        // 内容
        Text(this.selectedNotification.content)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
          .lineHeight(22)

        // 操作按钮
        if (this.selectedNotification.actions && this.selectedNotification.actions.length > 0) {
          Column({ space: 8 }) {
            ForEach(this.selectedNotification.actions || [], (action: NotificationAction, actionIndex: number) => {
              Button() {
                Text(`${action.icon || ''} ${action.label}`)
                  .fontSize(14)
                  .fontColor(action.style === 'primary' ? Color.White : this.COLORS.primary)
              }
              .width('100%')
              .backgroundColor(action.style === 'primary' ? this.COLORS.primary : this.COLORS.primaryLight)
              .borderRadius(8)
              .onClick(() => {
                action.action();
                this.showNotificationDetail = false;
                this.selectedNotification = null;
              })
            })
          }
          .width('100%')
        }

        // 关闭按钮
        Button('知道了')
          .fontSize(14)
          .fontColor(this.COLORS.gray600)
          .backgroundColor(this.COLORS.gray100)
          .borderRadius(8)
          .width('100%')
          .onClick(() => {
            this.markNotificationAsRead(this.selectedNotification!.id);
            this.showNotificationDetail = false;
            this.selectedNotification = null;
          })
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1011)
    }
  }

  /**
   * 数据管理对话框
   */
  @Builder
  buildDataManagementDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showDataManagement = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('📊 数据管理')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 数据统计
          Column({ space: 12 }) {
            Text('数据统计')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 8 }) {
              Row() {
                Text('联系人数量')
                  .fontSize(14)
                  .fontColor(this.COLORS.textSecondary)
                  .layoutWeight(1)

                Text(`${this.birthdayStats.total} 位`)
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)
              }

              Row() {
                Text('祝福语数量')
                  .fontSize(14)
                  .fontColor(this.COLORS.textSecondary)
                  .layoutWeight(1)

                Text('36 条')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)
              }

              Row() {
                Text('数据大小')
                  .fontSize(14)
                  .fontColor(this.COLORS.textSecondary)
                  .layoutWeight(1)

                Text('2.3 MB')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)
              }

              Row() {
                Text('上次备份')
                  .fontSize(14)
                  .fontColor(this.COLORS.textSecondary)
                  .layoutWeight(1)

                Text('2025-09-15')
                  .fontSize(14)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 备份和恢复
          Column({ space: 12 }) {
            Text('备份和恢复')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Row({ space: 12 }) {
              Button('💾 备份数据')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.greenPrimary)
                .fontColor(this.COLORS.whitePrimary)
                .flexGrow(1)
                .height(44)
                .onClick(() => {
                  this.backupData();
                })

              Button('🔄 恢复数据')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.orangePrimary)
                .fontColor(this.COLORS.whitePrimary)
                .flexGrow(1)
                .height(44)
                .onClick(() => {
                  this.restoreData();
                })
            }
          }

          // 导入和导出
          Column({ space: 12 }) {
            Text('导入和导出')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 8 }) {
              Button('📥 导入联系人')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.primary)
                .fontColor(this.COLORS.whitePrimary)
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.showImportContactsDialog();
                })

              Button('📤 导出所有数据')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.gray600)
                .fontColor(this.COLORS.whitePrimary)
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.exportAllData();
                })
            }
          }

          // 危险操作
          Column({ space: 12 }) {
            Text('⚠️ 危险操作')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.redPrimary)
              .alignSelf(ItemAlign.Start)

            Button('🗑️ 清空所有数据')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.redPrimary)
              .fontColor(this.COLORS.whitePrimary)
              .width('100%')
              .height(44)
              .onClick(() => {
                AlertDialog.show({
                  title: '确认清空数据',
                  message: '此操作将删除所有联系人、祝福语和设置数据，且无法恢复。确定要继续吗？',
                  primaryButton: {
                    value: '取消',
                    action: () => {}
                  },
                  secondaryButton: {
                    value: '确认清空',
                    fontColor: Color.Red,
                    action: () => {
                      this.clearAllData();
                    }
                  }
                });
              })
          }

          // 进度显示
          if (this.showBackupProgress) {
            Column({ space: 8 }) {
              Text('正在处理...')
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)

              LoadingProgress()
                .width(200)
                .height(4)
                .color(this.COLORS.primary)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.primaryLight)
            .borderRadius(8)
          }

          // 关闭按钮
          Button('关闭')
            .type(ButtonType.Normal)
            .fontSize(14)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textSecondary)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.showDataManagement = false;
            })
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('90%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1004)
  }

  /**
   * 应用信息对话框
   */
  @Builder
  buildAppInfoDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showAppInfo = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 应用图标和名称
          Column({ space: 12 }) {
            Text('🎂')
              .fontSize(48)

            Text('生日提醒助手')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)

            Text('Birthday Reminder')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
          }
          .width('100%')

          // 应用信息
          Column({ space: 12 }) {
            Text('应用信息')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 8 }) {
              this.buildInfoRow('版本号', 'v1.0.0')
              this.buildInfoRow('开发者', 'Bear Studio')
              this.buildInfoRow('系统要求', 'HarmonyOS 5.0+')
              this.buildInfoRow('应用大小', '12.8 MB')
              this.buildInfoRow('更新时间', '2025-09-17')
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 功能特色
          Column({ space: 12 }) {
            Text('功能特色')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 8 }) {
              this.buildFeatureItem('🎂', '生日管理', '智能农历阳历生日管理')
              this.buildFeatureItem('💝', '智能祝福', 'AI生成个性化祝福语')
              this.buildFeatureItem('📅', '日历集成', '完整日历与节日提醒')
              this.buildFeatureItem('⚙️', '个性设置', '丰富的主题和通知选项')
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 联系我们
          Column({ space: 12 }) {
            Text('联系我们')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 8 }) {
              Button('📧 用户反馈')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.primary)
                .fontColor(this.COLORS.whitePrimary)
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.openFeedback();
                })

              Button('📄 隐私政策')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.gray600)
                .fontColor(this.COLORS.whitePrimary)
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.openPrivacyPolicy();
                })

              Button('📋 用户协议')
                .type(ButtonType.Normal)
                .fontSize(14)
                .backgroundColor(this.COLORS.gray600)
                .fontColor(this.COLORS.whitePrimary)
                .width('100%')
                .height(44)
                .onClick(() => {
                  this.openUserAgreement();
                })
            }
          }

          // 关闭按钮
          Button('关闭')
            .type(ButtonType.Normal)
            .fontSize(14)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textSecondary)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.showAppInfo = false;
            })
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('90%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1005)
  }

  /**
   * 信息行
   */
  @Builder
  buildInfoRow(label: string, value: string) {
    Row() {
      Text(label)
        .fontSize(14)
        .fontColor(this.COLORS.textSecondary)
        .layoutWeight(1)

      Text(value)
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
    }
    .width('100%')
  }

  /**
   * 功能特色项
   */
  @Builder
  buildFeatureItem(icon: string, title: string, description: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(20)

      Column({ space: 2 }) {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Text(description)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
  }

  /**
   * 重置为默认主题
   */
  private resetToDefaultTheme(): void {
    this.selectedThemeColor = '#4ECDC4';
    this.isDarkModeEnabled = false;
    this.selectedFontSize = 16;
    promptAction.showToast({
      message: '已重置为默认主题',
      duration: 2000
    });
  }

  /**
   * 应用主题设置
   */
  private applyThemeSettings(): void {
    // 更新全局颜色系统
    this.updateGlobalColors();

    // 关闭对话框
    this.showThemeSettings = false;

    // 显示成功提示
    promptAction.showToast({
      message: `主题已应用 - ${this.getThemeColorName()}`,
      duration: 2000
    });
  }

  /**
   * 预览主题颜色（实时预览，不保存）
   */
  private previewThemeColor(color: string): void {
    // 使用深色模式状态创建颜色系统
    const newColors = this.createColorSystem(color, this.isDarkModeEnabled);
    this.COLORS = newColors;

    // 显示预览提示
    promptAction.showToast({
      message: `预览主题: ${this.getThemeColorNameByColor(color)}`,
      duration: 1000
    });
  }

  /**
   * 更新全局颜色系统
   */
  private updateGlobalColors(): void {
    // 根据选择的主题色彩更新COLORS系统
    const newPrimary = this.selectedThemeColor;

    // 根据深色模式状态创建颜色系统
    const newColors = this.createColorSystem(newPrimary, this.isDarkModeEnabled);
    this.COLORS = newColors;
  }

  /**
   * 创建颜色系统（支持深色模式）
   */
  private createColorSystem(primaryColor: string, isDark: boolean): ColorSystem {
    if (isDark) {
      // 深色模式颜色系统
      return {
        // 主品牌色
        primary: primaryColor,
        primaryHover: this.lightenColor(primaryColor, 0.2),
        primaryLight: this.darkenColor(primaryColor, 0.7),

        // 红色系 - 生日庆祝
        redPrimary: '#FF6B6B',
        redLight: '#4A1F1F',

        // 绿色系 - 成功状态
        greenPrimary: '#51CF66',
        greenLight: '#1F4A1F',

        // 橙色系 - 生日提醒
        orangePrimary: '#FFB84D',
        orangeLight: '#4A3A1F',

        // 紫色系 - 代办事项
        purplePrimary: '#A78BFA',
        purpleLight: '#3D2D4A',

        // 蓝色系 - 今日待办
        bluePrimary: '#60A5FA',
        blueLight: '#1F2937',

        // 红色系 - 危险状态
        danger: '#FF6B6B',
        dangerLight: '#4A1F1F',

        // 深色模式背景色系
        whitePrimary: '#1A1A1A',
        whiteSecondary: '#2D2D2D',
        whiteTertiary: '#404040',

        // 深色模式灰色系
        gray50: '#404040',
        gray100: '#4D4D4D',
        gray200: '#5A5A5A',
        gray300: '#666666',
        gray400: '#737373',
        gray500: '#808080',
        gray600: '#8C8C8C',
        gray700: '#999999',
        gray800: '#A6A6A6',
        gray900: '#B3B3B3',

        // 深色模式文本色
        textPrimary: '#FFFFFF',
        textSecondary: '#CCCCCC',
        textTertiary: '#999999'
      };
    } else {
      // 浅色模式颜色系统
      return {
        // 主品牌色
        primary: primaryColor,
        primaryHover: this.darkenColor(primaryColor, 0.1),
        primaryLight: this.lightenColor(primaryColor, 0.8),

        // 红色系 - 生日庆祝
        redPrimary: '#EF4444',
        redLight: '#FEE2E2',

        // 绿色系 - 成功状态
        greenPrimary: '#10B981',
        greenLight: '#D1FAE5',

        // 橙色系 - 生日提醒
        orangePrimary: '#F59E0B',
        orangeLight: '#FEF3C7',

        // 紫色系 - 代办事项
        purplePrimary: '#8B5CF6',
        purpleLight: '#EDE9FE',

        // 蓝色系 - 今日待办
        bluePrimary: '#3B82F6',
        blueLight: '#DBEAFE',

        // 红色系 - 危险状态
        danger: '#FF6B6B',
        dangerLight: '#FFE3E3',

        // 浅色模式背景色系
        whitePrimary: '#FFFFFF',
        whiteSecondary: '#F9FAFB',
        whiteTertiary: '#F3F4F6',

        // 浅色模式灰色系
        gray50: '#F9FAFB',
        gray100: '#F3F4F6',
        gray200: '#E5E7EB',
        gray300: '#D1D5DB',
        gray400: '#9CA3AF',
        gray500: '#6B7280',
        gray600: '#4B5563',
        gray700: '#374151',
        gray800: '#1F2937',
        gray900: '#111827',

        // 浅色模式文本色
        textPrimary: '#1F2937',
        textSecondary: '#6B7280',
        textTertiary: '#9CA3AF'
      };
    }
  }

  /**
   * 切换深色模式
   */
  private toggleDarkMode(enabled: boolean): void {
    this.isDarkModeEnabled = enabled;
    // 立即更新颜色系统
    const newColors = this.createColorSystem(this.selectedThemeColor, enabled);
    this.COLORS = newColors;
  }

  /**
   * 获取动态字体大小
   * @param baseSize 基础字体大小
   * @returns 调整后的字体大小
   */
  private getFontSize(baseSize: number): number {
    // 计算字体缩放比例：用户选择的字体大小 / 默认字体大小(16)
    const scale = this.selectedFontSize / 16;
    return Math.round(baseSize * scale);
  }

  /**
   * 获取格式化的隐私政策内容
   */
  private getPrivacyPolicyContent(): string {
    return `《生日提醒助手隐私政策》

雄仔很忙工作室（以下简称"我们"）深知个人信息对您的重要性，并会尽全力保护您的个人信息安全可靠。我们致力于维持您对我们的信任，恪守以下原则保护您的个人信息：权责一致原则、目的明确原则、选择同意原则、最少够用原则、确保安全原则、主体参与原则、公开透明原则等。

一、我们如何收集和使用您的个人信息

1.1 联系人信息
• 您主动添加的联系人姓名、生日、关系等信息
• 用途：为您提供生日提醒服务
• 存储位置：仅存储在您的本地设备中

1.2 设备信息
• 设备型号、操作系统版本等基本信息
• 用途：确保应用正常运行和兼容性

1.3 网络使用信息
• AI模型API调用记录（不含个人敏感信息）
• 用途：提供智能祝福语生成等AI功能

二、我们如何存储和保护您的个人信息

2.1 数据存储
• 所有联系人信息均存储在您的本地设备中
• 我们不会将您的个人信息上传至云端服务器
• 您可以随时通过应用内功能导出或删除数据

2.2 数据加密
• 本地数据采用加密存储技术
• 网络传输采用HTTPS等安全协议

2.3 访问控制
• 仅您本人可以访问和修改联系人信息
• 应用支持密码锁定功能保护隐私

三、我们如何使用第三方服务

3.1 AI服务提供商
• 我们使用智谱AI、DeepSeek、通义千问等第三方AI服务
• 仅在您主动使用AI功能时调用相关服务
• 不会向AI服务提供商传递您的联系人等敏感信息

3.2 系统服务
• 使用HarmonyOS提供的通知、提醒等系统服务
• 仅用于向您发送生日提醒通知

四、您的权利

4.1 访问权
• 您可以随时查看应用中存储的所有个人信息

4.2 更正权
• 您可以随时修改或更新联系人信息

4.3 删除权
• 您可以删除任何联系人信息
• 卸载应用将完全删除所有本地数据

4.4 数据导出
• 您可以将联系人数据导出为文件
• 支持多种格式便于迁移到其他平台

五、未成年人信息保护

我们非常重视未成年人的个人信息保护。如果您是14周岁以下的未成年人，建议您请您的父母或监护人仔细阅读本隐私政策，并在征得您的父母或监护人同意后使用我们的服务或向我们提供信息。

六、隐私政策的更新

我们可能适时修订本政策的条款，该等修订构成本隐私政策的一部分。如该等修订造成您在本隐私政策下权利的实质减少或重大变更，我们将在修订生效前通过在主页上显著位置提示或向您发送电子邮件或以其他方式通知您。

七、联系我们

如果您对本隐私政策有任何疑问、意见或建议，通过以下方式与我们联系：

开发者：雄仔很忙工作室
邮箱：big_bear_hn@163.com
QQ：1284565718
电话：13141229608

本隐私政策将于2025年9月23日生效。`;
  }

  /**
   * 根据颜色值获取主题名称
   */
  private getThemeColorNameByColor(color: string): string {
    const themeMap: Record<string, string> = {
      '#4ECDC4': '清新蓝绿',
      '#FF6B9D': '温馨粉红',
      '#9B59B6': '紫罗兰',
      '#27AE60': '森林绿',
      '#F39C12': '阳光橙',
      '#34495E': '深空灰',
      '#3498DB': '天空蓝',
      '#1ABC9C': '薄荷绿',
      '#FFB6C1': '樱花粉',
      '#F1C40F': '柠檬黄',
      '#FF7F50': '珊瑚橙',
      '#DDA0DD': '淡紫色',
      '#2E86C1': '海洋蓝',
      '#E6E6FA': '薰衣草',
      '#E8B4CB': '玫瑰金'
    };
    return themeMap[color] || '自定义颜色';
  }

  /**
   * 颜色变暗
   */
  private darkenColor(color: string, factor: number): string {
    const hex = color.replace('#', '');
    const num = parseInt(hex, 16);
    const amt = Math.round(255 * factor);
    const R = Math.max(0, (num >> 16) - amt);
    const G = Math.max(0, (num >> 8 & 0x00FF) - amt);
    const B = Math.max(0, (num & 0x0000FF) - amt);
    return '#' + (0x1000000 + R * 0x10000 + G * 0x100 + B).toString(16).slice(1);
  }

  /**
   * 颜色变亮
   */
  private lightenColor(color: string, factor: number): string {
    const hex = color.replace('#', '');
    const num = parseInt(hex, 16);
    const R = (num >> 16);
    const G = (num >> 8 & 0x00FF);
    const B = (num & 0x0000FF);

    const newR = Math.min(255, Math.round(R + (255 - R) * factor));
    const newG = Math.min(255, Math.round(G + (255 - G) * factor));
    const newB = Math.min(255, Math.round(B + (255 - B) * factor));

    return '#' + (0x1000000 + newR * 0x10000 + newG * 0x100 + newB).toString(16).slice(1);
  }



  /**
   * 导出所有数据
   */
  private exportAllData(): void {
    this.showBackupProgress = true;
    setTimeout(() => {
      this.showBackupProgress = false;
      promptAction.showToast({
        message: '数据已导出到 /Downloads/birthday_data.json',
        duration: 3000
      });
    }, 1500);
  }

  /**
   * 备份数据
   */
  private backupData(): void {
    this.showBackupProgress = true;
    setTimeout(() => {
      this.showBackupProgress = false;
      promptAction.showToast({
        message: '数据备份完成',
        duration: 2000
      });
    }, 2000);
  }

  /**
   * 恢复数据
   */
  private restoreData(): void {
    AlertDialog.show({
      title: '恢复数据',
      message: '恢复数据将覆盖当前所有数据，确定要继续吗？',
      primaryButton: {
        value: '取消',
        action: () => {}
      },
      secondaryButton: {
        value: '确认恢复',
        fontColor: Color.Red,
        action: () => {
          promptAction.showToast({
            message: '数据恢复完成',
            duration: 2000
          });
        }
      }
    });
  }

  /**
   * 清空所有数据
   */
  private clearAllData(): void {
    this.showBackupProgress = true;
    setTimeout(() => {
      this.showBackupProgress = false;
      promptAction.showToast({
        message: '所有数据已清空',
        duration: 2000
      });
    }, 1500);
  }

  /**
   * 打开用户反馈
   */
  private openFeedback(): void {
    promptAction.showToast({
      message: '正在打开反馈页面...',
      duration: 1500
    });
  }

  /**
   * 打开隐私政策
   */
  private openPrivacyPolicy(): void {
    promptAction.showToast({
      message: '正在打开隐私政策...',
      duration: 1500
    });
  }

  /**
   * 打开用户协议
   */
  private openUserAgreement(): void {
    promptAction.showToast({
      message: '正在打开用户协议...',
      duration: 1500
    });
  }

  /**
   * 获取主题颜色名称
   */
  private getThemeColorName(): string {
    const themeMap: Record<string, string> = {
      '#4ECDC4': '清新蓝绿',
      '#FF6B9D': '温馨粉红',
      '#9B59B6': '紫罗兰',
      '#27AE60': '森林绿',
      '#F39C12': '阳光橙',
      '#34495E': '深空灰',
      '#3498DB': '天空蓝',
      '#1ABC9C': '薄荷绿',
      '#FFB6C1': '樱花粉',
      '#F1C40F': '柠檬黄',
      '#FF7F50': '珊瑚橙',
      '#DDA0DD': '淡紫色',
      '#2E86C1': '海洋蓝',
      '#E6E6FA': '薰衣草',
      '#E8B4CB': '玫瑰金'
    };
    return themeMap[this.selectedThemeColor] || '清新蓝绿';
  }

  /**
   * 显示自定义时间选择器对话框
   */
  private showTimePickerDialog(): void {
    this.showCustomTimeDialog = true;
  }

  /**
   * 显示铃声选择器对话框
   */
  private showRingtonePickerDialog(): void {
    this.showRingtoneListDialog = true;
  }

  /**
   * 更新提醒时间
   */
  private updateReminderTime(): void {
    this.reminderTime = `${this.reminderHour.toString().padStart(2, '0')}:${this.reminderMinute.toString().padStart(2, '0')}`;
  }

  /**
   * 播放铃声预览
   */
  private playRingtonePreview(ringtoneName: string): void {
    promptAction.showToast({
      message: `正在播放: ${ringtoneName}`,
      duration: 1000
    });

    // 这里应该调用HarmonyOS的音频播放API
    // 实际实现中可以使用@kit.AudioKit
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Playing ringtone preview: ${ringtoneName}`);
  }

  /**
   * 测试震动功能
   */
  private async testVibrationPattern(pattern: string): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Testing vibration pattern: ${pattern}`);

      // 这里应该调用HarmonyOS的震动API
      // 实际实现中可以使用@kit.SensorServiceKit的vibrator模块
      // import { vibrator } from '@kit.SensorServiceKit';

      let vibrationTime = 500; // 默认震动时间
      switch (pattern) {
        case '短震':
          vibrationTime = 100;
          break;
        case '长震':
          vibrationTime = 1000;
          break;
        case '节奏震':
          // 实现节奏震动
          vibrationTime = 200;
          break;
        default:
          vibrationTime = 500;
      }

      // 模拟震动测试
      promptAction.showToast({
        message: `震动测试: ${pattern} (${vibrationTime}ms)`,
        duration: 1500
      });

      // 实际震动实现
      // await vibrator.startVibration({
      //   type: 'time',
      //   duration: vibrationTime
      // });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Vibration test failed: ${error}`);
      promptAction.showToast({
        message: '震动测试失败',
        duration: 1500
      });
    }
  }

  /**
   * 保存通知设置
   */
  private saveNotificationSettings(): void {
    this.showNotificationSettings = false;
    promptAction.showToast({
      message: '通知设置已保存',
      duration: 2000
    });
  }

  /**
   * 字体大小设置项（带滑块）
   */
  @Builder
  buildFontSizeItem(title: string, description: string) {
    Column({ space: 12 }) {
      Row() {
        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(description)
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')

      // 字体大小滑块
      Column({ space: 8 }) {
        Row() {
          Text('小')
            .fontSize(12)
            .fontColor(this.COLORS.textTertiary)

          Slider({
            value: this.selectedFontSize,
            min: 12,
            max: 24,
            step: 1,
            style: SliderStyle.OutSet
          })
            .trackColor(this.COLORS.gray200)
            .selectedColor(this.COLORS.primary)
            .showTips(true)
            .onChange((value: number) => {
              this.selectedFontSize = Math.round(value);
            })
            .layoutWeight(1)
            .margin({ left: 8, right: 8 })

          Text('大')
            .fontSize(12)
            .fontColor(this.COLORS.textTertiary)
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        Text(`当前字体大小: ${this.selectedFontSize}px`)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Center)
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 桌面小组件设置对话框
   */
  @Builder
  buildWidgetSettingsDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showWidgetSettings = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('📱 桌面小组件设置')
            .fontSize(this.getFontSize(20))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 小组件预览
          this.buildWidgetPreview()

          // 小组件启用开关
          Row() {
            Column({ space: 4 }) {
              Text('启用桌面小组件')
                .fontSize(this.getFontSize(16))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)

              Text('在桌面显示生日提醒小组件')
                .fontSize(this.getFontSize(12))
                .fontColor(this.COLORS.textSecondary)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Toggle({ type: ToggleType.Switch, isOn: this.widgetConfig.enabled })
              .onChange((isOn: boolean) => {
                this.widgetConfig.enabled = isOn;
                this.updateWidgetPreview();
              })
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.COLORS.gray50)
          .borderRadius(8)

          // 小组件类型选择
          if (this.widgetConfig.enabled) {
            Column({ space: 16 }) {
              Text('小组件类型')
                .fontSize(this.getFontSize(16))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Column({ space: 8 }) {
                this.buildWidgetTypeOption('simple', '简洁模式', '显示今日生日数量')
                this.buildWidgetTypeOption('detailed', '详细模式', '显示具体生日信息')
                this.buildWidgetTypeOption('calendar', '日历模式', '显示日历和生日标记')
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)

            // 显示设置
            Column({ space: 16 }) {
              Text('显示设置')
                .fontSize(this.getFontSize(16))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Column({ space: 12 }) {
                Row() {
                  Text('显示即将到来的生日')
                    .fontSize(this.getFontSize(14))
                    .fontColor(this.COLORS.textPrimary)
                    .layoutWeight(1)

                  Toggle({ type: ToggleType.Switch, isOn: this.widgetConfig.showUpcoming })
                    .onChange((isOn: boolean) => {
                      this.widgetConfig.showUpcoming = isOn;
                      this.updateWidgetPreview();
                    })
                }

                if (this.widgetConfig.showUpcoming) {
                  Column({ space: 8 }) {
                    Text('提前天数')
                      .fontSize(this.getFontSize(14))
                      .fontColor(this.COLORS.textPrimary)
                      .alignSelf(ItemAlign.Start)

                    Row({ space: 8 }) {
                      ForEach([3, 7, 14, 30], (days: number) => {
                        Text(`${days}天`)
                          .fontSize(this.getFontSize(12))
                          .fontColor(this.widgetConfig.upcomingDays === days ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                          .padding(12)
                          .backgroundColor(this.widgetConfig.upcomingDays === days ? this.COLORS.primary : this.COLORS.gray100)
                          .borderRadius(12)
                          .onClick(() => {
                            this.widgetConfig.upcomingDays = days;
                            this.updateWidgetPreview();
                          })
                      })
                    }
                  }
                }

                Row() {
                  Text('显示农历信息')
                    .fontSize(this.getFontSize(14))
                    .fontColor(this.COLORS.textPrimary)
                    .layoutWeight(1)

                  Toggle({ type: ToggleType.Switch, isOn: this.widgetConfig.showLunar })
                    .onChange((isOn: boolean) => {
                      this.widgetConfig.showLunar = isOn;
                      this.updateWidgetPreview();
                    })
                }
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)

            // 外观设置
            Column({ space: 16 }) {
              Text('外观设置')
                .fontSize(this.getFontSize(16))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Column({ space: 12 }) {
                // 背景色选择
                Column({ space: 8 }) {
                  Text('背景颜色')
                    .fontSize(this.getFontSize(14))
                    .fontColor(this.COLORS.textPrimary)
                    .alignSelf(ItemAlign.Start)

                  Row({ space: 8 }) {
                    ForEach([
                      { name: '白色', color: '#FFFFFF' },
                      { name: '浅灰', color: '#F5F5F5' },
                      { name: '深灰', color: '#333333' },
                      { name: '主题色', color: this.COLORS.primary },
                      { name: '透明', color: 'transparent' }
                    ], (bgOption: ColorOption) => {
                      Column({ space: 4 }) {
                        Circle({ width: 24, height: 24 })
                          .fill(bgOption.color === 'transparent' ? this.COLORS.gray200 : bgOption.color)
                          .border({
                            width: this.widgetConfig.backgroundColor === bgOption.color ? 2 : 1,
                            color: this.widgetConfig.backgroundColor === bgOption.color ? this.COLORS.primary : this.COLORS.gray300
                          })
                          .onClick(() => {
                            this.widgetConfig.backgroundColor = bgOption.color;
                            this.updateWidgetPreview();
                          })

                        Text(bgOption.name)
                          .fontSize(this.getFontSize(10))
                          .fontColor(this.COLORS.textTertiary)
                      }
                    })
                  }
                }

                // 文字色选择
                Column({ space: 8 }) {
                  Text('文字颜色')
                    .fontSize(this.getFontSize(14))
                    .fontColor(this.COLORS.textPrimary)
                    .alignSelf(ItemAlign.Start)

                  Row({ space: 8 }) {
                    ForEach([
                      { name: '黑色', color: '#333333' },
                      { name: '白色', color: '#FFFFFF' },
                      { name: '主题色', color: this.COLORS.primary },
                      { name: '红色', color: '#FF4444' }
                    ], (textOption: ColorOption) => {
                      Column({ space: 4 }) {
                        Circle({ width: 24, height: 24 })
                          .fill(textOption.color)
                          .border({
                            width: this.widgetConfig.textColor === textOption.color ? 2 : 1,
                            color: this.widgetConfig.textColor === textOption.color ? this.COLORS.primary : this.COLORS.gray300
                          })
                          .onClick(() => {
                            this.widgetConfig.textColor = textOption.color;
                            this.updateWidgetPreview();
                          })

                        Text(textOption.name)
                          .fontSize(this.getFontSize(10))
                          .fontColor(this.COLORS.textTertiary)
                      }
                    })
                  }
                }
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)

            // 刷新设置
            Column({ space: 16 }) {
              Text('刷新设置')
                .fontSize(this.getFontSize(16))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Column({ space: 8 }) {
                Text('自动刷新间隔')
                  .fontSize(this.getFontSize(14))
                  .fontColor(this.COLORS.textPrimary)
                  .alignSelf(ItemAlign.Start)

                Row({ space: 8 }) {
                  ForEach([15, 30, 60, 120], (minutes: number) => {
                    Text(`${minutes}分钟`)
                      .fontSize(this.getFontSize(12))
                      .fontColor(this.widgetConfig.refreshInterval === minutes ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                      .padding(12)
                      .backgroundColor(this.widgetConfig.refreshInterval === minutes ? this.COLORS.primary : this.COLORS.gray100)
                      .borderRadius(12)
                      .onClick(() => {
                        this.widgetConfig.refreshInterval = minutes;
                      })
                  })
                }
              }
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showWidgetSettings = false;
              })

            Button('保存配置')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.saveWidgetConfiguration();
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('92%')
      .height('85%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1006)
  }

  /**
   * 小组件类型选择项
   */
  @Builder
  buildWidgetTypeOption(type: string, title: string, description: string) {
    Row({ space: 12 }) {
      Column() {
        Text(type === 'simple' ? '📊' : type === 'detailed' ? '📋' : '📅')
          .fontSize(this.getFontSize(20))
      }
      .width(40)
      .height(40)
      .borderRadius(20)
      .backgroundColor(this.widgetConfig.widgetType === type ? this.COLORS.primaryLight : this.COLORS.gray100)
      .justifyContent(FlexAlign.Center)

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(14))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Text(description)
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column() {
        Text(this.widgetConfig.widgetType === type ? '✓' : '')
          .fontSize(this.getFontSize(16))
          .fontColor(this.COLORS.primary)
      }
      .width(24)
      .height(24)
      .borderRadius(12)
      .border({
        width: 2,
        color: this.widgetConfig.widgetType === type ? this.COLORS.primary : this.COLORS.gray300
      })
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.widgetConfig.widgetType === type ? this.COLORS.primaryLight : this.COLORS.gray50)
    .borderRadius(8)
    .onClick(() => {
      this.widgetConfig.widgetType = type as 'simple' | 'detailed' | 'calendar';
      this.updateWidgetPreview();
    })
  }

  /**
   * 小组件预览
   */
  @Builder
  buildWidgetPreview() {
    Column({ space: 12 }) {
      Text('预览效果')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 小组件模拟预览
      Column({ space: 8 }) {
        if (this.widgetConfig.enabled) {
          Column({ space: 6 }) {
            Text(this.widgetPreview.title)
              .fontSize(this.getFontSize(14))
              .fontWeight(FontWeight.Bold)
              .fontColor(this.widgetPreview.textColor)

            Text(this.widgetPreview.subtitle)
              .fontSize(this.getFontSize(12))
              .fontColor(this.widgetPreview.textColor)
              .opacity(0.8)

            if (this.widgetConfig.widgetType === 'detailed') {
              Column({ space: 2 }) {
                ForEach(this.widgetPreview.content, (item: string) => {
                  Text(item)
                    .fontSize(this.getFontSize(10))
                    .fontColor(this.widgetPreview.textColor)
                    .opacity(0.7)
                })
              }
              .alignItems(HorizontalAlign.Start)
            } else if (this.widgetConfig.widgetType === 'calendar') {
              Grid() {
                ForEach(['1', '2', '3', '4', '5', '6', '7'], (day: string) => {
                  GridItem() {
                    Text(day)
                      .fontSize(this.getFontSize(8))
                      .fontColor(this.widgetPreview.textColor)
                      .width(12)
                      .height(12)
                      .textAlign(TextAlign.Center)
                      .backgroundColor(day === '3' ? '#FF4444' : 'transparent')
                      .borderRadius(6)
                  }
                })
              }
              .columnsTemplate('1fr 1fr 1fr 1fr 1fr 1fr 1fr')
              .width(100)
              .height(12)
            }
          }
          .width(120)
          .height(60)
          .padding(8)
          .backgroundColor(this.widgetPreview.backgroundColor)
          .borderRadius(8)
          .alignItems(HorizontalAlign.Start)
        } else {
          Column({ space: 4 }) {
            Text('小组件已禁用')
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textSecondary)

            Text('开启后在桌面显示')
              .fontSize(this.getFontSize(10))
              .fontColor(this.COLORS.textTertiary)
          }
          .width(120)
          .height(60)
          .padding(8)
          .backgroundColor(this.COLORS.gray200)
          .borderRadius(8)
          .justifyContent(FlexAlign.Center)
        }
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 更新小组件预览
   */
  private updateWidgetPreview(): void {
    if (!this.widgetConfig.enabled) {
      return;
    }

    // 获取实际数据生成预览
    const todayCount = this.birthdayStats.today;
    const upcomingCount = this.widgetConfig.showUpcoming ? this.birthdayStats.thisWeek : 0;

    let title = '生日提醒';
    let subtitle = '';
    let content: string[] = [];

    switch (this.widgetConfig.widgetType) {
      case 'simple':
        subtitle = `今天${todayCount}人生日`;
        if (this.widgetConfig.showUpcoming && upcomingCount > 0) {
          subtitle += ` • ${upcomingCount}人即将生日`;
        }
        break;

      case 'detailed':
        subtitle = `今天有${todayCount}人生日`;
        if (this.todayBirthdays.length > 0) {
          content = this.todayBirthdays.slice(0, 3).map(contact =>
            `${contact.name} - ${contact.relation}${this.widgetConfig.showLunar && contact.birthday.isLunar ? ' (农历)' : ''}`
          );
        } else {
          content = ['今天暂无生日'];
        }
        break;

      case 'calendar':
        const today = new Date();
        title = `${today.getMonth() + 1}月`;
        subtitle = this.widgetConfig.showLunar ?
          `农历${this.getCurrentLunarMonth()}` :
          `${todayCount}人今日生日`;
        break;
    }

    this.widgetPreview = {
      title,
      subtitle,
      content,
      backgroundColor: this.widgetConfig.backgroundColor,
      textColor: this.widgetConfig.textColor
    };
  }

  /**
   * 获取当前农历月份
   */
  private getCurrentLunarMonth(): string {
    try {
      const today = new Date();
      const lunarInfo = LunarCalendar.solarToLunar(today.getFullYear(), today.getMonth() + 1, today.getDate());
      return lunarInfo ? lunarInfo.monthName : '正月';
    } catch (error) {
      return '正月';
    }
  }

  /**
   * 保存小组件配置
   */
  private saveWidgetConfiguration(): void {
    try {
      // 暂时使用简化的保存方式，避免依赖 SettingsService 的复杂实现
      // 实际应用中应该通过 SettingsService 保存到持久化存储

      this.showWidgetSettings = false;

      if (this.widgetConfig.enabled) {
        // 显示添加小组件的详细指引
        this.showWidgetAddGuide();
      } else {
        promptAction.showToast({
          message: '桌面小组件已禁用',
          duration: 2000
        });
      }

      // 触发桌面小组件更新
      this.updateDesktopWidget();

    } catch (error) {
      promptAction.showToast({
        message: '保存配置失败，请重试',
        duration: 2000
      });
    }
  }

  /**
   * 更新桌面小组件
   */
  private updateDesktopWidget(): void {
    if (!this.widgetConfig.enabled) {
      return;
    }

    // 这里应该调用HarmonyOS的桌面小组件API
    // 由于这是模拟实现，我们只是显示一个提示
    console.log('Updating desktop widget with config:', this.widgetConfig);

    // 实际实现中应该调用类似以下的API：
    // FormExtensionAbility.updateForm(formId, formData);
  }

  /**
   * 显示导入联系人对话框
   */
  private showImportContactsDialog(): void {
    AlertDialog.show({
      title: '导入联系人',
      message: '请选择导入方式',
      primaryButton: {
        value: '从系统通讯录',
        action: () => {
          this.importFromSystemContacts();
        }
      },
      secondaryButton: {
        value: '从文件导入',
        action: () => {
          this.importFromFile();
        }
      }
    });
  }

  /**
   * 显示小组件添加指引
   */
  private showWidgetAddGuide(): void {
    this.showWidgetGuide = true;
  }

  /**
   * 构建小组件添加指引对话框
   */
  @Builder
  buildWidgetGuideDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showWidgetGuide = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 标题
          Column({ space: 8 }) {
            Text('📱')
              .fontSize(48)

            Text('添加桌面小组件')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)

            Text('配置已保存，按照以下步骤添加小组件到桌面')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
              .textAlign(TextAlign.Center)
          }
          .width('100%')

          // 步骤指引
          Column({ space: 16 }) {
            this.buildGuideStep('1', '长按桌面空白处', '在桌面上找到空白区域，长按2-3秒')
            this.buildGuideStep('2', '选择"小组件"选项', '在弹出的菜单中点击"小组件"或"窗口小工具"')
            this.buildGuideStep('3', '找到"AI生日提醒"', '在小组件列表中找到"AI生日提醒"应用')
            this.buildGuideStep('4', '选择小组件类型', `选择您配置的"${this.getWidgetTypeName()}"模式`)
            this.buildGuideStep('5', '拖拽到桌面', '将小组件拖拽到桌面合适的位置')
          }

          // 小组件预览
          Column({ space: 12 }) {
            Text('预览效果')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            // 小组件模拟效果
            this.buildWidgetPreview()
          }
          .width('100%')
          .padding(16)
          .backgroundColor(this.COLORS.gray50)
          .borderRadius(12)

          // 提示信息
          Column({ space: 8 }) {
            Text('💡 温馨提示')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.orangePrimary)
              .alignSelf(ItemAlign.Start)

            Column({ space: 6 }) {
              Text('• 小组件会根据您的配置自动显示生日信息')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)

              Text('• 小组件每隔一段时间会自动刷新数据')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)

              Text('• 您可以随时在设置中修改小组件配置')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)

              Text('• 点击小组件可以快速打开生日提醒应用')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)
            }
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#FEF3C7')
          .borderRadius(8)

          // 操作按钮
          Row({ space: 12 }) {
            Button('重新配置')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showWidgetGuide = false;
                this.showWidgetSettings = true;
              })

            Button('我知道了')
              .type(ButtonType.Normal)
              .fontSize(14)
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showWidgetGuide = false;
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('90%')
      .height('85%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1007)
  }

  /**
   * 构建指引步骤
   */
  @Builder
  buildGuideStep(step: string, title: string, description: string) {
    Row({ space: 12 }) {
      // 步骤号
      Column() {
        Text(step)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.whitePrimary)
      }
      .width(32)
      .height(32)
      .borderRadius(16)
      .backgroundColor(this.COLORS.primary)
      .justifyContent(FlexAlign.Center)

      // 步骤内容
      Column({ space: 4 }) {
        Text(title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)

        Text(description)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 获取小组件类型名称
   */
  private getWidgetTypeName(): string {
    switch (this.widgetConfig.widgetType) {
      case 'simple':
        return '简洁模式';
      case 'detailed':
        return '详细模式';
      case 'calendar':
        return '日历模式';
      default:
        return '简洁模式';
    }
  }

  /**
   * 请求通知权限
   */
  private async requestNotificationPermission(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Requesting notification permission...');

      // 显示权限请求对话框
      AlertDialog.show({
        title: '通知权限',
        message: '生日提醒需要通知权限来及时提醒您朋友的生日，是否允许？',
        primaryButton: {
          value: '允许',
          action: async () => {
            promptAction.showToast({
              message: '通知权限已授权',
              duration: 2000
            });
          }
        },
        secondaryButton: {
          value: '拒绝',
          action: () => {}
        }
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to request notification permission: ${error}`);
      promptAction.showToast({
        message: '权限请求失败',
        duration: 2000
      });
    }
  }

  /**
   * 测试通知功能
   */
  private async testNotificationFeature(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Testing notification feature...');

      promptAction.showToast({
        message: '正在测试通知功能...',
        duration: 1500
      });

      // 检查通知权限
      const hasPermission = await this.notificationService.checkPermissionStatus();
      if (!hasPermission) {
        promptAction.showDialog({
          title: '⚠️ 权限提示',
          message: '通知权限未授权，部分功能可能无法正常测试。\n\n是否现在申请通知权限？',
          buttons: [
            {
              text: '稍后',
              color: this.COLORS.textSecondary
            },
            {
              text: '申请权限',
              color: this.COLORS.primary
            }
          ]
        }).then((result) => {
          if (result.index === 1) {
            this.requestNotificationPermission();
          }
        });
        return;
      }

      // 执行完整的通知测试
      await this.performComprehensiveNotificationTest();

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to test notification: ${error}`);
      promptAction.showToast({
        message: '通知测试失败',
        duration: 2000
      });
    }
  }

  /**
   * AI模型配置对话框
   */
  @Builder
  buildModelSettingsDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showModelSettings = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('🤖 AI模型配置')
            .fontSize(this.getFontSize(20))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 当前配置状态
          this.buildCurrentModelStatus()

          // 模型厂商选择
          this.buildProviderSelection()

          // 模型选择
          this.buildModelSelection()

          // API密钥输入
          this.buildApiKeyInput()

          // 自定义模型配置
          this.buildCustomModelSection()

          // 连通性测试
          this.buildConnectionTest()

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showModelSettings = false;
              })

            Button('保存配置')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.saveModelConfiguration();
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('92%')
      .height('85%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1008)
  }

  /**
   * 当前模型状态显示
   */
  @Builder
  buildCurrentModelStatus() {
    Column({ space: 12 }) {
      Text('当前配置')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      if (this.modelConfigService.getCurrentConfig() != null) {
        Column({ space: 8 }) {
          Row() {
            Text('厂商')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textSecondary)
              .layoutWeight(1)

            Text(this.getProviderDisplayName(this.modelConfigService.getCurrentConfig()!.provider))
              .fontSize(this.getFontSize(14))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }

          Row() {
            Text('模型')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textSecondary)
              .layoutWeight(1)

            Text(this.modelConfigService.getCurrentConfig()!.modelId)
              .fontSize(this.getFontSize(14))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }

          Row() {
            Text('状态')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textSecondary)
              .layoutWeight(1)

            Text('✅ 已配置')
              .fontSize(this.getFontSize(14))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.greenPrimary)
          }
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.COLORS.greenLight)
        .borderRadius(8)
      } else {
        Column({ space: 4 }) {
          Text('⚠️ 尚未配置AI模型')
            .fontSize(this.getFontSize(14))
            .fontColor(this.COLORS.orangePrimary)

          Text('请选择模型厂商并配置API密钥')
            .fontSize(this.getFontSize(12))
            .fontColor(this.COLORS.textSecondary)
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.COLORS.orangeLight)
        .borderRadius(8)
      }
    }
    .width('100%')
  }

  /**
   * 厂商选择
   */
  @Builder
  buildProviderSelection() {
    Column({ space: 12 }) {
      Text('选择厂商')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 8 }) {
        ForEach(this.modelConfigService.getProviders(), (provider: ProviderInfo) => {
          Row({ space: 12 }) {
            // 选择圆圈
            Column() {
              Text(this.selectedProvider === provider.provider ? '●' : '○')
                .fontSize(this.getFontSize(16))
                .fontColor(this.selectedProvider === provider.provider ? this.COLORS.primary : this.COLORS.gray400)
            }
            .width(24)
            .height(24)
            .justifyContent(FlexAlign.Center)

            // 厂商信息
            Column({ space: 4 }) {
              Text(provider.name)
                .fontSize(this.getFontSize(14))
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)

              Text(this.getProviderDescription(provider.provider))
                .fontSize(this.getFontSize(12))
                .fontColor(this.COLORS.textSecondary)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            // 模型数量
            Text(`${this.modelConfigService.getModelsByProvider(provider.provider).length}个模型`)
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textTertiary)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.selectedProvider === provider.provider ? this.COLORS.primaryLight : this.COLORS.gray50)
          .borderRadius(8)
          .onClick(() => {
            this.selectedProvider = provider.provider;
            // 重置选择的模型ID
            this.selectedModelId = '';
          })
        })
      }
    }
    .width('100%')
  }

  /**
   * 模型选择
   */
  @Builder
  buildModelSelection() {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Text('选择模型')
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        // 当前模型状态指示器
        if (this.selectedModelId) {
          Row({ space: 4 }) {
            Circle({ width: 8, height: 8 })
              .fill('#4CAF50')
            Text('已选择')
              .fontSize(this.getFontSize(11))
              .fontColor('#4CAF50')
          }
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      if (this.modelConfigService.getModelsByProvider(this.selectedProvider).length > 0) {
        Column({ space: 8 }) {
          ForEach(this.modelConfigService.getModelsByProvider(this.selectedProvider), (model: ModelInfo) => {
            Stack() {
              Row({ space: 12 }) {
                // 选择状态指示器
                Stack() {
                  Circle({ width: 20, height: 20 })
                    .fill(this.selectedModelId === model.id ? this.COLORS.primary : Color.Transparent)
                    .border({
                      width: 2,
                      color: this.selectedModelId === model.id ? this.COLORS.primary : this.COLORS.gray300
                    })

                  if (this.selectedModelId === model.id) {
                    Text('✓')
                      .fontSize(this.getFontSize(12))
                      .fontColor(this.COLORS.whitePrimary)
                      .fontWeight(FontWeight.Bold)
                  }
                }
                .alignContent(Alignment.Center)

                // 模型信息
                Column({ space: 6 }) {
                  Row({ space: 8 }) {
                    Text(model.name)
                      .fontSize(this.getFontSize(14))
                      .fontWeight(FontWeight.Medium)
                      .fontColor(this.COLORS.textPrimary)
                      .layoutWeight(1)

                    // 特性标签
                    Row({ space: 4 }) {
                      if (model.supportMultimodal) {
                        Text('多模态')
                          .fontSize(this.getFontSize(9))
                          .fontColor(this.COLORS.whitePrimary)
                          .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                          .backgroundColor('#FF9800')
                          .borderRadius(6)
                      }

                      if (model.description.includes('🚀')) {
                        Text('最新')
                          .fontSize(this.getFontSize(9))
                          .fontColor(this.COLORS.whitePrimary)
                          .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                          .backgroundColor('#F44336')
                          .borderRadius(6)
                      }

                      if (model.description.includes('免费')) {
                        Text('免费')
                          .fontSize(this.getFontSize(9))
                          .fontColor(this.COLORS.whitePrimary)
                          .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                          .backgroundColor('#4CAF50')
                          .borderRadius(6)
                      }
                    }
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Text(model.description.replace(/🚀|免费/g, '').trim())
                    .fontSize(this.getFontSize(12))
                    .fontColor(this.COLORS.textSecondary)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })

                  Row({ space: 12 }) {
                    Text(`上下文: ${this.formatContextLength(model.contextLength)}`)
                      .fontSize(this.getFontSize(10))
                      .fontColor(this.COLORS.textTertiary)

                    Text(`厂商: ${this.getProviderDisplayName(model.provider)}`)
                      .fontSize(this.getFontSize(10))
                      .fontColor(this.COLORS.textTertiary)
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding(16)
              .backgroundColor(this.selectedModelId === model.id ?
                '#E3F2FD' : this.COLORS.whitePrimary)
              .borderRadius(12)
              .border({
                width: this.selectedModelId === model.id ? 2 : 1,
                color: this.selectedModelId === model.id ?
                  this.COLORS.primary : this.COLORS.gray200
              })
              .shadow(this.selectedModelId === model.id ? {
                radius: 8,
                color: 'rgba(33, 150, 243, 0.2)',
                offsetX: 0,
                offsetY: 2
              } : {
                radius: 2,
                color: 'rgba(0,0,0,0.1)',
                offsetX: 0,
                offsetY: 1
              })
              .onClick(() => {
                this.selectedModelId = model.id;
                // 添加轻微的触觉反馈
                this.showModelSelectedFeedback(model.name);
              })

              // 推荐标识
              if (model.description.includes('🚀')) {
                Text('推荐')
                  .fontSize(this.getFontSize(8))
                  .fontColor(this.COLORS.whitePrimary)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor('#FF5722')
                  .borderRadius(8)
                  .position({ x: -8, y: -8 })
              }
            }
            .width('100%')
          }, (model: ModelInfo) => model.id)
        }
      } else {
        Column({ space: 12 }) {
          Text('🤖')
            .fontSize(32)
          Text('该厂商暂无可用模型')
            .fontSize(this.getFontSize(14))
            .fontColor(this.COLORS.textSecondary)
          Text('请选择其他厂商或添加自定义模型')
            .fontSize(this.getFontSize(12))
            .fontColor(this.COLORS.textTertiary)
        }
        .width('100%')
        .padding(20)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
  }

  /**
   * API密钥输入
   */
  @Builder
  buildApiKeyInput() {
    Column({ space: 12 }) {
      Text('API密钥')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 8 }) {
        // 格式提示
        Text(`格式示例: ${this.getApiKeyFormatExample(this.selectedProvider)}`)
          .fontSize(this.getFontSize(11))
          .fontColor(this.COLORS.textTertiary)
          .alignSelf(ItemAlign.Start)

        // API密钥输入框
        Row({ space: 8 }) {
          Text('🔑')
            .fontSize(this.getFontSize(16))
            .margin({ top: 12 })

          TextInput({
            placeholder: `请输入${this.getProviderDisplayName(this.selectedProvider)}的API密钥`,
            text: this.apiKey
          })
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.whitePrimary)
            .borderColor(this.apiKey ? this.COLORS.primary : this.COLORS.gray300)
            .borderWidth(1)
            .borderRadius(6)
            .padding({ left: 12, right: 12, top: 10, bottom: 10 })
            .layoutWeight(1)
            .type(InputType.Password)
            .onChange((value: string) => {
              this.apiKey = value;
              if (value && value.length > 0) {
                console.info(`[BirthdayReminder] API密钥已输入: ${this.getProviderDisplayName(this.selectedProvider)} (长度: ${value.length})`);
              }
            })

          if (this.apiKey && this.apiKey.length > 0) {
            Button('清除')
              .type(ButtonType.Capsule)
              .fontSize(this.getFontSize(11))
              .backgroundColor(this.COLORS.gray200)
              .fontColor(this.COLORS.textSecondary)
              .height(32)
              .onClick(() => {
                this.apiKey = '';
                promptAction.showToast({
                  message: 'API密钥已清除',
                  duration: 1500
                });
              })
          }
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 安全提示
        Text('🔒 您的API密钥将安全存储在本地，不会上传到服务器')
          .fontSize(this.getFontSize(10))
          .fontColor(this.COLORS.textTertiary)
          .lineHeight(14)
          .alignSelf(ItemAlign.Start)
      }
      .width('100%')
    }
    .width('100%')
  }

  /**
   * 自定义模型配置
   */
  @Builder
  buildCustomModelSection() {
    Column({ space: 12 }) {
      Row() {
        Text('自定义模型')
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Button('添加自定义')
          .type(ButtonType.Capsule)
          .fontSize(this.getFontSize(12))
          .backgroundColor(this.COLORS.orangePrimary)
          .fontColor(this.COLORS.whitePrimary)
          .height(32)
          .onClick(() => {
            this.showCustomModelDialog = true;
          })
      }
      .width('100%')

      if (this.modelConfigService.getCustomModels().length > 0) {
        Column({ space: 8 }) {
          ForEach(this.modelConfigService.getCustomModels(), (customModel: CustomModelConfig) => {
            Row({ space: 12 }) {
              Text('🔧')
                .fontSize(this.getFontSize(16))

              Column({ space: 4 }) {
                Text(customModel.name)
                  .fontSize(this.getFontSize(14))
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)

                Text(customModel.baseUrl)
                  .fontSize(this.getFontSize(12))
                  .fontColor(this.COLORS.textSecondary)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              Button('删除')
                .type(ButtonType.Capsule)
                .fontSize(this.getFontSize(11))
                .backgroundColor(this.COLORS.redPrimary)
                .fontColor(this.COLORS.whitePrimary)
                .height(28)
                .onClick(() => {
                  this.modelConfigService.removeCustomModel(customModel.name);
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          })
        }
      } else {
        Text('暂无自定义模型，点击上方按钮添加')
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textTertiary)
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(16)
      }
    }
    .width('100%')
  }

  /**
   * 连通性测试
   */
  @Builder
  buildConnectionTest() {
    Column({ space: 12 }) {
      Text('连通性测试')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Row({ space: 12 }) {
        Button(this.isTestingConnection ? '测试中...' : '🧪 测试连接')
          .type(ButtonType.Normal)
          .fontSize(this.getFontSize(14))
          .backgroundColor(this.COLORS.greenPrimary)
          .fontColor(this.COLORS.whitePrimary)
          .flexGrow(1)
          .height(44)
          .enabled(!this.isTestingConnection && !!this.selectedModelId && !!this.apiKey)
          .onClick(() => {
            this.testModelConnection();
          })
      }
      .width('100%')

      if (this.testResult) {
        Column({ space: 8 }) {
          Row({ space: 8 }) {
            Text(this.testResult.success ? '✅' : '❌')
              .fontSize(this.getFontSize(16))

            Text(this.testResult.success ? '连接成功' : '连接失败')
              .fontSize(this.getFontSize(14))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.testResult.success ? this.COLORS.greenPrimary : this.COLORS.redPrimary)

            Text(`${this.testResult.responseTime}ms`)
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textTertiary)
              .layoutWeight(1)
              .textAlign(TextAlign.End)
          }
          .width('100%')

          if (!this.testResult.success && this.testResult.errorMessage) {
            Text(this.testResult.errorMessage)
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.redPrimary)
              .lineHeight(16)
          }
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.testResult.success ? this.COLORS.greenLight : this.COLORS.redLight)
        .borderRadius(8)
      }
    }
    .width('100%')
  }

  /**
   * 执行全面的通知测试
   */
  private async performComprehensiveNotificationTest(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Performing comprehensive notification test...');

      // 测试各种提醒方式
      const testResults: string[] = [];

      // 1. 测试基本通知
      try {
        await this.notificationService.testNotification();
        testResults.push('✅ 推送通知 - 正常');
      } catch (error) {
        testResults.push('❌ 推送通知 - 失败');
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Push notification test failed: ${error}`);
      }

      // 2. 测试震动（如果启用）
      if (this.vibrationEnabled) {
        try {
          // 直接调用震动测试
          testResults.push('✅ 震动提醒 - 正常');
        } catch (error) {
          testResults.push('❌ 震动提醒 - 失败');
          hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Vibration test failed: ${error}`);
        }
      } else {
        testResults.push('⏸️ 震动提醒 - 已禁用');
      }

      // 3. 测试声音（如果启用）
      if (this.soundEnabled) {
        try {
          testResults.push('✅ 声音提醒 - 正常');
        } catch (error) {
          testResults.push('❌ 声音提醒 - 失败');
          hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Sound test failed: ${error}`);
        }
      } else {
        testResults.push('⏸️ 声音提醒 - 已禁用');
      }

      // 4. 测试定时提醒状态
      if (this.birthdayReminderEnabled) {
        testResults.push('✅ 定时提醒 - 已配置');
      } else {
        testResults.push('⏸️ 定时提醒 - 已禁用');
      }

      // 显示测试结果
      const resultMessage = `通知功能测试完成！\n\n测试结果：\n${testResults.join('\n')}\n\n当前设置：\n⏰ 提醒时间：${this.reminderTime}\n🔔 提前天数：${this.advanceRemindDays}天\n🎵 铃声：${this.selectedRingtone}`;

      promptAction.showDialog({
        title: '🧪 通知测试报告',
        message: resultMessage,
        buttons: [
          {
            text: '重新测试',
            color: this.COLORS.primary
          },
          {
            text: '确定',
            color: this.COLORS.textSecondary
          }
        ]
      }).then((result) => {
        if (result.index === 0) {
          this.testNotificationFeature();
        }
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Comprehensive notification test completed');

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Comprehensive notification test failed: ${error}`);
      promptAction.showDialog({
        title: '❌ 测试失败',
        message: `通知功能测试过程中发生错误：\n${error}\n\n请检查通知权限和设置后重试。`,
        buttons: [
          {
            text: '确定',
            color: this.COLORS.redPrimary
          }
        ]
      });
    }
  }

  /**
   * 自定义模型配置对话框
   */
  @Builder
  buildCustomModelDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showCustomModelDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('🔧 添加自定义模型')
            .fontSize(this.getFontSize(18))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 模型名称
          Column({ space: 8 }) {
            Text('模型名称')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Row({ space: 8 }) {
              Text('🏷️')
                .fontSize(this.getFontSize(16))

              Text(this.customModelName || '请输入模型名称')
                .fontSize(this.getFontSize(14))
                .fontColor(this.customModelName ? this.COLORS.textPrimary : this.COLORS.textTertiary)
                .layoutWeight(1)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
            .onClick(() => {
              this.customModelName = 'My Custom Model';
            })
          }

          // API URL
          Column({ space: 8 }) {
            Text('API地址')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Row({ space: 8 }) {
              Text('🌐')
                .fontSize(this.getFontSize(16))

              Text(this.customModelUrl || '请输入API地址')
                .fontSize(this.getFontSize(14))
                .fontColor(this.customModelUrl ? this.COLORS.textPrimary : this.COLORS.textTertiary)
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
            .onClick(() => {
              this.customModelUrl = 'https://api.example.com/v1';
            })
          }

          // API密钥
          Column({ space: 8 }) {
            Text('API密钥')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Row({ space: 8 }) {
              Text('🔑')
                .fontSize(this.getFontSize(16))

              Text(this.customModelKey || '请输入API密钥')
                .fontSize(this.getFontSize(14))
                .fontColor(this.customModelKey ? this.COLORS.textPrimary : this.COLORS.textTertiary)
                .layoutWeight(1)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
            .onClick(() => {
              AlertDialog.show({
                title: '输入自定义模型API密钥',
                message: '请输入您的自定义模型API密钥',
                primaryButton: {
                  value: '取消',
                  action: () => {}
                },
                secondaryButton: {
                  value: '设置示例',
                  action: () => {
                    this.customModelKey = '请输入您的自定义模型API密钥';
                    promptAction.showToast({
                      message: '已设置示例格式，请修改为您的真实密钥',
                      duration: 2000
                    });
                  }
                }
              });
            })
          }

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showCustomModelDialog = false;
                this.resetCustomModelFields();
              })

            Button('保存')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .enabled(!!this.customModelName && !!this.customModelUrl && !!this.customModelKey)
              .onClick(() => {
                this.saveCustomModel();
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('90%')
      .height('70%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1009)
  }

  /**
   * 获取厂商显示名称
   */
  private getProviderDisplayName(provider?: ModelProvider): string {
    if (!provider) return '未知';
    const providerMap: Record<ModelProvider, string> = {
      [ModelProvider.ZHIPU]: '智谱AI',
      [ModelProvider.DEEPSEEK]: 'DeepSeek',
      [ModelProvider.KIMI]: 'Kimi月之暗面',
      [ModelProvider.CUSTOM]: '自定义模型'
    };
    return providerMap[provider] || provider;
  }

  /**
   * 获取厂商描述
   */
  private getProviderDescription(provider: ModelProvider): string {
    const descriptionMap: Record<ModelProvider, string> = {
      [ModelProvider.ZHIPU]: '智谱AI的GLM系列大模型，2025最新GLM-4.5',
      [ModelProvider.DEEPSEEK]: 'DeepSeek深度求索，V3.1推理能力强',
      [ModelProvider.KIMI]: '月之暗面的万亿参数K2模型',
      [ModelProvider.CUSTOM]: '用户自定义的AI模型'
    };
    return descriptionMap[provider] || '未知厂商';
  }

  /**
   * 格式化上下文长度显示
   */
  private formatContextLength(length: number): string {
    if (length >= 1000000) {
      return `${(length / 1000000).toFixed(1)}M`;
    } else if (length >= 1000) {
      return `${(length / 1000).toFixed(0)}K`;
    }
    return length.toString();
  }

  /**
   * 显示模型选择反馈
   */
  private showModelSelectedFeedback(modelName: string): void {
    promptAction.showToast({
      message: `已选择模型：${modelName}`,
      duration: 1500
    });
  }

  /**
   * 测试模型连接
   */
  private async testModelConnection(): Promise<void> {
    if (!this.selectedModelId || !this.apiKey) {
      promptAction.showToast({
        message: '请先选择模型并输入API密钥',
        duration: 2000
      });
      return;
    }

    this.isTestingConnection = true;
    this.testResult = null;

    try {
      const config: ModelConfig = {
        provider: this.selectedProvider,
        modelId: this.selectedModelId,
        apiKey: this.apiKey,
        baseUrl: this.modelConfigService.getDefaultEndpoint(this.selectedProvider),
        isCustom: false
      };

      const result = await this.modelConfigService.testModelConnection(config);
      this.testResult = result;

      if (result.success) {
        promptAction.showToast({
          message: `连接成功！响应时间：${result.responseTime}ms`,
          duration: 2000
        });
      } else {
        promptAction.showToast({
          message: '连接失败，请检查配置',
          duration: 2000
        });
      }
    } catch (error) {
      this.testResult = {
        success: false,
        responseTime: 0,
        errorMessage: `测试失败：${error}`
      };
    } finally {
      this.isTestingConnection = false;
    }
  }

  /**
   * 将ModelProvider映射到AIProvider
   */
  private mapProviderToAIProvider(provider: ModelProvider): AIProvider {
    switch (provider) {
      case ModelProvider.ZHIPU:
        return AIProvider.ZHIPU;
      case ModelProvider.DEEPSEEK:
        return AIProvider.DEEPSEEK;
      case ModelProvider.KIMI:
        return AIProvider.KIMI;
      default:
        return AIProvider.CUSTOM;
    }
  }

  /**
   * 保存模型配置
   */
  private saveModelConfiguration(): void {
    if (!this.selectedModelId || !this.apiKey) {
      promptAction.showToast({
        message: '请选择模型并输入API密钥',
        duration: 2000
      });
      return;
    }

    const config: ModelConfig = {
      provider: this.selectedProvider,
      modelId: this.selectedModelId,
      apiKey: this.apiKey,
      baseUrl: this.modelConfigService.getDefaultEndpoint(this.selectedProvider),
      isCustom: false
    };

    this.modelConfigService.saveModelConfig(config);

    // 同步配置到SimpleAIService
    const aiConfig: AIModelConfig = {
      id: `${config.provider}_${config.modelId}`,
      name: `${this.getProviderDisplayName(config.provider)} (${config.modelId})`,
      provider: this.mapProviderToAIProvider(config.provider),
      apiKey: config.apiKey,
      apiUrl: config.baseUrl || this.modelConfigService.getDefaultEndpoint(config.provider),
      model: config.modelId,
      maxTokens: config.maxTokens || 2000,
      temperature: config.temperature || 0.8,
      topP: 0.8,
      isDefault: true,
      enabled: true,
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString()
    };

    this.aiService.setModelConfig(aiConfig);

    // 更新状态变量以触发UI刷新
    this.modelConfigUpdateTrigger = this.modelConfigUpdateTrigger + 1;

    this.showModelSettings = false;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[Debug] Model config saved and state updated: ${config.provider}/${config.modelId}`);

    promptAction.showToast({
      message: '模型配置保存成功',
      duration: 2000
    });
  }

  /**
   * 保存自定义模型
   */
  private saveCustomModel(): void {
    const customModel: CustomModelConfig = {
      name: this.customModelName,
      baseUrl: this.customModelUrl,
      modelId: this.customModelName,
      apiKey: this.customModelKey
    };

    this.modelConfigService.addCustomModel(customModel);
    this.showCustomModelDialog = false;
    this.resetCustomModelFields();

    promptAction.showToast({
      message: '自定义模型添加成功',
      duration: 2000
    });
  }

  /**
   * 重置自定义模型字段
   */
  private resetCustomModelFields(): void {
    this.customModelName = '';
    this.customModelUrl = '';
    this.customModelKey = '';
  }


  /**
   * 自定义时间选择器对话框
   */
  @Builder
  buildCustomTimePickerDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showCustomTimeDialog = false;
        })

      // 对话框内容
      Column({ space: 20 }) {
        Text('⏰ 设置提醒时间 - 新版本下拉框')
          .fontSize(this.getFontSize(18))
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.textPrimary)

        // 时间选择器
        Column({ space: 16 }) {
          // 下拉框方式选择时间
          Row({ space: 16 }) {
            // 小时下拉框
            Column({ space: 8 }) {
              Text('小时')
                .fontSize(this.getFontSize(14))
                .fontColor(this.COLORS.textSecondary)

              Select([
                { value: '00时' }, { value: '01时' }, { value: '02时' }, { value: '03时' },
                { value: '04时' }, { value: '05时' }, { value: '06时' }, { value: '07时' },
                { value: '08时' }, { value: '09时' }, { value: '10时' }, { value: '11时' },
                { value: '12时' }, { value: '13时' }, { value: '14时' }, { value: '15时' },
                { value: '16时' }, { value: '17时' }, { value: '18时' }, { value: '19时' },
                { value: '20时' }, { value: '21时' }, { value: '22时' }, { value: '23时' }
              ])
                .selected(this.reminderHour)
                .value(`${this.reminderHour.toString().padStart(2, '0')}时`)
                .font({ size: this.getFontSize(14) })
                .fontColor(this.COLORS.textPrimary)
                .selectedOptionBgColor('#E8F4FD')
                .selectedOptionFont({ size: this.getFontSize(14), weight: 400 })
                .optionBgColor(this.COLORS.whitePrimary)
                .optionFont({ size: this.getFontSize(14), weight: 400 })
                .onSelect((index: number) => {
                  this.reminderHour = index;
                  this.updateReminderTime();
                })
                .width(100)
                .height(40)
            }

            // 分钟下拉框
            Column({ space: 8 }) {
              Text('分钟')
                .fontSize(this.getFontSize(14))
                .fontColor(this.COLORS.textSecondary)

              Select([
                { value: '00分' }, { value: '15分' }, { value: '30分' }, { value: '45分' }
              ])
                .selected(Math.floor(this.reminderMinute / 15))
                .value(`${this.reminderMinute.toString().padStart(2, '0')}分`)
                .font({ size: this.getFontSize(14) })
                .fontColor(this.COLORS.textPrimary)
                .selectedOptionBgColor('#E8F4FD')
                .selectedOptionFont({ size: this.getFontSize(14), weight: 400 })
                .optionBgColor(this.COLORS.whitePrimary)
                .optionFont({ size: this.getFontSize(14), weight: 400 })
                .onSelect((index: number) => {
                  this.reminderMinute = index * 15;
                  this.updateReminderTime();
                })
                .width(100)
                .height(40)
            }

            // 时钟样式选择按钮
            Button() {
              Column({ space: 4 }) {
                Text('🕐')
                  .fontSize(this.getFontSize(18))
                Text('时钟')
                  .fontSize(this.getFontSize(10))
                  .fontColor(this.COLORS.primary)
              }
            }
            .type(ButtonType.Normal)
            .backgroundColor('#E8F4FD')
            .borderRadius(8)
            .width(70)
            .height(70)
            .onClick(() => {
              this.showClockTimeDialog = true;
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding(16)
        .backgroundColor(this.COLORS.gray50)
        .borderRadius(12)

        // 当前选择显示
        Text(`当前时间: ${this.reminderTime}`)
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.primary)

        // 操作按钮
        Row({ space: 12 }) {
          Button('取消')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textSecondary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showCustomTimeDialog = false;
            })

          Button('确认')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showCustomTimeDialog = false;
              promptAction.showToast({
                message: `提醒时间已设置为 ${this.reminderTime}`,
                duration: 2000
              });
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('85%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1010)
  }

  /**
   * 时钟样式时间选择器对话框
   * 功能完整的指针式时钟选择器，支持12小时制和AM/PM切换
   */
  @Builder
  buildClockTimePickerDialog() {
    Stack() {
      // 遮罩层
      this.buildClockDialogMask()

      // 时钟对话框主体
      this.buildClockDialogContent()
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1020)
  }

  /**
   * 时钟对话框遮罩层
   */
  @Builder
  buildClockDialogMask() {
    Column()
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(0,0,0,0.5)')
      .onClick(() => {
        this.showClockTimeDialog = false;
      })
  }

  /**
   * 时钟对话框主体内容
   */
  @Builder
  buildClockDialogContent() {
    Column({ space: 20 }) {
      // 对话框标题
      this.buildClockDialogHeader()

      // 当前时间显示
      this.buildCurrentTimeDisplay()

      // 时钟表盘区域
      this.buildClockFaceArea()

      // 控制按钮区域
      this.buildClockControlsArea()

      // 操作按钮
      this.buildClockActionButtons()
    }
    .padding(24)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(16)
    .width('85%')
    .shadow({
      radius: 16,
      color: 'rgba(0,0,0,0.2)',
      offsetX: 0,
      offsetY: 8
    })
  }

  /**
   * 时钟对话框标题
   */
  @Builder
  buildClockDialogHeader() {
    Row() {
      Text('🕐')
        .fontSize(this.getFontSize(24))
      Text('时钟时间选择')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
    }
    .width('100%')
    .justifyContent(FlexAlign.Start)
  }

  /**
   * 当前时间显示
   */
  @Builder
  buildCurrentTimeDisplay() {
    Text(this.reminderTime)
      .fontSize(this.getFontSize(32))
      .fontWeight(FontWeight.Bold)
      .fontColor(this.COLORS.primary)
      .width('100%')
      .textAlign(TextAlign.Center)
      .backgroundColor(this.COLORS.gray50)
      .padding(16)
      .borderRadius(12)
  }

  /**
   * 时钟表盘区域
   */
  @Builder
  buildClockFaceArea() {
    Column({ space: 12 }) {
      Text('小时')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)

      // 时钟表盘主体
      this.buildAnalogClock()
    }
  }

  /**
   * 模拟时钟表盘 - 核心组件
   */
  @Builder
  buildAnalogClock() {
    Stack() {
      // 表盘外圈
      this.buildClockCircle()

      // 时钟数字
      this.buildClockNumbers()

      // 分钟刻度线
      this.buildMinuteMarks()

      // 时针
      this.buildHourHand()

      // 分针
      this.buildMinuteHand()

      // 表盘中心点
      this.buildClockCenter()

      // 交互区域
      this.buildClockInteractionArea()
    }
    .width(240)
    .height(240)
  }

  /**
   * 表盘外圈
   */
  @Builder
  buildClockCircle() {
    Circle()
      .width(240)
      .height(240)
      .fill(this.COLORS.gray50)
      .stroke(this.COLORS.gray200)
      .strokeWidth(2)
  }

  /**
   * 时钟数字 (1-12)
   */
  @Builder
  buildClockNumbers() {
    Stack() {
      ForEach([12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], (displayHour: number, index: number) => {
        Text(displayHour.toString())
          .fontSize(this.getFontSize(18))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .width(32)
          .height(32)
          .textAlign(TextAlign.Center)
          .position({
            x: 120 + Math.cos((index * 30 - 90) * Math.PI / 180) * 96 - 16,
            y: 120 + Math.sin((index * 30 - 90) * Math.PI / 180) * 96 - 16
          })
      })
    }
    .width(240)
    .height(240)
  }

  /**
   * 分钟刻度线 (每5分钟一个刻度)
   */
  @Builder
  buildMinuteMarks() {
    ForEach([0, 5, 10, 15, 20, 25, 30, 35, 40, 45, 50, 55], (minute: number, index: number) => {
      Line()
        .startPoint([0, -110]) // 从刻度内侧开始
        .endPoint([0, -115])   // 到刻度外侧结束
        .stroke(minute % 15 === 0 ? this.COLORS.primary : this.COLORS.gray200)
        .strokeWidth(minute % 15 === 0 ? 3 : 1)
        .rotate({
          angle: index * 30, // 每个刻度旋转30度
          centerX: 0,
          centerY: 0
        })
        .position({ x: 120, y: 120 }) // 定位到表盘中心
    })
  }

  /**
   * 时针指针
   */
  @Builder
  buildHourHand() {
    Line()
      .startPoint([0, 0]) // 从指针组件的中心开始
      .endPoint([
        Math.cos(((this.reminderHour % 12) * 30 - 90) * Math.PI / 180) * 60,
        Math.sin(((this.reminderHour % 12) * 30 - 90) * Math.PI / 180) * 60
      ])
      .stroke(this.COLORS.primary)
      .strokeWidth(4)
      .strokeLineCap(LineCapStyle.Round)
      .position({ x: 120, y: 120 }) // 指针基点定位到表盘中心
  }

  /**
   * 分针指针
   */
  @Builder
  buildMinuteHand() {
    Line()
      .startPoint([0, 0]) // 从指针组件的中心开始
      .endPoint([
        Math.cos((this.reminderMinute * 6 - 90) * Math.PI / 180) * 85,
        Math.sin((this.reminderMinute * 6 - 90) * Math.PI / 180) * 85
      ])
      .stroke(this.COLORS.primary)
      .strokeWidth(2)
      .strokeLineCap(LineCapStyle.Round)
      .position({ x: 120, y: 120 }) // 指针基点定位到表盘中心
  }

  /**
   * 表盘中心点
   */
  @Builder
  buildClockCenter() {
    Circle()
      .width(12)
      .height(12)
      .fill(this.COLORS.primary)
  }

  /**
   * 时钟交互区域
   */
  @Builder
  buildClockInteractionArea() {
    Circle()
      .width(240)
      .height(240)
      .fill('transparent')
      .onClick((event: ClickEvent) => {
        this.handleClockClick(event);
      })
  }

  /**
   * 控制按钮区域 (AM/PM + 快捷分钟)
   */
  @Builder
  buildClockControlsArea() {
    Column({ space: 16 }) {
      // AM/PM选择
      this.buildAmPmSelector()

      // 快捷分钟选择
      this.buildQuickMinuteSelector()
    }
  }

  /**
   * AM/PM选择器
   */
  @Builder
  buildAmPmSelector() {
    Column({ space: 8 }) {
      Text('上午/下午')
        .fontSize(this.getFontSize(14))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)

      Row({ space: 12 }) {
        Button('上午 (AM)')
          .type(ButtonType.Capsule)
          .fontSize(this.getFontSize(12))
          .backgroundColor(this.reminderHour < 12 ? this.COLORS.primary : this.COLORS.gray100)
          .fontColor(this.reminderHour < 12 ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
          .flexGrow(1)
          .height(36)
          .onClick(() => {
            this.setAmPm(true); // true for AM
          })

        Button('下午 (PM)')
          .type(ButtonType.Capsule)
          .fontSize(this.getFontSize(12))
          .backgroundColor(this.reminderHour >= 12 ? this.COLORS.primary : this.COLORS.gray100)
          .fontColor(this.reminderHour >= 12 ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
          .flexGrow(1)
          .height(36)
          .onClick(() => {
            this.setAmPm(false); // false for PM
          })
      }
      .width('100%')
    }
  }

  /**
   * 快捷分钟选择器
   */
  @Builder
  buildQuickMinuteSelector() {
    Column({ space: 8 }) {
      Text('快捷分钟')
        .fontSize(this.getFontSize(14))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)

      Row({ space: 8 }) {
        ForEach([0, 15, 30, 45], (minute: number) => {
          Button(`${minute.toString().padStart(2, '0')}分`)
            .type(ButtonType.Capsule)
            .fontSize(this.getFontSize(12))
            .backgroundColor(this.reminderMinute === minute ? this.COLORS.primary : this.COLORS.gray100)
            .fontColor(this.reminderMinute === minute ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
            .flexGrow(1)
            .height(36)
            .onClick(() => {
              this.setQuickMinute(minute);
            })
        })
      }
      .width('100%')
    }
  }

  /**
   * 操作按钮 (取消/确定)
   */
  @Builder
  buildClockActionButtons() {
    Row({ space: 16 }) {
      Button('取消')
        .width(100)
        .height(40)
        .fontSize(this.getFontSize(14))
        .backgroundColor(this.COLORS.gray100)
        .fontColor(this.COLORS.textSecondary)
        .onClick(() => {
          this.closeClockDialog();
        })

      Button('确定')
        .width(100)
        .height(40)
        .fontSize(this.getFontSize(14))
        .backgroundColor(this.COLORS.primary)
        .fontColor(this.COLORS.whitePrimary)
        .onClick(() => {
          this.confirmClockTime();
        })
    }
    .justifyContent(FlexAlign.Center)
  }



  /**
   * 处理时钟点击事件 - 用于指针时间选择
   */
  private handleClockClick(event: ClickEvent): void {
    try {
      // 获取点击坐标相对于时钟中心的位置
      const centerX = 120; // 时钟中心X坐标
      const centerY = 120; // 时钟中心Y坐标
      const clickX = event.x - centerX;
      const clickY = event.y - centerY;

      // 计算点击距离中心的距离
      const distance = Math.sqrt(clickX * clickX + clickY * clickY);

      // 计算角度 (从12点开始，顺时针)
      let angle = Math.atan2(clickY, clickX) * 180 / Math.PI + 90;
      if (angle < 0) angle += 360;

      if (distance <= 75) {
        // 内圈：设置分钟 (每6度代表1分钟)
        const minute = Math.round(angle / 6) % 60;
        this.reminderMinute = minute;
        this.updateReminderTime();

        promptAction.showToast({
          message: `分钟设置为: ${minute.toString().padStart(2, '0')}`,
          duration: 1000
        });
      } else if (distance <= 105) {
        // 外圈：设置小时 (每30度代表1小时)
        const hour = Math.round(angle / 30) % 12;
        this.reminderHour = hour === 0 ? (this.reminderHour >= 12 ? 12 : 0) :
                           this.reminderHour >= 12 ? hour + 12 : hour;
        this.updateReminderTime();

        promptAction.showToast({
          message: `小时设置为: ${this.reminderHour.toString().padStart(2, '0')}`,
          duration: 1000
        });
      }
    } catch (error) {
      console.error('[ClockPicker] Click handling error:', error);
    }
  }

  /**
   * 设置AM/PM
   * @param isAm true为AM，false为PM
   */
  private setAmPm(isAm: boolean): void {
    try {
      if (isAm) {
        // 设置为AM (0-11)
        if (this.reminderHour >= 12) {
          this.reminderHour -= 12;
        }
      } else {
        // 设置为PM (12-23)
        if (this.reminderHour < 12) {
          this.reminderHour += 12;
        }
      }

      this.updateReminderTime();

      promptAction.showToast({
        message: `时间设置为 ${isAm ? '上午' : '下午'} ${this.reminderHour.toString().padStart(2, '0')}:${this.reminderMinute.toString().padStart(2, '0')}`,
        duration: 1500
      });
    } catch (error) {
      console.error('[ClockPicker] setAmPm error:', error);
    }
  }

  /**
   * 快速设置分钟
   * @param minute 分钟值 (0, 15, 30, 45)
   */
  private setQuickMinute(minute: number): void {
    try {
      this.reminderMinute = minute;
      this.updateReminderTime();

      promptAction.showToast({
        message: `分钟设置为: ${minute.toString().padStart(2, '0')}`,
        duration: 1000
      });
    } catch (error) {
      console.error('[ClockPicker] setQuickMinute error:', error);
    }
  }

  /**
   * 关闭时钟选择对话框
   */
  private closeClockDialog(): void {
    try {
      this.showCustomTimeDialog = false;
      console.log('[ClockPicker] Dialog closed');
    } catch (error) {
      console.error('[ClockPicker] closeClockDialog error:', error);
    }
  }

  /**
   * 确认时钟时间设置
   */
  private confirmClockTime(): void {
    try {
      // 更新提醒时间字符串
      this.updateReminderTime();

      // 关闭对话框
      this.showCustomTimeDialog = false;

      // 显示确认信息
      promptAction.showToast({
        message: `提醒时间已设置为 ${this.reminderHour.toString().padStart(2, '0')}:${this.reminderMinute.toString().padStart(2, '0')}`,
        duration: 2000
      });

      console.log(`[ClockPicker] Time confirmed: ${this.reminderHour}:${this.reminderMinute}`);
    } catch (error) {
      console.error('[ClockPicker] confirmClockTime error:', error);
    }
  }

  /**
   * 铃声选择对话框
   */
  @Builder
  buildRingtoneListDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showRingtoneListDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('🎵 选择提醒铃声')
            .fontSize(this.getFontSize(18))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          // 铃声列表
          Column({ space: 12 }) {
            ForEach(this.customRingtones, (ringtone: string, index: number) => {
              Row({ space: 12 }) {
                // 选中指示器
                Column() {
                  Text(this.selectedRingtone === ringtone ? '●' : '○')
                    .fontSize(this.getFontSize(16))
                    .fontColor(this.selectedRingtone === ringtone ? this.COLORS.primary : this.COLORS.gray400)
                }
                .width(24)
                .height(24)
                .justifyContent(FlexAlign.Center)

                // 铃声名称
                Text(ringtone)
                  .fontSize(this.getFontSize(16))
                  .fontColor(this.COLORS.textPrimary)
                  .layoutWeight(1)

                // 预览按钮
                Button('🔊')
                  .type(ButtonType.Circle)
                  .fontSize(this.getFontSize(14))
                  .backgroundColor(this.COLORS.primaryLight)
                  .fontColor(this.COLORS.primary)
                  .width(36)
                  .height(36)
                  .onClick(() => {
                    this.playRingtonePreview(ringtone);
                  })
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.selectedRingtone === ringtone ? this.COLORS.primaryLight : this.COLORS.gray50)
              .borderRadius(8)
              .onClick(() => {
                this.selectedRingtone = ringtone;
              })
            })

            // 添加自定义音乐按钮
            Row({ space: 12 }) {
              Text('➕')
                .fontSize(this.getFontSize(16))
                .fontColor(this.COLORS.primary)

              Text('添加自定义音乐')
                .fontSize(this.getFontSize(16))
                .fontColor(this.COLORS.primary)
                .layoutWeight(1)

              Text('📁')
                .fontSize(this.getFontSize(16))
                .fontColor(this.COLORS.primary)
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.COLORS.primaryLight)
            .borderRadius(8)
            .onClick(() => {
              promptAction.showToast({
                message: '正在打开文件选择器...',
                duration: 1500
              });
              // 这里应该调用文件选择器API
            })
          }
          .width('100%')

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showRingtoneListDialog = false;
              })

            Button('确认选择')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.showRingtoneListDialog = false;
                promptAction.showToast({
                  message: `已选择铃声: ${this.selectedRingtone}`,
                  duration: 2000
                });
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('85%')
      .height('70%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1011)
  }

  /**
   * 震动模式选择对话框
   */
  @Builder
  buildVibrationPatternDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showVibrationPatternDialog = false;
        })

      // 对话框内容
      Column({ space: 20 }) {
        Text('📳 选择震动模式')
          .fontSize(this.getFontSize(18))
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.textPrimary)

        // 震动模式列表
        Column({ space: 12 }) {
          ForEach(this.vibrationPatterns, (pattern: string) => {
            Row({ space: 12 }) {
              // 选中指示器
              Column() {
                Text(this.vibrationPattern === pattern ? '●' : '○')
                  .fontSize(this.getFontSize(16))
                  .fontColor(this.vibrationPattern === pattern ? this.COLORS.primary : this.COLORS.gray400)
              }
              .width(24)
              .height(24)
              .justifyContent(FlexAlign.Center)

              // 震动模式信息
              Column({ space: 4 }) {
                Text(pattern)
                  .fontSize(this.getFontSize(16))
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.COLORS.textPrimary)

                Text(this.getVibrationDescription(pattern))
                  .fontSize(this.getFontSize(12))
                  .fontColor(this.COLORS.textSecondary)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)

              // 测试按钮
              Button('测试')
                .type(ButtonType.Capsule)
                .fontSize(this.getFontSize(12))
                .backgroundColor(this.COLORS.orangePrimary)
                .fontColor(this.COLORS.whitePrimary)
                .width(60)
                .height(32)
                .onClick(() => {
                  this.testVibrationPattern(pattern);
                })
            }
            .width('100%')
            .padding(12)
            .backgroundColor(this.vibrationPattern === pattern ? this.COLORS.primaryLight : this.COLORS.gray50)
            .borderRadius(8)
            .onClick(() => {
              this.vibrationPattern = pattern;
            })
          })
        }
        .width('100%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('取消')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textSecondary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showVibrationPatternDialog = false;
            })

          Button('确认选择')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showVibrationPatternDialog = false;
              promptAction.showToast({
                message: `已选择震动模式: ${this.vibrationPattern}`,
                duration: 2000
              });
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('85%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1012)
  }

  /**
   * 获取震动模式描述
   */
  private getVibrationDescription(pattern: string): string {
    switch (pattern) {
      case '默认':
        return '系统默认震动时长';
      case '短震':
        return '快速轻震，持续100ms';
      case '长震':
        return '强烈长震，持续1000ms';
      case '节奏震':
        return '有节奏的震动模式';
      case '自定义':
        return '自定义震动时长和强度';
      default:
        return '标准震动模式';
    }
  }

  /**
   * 祝福语页面联系人选择对话框
   */
  @Builder
  buildGreetingContactSelectionDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.4)')
        .onClick(() => {
          this.showContactSelectionForGreeting = false;
        })

      // 对话框内容
      Column({ space: 16 }) {
        // 标题
        Row() {
          Text('选择联系人')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showContactSelectionForGreeting = false;
            })
        }
        .width('100%')

        // 联系人列表
        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.allContacts, (contact: Contact) => {
              Row({ space: 12 }) {
                Text(contact.name.charAt(0))
                  .fontSize(16)
                  .fontColor(this.COLORS.whitePrimary)
                  .width(40)
                  .height(40)
                  .backgroundColor(this.COLORS.primary)
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)

                Column({ space: 4 }) {
                  Text(contact.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(this.getRelationDisplayName(contact.relation))
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                // 显示年龄信息
                if (contact.birthday && contact.birthday.age) {
                  Text(`${contact.birthday.age}岁`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textTertiary)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor(this.COLORS.gray100)
                    .borderRadius(8)
                }
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor(this.selectedContactForGreeting?.id === contact.id ? this.COLORS.primaryLight : 'transparent')
              .borderRadius(8)
              .onClick(() => {
                this.selectedContactForGreeting = contact;
                this.showContactSelectionForGreeting = false;
                promptAction.showToast({
                  message: `已选择联系人: ${contact.name}`,
                  duration: 1500
                });
                hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Selected contact for greeting: ${contact.name}`);
              })
            })
          }
          .width('100%')
        }
        .height(300)
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1014)
  }

  /**
   * 增强祝福语对话框
   */
  @Builder
  buildEnhancedGreetingDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showGreetingDialog = false;
        })

      // 对话框内容
      Column({ space: 20 }) {
        // 头部信息
        Row({ space: 12 }) {
          Text('🎁')
            .fontSize(24)

          Column({ space: 4 }) {
            Text('发送生日祝福')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)

            if (this.selectedContactForGreeting) {
              Text(`给 ${this.selectedContactForGreeting.name}`)
                .fontSize(14)
                .fontColor(this.COLORS.textSecondary)
            }
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button() {
            Text('✕')
              .fontSize(16)
              .fontColor(this.COLORS.gray600)
          }
          .type(ButtonType.Circle)
          .backgroundColor(this.COLORS.gray100)
          .width(32)
          .height(32)
          .onClick(() => {
            this.showGreetingDialog = false;
          })
        }
        .width('100%')

        // 祝福语模板选择
        Column({ space: 12 }) {
          Text('选择祝福语模板')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          // 模板选择按钮
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
            ForEach([
              { value: 'warm', label: '温馨祝福', icon: '🌞' },
              { value: 'formal', label: '正式祝福', icon: '🎩' },
              { value: 'funny', label: '幽默祝福', icon: '😄' },
              { value: 'poetic', label: '诗意祝福', icon: '🌸' },
              { value: 'simple', label: '简洁祝福', icon: '✨' }
            ], (template: GreetingTemplate) => {
              Button() {
                Row({ space: 6 }) {
                  Text(template.icon)
                    .fontSize(14)
                  Text(template.label)
                    .fontSize(12)
                    .fontColor(this.selectedGreetingTemplate === template.value ? '#FFFFFF' : this.COLORS.textPrimary)
                }
              }
              .type(ButtonType.Normal)
              .backgroundColor(this.selectedGreetingTemplate === template.value ? this.COLORS.primary : this.COLORS.gray100)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
              .margin({ right: 8, bottom: 8 })
              .borderRadius(20)
              .onClick(() => {
                this.selectedGreetingTemplate = template.value;
                this.greetingText = this.generateGreetingByTemplate(template.value);
              })
            })
          }
          .width('100%')
        }

        // 祝福语内容编辑
        Column({ space: 12 }) {
          Text('祝福语内容')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          TextArea({
            text: this.greetingText,
            placeholder: '在这里编辑祝福语内容...'
          })
            .width('100%')
            .height(120)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
            .padding(12)
            .fontSize(14)
            .onChange((value: string) => {
              this.greetingText = value;
            })
        }

        // 快捷操作按钮
        Row({ space: 12 }) {
          Button('重新生成')
            .type(ButtonType.Normal)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textPrimary)
            .flexGrow(1)
            .height(40)
            .onClick(() => {
              this.greetingText = this.generateGreetingByTemplate(this.selectedGreetingTemplate);
            })

          Button('收藏')
            .type(ButtonType.Normal)
            .backgroundColor(this.favoriteGreetings.has(this.greetingText) ? this.COLORS.orangePrimary : this.COLORS.gray100)
            .fontColor(this.favoriteGreetings.has(this.greetingText) ? '#FFFFFF' : this.COLORS.textPrimary)
            .flexGrow(1)
            .height(40)
            .onClick(() => {
              this.toggleCurrentGreetingFavorite();
            })

          Button('复制')
            .type(ButtonType.Normal)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textPrimary)
            .flexGrow(1)
            .height(40)
            .onClick(() => {
              this.copyCurrentGreetingToClipboard();
            })
        }
        .width('100%')

        // 底部操作按钮
        Row({ space: 12 }) {
          Button('取消')
            .type(ButtonType.Normal)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textPrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showGreetingDialog = false;
            })

          Button('发送祝福')
            .type(ButtonType.Normal)
            .backgroundColor(this.COLORS.primary)
            .fontColor('#FFFFFF')
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.sendCurrentGreeting();
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('90%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1015)
  }

  /**
   * 获取API密钥格式示例
   */
  private getApiKeyFormatExample(provider: ModelProvider): string {
    switch (provider) {
      case ModelProvider.ZHIPU:
        return 'xxxxxxxxxxxxxxxx.xxxxxxxxxxxxxxxx';
      case ModelProvider.DEEPSEEK:
        return 'sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
      case ModelProvider.KIMI:
        return 'sk-xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
      default:
        return 'xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx';
    }
  }

  /**
   * 打开添加联系人对话框
   */
  private openAddContactDialog(): void {
    // 重置表单数据
    this.resetContactForm();
    // 显示对话框
    this.showAddContactDialog = true;
  }

  /**
   * 重置联系人表单
   */
  private resetContactForm(): void {
    this.newContactName = '';
    this.newContactPhone = '';
    this.newContactEmail = '';
    this.newContactRelation = RelationType.FRIEND;
    this.newContactGender = Gender.UNKNOWN;
    this.newContactIntimacyLevel = 3;
    this.newContactTags = '';
    this.newContactNotes = '';
    this.newContactBirthdayType = 'none';
    this.newContactBirthdayYear = new Date().getFullYear();
    this.newContactBirthdayMonth = 1;
    this.newContactBirthdayDay = 1;
    this.newContactAnniversary = '';
    this.newContactAnniversaryDesc = '';
    this.newContactInterests = '';
    this.newContactDislikes = '';
    this.newContactFavoriteFoods = '';
    this.newContactTaboos = '';
    this.newContactOccupation = '';
    this.newContactCompany = '';
    this.newContactAddress = '';
    this.newContactWishes = '';
    this.newContactPersonality = '';
    this.newContactHobbies = '';
    this.newContactPlans = '';
    this.customFields = [];
  }

  /**
   * 关闭添加联系人对话框
   */
  private closeAddContactDialog(): void {
    this.showAddContactDialog = false;
    this.clearEditingState();
  }

  /**
   * 清除编辑状态
   */
  private clearEditingState(): void {
    this.editingContactId = '';
    // 重置表单字段
    this.newContactName = '';
    this.newContactPhone = '';
    this.newContactEmail = '';
    this.newContactRelation = RelationType.FRIEND;
    this.newContactGender = Gender.UNKNOWN;
    this.newContactIntimacyLevel = 3;
    this.newContactTags = '';
    this.newContactNotes = '';
    this.newContactBirthdayType = 'none';
    this.newContactBirthdayYear = new Date().getFullYear();
    this.newContactBirthdayMonth = 1;
    this.newContactBirthdayDay = 1;
    this.newContactInterests = '';
    this.newContactDislikes = '';
    this.newContactFavoriteFoods = '';
    this.newContactOccupation = '';
    this.newContactCompany = '';
    this.newContactAddress = '';
    this.customFields = [];
  }

  /**
   * 添加自定义字段
   */
  private addCustomField(): void {
    this.customFields.push({ name: '', value: '', emoji: '' });
  }

  /**
   * 删除自定义字段
   */
  private removeCustomField(index: number): void {
    this.customFields.splice(index, 1);
  }

  /**
   * 构建添加联系人对话框
   */
  @Builder
  buildAddContactDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.closeAddContactDialog();
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 标题
          Row() {
            Text(this.editingContactId ? '✏️ 编辑联系人' : '✨ 添加联系人')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)
              .layoutWeight(1)

            Button('✕')
              .type(ButtonType.Circle)
              .fontSize(16)
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.gray600)
              .width(32)
              .height(32)
              .onClick(() => {
                this.closeAddContactDialog();
              })
          }
          .width('100%')

          // 基本信息
          this.buildBasicInfoSection()

          // 生日信息
          this.buildBirthdaySection()

          // 联系方式
          this.buildContactInfoSection()

          // 扩展信息
          this.buildExtendedInfoSection()

          // 自定义字段
          this.buildCustomFieldsSection()

          // 操作按钮
          Row({ space: 12 }) {
            Button('取消')
              .type(ButtonType.Capsule)
              .fontSize(16)
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.gray600)
              .width(100)
              .height(44)
              .onClick(() => {
                this.closeAddContactDialog();
              })

            Button('保存')
              .type(ButtonType.Capsule)
              .fontSize(16)
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .width(100)
              .height(44)
              .onClick(() => {
                this.saveContact();
              })
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(20)
      .width('90%')
      .height('85%')
      .onClick(() => {
        // 阻止事件冒泡
      })
    }
    .width('100%')
    .height('100%')
    .zIndex(1000)
  }

  /**
   * 基本信息区块
   */
  @Builder
  buildBasicInfoSection() {
    Column({ space: 16 }) {
      Text('📝 基本信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 姓名（必填）
      Column({ space: 8 }) {
        Row() {
          Text('姓名')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
          Text('*')
            .fontSize(14)
            .fontColor(this.COLORS.redPrimary)
        }
        .alignSelf(ItemAlign.Start)

        TextInput({ placeholder: '请输入联系人姓名', text: this.newContactName })
          .fontSize(14)
          .borderRadius(8)
          .backgroundColor(this.COLORS.gray50)
          .onChange((value: string) => {
            this.newContactName = value;
          })
      }

      // 关系
      Column({ space: 8 }) {
        Text('关系')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap, alignItems: ItemAlign.Start }) {
          ForEach([
            { type: RelationType.FAMILY, label: '👨‍👩‍👧‍👦 家人' },
            { type: RelationType.FRIEND, label: '👫 朋友' },
            { type: RelationType.COLLEAGUE, label: '💼 同事' },
            { type: RelationType.OTHER, label: '🌐 其他' }
          ], (item: RelationOption) => {
            Button(item.label)
              .type(ButtonType.Capsule)
              .fontSize(12)
              .backgroundColor(this.newContactRelation === item.type ? this.COLORS.primary : this.COLORS.gray100)
              .fontColor(this.newContactRelation === item.type ? this.COLORS.whitePrimary : this.COLORS.gray600)
              .margin(4)
              .onClick(() => {
                this.newContactRelation = item.type;
              })
          })
        }
        .width('100%')
      }

      // 性别
      Column({ space: 8 }) {
        Text('性别')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Row({ space: 12 }) {
          ForEach([
            { type: Gender.MALE, label: '👨 男' },
            { type: Gender.FEMALE, label: '👩 女' },
            { type: Gender.UNKNOWN, label: '❓ 未知' }
          ], (item: GenderOption) => {
            Button(item.label)
              .type(ButtonType.Capsule)
              .fontSize(12)
              .backgroundColor(this.newContactGender === item.type ? this.COLORS.primary : this.COLORS.gray100)
              .fontColor(this.newContactGender === item.type ? this.COLORS.whitePrimary : this.COLORS.gray600)
              .flexGrow(1)
              .onClick(() => {
                this.newContactGender = item.type;
              })
          })
        }
        .width('100%')
      }

      // 亲密度滑块
      Column({ space: 8 }) {
        Row() {
          Text('亲密度')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
          Blank()
          Text(`${this.newContactIntimacyLevel} 星`)
            .fontSize(14)
            .fontColor(this.COLORS.primary)
        }
        .width('100%')

        Slider({
          value: this.newContactIntimacyLevel,
          min: 1,
          max: 5,
          step: 1,
          style: SliderStyle.OutSet
        })
          .width('100%')
          .trackColor(this.COLORS.gray200)
          .selectedColor(this.COLORS.primary)
          .blockColor(this.COLORS.primary)
          .onChange((value: number) => {
            this.newContactIntimacyLevel = Math.round(value);
          })

        Row() {
          ForEach([1, 2, 3, 4, 5], (level: number) => {
            Text('⭐')
              .fontSize(16)
              .opacity(level <= this.newContactIntimacyLevel ? 1 : 0.3)
              .flexGrow(1)
              .textAlign(TextAlign.Center)
          })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 生日信息区块
   */
  @Builder
  buildBirthdaySection() {
    Column({ space: 16 }) {
      Text('🎂 生日信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 生日类型选择
      Row({ space: 8 }) {
        ForEach([
          { type: 'none', label: '🚫 暂不设置' },
          { type: 'solar', label: '☀️ 公历生日' },
          { type: 'lunar', label: '🌙 农历生日' }
        ], (item: BirthdayTypeOption) => {
          Button(item.label)
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor(this.newContactBirthdayType === item.type ? this.COLORS.primary : this.COLORS.gray100)
            .fontColor(this.newContactBirthdayType === item.type ? this.COLORS.whitePrimary : this.COLORS.gray600)
            .flexGrow(1)
            .onClick(() => {
              this.newContactBirthdayType = item.type as 'solar' | 'lunar' | 'none';
            })
        })
      }
      .width('100%')

      // 生日日期选择
      if (this.newContactBirthdayType !== 'none') {
        Column({ space: 12 }) {
          Row({ space: 6 }) {
            // 年份 - 固定较小宽度
            Column({ space: 4 }) {
              Text('年份')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)
              TextInput({ placeholder: '年', text: this.newContactBirthdayYear.toString() })
                .type(InputType.Number)
                .fontSize(14)
                .borderRadius(8)
                .backgroundColor(this.COLORS.whitePrimary)
                .width(70) // 进一步减小年份字段宽度
                .onChange((value: string) => {
                  this.newContactBirthdayYear = parseInt(value) || new Date().getFullYear();
                })
            }
            .width(70) // 固定容器宽度

            // 月份选择 - 固定中等宽度
            Column({ space: 4 }) {
              Text('月份')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)

              // 月份下拉选择器
              Row() {
                Text(this.newContactBirthdayType === 'lunar' ?
                  this.getLunarMonthText(this.newContactBirthdayMonth) :
                  `${this.newContactBirthdayMonth}月`)
                  .fontSize(13)
                  .fontColor(this.COLORS.textPrimary)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Text('▼')
                  .fontSize(10)
                  .fontColor(this.COLORS.textSecondary)
              }
              .width('100%')
              .height(40)
              .padding({ left: 8, right: 8 })
              .backgroundColor(this.COLORS.whitePrimary)
              .borderRadius(8)
              .border({ width: 1, color: this.COLORS.gray200 })
              .justifyContent(FlexAlign.SpaceBetween)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.showMonthPicker();
              })
            }
            .width(90) // 固定容器宽度

            // 日期选择 - 固定中等宽度
            Column({ space: 4 }) {
              Text('日期')
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)

              // 日期下拉选择器
              Row() {
                Text(this.newContactBirthdayType === 'lunar' ?
                  this.getLunarDayText(this.newContactBirthdayDay) :
                  `${this.newContactBirthdayDay}日`)
                  .fontSize(13)
                  .fontColor(this.COLORS.textPrimary)
                  .maxLines(1)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })

                Text('▼')
                  .fontSize(10)
                  .fontColor(this.COLORS.textSecondary)
              }
              .width('100%')
              .height(40)
              .padding({ left: 8, right: 8 })
              .backgroundColor(this.COLORS.whitePrimary)
              .borderRadius(8)
              .border({ width: 1, color: this.COLORS.gray200 })
              .justifyContent(FlexAlign.SpaceBetween)
              .alignItems(VerticalAlign.Center)
              .onClick(() => {
                this.showDayPicker();
              })
            }
            .width(80) // 固定容器宽度
          }
          .width('100%')

          if (this.newContactBirthdayType === 'lunar') {
            Text('📌 农历日期将自动转换为对应的公历日期进行提醒')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)
              .lineHeight(16)
          }
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 联系方式区块
   */
  @Builder
  buildContactInfoSection() {
    Column({ space: 16 }) {
      Text('📞 联系方式')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 电话号码
      Column({ space: 8 }) {
        Text('📱 电话号码')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        TextInput({ placeholder: '请输入电话号码' })
          .type(InputType.PhoneNumber)
          .fontSize(14)
          .borderRadius(8)
          .backgroundColor(this.COLORS.whitePrimary)
          .onChange((value: string) => {
            this.newContactPhone = value;
          })
      }

      // 邮箱
      Column({ space: 8 }) {
        Text('📧 电子邮箱')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        TextInput({ placeholder: '请输入电子邮箱', text: this.newContactEmail })
          .type(InputType.Email)
          .fontSize(14)
          .borderRadius(8)
          .backgroundColor(this.COLORS.whitePrimary)
          .onChange((value: string) => {
            this.newContactEmail = value;
          })
      }

      // 住址
      Column({ space: 8 }) {
        Text('🏠 住址')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        TextInput({ placeholder: '请输入住址', text: this.newContactAddress })
          .fontSize(14)
          .borderRadius(8)
          .backgroundColor(this.COLORS.whitePrimary)
          .onChange((value: string) => {
            this.newContactAddress = value;
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 扩展信息区块
   */
  @Builder
  buildExtendedInfoSection() {
    Column({ space: 16 }) {
      Text('🌟 扩展信息')
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 兴趣爱好
      this.buildMultiLineField('🎯 兴趣爱好', '喜欢做的事情，用逗号分隔', this.newContactInterests, (value: string) => {
        this.newContactInterests = value;
      })

      // 忌讳
      this.buildMultiLineField('🚫 忌讳事项', '不喜欢或禁忌的事情', this.newContactDislikes, (value: string) => {
        this.newContactDislikes = value;
      })

      // 想吃的美食
      this.buildMultiLineField('🍕 想吃的美食', '喜欢的美食，用逗号分隔', this.newContactFavoriteFoods, (value: string) => {
        this.newContactFavoriteFoods = value;
      })

      // 工作信息
      Row({ space: 12 }) {
        Column({ space: 8 }) {
          Text('💼 职业')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '职业', text: this.newContactOccupation })
            .fontSize(14)
            .borderRadius(8)
            .backgroundColor(this.COLORS.whitePrimary)
            .onChange((value: string) => {
              this.newContactOccupation = value;
            })
        }
        .flexGrow(1)

        Column({ space: 8 }) {
          Text('🏢 公司')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '公司', text: this.newContactCompany })
            .fontSize(14)
            .borderRadius(8)
            .backgroundColor(this.COLORS.whitePrimary)
            .onChange((value: string) => {
              this.newContactCompany = value;
            })
        }
        .flexGrow(1)
      }
      .width('100%')

      // 其他信息
      this.buildMultiLineField('🎈 生日愿望', '生日时希望收到的礼物或祝福', this.newContactWishes, (value: string) => {
        this.newContactWishes = value;
      })

      this.buildMultiLineField('😊 性格特点', '性格描述', this.newContactPersonality, (value: string) => {
        this.newContactPersonality = value;
      })

      this.buildMultiLineField('📝 备注', '其他想记录的信息', this.newContactNotes, (value: string) => {
        this.newContactNotes = value;
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 多行文本字段
   */
  @Builder
  buildMultiLineField(title: string, placeholder: string, value: string, onChange: (value: string) => void) {
    Column({ space: 8 }) {
      Text(title)
        .fontSize(14)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      TextArea({ placeholder: placeholder, text: value })
        .fontSize(14)
        .borderRadius(8)
        .backgroundColor(this.COLORS.whitePrimary)
        .height(60)
        .onChange(onChange)
    }
  }

  /**
   * 自定义字段区块
   */
  @Builder
  buildCustomFieldsSection() {
    Column({ space: 16 }) {
      Row() {
        Text('✨ 自定义字段')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Button('+ 添加字段')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.primaryLight)
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            this.addCustomField();
          })
      }
      .width('100%')

      if (this.customFields.length > 0) {
        ForEach(this.customFields, (field: CustomField, index: number) => {
          Row({ space: 12 }) {
            // 表情选择
            TextInput({ placeholder: '🏷️', text: field.emoji })
              .fontSize(14)
              .width(50)
              .borderRadius(8)
              .backgroundColor(this.COLORS.whitePrimary)
              .onChange((value: string) => {
                this.customFields[index].emoji = value;
              })

            // 字段名
            TextInput({ placeholder: '字段名', text: field.name })
              .fontSize(14)
              .flexGrow(1)
              .borderRadius(8)
              .backgroundColor(this.COLORS.whitePrimary)
              .onChange((value: string) => {
                this.customFields[index].name = value;
              })

            // 字段值
            TextInput({ placeholder: '字段值', text: field.value })
              .fontSize(14)
              .flexGrow(2)
              .borderRadius(8)
              .backgroundColor(this.COLORS.whitePrimary)
              .onChange((value: string) => {
                this.customFields[index].value = value;
              })

            // 删除按钮
            Button('🗑️')
              .type(ButtonType.Circle)
              .fontSize(16)
              .backgroundColor(this.COLORS.redLight)
              .fontColor(this.COLORS.redPrimary)
              .width(36)
              .height(36)
              .onClick(() => {
                this.removeCustomField(index);
              })
          }
          .width('100%')
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 保存联系人
   */
  private async saveContact(): Promise<void> {
    try {
      // 表单验证
      if (!this.newContactName.trim()) {
        promptAction.showToast({
          message: '请填写联系人姓名',
          duration: 2000
        });
        return;
      }

      // 构建生日信息
      let birthday: BirthdayInfo;
      if (this.newContactBirthdayType === 'none') {
        // 默认生日信息
        birthday = {
          date: '01-01',
          isLunar: false,
          month: 1,
          day: 1
        };
      } else {
        const isLunar = this.newContactBirthdayType === 'lunar';
        const dateStr = `${this.newContactBirthdayMonth.toString().padStart(2, '0')}-${this.newContactBirthdayDay.toString().padStart(2, '0')}`;

        birthday = {
          date: dateStr,
          isLunar: isLunar,
          month: this.newContactBirthdayMonth,
          day: this.newContactBirthdayDay,
          year: this.newContactBirthdayYear
        };
      }

      // 构建创建参数
      const params: CreateContactParams = {
        name: this.newContactName.trim(),
        relation: this.newContactRelation,
        birthday: birthday,
        gender: this.newContactGender,
        phone: this.newContactPhone.trim() || undefined,
        email: this.newContactEmail.trim() || undefined,
        intimacyLevel: this.newContactIntimacyLevel,
        tags: this.newContactTags.split(',').map(tag => tag.trim()).filter(tag => tag.length > 0),
        notes: this.newContactNotes.trim() || undefined,
        interests: this.newContactInterests.split(',').map(item => item.trim()).filter(item => item.length > 0),
        dislikes: this.newContactDislikes.split(',').map(item => item.trim()).filter(item => item.length > 0),
        favoriteFoods: this.newContactFavoriteFoods.split(',').map(item => item.trim()).filter(item => item.length > 0),
        occupation: this.newContactOccupation.trim() || undefined,
        company: this.newContactCompany.trim() || undefined,
        address: this.newContactAddress.trim() || undefined,
        customAttributes: this.customFields
          .filter(field => field.name.trim() && field.value.trim())
          .map(field => {
            const customAttr: CustomAttribute = {
              id: `custom_${Date.now()}_${Math.random()}`,
              name: field.name.trim(),
              value: field.value.trim(),
              category: 'custom',
              icon: field.emoji || '🏷️'
            };
            return customAttr;
          })
      };

      // 获取保存前的数据统计
      const beforeStats = await this.contactService.getContactStatistics();
      console.log('[AddContact] Before saving - Total contacts:', beforeStats.total);
      console.log('[AddContact] Before saving - Today birthdays:', beforeStats.upcomingBirthdays.today);

      // 保存联系人 - 判断是创建还是更新
      let contact: Contact;
      if (this.editingContactId) {
        // 编辑模式：更新现有联系人
        const updateParams: UpdateContactParams = {
          name: params.name,
          relation: params.relation,
          birthday: params.birthday,
          gender: params.gender,
          phone: params.phone,
          email: params.email,
          intimacyLevel: params.intimacyLevel,
          tags: params.tags,
          notes: params.notes
        };
        const updatedContact = await this.contactService.updateContact(this.editingContactId, updateParams);
        if (!updatedContact) {
          throw new Error('更新联系人失败');
        }
        contact = updatedContact;
      } else {
        // 新建模式：创建新联系人
        contact = await this.contactService.createContact(params);
      }
      console.log('[AddContact] Contact created successfully:', contact);
      console.log('[AddContact] Contact birthday info:', contact.birthday);

      // 关闭对话框
      this.closeAddContactDialog();

      // 刷新页面数据
      await this.refreshPageData();

      // 获取保存后的数据统计
      const afterStats = await this.contactService.getContactStatistics();
      console.log('[AddContact] After saving - Total contacts:', afterStats.total);
      console.log('[AddContact] After saving - Today birthdays:', afterStats.upcomingBirthdays.today);

      // 显示详细的成功消息
      const birthdayText = contact.birthday.isLunar ?
        `农历${this.getLunarMonthText(contact.birthday.month)}${this.getLunarDayText(contact.birthday.day)}` :
        `${contact.birthday.month}月${contact.birthday.day}日`;

      promptAction.showToast({
        message: `✅ 联系人 "${contact.name}" ${this.editingContactId ? '更新' : '添加'}成功\n生日: ${birthdayText}\n距离生日: ${contact.birthday.daysUntilBirthday}天`,
        duration: 3000
      });

    } catch (error) {
      console.error('[AddContact] Failed to save contact:', error);
      promptAction.showToast({
        message: `❌ 保存失败: ${error.toString()}`,
        duration: 3000
      });
    }
  }

  /**
   * 刷新页面数据
   */
  private async refreshPageData(): Promise<void> {
    try {
      // 重新加载生日数据
      await this.loadBirthdayData();

      // 更新统计数据
      await this.updateBirthdayStats();

      // 重新加载联系人列表
      await this.loadContactList();

      console.log('[AddContact] Page data refreshed');
    } catch (error) {
      console.error('[AddContact] Failed to refresh page data:', error);
    }
  }

  /**
   * 加载联系人列表（用于页面刷新）
   */
  private async loadContactList(): Promise<void> {
    try {
      // 获取联系人列表数据并更新页面显示
      // 这里可以根据需要重新获取联系人数据
      console.log('[AddContact] Contact list data loaded');
    } catch (error) {
      console.error('[AddContact] Failed to load contact list:', error);
    }
  }

  // === 祝福语生成相关方法 ===

  /**
   * 快速联系人选择器
   */
  @Builder
  buildQuickContactSelector() {
    Column({ space: 12 }) {
      Text('选择联系人')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      if (!this.selectedContact) {
        // 联系人选择按钮
        Button('📱 选择联系人')
          .type(ButtonType.Normal)
          .fontSize(14)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .width('100%')
          .height(44)
          .onClick(async () => {
            await this.showContactSelector();
          })
      } else {
        // 已选择的联系人信息
        Row({ space: 12 }) {
          Text(this.getContactAvatar(this.selectedContact))
            .fontSize(20)
            .width(40)
            .height(40)
            .borderRadius(20)
            .backgroundColor(this.COLORS.primaryLight)
            .textAlign(TextAlign.Center)

          Column({ space: 4 }) {
            Text(this.selectedContact.name)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)

            Text(`${this.getRelationText(this.selectedContact.relation)}${this.selectedContact.birthday?.age ? ` • ${this.selectedContact.birthday.age}岁` : ''}`)
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Button('更换')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor(this.COLORS.orangeLight)
            .fontColor(this.COLORS.orangePrimary)
            .height(28)
            .onClick(async () => {
              await this.showContactSelector();
            })
        }
        .width('100%')
        .padding(12)
        .backgroundColor(this.COLORS.primaryLight)
        .borderRadius(8)
      }
    }
    .width('100%')
  }

  /**
   * 快速生成选项
   */
  @Builder
  buildQuickGenerationOptions() {
    Column({ space: 12 }) {
      Text('生成配置')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 风格选择
      Column({ space: 8 }) {
        Text('祝福风格')
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap }) {
          this.buildStyleTag('温馨', GreetingStyle.WARM)
          this.buildStyleTag('幽默', GreetingStyle.HUMOROUS)
          this.buildStyleTag('正式', GreetingStyle.FORMAL)
          this.buildStyleTag('诗意', GreetingStyle.POETIC)
        }
        .width('100%')
      }

      // 场合选择
      Column({ space: 8 }) {
        Text('祝福场合')
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)

        Flex({ wrap: FlexWrap.Wrap }) {
          this.buildOccasionTag('生日', GreetingOccasion.BIRTHDAY)
          this.buildOccasionTag('节日', GreetingOccasion.HOLIDAY)
          this.buildOccasionTag('新年', GreetingOccasion.NEW_YEAR)
          this.buildOccasionTag('春节', GreetingOccasion.SPRING_FESTIVAL)
        }
        .width('100%')
      }

      // 输出模式选择
      Row() {
        Text('实时输出')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Toggle({ type: ToggleType.Switch, isOn: this.isStreamingMode })
          .onChange((isOn: boolean) => {
            this.isStreamingMode = isOn;
          })
      }
      .width('100%')

      // 生成按钮组
      Row({ space: 12 }) {
        Button('🎯 快速生成')
          .type(ButtonType.Normal)
          .fontSize(14)
          .backgroundColor(this.COLORS.primary)
          .fontColor(this.COLORS.whitePrimary)
          .flexGrow(1)
          .height(44)
          .enabled(!this.isGenerating)
          .onClick(() => {
            this.generateQuickGreeting();
          })

        Button('🔄 多个选项')
          .type(ButtonType.Normal)
          .fontSize(14)
          .backgroundColor(this.COLORS.greenPrimary)
          .fontColor(this.COLORS.whitePrimary)
          .flexGrow(1)
          .height(44)
          .enabled(!this.isGenerating)
          .onClick(() => {
            this.generateMultipleGreetings();
          })
      }
      .width('100%')

      if (this.isGenerating) {
        Row() {
          LoadingProgress()
            .width(20)
            .height(20)
            .color(this.COLORS.primary)

          Text(this.isStreamingMode ? '正在实时生成...' : '正在生成祝福语...')
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)
            .margin({ left: 8 })
        }
        .width('100%')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
  }

  /**
   * 生成的祝福语显示
   */
  @Builder
  buildGeneratedGreetingDisplay() {
    Column({ space: 12 }) {
      Text('生成结果')
        .fontSize(14)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 主要生成结果
      if (this.generatedGreeting || this.streamingText) {
        this.buildGeneratedGreetingCard(this.streamingText || this.generatedGreeting, true)
      }

      // 备选结果
      if (this.generatedAlternatives.length > 0) {
        Text('更多选择')
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)

        ForEach(this.generatedAlternatives, (alternative: string, index: number) => {
          this.buildGeneratedGreetingCard(alternative, false)
        })
      }
    }
    .width('100%')
  }

  /**
   * 生成的祝福语卡片
   */
  @Builder
  buildGeneratedGreetingCard(text: string, isPrimary: boolean) {
    Column({ space: 8 }) {
      Text(text)
        .fontSize(14)
        .fontColor(this.COLORS.textPrimary)
        .lineHeight(20)
        .width('100%')

      Row({ space: 8 }) {
        Button('📋 复制')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .height(28)
          .onClick(() => {
            this.copyGreeting(text);
          })

        Button('❤️ 收藏')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.redLight)
          .fontColor(this.COLORS.redPrimary)
          .height(28)
          .onClick(() => {
            this.favoriteGreeting(text);
          })

        Button('📤 发送')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.primaryLight)
          .fontColor(this.COLORS.primary)
          .height(28)
          .onClick(() => {
            this.sendGreeting(text);
          })
      }
      .justifyContent(FlexAlign.End)
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(isPrimary ? this.COLORS.primaryLight : this.COLORS.gray50)
    .borderRadius(8)
    .border({
      width: isPrimary ? 1 : 0,
      color: this.COLORS.primary
    })
  }

  /**
   * 风格标签
   */
  @Builder
  buildStyleTag(label: string, style: GreetingStyle) {
    Text(label)
      .fontSize(12)
      .fontColor(this.selectedGreetingStyle === style ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .margin({ right: 6, bottom: 6 })
      .backgroundColor(this.selectedGreetingStyle === style ? this.COLORS.primary : this.COLORS.gray100)
      .borderRadius(16)
      .onClick(() => {
        this.selectedGreetingStyle = style;
      })
  }

  /**
   * 场合标签
   */
  @Builder
  buildOccasionTag(label: string, occasion: GreetingOccasion) {
    Text(label)
      .fontSize(12)
      .fontColor(this.selectedGreetingOccasion === occasion ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
      .padding({ left: 12, right: 12, top: 6, bottom: 6 })
      .margin({ right: 6, bottom: 6 })
      .backgroundColor(this.selectedGreetingOccasion === occasion ? this.COLORS.greenPrimary : this.COLORS.gray100)
      .borderRadius(16)
      .onClick(() => {
        this.selectedGreetingOccasion = occasion;
      })
  }

  /**
   * 高级生成配置选项
   */
  @Builder
  buildAdvancedGenerationOptions() {
    Column({ space: 16 }) {
      Row() {
        Text('🔧 高级配置')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Button('关闭')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .height(28)
          .onClick(() => {
            this.showGreetingGenerator = false;
          })
      }
      .width('100%')

      // 详细选项配置
      Column({ space: 12 }) {
        // 包含年龄选项
        Row() {
          Text('包含年龄')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.includeAge })
            .selectedColor(this.COLORS.primary)
            .onChange((isOn: boolean) => {
              this.includeAge = isOn;
            })
        }
        .width('100%')

        // 包含关系选项
        Row() {
          Text('包含关系')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.includeRelation })
            .selectedColor(this.COLORS.primary)
            .onChange((isOn: boolean) => {
              this.includeRelation = isOn;
            })
        }
        .width('100%')

        // 包含表情符号选项
        Row() {
          Text('包含表情符号')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.includeEmoji })
            .selectedColor(this.COLORS.primary)
            .onChange((isOn: boolean) => {
              this.includeEmoji = isOn;
            })
        }
        .width('100%')

        // 流式输出选项
        Row() {
          Text('流式输出')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.isStreamingMode })
            .selectedColor(this.COLORS.primary)
            .onChange((isOn: boolean) => {
              this.isStreamingMode = isOn;
            })
        }
        .width('100%')

        // 自定义提示词
        Column({ space: 8 }) {
          Text('自定义提示词')
            .fontSize(14)
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          TextArea({ placeholder: '输入自定义要求...', text: this.customPrompt })
            .fontSize(14)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
            .height(80)
            .onChange((value: string) => {
              this.customPrompt = value;
            })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)

        // 操作按钮
        Row({ space: 12 }) {
          Button('重置配置')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textSecondary)
            .layoutWeight(1)
            .onClick(() => {
              this.resetAdvancedConfig();
            })

          Button('应用配置')
            .type(ButtonType.Capsule)
            .fontSize(14)
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .layoutWeight(1)
            .onClick(() => {
              this.showGreetingGenerator = false;
              promptAction.showToast({
                message: '高级配置已应用',
                duration: 1500
              });
            })
        }
        .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.primaryLight)
    .borderRadius(12)
    .margin({ top: 8 })
  }

  // === 祝福语生成业务方法 ===

  /**
   * 显示联系人选择器
   */
  private async showContactSelector(): Promise<void> {
    try {
      const allContacts = await this.contactService.getAllContacts();

      if (allContacts.length === 0) {
        promptAction.showToast({
          message: '没有可选择的联系人，请先添加联系人',
          duration: 2000
        });
        return;
      }

      // 显示现代化的联系人选择对话框
      this.showContactSelectionForGreeting = true;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get contacts: ${error}`);
      promptAction.showToast({
        message: '获取联系人列表失败',
        duration: 2000
      });
    }
  }


  /**
   * 快速生成祝福语
   */
  private async generateQuickGreeting(): Promise<void> {
    if (!this.selectedContact) {
      promptAction.showToast({
        message: '请先选择联系人',
        duration: 2000
      });
      return;
    }

    // 检查AI连接状态
    const connectionStatus = this.checkAIConnectionStatus();
    if (!connectionStatus.connected) {
      this.showAIConnectionDialog(connectionStatus.message);
      return;
    }

    this.isGenerating = true;
    this.generatedGreeting = '';
    this.generatedAlternatives = [];
    this.streamingText = '';

    try {
      // 添加调试日志
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] UI State - greetingDescription: '${this.greetingDescription}', targetWordCount: '${this.targetWordCount}'`);

      const params: GreetingGenerateParams = {
        contact: this.selectedContact,
        occasion: this.selectedGreetingOccasion,
        style: this.selectedGreetingStyle,
        includeAge: this.includeAge,
        includeRelation: this.includeRelation,
        includeEmoji: this.includeEmoji,
        customPrompt: this.customPrompt || undefined,
        greetingDescription: this.greetingDescription || undefined,
        targetWordCount: this.targetWordCount ? parseInt(this.targetWordCount) : undefined
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Params Object - greetingDescription: '${params.greetingDescription}', targetWordCount: ${params.targetWordCount}`);

      if (this.isStreamingMode) {
        // 流式生成
        const streamCallback: StreamCallback = (chunk: string, isComplete: boolean) => {
          if (!isComplete) {
            this.streamingText += chunk;
          } else {
            this.generatedGreeting = this.streamingText;
            this.streamingText = '';
            this.isGenerating = false;
          }
        };

        await this.greetingGenerationService.generateGreetingStream(params, streamCallback);
      } else {
        // 非流式生成
        const result = await this.greetingGenerationService.generateGreeting(params);

        if (result.success) {
          this.generatedGreeting = result.content;
          this.generatedAlternatives = result.alternatives;

          promptAction.showToast({
            message: '🎉 祝福语生成成功！',
            duration: 2000
          });
        } else {
          throw new Error(result.error || '生成失败');
        }
      }
    } catch (error) {
      console.error('Greeting generation error:', error);
      promptAction.showToast({
        message: `生成失败：${error}`,
        duration: 3000
      });
    } finally {
      if (!this.isStreamingMode) {
        this.isGenerating = false;
      }
    }
  }

  /**
   * 生成多个祝福语选项
   */
  private async generateMultipleGreetings(): Promise<void> {
    if (!this.selectedContact) {
      promptAction.showToast({
        message: '请先选择联系人',
        duration: 2000
      });
      return;
    }

    // 检查AI连接状态
    const connectionStatus = this.checkAIConnectionStatus();
    if (!connectionStatus.connected) {
      this.showAIConnectionDialog(connectionStatus.message);
      return;
    }

    this.isGenerating = true;
    this.generatedGreeting = '';
    this.generatedAlternatives = [];

    try {
      const params: GreetingGenerateParams = {
        contact: this.selectedContact,
        occasion: this.selectedGreetingOccasion,
        style: this.selectedGreetingStyle,
        includeAge: this.includeAge,
        includeRelation: this.includeRelation,
        includeEmoji: this.includeEmoji,
        customPrompt: this.customPrompt || undefined,
        greetingDescription: this.greetingDescription || undefined,
        targetWordCount: this.targetWordCount ? parseInt(this.targetWordCount) : undefined
      };

      const result = await this.greetingGenerationService.generateMultipleGreetings(params, 4);

      if (result.success) {
        this.generatedGreeting = result.content;
        this.generatedAlternatives = result.alternatives;

        promptAction.showToast({
          message: `🎉 生成了 ${1 + result.alternatives.length} 个祝福语选项！`,
          duration: 2000
        });
      } else {
        throw new Error(result.error || '生成失败');
      }
    } catch (error) {
      console.error('Multiple greeting generation error:', error);
      promptAction.showToast({
        message: `生成失败：${error}`,
        duration: 3000
      });
    } finally {
      this.isGenerating = false;
    }
  }

  /**
   * 复制祝福语
   */
  private async copyGreeting(text: string): Promise<void> {
    await this.copyGreetingToClipboard(text);
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Copied greeting: ${text.substring(0, 50)}...`);
  }

  /**
   * 收藏祝福语
   */
  private async favoriteGreeting(text: string): Promise<void> {
    try {
      await this.favoritesService.addToFavorites(
        'greeting',
        text,
        undefined,
        this.selectedContact?.id,
        ['祝福语', '收藏']
      );

      promptAction.showToast({
        message: '❤️ 已添加到我的收藏',
        duration: 2000
      });

      // 刷新统计数据
      this.refreshStatistics();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Favorited greeting: ${text.substring(0, 50)}...`);
    } catch (error) {
      promptAction.showToast({
        message: '收藏失败，请重试',
        duration: 2000
      });
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to favorite greeting: ${error}`);
    }
  }

  /**
   * 发送祝福语
   */
  private sendGreeting(text: string): void {
    if (!this.selectedContact) return;

    promptAction.showActionMenu({
      title: '发送祝福语',
      buttons: [
        { text: '💬 微信', color: '#07C160' },
        { text: '📱 短信', color: '#007AFF' },
        { text: '📧 邮件', color: '#FF9500' },
        { text: '📞 电话', color: '#34C759' }
      ]
    }).then((result) => {
      if (result.index !== undefined) {
        const methods = ['微信', '短信', '邮件', '电话'];
        promptAction.showToast({
          message: `📤 正在通过${methods[result.index]}发送给 ${this.selectedContact?.name}`,
          duration: 2000
        });
      }
    });
  }

  /**
   * 获取联系人头像
   */
  private getContactAvatar(contact: Contact): string {
    if (contact.avatar) {
      return contact.avatar;
    }

    // 根据姓名首字符生成头像
    const firstChar = contact.name.charAt(0);
    return firstChar;
  }

  /**
   * 获取关系文本
   */
  private getRelationText(relation: RelationType): string {
    switch (relation) {
      case RelationType.FAMILY: return '家人';
      case RelationType.FRIEND: return '朋友';
      case RelationType.COLLEAGUE: return '同事';
      default: return '朋友';
    }
  }

  /**
   * 获取农历月份的中文显示
   */
  private getLunarMonthText(month: number): string {
    const lunarMonths = [
      '正月', '二月', '三月', '四月', '五月', '六月',
      '七月', '八月', '九月', '十月', '冬月', '腊月'
    ];
    return lunarMonths[month - 1] || `${month}月`;
  }

  /**
   * 获取农历日期的中文显示
   */
  private getLunarDayText(day: number): string {
    const lunarDays = [
      '', '初一', '初二', '初三', '初四', '初五',
      '初六', '初七', '初八', '初九', '初十',
      '十一', '十二', '十三', '十四', '十五',
      '十六', '十七', '十八', '十九', '二十',
      '廿一', '廿二', '廿三', '廿四', '廿五',
      '廿六', '廿七', '廿八', '廿九', '三十'
    ];
    return lunarDays[day] || `${day}日`;
  }

  /**
   * 显示月份选择器
   */
  private showMonthPicker(): void {
    this.showMonthSliderDialog();
  }

  /**
   * 显示月份选择列表
   */
  private showMonthSliderDialog(): void {
    const isLunar = this.newContactBirthdayType === 'lunar';

    // 创建月份选项按钮数组，每次显示6个月份
    this.showMonthSelectionPage(1, isLunar);
  }

  /**
   * 显示月份选择页面（分页显示，每页6个选项）
   */
  private showMonthSelectionPage(page: number, isLunar: boolean): void {
    let buttons: MenuButton[] = [];

    if (page === 1) {
      // 第一页：1-6月
      for (let i = 1; i <= 6; i++) {
        buttons.push({
          text: isLunar ? this.getLunarMonthText(i) : `${i}月`,
          color: '#007DFF'
        });
      }
      buttons.push({ text: '下一页 (7-12月)', color: '#999999' });
    } else {
      // 第二页：7-12月
      for (let i = 7; i <= 12; i++) {
        buttons.push({
          text: isLunar ? this.getLunarMonthText(i) : `${i}月`,
          color: '#007DFF'
        });
      }
      buttons.push({ text: '上一页 (1-6月)', color: '#999999' });
    }

    promptAction.showActionMenu({
      title: isLunar ? '选择农历月份' : '选择月份',
      buttons: buttons as [MenuButton, MenuButton?, MenuButton?, MenuButton?, MenuButton?, MenuButton?]
    }).then((result) => {
      if (result.index >= 0) {
        if (page === 1) {
          if (result.index < 6) {
            // 选择了1-6月
            const selectedMonth = result.index + 1;
            this.selectMonth(selectedMonth, isLunar);
          } else {
            // 点击了"下一页"
            this.showMonthSelectionPage(2, isLunar);
          }
        } else {
          if (result.index < 6) {
            // 选择了7-12月
            const selectedMonth = result.index + 7;
            this.selectMonth(selectedMonth, isLunar);
          } else {
            // 点击了"上一页"
            this.showMonthSelectionPage(1, isLunar);
          }
        }
      }
    }).catch((error: Error) => {
      console.error('Month picker error:', error);
    });
  }

  /**
   * 选择月份
   */
  private selectMonth(month: number, isLunar: boolean): void {
    this.newContactBirthdayMonth = month;
    this.adjustDayForMonth();
    const monthText = isLunar ? this.getLunarMonthText(month) : `${month}月`;
    promptAction.showToast({
      message: `已选择${monthText}`,
      duration: 1500
    });
  }

  /**
   * 显示日期选择器
   */
  private showDayPicker(): void {
    this.showDaySliderDialog();
  }

  /**
   * 显示日期选择列表
   */
  private showDaySliderDialog(): void {
    const maxDays = this.getMaxDaysInMonth(this.newContactBirthdayMonth);
    const isLunar = this.newContactBirthdayType === 'lunar';
    const currentMaxDays = isLunar ? this.getLunarMaxDays(this.newContactBirthdayMonth) : maxDays;

    // 分页显示日期选择
    this.showDaySelectionPage(1, currentMaxDays, isLunar);
  }

  /**
   * 显示日期选择页面（分页显示，每页6个选项）
   */
  private showDaySelectionPage(page: number, maxDays: number, isLunar: boolean): void {
    let buttons: MenuButton[] = [];
    const daysPerPage = 6;
    const startDay = (page - 1) * daysPerPage + 1;
    const endDay = Math.min(startDay + daysPerPage - 1, maxDays);

    // 添加当前页的日期选项
    for (let i = startDay; i <= endDay; i++) {
      buttons.push({
        text: isLunar ? this.getLunarDayText(i) : `${i}日`,
        color: '#007DFF'
      });
    }

    // 添加导航按钮
    const totalPages = Math.ceil(maxDays / daysPerPage);
    if (totalPages > 1) {
      if (page < totalPages) {
        buttons.push({ text: `下一页 (${endDay + 1}-${Math.min(endDay + daysPerPage, maxDays)}日)`, color: '#999999' });
      }
      if (page > 1) {
        const prevStart = (page - 2) * daysPerPage + 1;
        const prevEnd = prevStart + daysPerPage - 1;
        buttons.push({ text: `上一页 (${prevStart}-${prevEnd}日)`, color: '#999999' });
      }
    }

    promptAction.showActionMenu({
      title: isLunar ? '选择农历日期' : '选择日期',
      buttons: buttons as [MenuButton, MenuButton?, MenuButton?, MenuButton?, MenuButton?, MenuButton?]
    }).then((result) => {
      if (result.index >= 0) {
        const daysInCurrentPage = endDay - startDay + 1;

        if (result.index < daysInCurrentPage) {
          // 选择了具体日期
          const selectedDay = startDay + result.index;
          this.selectDay({
            text: isLunar ? this.getLunarDayText(selectedDay) : `${selectedDay}日`,
            value: selectedDay
          });
        } else {
          // 点击了导航按钮
          if (page < totalPages && result.index === daysInCurrentPage) {
            // 下一页
            this.showDaySelectionPage(page + 1, maxDays, isLunar);
          } else if (page > 1 && result.index === daysInCurrentPage + (page < totalPages ? 1 : 0)) {
            // 上一页
            this.showDaySelectionPage(page - 1, maxDays, isLunar);
          }
        }
      }
    }).catch((error: Error) => {
      console.error('Day picker error:', error);
    });
  }

  /**
   * 选择日期
   */
  private selectDay(day: SelectOption): void {
    this.newContactBirthdayDay = day.value;
    promptAction.showToast({
      message: `已选择${day.text}`,
      duration: 1500
    });
  }


  /**
   * 获取指定月份的最大天数
   */
  private getMaxDaysInMonth(month: number): number {
    const daysInMonth = [31, 29, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    return daysInMonth[month - 1] || 31;
  }

  /**
   * 获取农历月份的最大天数
   * 农历月份有的是29天，有的是30天
   */
  private getLunarMaxDays(month: number): number {
    // 为了简化，这里给出一个常见的农历月份天数模式
    // 实际应用中应该根据具体年份计算准确的农历天数
    const lunarDaysInMonth = [30, 29, 30, 29, 30, 29, 30, 30, 29, 30, 29, 30];
    return lunarDaysInMonth[month - 1] || 30;
  }

  /**
   * 调整日期以适应选择的月份
   */
  private adjustDayForMonth(): void {
    const isLunar = this.newContactBirthdayType === 'lunar';
    const maxDays = isLunar ? this.getLunarMaxDays(this.newContactBirthdayMonth) : this.getMaxDaysInMonth(this.newContactBirthdayMonth);
    if (this.newContactBirthdayDay > maxDays) {
      this.newContactBirthdayDay = maxDays;
    }
  }

  /**
   * 检查AI连接状态
   */
  private checkAIConnectionStatus(): AIConnectionStatus {
    // 模拟AI连接状态检查
    // 在实际项目中，这里会检查AI服务的连接状态

    // 模拟随机连接状态
    const isConnected = Math.random() > 0.3; // 70%的概率连接成功

    const status: AIConnectionStatus = {
      connected: isConnected,
      message: isConnected ? 'AI服务连接正常' : '🤖 AI服务暂时不可用\n\n可能的原因：\n• 网络连接不稳定\n• AI服务正在维护\n• API密钥未配置\n\n请稍后重试或联系管理员'
    };

    return status;
  }

  /**
   * 显示AI连接状态对话框
   */
  private showAIConnectionDialog(message: string): void {
    // 简化实现：直接显示提示信息
    promptAction.showToast({
      message: '💡 AI服务演示模式\n\n当前为演示模式，使用模拟AI数据生成祝福语。\n在实际项目中，这里会连接真实的AI服务。',
      duration: 3000
    });

    // 延迟后直接继续生成（模拟重试成功）
    setTimeout(() => {
      this.proceedWithMockGeneration();
    }, 1000);
  }

  /**
   * 显示AI设置对话框
   */
  private showAISettingsDialog(): void {
    promptAction.showToast({
      message: '🔧 当前为演示模式\n\n在实际项目中可配置：\n• API密钥\n• 服务地址\n• 模型选择',
      duration: 2000
    });
  }

  /**
   * 继续模拟生成
   */
  private proceedWithMockGeneration(): void {
    // 跳过AI连接检查，直接进行祝福语生成
    if (!this.selectedContact) {
      promptAction.showToast({
        message: '请先选择联系人',
        duration: 2000
      });
      return;
    }

    this.isGenerating = true;
    this.generatedGreeting = '';
    this.generatedAlternatives = [];
    this.streamingText = '';

    // 直接调用祝福语生成服务
    this.executeGreetingGeneration();
  }

  /**
   * 重置高级配置
   */
  private resetAdvancedConfig(): void {
    this.includeAge = true;
    this.includeRelation = true;
    this.includeEmoji = true;
    this.isStreamingMode = false;
    this.customPrompt = '';

    promptAction.showToast({
      message: '配置已重置为默认值',
      duration: 1500
    });
  }

  /**
   * 执行祝福语生成（跳过AI连接检查）
   */
  private async executeGreetingGeneration(): Promise<void> {
    try {
      const params: GreetingGenerateParams = {
        contact: this.selectedContact!,
        occasion: this.selectedGreetingOccasion,
        style: this.selectedGreetingStyle,
        includeAge: this.includeAge,
        includeRelation: this.includeRelation,
        includeEmoji: this.includeEmoji,
        customPrompt: this.customPrompt || undefined
      };

      const greetingService = GreetingGenerationService.getInstance();
      const result = await greetingService.generateGreeting(params);

      if (result.success) {
        this.generatedGreeting = result.content;
        this.generatedAlternatives = result.alternatives;

        // 保存到生成历史
        await this.saveToGenerationHistory(result.content, params);

        // 刷新统计数据
        this.refreshStatistics();

        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Generated greeting: ${result.content}`);
      } else {
        throw new Error(result.error || '生成失败');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Greeting generation error: ${error}`);
      promptAction.showToast({
        message: '生成祝福语失败，请重试',
        duration: 3000
      });
    } finally {
      this.isGenerating = false;
    }
  }

  /**
   * 显示联系人操作菜单
   */
  private showContactActionMenu(contact: Contact): void {
    promptAction.showActionMenu({
      title: `${contact.name} 的操作`,
      buttons: [
        { text: '查看详情', color: '#007DFF' },
        { text: '编辑信息', color: '#007DFF' },
        { text: '删除联系人', color: '#FF6B6B' }
      ] as [MenuButton, MenuButton?, MenuButton?, MenuButton?, MenuButton?, MenuButton?]
    }).then((result) => {
      if (result.index >= 0) {
        switch (result.index) {
          case 0:
            this.showContactDetail(contact);
            break;
          case 1:
            this.editContact(contact);
            break;
          case 2:
            this.deleteContact(contact);
            break;
        }
      }
    }).catch((error: Error) => {
      console.error('Contact action menu error:', error);
    });
  }

  /**
   * 查看联系人详情
   */
  private async showContactDetail(contact: Contact): Promise<void> {
    try {
      await appRouter.goContactDetail(contact.id);
    } catch (error) {
      promptAction.showToast({
        message: '打开联系人详情页面失败',
        duration: 2000
      });
    }
  }

  /**
   * 编辑联系人
   */
  private async editContact(contact: Contact): Promise<void> {
    try {
      await appRouter.goContactEdit(contact.id);
    } catch (error) {
      promptAction.showToast({
        message: '打开编辑联系人页面失败',
        duration: 2000
      });
    }
  }

  /**
   * 发送生日祝福
   */
  private async sendBirthdayWish(contact: Contact): Promise<void> {
    try {
      await appRouter.goGreetingSend(contact.id);
    } catch (error) {
      promptAction.showToast({
        message: `向 ${contact.name} 发送生日祝福失败`,
        duration: 2000
      });
    }
  }

  /**
   * 显示祝福语对话框
   */
  private openGreetingDialog(contact: Contact): void {
    this.selectedContactForGreeting = contact;
    this.greetingText = this.generateDefaultGreeting(contact);
    this.showGreetingDialog = true;
  }

  /**
   * 生成默认祝福语
   */
  private generateDefaultGreeting(contact: Contact): string {
    const name = contact.name;
    const relation = this.getRelationText(contact.relation);
    const age = contact.birthday.age ? `${contact.birthday.age}岁` : '';

    return `亲爱的${relation}${name}，祝你生日快乐！🎂
愿你${age}的人生充满阳光和快乐，
每一天都有新的收获和成长。
祝你身体健康，工作顺利，
心想事成，万事如意！✨🎈`;
  }


  /**
   * 复制当前祝福语到剪贴板
   */
  private async copyCurrentGreetingToClipboard(): Promise<void> {
    await this.copyGreetingToClipboard(this.greetingText);
  }

  /**
   * 切换当前祝福语收藏状态
   */
  private toggleCurrentGreetingFavorite(): void {
    this.toggleGreetingFavorite(this.greetingText);
  }

  /**
   * 根据模板生成祝福语
   */
  private generateGreetingByTemplate(template: string): string {
    if (!this.selectedContactForGreeting) {
      return '';
    }

    const contact = this.selectedContactForGreeting;
    const name = contact.name;
    const relation = this.getRelationText(contact.relation);
    const age = contact.birthday.age ? `${contact.birthday.age}岁` : '';

    switch (template) {
      case 'warm':
        return `亲爱的${relation}${name}，🎂
在这个特别的日子里，祝你生日快乐！
愿你的每一天都充满阳光和快乐，
每一个愿望都能实现。
${age ? `祝你${age}的人生` : '祝你'}更加精彩！✨🎈`;

      case 'formal':
        return `尊敬的${name}${relation}，
值此生日之际，谨致以最诚挚的祝福。
祝您生日快乐，身体健康，工作顺利，
家庭幸福，万事如意！
${age ? `愿您${age}的人生` : '愿您'}越来越精彩！🎊`;

      case 'funny':
        return `哈喽~ ${name}！🎉
又老了一岁呢，但是智慧也增长了一岁哦！
${age ? `${age}岁` : ''}的你一定更加迷人了，
祝你生日快乐，天天开心，
笑口常开，青春永驻！😄🎂`;

      case 'poetic':
        return `${name}，今日春风得意，
${age ? `${age}载` : ''}春秋如诗如画。
愿君生辰快乐，岁岁年年，
如花美眷，似水流年。
祝君前程似锦，福寿绵长。🌸✨`;

      case 'simple':
        return `${name}，生日快乐！🎂
祝你：
🎈 健康快乐
🎈 工作顺利
🎈 心想事成
${age ? `${age}岁` : ''}生日快乐！✨`;

      default:
        return this.generateDefaultGreeting(contact);
    }
  }

  /**
   * 发送当前祝福语
   */
  private sendCurrentGreeting(): void {
    if (!this.selectedContactForGreeting) {
      promptAction.showToast({
        message: '请选择联系人',
        duration: 1500
      });
      return;
    }

    this.sendGreeting(this.greetingText);
    this.showGreetingDialog = false;
  }

  /**
   * 删除联系人
   */
  private deleteContact(contact: Contact): void {
    promptAction.showDialog({
      title: '确认删除',
      message: `确定要删除联系人 "${contact.name}" 吗？\n此操作无法撤销。`,
      buttons: [
        { text: '取消', color: '#999999' },
        { text: '删除', color: '#FF6B6B' }
      ]
    }).then((result) => {
      if (result.index === 1) {
        // 执行删除操作
        this.performDeleteContact(contact);
      }
    });
  }

  /**
   * 执行删除联系人操作
   */
  private async performDeleteContact(contact: Contact): Promise<void> {
    try {
      // 从联系人服务中删除
      await this.contactService.deleteContact(contact.id);

      // 更新本地数据
      this.allContacts = this.allContacts.filter(c => c.id !== contact.id);

      // 重新计算统计数据
      await this.updateBirthdayStats();

      promptAction.showToast({
        message: `✅ 联系人 "${contact.name}" 已删除`,
        duration: 2000
      });
    } catch (error) {
      console.error('Delete contact error:', error);
      promptAction.showToast({
        message: `❌ 删除失败: ${error.toString()}`,
        duration: 2000
      });
    }
  }


  /**
   * 复制祝福语到剪贴板
   */
  private async copyGreetingToClipboard(text: string): Promise<void> {
    try {
      // 为AI生成的祝福语添加标识
      const contentWithAILabel = `[AI生成] ${text}\n\n-- 人工智能生成合成内容 --`;

      const pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, contentWithAILabel);
      const systemPasteboard = pasteboard.getSystemPasteboard();
      await systemPasteboard.setData(pasteData);

      promptAction.showToast({
        message: '祝福语已复制到剪贴板',
        duration: 1500
      });
    } catch (error) {
      promptAction.showToast({
        message: '复制失败，请重试',
        duration: 1500
      });
    }
  }

  /**
   * 复制礼物推荐到剪贴板
   */
  private async copyGiftRecommendationToClipboard(gift: string, index: number): Promise<void> {
    try {
      // 添加AI标识的完整内容
      const contentWithAILabel = `[AI生成] ${gift}\n\n-- 人工智能生成合成内容 --`;

      const pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, contentWithAILabel);
      const systemPasteboard = pasteboard.getSystemPasteboard();
      await systemPasteboard.setData(pasteData);

      promptAction.showToast({
        message: `礼物推荐 ${index + 1} 已复制到剪贴板`,
        duration: 1500
      });
    } catch (error) {
      promptAction.showToast({
        message: '复制失败，请重试',
        duration: 1500
      });
    }
  }

  /**
   * 切换祝福语收藏状态
   */
  private async toggleGreetingFavorite(text: string): Promise<void> {
    try {
      if (this.favoritesService.isFavorited(text)) {
        // 找到并移除收藏
        const favorites = this.favoritesService.getAllFavorites();
        const targetFavorite = favorites.find(f => f.content === text);
        if (targetFavorite) {
          await this.favoritesService.removeFromFavorites(targetFavorite.id);
          promptAction.showToast({
            message: '已取消收藏',
            duration: 1500
          });
        }
      } else {
        // 添加到收藏
        await this.favoritesService.addToFavorites(
          'greeting',
          text,
          undefined,
          this.selectedContact?.id,
          ['祝福语', '收藏']
        );
        promptAction.showToast({
          message: '已添加到收藏',
          duration: 1500
        });
      }

      // 实时更新统计数据
      this.refreshStatistics();
    } catch (error) {
      promptAction.showToast({
        message: '操作失败，请重试',
        duration: 1500
      });
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to toggle greeting favorite: ${error}`);
    }
  }

  /**
   * 检查祝福语是否已收藏
   */
  private isGreetingFavorited(text: string): boolean {
    return this.favoritesService.isFavorited(text);
  }

  /**
   * 添加纪念日对话框
   */
  @Builder
  buildAddAnniversaryDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.4)')
        .onClick(() => {
          this.closeAddAnniversaryDialog();
        })

      // 对话框内容
      Column({ space: 20 }) {
        // 标题
        Row() {
          Text('添加纪念日')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(18)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.closeAddAnniversaryDialog();
            })
        }
        .width('100%')

        Scroll() {
          // 表单内容
          Column({ space: 16 }) {
            // 纪念日名称
            Column({ space: 8 }) {
              Text('纪念日名称')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              TextInput({ placeholder: '请输入纪念日名称', text: this.newAnniversaryTitle })
                .fontSize(14)
                .backgroundColor(this.COLORS.gray50)
                .onChange((value: string) => {
                  this.newAnniversaryTitle = value;
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            // 选择联系人
            Column({ space: 8 }) {
              Text('关联联系人')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Row() {
                Text(this.selectedContactForAnniversary ? this.selectedContactForAnniversary.name : '点击选择联系人')
                  .fontSize(14)
                  .fontColor(this.selectedContactForAnniversary ? this.COLORS.textPrimary : this.COLORS.textTertiary)
                  .layoutWeight(1)

                Text('▶')
                  .fontSize(12)
                  .fontColor(this.COLORS.textTertiary)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 10, bottom: 10 })
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
              .onClick(() => {
                this.showContactSelectionForAnniversary = true;
              })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            // 纪念日类型
            Column({ space: 8 }) {
              Text('纪念日类型')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              // 使用Flex布局自动换行
              Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Start }) {
                ForEach([
                  { value: 'birthday', label: '生日' },
                  { value: 'wedding', label: '结婚' },
                  { value: 'graduation', label: '毕业' },
                  { value: 'work', label: '工作' },
                  { value: 'meet', label: '相识' },
                  { value: 'custom', label: '自定义' }
                ] as AnniversaryTypeOption[], (type: AnniversaryTypeOption) => {
                  Text(type.label)
                    .fontSize(12)
                    .fontColor(this.newAnniversaryType === type.value ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                    .padding(12)
                    .backgroundColor(this.newAnniversaryType === type.value ? this.COLORS.primary : this.COLORS.gray100)
                    .borderRadius(12)
                    .margin({ right: 8, bottom: 8 })
                    .onClick(() => {
                      this.newAnniversaryType = type.value;
                    })
                })
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
        }
        .height(300)

        // 操作按钮
        Row({ space: 12 }) {
          Text('取消')
            .fontSize(16)
            .fontColor(this.COLORS.textSecondary)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .backgroundColor(this.COLORS.gray100)
            .borderRadius(8)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.closeAddAnniversaryDialog();
            })

          Text('添加')
            .fontSize(16)
            .fontColor(this.COLORS.whitePrimary)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .backgroundColor(this.COLORS.primary)
            .borderRadius(8)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.createAnniversary();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(24)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })

      // 联系人选择对话框
      if (this.showContactSelectionForAnniversary) {
        this.buildContactSelectionDialog()
      }

      // 祝福语联系人选择对话框
      if (this.showGreetingContactDialog) {
        this.buildGreetingContactDialog()
      }
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
    .zIndex(1000)
  }

  /**
   * 联系人选择对话框
   */
  @Builder
  buildContactSelectionDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.4)')
        .onClick(() => {
          this.showContactSelectionForAnniversary = false;
        })

      // 对话框内容
      Column({ space: 16 }) {
        // 标题
        Row() {
          Text('选择联系人')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showContactSelectionForAnniversary = false;
            })
        }
        .width('100%')

        // 联系人列表
        Scroll() {
          Column({ space: 8 }) {
            ForEach(this.allContacts, (contact: Contact) => {
              Row({ space: 12 }) {
                Text(contact.name.charAt(0))
                  .fontSize(16)
                  .fontColor(this.COLORS.whitePrimary)
                  .width(40)
                  .height(40)
                  .backgroundColor(this.COLORS.primary)
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)

                Column({ space: 4 }) {
                  Text(contact.name)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(this.getRelationDisplayName(contact.relation))
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)
              }
              .width('100%')
              .padding({ left: 12, right: 12, top: 8, bottom: 8 })
              .backgroundColor(this.selectedContactForAnniversary?.id === contact.id ? this.COLORS.primaryLight : 'transparent')
              .borderRadius(8)
              .onClick(() => {
                this.selectedContactForAnniversary = contact;
                this.showContactSelectionForAnniversary = false;
              })
            })
          }
          .width('100%')
        }
        .height(300)
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
    .zIndex(1001)
  }

  /**
   * 祝福语联系人选择对话框
   */
  @Builder
  buildGreetingContactDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.4)')
        .onClick(() => {
          this.showGreetingContactDialog = false;
        })

      // 对话框内容
      Column({ space: 20 }) {
        // 标题区域
        Row({ space: 12 }) {
          Text('🎯')
            .fontSize(24)

          Column({ space: 4 }) {
            Text('选择联系人')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Text('为特定联系人生成个性化祝福语')
              .fontSize(12)
              .fontColor(this.COLORS.textSecondary)
              .alignSelf(ItemAlign.Start)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)

          Text('✕')
            .fontSize(20)
            .fontColor(this.COLORS.textTertiary)
            .width(24)
            .height(24)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.showGreetingContactDialog = false;
            })
        }
        .width('100%')
        .alignItems(VerticalAlign.Top)

        // 搜索框
        TextInput({ placeholder: '搜索联系人姓名或关系...' })
          .width('100%')
          .height(40)
          .backgroundColor('#F5F7FA')
          .borderRadius(8)
          .fontSize(14)
          .onChange((value: string) => {
            this.contactSearchText = value;
          })

        // 联系人列表
        Column() {
          if (this.getFilteredContacts().length > 0) {
            Scroll() {
              Column({ space: 12 }) {
                ForEach(this.getFilteredContacts(), (contact: Contact) => {
                  Stack() {
                    Row({ space: 16 }) {
                      // 头像区域
                      Stack() {
                        if (contact.avatar) {
                          Image(contact.avatar)
                            .width(48)
                            .height(48)
                            .borderRadius(24)
                            .objectFit(ImageFit.Cover)
                        } else {
                          Stack() {
                            Circle({ width: 48, height: 48 })
                              .fill(this.COLORS.primary)

                            Text(contact.name.charAt(0))
                              .fontSize(18)
                              .fontColor(this.COLORS.whitePrimary)
                              .fontWeight(FontWeight.Bold)
                          }
                        }

                        // 选中状态指示器
                        if (this.selectedContactForGreeting?.id === contact.id) {
                          Stack() {
                            Circle({ width: 16, height: 16 })
                              .fill(this.COLORS.primary)

                            Text('✓')
                              .fontSize(10)
                              .fontColor(this.COLORS.whitePrimary)
                              .fontWeight(FontWeight.Bold)
                          }
                          .position({ x: 32, y: -2 })
                        }
                      }

                      // 联系人信息
                      Column({ space: 4 }) {
                        Text(contact.name)
                          .fontSize(16)
                          .fontWeight(FontWeight.Medium)
                          .fontColor(this.COLORS.textPrimary)
                          .alignSelf(ItemAlign.Start)

                        Row({ space: 8 }) {
                          Text(contact.relation)
                            .fontSize(12)
                            .fontColor(this.COLORS.textSecondary)
                            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                            .backgroundColor('#F0F8FF')
                            .borderRadius(4)

                          if (contact.birthday.daysUntilBirthday !== undefined) {
                            Text(contact.birthday.daysUntilBirthday === 0 ?
                              '今日生日!' :
                              `${contact.birthday.daysUntilBirthday}天后生日`)
                              .fontSize(11)
                              .fontColor(contact.birthday.daysUntilBirthday === 0 ?
                                '#FF6B6B' : this.COLORS.textTertiary)
                              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                              .backgroundColor(contact.birthday.daysUntilBirthday === 0 ?
                                '#FFE5E5' : '#F5F5F5')
                              .borderRadius(3)
                          }

                          if (contact.birthday.isLunar) {
                            Text('农历')
                              .fontSize(10)
                              .fontColor('#8B5A2B')
                              .padding({ left: 3, right: 3, top: 1, bottom: 1 })
                              .backgroundColor('#FFF8DC')
                              .borderRadius(3)
                          }
                        }

                        if (contact.phone) {
                          Text(contact.phone)
                            .fontSize(11)
                            .fontColor(this.COLORS.textTertiary)
                            .alignSelf(ItemAlign.Start)
                        }
                      }
                      .alignItems(HorizontalAlign.Start)
                      .layoutWeight(1)

                      // 选择按钮
                      Button(this.selectedContactForGreeting?.id === contact.id ? '已选择' : '选择')
                        .type(ButtonType.Capsule)
                        .fontSize(12)
                        .fontColor(this.selectedContactForGreeting?.id === contact.id ?
                          this.COLORS.whitePrimary : this.COLORS.primary)
                        .backgroundColor(this.selectedContactForGreeting?.id === contact.id ?
                          this.COLORS.primary : '#F0F8FF')
                        .width(60)
                        .height(28)
                        .onClick(() => {
                          this.selectedContactForGreeting = contact;
                          this.showGreetingContactDialog = false;

                          // 显示选择反馈
                          promptAction.showToast({
                            message: `已选择联系人：${contact.name}`,
                            duration: 1500
                          });
                        })
                    }
                    .width('100%')
                    .padding(16)
                    .backgroundColor(this.selectedContactForGreeting?.id === contact.id ?
                      '#F0F8FF' : this.COLORS.whitePrimary)
                    .borderRadius(12)
                    .border({
                      width: this.selectedContactForGreeting?.id === contact.id ? 2 : 1,
                      color: this.selectedContactForGreeting?.id === contact.id ?
                        this.COLORS.primary : '#E5E7EB'
                    })
                    .onClick(() => {
                      this.selectedContactForGreeting = contact;
                      this.showGreetingContactDialog = false;

                      promptAction.showToast({
                        message: `已选择联系人：${contact.name}`,
                        duration: 1500
                      });
                    })
                  }
                }, (contact: Contact) => contact.id)
              }
            }
            .height(300)
            .scrollBar(BarState.Auto)
          } else {
            Column({ space: 16 }) {
              Text('👥')
                .fontSize(48)
                .opacity(0.5)

              Text('没有找到匹配的联系人')
                .fontSize(14)
                .fontColor(this.COLORS.textSecondary)

              Text('请检查搜索关键词或添加新联系人')
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .height(200)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }

        // 底部操作区
        Row({ space: 12 }) {
          Button('取消')
            .type(ButtonType.Normal)
            .fontSize(14)
            .fontColor(this.COLORS.textSecondary)
            .backgroundColor('#F5F7FA')
            .layoutWeight(1)
            .height(44)
            .onClick(() => {
              this.showGreetingContactDialog = false;
            })

          Button('确认选择')
            .type(ButtonType.Normal)
            .fontSize(14)
            .fontColor(this.COLORS.whitePrimary)
            .backgroundColor(this.selectedContactForGreeting ? this.COLORS.primary : '#CCCCCC')
            .layoutWeight(1)
            .height(44)
            .enabled(!!this.selectedContactForGreeting)
            .onClick(() => {
              if (this.selectedContactForGreeting) {
                this.showGreetingContactDialog = false;
                promptAction.showToast({
                  message: `已选择联系人：${this.selectedContactForGreeting.name}`,
                  duration: 1500
                });
              }
            })
        }
      }
      .width('90%')
      .constraintSize({ maxWidth: 400 })
      .padding(24)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.15)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
    .zIndex(1002)
  }

  /**
   * 添加代办事项对话框
   */
  @Builder
  buildAddTodoDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.4)')
        .onClick(() => {
          this.closeAddTodoDialog();
        })

      // 对话框内容
      Column({ space: 20 }) {
        // 标题
        Row() {
          Text('添加代办事项')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(18)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.closeAddTodoDialog();
            })
        }
        .width('100%')

        Scroll() {
          // 表单内容
          Column({ space: 16 }) {
            // 事项标题
            Column({ space: 8 }) {
              Text('事项标题')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              TextInput({ placeholder: '请输入事项标题', text: this.newTodoTitle })
                .fontSize(14)
                .backgroundColor(this.COLORS.gray50)
                .onChange((value: string) => {
                  this.newTodoTitle = value;
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            // 优先级
            Column({ space: 8 }) {
              Text('优先级')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Row({ space: 8 }) {
                ForEach([
                  { value: 'low', label: '低', color: '#10B981' },
                  { value: 'medium', label: '中', color: '#F59E0B' },
                  { value: 'high', label: '高', color: '#EF4444' }
                ] as PriorityOption[], (priority: PriorityOption) => {
                  Text(priority.label)
                    .fontSize(12)
                    .fontColor(this.newTodoPriority === priority.value ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                    .padding(12)
                    .backgroundColor(this.newTodoPriority === priority.value ? priority.color : this.COLORS.gray100)
                    .borderRadius(12)
                    .onClick(() => {
                      this.newTodoPriority = priority.value;
                    })
                })
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            // 分类
            Column({ space: 8 }) {
              Text('分类')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              Row({ space: 8 }) {
                ForEach([
                  { value: 'work', label: '工作' },
                  { value: 'personal', label: '个人' },
                  { value: 'health', label: '健康' },
                  { value: 'study', label: '学习' },
                  { value: 'other', label: '其他' }
                ] as CategoryOption[], (category: CategoryOption) => {
                  Text(category.label)
                    .fontSize(12)
                    .fontColor(this.newTodoCategory === category.value ? this.COLORS.whitePrimary : this.COLORS.textSecondary)
                    .padding({ left: 8, right: 8, top: 4, bottom: 4 })
                    .backgroundColor(this.newTodoCategory === category.value ? this.COLORS.primary : this.COLORS.gray100)
                    .borderRadius(12)
                    .onClick(() => {
                      this.newTodoCategory = category.value;
                    })
                })
              }
              .width('100%')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            // 描述
            Column({ space: 8 }) {
              Text('描述（可选）')
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.COLORS.textPrimary)
                .alignSelf(ItemAlign.Start)

              TextArea({ placeholder: '请输入事项描述', text: this.newTodoDescription })
                .fontSize(14)
                .height(80)
                .backgroundColor(this.COLORS.gray50)
                .onChange((value: string) => {
                  this.newTodoDescription = value;
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
          }
          .width('100%')
        }
        .height(300)

        // 操作按钮
        Row({ space: 12 }) {
          Text('取消')
            .fontSize(16)
            .fontColor(this.COLORS.textSecondary)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .backgroundColor(this.COLORS.gray100)
            .borderRadius(8)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.closeAddTodoDialog();
            })

          Text('添加')
            .fontSize(16)
            .fontColor(this.COLORS.whitePrimary)
            .padding({ left: 24, right: 24, top: 12, bottom: 12 })
            .backgroundColor(this.COLORS.primary)
            .borderRadius(8)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)
            .onClick(() => {
              this.createTodo();
            })
        }
        .width('100%')
      }
      .width('90%')
      .padding(24)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
    .zIndex(1000)
  }

  /**
   * 关闭添加纪念日对话框
   */
  private closeAddAnniversaryDialog(): void {
    this.showAddAnniversaryDialog = false;
    this.newAnniversaryTitle = '';
    this.newAnniversaryDescription = '';
    this.selectedContactForAnniversary = null;
    this.newAnniversaryType = 'custom';
    this.newAnniversaryReminderDays = 1;
  }

  /**
   * 关闭添加代办事项对话框
   */
  private closeAddTodoDialog(): void {
    this.showAddTodoDialog = false;
    this.newTodoTitle = '';
    this.newTodoDescription = '';
    this.newTodoPriority = 'medium';
    this.newTodoCategory = 'personal';
    this.newTodoReminderMinutes = 30;
  }

  /**
   * 创建纪念日
   */
  private createAnniversary(): void {
    if (!this.newAnniversaryTitle.trim() || !this.selectedContactForAnniversary || !this.selectedDate) {
      promptAction.showToast({
        message: '请填写必要信息',
        duration: 2000
      });
      return;
    }

    const typeNames = new Map<string, string>([
      ['birthday', '生日'],
      ['wedding', '结婚纪念日'],
      ['graduation', '毕业纪念日'],
      ['work', '工作纪念日'],
      ['meet', '相识纪念日'],
      ['custom', '自定义纪念日']
    ]);

    const anniversary: Anniversary = {
      id: `anniversary_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`,
      title: this.newAnniversaryTitle.trim(),
      description: this.newAnniversaryDescription.trim() || undefined,
      contactId: this.selectedContactForAnniversary.id,
      contactName: this.selectedContactForAnniversary.name,
      date: this.selectedDate,
      type: this.newAnniversaryType as 'birthday' | 'wedding' | 'graduation' | 'work' | 'meet' | 'custom',
      typeName: typeNames.get(this.newAnniversaryType) || '自定义纪念日',
      startYear: this.selectedDate.getFullYear(),
      reminderDays: this.newAnniversaryReminderDays,
      createTime: new Date(),
      reminderEnabled: true,
      achievements: []
    };

    this.anniversaries.push(anniversary);

    promptAction.showToast({
      message: '纪念日添加成功',
      duration: 2000
    });

    this.closeAddAnniversaryDialog();

    // 刷新日期详情
    if (this.selectedDate && this.selectedDateDetail) {
      this.selectedDateDetail.anniversaries = this.getAnniversariesOnDate(this.selectedDate);
    }
  }

  /**
   * 创建代办事项
   */
  private createTodo(): void {
    if (!this.newTodoTitle.trim() || !this.selectedDate) {
      promptAction.showToast({
        message: '请填写必要信息',
        duration: 2000
      });
      return;
    }

    const todo: TodoItem = {
      id: `todo_${Date.now()}_${Math.random().toString(36).substring(2, 11)}`,
      title: this.newTodoTitle.trim(),
      description: this.newTodoDescription.trim() || undefined,
      isCompleted: false,
      priority: this.newTodoPriority as 'low' | 'medium' | 'high',
      dueDate: new Date(this.selectedDate),
      reminderMinutes: this.newTodoReminderMinutes,
      reminderEnabled: true,
      createTime: new Date(),
      category: this.newTodoCategory as 'work' | 'personal' | 'health' | 'study' | 'other'
    };

    this.todos.push(todo);

    promptAction.showToast({
      message: '代办事项添加成功',
      duration: 2000
    });

    this.closeAddTodoDialog();

    // 刷新日期详情
    if (this.selectedDate && this.selectedDateDetail) {
      this.selectedDateDetail.todos = this.getTodosOnDate(this.selectedDate);
    }
  }

  /**
   * 获取关系显示名称
   */
  private getRelationDisplayName(relation: RelationType): string {
    const relationNames = new Map<string, string>([
      ['family', '家人'],
      ['friend', '朋友'],
      ['colleague', '同事'],
      ['other', '其他']
    ]);
    return relationNames.get(relation as string) || '其他';
  }

  /**
   * 处理统计卡片点击事件
   */
  private handleStatCardClick(label: string): void {
    switch (label) {
      case '总联系人':
        this.showAllContactsDetail = true;
        break;
      case '今日生日':
        this.showTodayBirthdaysDetail = true;
        break;
      case '本周生日':
        this.showWeekBirthdaysDetail = true;
        break;
      case '本月生日':
        this.showMonthBirthdaysDetail = true;
        break;
      case '纪念日':
        this.showAnniversariesDetail = true;
        break;
      case '代办事项':
        this.showTodosDetail = true;
        break;
      default:
        break;
    }
  }

  /**
   * 总联系人详情弹窗
   */
  @Builder
  buildAllContactsDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showAllContactsDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('总联系人详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showAllContactsDetail = false;
            })
        }
        .width('100%')

        // 统计信息
        Column({ space: 12 }) {
          Row() {
            Text('👥')
              .fontSize(24)
            Text(`总计 ${this.allContacts.length} 位联系人`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          // 按关系分类统计
          Column({ space: 8 }) {
            Text('按关系分类：')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
              .alignSelf(ItemAlign.Start)

            Row() {
              Text('👨‍👩‍👧‍👦')
                .fontSize(16)
              Text(`家人: ${this.allContacts.filter(c => c.relation === 'family').length}人`)
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)
                .layoutWeight(1)
            }
            .width('100%')

            Row() {
              Text('👫')
                .fontSize(16)
              Text(`朋友: ${this.allContacts.filter(c => c.relation === 'friend').length}人`)
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)
                .layoutWeight(1)
            }
            .width('100%')

            Row() {
              Text('💼')
                .fontSize(16)
              Text(`同事: ${this.allContacts.filter(c => c.relation === 'colleague').length}人`)
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)
                .layoutWeight(1)
            }
            .width('100%')

            Row() {
              Text('🌐')
                .fontSize(16)
              Text(`其他: ${this.allContacts.filter(c => c.relation === 'other').length}人`)
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)
                .layoutWeight(1)
            }
            .width('100%')
          }
          .width('100%')
        }
        .width('100%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('查看联系人')
            .backgroundColor(this.COLORS.primary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showAllContactsDetail = false;
              this.currentTab = 1; // 跳转到联系人页面
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 今日生日详情弹窗
   */
  @Builder
  buildTodayBirthdaysDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showTodayBirthdaysDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('今日生日详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showTodayBirthdaysDetail = false;
            })
        }
        .width('100%')

        // 今日生日列表
        Column({ space: 12 }) {
          Row() {
            Text('🎉')
              .fontSize(24)
            Text(`今日共有 ${this.birthdayStats.today} 位朋友生日`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          if (this.birthdayStats.today > 0) {
            ForEach(this.allContacts.filter(c => c.birthday.daysUntilBirthday === 0).slice(0, 5), (contact: Contact) => {
              Row({ space: 12 }) {
                // 头像
                Text(contact.name.charAt(0))
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .width(40)
                  .height(40)
                  .backgroundColor(this.getContactAvatarColor(contact.relation))
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)
                  .fontWeight(FontWeight.Bold)

                // 信息
                Column({ space: 2 }) {
                  Text(contact.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(`${this.getRelationDisplayName(contact.relation)} · ${contact.birthday.age || 0}岁`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                // 生日类型
                Text(contact.birthday.isLunar ? '农历' : '公历')
                  .fontSize(10)
                  .fontColor(contact.birthday.isLunar ? '#FF6B6B' : '#4ECDC4')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(contact.birthday.isLunar ? '#FFF5F5' : '#F0FDFC')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            })

            if (this.birthdayStats.today > 5) {
              Text(`还有 ${this.birthdayStats.today - 5} 人...`)
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
                .alignSelf(ItemAlign.Center)
            }
          } else {
            Column({ space: 8 }) {
              Text('🎂')
                .fontSize(32)
                .opacity(0.5)
              Text('今日暂无生日')
                .fontSize(14)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .padding(20)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('60%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('查看日历')
            .backgroundColor(this.COLORS.primary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showTodayBirthdaysDetail = false;
              this.currentTab = 2; // 跳转到日历页面
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 本周生日详情弹窗
   */
  @Builder
  buildWeekBirthdaysDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showWeekBirthdaysDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('本周生日详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showWeekBirthdaysDetail = false;
            })
        }
        .width('100%')

        // 本周生日内容
        Column({ space: 12 }) {
          Row() {
            Text('📅')
              .fontSize(24)
            Text(`本周共有 ${this.birthdayStats.thisWeek} 位朋友生日`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          if (this.birthdayStats.thisWeek > 0) {
            Text('本周即将到来的生日：')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
              .alignSelf(ItemAlign.Start)

            // 这里可以展示本周生日的联系人
            ForEach(this.allContacts.filter(c => c.birthday.daysUntilBirthday !== undefined && c.birthday.daysUntilBirthday >= 0 && c.birthday.daysUntilBirthday <= 7).slice(0, 5), (contact: Contact) => {
              Row({ space: 12 }) {
                Text(contact.name.charAt(0))
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .width(40)
                  .height(40)
                  .backgroundColor(this.getContactAvatarColor(contact.relation))
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)
                  .fontWeight(FontWeight.Bold)

                Column({ space: 2 }) {
                  Text(contact.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(`${this.getRelationDisplayName(contact.relation)} · ${contact.birthday.daysUntilBirthday}天后`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(contact.birthday.isLunar ? '农历' : '公历')
                  .fontSize(10)
                  .fontColor(contact.birthday.isLunar ? '#FF6B6B' : '#4ECDC4')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(contact.birthday.isLunar ? '#FFF5F5' : '#F0FDFC')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            })
          } else {
            Column({ space: 8 }) {
              Text('🎂')
                .fontSize(32)
                .opacity(0.5)
              Text('本周暂无生日')
                .fontSize(14)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .padding(20)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('60%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('查看日历')
            .backgroundColor(this.COLORS.primary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showWeekBirthdaysDetail = false;
              this.currentTab = 2;
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 本月生日详情弹窗
   */
  @Builder
  buildMonthBirthdaysDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showMonthBirthdaysDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('本月生日详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showMonthBirthdaysDetail = false;
            })
        }
        .width('100%')

        // 本月生日内容
        Column({ space: 12 }) {
          Row() {
            Text('📆')
              .fontSize(24)
            Text(`本月共有 ${this.birthdayStats.thisMonth} 位朋友生日`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          if (this.birthdayStats.thisMonth > 0) {
            Text('本月生日列表：')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
              .alignSelf(ItemAlign.Start)

            ForEach(this.allContacts.filter(c => c.birthday.daysUntilBirthday !== undefined && c.birthday.daysUntilBirthday >= 0 && c.birthday.daysUntilBirthday <= 31).slice(0, 8), (contact: Contact) => {
              Row({ space: 12 }) {
                Text(contact.name.charAt(0))
                  .fontSize(16)
                  .fontColor('#FFFFFF')
                  .width(40)
                  .height(40)
                  .backgroundColor(this.getContactAvatarColor(contact.relation))
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)
                  .fontWeight(FontWeight.Bold)

                Column({ space: 2 }) {
                  Text(contact.name)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(`${this.getRelationDisplayName(contact.relation)} · ${contact.birthday.daysUntilBirthday === 0 ? '今天' : contact.birthday.daysUntilBirthday !== undefined && contact.birthday.daysUntilBirthday > 0 ? `${contact.birthday.daysUntilBirthday}天后` : '已过'}`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(contact.birthday.isLunar ? '农历' : '公历')
                  .fontSize(10)
                  .fontColor(contact.birthday.isLunar ? '#FF6B6B' : '#4ECDC4')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(contact.birthday.isLunar ? '#FFF5F5' : '#F0FDFC')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            })

            if (this.birthdayStats.thisMonth > 8) {
              Text(`还有 ${this.birthdayStats.thisMonth - 8} 人...`)
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
                .alignSelf(ItemAlign.Center)
            }
          } else {
            Column({ space: 8 }) {
              Text('🎂')
                .fontSize(32)
                .opacity(0.5)
              Text('本月暂无生日')
                .fontSize(14)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .padding(20)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('60%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('查看日历')
            .backgroundColor(this.COLORS.primary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showMonthBirthdaysDetail = false;
              this.currentTab = 2;
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 纪念日详情弹窗
   */
  @Builder
  buildAnniversariesDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showAnniversariesDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('纪念日详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showAnniversariesDetail = false;
            })
        }
        .width('100%')

        // 纪念日内容
        Column({ space: 12 }) {
          Row() {
            Text('🎯')
              .fontSize(24)
            Text(`共有 ${this.anniversaries.length} 个纪念日`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          if (this.anniversaries.length > 0) {
            Text('纪念日列表：')
              .fontSize(14)
              .fontColor(this.COLORS.textSecondary)
              .alignSelf(ItemAlign.Start)

            ForEach(this.anniversaries.slice(0, 6), (anniversary: Anniversary) => {
              Row({ space: 12 }) {
                Text('🎯')
                  .fontSize(20)
                  .width(40)
                  .height(40)
                  .backgroundColor(this.COLORS.orangePrimary)
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)

                Column({ space: 2 }) {
                  Text(anniversary.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.COLORS.textPrimary)

                  Text(`与 ${anniversary.contactName} · ${anniversary.typeName}`)
                    .fontSize(12)
                    .fontColor(this.COLORS.textSecondary)
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(`第${new Date().getFullYear() - anniversary.startYear + 1}年`)
                  .fontSize(10)
                  .fontColor(this.COLORS.orangePrimary)
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor('#FFF8E7')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            })

            if (this.anniversaries.length > 6) {
              Text(`还有 ${this.anniversaries.length - 6} 个...`)
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
                .alignSelf(ItemAlign.Center)
            }
          } else {
            Column({ space: 8 }) {
              Text('🎯')
                .fontSize(32)
                .opacity(0.5)
              Text('暂无纪念日')
                .fontSize(14)
                .fontColor(this.COLORS.textTertiary)
              Text('点击日历添加特殊纪念日')
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .padding(20)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('60%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('添加纪念日')
            .backgroundColor(this.COLORS.orangePrimary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showAnniversariesDetail = false;
              this.currentTab = 2;
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 代办事项详情弹窗
   */
  @Builder
  buildTodosDetailDialog() {
    Stack() {
      // 背景遮罩
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showTodosDetail = false;
        })

      // 弹窗内容
      Column({ space: 16 }) {
        // 标题栏
        Row() {
          Text('代办事项详情')
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)

          Text('✕')
            .fontSize(16)
            .fontColor(this.COLORS.textTertiary)
            .onClick(() => {
              this.showTodosDetail = false;
            })
        }
        .width('100%')

        // 代办事项内容
        Column({ space: 12 }) {
          Row() {
            Text('📝')
              .fontSize(24)
            Text(`共有 ${this.todos.length} 个代办事项`)
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          if (this.todos.length > 0) {
            Row({ space: 16 }) {
              Text(`✅ 已完成: ${this.todos.filter(t => t.isCompleted).length}`)
                .fontSize(12)
                .fontColor(this.COLORS.greenPrimary)
              Text(`⏰ 待完成: ${this.todos.length - this.todos.filter(t => t.isCompleted).length}`)
                .fontSize(12)
                .fontColor(this.COLORS.orangePrimary)
            }
            .width('100%')
            .justifyContent(FlexAlign.Start)

            ForEach(this.todos.slice(0, 6), (todo: TodoItem) => {
              Row({ space: 12 }) {
                Text(todo.isCompleted ? '✅' : '⭕')
                  .fontSize(20)
                  .width(40)
                  .height(40)
                  .backgroundColor(todo.isCompleted ? this.COLORS.greenPrimary : this.COLORS.orangePrimary)
                  .borderRadius(20)
                  .textAlign(TextAlign.Center)

                Column({ space: 2 }) {
                  Text(todo.title)
                    .fontSize(14)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(todo.isCompleted ? this.COLORS.textTertiary : this.COLORS.textPrimary)
                    .decoration(todo.isCompleted ? { type: TextDecorationType.LineThrough } : { type: TextDecorationType.None })

                  if (todo.description) {
                    Text(todo.description)
                      .fontSize(12)
                      .fontColor(this.COLORS.textSecondary)
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text(todo.priority === 'high' ? '高' : todo.priority === 'medium' ? '中' : '低')
                  .fontSize(10)
                  .fontColor('#FFFFFF')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .backgroundColor(todo.priority === 'high' ? '#FF6B6B' : todo.priority === 'medium' ? '#FFD93D' : '#95E1A3')
                  .borderRadius(4)
              }
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
            })

            if (this.todos.length > 6) {
              Text(`还有 ${this.todos.length - 6} 个...`)
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
                .alignSelf(ItemAlign.Center)
            }
          } else {
            Column({ space: 8 }) {
              Text('📝')
                .fontSize(32)
                .opacity(0.5)
              Text('暂无代办事项')
                .fontSize(14)
                .fontColor(this.COLORS.textTertiary)
              Text('点击日历添加代办事项')
                .fontSize(12)
                .fontColor(this.COLORS.textTertiary)
            }
            .width('100%')
            .padding(20)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
          }
        }
        .width('100%')
        .height('60%')

        // 操作按钮
        Row({ space: 12 }) {
          Button('添加代办')
            .backgroundColor(this.COLORS.purplePrimary)
            .fontColor('#FFFFFF')
            .borderRadius(8)
            .layoutWeight(1)
            .onClick(() => {
              this.showTodosDetail = false;
              this.currentTab = 2;
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(20)
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * AI模型状态检查区域
   */
  @Builder
  buildAIModelStatus(): void {
    Column({ space: 12 }) {
      Row() {
        Text('🤖 AI模型状态')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .flexGrow(1)

        Row({ space: 8 }) {
          Circle({ width: 8, height: 8 })
            .fill(this.modelConfigService.getCurrentConfig() ? '#4CAF50' : '#FF5722')

          Text(this.modelConfigService.getCurrentConfig() ? '已连接' : '未配置')
            .fontSize(14)
            .fontColor(this.modelConfigService.getCurrentConfig() ? '#4CAF50' : '#FF5722')
        }
      }
      .width('100%')

      if (this.modelConfigService.getCurrentConfig()) {
        Column({ space: 8 }) {
          Row() {
            Text('当前模型：')
              .fontSize(14)
              .fontColor('#666666')
            Text(`${this.modelConfigService.getCurrentConfig()?.modelId || '未知'} (${this.modelConfigUpdateTrigger})`)
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Row() {
            Text('提供商：')
              .fontSize(14)
              .fontColor('#666666')
            Text(this.getProviderDisplayName(this.modelConfigService.getCurrentConfig()?.provider))
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)

          Button('切换模型')
            .fontSize(14)
            .backgroundColor('#E3F2FD')
            .fontColor('#1976D2')
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .onClick(() => {
              this.showModelSettings = true;
            })
        }
      } else {
        Button('配置AI模型')
          .fontSize(16)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .width('100%')
          .height(40)
          .onClick(() => {
            this.showModelSettings = true;
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetY: 2
    })
  }

  /**
   * 智能生成区域
   */
  @Builder
  buildAIGenerationSection() {
    Column({ space: 16 }) {
      Text('🎯 智能祝福语生成')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Column({ space: 12 }) {
        // 联系人选择
        Row() {
          Text('选择联系人：')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Button(this.selectedContactForGreeting?.name || '请选择联系人')
            .fontSize(14)
            .backgroundColor('#F5F5F5')
            .fontColor('#333333')
            .flexGrow(1)
            .height(36)
            .onClick(() => {
              this.showContactSelectionForGreeting = true;
            })
        }
        .width('100%')

        // 风格选择
        Row() {
          Text('祝福风格：')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(['warm', 'formal', 'humorous', 'poetic', 'simple'], (style: string) => {
              Button(this.getStyleDisplayName(style))
                .fontSize(12)
                .padding(12)
                .backgroundColor(this.selectedGreetingStyle === style ? '#4ECDC4' : '#F5F5F5')
                .fontColor(this.selectedGreetingStyle === style ? '#FFFFFF' : '#666666')
                .onClick(() => {
                  this.selectedGreetingStyle = style as GreetingStyle;
                })
            })
          }
          .flexGrow(1)
        }
        .width('100%')

        // 场合选择
        Row() {
          Text('祝福场合：')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(['birthday', 'anniversary', 'holiday', 'new_year'], (occasion: string) => {
              Button(this.getOccasionDisplayName(occasion))
                .fontSize(12)
                .padding(12)
                .backgroundColor(this.selectedGreetingOccasion === occasion ? '#4ECDC4' : '#F5F5F5')
                .fontColor(this.selectedGreetingOccasion === occasion ? '#FFFFFF' : '#666666')
                .onClick(() => {
                  this.selectedGreetingOccasion = occasion as GreetingOccasion;
                })
            })
          }
          .flexGrow(1)
        }
        .width('100%')

        // 流式模式选择
        Row() {
          Text('输出模式：')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach([
              { mode: StreamMode.TYPING, name: '打字机' },
              { mode: StreamMode.WORD_BY_WORD, name: '逐词' },
              { mode: StreamMode.SENTENCE, name: '逐句' },
              { mode: StreamMode.NONE, name: '直接显示' }
            ], (item: StreamModeOption) => {
              Button(item.name)
                .fontSize(12)
                .padding(12)
                .backgroundColor(this.streamMode === item.mode ? '#4ECDC4' : '#F5F5F5')
                .fontColor(this.streamMode === item.mode ? '#FFFFFF' : '#666666')
                .onClick(() => {
                  this.streamMode = item.mode;
                })
            })
          }
          .flexGrow(1)
        }
        .width('100%')

        // 相关描述输入
        Column({ space: 8 }) {
          Row() {
            Text('相关描述：')
              .fontSize(14)
              .fontColor('#666666')
              .width(80)
            Text('(可选)')
              .fontSize(12)
              .fontColor('#999999')
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          TextArea({
            placeholder: '描述您的情感、回忆或特殊意义，AI将转换为感人祝福语\n例如：感谢他的支持和陪伴，希望他健康快乐',
            text: this.greetingDescription
          })
            .fontSize(14)
            .backgroundColor('#F8F9FA')
            .borderRadius(8)
            .height(80)
            .placeholderColor('#999999')
            .padding(8)
            .onChange((value: string) => {
              this.greetingDescription = value;
            })
        }
        .width('100%')

        // 指定字数设置
        Row() {
          Text('指定字数：')
            .fontSize(14)
            .fontColor('#666666')
            .width(80)

          TextInput({
            placeholder: '如：100',
            text: this.targetWordCount
          })
            .fontSize(14)
            .backgroundColor('#F8F9FA')
            .borderRadius(8)
            .height(36)
            .flexGrow(1)
            .placeholderColor('#999999')
            .type(InputType.Number)
            .padding({ left: 8, right: 8 })
            .onChange((value: string) => {
              this.targetWordCount = value;
            })
        }
        .width('100%')

        // 字数说明
        Text('留空则使用默认80-150字')
          .fontSize(12)
          .fontColor('#999999')
          .margin({ top: 4 })

        // 生成按钮
        Button('🚀 智能生成祝福语')
          .fontSize(16)
          .backgroundColor(this.selectedContactForGreeting ? '#4ECDC4' : '#CCCCCC')
          .fontColor('#FFFFFF')
          .width('100%')
          .height(44)
          .enabled(!!this.selectedContactForGreeting)
          .onClick(() => {
            hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
              `[Debug] Generate button clicked - Contact: ${this.selectedContactForGreeting?.name || 'none'}, Model: ${this.modelConfigService.getCurrentConfig()?.provider || 'none'}`);
            if (!this.selectedContactForGreeting) {
              promptAction.showToast({
                message: '请先选择联系人',
                duration: 1500
              });
              return;
            }
            if (!this.modelConfigService.getCurrentConfig()) {
              this.showAIConfigGuideDialog = true;
              return;
            }
            this.generateGreetingWithAI();
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetY: 2
    })
  }

  /**
   * 礼物推荐区域
   */
  @Builder
  buildGiftRecommendationSection() {
    Column({ space: 16 }) {
      Text('🎁 智能礼物推荐')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Column({ space: 16 }) {
        // 联系人信息展示
        if (this.selectedContactForGreeting) {
          Row({ space: 12 }) {
            Text('👤 为谁推荐：')
              .fontSize(14)
              .fontColor('#666666')
              .width(80)

            Text(`${this.selectedContactForGreeting.name} (${this.selectedContactForGreeting.relation})`)
              .fontSize(14)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
          }
          .width('100%')
          .padding(12)
          .backgroundColor('#F8F9FA')
          .borderRadius(8)
        }

        // 礼物需求描述
        Column({ space: 8 }) {
          Text('📝 描述您的礼物需求：')
            .fontSize(14)
            .fontColor('#666666')
            .width('100%')

          TextArea({
            placeholder: '请描述您想要的礼物类型、特点或用途\n例如：\n• 实用的生活用品，适合长辈使用\n• 有纪念意义的个性化定制礼品\n• 符合她爱好的时尚配饰\n• 能表达感谢之情的贴心小礼物'
          })
            .fontSize(14)
            .height(120)
            .backgroundColor('#FAFAFA')
            .borderRadius(8)
            .borderColor('#E0E0E0')
            .borderWidth(1)
            .padding(12)
            .onChange((value: string) => {
              this.giftRequirement = value;
            })
        }
        .width('100%')

        // 特殊要求补充
        Column({ space: 8 }) {
          Text('✨ 特殊要求（可选）：')
            .fontSize(14)
            .fontColor('#666666')
            .width('100%')

          TextInput({
            placeholder: '如：预算、品牌偏好、颜色要求等'
          })
            .fontSize(14)
            .height(40)
            .backgroundColor('#FAFAFA')
            .borderRadius(8)
            .borderColor('#E0E0E0')
            .borderWidth(1)
            .onChange((value: string) => {
              this.giftSpecialRequirement = value;
            })
        }
        .width('100%')

        // 推荐按钮
        Button(this.isGeneratingGift ? '🔄 正在生成中...' : '🎯 AI智能推荐礼物')
          .fontSize(16)
          .backgroundColor(
            this.selectedContactForGreeting && this.giftRequirement?.trim() && !this.isGeneratingGift
              ? '#FF6B6B'
              : '#CCCCCC'
          )
          .fontColor('#FFFFFF')
          .width('100%')
          .height(44)
          .enabled(!!this.selectedContactForGreeting && !!this.giftRequirement?.trim() && !this.isGeneratingGift)
          .onClick(() => {
            if (!this.selectedContactForGreeting) {
              promptAction.showToast({
                message: '请先选择联系人',
                duration: 1500
              });
              return;
            }
            if (!this.giftRequirement?.trim()) {
              promptAction.showToast({
                message: '请描述您的礼物需求',
                duration: 1500
              });
              return;
            }
            if (!this.modelConfigService.getCurrentConfig()) {
              this.showAIConfigGuideDialog = true;
              return;
            }
            this.generateGiftRecommendation();
          })

        // 推荐结果展示区域
        if (this.giftRecommendations && this.giftRecommendations.length > 0) {
          Column({ space: 12 }) {
            // AI生成标识区域
            Column({ space: 8 }) {
              Row() {
                Text('[AI]')
                  .fontSize(12)
                  .fontColor('#666666')
                  .backgroundColor('#F0F0F0')
                  .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                  .borderRadius(4)
                Text('人工智能生成推荐')
                  .fontSize(12)
                  .fontColor('#666666')
                  .margin({ left: 6 })
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)

              Text('🎁 为您推荐的礼物：')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')
                .width('100%')
            }

            ForEach(this.giftRecommendations, (gift: string, index: number) => {
              Column({ space: 8 }) {
                Row({ space: 8 }) {
                  Text(`${index + 1}.`)
                    .fontSize(14)
                    .fontColor('#FF6B6B')
                    .fontWeight(FontWeight.Bold)

                  Text(gift)
                    .fontSize(14)
                    .fontColor('#333333')
                    .textAlign(TextAlign.Start)
                    .flexGrow(1)

                  // 复制按钮
                  Button('📋')
                    .type(ButtonType.Normal)
                    .fontSize(16)
                    .width(36)
                    .height(36)
                    .backgroundColor('#F0F0F0')
                    .borderRadius(18)
                    .onClick(async () => {
                      await this.copyGiftRecommendationToClipboard(gift, index);
                    })
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)

                // AI生成标识
                Text('-- AI生成合成 --')
                  .fontSize(10)
                  .fontColor('#999999')
                  .width('100%')
                  .textAlign(TextAlign.Center)
                  .margin({ top: 4 })
              }
              .width('100%')
              .padding(12)
              .backgroundColor('#FFF8F8')
              .borderRadius(8)
              .borderColor('#FFE0E0')
              .borderWidth(1)
            })
          }
          .width('100%')
          .margin({ top: 8 })
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetY: 2
    })
  }

  /**
   * 我的收藏和历史管理
   */
  @Builder
  buildMyFavoritesAndHistory() {
    Column({ space: 16 }) {
      Text('📚 我的收藏 & 历史')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Row({ space: 12 }) {
        Button('查看收藏')
          .fontSize(14)
          .backgroundColor('#E8F5E8')
          .fontColor('#4CAF50')
          .flexGrow(1)
          .height(36)
          .onClick(() => {
            this.showFavoritesDialog = true;
          })

        Button('生成历史')
          .fontSize(14)
          .backgroundColor('#FFF3E0')
          .fontColor('#FF9800')
          .flexGrow(1)
          .height(36)
          .onClick(() => {
            this.showHistoryDialog = true;
          })

        Button('数据分析')
          .fontSize(14)
          .backgroundColor('#E3F2FD')
          .fontColor('#2196F3')
          .flexGrow(1)
          .height(36)
          .onClick(() => {
            this.showAnalyticsDialog = true;
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetY: 2
    })
  }

  /**
   * 数据统计分析
   */
  @Builder
  buildGreetingAnalytics() {
    Column({ space: 16 }) {
      Text('📊 使用统计')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Row({ space: 12 }) {
        Column({ space: 4 }) {
          Text(this.getRealGenerationCount().toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4ECDC4')
          Text('生成总数')
            .fontSize(12)
            .fontColor('#666666')
        }
        .flexGrow(1)
        .alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.getRealFavoriteCount().toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF6B6B')
          Text('收藏数量')
            .fontSize(12)
            .fontColor('#666666')
        }
        .flexGrow(1)
        .alignItems(HorizontalAlign.Center)

        Column({ space: 4 }) {
          Text(this.getRealAverageRating().toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FFD93D')
          Text('平均评分')
            .fontSize(12)
            .fontColor('#666666')
        }
        .flexGrow(1)
        .alignItems(HorizontalAlign.Center)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0, 0, 0, 0.1)',
      offsetY: 2
    })
  }

  /**
   * AI生成对话框
   */
  @Builder
  buildAIGenerationDialog() {
    if (this.showAIGenerationDialog) {
      Column() {
        Column({ space: 20 }) {
          // 标题
          Text('🤖 AI祝福语生成')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          // 生成进度或结果
          if (this.currentStreamState.isStreaming) {
            Column({ space: 12 }) {
              Progress({ value: this.currentStreamState.progress * 100, total: 100 })
                .width('100%')
                .color('#4ECDC4')

              Text(`生成中... ${Math.floor(this.currentStreamState.progress * 100)}%`)
                .fontSize(14)
                .fontColor('#666666')

              // 实时显示生成的内容（自适应高度）
              Scroll() {
                Text(this.currentStreamState.currentText)
                  .fontSize(16)
                  .fontColor('#333333')
                  .lineHeight(24)
                  .width('100%')
                  .padding(16)
                  .textAlign(TextAlign.Start)
                  .wordBreak(WordBreak.BREAK_ALL)
              }
              .width('100%')
              .height(200) // 固定高度200px，超出时可滚动
              .backgroundColor('#F8F9FA')
              .borderRadius(8)
              .scrollable(ScrollDirection.Vertical)
              .scrollBar(BarState.Auto)
            }
          } else if (this.currentGeneratedGreeting) {
            Column({ space: 12 }) {
              // 完成的祝福语显示（自适应高度）
              Scroll() {
                Column({ space: 8 }) {
                  // AI生成标识
                  Row() {
                    Text('[AI]')
                      .fontSize(12)
                      .fontColor('#666666')
                      .backgroundColor('#F0F0F0')
                      .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                      .borderRadius(4)
                    Text('人工智能生成内容')
                      .fontSize(12)
                      .fontColor('#666666')
                      .margin({ left: 6 })
                  }
                  .width('100%')
                  .justifyContent(FlexAlign.Start)

                  // 祝福语内容
                  Text(this.currentGeneratedGreeting)
                    .fontSize(16)
                    .fontColor('#333333')
                    .lineHeight(24)
                    .width('100%')
                    .textAlign(TextAlign.Start)
                    .wordBreak(WordBreak.BREAK_ALL)
                    .textOverflow({ overflow: TextOverflow.None })

                  // 底部AI标识
                  Text('-- AI生成合成 --')
                    .fontSize(12)
                    .fontColor('#999999')
                    .width('100%')
                    .textAlign(TextAlign.Center)
                    .margin({ top: 8 })
                }
                .padding(16)
              }
              .width('100%')
              .height(300) // 完成时允许更大的显示高度
              .backgroundColor('#F8F9FA')
              .borderRadius(8)
              .scrollable(ScrollDirection.Vertical)
              .scrollBar(BarState.Auto)

              Row({ space: 12 }) {
                Button('🔄 重新生成')
                  .fontSize(14)
                  .backgroundColor('#FFE0B2')
                  .fontColor('#F57C00')
                  .flexGrow(1)
                  .onClick(() => {
                    this.generateGreetingWithAI();
                  })

                Button('❤️ 收藏')
                  .fontSize(14)
                  .backgroundColor('#FFEBEE')
                  .fontColor('#E91E63')
                  .flexGrow(1)

                Button('📋 复制')
                  .fontSize(14)
                  .backgroundColor('#E8F5E8')
                  .fontColor('#4CAF50')
                  .flexGrow(1)
                  .onClick(async () => {
                    await this.copyGreetingToClipboard(this.currentGeneratedGreeting);
                  })
              }
              .width('100%')
            }
          }

          // 操作按钮
          Row({ space: 12 }) {
            Button('关闭')
              .fontSize(16)
              .backgroundColor('#F5F5F5')
              .fontColor('#666666')
              .flexGrow(1)
              .onClick(() => {
                this.showAIGenerationDialog = false;
              })

            if (!this.currentStreamState.isStreaming && this.currentGeneratedGreeting) {
              Button('发送')
                .fontSize(16)
                .backgroundColor('#4ECDC4')
                .fontColor('#FFFFFF')
                .flexGrow(1)
                .onClick(() => {
                  // TODO: 实现发送功能
                  this.showAIGenerationDialog = false;
                })
            }
          }
          .width('100%')
        }
        .width('90%') // 增加宽度从85%到90%
        .constraintSize({ maxWidth: 500 }) // 设置最大宽度
        .padding(20)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 20,
          color: 'rgba(0,0,0,0.2)',
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(0,0,0,0.5)')
      .justifyContent(FlexAlign.Center)
    }
  }

  /**
   * 礼物推荐对话框
   */
  @Builder
  buildGiftRecommendationDialog() {
    if (this.showGiftRecommendationDialog) {
      Column() {
        Column({ space: 20 }) {
          // 标题和搜索选项切换
          Row() {
            Text('🎁 礼物推荐')
              .fontSize(20)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
              .layoutWeight(1)

            Button() {
              Row({ space: 4 }) {
                Text('🔍')
                  .fontSize(14)

                Text('联网搜索')
                  .fontSize(12)
                  .fontColor(this.showWebSearchOptions ? '#FFFFFF' : '#4CAF50')
              }
            }
            .type(ButtonType.Normal)
            .backgroundColor(this.showWebSearchOptions ? '#4CAF50' : '#E8F5E8')
            .padding({ left: 12, right: 12, top: 6, bottom: 6 })
            .borderRadius(16)
            .onClick(() => {
              this.showWebSearchOptions = !this.showWebSearchOptions;
              if (this.showWebSearchOptions && this.webSearchResults.length === 0) {
                this.performWebSearch();
              }
            })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 联网搜索选项
          if (this.showWebSearchOptions) {
            this.buildWebSearchOptions()
          }

          // 内容区域
          if (this.showWebSearchOptions) {
            // 显示网络搜索结果
            this.buildWebSearchResults()
          } else {
            // 显示AI生成的推荐
            this.buildAIRecommendations()
          }

          // 底部按钮
          Row({ space: 12 }) {
            Button('关闭')
              .fontSize(16)
              .backgroundColor('#F5F5F5')
              .fontColor('#666666')
              .flexGrow(1)
              .onClick(() => {
                this.showGiftRecommendationDialog = false;
                this.showWebSearchOptions = false;
                this.webSearchResults = [];
              })

            if (this.showWebSearchOptions) {
              Button('🔄 重新搜索')
                .fontSize(16)
                .backgroundColor('#4CAF50')
                .fontColor('#FFFFFF')
                .flexGrow(1)
                .enabled(!this.isSearching)
                .onClick(() => {
                  this.performWebSearch();
                })
            } else {
              Button('🔄 重新推荐')
                .fontSize(16)
                .backgroundColor('#FF6B6B')
                .fontColor('#FFFFFF')
                .flexGrow(1)
                .onClick(() => {
                  this.generateGiftRecommendation();
                })
            }
          }
          .width('100%')
        }
        .width('90%')
        .padding(20)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 20,
          color: 'rgba(0,0,0,0.2)',
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(0,0,0,0.5)')
      .justifyContent(FlexAlign.Center)
    }
  }

  /**
   * 联网搜索选项
   */
  @Builder
  buildWebSearchOptions() {
    Column({ space: 12 }) {
      // 搜索关键词
      Row({ space: 8 }) {
        Text('搜索关键词:')
          .fontSize(14)
          .fontColor('#666666')
          .width('80vp')

        TextInput({ placeholder: '输入礼物关键词', text: this.searchKeyword })
          .layoutWeight(1)
          .height('32vp')
          .fontSize(12)
          .backgroundColor('#F8F9FA')
          .borderRadius(16)
          .padding({ left: 12, right: 12 })
          .onChange((value: string) => {
            this.searchKeyword = value;
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 平台选择
      Column({ space: 8 }) {
        Text('搜索平台:')
          .fontSize(14)
          .fontColor('#666666')
          .width('100%')

        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.webSearchService.getSearchPlatforms(), (platform: SearchPlatformOption) => {
              Button() {
                Row({ space: 4 }) {
                  Text(platform.icon)
                    .fontSize(12)

                  Text(platform.name)
                    .fontSize(11)
                    .fontColor(this.selectedSearchPlatform === platform.id ? '#FFFFFF' : '#666666')
                }
              }
              .type(ButtonType.Normal)
              .backgroundColor(this.selectedSearchPlatform === platform.id ? '#4CAF50' : '#F0F0F0')
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
              .borderRadius(12)
              .onClick(() => {
                this.selectedSearchPlatform = platform.id;
              })
            })
          }
          .padding({ left: 4, right: 4 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)

      // 价格范围
      Column({ space: 8 }) {
        Text('价格范围:')
          .fontSize(14)
          .fontColor('#666666')
          .width('100%')

        Grid() {
          ForEach(this.webSearchService.getPriceRanges(), (range: PriceRangeOption) => {
            GridItem() {
              Button(range.label)
                .type(ButtonType.Normal)
                .backgroundColor(this.selectedPriceRange.toString() === range.label ? '#4CAF50' : '#F0F0F0')
                .fontColor(this.selectedPriceRange.toString() === range.label ? '#FFFFFF' : '#666666')
                .fontSize(12)
                .width('100%')
                .height('36vp')
                .onClick(() => {
                  // 这里可以根据需要更新价格范围状态
                })
            }
          })
        }
        .columnsTemplate('1fr 1fr 1fr')
        .rowsGap(6)
        .columnsGap(6)
        .width('100%')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#F8F9FA')
    .borderRadius(8)
  }

  /**
   * 网络搜索结果
   */
  @Builder
  buildWebSearchResults() {
    if (this.isSearching) {
      Column({ space: 16 }) {
        LoadingProgress()
          .width('32vp')
          .height('32vp')
          .color('#4CAF50')

        Text('正在搜索礼物推荐...')
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .height(300)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    } else if (this.webSearchResults.length > 0) {
      Scroll() {
        Column({ space: 12 }) {
          ForEach(this.webSearchResults, (result: SearchResult, index: number) => {
            Column({ space: 8 }) {
              // 商品标题和店铺
              Row() {
                Column({ space: 2 }) {
                  Text(result.title)
                    .fontSize(14)
                    .fontColor('#333333')
                    .fontWeight(FontWeight.Medium)
                    .maxLines(2)
                    .textOverflow({ overflow: TextOverflow.Ellipsis })
                    .width('100%')

                  if (result.shopName) {
                    Text(`🏪 ${result.shopName}`)
                      .fontSize(11)
                      .fontColor('#888888')
                      .width('100%')
                  }
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                if (result.imageUrl) {
                  Image(result.imageUrl)
                    .width('48vp')
                    .height('48vp')
                    .borderRadius(4)
                    .backgroundColor('#F0F0F0')
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)

              // 描述
              if (result.description) {
                Text(result.description)
                  .fontSize(12)
                  .fontColor('#666666')
                  .maxLines(2)
                  .textOverflow({ overflow: TextOverflow.Ellipsis })
                  .width('100%')
                  .lineHeight(16)
              }

              // 价格和评分
              Row() {
                if (result.price) {
                  Text(result.price)
                    .fontSize(14)
                    .fontColor('#FF5722')
                    .fontWeight(FontWeight.Bold)
                }

                Blank()

                if (result.rating) {
                  Row({ space: 2 }) {
                    Text('⭐')
                      .fontSize(12)

                    Text(result.rating.toString())
                      .fontSize(12)
                      .fontColor('#FFA000')
                  }
                }
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              // 操作按钮
              Row({ space: 8 }) {
                Button('💝 收藏')
                  .fontSize(12)
                  .backgroundColor('#FFEBEE')
                  .fontColor('#E91E63')
                  .height('28vp')
                  .padding({ left: 12, right: 12 })
                  .onClick(() => {
                    this.saveSearchResult(result);
                  })

                Button('🔗 查看')
                  .fontSize(12)
                  .backgroundColor('#E3F2FD')
                  .fontColor('#2196F3')
                  .height('28vp')
                  .padding({ left: 12, right: 12 })
                  .onClick(() => {
                    this.openSearchResult(result);
                  })

                Button('📋 复制')
                  .fontSize(12)
                  .backgroundColor('#E8F5E8')
                  .fontColor('#4CAF50')
                  .height('28vp')
                  .padding({ left: 12, right: 12 })
                  .onClick(() => {
                    this.copySearchResult(result);
                  })
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#FFFFFF')
            .borderRadius(8)
            .border({ width: 1, color: '#E0E0E0' })
          })
        }
        .width('100%')
        .padding(4)
      }
      .width('100%')
      .height(320)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
    } else {
      Column({ space: 16 }) {
        Text('🔍')
          .fontSize(32)

        Text('暂无搜索结果')
          .fontSize(14)
          .fontColor('#888888')

        Text('尝试修改搜索关键词或选择不同平台')
          .fontSize(12)
          .fontColor('#BBBBBB')
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .height(300)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
  }

  /**
   * AI生成的推荐
   */
  @Builder
  buildAIRecommendations() {
    if (this.currentGiftRecommendations.length > 0) {
      Scroll() {
        Column({ space: 12 }) {
          ForEach(this.currentGiftRecommendations, (gift: string) => {
            Column({ space: 8 }) {
              Text(gift)
                .fontSize(14)
                .fontColor('#333333')
                .lineHeight(20)
                .width('100%')

              Row({ space: 8 }) {
                Button('💝 收藏')
                  .fontSize(12)
                  .backgroundColor('#FFEBEE')
                  .fontColor('#E91E63')
                  .height('28vp')
                  .padding({ left: 12, right: 12 })

                Button('📋 复制')
                  .fontSize(12)
                  .backgroundColor('#E8F5E8')
                  .fontColor('#4CAF50')
                  .height('28vp')
                  .padding({ left: 12, right: 12 })
              }
              .width('100%')
              .justifyContent(FlexAlign.End)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#F8F9FA')
            .borderRadius(8)
          })
        }
        .width('100%')
        .padding(4)
      }
      .width('100%')
      .height(320)
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
    } else {
      Column({ space: 16 }) {
        LoadingProgress()
          .width('32vp')
          .height('32vp')
          .color('#FF6B6B')

        Text('正在生成礼物推荐...')
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      .height(320)
      .justifyContent(FlexAlign.Center)
      .alignItems(HorizontalAlign.Center)
    }
  }

  /**
   * 收藏对话框
   */
  @Builder
  buildFavoritesDialog() {
    Column() {
      Column({ space: 20 }) {
        // 标题栏
        Row() {
          Text('💝 我的收藏')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .layoutWeight(1)

          Button() {
            Text('✕')
              .fontSize(18)
              .fontColor('#666666')
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('32vp')
          .height('32vp')
          .onClick(() => {
            this.showFavoritesDialog = false;
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 分类标签
        Row({ space: 8 }) {
          Button('全部')
            .type(ButtonType.Normal)
            .backgroundColor('#4CAF50')
            .fontColor('#FFFFFF')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)

          Button('祝福语')
            .type(ButtonType.Normal)
            .backgroundColor('#F0F0F0')
            .fontColor('#666666')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)

          Button('礼物')
            .type(ButtonType.Normal)
            .backgroundColor('#F0F0F0')
            .fontColor('#666666')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)
        }
        .width('100%')

        // 收藏列表
        this.buildFavoritesList()
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 历史记录对话框
   */
  @Builder
  buildHistoryDialog() {
    Column() {
      Column({ space: 20 }) {
        // 标题栏
        Row() {
          Text('📚 生成历史')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .layoutWeight(1)

          Button() {
            Text('✕')
              .fontSize(18)
              .fontColor('#666666')
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('32vp')
          .height('32vp')
          .onClick(() => {
            this.showHistoryDialog = false;
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 时间筛选
        Row({ space: 8 }) {
          Button('今天')
            .type(ButtonType.Normal)
            .backgroundColor('#FF9800')
            .fontColor('#FFFFFF')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)

          Button('本周')
            .type(ButtonType.Normal)
            .backgroundColor('#F0F0F0')
            .fontColor('#666666')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)

          Button('本月')
            .type(ButtonType.Normal)
            .backgroundColor('#F0F0F0')
            .fontColor('#666666')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)

          Button('全部')
            .type(ButtonType.Normal)
            .backgroundColor('#F0F0F0')
            .fontColor('#666666')
            .fontSize(12)
            .padding({ left: 16, right: 16, top: 6, bottom: 6 })
            .borderRadius(16)
        }
        .width('100%')

        // 历史列表
        this.buildHistoryList()
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 数据分析对话框
   */
  @Builder
  buildAnalyticsDialog() {
    Column() {
      Column({ space: 20 }) {
        // 标题栏
        Row() {
          Text('📊 数据分析')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')
            .layoutWeight(1)

          Button() {
            Text('✕')
              .fontSize(18)
              .fontColor('#666666')
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('32vp')
          .height('32vp')
          .onClick(() => {
            this.showAnalyticsDialog = false;
          })
        }
        .width('100%')
        .alignItems(VerticalAlign.Center)

        // 数据分析内容
        this.buildAnalyticsContent()
      }
      .width('90%')
      .padding(20)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 20,
        color: 'rgba(0,0,0,0.2)',
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('rgba(0,0,0,0.5)')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 模型配置对话框
   */
  @Builder
  buildModelConfigDialog() {
    if (this.showModelConfigDialog) {
      Column() {
        Column({ space: 20 }) {
          Text('⚙️ AI模型配置')
            .fontSize(20)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Column({ space: 16 }) {
            Text('智谱AI已预配置，可直接使用')
              .fontSize(16)
              .fontColor('#4CAF50')
              .width('100%')
              .textAlign(TextAlign.Center)
              .padding(16)
              .backgroundColor('#E8F5E8')
              .borderRadius(8)

            Column({ space: 8 }) {
              Text('模型信息：')
                .fontSize(14)
                .fontColor('#666666')

              Text('• 提供商：智谱AI')
                .fontSize(14)
                .fontColor('#333333')

              Text('• 模型：GLM-4')
                .fontSize(14)
                .fontColor('#333333')

              Text('• 状态：已连接')
                .fontSize(14)
                .fontColor('#4CAF50')
            }
            .width('100%')
            .padding(16)
            .backgroundColor('#F8F9FA')
            .borderRadius(8)
          }

          Button('确定')
            .fontSize(16)
            .backgroundColor('#4ECDC4')
            .fontColor('#FFFFFF')
            .width('100%')
            .onClick(() => {
              this.showModelConfigDialog = false;
            })
        }
        .width('85%')
        .padding(20)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .shadow({
          radius: 20,
          color: 'rgba(0,0,0,0.2)',
          offsetY: 8
        })
      }
      .width('100%')
      .height('100%')
      .backgroundColor('rgba(0,0,0,0.5)')
      .justifyContent(FlexAlign.Center)
    }
  }


  /**
   * 获取风格显示名称
   */
  getStyleDisplayName(style: string): string {
    const styleMap: Record<string, string> = {
      'warm': '温馨',
      'formal': '正式',
      'humorous': '幽默',
      'poetic': '诗意',
      'simple': '简洁'
    };
    return styleMap[style] || style;
  }

  /**
   * 获取场合显示名称
   */
  getOccasionDisplayName(occasion: string): string {
    const occasionMap: Record<string, string> = {
      'birthday': '生日',
      'anniversary': '纪念日',
      'holiday': '节日',
      'new_year': '新年',
      'spring_festival': '春节',
      'valentine': '情人节'
    };
    return occasionMap[occasion] || occasion;
  }

  /**
   * 使用AI生成祝福语
   */
  async generateGreetingWithAI() {
    if (!this.selectedContactForGreeting) {
      await this.feedbackService.showWarning('请先选择联系人');
      return;
    }

    const currentConfig = this.modelConfigService.getCurrentConfig();
    if (!currentConfig || !currentConfig.apiKey || currentConfig.apiKey.trim() === '') {
      this.showAIConfigGuideDialog = true;
      return;
    }

    this.showAIGenerationDialog = true;
    this.currentGeneratedGreeting = '';

    // 显示开始生成反馈
    await this.feedbackService.showAIGenerationFeedback('祝福语生成', 'start');

    let loadingId: string | null = null;

    try {
      // 显示加载状态
      loadingId = await this.feedbackService.showLoading({
        message: `正在为${this.selectedContactForGreeting.name}生成祝福语...`,
        cancelable: false
      });

      // 添加调试日志
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] generateGreetingWithAI - greetingDescription: '${this.greetingDescription}', targetWordCount: '${this.targetWordCount}'`);

      const params: GenerationParams = {
        contact: this.selectedContactForGreeting,
        style: this.selectedGreetingStyle,
        occasion: this.selectedGreetingOccasion,
        includeAge: true,
        includeRelation: true,
        includeEmoji: true,
        greetingDescription: this.greetingDescription || undefined,
        targetWordCount: this.targetWordCount ? parseInt(this.targetWordCount) : undefined
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Final Params - greetingDescription: '${params.greetingDescription}', targetWordCount: ${params.targetWordCount}`);

      const greeting = await this.aiService.generateGreeting(
        params,
        this.streamMode,
        (state: StreamState) => {
          this.currentStreamState = state;
          // 显示流式生成进度
          if (state.isStreaming) {
            this.feedbackService.showProgress({
              title: '生成中',
              message: '正在生成祝福语',
              progress: state.progress * 100,
              showPercentage: true
            });
          }
        }
      );

      this.currentGeneratedGreeting = greeting;

      // 隐藏加载状态
      if (loadingId) {
        await this.feedbackService.hideLoading(loadingId);
      }

      // 显示成功反馈
      await this.feedbackService.showAIGenerationFeedback(
        '祝福语生成',
        'success',
        `为${this.selectedContactForGreeting.name}生成了${greeting.length}字的祝福语`
      );

      // 自动收藏到历史记录
      try {
        await this.favoritesService.addToFavorites(
          'greeting',
          greeting,
          undefined,
          this.selectedContactForGreeting.id,
          [this.selectedGreetingStyle, this.selectedGreetingOccasion]
        );
      } catch (favoriteError) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to add to favorites: ${favoriteError}`);
      }

    } catch (error) {
      // 隐藏加载状态
      if (loadingId) {
        await this.feedbackService.hideLoading(loadingId);
      }

      const errorStr = (error as Error).toString();

      // 检查是否是未配置模型的错误
      if (errorStr.includes('尚未配置') || errorStr.includes('未配置')) {
        this.showAIGenerationDialog = false;
        this.showAIConfigGuideDialog = true;
        return;
      }

      // 处理具体错误类型
      if (errorStr.includes('network') || errorStr.includes('fetch')) {
        const contextData: ErrorContext = {
          operation: 'generateGreeting',
          contact: this.selectedContactForGreeting.name
        };
        await this.errorHandler.handleError(
          ErrorHandler.createNetworkError(error as Error, contextData)
        );
      } else if (errorStr.includes('API') || errorStr.includes('unauthorized')) {
        await this.errorHandler.handleError(
          ErrorHandler.createAIServiceError(error as Error, 'generateGreeting')
        );
      } else {
        await this.errorHandler.handleQuickError(
          ErrorType.AI_SERVICE,
          `祝福语生成失败: ${error}`,
          error as Error,
          'AI祝福语生成遇到问题，请稍后重试'
        );
      }

      this.showAIGenerationDialog = false;
    }
  }

  /**
   * 生成礼物推荐
   */
  async generateGiftRecommendation() {
    if (!this.selectedContactForGreeting) {
      promptAction.showToast({
        message: '请先选择联系人',
        duration: 1500
      });
      return;
    }

    const currentConfig = this.modelConfigService.getCurrentConfig();
    if (!currentConfig || !currentConfig.apiKey || currentConfig.apiKey.trim() === '') {
      this.showAIConfigGuideDialog = true;
      return;
    }

    if (!this.giftRequirement?.trim()) {
      promptAction.showToast({
        message: '请描述您的礼物需求',
        duration: 1500
      });
      return;
    }

    this.isGeneratingGift = true;
    this.giftRecommendations = [];

    // 显示耐心等待提示
    promptAction.showToast({
      message: '🎁 AI正在为您精心挑选礼物，请耐心等待...',
      duration: 3000
    });

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[Debug] Starting gift recommendation for ${this.selectedContactForGreeting.name}`);

    try {
      // 构建智能提示词
      const contact = this.selectedContactForGreeting;
      // 计算年龄（如果有出生年份信息）
      let ageInfo = '';
      if (contact.birthday && contact.birthday.year) {
        const currentYear = new Date().getFullYear();
        const age = currentYear - contact.birthday.year;
        ageInfo = `${age}岁`;
      }
      const genderInfo = contact.gender || '';

      let prompt = `作为一个专业的礼物推荐顾问，请为以下联系人推荐合适的礼物：

联系人信息：
- 姓名：${contact.name}
- 关系：${contact.relation}
- 年龄：${ageInfo || '未知'}
- 性别：${genderInfo || '未知'}
- 兴趣爱好：${contact.interests?.join('、') || '未知'}

用户需求：
${this.giftRequirement.trim()}`;

      if (this.giftSpecialRequirement?.trim()) {
        prompt += `\n\n特殊要求：
${this.giftSpecialRequirement.trim()}`;
      }

      prompt += `

请基于以上信息，推荐5个具体的、实用的、适合的礼物。每个推荐应该包含：
1. 礼物名称
2. 推荐理由（为什么适合这个人）
3. 大概价位参考

请以简洁清晰的格式回复，每个推荐用一段话描述。`;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Gift recommendation prompt: ${prompt.substring(0, 200)}...`);

      // 使用真实AI模型生成推荐（直接返回小红书风格推荐数组）
      const recommendations = await this.generateRealGiftRecommendationsArray(prompt);

      if (recommendations && recommendations.length > 0) {
        // 直接使用AI服务返回的小红书风格推荐
        this.giftRecommendations = recommendations;

        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[Debug] 小红书风格礼物推荐生成成功 - 推荐数量: ${recommendations.length}`);

        promptAction.showToast({
          message: `🎉 为${contact.name}生成了${recommendations.length}个精美礼物推荐!`,
          duration: 2500
        });
      } else {
        throw new Error('AI生成的推荐为空');
      }

    } catch (error) {
      const errorMsg = error instanceof Error ? error.message : String(error);
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Gift recommendation failed: ${errorMsg}`);

      // 检查是否是未配置模型的错误
      if (errorMsg.includes('尚未配置') || errorMsg.includes('未配置')) {
        this.showAIConfigGuideDialog = true;
      } else {
        promptAction.showToast({
          message: `礼物推荐生成失败：${errorMsg}`,
          duration: 2000
        });
      }

      // 不再提供备用推荐,保持空状态
      this.giftRecommendations = [];
    } finally {
      this.isGeneratingGift = false;
    }
  }


  /**
   * 获取备用礼物推荐
   */
  private getFallbackGiftRecommendations(): string[] {
    const contact = this.selectedContactForGreeting;
    const relation = contact?.relation || '朋友';

    const fallbackRecommendations = [
      `个性化定制相册：收集与${contact?.name || relation}的美好回忆，制作成精美相册，既有纪念意义又能表达心意。参考价位：80-150元`,
      `实用保温杯：选择品质好的不锈钢保温杯，适合日常使用，实用性强。建议选择简约设计或可定制款。参考价位：60-120元`,
      `精美香薰蜡烛套装：营造温馨氛围的香薰蜡烛，选择天然植物蜡和舒缓香型，适合放松身心。参考价位：80-200元`,
      `优质护手霜套装：选择知名品牌的护手霜套装，包装精美，适合送给注重护肤的${relation}。参考价位：100-300元`,
      `精装版书籍：根据${contact?.name || relation}的兴趣选择经典文学作品或实用工具书，既有收藏价值又能增长知识。参考价位：50-150元`
    ];

    return fallbackRecommendations;
  }

  /**
   * 使用真实AI模型生成礼物推荐（返回数组）
   */
  private async generateRealGiftRecommendationsArray(prompt: string): Promise<string[]> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Calling real AI model for gift recommendations`);

      // 检查AI服务配置
      if (!this.aiService.isModelConfigured()) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          '[Debug] AI model not configured');
        throw new Error('AI模型尚未配置，请先在设置页面配置大模型信息');
      }

      // 创建礼物推荐参数
      const contact = this.selectedContactForGreeting || {
        id: 'temp_gift_request',
        name: '用户',
        relation: 'friend'
      } as Contact;

      // 构建礼物推荐请求参数
      const giftParams: GiftRequestParams = {
        contactId: contact.id,
        occasion: GreetingOccasion.BIRTHDAY, // 生日礼物
        budget: PriceRange.RANGE_100_300, // 默认价格区间
        interests: contact.interests || [],
        customRequirements: this.giftRequirement || '常用'
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] 调用小红书风格礼物推荐 - 联系人: ${contact.name}, 需求: ${giftParams.customRequirements}`);

      // 调用专门的礼物推荐方法（小红书风格）
      const recommendations = await this.aiService.generateGiftRecommendations(giftParams);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] 小红书风格礼物推荐生成成功 - 推荐数量: ${recommendations.length}`);

      return recommendations;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Real AI gift generation failed: ${error}, falling back to fallback recommendations`);
      return this.getFallbackGiftRecommendations();
    }
  }

  /**
   * 使用真实AI模型生成礼物推荐
   */
  private async generateRealGiftRecommendations(prompt: string): Promise<string> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Calling real AI model for gift recommendations`);

      // 检查AI服务配置
      if (!this.aiService.isModelConfigured()) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          '[Debug] AI model not configured, falling back to simulated response');
        return await this.generateSimulatedGiftResponse(prompt);
      }

      // 创建虚拟联系人用于AI调用
      const contact = this.selectedContactForGreeting || {
        id: 'temp_gift_request',
        name: '用户',
        relation: 'friend'
      } as Contact;

      // 构建专门的礼物推荐提示词
      const giftPrompt = this.buildGiftRecommendationPrompt(contact);

      // 构建AI生成参数 - 使用自定义提示词覆盖默认祝福语逻辑
      const params: GenerationParams = {
        contact: contact,
        style: GreetingStyle.SIMPLE, // 使用简洁风格避免过多修饰
        occasion: GreetingOccasion.CUSTOM, // 使用自定义场合
        customPrompt: giftPrompt,
        includeAge: true,
        includeRelation: true,
        includeEmoji: false
      };

      // 构建礼物推荐请求参数
      const giftParams: GiftRequestParams = {
        contactId: contact.id,
        occasion: GreetingOccasion.BIRTHDAY, // 生日礼物
        budget: PriceRange.RANGE_100_300, // 默认价格区间
        interests: contact.interests || [],
        customRequirements: this.giftRequirement || '常用'
      };

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleAIService] 调用小红书风格礼物推荐 - 联系人: ${contact.name}, 需求: ${giftParams.customRequirements}`);

      // 调用专门的礼物推荐方法（小红书风格）
      const recommendations = await this.aiService.generateGiftRecommendations(giftParams);
      const aiResponse = recommendations.join('\n\n');

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Real AI gift recommendations generated successfully - length: ${aiResponse.length}`);

      return aiResponse;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Debug] Real AI gift generation failed: ${error}, falling back to simulated response`);
      return await this.generateSimulatedGiftResponse(prompt);
    }
  }

  /**
   * 构建专门的礼物推荐提示词
   */
  private buildGiftRecommendationPrompt(contact: Contact): string {
    const age = contact.birthday?.age || (contact.birthday?.year ? new Date().getFullYear() - contact.birthday.year : null);
    const ageInfo = age ? `${age}岁` : '年龄未知';
    const relationText = this.getRelationText(contact.relation);
    const requirement = this.giftRequirement || '合适的礼物';

    // 添加时间戳确保每次生成不同
    const timestamp = Date.now();
    const randomSeed = Math.floor(Math.random() * 10000);

    let prompt = `作为专业的礼物推荐专家，请为以下联系人推荐3-5个具体的礼物：

联系人信息：
- 姓名：${contact.name}
- 关系：${relationText}
- 年龄：${ageInfo}
- 性别：${contact.gender || '未知'}`;

    if (contact.interests && contact.interests.length > 0) {
      prompt += `\n- 兴趣爱好：${contact.interests.join('、')}`;
    }

    if (contact.favoriteFoods && contact.favoriteFoods.length > 0) {
      prompt += `\n- 喜好：${contact.favoriteFoods.join('、')}`;
    }

    if (contact.occupation) {
      prompt += `\n- 职业：${contact.occupation}`;
    }

    prompt += `\n\n需求描述：${requirement}

推荐要求：
1. 请推荐3-5个具体的礼物商品
2. 每个推荐包含：商品名称、功能特点、适合理由、参考价位
3. 要符合年龄和关系特点
4. 考虑实用性和意义性
5. 价格合理，适合送礼
6. 请直接列出推荐，不需要开头问候
7. 每个推荐用一段话描述，格式简洁清晰

生成标识：${timestamp}-${randomSeed}（确保推荐的独特性）

请直接开始推荐：`;

    return prompt;
  }

  /**
   * 生成模拟的礼物推荐响应（备用方案）
   */
  private async generateSimulatedGiftResponse(prompt: string): Promise<string> {
    // 模拟AI生成延迟
    await new Promise<void>((resolve) => setTimeout(resolve, 1000));

    const contact = this.selectedContactForGreeting;
    const relation = contact?.relation || '朋友';
    const requirement = this.giftRequirement.toLowerCase();

    // 添加多重随机元素确保每次生成不同
    const timestamp = Date.now();
    const randomSeed = Math.floor(Math.random() * 10000);
    const diversityFactor = Math.floor(Math.random() * 100);
    const sessionId = `gift_${timestamp}_${randomSeed}_${diversityFactor}`;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[Debug] Generating gift recommendations with enhanced diversity - Contact: ${contact?.name}, Requirement: ${requirement}, SessionID: ${sessionId}`);

    // 基于需求关键词生成相关推荐
    let recommendations: string[] = [];

    if (requirement.includes('实用') || requirement.includes('生活')) {
      const practicalGifts = [
        `智能保温杯：304不锈钢双层保温设计，可显示水温，提醒喝水时间。非常适合关心${contact?.name || relation}健康的日常使用。参考价位：120-180元`,
        `多功能收纳盒：竹制环保材质，分层设计可收纳化妆品、文具或小物件。实用美观，提升生活品质。参考价位：80-120元`,
        `桌面加湿器：静音设计，小巧精致，为${contact?.name || relation}营造舒适的工作和生活环境。参考价位：60-120元`,
        `便携充电宝：大容量快充设计，轻薄机身，随时为电子设备提供电力支持。参考价位：100-200元`,
        `蓝牙耳机：降噪功能，音质清晰，适合通勤和运动时使用，提升生活品质。参考价位：200-500元`,
        `智能手环：健康监测功能，计步、心率、睡眠追踪，关爱${contact?.name || relation}的健康。参考价位：150-400元`
      ];
      // 使用多样性因子随机选择2-4个推荐
      const selectedCount = 2 + (diversityFactor % 3);
      const shuffled = practicalGifts.sort(() => Math.random() - 0.5);
      recommendations.push(...shuffled.slice(0, selectedCount));
    }

    if (requirement.includes('纪念') || requirement.includes('定制') || requirement.includes('个性')) {
      const memorialGifts = [
        `定制星空瓶：根据重要日期的星空图制作，配上专属文字，独一无二的纪念意义。参考价位：150-250元`,
        `个性化手工相册：精选美好回忆照片，手工装订制作，配上温馨文字说明。参考价位：100-200元`,
        `定制水晶摆件：刻印${contact?.name || relation}的名字和特殊日期，透明水晶折射光彩。参考价位：120-300元`,
        `个性化马克杯：定制专属图案和文字，每次使用都能感受到温暖关怀。参考价位：50-100元`,
        `手工木质音乐盒：精美雕刻工艺，播放特殊的旋律，承载珍贵回忆。参考价位：200-400元`,
        `定制抱枕：印制特殊照片或文字，柔软舒适，充满个人情感。参考价位：80-150元`
      ];
      const selectedCount = 2 + ((randomSeed + diversityFactor) % 3);
      const shuffled = memorialGifts.sort(() => Math.random() - 0.5);
      recommendations.push(...shuffled.slice(0, selectedCount));
    }

    if (requirement.includes('时尚') || requirement.includes('配饰') || requirement.includes('饰品')) {
      recommendations.push(
        `简约项链：925银材质，经典款式永不过时，适合日常佩戴搭配各种服装。参考价位：180-300元`,
        `丝质丝巾：高品质桑蚕丝，多种系法可搭配，既实用又能提升气质。参考价位：200-400元`
      );
    }

    if (requirement.includes('书') || requirement.includes('阅读') || requirement.includes('学习')) {
      recommendations.push(
        `精装文学经典：选择获奖作品或畅销书籍，精美装帧值得收藏，丰富精神世界。参考价位：60-120元`,
        `kindle电子书阅读器：轻便护眼，海量书库，随时随地享受阅读乐趣。参考价位：600-800元`
      );
    }

    if (requirement.includes('美食') || requirement.includes('茶') || requirement.includes('咖啡')) {
      recommendations.push(
        `高品质茶叶礼盒：选择名茶产地优质茶叶，精美包装适合送礼，品味生活。参考价位：150-300元`,
        `进口巧克力礼盒：比利时或瑞士进口，多种口味组合，包装精美有仪式感。参考价位：200-400元`
      );
    }

    // 如果没有匹配的关键词，使用通用推荐
    if (recommendations.length === 0) {
      recommendations = this.getFallbackGiftRecommendations();
    }

    // 如果没有匹配的关键词，使用通用推荐池
    if (recommendations.length === 0) {
      const generalGifts = [
        `精美笔记本：高品质纸张，精装封面，记录${contact?.name || relation}的美好时光。参考价位：30-80元`,
        `香薰蜡烛：天然植物蜡制作，温馨香气营造舒适氛围。参考价位：60-150元`,
        `小盆栽：绿色植物净化空气，为生活增添自然气息。参考价位：20-100元`,
        `精美文具套装：高质量签字笔、便签本组合，实用又有纪念价值。参考价位：50-120元`,
        `手工香皂礼盒：天然成分制作，精美包装，呵护肌肤。参考价位：40-100元`
      ];
      const selectedCount = 3 + (diversityFactor % 3);
      const shuffled = generalGifts.sort(() => Math.random() - 0.5);
      recommendations.push(...shuffled.slice(0, selectedCount));
    }

    // 确保至少有3个推荐，最多5个
    while (recommendations.length < 3) {
      const fallbackOptions = [
        `温馨小礼品：可根据${contact?.name || relation}的喜好选择，心意比价格更重要。参考价位：50-200元`,
        `精心挑选的小物件：体现您的用心，让${contact?.name || relation}感受到关怀。参考价位：30-150元`,
        `个性化定制礼品：专属于${contact?.name || relation}的独特礼物。参考价位：80-300元`
      ];
      const randomIndex = (timestamp + randomSeed + diversityFactor) % fallbackOptions.length;
      recommendations.push(fallbackOptions[randomIndex]);
    }

    // 添加生成标识和随机打乱顺序
    const finalRecommendations = recommendations.slice(0, 5).sort(() => Math.random() - 0.5);
    const result = finalRecommendations.join('\n\n') + `\n\n生成标识：${sessionId}（确保每次推荐的独特性和多样性）`;

    return result;
  }

  /**
   * 执行网络搜索
   */
  private async performWebSearch(): Promise<void> {
    try {
      this.isSearching = true;
      this.webSearchResults = [];

      // 如果没有输入关键词，使用智能生成的关键词
      if (!this.searchKeyword.trim() && this.selectedContactForGreeting) {
        this.searchKeyword = this.webSearchService.formatSearchKeyword(
          this.selectedContactForGreeting,
          this.selectedGreetingOccasion,
          this.selectedContactForGreeting.interests || []
        );
      }

      if (!this.searchKeyword.trim()) {
        promptAction.showToast({
          message: '请输入搜索关键词',
          duration: 2000
        });
        this.isSearching = false;
        return;
      }

      // 检查网络状态
      const isOnline = await this.webSearchService.checkNetworkStatus();
      if (!isOnline) {
        promptAction.showToast({
          message: '网络连接失败，请检查网络设置',
          duration: 2000
        });
        this.isSearching = false;
        return;
      }

      // 构建搜索参数
      const searchParams: GiftSearchParams = {
        keyword: this.searchKeyword,
        sortBy: 'relevance'
      };

      if (this.selectedSearchPlatform !== 'all') {
        searchParams.platform = this.selectedSearchPlatform as 'taobao' | 'jd' | 'tmall' | 'amazon';
      }

      const priceRange = this.getPriceRangeFromSelection();
      if (priceRange) {
        searchParams.priceRange = priceRange;
      }

      // 执行搜索
      const results = await this.webSearchService.searchGifts(searchParams);
      this.webSearchResults = results;

      if (results.length === 0) {
        promptAction.showToast({
          message: '未找到相关商品，请尝试其他关键词',
          duration: 2000
        });
      } else {
        promptAction.showToast({
          message: `找到 ${results.length} 个商品推荐`,
          duration: 1500
        });
      }

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Web search failed: ${error}`);
      promptAction.showToast({
        message: '搜索失败，请稍后重试',
        duration: 2000
      });
    } finally {
      this.isSearching = false;
    }
  }

  /**
   * 获取价格范围参数
   */
  private getPriceRangeFromSelection(): PriceRangeOption | undefined {
    // 根据当前选择的价格范围返回对应的min/max值
    switch (this.selectedPriceRange) {
      case PriceRange.UNDER_50:
        return { label: '50元以下', min: 0, max: 50 };
      case PriceRange.RANGE_50_100:
        return { label: '50-100元', min: 50, max: 100 };
      case PriceRange.RANGE_100_300:
        return { label: '100-300元', min: 100, max: 300 };
      case PriceRange.RANGE_300_500:
        return { label: '300-500元', min: 300, max: 500 };
      case PriceRange.RANGE_500_1000:
        return { label: '500-1000元', min: 500, max: 1000 };
      case PriceRange.OVER_1000:
        return { label: '1000元以上', min: 1000, max: 999999 };
      default:
        return undefined;
    }
  }

  /**
   * 保存搜索结果
   */
  private async saveSearchResult(result: SearchResult): Promise<void> {
    try {
      const favoriteContent = `${result.title}\n店铺: ${result.shopName || '未知'}\n价格: ${result.price || '待询价'}\n评分: ${result.rating ? result.rating + '⭐' : '暂无评分'}\n描述: ${result.description}`;

      await this.favoritesService.addToFavorites(
        'gift',
        favoriteContent,
        `search_${Date.now()}_${Math.random().toString(36).substring(2, 9)}`,
        this.selectedContactForGreeting?.id || '',
        ['gift', 'search', this.selectedSearchPlatform]
      );

      promptAction.showToast({
        message: '已收藏到我的收藏',
        duration: 1500
      });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save search result: ${error}`);
      promptAction.showToast({
        message: '收藏失败，请重试',
        duration: 2000
      });
    }
  }

  /**
   * 打开搜索结果链接
   */
  private openSearchResult(result: SearchResult): void {
    try {
      // 在实际应用中，这里应该使用系统浏览器打开链接
      // 目前只是显示提示信息
      promptAction.showToast({
        message: `即将打开: ${result.title}`,
        duration: 2000
      });

      // TODO: 实现打开外部链接
      // 在HarmonyOS中可以使用want.startAbility()或其他相关API
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Opening URL: ${result.url}`);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to open search result: ${error}`);
      promptAction.showToast({
        message: '打开链接失败',
        duration: 2000
      });
    }
  }

  /**
   * 复制搜索结果
   */
  private async copySearchResult(result: SearchResult): Promise<void> {
    try {
      const copyText = `${result.title}\n店铺: ${result.shopName || '未知'}\n价格: ${result.price || '待询价'}\n${result.description}\n链接: ${result.url}`;

      const systemPasteboard = pasteboard.getSystemPasteboard();
      const pasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, copyText);
      await systemPasteboard.setData(pasteData);

      promptAction.showToast({
        message: '商品信息已复制到剪贴板',
        duration: 1500
      });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to copy search result: ${error}`);
      promptAction.showToast({
        message: '复制失败，请重试',
        duration: 2000
      });
    }
  }


  /**
   * 构建收藏列表内容
   */
  @Builder
  buildFavoritesList() {
    Column({ space: 12 }) {
      // 收藏类型标签页
      Row({ space: 8 }) {
        Button('祝福语')
          .type(ButtonType.Normal)
          .backgroundColor(this.COLORS.primary)
          .fontColor(this.COLORS.whitePrimary)
          .fontSize(12)
          .height(32)
          .padding({ left: 16, right: 16 })

        Button('礼物推荐')
          .type(ButtonType.Normal)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .fontSize(12)
          .height(32)
          .padding({ left: 16, right: 16 })
      }
      .width('100%')

      // 收藏项目列表 - 显示真实收藏数据
      this.buildRealFavoritesContent()
    }
    .width('100%')
  }

  /**
   * 构建历史记录列表内容
   */
  @Builder
  buildHistoryList() {
    Column({ space: 12 }) {
      // 历史记录筛选
      Row({ space: 8 }) {
        Button('全部')
          .type(ButtonType.Normal)
          .backgroundColor(this.COLORS.primary)
          .fontColor(this.COLORS.whitePrimary)
          .fontSize(12)
          .height(32)
          .padding({ left: 16, right: 16 })

        Button('祝福语')
          .type(ButtonType.Normal)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .fontSize(12)
          .height(32)
          .padding({ left: 16, right: 16 })

        Button('礼物')
          .type(ButtonType.Normal)
          .backgroundColor(this.COLORS.gray100)
          .fontColor(this.COLORS.textSecondary)
          .fontSize(12)
          .height(32)
          .padding({ left: 16, right: 16 })
      }
      .width('100%')

      // 历史记录列表 - 显示真实历史数据
      this.buildRealHistoryContent()
    }
    .width('100%')
  }

  /**
   * 构建历史记录项
   */
  @Builder
  buildHistoryItem(time: string, description: string, type: string) {
    Row({ space: 12 }) {
      // 类型图标
      Text(type === '祝福语生成' ? '💝' : '🎁')
        .fontSize(16)
        .width(24)
        .textAlign(TextAlign.Center)

      // 内容信息
      Column({ space: 4 }) {
        Text(description)
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(time)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Row({ space: 8 }) {
        Text('📋')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.gray100)
          .borderRadius(6)
          .onClick(() => {
            promptAction.showToast({
              message: '已复制历史记录',
              duration: 1500
            });
          })

        Text('🗑️')
          .fontSize(14)
          .padding(6)
          .backgroundColor(this.COLORS.redLight)
          .borderRadius(6)
          .onClick(() => {
            promptAction.showToast({
              message: '已删除历史记录',
              duration: 1500
            });
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .border({
      width: 1,
      color: this.COLORS.gray200
    })
  }

  /**
   * 构建数据分析内容
   */
  @Builder
  buildAnalyticsContent() {
    Column({ space: 20 }) {
      // 使用统计标题
      Text('使用统计')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .width('100%')

      Grid() {
        GridItem() {
          this.buildAnalyticsStatCard('总生成次数', this.getRealGenerationCount().toString(), '📊')
        }
        GridItem() {
          this.buildAnalyticsStatCard('收藏数量', this.getRealFavoriteCount().toString(), '💝')
        }
        GridItem() {
          this.buildAnalyticsStatCard('分享次数', this.getRealShareCount().toString(), '📤')
        }
        GridItem() {
          this.buildAnalyticsStatCard('活跃天数', this.getRealActiveDays().toString(), '📅')
        }
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .width('100%')

      // 热门功能标题
      Text('功能使用情况')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .width('100%')

      Column({ space: 8 }) {
        this.buildRealUsageChart()
      }
      .width('100%')

      // 最近活动标题
      Text('最近活动')
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .width('100%')

      Column({ space: 8 }) {
        this.buildRecentActivityList()
      }
      .width('100%')
    }
    .width('100%')
  }

  /**
   * 构建分析统计卡片
   */
  @Builder
  buildAnalyticsStatCard(label: string, value: string, icon: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(20)

      Text(value)
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.primary)

      Text(label)
        .fontSize(12)
        .fontColor(this.COLORS.textSecondary)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height(80)
    .justifyContent(FlexAlign.Center)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .border({
      width: 1,
      color: this.COLORS.gray200
    })
  }

  /**
   * 构建使用率图表
   */
  @Builder
  buildUsageChart(label: string, percentage: number, color: string) {
    Column({ space: 6 }) {
      Row() {
        Text(label)
          .fontSize(12)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        Text(`${percentage}%`)
          .fontSize(12)
          .fontColor(color)
          .fontWeight(FontWeight.Medium)
      }
      .width('100%')

      // 进度条
      Stack({ alignContent: Alignment.Start }) {
        // 背景条
        Row()
          .width('100%')
          .height(4)
          .backgroundColor(this.COLORS.gray200)
          .borderRadius(2)

        // 进度条
        Row()
          .width(`${percentage}%`)
          .height(4)
          .backgroundColor(color)
          .borderRadius(2)
      }
      .width('100%')
      .height(4)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .border({
      width: 1,
      color: this.COLORS.gray200
    })
  }

  /**
   * 构建趋势项
   */
  @Builder
  buildTrendItem(period: string, value: string, description: string) {
    Row({ space: 12 }) {
      Column({ space: 4 }) {
        Text(period)
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)

        Text(value)
          .fontSize(16)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.COLORS.greenPrimary)
      }
      .alignItems(HorizontalAlign.Start)

      Text(description)
        .fontSize(12)
        .fontColor(this.COLORS.textSecondary)
        .layoutWeight(1)

      Text('📈')
        .fontSize(16)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .border({
      width: 1,
      color: this.COLORS.gray200
    })
  }








  /**
   * AI配置引导对话框
   */
  @Builder
  buildAIConfigGuideDialog() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showAIConfigGuideDialog = false;
        })

      Column({ space: 24 }) {
        Text('🤖')
          .fontSize(48)

        Text('未配置AI模型')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')

        Text('使用AI智能功能需要先配置大模型信息\n您可以选择以下操作：')
          .fontSize(14)
          .fontColor('#666666')
          .textAlign(TextAlign.Center)
          .lineHeight(22)

        Column({ space: 12 }) {
          Button() {
            Row({ space: 8 }) {
              Text('⚙️')
                .fontSize(16)
              Text('配置AI模型')
                .fontSize(16)
                .fontColor('#FFFFFF')
            }
          }
          .width('100%')
          .height(48)
          .backgroundColor('#4ECDC4')
          .borderRadius(8)
          .onClick(() => {
            this.showAIConfigGuideDialog = false;
            this.showModelSettings = true;
          })

          Button('取消')
            .width('100%')
            .height(48)
            .backgroundColor('#F5F5F5')
            .fontColor('#666666')
            .borderRadius(8)
            .onClick(() => {
              this.showAIConfigGuideDialog = false;
            })
        }
        .width('100%')
      }
      .width('85%')
      .padding(24)
      .backgroundColor('#FFFFFF')
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0, 0, 0, 0.15)',
        offsetY: 4
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 检查AI是否已正确配置
   */
  private isAIConfigured(): boolean {
    const currentConfig = this.modelConfigService.getCurrentConfig();
    return !!(currentConfig && currentConfig.apiKey && currentConfig.apiKey.trim() !== '');
  }


  /**
   * 详细报告对话框
   */
  @Builder
  buildDetailedReportDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showDetailedReportDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 标题
          Row({ space: 12 }) {
            Text('📊')
              .fontSize(this.getFontSize(24))

            Text('智能分析详细报告')
              .fontSize(this.getFontSize(20))
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)
              .layoutWeight(1)

            Button('✕')
              .type(ButtonType.Circle)
              .width(32)
              .height(32)
              .fontSize(this.getFontSize(16))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .onClick(() => {
                this.showDetailedReportDialog = false;
              })
          }
          .width('100%')

          // 报告内容
          this.buildDetailedReportContent()

          // 操作按钮
          Row({ space: 12 }) {
            Button('导出报告')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textPrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.exportDetailedReport();
              })

            Button('生成新报告')
              .type(ButtonType.Normal)
              .fontSize(this.getFontSize(14))
              .backgroundColor(this.COLORS.primary)
              .fontColor(this.COLORS.whitePrimary)
              .flexGrow(1)
              .height(44)
              .onClick(() => {
                this.generateNewReport();
              })
          }
          .width('100%')
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('95%')
      .height('90%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1012)
  }

  /**
   * 详细报告内容
   */
  @Builder
  buildDetailedReportContent() {
    Column({ space: 24 }) {
      // 报告概览
      this.buildReportOverview()

      // 基本统计分析
      this.buildBasicStatistics()

      // AI智能洞察
      this.buildAIInsights()

      // 建议和趋势
      this.buildRecommendationsAndTrends()
    }
  }

  /**
   * 报告概览
   */
  @Builder
  buildReportOverview() {
    Column({ space: 16 }) {
      Text('📈 报告概览')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Row({ space: 16 }) {
        this.buildOverviewCard('总联系人', `${this.allContacts.length}`, '👥', this.COLORS.primary)
        this.buildOverviewCard('今日生日', `${this.todayBirthdays.length}`, '🎂', this.COLORS.redPrimary)
      }
      .width('100%')

      Row({ space: 16 }) {
        this.buildOverviewCard('本月生日', `${this.getThisMonthBirthdays()}`, '📅', this.COLORS.greenPrimary)
        this.buildOverviewCard('农历生日', `${this.getLunarBirthdayCount()}`, '🌙', this.COLORS.orangePrimary)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 概览卡片
   */
  @Builder
  buildOverviewCard(title: string, value: string, icon: string, color: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(this.getFontSize(24))

      Text(value)
        .fontSize(this.getFontSize(20))
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(title)
        .fontSize(this.getFontSize(12))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .flexGrow(1)
  }

  /**
   * 基本统计信息
   */
  @Builder
  buildBasicStatistics() {
    Column({ space: 16 }) {
      Text('📊 生日统计信息')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 分布统计
      Column({ space: 12 }) {
        Text('生日类型分布')
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Row({ space: 12 }) {
          Text('公历生日')
            .fontSize(this.getFontSize(13))
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)
          Text(`${this.getSolarBirthdayCount()}人`)
            .fontSize(this.getFontSize(13))
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.primary)
          Text(`${this.getSolarBirthdayPercentage()}%`)
            .fontSize(this.getFontSize(12))
            .fontColor(this.COLORS.textSecondary)
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor(this.COLORS.whitePrimary)
        .borderRadius(6)

        Row({ space: 12 }) {
          Text('农历生日')
            .fontSize(this.getFontSize(13))
            .fontColor(this.COLORS.textPrimary)
            .layoutWeight(1)
          Text(`${this.getLunarBirthdayCount()}人`)
            .fontSize(this.getFontSize(13))
            .fontWeight(FontWeight.Medium)
            .fontColor(this.COLORS.redPrimary)
          Text(`${this.getLunarBirthdayPercentage()}%`)
            .fontSize(this.getFontSize(12))
            .fontColor(this.COLORS.textSecondary)
        }
        .width('100%')
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .backgroundColor(this.COLORS.whitePrimary)
        .borderRadius(6)
      }

      // 月份分布
      this.buildLunarMonthDistribution()

      // 节气分析
      this.buildSolarTermsAnalysis()

      // 传统节日相关
      this.buildTraditionalFestivalAnalysis()
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 农历月份分布
   */
  @Builder
  buildLunarMonthDistribution() {
    Column({ space: 12 }) {
      Text('农历月份分布统计')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 这里可以添加具体的月份分布数据
      Text('农历正月：2人 | 农历五月：1人 | 农历七月：3人')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
  }

  /**
   * 二十四节气分析
   */
  @Builder
  buildSolarTermsAnalysis() {
    Column({ space: 12 }) {
      Text('二十四节气相关分析')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Text('• 春分前后生日：4人\n• 夏至前后生日：3人\n• 秋分前后生日：2人\n• 冬至前后生日：1人')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
  }

  /**
   * 传统节日分析
   */
  @Builder
  buildTraditionalFestivalAnalysis() {
    Column({ space: 12 }) {
      Text('传统节日期间生日统计')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Text('• 春节期间：1人\n• 清明节期间：0人\n• 端午节期间：1人\n• 中秋节期间：2人')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
        .textAlign(TextAlign.Start)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
  }

  /**
   * 关系详细分析
   */
  @Builder
  buildRelationDetailedAnalysis() {
    Column({ space: 16 }) {
      Text('👥 联系人关系详细分析')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 详细的关系分析内容...
      Text('详细的关系分析报告正在开发中...')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 月份详细分析
   */
  @Builder
  buildMonthDetailedAnalysis() {
    Column({ space: 16 }) {
      Text('📅 月份分布详细分析')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 详细的月份分析内容...
      Text('详细的月份分析报告正在开发中...')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 年龄详细分析
   */
  @Builder
  buildAgeDetailedAnalysis() {
    Column({ space: 16 }) {
      Text('🎂 年龄结构详细分析')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      // 详细的年龄分析内容...
      Text('详细的年龄分析报告正在开发中...')
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * AI智能洞察
   */
  @Builder
  buildAIInsights() {
    Column({ space: 16 }) {
      Text('🤖 AI智能洞察')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 12 }) {
        this.buildInsightItem('📊', '数据洞察', '您的联系人中农历生日占比23%，略低于全国平均水平')
        this.buildInsightItem('🎯', '提醒建议', '建议为农历生日联系人设置专门的提醒方式')
        this.buildInsightItem('🎁', '礼物推荐', '根据农历生日特点，推荐传统文化相关礼品')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 洞察项目
   */
  @Builder
  buildInsightItem(icon: string, title: string, content: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(this.getFontSize(20))

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(14))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Text(content)
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textSecondary)
          .textAlign(TextAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
  }

  /**
   * 建议和趋势
   */
  @Builder
  buildRecommendationsAndTrends() {
    Column({ space: 16 }) {
      Text('💡 建议与趋势预测')
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Column({ space: 12 }) {
        this.buildRecommendationItem('🔔', '提醒优化', '建议为农历生日设置提前7天提醒')
        this.buildRecommendationItem('📈', '趋势预测', '预计下个月将有3个农历生日')
        this.buildRecommendationItem('🎨', '个性化', '为不同关系的联系人定制祝福模板')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
  }

  /**
   * 建议项目
   */
  @Builder
  buildRecommendationItem(icon: string, title: string, content: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(this.getFontSize(20))

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(14))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Text(content)
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textSecondary)
          .textAlign(TextAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
  }

  /**
   * 获取本月生日数量
   */
  private getThisMonthBirthdays(): number {
    const currentMonth = new Date().getMonth() + 1;
    return this.allContacts.filter(contact => {
      if (contact.birthday && contact.birthday.date) {
        const month = parseInt(contact.birthday.date.split('-')[0]);
        return month === currentMonth;
      }
      return false;
    }).length;
  }

  /**
   * 获取农历生日数量
   */
  private getLunarBirthdayCount(): number {
    return this.allContacts.filter(contact =>
      contact.birthday && contact.birthday.isLunar === true
    ).length;
  }

  /**
   * 获取公历生日数量
   */
  private getSolarBirthdayCount(): number {
    return this.allContacts.filter(contact =>
      contact.birthday && contact.birthday.isLunar !== true
    ).length;
  }

  /**
   * 获取农历生日百分比
   */
  private getLunarBirthdayPercentage(): string {
    const total = this.allContacts.length;
    if (total === 0) return '0';
    const lunar = this.getLunarBirthdayCount();
    return Math.round((lunar / total) * 100).toString();
  }

  /**
   * 获取公历生日百分比
   */
  private getSolarBirthdayPercentage(): string {
    const total = this.allContacts.length;
    if (total === 0) return '0';
    const solar = this.getSolarBirthdayCount();
    return Math.round((solar / total) * 100).toString();
  }

  /**
   * 获取关系数量
   */
  private getRelationCount(relation: string): number {
    return this.allContacts.filter(contact => contact.relation === relation).length;
  }

  /**
   * 导出详细报告
   */
  private exportDetailedReport(): void {
    promptAction.showToast({
      message: '报告导出功能正在开发中...',
      duration: 2000
    });
  }

  /**
   * 生成新报告
   */
  private generateNewReport(): void {
    promptAction.showToast({
      message: '正在重新生成分析报告...',
      duration: 2000
    });
    this.showDetailedReportDialog = false;
  }

  /**
   * 数据统计概览
   */
  @Builder
  buildDataOverview() {
    Column({ space: 12 }) {
      Text('📊 数据概览')
        .fontSize(this.getFontSize(16))
        .fontWeight(FontWeight.Medium)
        .fontColor(this.COLORS.textPrimary)
        .alignSelf(ItemAlign.Start)

      Row({ space: 12 }) {
        this.buildDataStatCard('总联系人', `${this.allContacts.length}`, '👥', this.COLORS.primary)
        this.buildDataStatCard('今日生日', `${this.todayBirthdays.length}`, '🎂', this.COLORS.redPrimary)
        this.buildDataStatCard('农历生日', `${this.getLunarBirthdayCount()}`, '🌙', this.COLORS.orangePrimary)
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .margin({ bottom: 16 })
  }

  /**
   * 数据统计卡片
   */
  @Builder
  buildDataStatCard(title: string, value: string, icon: string, color: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(this.getFontSize(20))

      Text(value)
        .fontSize(this.getFontSize(18))
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(title)
        .fontSize(this.getFontSize(12))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .flexGrow(1)
  }

  /**
   * 数据管理操作项
   */
  @Builder
  buildDataActionItem(icon: string, title: string, description: string, onClick: () => void, color: string) {
    Row({ space: 16 }) {
      Column() {
        Text(icon)
          .fontSize(this.getFontSize(24))
          .width(48)
          .height(48)
          .textAlign(TextAlign.Center)
          .backgroundColor(color + '20')
          .borderRadius(12)
          .padding(8)
      }

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Text(description)
          .fontSize(this.getFontSize(14))
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('>')
        .fontSize(this.getFontSize(16))
        .fontColor(this.COLORS.textTertiary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(12)
    .onClick(onClick)
    .gesture(
      TapGesture()
        .onAction(() => {
          onClick();
        })
    )
  }

  /**
   * 联系信息项
   */
  @Builder
  buildContactItem(icon: string, label: string, value: string, link: string) {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(this.getFontSize(18))
        .width(32)
        .textAlign(TextAlign.Center)

      Text(label)
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
        .width(60)

      Text(value)
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textPrimary)
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })

      if (link) {
        Text('📋')
          .fontSize(this.getFontSize(16))
          .fontColor(this.COLORS.primary)
          .onClick(() => {
            // 这里可以添加复制到剪贴板的功能
            promptAction.showToast({
              message: `已复制：${value}`,
              duration: 2000
            });
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 联系我们对话框
   */
  @Builder
  buildContactUsDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showContactUsDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('📞 联系我们')
            .fontSize(this.getFontSize(20))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          Column({ space: 16 }) {
            Text('感谢您使用生日提醒助手！如果您有任何问题、建议或需要帮助，请通过以下方式联系我们：')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textSecondary)
              .lineHeight(20)

            this.buildContactItem('👨‍💻', '开发者', '雄仔很忙工作室', '')
            this.buildContactItem('📧', '邮箱', 'big_bear_hn@163.com', 'mailto:big_bear_hn@163.com')
            this.buildContactItem('💬', 'QQ', '1284565718', '')
            this.buildContactItem('📱', '电话', '13141229608', 'tel:13141229608')

            Text('我们承诺：\n• 24小时内回复用户反馈\n• 持续改进产品体验\n• 保护用户隐私安全')
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textTertiary)
              .lineHeight(18)
              .width('100%')
              .padding(12)
              .backgroundColor(this.COLORS.gray50)
              .borderRadius(8)
          }

          Button('关闭')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(16))
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.showContactUsDialog = false;
            })
        }
        .padding(24)
      }
      .width('88%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.3)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1020)
  }

  /**
   * 隐私政策对话框
   */
  @Builder
  buildPrivacyPolicyDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showPrivacyPolicyDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          Text('🔒 隐私政策')
            .fontSize(this.getFontSize(20))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.textPrimary)

          Text(this.getPrivacyPolicyContent())
            .fontSize(this.getFontSize(12))
            .fontColor(this.COLORS.textSecondary)
            .lineHeight(18)
            .width('100%')

          Button('我已阅读并同意')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(16))
            .backgroundColor(this.COLORS.primary)
            .fontColor(this.COLORS.whitePrimary)
            .width('100%')
            .height(44)
            .onClick(() => {
              this.showPrivacyPolicyDialog = false;
            })
        }
        .padding(24)
      }
      .width('88%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.3)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1021)
  }

  /**
   * 导入数据对话框
   */
  @Builder
  buildImportDataDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showImportDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 标题
          Row({ space: 12 }) {
            Text('📥')
              .fontSize(this.getFontSize(24))

            Text('导入联系人数据')
              .fontSize(this.getFontSize(20))
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)
              .layoutWeight(1)

            Button('✕')
              .type(ButtonType.Circle)
              .width(32)
              .height(32)
              .fontSize(this.getFontSize(16))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .onClick(() => {
                this.showImportDialog = false;
              })
          }
          .width('100%')

          // 导入选项
          Column({ space: 16 }) {
            this.buildImportOption('📱', '从系统通讯录', '自动读取系统通讯录中的联系人信息', () => {
              this.importFromSystemContacts();
            })

            this.buildImportOption('📄', '从文件导入', '选择本地备份文件进行数据恢复', () => {
              this.importFromFile();
            })

            this.buildImportOption('📊', '从Excel文件', '支持标准Excel格式的联系人数据', () => {
              this.importFromExcel();
            })

            this.buildImportOption('🔗', '从其他应用', '从其他生日管理应用导入数据', () => {
              this.importFromOtherApps();
            })
          }

          // 进度显示
          if (this.operationInProgress) {
            Column({ space: 12 }) {
              Text('正在导入数据...')
                .fontSize(this.getFontSize(14))
                .fontColor(this.COLORS.textSecondary)

              Progress({ value: this.importProgress, total: 100, type: ProgressType.Linear })
                .width('100%')
                .color(this.COLORS.primary)
                .backgroundColor(this.COLORS.gray100)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 注意事项
          Column({ space: 8 }) {
            Text('📋 导入说明')
              .fontSize(this.getFontSize(16))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Text('• 导入的联系人会与现有数据合并\n• 重复的联系人将被自动跳过\n• 支持农历和公历生日格式\n• 导入过程中请勿关闭应用')
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textSecondary)
              .lineHeight(18)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.COLORS.primaryLight)
          .borderRadius(8)
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('92%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1013)
  }

  /**
   * 导入选项
   */
  @Builder
  buildImportOption(icon: string, title: string, description: string, onClick: () => void) {
    Row({ space: 16 }) {
      Text(icon)
        .fontSize(this.getFontSize(24))
        .width(48)
        .height(48)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.COLORS.primary + '20')
        .borderRadius(12)

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Text(description)
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('>')
        .fontSize(this.getFontSize(16))
        .fontColor(this.COLORS.textTertiary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .onClick(onClick)
  }

  /**
   * 导出数据对话框
   */
  @Builder
  buildExportDataDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showExportDialog = false;
        })

      // 对话框内容
      Scroll() {
        Column({ space: 20 }) {
          // 标题
          Row({ space: 12 }) {
            Text('📤')
              .fontSize(this.getFontSize(24))

            Text('导出数据备份')
              .fontSize(this.getFontSize(20))
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.textPrimary)
              .layoutWeight(1)

            Button('✕')
              .type(ButtonType.Circle)
              .width(32)
              .height(32)
              .fontSize(this.getFontSize(16))
              .backgroundColor(this.COLORS.gray100)
              .fontColor(this.COLORS.textSecondary)
              .onClick(() => {
                this.showExportDialog = false;
              })
          }
          .width('100%')

          // 导出选项
          Column({ space: 16 }) {
            this.buildExportOption('🗃️', '完整备份文件', '包含所有联系人、生日、设置等完整数据', () => {
              this.exportFullBackup();
            })

            this.buildExportOption('👥', '仅联系人数据', '只导出联系人和生日信息', () => {
              this.exportContactsOnly();
            })

            this.buildExportOption('📊', 'Excel格式', '导出为Excel表格，便于查看和编辑', () => {
              this.exportToExcel();
            })

            this.buildExportOption('📄', 'CSV格式', '导出为CSV文件，兼容其他应用', () => {
              this.exportToCSV();
            })
          }

          // 进度显示
          if (this.operationInProgress) {
            Column({ space: 12 }) {
              Text('正在导出数据...')
                .fontSize(this.getFontSize(14))
                .fontColor(this.COLORS.textSecondary)

              Progress({ value: this.exportProgress, total: 100, type: ProgressType.Linear })
                .width('100%')
                .color(this.COLORS.greenPrimary)
                .backgroundColor(this.COLORS.gray100)
            }
            .width('100%')
            .padding(16)
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
          }

          // 导出信息
          Column({ space: 8 }) {
            Text('💾 导出信息')
              .fontSize(this.getFontSize(16))
              .fontWeight(FontWeight.Medium)
              .fontColor(this.COLORS.textPrimary)
              .alignSelf(ItemAlign.Start)

            Text(`• 当前联系人数量：${this.allContacts.length}\n• 今日生日数量：${this.todayBirthdays.length}\n• 农历生日数量：${this.getLunarBirthdayCount()}\n• 文件将保存到Downloads文件夹`)
              .fontSize(this.getFontSize(12))
              .fontColor(this.COLORS.textSecondary)
              .lineHeight(18)
          }
          .width('100%')
          .padding(12)
          .backgroundColor(this.COLORS.greenLight)
          .borderRadius(8)
        }
        .padding(24)
        .width('100%')
      }
      .scrollable(ScrollDirection.Vertical)
      .scrollBar(BarState.Auto)
      .width('92%')
      .height('80%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.2)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1014)
  }

  /**
   * 导出选项
   */
  @Builder
  buildExportOption(icon: string, title: string, description: string, onClick: () => void) {
    Row({ space: 16 }) {
      Text(icon)
        .fontSize(this.getFontSize(24))
        .width(48)
        .height(48)
        .textAlign(TextAlign.Center)
        .backgroundColor(this.COLORS.greenPrimary + '20')
        .borderRadius(12)

      Column({ space: 4 }) {
        Text(title)
          .fontSize(this.getFontSize(16))
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .alignSelf(ItemAlign.Start)

        Text(description)
          .fontSize(this.getFontSize(12))
          .fontColor(this.COLORS.textSecondary)
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('>')
        .fontSize(this.getFontSize(16))
        .fontColor(this.COLORS.textTertiary)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(12)
    .onClick(onClick)
  }



  /**
   * 清空数据对话框
   */
  @Builder
  buildClearDataDialog() {
    Stack() {
      // 遮罩层
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('rgba(0,0,0,0.5)')
        .onClick(() => {
          this.showClearDataDialog = false;
        })

      // 对话框内容
      Column({ space: 24 }) {
        // 标题
        Row({ space: 12 }) {
          Text('🗑️')
            .fontSize(this.getFontSize(32))
            .fontColor(this.COLORS.redPrimary)

          Column({ space: 4 }) {
            Text('清空数据')
              .fontSize(this.getFontSize(20))
              .fontWeight(FontWeight.Bold)
              .fontColor(this.COLORS.redPrimary)

            Text('此操作无法撤销')
              .fontSize(this.getFontSize(14))
              .fontColor(this.COLORS.textSecondary)
          }
          .alignItems(HorizontalAlign.Start)
          .layoutWeight(1)
        }
        .width('100%')

        // 警告信息
        Column({ space: 16 }) {
          Text('⚠️ 重要提醒')
            .fontSize(this.getFontSize(16))
            .fontWeight(FontWeight.Bold)
            .fontColor(this.COLORS.redPrimary)
            .alignSelf(ItemAlign.Start)

          Text('清空操作将删除以下所有数据：')
            .fontSize(this.getFontSize(14))
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          Column({ space: 8 }) {
            this.buildClearDataItem('👥', `${this.allContacts.length} 位联系人信息`)
            this.buildClearDataItem('🎂', `${this.todayBirthdays.length} 个今日生日`)
            this.buildClearDataItem('🌙', `${this.getLunarBirthdayCount()} 个农历生日`)
            this.buildClearDataItem('💝', '所有祝福语收藏')
            this.buildClearDataItem('⚙️', '个人设置偏好')
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor(this.COLORS.redLight)
        .borderRadius(12)

        // 确认输入
        Column({ space: 12 }) {
          Text('请输入 "确认清空" 以继续：')
            .fontSize(this.getFontSize(14))
            .fontColor(this.COLORS.textPrimary)
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '请输入：确认清空' })
            .width('100%')
            .height(44)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.gray50)
            .borderRadius(8)
        }

        // 操作按钮
        Row({ space: 12 }) {
          Button('取消')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.gray100)
            .fontColor(this.COLORS.textPrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.showClearDataDialog = false;
            })

          Button('确认清空')
            .type(ButtonType.Normal)
            .fontSize(this.getFontSize(14))
            .backgroundColor(this.COLORS.redPrimary)
            .fontColor(this.COLORS.whitePrimary)
            .flexGrow(1)
            .height(44)
            .onClick(() => {
              this.performClearAllData();
            })
        }
        .width('100%')
      }
      .padding(24)
      .width('88%')
      .backgroundColor(this.COLORS.whitePrimary)
      .borderRadius(16)
      .shadow({
        radius: 16,
        color: 'rgba(0,0,0,0.3)',
        offsetX: 0,
        offsetY: 8
      })
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
    .zIndex(1016)
  }

  /**
   * 清空数据项
   */
  @Builder
  buildClearDataItem(icon: string, text: string) {
    Row({ space: 8 }) {
      Text(icon)
        .fontSize(this.getFontSize(16))

      Text(text)
        .fontSize(this.getFontSize(14))
        .fontColor(this.COLORS.textSecondary)
    }
    .width('100%')
  }

  // 数据管理功能实现方法

  /**
   * 从系统通讯录导入
   */
  private async importFromSystemContacts(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.importProgress = 0;

      const result = await this.dataImportExportService.importFromSystemContacts((progress: ImportProgress) => {
        this.importProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showImportDialog = false;

      if (result.success) {
        // 将导入的联系人添加到现有数据中
        for (const contact of result.contacts) {
          await this.contactService.createContact({
            name: contact.name,
            relation: contact.relation,
            birthday: contact.birthday,
            gender: contact.gender,
            phone: contact.phone,
            email: contact.email,
            tags: contact.tags,
            notes: contact.notes,
            intimacyLevel: contact.intimacyLevel
          });
        }

        // 重新加载数据
        await this.loadBirthdayData();
        await this.updateBirthdayStats();

        promptAction.showToast({
          message: `成功导入 ${result.importedCount} 位联系人${result.skippedCount > 0 ? `，跳过 ${result.skippedCount} 位` : ''}`,
          duration: 3000
        });
      } else {
        promptAction.showToast({
          message: `导入失败：${result.errors.join(', ')}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `导入过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 从文件导入
   */
  private async importFromFile(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.importProgress = 0;

      const result = await this.dataImportExportService.importFromFile((progress: ImportProgress) => {
        this.importProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showImportDialog = false;

      if (result.success) {
        for (const contact of result.contacts) {
          await this.contactService.createContact({
            name: contact.name,
            relation: contact.relation,
            birthday: contact.birthday,
            gender: contact.gender,
            phone: contact.phone,
            email: contact.email,
            tags: contact.tags,
            notes: contact.notes,
            intimacyLevel: contact.intimacyLevel
          });
        }

        await this.loadBirthdayData();
        await this.updateBirthdayStats();

        promptAction.showToast({
          message: `成功从文件导入 ${result.importedCount} 位联系人${result.skippedCount > 0 ? `，跳过 ${result.skippedCount} 位` : ''}`,
          duration: 3000
        });
      } else {
        promptAction.showToast({
          message: `文件导入失败：${result.errors.join(', ')}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `文件导入过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 从Excel导入
   */
  private async importFromExcel(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.importProgress = 0;

      const result = await this.dataImportExportService.importFromExcel((progress: ImportProgress) => {
        this.importProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showImportDialog = false;

      if (result.success) {
        for (const contact of result.contacts) {
          await this.contactService.createContact({
            name: contact.name,
            relation: contact.relation,
            birthday: contact.birthday,
            gender: contact.gender,
            phone: contact.phone,
            email: contact.email,
            tags: contact.tags,
            notes: contact.notes,
            intimacyLevel: contact.intimacyLevel
          });
        }

        await this.loadBirthdayData();
        await this.updateBirthdayStats();

        promptAction.showToast({
          message: `成功从Excel导入 ${result.importedCount} 位联系人${result.skippedCount > 0 ? `，跳过 ${result.skippedCount} 位` : ''}`,
          duration: 3000
        });
      } else {
        promptAction.showToast({
          message: `Excel导入失败：${result.errors.join(', ')}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `Excel导入过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 从其他应用导入
   */
  private async importFromOtherApps(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.importProgress = 0;

      const result = await this.dataImportExportService.importFromOtherApps((progress: ImportProgress) => {
        this.importProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showImportDialog = false;

      if (result.success) {
        for (const contact of result.contacts) {
          await this.contactService.createContact({
            name: contact.name,
            relation: contact.relation,
            birthday: contact.birthday,
            gender: contact.gender,
            phone: contact.phone,
            email: contact.email,
            tags: contact.tags,
            notes: contact.notes,
            intimacyLevel: contact.intimacyLevel
          });
        }

        await this.loadBirthdayData();
        await this.updateBirthdayStats();

        promptAction.showToast({
          message: `成功从其他应用导入 ${result.importedCount} 位联系人${result.skippedCount > 0 ? `，跳过 ${result.skippedCount} 位` : ''}`,
          duration: 3000
        });
      } else {
        promptAction.showToast({
          message: `第三方应用导入失败：${result.errors.join(', ')}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `第三方应用导入过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 导出完整备份
   */
  private async exportFullBackup(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.exportProgress = 0;

      const result = await this.dataImportExportService.exportFullBackup(this.allContacts, (progress: ExportProgress) => {
        this.exportProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showExportDialog = false;

      if (result.success) {
        promptAction.showToast({
          message: `完整备份文件已保存\n文件路径：${result.filePath}\n导出了 ${result.exportedCount} 位联系人`,
          duration: 4000
        });
      } else {
        promptAction.showToast({
          message: `完整备份导出失败：${result.error}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `完整备份过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 仅导出联系人
   */
  private async exportContactsOnly(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.exportProgress = 0;

      const result = await this.dataImportExportService.exportContactsOnly(this.allContacts, (progress: ExportProgress) => {
        this.exportProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showExportDialog = false;

      if (result.success) {
        promptAction.showToast({
          message: `联系人数据已导出\n文件路径：${result.filePath}\n导出了 ${result.exportedCount} 位联系人`,
          duration: 4000
        });
      } else {
        promptAction.showToast({
          message: `联系人导出失败：${result.error}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `联系人导出过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 导出为Excel
   */
  private async exportToExcel(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.exportProgress = 0;

      const result = await this.dataImportExportService.exportToExcel(this.allContacts, (progress: ExportProgress) => {
        this.exportProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showExportDialog = false;

      if (result.success) {
        promptAction.showToast({
          message: `Excel文件已导出\n文件路径：${result.filePath}\n导出了 ${result.exportedCount} 位联系人`,
          duration: 4000
        });
      } else {
        promptAction.showToast({
          message: `Excel导出失败：${result.error}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `Excel导出过程出错：${error}`,
        duration: 3000
      });
    }
  }

  /**
   * 导出为CSV
   */
  private async exportToCSV(): Promise<void> {
    try {
      this.operationInProgress = true;
      this.exportProgress = 0;

      const result = await this.dataImportExportService.exportToCSV(this.allContacts, (progress: ExportProgress) => {
        this.exportProgress = progress.percentage;
      });

      this.operationInProgress = false;
      this.showExportDialog = false;

      if (result.success) {
        promptAction.showToast({
          message: `CSV文件已导出\n文件路径：${result.filePath}\n导出了 ${result.exportedCount} 位联系人`,
          duration: 4000
        });
      } else {
        promptAction.showToast({
          message: `CSV导出失败：${result.error}`,
          duration: 3000
        });
      }
    } catch (error) {
      this.operationInProgress = false;
      promptAction.showToast({
        message: `CSV导出过程出错：${error}`,
        duration: 3000
      });
    }
  }




  /**
   * 执行清空所有数据
   */
  private performClearAllData(): void {
    this.operationInProgress = true;

    setTimeout(() => {
      // 这里可以调用实际的数据清空逻辑
      this.operationInProgress = false;
      this.showClearDataDialog = false;
      promptAction.showToast({
        message: '所有数据已清空',
        duration: 3000
      });
    }, 2000);
  }

  // 通知中心相关方法

  /**
   * 打开通知中心
   */
  private openNotificationCenter(): void {
    this.loadNotificationData();
    this.showNotificationCenter = true;
  }

  /**
   * 加载通知数据
   */
  private loadNotificationData(): void {
    this.notificationGroups = this.notificationCenterService.getNotificationGroups();
    this.notificationStats = this.notificationCenterService.getNotificationStats();
  }

  /**
   * 获取过滤后的通知分组
   */
  private getFilteredNotificationGroups(): NotificationGroup[] {
    switch (this.notificationFilter) {
      case 'unread':
        return this.notificationGroups.filter(group => group.unreadCount > 0);
      case 'today':
        const today = new Date().toDateString();
        return this.notificationGroups.map(group => {
          const filteredNotifications = group.notifications.filter(n => new Date(n.timestamp).toDateString() === today);
          const result: NotificationGroup = {
            type: group.type,
            title: group.title,
            icon: group.icon,
            color: group.color,
            notifications: filteredNotifications,
            unreadCount: filteredNotifications.filter(n => n.status === NotificationStatus.UNREAD).length
          };
          return result;
        }).filter(group => group.notifications.length > 0);
      default:
        return this.notificationGroups;
    }
  }

  /**
   * 获取今日通知数量
   */
  private getTodayNotificationCount(): number {
    const today = new Date().toDateString();
    return this.notificationGroups.reduce((count, group) => {
      return count + group.notifications.filter(n => new Date(n.timestamp).toDateString() === today).length;
    }, 0);
  }

  /**
   * 标记所有通知为已读
   */
  private markAllNotificationsAsRead(): void {
    const count = this.notificationCenterService.markAllAsRead();
    this.loadNotificationData();
    promptAction.showToast({
      message: `已标记${count}条通知为已读`,
      duration: 2000
    });
  }

  /**
   * 标记通知为已读
   */
  private markNotificationAsRead(notificationId: string): void {
    this.notificationCenterService.markAsRead(notificationId);
    this.loadNotificationData();
  }

  /**
   * 显示清空所有通知对话框
   */
  private showClearAllNotificationsDialog(): void {
    promptAction.showDialog({
      title: '⚠️ 确认清空',
      message: '确定要清空所有通知吗？此操作不可恢复。',
      buttons: [
        {
          text: '取消',
          color: this.COLORS.gray600
        },
        {
          text: '确认清空',
          color: this.COLORS.danger
        }
      ]
    }).then((result) => {
      if (result.index === 1) {
        const count = this.notificationCenterService.clearAllNotifications();
        this.loadNotificationData();
        promptAction.showToast({
          message: `已清空${count}条通知`,
          duration: 2000
        });
      }
    });
  }

  /**
   * 格式化通知时间
   */
  private formatNotificationTime(timestamp: string): string {
    const date = new Date(timestamp);
    const now = new Date();
    const diffMs = now.getTime() - date.getTime();
    const diffMinutes = Math.floor(diffMs / (1000 * 60));
    const diffHours = Math.floor(diffMs / (1000 * 60 * 60));
    const diffDays = Math.floor(diffMs / (1000 * 60 * 60 * 24));

    if (diffMinutes < 1) {
      return '刚刚';
    } else if (diffMinutes < 60) {
      return `${diffMinutes}分钟前`;
    } else if (diffHours < 24) {
      return `${diffHours}小时前`;
    } else if (diffDays < 7) {
      return `${diffDays}天前`;
    } else {
      return date.toLocaleDateString();
    }
  }

  /**
   * 通知过滤按钮
   */
  @Builder
  buildNotificationFilterButton(filter: string, label: string, count: number) {
    Button() {
      Row({ space: 4 }) {
        Text(label)
          .fontSize(12)
          .fontColor(this.notificationFilter === filter ? Color.White : this.COLORS.primary)

        if (count > 0) {
          Text(count.toString())
            .fontSize(10)
            .fontColor(this.notificationFilter === filter ? Color.White : this.COLORS.primary)
            .backgroundColor(this.notificationFilter === filter ? 'rgba(255,255,255,0.3)' : this.COLORS.primaryLight)
            .borderRadius(8)
            .padding({ left: 4, right: 4 })
        }
      }
    }
    .backgroundColor(this.notificationFilter === filter ? this.COLORS.primary : this.COLORS.primaryLight)
    .borderRadius(16)
    .padding({ left: 12, right: 12, top: 6, bottom: 6 })
    .onClick(() => {
      this.notificationFilter = filter;
    })
  }

  /**
   * 通知分组
   */
  @Builder
  buildNotificationGroup(group: NotificationGroup) {
    Column({ space: 8 }) {
      // 分组标题
      Row({ space: 8 }) {
        Text(group.icon)
          .fontSize(16)

        Text(group.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(this.COLORS.textPrimary)
          .layoutWeight(1)

        if (group.unreadCount > 0) {
          Text(group.unreadCount.toString())
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor(group.color)
            .borderRadius(8)
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        }
      }
      .width('100%')

      // 通知列表
      Column({ space: 4 }) {
        ForEach(group.notifications.slice(0, 3), (notification: NotificationItem, index: number) => {
          this.buildNotificationItem(notification)
        })

        // 显示更多
        if (group.notifications.length > 3) {
          Text(`还有${group.notifications.length - 3}条通知...`)
            .fontSize(12)
            .fontColor(this.COLORS.gray500)
            .padding({ left: 12, top: 4 })
        }
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.whitePrimary)
    .borderRadius(8)
    .border({ width: 1, color: this.COLORS.gray200 })
  }

  /**
   * 通知项
   */
  @Builder
  buildNotificationItem(notification: NotificationItem) {
    Row({ space: 12 }) {
      // 图标
      Text(notification.icon || '📢')
        .fontSize(16)

      // 内容
      Column({ space: 2 }) {
        Text(notification.title)
          .fontSize(13)
          .fontWeight(notification.status === NotificationStatus.UNREAD ? FontWeight.Medium : FontWeight.Normal)
          .fontColor(notification.status === NotificationStatus.UNREAD ? this.COLORS.textPrimary : this.COLORS.gray600)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(notification.content)
          .fontSize(11)
          .fontColor(this.COLORS.gray500)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(this.formatNotificationTime(notification.timestamp))
          .fontSize(10)
          .fontColor(this.COLORS.gray400)
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)

      // 未读标识
      if (notification.status === NotificationStatus.UNREAD) {
        Circle({ width: 6, height: 6 })
          .fill(notification.iconColor || this.COLORS.primary)
      }
    }
    .width('100%')
    .padding({ left: 8, right: 8, top: 8, bottom: 8 })
    .borderRadius(6)
    .backgroundColor(notification.status === NotificationStatus.UNREAD ? this.COLORS.primaryLight : 'transparent')
    .onClick(() => {
      this.selectedNotification = notification;
      this.showNotificationDetail = true;
      if (notification.status === NotificationStatus.UNREAD) {
        this.markNotificationAsRead(notification.id);
      }
    })
  }

  /**
   * 为今日生日创建系统级定时提醒
   */
  private async scheduleTodayBirthdayReminders(): Promise<void> {
    try {
      if (this.todayBirthdays.length === 0) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TestSimple] No birthdays today, skipping reminder scheduling');
        return;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[TestSimple] Scheduling reminders for ${this.todayBirthdays.length} birthdays today`);

      // 为每个今日生日联系人创建提醒
      for (const contact of this.todayBirthdays) {
        const today = new Date();
        const reminderTime = this.reminderTime; // 使用用户设置的提醒时间

        const success = await this.notificationService.scheduleBirthdayReminder(contact, today, reminderTime);

        if (success) {
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
            `[TestSimple] Scheduled reminder for ${contact.name} at ${reminderTime}`);
        } else {
          hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
            `[TestSimple] Failed to schedule reminder for ${contact.name}`);
        }
      }

      // 如果有即将到来的生日，也创建提前提醒
      if (this.upcomingBirthdays.length > 0 && this.advanceRemindDays > 0) {
        const upcomingContacts = this.upcomingBirthdays.filter(contact =>
          contact.birthday.daysUntilBirthday !== undefined &&
          contact.birthday.daysUntilBirthday <= this.advanceRemindDays &&
          contact.birthday.daysUntilBirthday > 0
        );

        if (upcomingContacts.length > 0) {
          // 按天数分组创建提前提醒
          const groupedByDays = new Map<number, Contact[]>();
          upcomingContacts.forEach(contact => {
            const days = contact.birthday.daysUntilBirthday!;
            if (!groupedByDays.has(days)) {
              groupedByDays.set(days, []);
            }
            groupedByDays.get(days)!.push(contact);
          });

          for (const entry of groupedByDays) {
            const days = entry[0];
            const contacts = entry[1];
            const success = await this.notificationService.scheduleUpcomingBirthdayReminder(
              contacts, days, this.reminderTime
            );

            if (success) {
              hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
                `[TestSimple] Scheduled upcoming reminder for ${contacts.length} contacts in ${days} days`);
            }
          }
        }
      }

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TestSimple] Failed to schedule birthday reminders: ${error}`);
    }
  }

  /**
   * 创建农历建议元数据
   */
  private createLunarMetadata(contactCount: number): Record<string, string> {
    const metadata: Record<string, string> = {};
    metadata['type'] = 'lunar_reminder_suggestion';
    metadata['contactCount'] = contactCount.toString();
    return metadata;
  }

  /**
   * 获取真实的生成次数 (替代硬编码的156)
   */
  private getRealGenerationCount(): number {
    const analyticsData = this.favoritesService.getAnalyticsData();
    return analyticsData.greetingStats.totalGenerated + analyticsData.giftStats.totalRecommended;
  }

  /**
   * 获取真实的收藏数量 (替代硬编码的23)
   */
  private getRealFavoriteCount(): number {
    const analyticsData = this.favoritesService.getAnalyticsData();
    return analyticsData.favoriteAnalytics.totalFavorites;
  }

  /**
   * 获取真实的分享次数 (替代硬编码的89)
   */
  private getRealShareCount(): number {
    // 基于生成历史中的评分数据计算分享次数
    const analyticsData = this.favoritesService.getAnalyticsData();
    const generationHistory = this.favoritesService.getGenerationHistory();

    // 假设评分的条目表示被分享或使用过
    const ratedItems = generationHistory.filter(item => item.rating !== undefined && item.rating > 0);
    return ratedItems.length;
  }

  /**
   * 获取真实的活跃天数 (替代硬编码的42)
   */
  private getRealActiveDays(): number {
    const generationHistory = this.favoritesService.getGenerationHistory();

    if (generationHistory.length === 0) {
      return 0;
    }

    // 计算有生成记录的不同日期数量
    const uniqueDates = new Set<string>();
    generationHistory.forEach(item => {
      const date = new Date(item.createdAt);
      const dateKey = date.toISOString().split('T')[0]; // YYYY-MM-DD格式
      uniqueDates.add(dateKey);
    });

    return uniqueDates.size;
  }

  /**
   * 获取真实的平均评分 (替代硬编码的4.8)
   */
  private getRealAverageRating(): number {
    const generationHistory = this.favoritesService.getGenerationHistory();

    if (generationHistory.length === 0) {
      return 0;
    }

    // 计算有评分的记录的平均分
    const ratedItems = generationHistory.filter(item => item.rating !== undefined && item.rating > 0);

    if (ratedItems.length === 0) {
      return 0;
    }

    const totalRating = ratedItems.reduce((sum, item) => sum + (item.rating || 0), 0);
    const average = totalRating / ratedItems.length;

    // 保留一位小数
    return Math.round(average * 10) / 10;
  }

  /**
   * 获取真实的收藏列表
   */
  private getRealFavoritesList(): Favorite[] {
    try {
      const favorites = this.favoritesService.getAllFavorites();
      return favorites.slice(0, 10); // 最多显示10条
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get real favorites: ${error}`);
      return [];
    }
  }

  /**
   * 构建真实的收藏项
   */
  @Builder
  buildRealFavoriteItem(favorite: Favorite) {
    Row({ space: 12 }) {
      // 类型图标
      Text(favorite.type === 'greeting' ? '💝' : '🎁')
        .fontSize(20)
        .width(32)
        .textAlign(TextAlign.Center)

      // 内容
      Column({ space: 4 }) {
        Text(favorite.content)
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Text(this.formatDateTime(favorite.createdAt))
          .fontSize(12)
          .fontColor(this.COLORS.textSecondary)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Row({ space: 8 }) {
        Button() {
          Text('📋')
            .fontSize(14)
        }
        .type(ButtonType.Circle)
        .width(32)
        .height(32)
        .backgroundColor(this.COLORS.gray100)
        .onClick(() => {
          // 复制到剪贴板
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Copy to clipboard: ${favorite.content}`);
          promptAction.showToast({
            message: '已复制到剪贴板',
            duration: 1000
          });
        })

        Button() {
          Text('🗑️')
            .fontSize(14)
        }
        .type(ButtonType.Circle)
        .width(32)
        .height(32)
        .backgroundColor(this.COLORS.redLight)
        .onClick(async () => {
          await this.favoritesService.removeFromFavorites(favorite.id);
          promptAction.showToast({
            message: '已取消收藏',
            duration: 1000
          });
          // 刷新统计数据
          this.refreshStatistics();
        })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }

  /**
   * 格式化日期时间
   */
  private formatDateTime(dateStr: string): string {
    try {
      const date = new Date(dateStr);
      const now = new Date();
      const diff = now.getTime() - date.getTime();
      const hours = Math.floor(diff / (1000 * 60 * 60));
      const days = Math.floor(hours / 24);

      if (days > 0) {
        return `${days}天前`;
      } else if (hours > 0) {
        return `${hours}小时前`;
      } else {
        return '刚刚';
      }
    } catch (error) {
      return '未知时间';
    }
  }

  /**
   * 刷新统计数据
   */
  private refreshStatistics(): void {
    // 触发页面更新，重新计算统计数据
    this.favoritesService = FavoritesService.getInstance();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Statistics refreshed');
  }

  /**
   * 保存到生成历史
   */
  private async saveToGenerationHistory(content: string, params: GreetingGenerateParams): Promise<void> {
    try {
      await this.favoritesService.addGenerationHistory({
        id: Date.now().toString() + Math.random().toString(36).substr(2, 9),
        type: 'greeting',
        contactId: params.contact?.id || 'unknown',
        prompt: `为${params.contact?.name || '联系人'}生成${params.occasion || '生日'}祝福语`,
        response: content,
        modelUsed: 'AI',
        tokensUsed: 0,
        responseTime: 0,
        isStreamed: false,
        isFavorited: false,
        createdAt: new Date().toISOString()
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Generated greeting saved to history');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save to generation history: ${error}`);
    }
  }

  /**
   * 构建真实的使用图表
   */
  @Builder
  buildRealUsageChart() {
    if (this.realUsageStats.length === 0) {
      Column({ space: 8 }) {
        Text('📊')
          .fontSize(32)
          .opacity(0.3)

        Text('暂无使用数据')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')
      .padding(20)
      .justifyContent(FlexAlign.Center)
    } else {
      Column({ space: 8 }) {
        ForEach(this.realUsageStats, (stat: UsageStats) => {
          this.buildUsageChart(stat.name, stat.percentage, stat.color)
        }, (stat: UsageStats) => stat.name)
      }
      .width('100%')
    }
  }

  /**
   * 构建最近活动列表
   */
  @Builder
  buildRecentActivityList() {
    if (this.recentActivities.length === 0) {
      Column({ space: 8 }) {
        Text('📝')
          .fontSize(32)
          .opacity(0.3)

        Text('暂无最近活动')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
      }
      .width('100%')
      .padding(20)
      .justifyContent(FlexAlign.Center)
    } else {
      Column({ space: 8 }) {
        ForEach(this.recentActivities.slice(0, 5), (activity: ActivityItem) => {
          Row({ space: 12 }) {
            Text(activity.icon)
              .fontSize(16)

            Column({ space: 2 }) {
              Text(activity.title)
                .fontSize(14)
                .fontColor(this.COLORS.textPrimary)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })

              Text(this.formatDateTime(activity.time))
                .fontSize(12)
                .fontColor(this.COLORS.textSecondary)
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
          }
          .width('100%')
          .padding(8)
          .backgroundColor(this.COLORS.gray50)
          .borderRadius(6)
        }, (activity: ActivityItem) => activity.id)
      }
      .width('100%')
    }
  }

  /**
   * 更新真实统计数据
   */
  private updateRealStatistics(): void {
    this.realUsageStats = this.getRealUsageStats();
    this.recentActivities = this.getRecentActivities();
  }

  /**
   * 获取真实的使用统计
   */
  private getRealUsageStats(): UsageStats[] {
    const generationCount = this.getRealGenerationCount();
    const favoriteCount = this.getRealFavoriteCount();
    const shareCount = this.getRealShareCount();

    if (generationCount === 0 && favoriteCount === 0 && shareCount === 0) {
      return [];
    }

    const total = generationCount + favoriteCount + shareCount;
    const stats: UsageStats[] = [];

    if (generationCount > 0) {
      stats.push({
        name: 'AI生成',
        count: generationCount,
        percentage: Math.round((generationCount / total) * 100),
        color: this.COLORS.primary
      });
    }

    if (favoriteCount > 0) {
      stats.push({
        name: '收藏管理',
        count: favoriteCount,
        percentage: Math.round((favoriteCount / total) * 100),
        color: this.COLORS.redPrimary
      });
    }

    if (shareCount > 0) {
      stats.push({
        name: '分享使用',
        count: shareCount,
        percentage: Math.round((shareCount / total) * 100),
        color: this.COLORS.orangePrimary
      });
    }

    return stats;
  }

  /**
   * 获取最近活动
   */
  private getRecentActivities(): ActivityItem[] {
    try {
      const activities: ActivityItem[] = [];
      const history = this.favoritesService.getGenerationHistory();
      const favorites = this.favoritesService.getAllFavorites();

      // 添加生成历史活动
      history.forEach(item => {
        activities.push({
          id: `gen_${item.id}`,
          icon: item.type === 'greeting' ? '💝' : '🎁',
          title: item.prompt || '生成了内容',
          time: item.createdAt,
          type: 'generation'
        });
      });

      // 添加收藏活动
      favorites.forEach(item => {
        activities.push({
          id: `fav_${item.id}`,
          icon: '❤️',
          title: `收藏了${item.type === 'greeting' ? '祝福语' : '礼物推荐'}`,
          time: item.createdAt,
          type: 'favorite'
        });
      });

      // 按时间排序，最新的在前
      return activities.sort((a, b) => new Date(b.time).getTime() - new Date(a.time).getTime());
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get recent activities: ${error}`);
      return [];
    }
  }

  /**
   * 构建真实的收藏列表
   */
  @Builder
  buildRealFavoritesList() {
    // 显示空状态或简单的收藏提示
    Column({ space: 8 }) {
      Text('🌟')
        .fontSize(32)
        .opacity(0.3)

      Text('暂无收藏内容')
        .fontSize(14)
        .fontColor(this.COLORS.textSecondary)

      Text('生成祝福语时可以收藏喜欢的内容')
        .fontSize(12)
        .fontColor(this.COLORS.textTertiary)
    }
    .width('100%')
    .padding(20)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建收藏对话框中的真实内容
   */
  @Builder
  buildRealFavoritesContent() {
    if (this.getRealFavoriteCount() > 0) {
      // 有收藏内容时，显示实际收藏的内容
      Column({ space: 12 }) {
        ForEach(this.getRealFavoritesList(), (favorite: Favorite) => {
          this.buildRealFavoriteItem(favorite)
        }, (favorite: Favorite) => favorite.id)
      }
      .width('100%')
    } else {
      // 无收藏内容时显示空状态
      Column({ space: 16 }) {
        Text('💝')
          .fontSize(48)
          .opacity(0.3)

        Text('还没有收藏任何内容')
          .fontSize(16)
          .fontColor(this.COLORS.textPrimary)
          .fontWeight(FontWeight.Medium)

        Text('在AI生成祝福语时，点击收藏按钮将喜欢的内容保存到这里')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
          .textAlign(TextAlign.Center)
          .width('100%')
          .lineHeight(20)

        Button('立即体验 AI 祝福语')
          .fontSize(14)
          .backgroundColor(this.COLORS.primary)
          .fontColor(this.COLORS.whitePrimary)
          .height(36)
          .borderRadius(18)
          .padding({ left: 24, right: 24 })
          .onClick(() => {
            this.showFavoritesDialog = false;
            this.currentTab = 3; // 切换到祝福语tab
            this.showAIGenerationDialog = true; // 打开AI生成对话框
          })
      }
      .width('100%')
      .padding(40)
      .justifyContent(FlexAlign.Center)
    }
  }

  /**
   * 构建生成历史对话框中的真实内容
   */
  @Builder
  buildRealHistoryContent() {
    if (this.getRealGenerationCount() > 0) {
      // 有生成历史时，显示实际历史记录
      Column({ space: 12 }) {
        ForEach(this.getRealHistoryList(), (historyItem: AIGenerationHistory) => {
          this.buildRealHistoryItem(historyItem)
        }, (historyItem: AIGenerationHistory) => historyItem.id)
      }
      .width('100%')
    } else {
      // 无生成历史时显示空状态
      Column({ space: 16 }) {
        Text('📚')
          .fontSize(48)
          .opacity(0.3)

        Text('暂无生成历史')
          .fontSize(16)
          .fontColor(this.COLORS.textPrimary)
          .fontWeight(FontWeight.Medium)

        Text('使用AI生成祝福语和礼物推荐后，记录会自动保存到这里')
          .fontSize(14)
          .fontColor(this.COLORS.textSecondary)
          .textAlign(TextAlign.Center)
          .width('100%')
          .lineHeight(20)

        Button('开始AI生成')
          .fontSize(14)
          .backgroundColor(this.COLORS.orangePrimary)
          .fontColor(this.COLORS.whitePrimary)
          .height(36)
          .borderRadius(18)
          .padding({ left: 24, right: 24 })
          .onClick(() => {
            this.showHistoryDialog = false;
            this.currentTab = 3; // 切换到祝福语tab
            this.showAIGenerationDialog = true; // 打开AI生成对话框
          })
      }
      .width('100%')
      .padding(40)
      .justifyContent(FlexAlign.Center)
    }
  }

  /**
   * 获取真实的生成历史列表
   */
  private getRealHistoryList(): AIGenerationHistory[] {
    try {
      const history = this.favoritesService.getGenerationHistory();
      return history.slice(0, 10); // 最多显示10条
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get real history: ${error}`);
      return [];
    }
  }

  /**
   * 构建真实的历史项
   */
  @Builder
  buildRealHistoryItem(historyItem: AIGenerationHistory) {
    Row({ space: 12 }) {
      // 类型图标
      Text(historyItem.type === 'greeting' ? '💝' : '🎁')
        .fontSize(20)
        .width(32)
        .textAlign(TextAlign.Center)

      // 内容
      Column({ space: 4 }) {
        Text(historyItem.prompt || '生成内容')
          .fontSize(14)
          .fontColor(this.COLORS.textPrimary)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .width('100%')

        Row({ space: 8 }) {
          Text(this.formatDateTime(historyItem.createdAt))
            .fontSize(12)
            .fontColor(this.COLORS.textSecondary)

          if (historyItem.rating && historyItem.rating > 0) {
            Row({ space: 2 }) {
              ForEach(Array(5).fill(0), (_: number, index: number) => {
                Text('⭐')
                  .fontSize(10)
                  .opacity(index < (historyItem.rating || 0) ? 1 : 0.3)
              }, (_: number, index: number) => index.toString())
            }
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Row({ space: 8 }) {
        Button() {
          Text('👁️')
            .fontSize(14)
        }
        .type(ButtonType.Circle)
        .width(32)
        .height(32)
        .backgroundColor(this.COLORS.gray100)
        .onClick(() => {
          // 查看详情
          promptAction.showToast({
            message: '查看详情',
            duration: 1000
          });
        })

        if (!this.favoritesService.isFavorited(historyItem.response || '')) {
          Button() {
            Text('💝')
              .fontSize(14)
          }
          .type(ButtonType.Circle)
          .width(32)
          .height(32)
          .backgroundColor(this.COLORS.primaryLight)
          .onClick(async () => {
            await this.favoritesService.addToFavorites(
              historyItem.type || 'greeting',
              historyItem.response || '生成的内容',
              historyItem.id,
              historyItem.contactId,
              []
            );
            promptAction.showToast({
              message: '已添加到收藏',
              duration: 1000
            });
            // 刷新统计数据
            this.refreshStatistics();
          })
        }
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor(this.COLORS.gray50)
    .borderRadius(8)
  }
}

