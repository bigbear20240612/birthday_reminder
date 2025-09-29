/**
 * 2x2 小尺寸生日提醒卡片
 * 显示最近一个生日信息
 */

@Entry
@Component
struct WidgetCard2x2 {
  @LocalStorageLink('widgetData') widgetData: any = {};

  build() {
    Column() {
      if (this.widgetData.hasData) {
        this.buildContentView()
      } else {
        this.buildEmptyView()
      }
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(16)
    .justifyContent(FlexAlign.SpaceBetween)
    .onClick(() => {
      this.onWidgetClick();
    })
  }

  /**
   * 构建内容视图
   */
  @Builder
  buildContentView() {
    Column({ space: 8 }) {
      // 头部信息
      Row() {
        if (this.widgetData.contactAvatar) {
          Image(this.widgetData.contactAvatar)
            .width('24vp')
            .height('24vp')
            .borderRadius(12)
        } else {
          Circle({ width: 24, height: 24 })
            .fill(this.widgetData.themeColor || '#2196F3')
            .overlay(
              Text(this.getInitials())
                .fontSize(10)
                .fontColor(Color.White)
                .textAlign(TextAlign.Center)
            )
        }

        Text(this.widgetData.contactName || '')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .layoutWeight(1)
          .margin({ left: 6 })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      Spacer()

      // 生日信息
      Column({ space: 4 }) {
        Text(this.widgetData.birthdayText || '')
          .fontSize(this.widgetData.isToday ? 16 : 12)
          .fontColor(this.getTextColor())
          .fontWeight(this.widgetData.isToday ? FontWeight.Bold : FontWeight.Normal)
          .textAlign(TextAlign.Center)

        Text(this.widgetData.dateText || '')
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
      }
      .width('100%')
      .alignItems(HorizontalAlign.Center)

      Spacer()

      // 底部状态
      Row() {
        if (this.widgetData.isToday) {
          Image($r('app.media.ic_cake'))
            .width('14vp')
            .height('14vp')
            .fillColor('#FF5722')
        } else {
          Image($r('app.media.ic_calendar'))
            .width('12vp')
            .height('12vp')
            .fillColor($r('app.color.text_secondary'))
        }

        Spacer()

        Text(this.formatUpdateTime())
          .fontSize(8)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.SpaceBetween)
  }

  /**
   * 构建空状态视图
   */
  @Builder
  buildEmptyView() {
    Column({ space: 8 }) {
      Image($r('app.media.ic_birthday_empty'))
        .width('32vp')
        .height('32vp')
        .fillColor($r('app.color.text_secondary'))

      Text(this.widgetData.emptyText || '暂无生日')
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .textAlign(TextAlign.Center)
        .maxLines(1)

      Text(this.widgetData.emptySubText || '点击添加')
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
        .maxLines(1)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 获取背景颜色
   */
  private getBackgroundColor(): ResourceColor {
    if (this.widgetData.isToday) {
      return '#FFF3E0'; // 今天生日使用暖色背景
    } else if (this.widgetData.isTomorrow) {
      return '#E3F2FD'; // 明天生日使用蓝色背景
    }
    return $r('app.color.widget_background');
  }

  /**
   * 获取文本颜色
   */
  private getTextColor(): ResourceColor {
    if (this.widgetData.isToday) {
      return '#FF5722'; // 今天生日使用醒目颜色
    } else if (this.widgetData.isTomorrow) {
      return '#2196F3'; // 明天生日使用蓝色
    }
    return $r('app.color.text_primary');
  }

  /**
   * 获取姓名首字母
   */
  private getInitials(): string {
    const name = this.widgetData.contactName || '';
    if (name.length === 0) return '';
    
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
    
    // 只显示时分
    const timeParts = updateTime.split(':');
    if (timeParts.length >= 2) {
      return `${timeParts[0]}:${timeParts[1]}`;
    }
    
    return updateTime;
  }

  /**
   * 点击事件处理
   */
  private onWidgetClick(): void {
    if (this.widgetData.hasData && this.widgetData.contactId) {
      // 打开联系人详情
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: {
          action: 'viewContact',
          contactId: this.widgetData.contactId
        }
      });
    } else {
      // 打开主应用
      postCardAction(this, {
        action: 'router',
        abilityName: 'EntryAbility',
        params: {
          action: 'openApp'
        }
      });
    }
  }
}