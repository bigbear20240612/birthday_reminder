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
import { LunarCalendar } from '../common/utils/LunarCalendar';
import { TodoService } from '../services/todo/TodoService';
import { Contact } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { CalendarDayTodos, Todo, TodoStatus, TodoPriority } from '../common/types/TodoTypes';
import { Anniversary } from '../common/types/LunarTypes';
import { DateUtils } from '../common/utils/DateUtils';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';

interface CalendarDay {
  date: string;
  day: number;
  isCurrentMonth: boolean;
  isToday: boolean;
  hasBirthday: boolean;
  birthdays: Contact[];
  lunarDay?: string;
  todos?: CalendarDayTodos;
}

@Entry
@Component
struct CalendarPage {
  @State currentDate: Date = new Date();
  @State calendarDays: CalendarDay[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State selectedDate: string = '';
  @State selectedDayBirthdays: Contact[] = [];
  @State selectedDayTodos: CalendarDayTodos | null = null;
  @State selectedDayAnniversaries: Anniversary[] = [];
  @State loading: boolean = true;
  @State showLunarCalendar: boolean = false;
  @State viewMode: 'month' | 'week' = 'month';
  @State showTodos: boolean = true; // 是否显示代办事项
  @State showAddAnniversaryDialog: boolean = false;
  @State showContactSelectionForAnniversary: boolean = false;
  @State newAnniversary: Partial<Anniversary> = {};
  @State allContacts: Contact[] = [];

  private contactService = ContactService.getInstance();
  private lunarService = LunarService.getInstance();
  private todoService = TodoService.getInstance();

  /**
   * 页面生命周期 - 即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'CalendarPage aboutToAppear');
    this.initializePage();
  }

  /**
   * 页面生命周期 - 页面显示时
   */
  onPageShow() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'CalendarPage onPageShow - refreshing calendar');
    // 每次页面显示时刷新日历数据
    this.loadCalendarData();
  }

  /**
   * 初始化页面
   */
  private async initializePage(): Promise<void> {
    try {
      this.loading = true;
      await this.loadAllContacts();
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
      const contacts = await this.contactService.getAllContacts();
      
      // 生成日历天数
      this.calendarDays = this.generateCalendarDays(this.currentDate, contacts);
      
      // 加载代办事项数据
      await this.loadTodosData();
      
      // 异步加载农历信息
      this.loadLunarInfo();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load calendar data: ${error}`);
    }
  }

  /**
   * 加载代办事项数据
   */
  private async loadTodosData(): Promise<void> {
    try {
      // 获取当前月份的代办事项
      const year = this.currentDate.getFullYear();
      const month = this.currentDate.getMonth();
      const startDate = `${year}-${(month + 1).toString().padStart(2, '0')}-01`;
      const endDate = `${year}-${(month + 1).toString().padStart(2, '0')}-31`;
      
      const todosByDate = await this.todoService.getTodosByDateRange(startDate, endDate);
      
      // 将代办事项数据合并到日历天数中
      todosByDate.forEach(todoDay => {
        const calendarDay = this.calendarDays.find(day => day.date === todoDay.date);
        if (calendarDay) {
          calendarDay.todos = todoDay;
        }
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load todos data: ${error}`);
    }
  }


  /**
   * 映射数据库关系到枚举类型
   */
  private mapRelationToEnum(relation: string): RelationType {
    switch (relation) {
      case '家人': return RelationType.FAMILY;
      case '朋友': return RelationType.FRIEND;
      case '同事': return RelationType.COLLEAGUE;
      case '其他': return RelationType.OTHER;
      default: return RelationType.FRIEND;
    }
  }

  /**
   * 映射数据库性别到枚举类型
   */
  private mapGenderToEnum(gender: string): Gender {
    switch (gender.toLowerCase()) {
      case '男':
      case 'male':
      case 'm':
        return Gender.MALE;
      case '女':
      case 'female':
      case 'f':
        return Gender.FEMALE;
      default:
        return Gender.UNKNOWN;
    }
  }

  /**
   * 加载即将到来的生日
   */
  private async loadUpcomingBirthdays(): Promise<void> {
    try {
      // 获取即将到来的生日联系人
      const allContacts = await this.contactService.getAllContacts();
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(30); // 获取30天内的生日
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
    const todayForComparison = new Date(today.getFullYear(), today.getMonth(), today.getDate());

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
        try {
          // 检查是否为今天的生日
          if (isToday && contact.birthday.daysUntilBirthday === 0) {
            return true;
          }

          if (!contact.birthday.isLunar) {
            // 公历生日处理
            const contactDate = new Date(year, contact.birthday.month - 1, contact.birthday.day);
            const contactDateString = DateUtils.formatDate(contactDate);

            if (contactDateString === dateString) {
              return true;
            }

            // 如果今年的生日已过，检查明年的生日
            if (contactDate < todayForComparison) {
              const nextYearDate = new Date(year + 1, contact.birthday.month - 1, contact.birthday.day);
              const nextYearDateString = DateUtils.formatDate(nextYearDate);
              if (nextYearDateString === dateString) {
                return true;
              }
            }
          } else {
            // 农历生日处理 - 需要转换为公历
            try {
              // 尝试当前年份的农历转公历
              const currentYearSolar = LunarCalendar.lunarToSolar(year, contact.birthday.month, contact.birthday.day, false);
              if (currentYearSolar) {
                const currentYearDate = new Date(currentYearSolar.year, currentYearSolar.month - 1, currentYearSolar.day);
                const currentYearDateString = DateUtils.formatDate(currentYearDate);
                if (currentYearDateString === dateString) {
                  return true;
                }
              }

              // 尝试下一年的农历转公历
              const nextYearSolar = LunarCalendar.lunarToSolar(year + 1, contact.birthday.month, contact.birthday.day, false);
              if (nextYearSolar) {
                const nextYearDate = new Date(nextYearSolar.year, nextYearSolar.month - 1, nextYearSolar.day);
                const nextYearDateString = DateUtils.formatDate(nextYearDate);
                if (nextYearDateString === dateString) {
                  return true;
                }
              }
            } catch (lunarError) {
              hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to convert lunar birthday for ${contact.name}: ${lunarError}`);
            }
          }

          return false;
        } catch (error) {
          hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Error checking birthday for ${contact.name}: ${error}`);
          return false;
        }
      });

      days.push({
        date: dateString,
        day: currentDate.getDate(),
        isCurrentMonth,
        isToday,
        hasBirthday: dayBirthdays.length > 0,
        birthdays: dayBirthdays,
        lunarDay: undefined // 农历日期将异步加载
      });
    }

    return days;
  }

  /**
   * 获取农历日期
   */
  private async getLunarDay(dateString: string): Promise<string> {
    try {
      const lunarDate = await this.lunarService.solarToLunar(dateString);
      return lunarDate ? lunarDate.dayName : '';
    } catch (error) {
      return '';
    }
  }

  /**
   * 异步加载农历信息
   */
  private async loadLunarInfo(): Promise<void> {
    if (!this.showLunarCalendar) {
      return;
    }

    try {
      const updatedDays = await Promise.all(
        this.calendarDays.map(async (day) => {
          if (day.isCurrentMonth) {
            const lunarDay = await this.getLunarDay(day.date);
            // 手动创建新对象，避免使用扩展操作符
            return {
              date: day.date,
              day: day.day,
              isCurrentMonth: day.isCurrentMonth,
              isToday: day.isToday,
              hasBirthday: day.hasBirthday,
              birthdays: day.birthdays,
              lunarDay: lunarDay
            } as CalendarDay;
          }
          return day;
        })
      );
      this.calendarDays = updatedDays;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load lunar info: ${error}`);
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
  private async onDateSelect(day: CalendarDay): Promise<void> {
    this.selectedDate = day.date;
    this.selectedDayBirthdays = day.birthdays;

    // 加载选中日期的代办事项 - 简化处理避免灰屏
    try {
      // 先设置默认值，避免空值导致UI异常
      this.selectedDayTodos = {
        date: day.date,
        todos: [],
        total: 0,
        completedCount: 0,
        hasHighPriority: false,
        hasReminder: false
      } as CalendarDayTodos;

      // 异步加载代办事项，即使失败也不会影响UI显示
      const todos = await this.todoService.getCalendarDayTodos(day.date);
      if (todos && todos.todos && todos.todos.length > 0) {
        this.selectedDayTodos = todos;
      }

      // 加载选中日期的纪念日数据（暂时为空数组，后续可扩展）
      this.selectedDayAnniversaries = [];

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Selected date: ${day.date}, birthdays: ${day.birthdays.length}, todos: ${this.selectedDayTodos?.todos?.length || 0}, anniversaries: ${this.selectedDayAnniversaries.length}`);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CalendarPage] Date action panel should now show for ${day.date}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load selected day todos: ${error}`);
      // 保持默认值，不设置为null
    }
  }

  /**
   * 切换农历显示
   */
  private async toggleLunarCalendar(): Promise<void> {
    this.showLunarCalendar = !this.showLunarCalendar;
    await this.loadCalendarData();
  }

  build() {
    Stack() {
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

      // 添加纪念日对话框
      if (this.showAddAnniversaryDialog) {
        this.buildAddAnniversaryDialog()
      }

      // 联系人选择对话框
      if (this.showContactSelectionForAnniversary) {
        this.buildContactSelectionDialog()
      }
    }
    .width('100%')
    .height('100%')
    .alignContent(Alignment.Center)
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
      actionText: this.showTodos ? '隐藏代办' : '显示代办',
      onAction: () => {
        this.showTodos = !this.showTodos;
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
        Button('◀')
          .type(ButtonType.Circle)
          .width('40vp')
          .height('40vp')
          .backgroundColor('transparent')
          .fontColor('#666666')
          .fontSize(16)
          .onClick(() => {
            this.changeMonth(-1);
          })
        
        Text(`${this.currentDate.getFullYear()}年${this.currentDate.getMonth() + 1}月`)
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
        
        Button('▶')
          .type(ButtonType.Circle)
          .width('40vp')
          .height('40vp')
          .backgroundColor('transparent')
          .fontColor('#666666')
          .fontSize(16)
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

        // 生日标记（优先显示）
        if (day.hasBirthday) {
          Text(`${day.birthdays.length}`)
            .fontSize(10)
            .fontColor('#ffffff')
            .backgroundColor('#ff6b6b')
            .width('16vp')
            .height('16vp')
            .borderRadius(8)
            .textAlign(TextAlign.Center)
        }
        // 农历日期
        else if (this.showLunarCalendar && day.lunarDay) {
          Text(day.lunarDay)
            .fontSize(10)
            .fontColor(day.isCurrentMonth ? '#666666' : '#cccccc')
            .maxLines(1)
        }
        // 代办事项标记
        else if (this.showTodos && day.todos && day.todos.total > 0) {
          Text(`${day.todos.total}`)
            .fontSize(10)
            .fontColor('#ffffff')
            .backgroundColor('#4caf50')
            .width('16vp')
            .height('16vp')
            .borderRadius(8)
            .textAlign(TextAlign.Center)
        }
      }
      .width('100%')
      .height('50vp')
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
    .height('50vp')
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
        Text(this.selectedDate ? `${this.selectedDate} 详情` : '即将到来的生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Row({ space: 8 }) {
          if (!this.selectedDate) {
            Text(`${this.upcomingBirthdays.length}人`)
              .fontSize(14)
              .fontColor('#666666')
          }
          
          if (this.selectedDate) {
            // 添加纪念日按钮
            Button('🎉')
              .type(ButtonType.Circle)
              .width('32vp')
              .height('32vp')
              .backgroundColor('#ff6b6b')
              .fontColor('#ffffff')
              .onClick(() => {
                this.showAddAnniversaryDialog = true;
              })

            if (this.showTodos) {
              // 添加代办事项按钮
              Button('➕')
                .type(ButtonType.Circle)
                .width('32vp')
                .height('32vp')
                .backgroundColor('#4caf50')
                .fontColor('#ffffff')
                .onClick(() => {
                  appRouter.push('pages/todo/TodoEditPage', {
                    params: { date: this.selectedDate }
                  });
                })
            }
          }
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      
      // 内容区域
      if (this.selectedDate) {
        this.buildSelectedDayContent()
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
   * 构建选中日期的内容
   */
  @Builder
  buildSelectedDayContent() {
    Column({ space: 16 }) {
      // 生日部分
      Column({ space: 8 }) {
        Text('生日提醒')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        if (this.selectedDayBirthdays.length === 0) {
          Text('这一天没有人过生日')
            .fontSize(14)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding(16)
        } else {
          ForEach(this.selectedDayBirthdays, (contact: Contact) => {
            this.buildBirthdayCard(contact)
          })
        }
      }
      .width('100%')

      // 纪念日部分
      Column({ space: 8 }) {
        Text('纪念日')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        if (this.selectedDayAnniversaries.length === 0) {
          Text('这一天没有纪念日')
            .fontSize(14)
            .fontColor('#999999')
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding(16)
        } else {
          ForEach(this.selectedDayAnniversaries, (anniversary: Anniversary) => {
            this.buildAnniversaryCard(anniversary)
          })
        }
      }
      .width('100%')

      // 代办事项部分
      if (this.showTodos) {
        Column({ space: 8 }) {
          Text('代办事项')
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')
            .alignSelf(ItemAlign.Start)
          
          if (this.selectedDayTodos && this.selectedDayTodos.todos.length > 0) {
            ForEach(this.selectedDayTodos.todos, (todo: Todo) => {
              this.buildTodoCard(todo)
            })
          } else {
            Text('这一天没有代办事项')
              .fontSize(14)
              .fontColor('#999999')
              .textAlign(TextAlign.Center)
              .width('100%')
              .padding(16)
          }
        }
        .width('100%')
      }
      
      // 清除选择按钮
      Button('清除选择')
        .type(ButtonType.Capsule)
        .fontSize(14)
        .backgroundColor('#f0f0f0')
        .fontColor('#666666')
        .height('32vp')
        .onClick(() => {
          this.selectedDate = '';
          this.selectedDayBirthdays = [];
          this.selectedDayTodos = null;
        })
    }
    .width('100%')
  }

  /**
   * 构建代办事项卡片
   */
  @Builder
  buildTodoCard(todo: Todo) {
    Row({ space: 12 }) {
      // 状态图标
      Circle({ width: 12, height: 12 })
        .fill(todo.status === TodoStatus.COMPLETED ? '#4caf50' : 
             todo.status === TodoStatus.IN_PROGRESS ? '#ff9800' : '#e0e0e0')
        .margin({ right: 4 })
      
      // 信息
      Column({ space: 4 }) {
        Text(todo.title)
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .textAlign(TextAlign.Start)
          .maxLines(1)
        
        Row({ space: 8 }) {
          if (todo.priority === TodoPriority.HIGH || todo.priority === TodoPriority.URGENT) {
            Text(todo.priority === TodoPriority.URGENT ? '紧急' : '高')
              .fontSize(10)
              .fontColor('#ffffff')
              .backgroundColor(todo.priority === TodoPriority.URGENT ? '#9c27b0' : '#f44336')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(2)
          }
          
          if (todo.reminder) {
            Text('提醒')
              .fontSize(10)
              .fontColor('#666666')
              .backgroundColor('#f0f0f0')
              .padding({ left: 4, right: 4, top: 1, bottom: 1 })
              .borderRadius(2)
          }
          
          if (todo.time) {
            Text(todo.time)
              .fontSize(10)
              .fontColor('#999999')
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 完成按钮
      if (todo.status !== TodoStatus.COMPLETED) {
        Button(todo.status === TodoStatus.IN_PROGRESS ? '进行中' : '完成')
          .type(ButtonType.Capsule)
          .fontSize(10)
          .backgroundColor(todo.status === TodoStatus.IN_PROGRESS ? '#ff9800' : '#4caf50')
          .fontColor('#ffffff')
          .width('50vp')
          .height('24vp')
          .onClick(() => {
            this.completeTodo(todo.id);
          })
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .onClick(() => {
      appRouter.push('pages/todo/TodoEditPage', { params: { id: todo.id } });
    })
  }

  /**
   * 完成代办事项
   */
  private async completeTodo(todoId: string): Promise<void> {
    try {
      await this.todoService.completeTodo(todoId);
      // 重新加载选中日期的数据
      await this.onDateSelect(this.calendarDays.find(day => day.date === this.selectedDate)!);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to complete todo: ${error}`);
    }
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
          .height('32vp')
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
   * 获取本月生日联系人
   */
  private getMonthBirthdays(): Contact[] {
    return this.calendarDays
      .filter(day => day.isCurrentMonth && day.hasBirthday)
      .flatMap(day => day.birthdays);
  }

  /**
   * 构建即将到来的生日列表
   */
  @Builder
  buildUpcomingBirthdaysList() {
    if (this.getMonthBirthdays().length === 0) {
      BirthdaysEmptyView({ timeRange: '本月' })
    } else {
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.getMonthBirthdays(), (contact: Contact) => {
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
      if (contact.avatar) {
        Image(contact.avatar)
          .width('40vp')
          .height('40vp')
          .borderRadius(20)
          .objectFit(ImageFit.Cover)
      } else {
        Text(contact.name.charAt(0))
          .width('40vp')
          .height('40vp')
          .borderRadius(20)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .textAlign(TextAlign.Center)
      }
      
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
        .width('60vp')
        .height('28vp')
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
   * 加载所有联系人
   */
  private async loadAllContacts(): Promise<void> {
    try {
      this.allContacts = await this.contactService.getAllContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CalendarPage] Loaded ${this.allContacts.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load all contacts: ${error}`);
    }
  }

  /**
   * 构建纪念日卡片
   */
  @Builder
  buildAnniversaryCard(anniversary: Anniversary) {
    Row({ space: 12 }) {
      // 纪念日图标
      Text('🎉')
        .fontSize(24)
        .width(40)
        .textAlign(TextAlign.Center)

      // 纪念日信息
      Column({ space: 4 }) {
        Text(anniversary.title)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)

        Text(`${anniversary.contactName} • ${anniversary.typeName}`)
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)

        if (anniversary.description) {
          Text(anniversary.description)
            .fontSize(12)
            .fontColor('#999999')
            .alignSelf(ItemAlign.Start)
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#fff5f5')
    .borderRadius(8)
    .onClick(() => {
      // 可以后续添加纪念日详情页
      promptAction.showToast({
        message: `查看纪念日：${anniversary.title}`,
        duration: 1500
      });
    })
  }

  /**
   * 构建添加纪念日对话框
   */
  @Builder
  buildAddAnniversaryDialog() {
    Column({ space: 20 }) {
      Text('添加纪念日')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      // 表单字段
      Column({ space: 16 }) {
        // 纪念日名称
        Column({ space: 8 }) {
          Text('纪念日名称')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '请输入纪念日名称' })
            .width('100%')
            .height(40)
            .backgroundColor('#f5f5f5')
            .borderRadius(8)
            .onChange((value: string) => {
              this.newAnniversary.title = value;
            })
        }

        // 选择联系人
        Column({ space: 8 }) {
          Text('关联联系人')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)

          Button(this.newAnniversary.contactName || '点击选择联系人')
            .width('100%')
            .height(40)
            .backgroundColor('#f0f8ff')
            .fontColor('#007AFF')
            .onClick(() => {
              this.showContactSelectionForAnniversary = true;
            })
        }

        // 纪念日类型
        Column({ space: 8 }) {
          Text('纪念日类型')
            .fontSize(14)
            .fontColor('#666666')
            .alignSelf(ItemAlign.Start)

          TextInput({ placeholder: '如：结婚纪念日、工作纪念日等' })
            .width('100%')
            .height(40)
            .backgroundColor('#f5f5f5')
            .borderRadius(8)
            .onChange((value: string) => {
              this.newAnniversary.typeName = value;
            })
        }
      }

      // 操作按钮
      Row({ space: 12 }) {
        Button('取消')
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#f5f5f5')
          .fontColor('#666666')
          .onClick(() => {
            this.showAddAnniversaryDialog = false;
            this.newAnniversary = {};
          })

        Button('保存')
          .layoutWeight(1)
          .height(40)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .onClick(() => {
            this.saveAnniversary();
          })
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(16)
    .shadow({
      radius: 12,
      color: 'rgba(0,0,0,0.15)',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ left: 20, right: 20 })
  }

  /**
   * 构建联系人选择对话框
   */
  @Builder
  buildContactSelectionDialog() {
    Column({ space: 16 }) {
      Text('选择联系人')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.allContacts, (contact: Contact) => {
            Row({ space: 12 }) {
              // 头像
              Text(contact.name.substring(0, 1))
                .fontSize(16)
                .fontColor('#ffffff')
                .width(36)
                .height(36)
                .textAlign(TextAlign.Center)
                .backgroundColor('#4ECDC4')
                .borderRadius(18)

              // 联系人信息
              Column({ space: 2 }) {
                Text(contact.name)
                  .fontSize(16)
                  .fontWeight(FontWeight.Medium)
                  .fontColor('#333333')
                  .alignSelf(ItemAlign.Start)

                Text(`${contact.relation} • ${contact.birthday}`)
                  .fontSize(14)
                  .fontColor('#666666')
                  .alignSelf(ItemAlign.Start)
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding(12)
            .backgroundColor('#f9f9f9')
            .borderRadius(8)
            .onClick(() => {
              this.newAnniversary.contactId = contact.id;
              this.newAnniversary.contactName = contact.name;
              this.showContactSelectionForAnniversary = false;
            })
          })
        }
      }
      .height(300)

      Button('取消')
        .width('100%')
        .height(40)
        .backgroundColor('#f5f5f5')
        .fontColor('#666666')
        .onClick(() => {
          this.showContactSelectionForAnniversary = false;
        })
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(16)
    .shadow({
      radius: 12,
      color: 'rgba(0,0,0,0.15)',
      offsetX: 0,
      offsetY: 4
    })
    .margin({ left: 20, right: 20 })
  }

  /**
   * 保存纪念日
   */
  private saveAnniversary(): void {
    if (!this.newAnniversary.title || !this.newAnniversary.contactId || !this.newAnniversary.typeName) {
      promptAction.showToast({
        message: '请填写完整的纪念日信息',
        duration: 2000
      });
      return;
    }

    // 创建纪念日对象
    const anniversary: Anniversary = {
      id: Date.now().toString(),
      title: this.newAnniversary.title!,
      contactId: this.newAnniversary.contactId!,
      contactName: this.newAnniversary.contactName!,
      date: new Date(this.selectedDate),
      type: 'custom',
      typeName: this.newAnniversary.typeName!,
      startYear: new Date().getFullYear(),
      reminderDays: 0,
      createTime: new Date(),
      reminderEnabled: true,
      achievements: []
    };

    // 添加到当前选中日期的纪念日列表
    this.selectedDayAnniversaries.push(anniversary);

    // 关闭对话框并重置表单
    this.showAddAnniversaryDialog = false;
    this.newAnniversary = {};

    promptAction.showToast({
      message: '纪念日添加成功！',
      duration: 2000
    });

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[CalendarPage] Anniversary added: ${anniversary.title} for ${anniversary.contactName}`);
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