/**
 * 详细模式小组件
 * 显示具体的生日信息列表
 */

interface WidgetBirthdayInfo {
  name: string;
  relation: string;
  isLunar: boolean;
}

@Entry(LocalStorage.getShared())
@Component
struct WidgetDetailed {
  @LocalStorageProp('title') title: string = 'AI生日提醒';
  @LocalStorageProp('subtitle') subtitle: string = '今天有0人生日';
  @LocalStorageProp('todayCount') todayCount: number = 0;
  @LocalStorageProp('todayBirthdays') todayBirthdays: Array<WidgetBirthdayInfo> = [];
  @LocalStorageProp('widgetBackgroundColor') widgetBackgroundColor: string = '#FFFFFF';
  @LocalStorageProp('widgetTextColor') widgetTextColor: string = '#333333';
  @LocalStorageProp('showLunar') showLunar: boolean = false;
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

      // 副标题
      Text(this.subtitle)
        .fontSize(12)
        .fontColor(this.widgetTextColor)
        .opacity(0.8)
        .width('100%')

      // 生日列表
      Column({ space: 6 }) {
        if (this.todayBirthdays.length > 0) {
          ForEach(this.todayBirthdays, (birthday: WidgetBirthdayInfo) => {
            Row({ space: 8 }) {
              Text('🎉')
                .fontSize(12)

              Column({ space: 2 }) {
                Text(birthday.name)
                  .fontSize(12)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(this.widgetTextColor)

                Row({ space: 4 }) {
                  Text(birthday.relation)
                    .fontSize(9)
                    .fontColor(this.widgetTextColor)
                    .opacity(0.7)

                  if (this.showLunar && birthday.isLunar) {
                    Text('农历')
                      .fontSize(8)
                      .fontColor('#FF4444')
                      .padding({ left: 4, right: 4, top: 1, bottom: 1 })
                      .backgroundColor('#FEE2E2')
                      .borderRadius(4)
                  }
                }
              }
              .alignItems(HorizontalAlign.Start)
              .layoutWeight(1)
            }
            .width('100%')
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .backgroundColor('rgba(255,68,68,0.1)')
            .borderRadius(6)
          })
        } else {
          Column({ space: 4 }) {
            Text('🎈')
              .fontSize(20)
              .opacity(0.5)

            Text('今天没有人过生日')
              .fontSize(10)
              .fontColor(this.widgetTextColor)
              .opacity(0.6)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)
          .padding(16)
        }
      }
      .width('100%')
      .layoutWeight(1)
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