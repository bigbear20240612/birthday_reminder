/**
 * 生日列表页面
 * 按不同时间维度显示生日列表
 */

import { AppHeader } from '../../components/common/AppHeader';
import { PageLoadingView } from '../../components/common/LoadingView';
import { BirthdaysEmptyView } from '../../components/common/EmptyView';
import { appRouter } from '../../common/router/AppRouter';
import { ContactService } from '../../services/data/ContactService';
import { Contact } from '../../common/types/ContactTypes';
import { DateUtils } from '../../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';

interface BirthdayGroup {
  title: string;
  description: string;
  contacts: Contact[];
  color: string;
}

@Entry
@Component
struct BirthdayListPage {
  @State birthdayGroups: BirthdayGroup[] = [];
  @State loading: boolean = true;
  @State selectedFilter: string = 'upcoming'; // upcoming, today, thisWeek, thisMonth, all
  @State showFilterMenu: boolean = false;

  private contactService = ContactService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'BirthdayListPage aboutToAppear');
    this.loadBirthdays();
  }

  /**
   * 加载生日数据
   */
  private async loadBirthdays(): Promise<void> {
    try {
      this.loading = true;
      await this.loadBirthdaysByFilter(this.selectedFilter);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load birthdays: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 根据筛选条件加载生日
   */
  private async loadBirthdaysByFilter(filter: string): Promise<void> {
    const groups: BirthdayGroup[] = [];

    switch (filter) {
      case 'today':
        const todayContacts = await this.contactService.getTodayBirthdayContacts();
        groups.push({
          title: '今天生日',
          description: `${todayContacts.length}人`,
          contacts: todayContacts,
          color: '#ff6b6b'
        });
        break;

      case 'thisWeek':
        const thisWeekContacts = await this.contactService.getUpcomingBirthdayContacts(7);
        groups.push({
          title: '本周生日',
          description: `${thisWeekContacts.length}人`,
          contacts: thisWeekContacts,
          color: '#ff9500'
        });
        break;

      case 'thisMonth':
        const thisMonthContacts = await this.contactService.getUpcomingBirthdayContacts(30);
        groups.push({
          title: '本月生日',
          description: `${thisMonthContacts.length}人`,
          contacts: thisMonthContacts,
          color: '#34c759'
        });
        break;

      case 'upcoming':
      default:
        await this.loadUpcomingBirthdays(groups);
        break;

      case 'all':
        await this.loadAllBirthdaysByMonth(groups);
        break;
    }

    this.birthdayGroups = groups;
  }

  /**
   * 加载即将到来的生日（分组）
   */
  private async loadUpcomingBirthdays(groups: BirthdayGroup[]): Promise<void> {
    // 今天生日
    const todayContacts = await this.contactService.getTodayBirthdayContacts();
    if (todayContacts.length > 0) {
      groups.push({
        title: '今天生日',
        description: '🎉',
        contacts: todayContacts,
        color: '#ff6b6b'
      });
    }

    // 明天生日
    const tomorrowContacts = await this.getContactsByDaysUntil(1);
    if (tomorrowContacts.length > 0) {
      groups.push({
        title: '明天生日',
        description: '即将到来',
        contacts: tomorrowContacts,
        color: '#ff9500'
      });
    }

    // 本周生日（2-7天）
    const thisWeekContacts = await this.getContactsByDaysRange(2, 7);
    if (thisWeekContacts.length > 0) {
      groups.push({
        title: '本周生日',
        description: `${thisWeekContacts.length}人`,
        contacts: thisWeekContacts,
        color: '#34c759'
      });
    }

    // 本月生日（8-30天）
    const thisMonthContacts = await this.getContactsByDaysRange(8, 30);
    if (thisMonthContacts.length > 0) {
      groups.push({
        title: '本月其他',
        description: `${thisMonthContacts.length}人`,
        contacts: thisMonthContacts,
        color: '#007AFF'
      });
    }

    // 下个月生日（31-60天）
    const nextMonthContacts = await this.getContactsByDaysRange(31, 60);
    if (nextMonthContacts.length > 0) {
      groups.push({
        title: '下个月',
        description: `${nextMonthContacts.length}人`,
        contacts: nextMonthContacts,
        color: '#5856d6'
      });
    }
  }

  /**
   * 按月份加载所有生日
   */
  private async loadAllBirthdaysByMonth(groups: BirthdayGroup[]): Promise<void> {
    const allContacts = await this.contactService.searchContacts({ pageSize: 1000 });
    
    // 按月份分组
    const monthGroups = new Map<number, Contact[]>();
    
    allContacts.forEach(contact => {
      if (contact.birthday.date) {
        const birthMonth = new Date(contact.birthday.date).getMonth() + 1;
        if (!monthGroups.has(birthMonth)) {
          monthGroups.set(birthMonth, []);
        }
        monthGroups.get(birthMonth)?.push(contact);
      }
    });

    // 生成月份组
    for (let month = 1; month <= 12; month++) {
      const monthContacts = monthGroups.get(month) || [];
      if (monthContacts.length > 0) {
        // 按日期排序
        monthContacts.sort((a, b) => {
          const dateA = new Date(a.birthday.date).getDate();
          const dateB = new Date(b.birthday.date).getDate();
          return dateA - dateB;
        });

        groups.push({
          title: `${month}月`,
          description: `${monthContacts.length}人`,
          contacts: monthContacts,
          color: this.getMonthColor(month)
        });
      }
    }
  }

  /**
   * 获取指定天数后的联系人
   */
  private async getContactsByDaysUntil(days: number): Promise<Contact[]> {
    const allContacts = await this.contactService.searchContacts({ pageSize: 1000 });
    return allContacts.filter(contact => contact.birthday.daysUntilBirthday === days);
  }

  /**
   * 获取指定天数范围内的联系人
   */
  private async getContactsByDaysRange(minDays: number, maxDays: number): Promise<Contact[]> {
    const allContacts = await this.contactService.searchContacts({ pageSize: 1000 });
    return allContacts.filter(contact => {
      const days = contact.birthday.daysUntilBirthday || 365;
      return days >= minDays && days <= maxDays;
    });
  }

  /**
   * 获取月份颜色
   */
  private getMonthColor(month: number): string {
    const colors = [
      '#ff6b6b', '#ff9500', '#ffcc00', '#34c759',
      '#00c7be', '#007AFF', '#5856d6', '#af52de',
      '#ff2d92', '#ff3b30', '#ff9500', '#34c759'
    ];
    return colors[month - 1] || '#007AFF';
  }

  /**
   * 筛选器变更
   */
  private async onFilterChange(filter: string): Promise<void> {
    this.selectedFilter = filter;
    this.showFilterMenu = false;
    await this.loadBirthdays();
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      // 筛选栏
      this.buildFilterBar()
      
      if (this.loading) {
        PageLoadingView({ message: '加载生日列表中...' })
      } else {
        this.buildContent()
      }
      
      // 筛选菜单
      if (this.showFilterMenu) {
        this.buildFilterMenu()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
  }

  /**
   * 构建页面头部
   */
  @Builder
  buildHeader() {
    AppHeader({
      title: '生日列表',
      showBack: true,
      showAction: true,
      actionIcon: $r('app.media.ic_filter'),
      onAction: () => {
        this.showFilterMenu = !this.showFilterMenu;
      }
    })
  }

  /**
   * 构建筛选栏
   */
  @Builder
  buildFilterBar() {
    Row({ space: 12 }) {
      this.buildFilterChip('即将到来', 'upcoming')
      this.buildFilterChip('今天', 'today')
      this.buildFilterChip('本周', 'thisWeek')
      this.buildFilterChip('本月', 'thisMonth')
      this.buildFilterChip('全部', 'all')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
  }

  /**
   * 构建筛选芯片
   */
  @Builder
  buildFilterChip(label: string, value: string) {
    Button(label)
      .type(ButtonType.Capsule)
      .fontSize(14)
      .fontColor(this.selectedFilter === value ? '#ffffff' : '#666666')
      .backgroundColor(this.selectedFilter === value ? '#007AFF' : '#f0f0f0')
      .height('32vp')
      .onClick(() => {
        this.onFilterChange(value);
      })
  }

  /**
   * 构建页面内容
   */
  @Builder
  buildContent() {
    if (this.birthdayGroups.length === 0) {
      BirthdaysEmptyView({ timeRange: this.getFilterLabel(this.selectedFilter) })
    } else {
      List({ space: 16 }) {
        ForEach(this.birthdayGroups, (group: BirthdayGroup) => {
          ListItem() {
            this.buildBirthdayGroup(group)
          }
        })
      }
      .width('100%')
      .layoutWeight(1)
      .padding(16)
      .scrollBar(BarState.Off)
    }
  }

  /**
   * 构建生日分组
   */
  @Builder
  buildBirthdayGroup(group: BirthdayGroup) {
    Column({ space: 12 }) {
      // 分组标题
      Row({ space: 8 }) {
        Circle({ width: 8, height: 8 })
          .fill(group.color)
        
        Text(group.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Text(group.description)
          .fontSize(14)
          .fontColor('#666666')
      }
      .width('100%')
      
      // 联系人列表
      Column({ space: 8 }) {
        ForEach(group.contacts, (contact: Contact) => {
          this.buildBirthdayItem(contact)
        })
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
   * 构建生日项
   */
  @Builder
  buildBirthdayItem(contact: Contact) {
    Row({ space: 12 }) {
      // 头像
      Image(contact.avatar || $r('app.media.ic_avatar_default'))
        .width('40vp')
        .height('40vp')
        .borderRadius(20)
        .objectFit(ImageFit.Cover)
      
      // 信息
      Column({ space: 4 }) {
        Text(contact.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Row({ space: 8 }) {
          Text(this.getBirthdayText(contact))
            .fontSize(12)
            .fontColor('#666666')
          
          Text(`${contact.birthday.age}岁`)
            .fontSize(12)
            .fontColor('#999999')
          
          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#666666')
              .backgroundColor('#f0f0f0')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(2)
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 操作按钮
      Row({ space: 8 }) {
        if (contact.birthday.daysUntilBirthday === 0) {
          Button('发祝福')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor('#ff6b6b')
            .fontColor('#ffffff')
            .width('60vp')
            .height('28vp')
            .onClick(() => {
              appRouter.goGreetingSend(contact.id);
            })
        } else {
          Button('提醒')
            .type(ButtonType.Capsule)
            .fontSize(12)
            .backgroundColor('#007AFF')
            .fontColor('#ffffff')
            .width('50vp')
            .height('28vp')
            .onClick(() => {
              // TODO: 设置生日提醒
            })
        }
      }
    }
    .width('100%')
    .padding(8)
    .borderRadius(8)
    .backgroundColor('#f8f9fa')
    .onClick(() => {
      appRouter.goContactDetail(contact.id);
    })
  }

  /**
   * 构建筛选菜单
   */
  @Builder
  buildFilterMenu() {
    Column() {
      // 背景遮罩
      Row()
        .width('100%')
        .layoutWeight(1)
        .backgroundColor('rgba(0,0,0,0.3)')
        .onClick(() => {
          this.showFilterMenu = false;
        })
      
      // 菜单内容
      Column({ space: 1 }) {
        this.buildFilterMenuItem('即将到来', 'upcoming')
        this.buildFilterMenuItem('今天', 'today')
        this.buildFilterMenuItem('本周', 'thisWeek')
        this.buildFilterMenuItem('本月', 'thisMonth')
        this.buildFilterMenuItem('全部', 'all')
        
        // 取消按钮
        Button('取消')
          .width('100%')
          .height('50vp')
          .backgroundColor('#ffffff')
          .fontColor('#007AFF')
          .fontSize(16)
          .margin({ top: 8 })
          .onClick(() => {
            this.showFilterMenu = false;
          })
      }
      .padding(16)
      .backgroundColor('transparent')
    }
    .width('100%')
    .height('100%')
    .position({ x: 0, y: 0 })
  }

  /**
   * 构建筛选菜单项
   */
  @Builder
  buildFilterMenuItem(label: string, value: string) {
    Button(label)
      .width('100%')
      .height('50vp')
      .backgroundColor('#ffffff')
      .fontColor(this.selectedFilter === value ? '#007AFF' : '#333333')
      .fontSize(16)
      .onClick(() => {
        this.onFilterChange(value);
      })
  }

  /**
   * 获取生日文本
   */
  private getBirthdayText(contact: Contact): string {
    const days = contact.birthday.daysUntilBirthday;
    if (days === 0) {
      return '今天生日';
    } else if (days === 1) {
      return '明天生日';
    } else if (days && days <= 7) {
      return `${days}天后生日`;
    } else if (contact.birthday.date) {
      return DateUtils.formatDate(new Date(contact.birthday.date), 'MM-dd');
    }
    return '';
  }

  /**
   * 获取筛选标签
   */
  private getFilterLabel(filter: string): string {
    switch (filter) {
      case 'upcoming': return '即将到来';
      case 'today': return '今天';
      case 'thisWeek': return '本周';
      case 'thisMonth': return '本月';
      case 'all': return '全部';
      default: return '即将到来';
    }
  }
}