/**
 * 生日提醒应用主页面
 * 包含首页、联系人、日历、祝福语、设置五个Tab页面
 */

import { ContactService } from '../services/data/ContactService';
import { SettingsService } from '../services/settings/SettingsService';
import { Contact, BirthdayInfo } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';

interface BirthdayStats {
  total: number;
  today: number;
  thisWeek: number;
  thisMonth: number;
}

interface SimpleContact {
  name: string;
  relation: string;
  birthday: string;
  isLunar: boolean;
  intimacy: number;
}

interface GreetingItem {
  text: string;
  category: string;
  hot: boolean;
}

interface SettingsItem {
  title: string;
  subtitle: string;
  hasSwitch: boolean;
  enabled: boolean;
}

@Entry
@Component
struct SimpleBirthdayApp {
  @State currentTabIndex: number = 0;
  @State todayBirthdays: Contact[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State birthdayStats: BirthdayStats = {
    total: 0,
    today: 0,
    thisWeek: 0,
    thisMonth: 0
  };

  // 服务实例
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();

  /**
   * 页面生命周期 - 页面即将出现
   */
  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleBirthdayApp page aboutToAppear - starting');
    console.log('[SimpleBirthdayApp] Page aboutToAppear called');
    try {
      await this.initializePage();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleBirthdayApp page aboutToAppear - completed successfully');
      console.log('[SimpleBirthdayApp] Page initialization completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `SimpleBirthdayApp page aboutToAppear - error: ${error}`);
      console.error('[SimpleBirthdayApp] Page initialization error:', error);
    }
  }

  /**
   * 页面生命周期 - 页面即将消失
   */
  aboutToDisappear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleBirthdayApp page aboutToDisappear');
  }

  /**
   * 初始化页面数据
   */
  private async initializePage(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleBirthdayApp initializePage - starting');
      console.log('[SimpleBirthdayApp] Starting page initialization');

      // 加载生日数据
      await this.loadBirthdayData();
      console.log('[SimpleBirthdayApp] Birthday data loaded');

      // 更新统计数据
      await this.updateBirthdayStats();
      console.log('[SimpleBirthdayApp] Birthday stats updated');

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'SimpleBirthdayApp initializePage - completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize page: ${error}`);
      console.error('[SimpleBirthdayApp] Initialization failed:', error);
    }
  }

  /**
   * 加载生日数据
   */
  private async loadBirthdayData(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[SimpleBirthdayApp] loadBirthdayData - starting');
      console.log('[SimpleBirthdayApp] Loading birthday data...');

      // 获取今日生日
      this.todayBirthdays = await this.contactService.getTodayBirthdayContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleBirthdayApp] Loaded today birthdays: ${this.todayBirthdays.length} contacts`);
      console.log(`[SimpleBirthdayApp] Today birthdays loaded: ${this.todayBirthdays.length} contacts`);

      // 获取即将到来的生日
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(7);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[SimpleBirthdayApp] Loaded upcoming birthdays: ${this.upcomingBirthdays.length} contacts`);
      console.log(`[SimpleBirthdayApp] Upcoming birthdays loaded: ${this.upcomingBirthdays.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load birthday data: ${error}`);
      console.error('[SimpleBirthdayApp] Failed to load birthday data:', error);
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
        `[SimpleBirthdayApp] Updated birthday stats - Total: ${this.birthdayStats.total}, Today: ${this.birthdayStats.today}, Week: ${this.birthdayStats.thisWeek}, Month: ${this.birthdayStats.thisMonth}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update birthday stats: ${error}`);
    }
  }

  /**
   * Tab页面切换处理
   * @param index 选中的Tab索引
   */
  private onTabChange(index: number): void {
    this.currentTabIndex = index;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Tab changed to: ${index}`);
  }

  // 生产版本：移除测试联系人功能

  /**
   * 构建页面UI
   */
  build() {
    Column() {
      // 测试文本 - 确保页面被渲染
      Text('🎂 生日提醒应用 - 测试版本')
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#000000')
        .backgroundColor('#ffff00')
        .padding(20)
        .width('100%')
        .textAlign(TextAlign.Center)

      // 调试信息
      Text(`数据状态：总数${this.birthdayStats.total}，今日${this.birthdayStats.today}`)
        .fontSize(16)
        .fontColor('#ff0000')
        .backgroundColor('#ffffff')
        .padding(16)
        .width('100%')
        .textAlign(TextAlign.Center)

      // 当前Tab显示
      Text(`当前Tab: ${this.currentTabIndex}`)
        .fontSize(14)
        .fontColor('#0000ff')
        .padding(8)
        .width('100%')
        .textAlign(TextAlign.Center)

      // 主内容区域
      this.buildMainContent()

      // 底部导航栏
      this.buildBottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建主内容区域
   */
  @Builder
  buildMainContent() {
    Column({ space: 16 }) {
      // 内容显示
      if (this.currentTabIndex === 0) {
        // 首页 - 欢迎横幅
        Column({ space: 8 }) {
          Row() {
            Column({ space: 8 }) {
              Text('生日提醒')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#333333')

              Text(`今天是 ${this.getCurrentDateString()} 星期${this.getCurrentWeekday()}`)
                .fontSize(14)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Text('🎂')
              .fontSize(32)
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          // 今日生日提示
          if (this.birthdayStats.today > 0) {
            Text(`🎉 今天有 ${this.birthdayStats.today} 位朋友生日，别忘了送上祝福！`)
              .fontSize(14)
              .fontColor('#ff6b6b')
              .width('100%')
              .padding({ top: 8 })
          }
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#ffffff')
        .borderRadius(12)
        .shadow({
          radius: 8,
          color: 'rgba(0,0,0,0.1)',
          offsetX: 0,
          offsetY: 2
        })

        // 数据概览
        Column({ space: 16 }) {
          Text('数据概览')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)

          // 统计卡片网格
          Column({ space: 12 }) {
            // 第一行
            Row({ space: 12 }) {
              // 总联系人
              this.buildStatCard('🎂', this.birthdayStats.total.toString(), '总联系人', '#ff6b6b')
              // 今日生日
              this.buildStatCard('🎉', this.birthdayStats.today.toString(), '今日生日', '#4ECDC4')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)

            // 第二行
            Row({ space: 12 }) {
              // 7天内
              this.buildStatCard('📅', this.birthdayStats.thisWeek.toString(), '7天内', '#95E1A3')
              // 本月生日
              this.buildStatCard('📅', this.birthdayStats.thisMonth.toString(), '本月生日', '#FFD93D')
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
          }
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#ffffff')
        .borderRadius(12)
        .shadow({
          radius: 8,
          color: 'rgba(0,0,0,0.1)',
          offsetX: 0,
          offsetY: 2
        })

        // 快捷操作
        Column({ space: 16 }) {
          Text('快捷操作')
            .fontSize(18)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)

          // 操作按钮行
          Row({ space: 12 }) {
            Button('添加联系人')
              .type(ButtonType.Capsule)
              .fontSize(14)
              .backgroundColor('#007AFF')
              .fontColor('#FFFFFF')
              .flexGrow(1)
              .height(40)
              .onClick(() => {
                promptAction.showToast({
                  message: '打开添加联系人页面',
                  duration: 2000
                });
              })

            // 生产版本：移除测试按钮
          }
          .width('100%')
        }
        .width('100%')
        .padding(16)
        .backgroundColor('#ffffff')
        .borderRadius(12)
        .shadow({
          radius: 8,
          color: 'rgba(0,0,0,0.1)',
          offsetX: 0,
          offsetY: 2
        })

      } else if (this.currentTabIndex === 1) {
        // 联系人
        Text('👥 联系人页面')
          .fontSize(18)
          .fontColor('#333333')
          .backgroundColor('#ffffff')
          .padding(16)
          .width('100%')
          .textAlign(TextAlign.Center)
          .borderRadius(12)

      } else if (this.currentTabIndex === 2) {
        // 日历
        Text('📅 日历页面')
          .fontSize(18)
          .fontColor('#333333')
          .backgroundColor('#ffffff')
          .padding(16)
          .width('100%')
          .textAlign(TextAlign.Center)
          .borderRadius(12)

      } else if (this.currentTabIndex === 3) {
        // 祝福语
        Text('💝 祝福语页面')
          .fontSize(18)
          .fontColor('#333333')
          .backgroundColor('#ffffff')
          .padding(16)
          .width('100%')
          .textAlign(TextAlign.Center)
          .borderRadius(12)

      } else if (this.currentTabIndex === 4) {
        // 设置
        Text('⚙️ 设置页面')
          .fontSize(18)
          .fontColor('#333333')
          .backgroundColor('#ffffff')
          .padding(16)
          .width('100%')
          .textAlign(TextAlign.Center)
          .borderRadius(12)
      }
    }
    .layoutWeight(1)
    .padding(16)
    .width('100%')
  }

  /**
   * 构建首页内容
   */
  @Builder
  buildHomeContent() {
    Column({ space: 16 }) {
      // 调试信息
      Text(`调试：今日生日${this.todayBirthdays.length}个，总数${this.birthdayStats.total}`)
        .fontSize(12)
        .fontColor('#ff0000')
        .backgroundColor('#ffffff')
        .padding(8)
        .width('100%')

      // 欢迎横幅
      this.buildWelcomeBanner()

      // 数据概览
      this.buildBirthdayStats()

      // 今日生日
      this.buildTodayBirthdays()

      // 快捷操作（包含今日农历按钮）
      this.buildQuickActions()
    }
    .width('100%')
  }

  /**
   * 构建欢迎横幅
   */
  @Builder
  buildWelcomeBanner() {
    Column({ space: 8 }) {
      Row() {
        Column({ space: 8 }) {
          Text('生日提醒')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(`今天是 ${this.getCurrentDateString()} 星期${this.getCurrentWeekday()}`)
            .fontSize(14)
            .fontColor('#666666')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('🎂')
          .fontSize(32)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 今日生日提示
      if (this.birthdayStats.today > 0) {
        Text(`🎉 今天有 ${this.birthdayStats.today} 位朋友生日，别忘了送上祝福！`)
          .fontSize(14)
          .fontColor('#ff6b6b')
          .width('100%')
          .padding({ top: 8 })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建数据概览模块
   */
  @Builder
  buildBirthdayStats() {
    Column({ space: 16 }) {
      Text('数据概览')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 统计卡片网格
      Column({ space: 12 }) {
        // 第一行
        Row({ space: 12 }) {
          // 总联系人
          this.buildStatCard('🎂', this.birthdayStats.total.toString(), '总联系人', '#ff6b6b')

          // 今日生日
          this.buildStatCard('🎉', this.birthdayStats.today.toString(), '今日生日', '#4ECDC4')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 第二行
        Row({ space: 12 }) {
          // 7天内
          this.buildStatCard('📅', this.birthdayStats.thisWeek.toString(), '7天内', '#95E1A3')

          // 本月生日
          this.buildStatCard('📅', this.birthdayStats.thisMonth.toString(), '本月生日', '#FFD93D')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建统计卡片
   */
  @Builder
  buildStatCard(icon: string, count: string, label: string, color: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(32)

      Text(count)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(12)
        .fontColor('#666666')
    }
    .width('47%')
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建今日生日模块
   */
  @Builder
  buildTodayBirthdays() {
    Column({ space: 12 }) {
      Row() {
        Text('今日生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)

        Text('查看全部')
          .fontSize(14)
          .fontColor('#007AFF')
      }
      .width('100%')

      if (this.todayBirthdays.length > 0) {
        Text(`${this.todayBirthdays.length} 位朋友`)
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)

        ForEach(this.todayBirthdays, (contact: Contact) => {
          this.buildBirthdayCard(contact, true)
        })
      } else {
        Text('今天没有人过生日')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建生日卡片
   */
  @Builder
  buildBirthdayCard(contact: Contact, isToday: boolean) {
    Row({ space: 12 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(isToday ? '#ff6b6b' : '#4ECDC4')
      .justifyContent(FlexAlign.Center)

      // 信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
          }
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          Text(isToday ? '今日公历之星' : '今日农历之星')
            .fontSize(12)
            .fontColor(isToday ? '#ff6b6b' : '#4ECDC4')

          Text(`${contact.relation} • ${contact.birthday.age}岁`)
            .fontSize(12)
            .fontColor('#666666')
        }

        if (isToday) {
          Text('今日公历生日代表')
            .fontSize(10)
            .fontColor('#999999')
        }

        // 星级评价
        Row({ space: 2 }) {
          ForEach(Array(5).fill(0), (_: number, index: number) => {
            Text('⭐')
              .fontSize(12)
              .opacity(index < (contact.intimacyLevel || 3) ? 1 : 0.3)
          })
        }
        .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 发祝福按钮
      Button('发祝福')
        .type(ButtonType.Capsule)
        .fontSize(12)
        .backgroundColor('#4ECDC4')
        .fontColor('#FFFFFF')
        .width(60)
        .height(32)
        .onClick(() => {
          promptAction.showToast({
            message: `向 ${contact.name} 发送祝福`,
            duration: 2000
          });
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .onClick(() => {
      promptAction.showToast({
        message: `查看 ${contact.name} 的详细信息`,
        duration: 2000
      });
    })
  }

  /**
   * 构建快捷操作
   */
  @Builder
  buildQuickActions() {
    Column({ space: 16 }) {
      Text('快捷操作')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 操作按钮行
      Row({ space: 12 }) {
        Button('添加联系人')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#007AFF')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开添加联系人页面',
              duration: 2000
            });
          })

        // 生产版本：移除测试按钮
      }
      .width('100%')

      Row({ space: 12 }) {
        Button('导入联系人')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开导入联系人页面',
              duration: 2000
            });
          })

        Button('统计分析')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#FFD93D')
          .fontColor('#333333')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开统计分析页面',
              duration: 2000
            });
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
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
   * 构建联系人内容
   */
  @Builder
  buildContactsContent() {
    Column({ space: 16 }) {
      // 搜索栏
      Row({ space: 12 }) {
        Search({ placeholder: '搜索联系人姓名、关系或标签' })
          .searchButton('搜索')
          .width('100%')
          .height(40)
          .backgroundColor('#f8f9fa')
          .borderRadius(20)
          .placeholderColor('#999999')
          .placeholderFont({ size: 14 })
          .textFont({ size: 14 })
          .onSubmit((value: string) => {
            promptAction.showToast({
              message: `搜索联系人: ${value}`,
              duration: 2000
            });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 快速筛选标签
      Row({ space: 8 }) {
        ForEach(['全部', '朋友', '家人', '同事', '同学'], (tag: string) => {
          Button(tag)
            .type(ButtonType.Capsule)
            .fontSize(12)
            .height(28)
            .backgroundColor(tag === '全部' ? '#4ECDC4' : '#f0f0f0')
            .fontColor(tag === '全部' ? '#FFFFFF' : '#666666')
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              promptAction.showToast({
                message: `筛选: ${tag}`,
                duration: 1000
              });
            })
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 联系人统计
      Row() {
        Text(`共 ${this.birthdayStats.total} 位联系人`)
          .fontSize(14)
          .fontColor('#666666')
          .layoutWeight(1)

        Button('添加联系人')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .height(32)
          .backgroundColor('#007AFF')
          .fontColor('#FFFFFF')
          .onClick(() => {
            promptAction.showToast({
              message: '打开添加联系人页面',
              duration: 2000
            });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 联系人列表
      List({ space: 8 }) {
        ForEach([
          { name: '张三', relation: '朋友', birthday: '03-15', isLunar: false, intimacy: 4 },
          { name: '李四', relation: '同事', birthday: '农历 05-20', isLunar: true, intimacy: 3 },
          { name: '王五', relation: '家人', birthday: '12-08', isLunar: false, intimacy: 5 },
          { name: '赵六', relation: '同学', birthday: '农历 08-15', isLunar: true, intimacy: 4 },
          { name: '钱七', relation: '朋友', birthday: '06-30', isLunar: false, intimacy: 3 },
          { name: '孙八', relation: '同事', birthday: '农历 11-12', isLunar: true, intimacy: 2 }
        ], (contact: SimpleContact) => {
          ListItem() {
            this.buildContactListItem(contact)
          }
          .padding({ left: 16, right: 16 })
        })
      }
      .layoutWeight(1)
      .width('100%')
      .scrollBar(BarState.Off)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建日历内容
   */
  @Builder
  buildCalendarContent() {
    Column({ space: 16 }) {
      // 月份导航
      Row() {
        Button('◀')
          .type(ButtonType.Circle)
          .width(40)
          .height(40)
          .backgroundColor('#f0f0f0')
          .fontColor('#333333')
          .onClick(() => {
            promptAction.showToast({
              message: '上一个月',
              duration: 1000
            });
          })

        Text(`${new Date().getFullYear()}年${new Date().getMonth() + 1}月`)
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)

        Button('▶')
          .type(ButtonType.Circle)
          .width(40)
          .height(40)
          .backgroundColor('#f0f0f0')
          .fontColor('#333333')
          .onClick(() => {
            promptAction.showToast({
              message: '下一个月',
              duration: 1000
            });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 日历类型切换
      Row({ space: 8 }) {
        Button('公历')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .height(28)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .onClick(() => {
            promptAction.showToast({
              message: '切换到公历视图',
              duration: 1000
            });
          })

        Button('农历')
          .type(ButtonType.Capsule)
          .fontSize(12)
          .height(28)
          .backgroundColor('#f0f0f0')
          .fontColor('#666666')
          .onClick(() => {
            promptAction.showToast({
              message: '切换到农历视图',
              duration: 1000
            });
          })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 星期标题
      Row() {
        ForEach(['日', '一', '二', '三', '四', '五', '六'], (day: string, index: number) => {
          Text(day)
            .fontSize(14)
            .fontWeight(FontWeight.Medium)
            .fontColor(index === 0 || index === 6 ? '#ff6b6b' : '#333333')
            .width('14.28%')
            .textAlign(TextAlign.Center)
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 日历网格
      Column({ space: 8 }) {
        ForEach([1, 2, 3, 4, 5, 6], (week: number) => {
          Row() {
            ForEach([1, 2, 3, 4, 5, 6, 7], (day: number) => {
              this.buildCalendarDay(week, day)
            })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        })
      }
      .layoutWeight(1)

      // 本月生日统计
      Column({ space: 12 }) {
        Text('本月生日提醒')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        Row({ space: 16 }) {
          this.buildCalendarStatCard('🎂', this.birthdayStats.thisMonth.toString(), '本月生日', '#ff6b6b')
          this.buildCalendarStatCard('📅', this.birthdayStats.thisWeek.toString(), '本周生日', '#4ECDC4')
          this.buildCalendarStatCard('🎉', this.birthdayStats.today.toString(), '今日生日', '#95E1A3')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceEvenly)
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .margin({ left: 16, right: 16, bottom: 16 })
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 2
      })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建祝福语内容
   */
  @Builder
  buildGreetingsContent() {
    Column({ space: 16 }) {
      // 祝福语类型选择
      Row({ space: 8 }) {
        ForEach(['通用', '朋友', '家人', '同事', '长辈'], (type: string) => {
          Button(type)
            .type(ButtonType.Capsule)
            .fontSize(12)
            .height(28)
            .backgroundColor(type === '通用' ? '#4ECDC4' : '#f0f0f0')
            .fontColor(type === '通用' ? '#FFFFFF' : '#666666')
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              promptAction.showToast({
                message: `切换到${type}祝福语`,
                duration: 1000
              });
            })
        })
      }
      .width('100%')
      .padding({ left: 16, right: 16 })

      // 智能生成区域
      Column({ space: 12 }) {
        Text('智能生成祝福语')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        TextArea({ placeholder: '点击下方按钮生成个性化祝福语，或在此编辑自定义内容...' })
          .width('100%')
          .height(80)
          .backgroundColor('#f8f9fa')
          .borderRadius(12)
          .placeholderColor('#999999')
          .fontSize(14)

        Row({ space: 12 }) {
          Button('智能生成')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor('#FFD93D')
            .fontColor('#333333')
            .flexGrow(1)
            .height(32)
            .onClick(() => {
              promptAction.showToast({
                message: '正在生成个性化祝福语...',
                duration: 2000
              });
            })

          Button('重新生成')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor('#95E1A3')
            .fontColor('#FFFFFF')
            .flexGrow(1)
            .height(32)
            .onClick(() => {
              promptAction.showToast({
                message: '重新生成祝福语',
                duration: 1000
              });
            })

          Button('收藏')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor('#ff6b6b')
            .fontColor('#FFFFFF')
            .width(60)
            .height(32)
            .onClick(() => {
              promptAction.showToast({
                message: '祝福语已收藏',
                duration: 1000
              });
            })
        }
        .width('100%')
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .margin({ left: 16, right: 16 })
      .shadow({
        radius: 8,
        color: 'rgba(0,0,0,0.1)',
        offsetX: 0,
        offsetY: 2
      })

      // 精选祝福语列表
      Column({ space: 12 }) {
        Text('精选祝福语模板')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        List({ space: 8 }) {
          ForEach([
            { text: '愿你的生日充满无穷的快乐，愿你今天的回忆温馨，愿你今天的梦想甜美，愿你这一年称心如意！', category: '通用', hot: true },
            { text: '在你生日的这一天，将快乐的音符，作为礼物送给你，愿您拥有365个美丽的日子！', category: '朋友', hot: false },
            { text: '愿美妙的香味时刻围绕着您，使您的人生充满幸福喜悦，永浴于无止境的欢乐年华！', category: '家人', hot: true },
            { text: '在这特殊的日子里，祝您身体健康，工作顺利，生活幸福，生日快乐！', category: '同事', hot: false },
            { text: '您的生日让我想起您对我的体贴，还有您为我所做的一切。我希望您所有的日子都充满着幸福、欢乐与温馨！', category: '长辈', hot: true }
          ], (greeting: GreetingItem) => {
            ListItem() {
              this.buildGreetingCard(greeting)
            }
          })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .padding({ left: 16, right: 16 })
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建设置内容
   */
  @Builder
  buildSettingsContent() {
    Scroll() {
      Column({ space: 16 }) {
        // 用户信息区域
        Column({ space: 12 }) {
          Row({ space: 16 }) {
            Column() {
              Text('用')
                .fontSize(24)
                .fontWeight(FontWeight.Bold)
                .fontColor('#FFFFFF')
            }
            .width(60)
            .height(60)
            .borderRadius(30)
            .backgroundColor('#4ECDC4')
            .justifyContent(FlexAlign.Center)

            Column({ space: 4 }) {
              Text('用户昵称')
                .fontSize(18)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')

              Text('生日管理专家')
                .fontSize(12)
                .fontColor('#666666')

              Text(`已管理 ${this.birthdayStats.total} 位联系人`)
                .fontSize(12)
                .fontColor('#999999')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)

            Button('编辑')
              .type(ButtonType.Capsule)
              .fontSize(12)
              .backgroundColor('#f0f0f0')
              .fontColor('#666666')
              .width(50)
              .height(32)
              .onClick(() => {
                promptAction.showToast({
                  message: '编辑个人信息',
                  duration: 1000
                });
              })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
        }
        .width('100%')
        .padding(20)
        .backgroundColor('#ffffff')
        .borderRadius(12)
        .shadow({
          radius: 8,
          color: 'rgba(0,0,0,0.1)',
          offsetX: 0,
          offsetY: 2
        })

        // 通知设置
        this.buildSettingsSection('🔔', '通知设置', [
          { title: '生日提醒', subtitle: '开启生日提醒通知', hasSwitch: true, enabled: true },
          { title: '提前提醒', subtitle: '提前3天提醒', hasSwitch: true, enabled: true },
          { title: '提醒时间', subtitle: '上午9:00', hasSwitch: false, enabled: false },
          { title: '提醒方式', subtitle: '通知栏+声音+振动', hasSwitch: false, enabled: false }
        ])

        // 数据管理
        this.buildSettingsSection('💾', '数据管理', [
          { title: '数据备份', subtitle: '自动备份联系人数据', hasSwitch: true, enabled: true },
          { title: '数据导入', subtitle: '从系统通讯录导入', hasSwitch: false, enabled: false },
          { title: '数据导出', subtitle: '导出为Excel文件', hasSwitch: false, enabled: false },
          { title: '清空数据', subtitle: '清空所有联系人数据', hasSwitch: false, enabled: false }
        ])

        // 个性化设置
        this.buildSettingsSection('🎨', '个性化', [
          { title: '主题设置', subtitle: '浅色主题', hasSwitch: false, enabled: false },
          { title: '语言设置', subtitle: '简体中文', hasSwitch: false, enabled: false },
          { title: '农历显示', subtitle: '优先显示农历生日', hasSwitch: true, enabled: false },
          { title: '生日排序', subtitle: '按日期临近程度排序', hasSwitch: true, enabled: true }
        ])

        // 关于应用
        this.buildSettingsSection('ℹ️', '关于应用', [
          { title: '应用版本', subtitle: 'v1.0.0', hasSwitch: false, enabled: false },
          { title: '检查更新', subtitle: '自动检查应用更新', hasSwitch: true, enabled: true },
          { title: '用户反馈', subtitle: '提交问题和建议', hasSwitch: false, enabled: false },
          { title: '隐私政策', subtitle: '查看隐私保护政策', hasSwitch: false, enabled: false }
        ])
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }

  /**
   * 构建底部导航栏
   */
  @Builder
  buildBottomNavigation() {
    Tabs({ index: this.currentTabIndex }) {
      TabContent() {
        // 首页内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('首页', '🏠', 0))

      TabContent() {
        // 联系人内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('联系人', '👥', 1))

      TabContent() {
        // 日历内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('日历', '📅', 2))

      TabContent() {
        // 祝福语内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('祝福语', '💝', 3))

      TabContent() {
        // 设置内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('设置', '⚙️', 4))
    }
    .onChange((index: number) => {
      this.onTabChange(index);
    })
    .barPosition(BarPosition.End)
    .barBackgroundColor('#ffffff')
    .barHeight(70)
    .shadow({
      radius: 16,
      color: '#00000015',
      offsetX: 0,
      offsetY: -4
    })
  }

  /**
   * 构建日历日期格子
   */
  @Builder
  buildCalendarDay(week: number, day: number) {
    Column({ space: 2 }) {
      Text(((week - 1) * 7 + day).toString())
        .fontSize(14)
        .fontWeight(((week - 1) * 7 + day) === new Date().getDate() ? FontWeight.Bold : FontWeight.Normal)
        .fontColor(((week - 1) * 7 + day) === new Date().getDate() ? '#FFFFFF' : (((week - 1) * 7 + day) > 31 ? '#cccccc' : '#333333'))

      if ([8, 15, 25].includes((week - 1) * 7 + day)) {
        Text('🎂')
          .fontSize(8)
      }
    }
    .width('14.28%')
    .height(40)
    .backgroundColor(((week - 1) * 7 + day) === new Date().getDate() ? '#4ECDC4' : ([8, 15, 25].includes((week - 1) * 7 + day) ? '#fff0f0' : 'transparent'))
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
    .onClick(() => {
      let dayNumber = (week - 1) * 7 + day;
      if (dayNumber <= 31) {
        promptAction.showToast({
          message: [8, 15, 25].includes(dayNumber) ? `${dayNumber}日有生日提醒` : `查看${dayNumber}日详情`,
          duration: 1500
        });
      }
    })
  }

  /**
   * 构建日历统计卡片
   */
  @Builder
  buildCalendarStatCard(icon: string, count: string, label: string, color: string) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(20)

      Text(count)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(10)
        .fontColor('#666666')
    }
    .width('30%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 构建设置分组
   */
  @Builder
  buildSettingsSection(icon: string, title: string, items: SettingsItem[]) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Text(icon)
          .fontSize(20)

        Text(title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Column() {
        ForEach(items, (item: SettingsItem, index: number) => {
          this.buildSettingsItem(item, index === items.length - 1)
        })
      }
      .width('100%')
      .backgroundColor('#ffffff')
      .borderRadius(12)
    }
    .width('100%')
  }

  /**
   * 构建设置项
   */
  @Builder
  buildSettingsItem(item: SettingsItem, isLast: boolean) {
    Row({ space: 12 }) {
      Column({ space: 2 }) {
        Text(item.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        Text(item.subtitle)
          .fontSize(12)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      if (item.hasSwitch) {
        Toggle({ type: ToggleType.Switch, isOn: item.enabled })
          .width(40)
          .height(24)
          .selectedColor('#4ECDC4')
          .onChange((isOn: boolean) => {
            promptAction.showToast({
              message: `${item.title} ${isOn ? '已开启' : '已关闭'}`,
              duration: 1000
            });
          })
      } else {
        Text('>')
          .fontSize(16)
          .fontColor('#cccccc')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .onClick(() => {
      if (!item.hasSwitch) {
        promptAction.showToast({
          message: `点击了 ${item.title}`,
          duration: 1000
        });
      }
    })

    if (!isLast) {
      Divider()
        .color('#f0f0f0')
        .strokeWidth(1)
        .margin({ left: 16, right: 16 })
    }
  }

  /**
   * 构建祝福语卡片
   */
  @Builder
  buildGreetingCard(greeting: GreetingItem) {
    Column({ space: 8 }) {
      Row() {
        Text(greeting.category)
          .fontSize(10)
          .fontColor('#4ECDC4')
          .backgroundColor('#f0f9ff')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(12)

        if (greeting.hot) {
          Text('🔥 热门')
            .fontSize(10)
            .fontColor('#ff6b6b')
            .backgroundColor('#fff0f0')
            .padding({ left: 8, right: 8, top: 4, bottom: 4 })
            .borderRadius(12)
        }

        Blank()

        Button('复制')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#f0f0f0')
          .fontColor('#666666')
          .width(40)
          .height(24)
          .onClick(() => {
            promptAction.showToast({
              message: '祝福语已复制到剪贴板',
              duration: 1500
            });
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Text(greeting.text)
        .fontSize(14)
        .fontColor('#333333')
        .lineHeight(20)
        .width('100%')

      Row({ space: 12 }) {
        Button('使用模板')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(28)
          .onClick(() => {
            promptAction.showToast({
              message: '模板已应用到编辑区域',
              duration: 1500
            });
          })

        Button('收藏')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .width(50)
          .height(28)
          .onClick(() => {
            promptAction.showToast({
              message: '已收藏祝福语',
              duration: 1000
            });
          })

        Button('分享')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#FFD93D')
          .fontColor('#333333')
          .width(50)
          .height(28)
          .onClick(() => {
            promptAction.showToast({
              message: '祝福语分享功能',
              duration: 1000
            });
          })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.05)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建联系人列表项
   */
  @Builder
  buildContactListItem(contact: SimpleContact) {
    Row({ space: 12 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(44)
      .height(44)
      .borderRadius(22)
      .backgroundColor('#4ECDC4')
      .justifyContent(FlexAlign.Center)

      // 联系人信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          if (contact.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
          }
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 12 }) {
          Text(contact.relation)
            .fontSize(12)
            .fontColor('#666666')

          Text(contact.birthday)
            .fontSize(12)
            .fontColor('#666666')
        }

        // 亲密度星级
        Row({ space: 2 }) {
          ForEach(Array(5).fill(0), (_: number, index: number) => {
            Text('⭐')
              .fontSize(10)
              .opacity(index < contact.intimacy ? 1 : 0.3)
          })
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 操作按钮
      Column({ space: 8 }) {
        Button('详情')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#007AFF')
          .fontColor('#FFFFFF')
          .width(50)
          .height(26)
          .onClick(() => {
            promptAction.showToast({
              message: `查看 ${contact.name} 的详细信息`,
              duration: 2000
            });
          })

        Button('编辑')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .width(50)
          .height(26)
          .onClick(() => {
            promptAction.showToast({
              message: `编辑 ${contact.name} 的信息`,
              duration: 2000
            });
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.05)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建Tab栏项
   */
  @Builder
  buildTabBarItem(title: string, icon: string, index: number) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(20)
        .opacity(this.currentTabIndex === index ? 1 : 0.6)

      Text(title)
        .fontSize(10)
        .fontColor(this.currentTabIndex === index ? '#4ECDC4' : '#999999')
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}