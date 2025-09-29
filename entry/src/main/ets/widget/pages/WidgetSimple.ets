/**
 * 简洁模式小组件
 * 显示今日生日数量和简要信息
 */

@Entry(LocalStorage.getShared())
@Component
struct WidgetSimple {
  @LocalStorageProp('title') title: string = 'AI生日提醒';
  @LocalStorageProp('subtitle') subtitle: string = '今天有0人生日';
  @LocalStorageProp('todayCount') todayCount: number = 0;
  @LocalStorageProp('upcomingCount') upcomingCount: number = 0;
  @LocalStorageProp('widgetBackgroundColor') widgetBackgroundColor: string = '#FFFFFF';
  @LocalStorageProp('widgetTextColor') widgetTextColor: string = '#333333';
  @LocalStorageProp('currentDate') currentDate: string = '';

  build() {
    Column({ space: 8 }) {
      // 标题行
      Row() {
        Text('🎂')
          .fontSize(16)

        Text(this.title)
          .fontSize(14)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.widgetTextColor)
          .layoutWeight(1)

        Text(this.currentDate)
          .fontSize(10)
          .fontColor(this.widgetTextColor)
          .opacity(0.6)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      // 生日统计
      Column({ space: 4 }) {
        if (this.todayCount > 0) {
          Text(this.todayCount.toString())
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF4444')

          Text('人今日生日')
            .fontSize(10)
            .fontColor(this.widgetTextColor)
            .opacity(0.8)
        } else {
          Text('🎈')
            .fontSize(20)
            .opacity(0.5)

          Text('今日无生日')
            .fontSize(10)
            .fontColor(this.widgetTextColor)
            .opacity(0.6)
        }
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)
      .layoutWeight(1)
      .justifyContent(FlexAlign.Center)

      // 底部信息
      if (this.upcomingCount > 0) {
        Text(`本周还有${this.upcomingCount}人生日`)
          .fontSize(8)
          .fontColor(this.widgetTextColor)
          .opacity(0.7)
          .textAlign(TextAlign.Center)
          .width('100%')
      }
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
}