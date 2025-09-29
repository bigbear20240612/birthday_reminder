/**
 * 数据统计分析页面
 * 展示用户使用数据和生日统计信息
 */

import { AnalyticsService, StatisticsData, OverviewStats, BirthdayStats, GreetingStats, UsageStats } from '../../services/analytics/AnalyticsService';
import { UIConstants } from '../../common/constants/AppConstants';
import { Contact } from '../../common/types/ContactTypes';

@Entry
@Component
struct AnalyticsPage {
  @State statisticsData: StatisticsData | null = null;
  @State isLoading: boolean = true;
  @State selectedTab: number = 0;
  @State showExportDialog: boolean = false;
  
  private analyticsService = AnalyticsService.getInstance();

  aboutToAppear() {
    this.loadStatisticsData();
  }

  /**
   * 加载统计数据
   */
  async loadStatisticsData() {
    try {
      this.isLoading = true;
      this.statisticsData = await this.analyticsService.getStatisticsData();
    } catch (error) {
      console.error('Failed to load statistics data:', error);
    } finally {
      this.isLoading = false;
    }
  }

  /**
   * 刷新数据
   */
  onRefresh() {
    this.loadStatisticsData();
  }

  /**
   * 导出统计数据
   */
  async onExport(format: 'json' | 'csv') {
    try {
      const data = await this.analyticsService.exportStatistics(format);
      // TODO: 保存到文件或分享
      console.log('Exported data:', data);
      this.showExportDialog = false;
    } catch (error) {
      console.error('Failed to export data:', error);
    }
  }

  build() {
    Column() {
      // 导航栏
      Row() {
        Text('数据统计')
          .fontSize(UIConstants.FONT_SIZE_TITLE)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        
        Spacer()
        
        Row() {
          Button() {
            Image($r('app.media.ic_refresh'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.primary'))
          }
          .type(ButtonType.Circle)
          .backgroundColor(Color.Transparent)
          .width('40vp')
          .height('40vp')
          .onClick(() => this.onRefresh())
          
          Button() {
            Image($r('app.media.ic_export'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.primary'))
          }
          .type(ButtonType.Circle)
          .backgroundColor(Color.Transparent)
          .width('40vp')
          .height('40vp')
          .margin({ left: UIConstants.SMALL_PADDING })
          .onClick(() => this.showExportDialog = true)
        }
      }
      .width('100%')
      .height('56vp')
      .padding({
        left: UIConstants.DEFAULT_PADDING,
        right: UIConstants.DEFAULT_PADDING
      })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)

      if (this.isLoading) {
        // 加载状态
        Column() {
          LoadingProgress()
            .width('50vp')
            .height('50vp')
            .color($r('app.color.primary'))
          
          Text('加载统计数据中...')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: UIConstants.DEFAULT_PADDING })
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else if (this.statisticsData) {
        // 内容区域
        Column() {
          // Tab导航
          Tabs({ index: this.selectedTab }) {
            TabContent() {
              this.buildOverviewTab(this.statisticsData.overview)
            }
            .tabBar('总览')
            
            TabContent() {
              this.buildBirthdayTab(this.statisticsData.birthday)
            }
            .tabBar('生日分析')
            
            TabContent() {
              this.buildGreetingTab(this.statisticsData.greeting)
            }
            .tabBar('祝福语')
            
            TabContent() {
              this.buildUsageTab(this.statisticsData.usage)
            }
            .tabBar('使用情况')
          }
          .width('100%')
          .height('100%')
          .barMode(BarMode.Fixed)
          .onChange((index: number) => {
            this.selectedTab = index;
          })
        }
        .width('100%')
        .height('100%')
      } else {
        // 错误状态
        Column() {
          Image($r('app.media.ic_error'))
            .width('60vp')
            .height('60vp')
            .fillColor($r('app.color.text_secondary'))
          
          Text('加载失败')
            .fontSize(UIConstants.FONT_SIZE_HEADING)
            .fontColor($r('app.color.text_primary'))
            .margin({ top: UIConstants.DEFAULT_PADDING })
          
          Text('请检查网络连接后重试')
            .fontSize(UIConstants.FONT_SIZE_BODY)
            .fontColor($r('app.color.text_secondary'))
            .margin({ top: UIConstants.SMALL_PADDING })
          
          Button('重新加载')
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .margin({ top: UIConstants.LARGE_PADDING })
            .onClick(() => this.loadStatisticsData())
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background'))
    // 导出对话框
    .bindSheet($$this.showExportDialog, this.buildExportDialog(), {
      height: 200,
      dragBar: true
    })
  }

  /**
   * 构建总览标签页
   */
  @Builder
  buildOverviewTab(overview: OverviewStats) {
    Scroll() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        // 核心指标卡片
        this.buildStatsCard('核心数据', [
          { label: '总联系人', value: overview.totalContacts.toString(), icon: $r('app.media.ic_contacts') },
          { label: '总祝福语', value: overview.totalGreetings.toString(), icon: $r('app.media.ic_greeting') },
          { label: '平均年龄', value: `${overview.averageAge}岁`, icon: $r('app.media.ic_age') },
        ])

        // 生日提醒卡片
        this.buildStatsCard('AI生日提醒', [
          { label: '今天生日', value: overview.todayBirthdays.toString(), icon: $r('app.media.ic_today'), highlight: overview.todayBirthdays > 0 },
          { label: '本周生日', value: overview.thisWeekBirthdays.toString(), icon: $r('app.media.ic_week') },
          { label: '本月生日', value: overview.thisMonthBirthdays.toString(), icon: $r('app.media.ic_month') },
          { label: '即将到来', value: overview.upcomingBirthdays.toString(), icon: $r('app.media.ic_upcoming') }
        ])

        // 年龄统计卡片
        if (overview.oldestPerson || overview.youngestPerson) {
          Card() {
            Column({ space: UIConstants.SMALL_PADDING }) {
              Row() {
                Text('年龄统计')
                  .fontSize(UIConstants.FONT_SIZE_HEADING)
                  .fontWeight(FontWeight.Medium)
                  .fontColor($r('app.color.text_primary'))
              }
              .width('100%')
              .justifyContent(FlexAlign.Start)

              if (overview.oldestPerson) {
                Row() {
                  Image($r('app.media.ic_crown'))
                    .width('20vp')
                    .height('20vp')
                    .fillColor($r('app.color.accent'))
                  
                  Text('最年长：' + overview.oldestPerson)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ left: UIConstants.SMALL_PADDING })
                }
                .width('100%')
              }

              if (overview.youngestPerson) {
                Row() {
                  Image($r('app.media.ic_star'))
                    .width('20vp')
                    .height('20vp')
                    .fillColor($r('app.color.primary'))
                  
                  Text('最年轻：' + overview.youngestPerson)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                    .margin({ left: UIConstants.SMALL_PADDING })
                }
                .width('100%')
              }
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建生日分析标签页
   */
  @Builder
  buildBirthdayTab(birthday: BirthdayStats) {
    Scroll() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        // 月份分布图
        Card() {
          Column({ space: UIConstants.DEFAULT_PADDING }) {
            Text('月份分布')
              .fontSize(UIConstants.FONT_SIZE_HEADING)
              .fontWeight(FontWeight.Medium)
              .fontColor($r('app.color.text_primary'))

            // 简化的月份分布展示
            Grid() {
              ForEach(birthday.monthlyDistribution, (item, index) => {
                GridItem() {
                  Column({ space: 4 }) {
                    Text(item.count.toString())
                      .fontSize(UIConstants.FONT_SIZE_SUBHEADING)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.primary'))
                    
                    Text(`${item.month}月`)
                      .fontSize(UIConstants.FONT_SIZE_CAPTION)
                      .fontColor($r('app.color.text_secondary'))
                    
                    Progress({
                      value: item.percentage,
                      total: 100,
                      type: ProgressType.Linear
                    })
                    .width('100%')
                    .height('4vp')
                    .color($r('app.color.primary'))
                    .backgroundColor($r('app.color.divider'))
                  }
                  .width('100%')
                  .alignItems(HorizontalAlign.Center)
                }
              })
            }
            .columnsTemplate('1fr 1fr 1fr')
            .rowsTemplate('1fr 1fr 1fr 1fr')
            .columnsGap(UIConstants.SMALL_PADDING)
            .rowsGap(UIConstants.SMALL_PADDING)
            .width('100%')
            .height('200vp')
          }
          .width('100%')
          .padding(UIConstants.DEFAULT_PADDING)
        }

        // 年龄分布
        if (birthday.ageDistribution.length > 0) {
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('年龄分布')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              ForEach(birthday.ageDistribution, (item) => {
                Row() {
                  Text(item.ageGroup)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_primary'))
                    .width('60vp')
                  
                  Progress({
                    value: item.percentage,
                    total: 100,
                    type: ProgressType.Linear
                  })
                  .width('100%')
                  .height('8vp')
                  .color($r('app.color.accent'))
                  .backgroundColor($r('app.color.divider'))
                  .layoutWeight(1)
                  
                  Text(`${item.count}人`)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                    .width('50vp')
                    .textAlign(TextAlign.End)
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
              })
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }

        // 即将到来的生日
        if (birthday.upcomingList.length > 0) {
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('即将到来的生日')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              ForEach(birthday.upcomingList.slice(0, 5), (item) => {
                Row() {
                  Column() {
                    Text(item.contact.name)
                      .fontSize(UIConstants.FONT_SIZE_BODY)
                      .fontColor($r('app.color.text_primary'))
                      .maxLines(1)
                      .textOverflow({ overflow: TextOverflow.Ellipsis })
                    
                    if (item.contact.relation) {
                      Text(item.contact.relation)
                        .fontSize(UIConstants.FONT_SIZE_CAPTION)
                        .fontColor($r('app.color.text_secondary'))
                    }
                  }
                  .alignItems(HorizontalAlign.Start)
                  .layoutWeight(1)

                  Text(item.daysUntil === 0 ? '今天' : `${item.daysUntil}天后`)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor(item.daysUntil === 0 ? $r('app.color.error') : $r('app.color.primary'))
                    .fontWeight(item.daysUntil === 0 ? FontWeight.Medium : FontWeight.Normal)
                }
                .width('100%')
                .padding(UIConstants.SMALL_PADDING)
                .backgroundColor(item.daysUntil === 0 ? $r('app.color.error_background') : Color.Transparent)
                .borderRadius(UIConstants.BORDER_RADIUS)
              })
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建祝福语标签页
   */
  @Builder
  buildGreetingTab(greeting: GreetingStats) {
    Scroll() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        // 祝福语统计
        this.buildStatsCard('祝福语统计', [
          { label: '已生成', value: greeting.totalGenerated.toString(), icon: $r('app.media.ic_generated') },
          { label: '已使用', value: greeting.totalUsed.toString(), icon: $r('app.media.ic_used') },
          { label: '平均评分', value: greeting.averageRating.toFixed(1), icon: $r('app.media.ic_rating') }
        ])

        // 热门样式
        if (greeting.popularStyles.length > 0) {
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('热门样式')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              ForEach(greeting.popularStyles, (item) => {
                Row() {
                  Text(item.style)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                  
                  Text(`${item.count}次 (${item.percentage}%)`)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                }
                .width('100%')
                .padding(UIConstants.SMALL_PADDING)
              })
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }

        // 最近活动
        if (greeting.recentActivity.length > 0) {
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('最近7天活动')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              Row() {
                ForEach(greeting.recentActivity, (item) => {
                  Column() {
                    Text(item.count.toString())
                      .fontSize(UIConstants.FONT_SIZE_BODY)
                      .fontWeight(FontWeight.Medium)
                      .fontColor($r('app.color.primary'))
                    
                    Text(new Date(item.date).toLocaleDateString('zh-CN', { month: 'numeric', day: 'numeric' }))
                      .fontSize(UIConstants.FONT_SIZE_CAPTION)
                      .fontColor($r('app.color.text_secondary'))
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Center)
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceEvenly)
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建使用情况标签页
   */
  @Builder
  buildUsageTab(usage: UsageStats) {
    Scroll() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        // 使用时长统计
        this.buildStatsCard('使用时长', [
          { label: '今日使用', value: this.formatDuration(usage.dailyActiveTime), icon: $r('app.media.ic_today') },
          { label: '本周使用', value: this.formatDuration(usage.weeklyActiveTime), icon: $r('app.media.ic_week') },
          { label: '本月使用', value: this.formatDuration(usage.monthlyActiveTime), icon: $r('app.media.ic_month') }
        ])

        // 使用次数统计
        this.buildStatsCard('使用次数', [
          { label: '总启动次数', value: usage.totalLaunches.toString(), icon: $r('app.media.ic_launch') },
          { label: '连续使用', value: `${usage.streakDays}天`, icon: $r('app.media.ic_streak') },
          { label: '平均会话', value: this.formatDuration(usage.averageSessionDuration), icon: $r('app.media.ic_session') }
        ])

        // 功能使用分布
        if (usage.featureUsage.length > 0) {
          Card() {
            Column({ space: UIConstants.DEFAULT_PADDING }) {
              Text('功能使用分布')
                .fontSize(UIConstants.FONT_SIZE_HEADING)
                .fontWeight(FontWeight.Medium)
                .fontColor($r('app.color.text_primary'))

              ForEach(usage.featureUsage, (item) => {
                Row() {
                  Text(item.feature)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_primary'))
                    .layoutWeight(1)
                  
                  Progress({
                    value: item.percentage,
                    total: 100,
                    type: ProgressType.Linear
                  })
                  .width('100vp')
                  .height('6vp')
                  .color($r('app.color.secondary'))
                  .backgroundColor($r('app.color.divider'))
                  
                  Text(`${item.percentage}%`)
                    .fontSize(UIConstants.FONT_SIZE_BODY)
                    .fontColor($r('app.color.text_secondary'))
                    .width('40vp')
                    .textAlign(TextAlign.End)
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)
                .padding(UIConstants.SMALL_PADDING)
              })
            }
            .width('100%')
            .padding(UIConstants.DEFAULT_PADDING)
          }
        }
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建统计卡片
   */
  @Builder
  buildStatsCard(title: string, items: Array<{label: string, value: string, icon: Resource, highlight?: boolean}>) {
    Card() {
      Column({ space: UIConstants.DEFAULT_PADDING }) {
        Text(title)
          .fontSize(UIConstants.FONT_SIZE_HEADING)
          .fontWeight(FontWeight.Medium)
          .fontColor($r('app.color.text_primary'))
        
        Grid() {
          ForEach(items, (item) => {
            GridItem() {
              Column({ space: UIConstants.SMALL_PADDING }) {
                Image(item.icon)
                  .width('24vp')
                  .height('24vp')
                  .fillColor(item.highlight ? $r('app.color.error') : $r('app.color.primary'))
                
                Text(item.value)
                  .fontSize(UIConstants.FONT_SIZE_SUBHEADING)
                  .fontWeight(FontWeight.Medium)
                  .fontColor(item.highlight ? $r('app.color.error') : $r('app.color.text_primary'))
                
                Text(item.label)
                  .fontSize(UIConstants.FONT_SIZE_CAPTION)
                  .fontColor($r('app.color.text_secondary'))
              }
              .width('100%')
              .padding(UIConstants.SMALL_PADDING)
              .backgroundColor(item.highlight ? $r('app.color.error_background') : Color.Transparent)
              .borderRadius(UIConstants.BORDER_RADIUS)
              .alignItems(HorizontalAlign.Center)
            }
          })
        }
        .columnsTemplate(items.length <= 2 ? '1fr 1fr' : '1fr 1fr 1fr')
        .rowsGap(UIConstants.SMALL_PADDING)
        .columnsGap(UIConstants.SMALL_PADDING)
        .width('100%')
      }
      .width('100%')
      .padding(UIConstants.DEFAULT_PADDING)
    }
  }

  /**
   * 构建导出对话框
   */
  @Builder
  buildExportDialog() {
    Column({ space: UIConstants.LARGE_PADDING }) {
      Text('导出统计数据')
        .fontSize(UIConstants.FONT_SIZE_HEADING)
        .fontWeight(FontWeight.Medium)
        .fontColor($r('app.color.text_primary'))

      Row({ space: UIConstants.DEFAULT_PADDING }) {
        Button('JSON格式')
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.onExport('json'))
        
        Button('CSV格式')
          .backgroundColor($r('app.color.secondary'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .onClick(() => this.onExport('csv'))
      }
      .width('100%')
    }
    .width('100%')
    .padding(UIConstants.LARGE_PADDING)
  }

  /**
   * 格式化持续时间
   */
  private formatDuration(milliseconds: number): string {
    const seconds = Math.floor(milliseconds / 1000);
    const minutes = Math.floor(seconds / 60);
    const hours = Math.floor(minutes / 60);

    if (hours > 0) {
      return `${hours}小时${minutes % 60}分钟`;
    } else if (minutes > 0) {
      return `${minutes}分钟`;
    } else {
      return `${seconds}秒`;
    }
  }
}