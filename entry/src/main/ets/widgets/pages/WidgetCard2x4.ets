/**
 * 2x4 中尺寸生日提醒卡片
 * 显示多个即将到来的生日
 */

@Entry
@Component
struct WidgetCard2x4 {
  @LocalStorageLink('widgetData') widgetData: any = {};

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.widgetData.hasData) {
        this.buildBirthdayList()
      } else {
        this.buildEmptyView()
      }
      
      // 底部信息
      this.buildFooter()
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor($r('app.color.widget_background'))
    .borderRadius(16)
    .justifyContent(FlexAlign.SpaceBetween)
    .onClick(() => {
      this.onWidgetClick();
    })
  }

  /**
   * 构建头部
   */
  @Builder
  buildHeader() {
    Row() {
      Image($r('app.media.ic_birthday_cake'))
        .width('20vp')
        .height('20vp')
        .fillColor($r('app.color.primary'))

      Text('AI生日提醒')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .margin({ left: 8 })

      if (this.widgetData.hasData && this.widgetData.totalCount > 0) {
        Text(`${this.widgetData.totalCount}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('20vp')
          .height('20vp')
          .textAlign(TextAlign.Center)
          .backgroundColor($r('app.color.primary_background'))
          .borderRadius(10)
      }
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建生日列表
   */
  @Builder
  buildBirthdayList() {
    Column({ space: 8 }) {
      ForEach(this.widgetData.birthdayList || [], (item: any, index: number) => {
        if (index < 3) { // 最多显示3个
          this.buildBirthdayItem(item)
        }
      })

      // 如果有更多项目，显示提示
      if (this.widgetData.birthdayList && this.widgetData.birthdayList.length > 3) {
        Text(`还有 ${this.widgetData.birthdayList.length - 3} 个生日...`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .textAlign(TextAlign.Center)
          .margin({ top: 4 })
      }
    }
    .width('100%')
    .layoutWeight(1)
    .margin({ top: 12, bottom: 8 })
  }

  /**
   * 构建单个生日项
   */
  @Builder
  buildBirthdayItem(item: any) {
    Row() {
      // 头像
      if (item.avatar) {
        Image(item.avatar)
          .width('32vp')
          .height('32vp')
          .borderRadius(16)
      } else {
        Circle({ width: 32, height: 32 })
          .fill(item.isToday ? '#FF5722' : (item.isTomorrow ? '#2196F3' : '#9E9E9E'))
          .overlay(
            Text(this.getInitials(item.name))
              .fontSize(12)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
          )
      }

      // 信息
      Column({ space: 2 }) {
        Row() {
          Text(item.name || '')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .layoutWeight(1)

          Text(item.birthdayText || '')
            .fontSize(12)
            .fontColor(this.getBirthdayTextColor(item))
            .fontWeight(item.isToday ? FontWeight.Bold : FontWeight.Normal)
        }
        .width('100%')

        Row() {
          if (item.relation) {
            Text(item.relation)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .layoutWeight(1)
          } else {
            Spacer().layoutWeight(1)
          }

          Text(item.dateText || '')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
      }
      .layoutWeight(1)
      .margin({ left: 8 })
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .height('40vp')
    .alignItems(VerticalAlign.Center)
    .padding({ left: 4, right: 4 })
    .backgroundColor(item.isToday ? '#FFF3E0' : (item.isTomorrow ? '#E3F2FD' : Color.Transparent))
    .borderRadius(8)
    .onClick(() => {
      this.onBirthdayItemClick(item);
    })
  }

  /**
   * 构建空状态视图
   */
  @Builder
  buildEmptyView() {
    Column({ space: 12 }) {
      Image($r('app.media.ic_calendar_empty'))
        .width('48vp')
        .height('48vp')
        .fillColor($r('app.color.text_secondary'))

      Column({ space: 4 }) {
        Text(this.widgetData.emptyText || '本周无生日')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)

        Text(this.widgetData.emptySubText || '点击查看更多')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
      }
    }
    .width('100%')
    .layoutWeight(1)
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建底部
   */
  @Builder
  buildFooter() {
    Row() {
      // 统计信息
      if (this.widgetData.hasData) {
        Row({ space: 16 }) {
          if (this.widgetData.todayCount > 0) {
            this.buildStatItem('今天', this.widgetData.todayCount, '#FF5722')
          }
          
          if (this.widgetData.weekCount > 0) {
            this.buildStatItem('本周', this.widgetData.weekCount, '#2196F3')
          }
        }
        .layoutWeight(1)
      } else {
        Spacer().layoutWeight(1)
      }

      // 更新时间
      Text(this.formatUpdateTime())
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建统计项
   */
  @Builder
  buildStatItem(label: string, count: number, color: string) {
    Row({ space: 4 }) {
      Circle({ width: 8, height: 8 })
        .fill(color)

      Text(`${label} ${count}`)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 获取生日文本颜色
   */
  private getBirthdayTextColor(item: any): ResourceColor {
    if (item.isToday) {
      return '#FF5722';
    } else if (item.isTomorrow) {
      return '#2196F3';
    }
    return $r('app.color.text_secondary');
  }

  /**
   * 获取姓名首字母
   */
  private getInitials(name: string): string {
    if (!name || name.length === 0) return '';
    
    // 如果是中文名，取最后一个字
    if (/[\u4e00-\u9fa5]/.test(name)) {
      return name.charAt(name.length - 1);
    }
    
    // 如果是英文名，取首字母
    return name.charAt(0).toUpperCase();
  }

  /**
   * 格式化更新时间
   */
  private formatUpdateTime(): string {
    const updateTime = this.widgetData.updateTime || '';
    if (!updateTime) return '';
    
    const timeParts = updateTime.split(':');
    if (timeParts.length >= 2) {
      return `${timeParts[0]}:${timeParts[1]}`;
    }
    
    return updateTime;
  }

  /**
   * 整个组件点击事件
   */
  private onWidgetClick(): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'openApp'
      }
    });
  }

  /**
   * 生日项点击事件
   */
  private onBirthdayItemClick(item: any): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'viewContact',
        contactId: item.id
      }
    });
  }
}