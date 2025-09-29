/**
 * 4x4 大尺寸生日提醒卡片
 * 显示完整的生日信息和统计数据
 */

@Entry
@Component
struct WidgetCard4x4 {
  @LocalStorageLink('widgetData') widgetData: any = {};

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.widgetData.hasData) {
        Column({ space: 16 }) {
          // 今日生日特别显示
          if (this.widgetData.birthdayList.some((item: any) => item.isToday)) {
            this.buildTodayBirthdays()
          }
          
          // 即将到来的生日列表
          this.buildUpcomingBirthdays()
          
          // 统计信息
          this.buildStatistics()
          
          // 快捷操作
          this.buildQuickActions()
        }
        .width('100%')
        .layoutWeight(1)
      } else {
        this.buildEmptyView()
      }
      
      // 底部信息
      this.buildFooter()
    }
    .width('100%')
    .height('100%')
    .padding(20)
    .backgroundColor($r('app.color.widget_background'))
    .borderRadius(16)
    .justifyContent(FlexAlign.SpaceBetween)
  }

  /**
   * 构建头部
   */
  @Builder
  buildHeader() {
    Row() {
      Image($r('app.media.ic_birthday_cake'))
        .width('24vp')
        .height('24vp')
        .fillColor($r('app.color.primary'))

      Text('AI生日提醒')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .margin({ left: 12 })

      Text(this.getCurrentDate())
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建今日生日
   */
  @Builder
  buildTodayBirthdays() {
    const todayBirthdays = this.widgetData.birthdayList.filter((item: any) => item.isToday);
    
    if (todayBirthdays.length > 0) {
      Column({ space: 8 }) {
        Row() {
          Image($r('app.media.ic_cake'))
            .width('16vp')
            .height('16vp')
            .fillColor('#FF5722')

          Text('今日寿星')
            .fontSize(14)
            .fontColor('#FF5722')
            .fontWeight(FontWeight.Medium)
            .margin({ left: 6 })
        }

        ForEach(todayBirthdays, (item: any) => {
          this.buildTodayBirthdayItem(item)
        })
      }
      .width('100%')
      .padding(12)
      .backgroundColor('#FFF3E0')
      .borderRadius(12)
    }
  }

  /**
   * 构建今日生日项
   */
  @Builder
  buildTodayBirthdayItem(item: any) {
    Row() {
      // 头像
      if (item.avatar) {
        Image(item.avatar)
          .width('40vp')
          .height('40vp')
          .borderRadius(20)
      } else {
        Circle({ width: 40, height: 40 })
          .fill('#FF5722')
          .overlay(
            Text(this.getInitials(item.name))
              .fontSize(16)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
          )
      }

      Column({ space: 4 }) {
        Text(item.name || '')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Row({ space: 8 }) {
          if (item.age) {
            Text(`${item.age}岁生日`)
              .fontSize(12)
              .fontColor('#FF5722')
          }

          if (item.relation) {
            Text(item.relation)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      .margin({ left: 12 })

      // 祝福按钮
      Button('送祝福')
        .type(ButtonType.Normal)
        .backgroundColor('#FF5722')
        .fontColor(Color.White)
        .fontSize(12)
        .padding({ left: 12, right: 12, top: 6, bottom: 6 })
        .onClick(() => {
          this.onSendGreeting(item);
        })
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建即将到来的生日
   */
  @Builder
  buildUpcomingBirthdays() {
    const upcomingBirthdays = this.widgetData.birthdayList.filter((item: any) => !item.isToday);
    
    if (upcomingBirthdays.length > 0) {
      Column({ space: 8 }) {
        Text('即将到来')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Grid() {
          ForEach(upcomingBirthdays.slice(0, 4), (item: any) => {
            GridItem() {
              this.buildUpcomingBirthdayItem(item)
            }
          })
        }
        .columnsTemplate('1fr 1fr')
        .rowsGap(8)
        .columnsGap(8)
        .width('100%')
        .height('80vp')
      }
      .width('100%')
    }
  }

  /**
   * 构建即将到来的生日项
   */
  @Builder
  buildUpcomingBirthdayItem(item: any) {
    Row({ space: 8 }) {
      if (item.avatar) {
        Image(item.avatar)
          .width('28vp')
          .height('28vp')
          .borderRadius(14)
      } else {
        Circle({ width: 28, height: 28 })
          .fill(item.isTomorrow ? '#2196F3' : '#9E9E9E')
          .overlay(
            Text(this.getInitials(item.name))
              .fontSize(10)
              .fontColor(Color.White)
              .textAlign(TextAlign.Center)
          )
      }

      Column({ space: 2 }) {
        Text(item.name || '')
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Text(item.birthdayText || '')
          .fontSize(10)
          .fontColor(item.isTomorrow ? '#2196F3' : $r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(8)
    .backgroundColor(item.isTomorrow ? '#E3F2FD' : $r('app.color.surface'))
    .borderRadius(8)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      this.onContactClick(item);
    })
  }

  /**
   * 构建统计信息
   */
  @Builder
  buildStatistics() {
    Row({ space: 16 }) {
      this.buildStatCard('今天', this.widgetData.statistics?.todayCount || 0, '#FF5722', $r('app.media.ic_today'))
      this.buildStatCard('本周', this.widgetData.statistics?.weekCount || 0, '#2196F3', $r('app.media.ic_week'))
      this.buildStatCard('本月', this.widgetData.statistics?.monthCount || 0, '#4CAF50', $r('app.media.ic_month'))
      this.buildStatCard('总数', this.widgetData.statistics?.totalCount || 0, '#9C27B0', $r('app.media.ic_total'))
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
  }

  /**
   * 构建统计卡片
   */
  @Builder
  buildStatCard(label: string, count: number, color: string, icon: Resource) {
    Column({ space: 4 }) {
      Image(icon)
        .width('20vp')
        .height('20vp')
        .fillColor(color)

      Text(count.toString())
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('50vp')
    .alignItems(HorizontalAlign.Center)
    .padding(8)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
  }

  /**
   * 构建快捷操作
   */
  @Builder
  buildQuickActions() {
    Row({ space: 12 }) {
      ForEach(this.widgetData.quickActions || [], (action: any) => {
        Button() {
          Row({ space: 6 }) {
            Image(this.getActionIcon(action.icon))
              .width('16vp')
              .height('16vp')
              .fillColor(Color.White)

            Text(action.title)
              .fontSize(12)
              .fontColor(Color.White)
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .padding({ left: 12, right: 12, top: 8, bottom: 8 })
        .layoutWeight(1)
        .onClick(() => {
          this.onQuickAction(action.action);
        })
      })
    }
    .width('100%')
  }

  /**
   * 构建空状态视图
   */
  @Builder
  buildEmptyView() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_birthday_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))

      Column({ space: 8 }) {
        Text(this.widgetData.emptyText || '暂无即将到来的生日')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .textAlign(TextAlign.Center)

        Text(this.widgetData.emptySubText || '添加联系人生日信息')
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
      }

      Button('添加联系人')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.onAddContact();
        })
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
      if (this.widgetData.greeting) {
        Text(this.widgetData.greeting)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .fontStyle(FontStyle.Italic)
          .layoutWeight(1)
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      } else {
        Spacer().layoutWeight(1)
      }

      Text(`更新：${this.formatUpdateTime()}`)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .width('100%')
    .alignItems(VerticalAlign.Center)
  }

  // 辅助方法

  /**
   * 获取当前日期
   */
  private getCurrentDate(): string {
    const today = new Date();
    const month = today.getMonth() + 1;
    const date = today.getDate();
    return `${month}月${date}日`;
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
   * 获取操作图标
   */
  private getActionIcon(iconName: string): Resource {
    switch (iconName) {
      case 'ic_add_person': return $r('app.media.ic_add_person');
      case 'ic_calendar': return $r('app.media.ic_calendar');
      case 'ic_app': return $r('app.media.ic_app');
      default: return $r('app.media.ic_app');
    }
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

  // 事件处理方法

  /**
   * 发送祝福
   */
  private onSendGreeting(item: any): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'sendGreeting',
        contactId: item.id
      }
    });
  }

  /**
   * 联系人点击
   */
  private onContactClick(item: any): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'viewContact',
        contactId: item.id
      }
    });
  }

  /**
   * 快捷操作
   */
  private onQuickAction(action: string): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: action
      }
    });
  }

  /**
   * 添加联系人
   */
  private onAddContact(): void {
    postCardAction(this, {
      action: 'router',
      abilityName: 'EntryAbility',
      params: {
        action: 'addContact'
      }
    });
  }
}