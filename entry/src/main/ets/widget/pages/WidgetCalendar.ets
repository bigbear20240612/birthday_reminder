/**
 * 日历模式小组件
 * 显示带有生日标记的日历
 */

@Entry(LocalStorage.getShared())
@Component
struct WidgetCalendar {
  @LocalStorageProp('title') title: string = 'AI生日提醒';
  @LocalStorageProp('todayCount') todayCount: number = 0;
  @LocalStorageProp('widgetBackgroundColor') widgetBackgroundColor: string = '#FFFFFF';
  @LocalStorageProp('widgetTextColor') widgetTextColor: string = '#333333';
  @LocalStorageProp('currentDate') currentDate: string = '';

  private currentMonth: number = new Date().getMonth() + 1;
  private currentYear: number = new Date().getFullYear();
  private today: number = new Date().getDate();

  build() {
    Column({ space: 8 }) {
      // 标题行
      Row() {
        Text('📅')
          .fontSize(16)

        Text(`${this.currentYear}年${this.currentMonth}月`)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.widgetTextColor)
          .layoutWeight(1)

        if (this.todayCount > 0) {
          Text(`${this.todayCount}人生日`)
            .fontSize(9)
            .fontColor('#FF4444')
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor('#FEE2E2')
            .borderRadius(8)
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 星期标题
      Row() {
        ForEach(['日', '一', '二', '三', '四', '五', '六'], (day: string) => {
          Text(day)
            .fontSize(8)
            .fontColor(this.widgetTextColor)
            .opacity(0.6)
            .width('14.28%')
            .textAlign(TextAlign.Center)
        })
      }
      .width('100%')

      // 日历网格
      Column({ space: 2 }) {
        ForEach(this.getCalendarWeeks(), (week: number[]) => {
          Row() {
            ForEach(week, (day: number) => {
              Column() {
                if (day > 0) {
                  Text(day.toString())
                    .fontSize(8)
                    .fontColor(day === this.today ? '#FFFFFF' : this.widgetTextColor)
                    .fontWeight(day === this.today ? FontWeight.Bold : FontWeight.Normal)
                } else {
                  Text('')
                    .fontSize(8)
                }
              }
              .width('14.28%')
              .height(16)
              .backgroundColor(this.getDayBackgroundColor(day))
              .borderRadius(4)
              .justifyContent(FlexAlign.Center)
            })
          }
          .width('100%')
        })
      }
      .width('100%')
      .layoutWeight(1)

      // 底部说明
      Row({ space: 8 }) {
        Row({ space: 2 }) {
          Circle({ width: 6, height: 6 })
            .fill('#FF4444')

          Text('今天')
            .fontSize(8)
            .fontColor(this.widgetTextColor)
            .opacity(0.7)
        }

        Row({ space: 2 }) {
          Circle({ width: 6, height: 6 })
            .fill('#FEE2E2')

          Text('生日')
            .fontSize(8)
            .fontColor(this.widgetTextColor)
            .opacity(0.7)
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor(this.widgetBackgroundColor)
    .borderRadius(12)
    .shadow({
      radius: 4,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 获取日历周数据
   */
  private getCalendarWeeks(): number[][] {
    const weeks: number[][] = [];
    const daysInMonth = new Date(this.currentYear, this.currentMonth, 0).getDate();
    const firstDayWeekday = new Date(this.currentYear, this.currentMonth - 1, 1).getDay();

    let day = 1;

    for (let week = 0; week < 6; week++) {
      const weekDays: number[] = [];

      for (let dayOfWeek = 0; dayOfWeek < 7; dayOfWeek++) {
        if (week === 0 && dayOfWeek < firstDayWeekday) {
          weekDays.push(0); // 空白日期
        } else if (day > daysInMonth) {
          weekDays.push(0); // 空白日期
        } else {
          weekDays.push(day);
          day++;
        }
      }

      weeks.push(weekDays);

      if (day > daysInMonth) {
        break;
      }
    }

    return weeks;
  }

  /**
   * 获取日期背景颜色
   */
  private getDayBackgroundColor(day: number): string {
    if (day === 0) {
      return 'transparent';
    }

    if (day === this.today) {
      return '#FF4444'; // 今天
    }

    // 这里可以根据实际生日数据来判断
    // 模拟一些生日日期
    const birthdayDays = [3, 15, 22, 28];
    if (birthdayDays.includes(day)) {
      return '#FEE2E2'; // 有生日的日期
    }

    return 'transparent';
  }
}