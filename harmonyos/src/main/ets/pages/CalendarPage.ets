/**
 * 日历页面
 * 显示生日日历和即将到来的生日提醒
 */

import { AppHeader } from '../components/common/AppHeader';
import { PageLoadingView } from '../components/common/LoadingView';
import { BirthdaysEmptyView } from '../components/common/EmptyView';
import { appRouter } from '../common/router/AppRouter';
import { ContactService } from '../services/data/ContactService';
import { LunarService } from '../services/lunar/LunarService';
import { Contact } from '../common/types/ContactTypes';
import { DateUtils } from '../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

interface CalendarDay {
  date: string;
  day: number;
  isCurrentMonth: boolean;
  isToday: boolean;
  hasBirthday: boolean;
  birthdays: Contact[];
  lunarDay?: string;
}

@Entry
@Component
struct CalendarPage {
  @State currentDate: Date = new Date();
  @State calendarDays: CalendarDay[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State selectedDate: string = '';
  @State selectedDayBirthdays: Contact[] = [];
  @State loading: boolean = true;
  @State showLunarCalendar: boolean = false;
  @State viewMode: 'month' | 'week' = 'month';

  private contactService = ContactService.getInstance();
  private lunarService = LunarService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'CalendarPage aboutToAppear');
    this.initializePage();
  }

  /**
   * 初始化页面
   */
  private async initializePage(): Promise<void> {
    try {
      this.loading = true;
      await this.loadCalendarData();
      await this.loadUpcomingBirthdays();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize calendar page: ${error}`);
    } finally {
      this.loading = false;
    }
  }

  /**
   * 加载日历数据
   */
  private async loadCalendarData(): Promise<void> {
    try {
      // 获取当前月份的所有联系人
      const contacts = await this.contactService.searchContacts({ pageSize: 1000 });
      
      // 生成日历天数
      this.calendarDays = this.generateCalendarDays(this.currentDate, contacts);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load calendar data: ${error}`);
    }
  }

  /**
   * 加载即将到来的生日
   */
  private async loadUpcomingBirthdays(): Promise<void> {
    try {
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(30);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load upcoming birthdays: ${error}`);
    }
  }

  /**
   * 生成日历天数
   */
  private generateCalendarDays(date: Date, contacts: Contact[]): CalendarDay[] {
    const year = date.getFullYear();
    const month = date.getMonth();
    const today = new Date();
    const todayString = DateUtils.formatDate(today);

    // 获取月份第一天和最后一天
    const firstDay = new Date(year, month, 1);
    const lastDay = new Date(year, month + 1, 0);
    
    // 获取第一天是星期几（0-6，0为周日）
    const firstDayWeek = firstDay.getDay();
    
    // 计算日历开始日期（包含上个月的天数）
    const startDate = new Date(firstDay);
    startDate.setDate(startDate.getDate() - firstDayWeek);
    
    const days: CalendarDay[] = [];
    
    // 生成42天的日历（6周）
    for (let i = 0; i < 42; i++) {
      const currentDate = new Date(startDate);
      currentDate.setDate(startDate.getDate() + i);
      
      const dateString = DateUtils.formatDate(currentDate);
      const isCurrentMonth = currentDate.getMonth() === month;
      const isToday = dateString === todayString;
      
      // 查找当天的生日
      const dayBirthdays = contacts.filter(contact => {
        if (!contact.birthday.nextBirthday) return false;
        return contact.birthday.nextBirthday === dateString ||
               (contact.birthday.daysUntilBirthday === 0 && isToday);
      });

      days.push({
        date: dateString,
        day: currentDate.getDate(),
        isCurrentMonth,
        isToday,
        hasBirthday: dayBirthdays.length > 0,
        birthdays: dayBirthdays,
        lunarDay: this.showLunarCalendar ? this.getLunarDay(dateString) : undefined
      });
    }

    return days;
  }

  /**
   * 获取农历日期
   */
  private getLunarDay(dateString: string): string {
    try {
      const lunarDate = this.lunarService.solarToLunar(dateString);
      return lunarDate ? lunarDate.dayName : '';
    } catch (error) {
      return '';
    }
  }

  /**
   * 切换月份
   */
  private async changeMonth(offset: number): Promise<void> {
    const newDate = new Date(this.currentDate);
    newDate.setMonth(newDate.getMonth() + offset);
    this.currentDate = newDate;
    await this.loadCalendarData();
  }

  /**
   * 选择日期
   */
  private onDateSelect(day: CalendarDay): void {
    this.selectedDate = day.date;
    this.selectedDayBirthdays = day.birthdays;
  }

  /**
   * 切换农历显示
   */
  private async toggleLunarCalendar(): Promise<void> {
    this.showLunarCalendar = !this.showLunarCalendar;
    await this.loadCalendarData();
  }

  build() {
    Column() {
      // 页面头部
      this.buildHeader()
      
      if (this.loading) {
        PageLoadingView({ message: '加载日历数据中...' })
      } else {
        this.buildContent()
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
      title: '生日日历',
      showBack: false,
      showAction: true,
      actionText: this.showLunarCalendar ? '公历' : '农历',
      onAction: () => {
        this.toggleLunarCalendar();
      }
    })
  }

  /**
   * 构建页面内容
   */
  @Builder
  buildContent() {
    Column() {
      // 日历头部控制
      this.buildCalendarHeader()
      
      // 日历网格
      this.buildCalendarGrid()
      
      // 即将到来的生日列表
      this.buildUpcomingBirthdays()
    }
    .width('100%')
    .layoutWeight(1)
  }

  /**
   * 构建日历头部
   */
  @Builder
  buildCalendarHeader() {
    Column({ space: 16 }) {
      // 月份导航
      Row() {
        Button() {
          Image($r('app.media.ic_arrow_left'))
            .width(20)
            .height(20)
            .fillColor('#666666')
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor('transparent')
        .onClick(() => {
          this.changeMonth(-1);
        })
        
        Text(`${this.currentDate.getFullYear()}年${this.currentDate.getMonth() + 1}月`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Button() {
          Image($r('app.media.ic_arrow_right'))
            .width(20)
            .height(20)
            .fillColor('#666666')
        }
        .type(ButtonType.Circle)
        .width(40)
        .height(40)
        .backgroundColor('transparent')
        .onClick(() => {
          this.changeMonth(1);
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      
      // 星期标题
      Row() {
        ForEach(['日', '一', '二', '三', '四', '五', '六'], (weekDay: string) => {
          Text(weekDay)
            .fontSize(14)
            .fontColor('#666666')
            .textAlign(TextAlign.Center)
            .width(`${100/7}%`)
        })
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
  }

  /**
   * 构建日历网格
   */
  @Builder
  buildCalendarGrid() {
    Column() {
      ForEach(this.getWeeksData(), (week: CalendarDay[]) => {
        Row() {
          ForEach(week, (day: CalendarDay) => {
            this.buildCalendarDay(day)
          })
        }
        .width('100%')
      })
    }
    .width('100%')
    .backgroundColor('#ffffff')
    .padding({ left: 8, right: 8, bottom: 8 })
  }

  /**
   * 构建日历天数
   */
  @Builder
  buildCalendarDay(day: CalendarDay) {
    Stack() {
      Column({ space: 2 }) {
        // 日期数字
        Text(day.day.toString())
          .fontSize(16)
          .fontColor(day.isCurrentMonth ? 
            (day.isToday ? '#ffffff' : '#333333') : 
            '#cccccc')
          .fontWeight(day.isToday ? FontWeight.Bold : FontWeight.Normal)
        
        // 农历日期或生日标记
        if (this.showLunarCalendar && day.lunarDay) {
          Text(day.lunarDay)
            .fontSize(10)
            .fontColor(day.isCurrentMonth ? '#666666' : '#cccccc')
            .maxLines(1)
        } else if (day.hasBirthday) {
          Text(`${day.birthdays.length}`)
            .fontSize(10)
            .fontColor('#ffffff')
            .backgroundColor('#ff6b6b')
            .width(16)
            .height(16)
            .borderRadius(8)
            .textAlign(TextAlign.Center)
        }
      }
      .width('100%')
      .height(50)
      .justifyContent(FlexAlign.Center)
      
      // 今天的背景
      if (day.isToday) {
        Circle({ width: 36, height: 36 })
          .fill('#007AFF')
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-50%' })
      }
      
      // 选中状态
      if (day.date === this.selectedDate && !day.isToday) {
        Circle({ width: 36, height: 36 })
          .fill('transparent')
          .stroke('#007AFF')
          .strokeWidth(2)
          .position({ x: '50%', y: '50%' })
          .translate({ x: '-50%', y: '-50%' })
      }
    }
    .width(`${100/7}%`)
    .height(50)
    .onClick(() => {
      this.onDateSelect(day);
    })
  }

  /**
   * 构建即将到来的生日列表
   */
  @Builder
  buildUpcomingBirthdays() {
    Column({ space: 12 }) {
      Row() {
        Text(this.selectedDate ? `${this.selectedDate} 生日` : '即将到来的生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        if (!this.selectedDate) {
          Text(`${this.upcomingBirthdays.length}人`)
            .fontSize(14)
            .fontColor('#666666')
        }
      }
      .width('100%')
      
      // 生日列表
      if (this.selectedDate) {
        this.buildSelectedDayBirthdays()
      } else {
        this.buildUpcomingBirthdaysList()
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .margin({ top: 8 })
    .layoutWeight(1)
  }

  /**
   * 构建选中日期的生日
   */
  @Builder
  buildSelectedDayBirthdays() {
    if (this.selectedDayBirthdays.length === 0) {
      Column({ space: 16 }) {
        Text('这一天没有人过生日')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
        
        Button('清除选择')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#f0f0f0')
          .fontColor('#666666')
          .height(32)
          .onClick(() => {
            this.selectedDate = '';
            this.selectedDayBirthdays = [];
          })
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .padding(20)
    } else {
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.selectedDayBirthdays, (contact: Contact) => {
            this.buildBirthdayCard(contact)
          })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
  }

  /**
   * 构建即将到来的生日列表
   */
  @Builder
  buildUpcomingBirthdaysList() {
    if (this.upcomingBirthdays.length === 0) {
      BirthdaysEmptyView({ timeRange: '近期' })
    } else {
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.upcomingBirthdays, (contact: Contact) => {
            this.buildBirthdayCard(contact)
          })
        }
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
    }
  }

  /**
   * 构建生日卡片
   */
  @Builder
  buildBirthdayCard(contact: Contact) {
    Row({ space: 12 }) {
      // 头像
      Image(contact.avatar || $r('app.media.ic_avatar_default'))
        .width(40)
        .height(40)
        .borderRadius(20)
        .objectFit(ImageFit.Cover)
      
      // 信息
      Column({ space: 4 }) {
        Text(contact.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Row({ space: 8 }) {
          Text(contact.birthday.daysUntilBirthday === 0 ? 
            '今天生日！' : 
            `${contact.birthday.daysUntilBirthday}天后`)
            .fontSize(12)
            .fontColor(contact.birthday.daysUntilBirthday === 0 ? '#ff6b6b' : '#666666')
          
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
      
      // 发祝福按钮
      Button(contact.birthday.daysUntilBirthday === 0 ? '发祝福' : '提醒')
        .type(ButtonType.Capsule)
        .fontSize(12)
        .backgroundColor(contact.birthday.daysUntilBirthday === 0 ? '#ff6b6b' : '#007AFF')
        .width(60)
        .height(28)
        .onClick(() => {
          if (contact.birthday.daysUntilBirthday === 0) {
            appRouter.goGreetingSend(contact.id);
          } else {
            // TODO: 设置提醒
          }
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .onClick(() => {
      appRouter.goContactDetail(contact.id);
    })
  }

  /**
   * 获取周数据（用于渲染）
   */
  private getWeeksData(): CalendarDay[][] {
    const weeks: CalendarDay[][] = [];
    for (let i = 0; i < this.calendarDays.length; i += 7) {
      weeks.push(this.calendarDays.slice(i, i + 7));
    }
    return weeks;
  }
}