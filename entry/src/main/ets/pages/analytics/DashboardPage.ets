/**
 * 数据分析仪表盘页面
 * 展示用户行为分析、实时指标、趋势预测等数据可视化图表
 */

import { router, Curves } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  AdvancedAnalyticsService,
  AnalyticsReport,
  MetricType,
  TimeRange,
  DataPoint,
  UserSegment,
  PredictionResult,
  FunnelAnalysis
} from '../../services/analytics/AdvancedAnalyticsService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct DashboardPage {
  @State private selectedTimeRange: TimeRange = TimeRange.LAST_7_DAYS;
  @State private selectedMetric: MetricType = MetricType.USER_ENGAGEMENT;
  @State private isLoading: boolean = true;
  @State private refreshing: boolean = false;
  @State private selectedTab: number = 0;
  @State private showFilters: boolean = false;
  @State private showExportDialog: boolean = false;
  
  // 数据状态
  @State private realTimeMetrics: Map<string, string | number | boolean> = new Map();
  @State private currentReport: AnalyticsReport | null = null;
  @State private userSegments: UserSegment[] = [];
  @State private predictions: PredictionResult[] = [];
  @State private funnelAnalysis: FunnelAnalysis | null = null;

  private analyticsService = AdvancedAnalyticsService.getInstance();
  private refreshTimer: number = -1;

  // 标签页配置
  private tabs = [
    { id: 'overview', name: '概览', icon: 'dashboard' },
    { id: 'reports', name: '报告', icon: 'report' },
    { id: 'segments', name: '用户群', icon: 'group' },
    { id: 'predictions', name: '预测', icon: 'trend' },
    { id: 'funnel', name: '漏斗', icon: 'funnel' }
  ];

  // 时间范围选项
  private timeRangeOptions = [
    { value: TimeRange.LAST_7_DAYS, label: '过去7天' },
    { value: TimeRange.LAST_30_DAYS, label: '过去30天' },
    { value: TimeRange.LAST_90_DAYS, label: '过去90天' },
    { value: TimeRange.LAST_YEAR, label: '过去一年' }
  ];

  // 指标类型选项
  private metricOptions = [
    { value: MetricType.USER_ENGAGEMENT, label: '用户参与度' },
    { value: MetricType.FEATURE_USAGE, label: '功能使用率' },
    { value: MetricType.RETENTION, label: '用户留存率' },
    { value: MetricType.CONVERSION, label: '转化率' },
    { value: MetricType.PERFORMANCE, label: '应用性能' },
    { value: MetricType.SOCIAL_INTERACTION, label: '社交互动' }
  ];

  aboutToAppear() {
    this.loadDashboardData();
    this.startRealTimeUpdates();
  }

  aboutToDisappear() {
    this.stopRealTimeUpdates();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.isLoading) {
        this.buildLoadingView()
      } else {
        Column() {
          // 筛选器
          if (this.showFilters) {
            this.buildFilters()
          }
          
          // 标签栏
          this.buildTabBar()
          
          // 内容区域
          this.buildTabContent()
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showExportDialog ? this.buildExportDialog() : null, { align: Alignment.Center })
  }

  /**
   * 构建标题栏
   */
  @Builder
  buildHeader() {
    Row() {
      Button() {
        Image($r('app.media.ic_back'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        router.back();
      })

      Text('数据分析仪表盘')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Row({ space: 8 }) {
        // 筛选按钮
        Button() {
          Image($r('app.media.ic_filter'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(this.showFilters ? $r('app.color.primary_background') : Color.Transparent)
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.showFilters = !this.showFilters;
        })

        // 刷新按钮
        Button() {
          Image($r('app.media.ic_refresh'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
            .rotate({ angle: this.refreshing ? 360 : 0 })
            .animation({
              duration: 1000,
              curve: Curves.linear,
              iterations: this.refreshing ? -1 : 1
            })
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.refreshDashboard();
        })

        // 导出按钮
        Button() {
          Image($r('app.media.ic_export'))
            .width('20vp')
            .height('20vp')
            .fillColor($r('app.color.text_primary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .width('40vp')
        .height('40vp')
        .onClick(() => {
          this.showExportDialog = true;
        })
      }
    }
    .width('100%')
    .height('56vp')
    .padding({ left: 16, right: 16 })
    .alignItems(VerticalAlign.Center)
    .backgroundColor(Color.White)
    .shadow({
      radius: 2,
      color: Color.Black,
      offsetX: 0,
      offsetY: 1
    })
  }

  /**
   * 构建筛选器
   */
  @Builder
  buildFilters() {
    Column({ space: 12 }) {
      // 时间范围选择
      Column({ space: 8 }) {
        Text('时间范围')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')

        Scroll() {
          Row({ space: 8 }) {
            ForEach(this.timeRangeOptions, (option) => {
              Button(option.label)
                .type(ButtonType.Normal)
                .backgroundColor(this.selectedTimeRange === option.value ? 
                  $r('app.color.primary') : $r('app.color.surface'))
                .fontColor(this.selectedTimeRange === option.value ? 
                  Color.White : $r('app.color.text_primary'))
                .fontSize(12)
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .onClick(() => {
                  this.selectedTimeRange = option.value;
                  this.loadDashboardData();
                })
            })
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 指标类型选择
      if (this.selectedTab === 1) { // 报告标签页
        Column({ space: 8 }) {
          Text('指标类型')
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')

          Scroll() {
            Row({ space: 8 }) {
              ForEach(this.metricOptions, (option) => {
                Button(option.label)
                  .type(ButtonType.Normal)
                  .backgroundColor(this.selectedMetric === option.value ? 
                    $r('app.color.primary') : $r('app.color.surface'))
                  .fontColor(this.selectedMetric === option.value ? 
                    Color.White : $r('app.color.text_primary'))
                  .fontSize(12)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                  .onClick(() => {
                    this.selectedMetric = option.value;
                    this.loadReportData();
                  })
              })
            }
            .padding({ right: 16 })
          }
          .scrollable(ScrollDirection.Horizontal)
          .scrollBar(BarState.Off)
          .width('100%')
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Scroll() {
      Row({ space: 0 }) {
        ForEach(this.tabs, (tab, index: number) => {
          Column({ space: 6 }) {
            Image($r(`app.media.ic_${tab.icon}`))
              .width('20vp')
              .height('20vp')
              .fillColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))

            Text(tab.name)
              .fontSize(12)
              .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
              .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

            if (this.selectedTab === index) {
              Divider()
                .width('20vp')
                .height('2vp')
                .color($r('app.color.primary'))
            }
          }
          .width('80vp')
          .height('56vp')
          .justifyContent(FlexAlign.Center)
          .onClick(() => {
            this.selectedTab = index;
            this.loadTabData(index);
          })
        })
      }
      .padding({ left: 8, right: 8 })
    }
    .scrollable(ScrollDirection.Horizontal)
    .scrollBar(BarState.Off)
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ top: 1 })
  }

  /**
   * 构建标签内容
   */
  @Builder
  buildTabContent() {
    switch (this.selectedTab) {
      case 0:
        this.buildOverviewTab();
        break;
      case 1:
        this.buildReportsTab();
        break;
      case 2:
        this.buildSegmentsTab();
        break;
      case 3:
        this.buildPredictionsTab();
        break;
      case 4:
        this.buildFunnelTab();
        break;
    }
  }

  /**
   * 构建概览标签页
   */
  @Builder
  buildOverviewTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 实时指标卡片
        this.buildRealTimeMetrics()
        
        // 关键趋势图表
        this.buildTrendChart()
        
        // 用户活跃度分布
        this.buildUserActivityDistribution()
        
        // 功能使用排行
        this.buildFeatureUsageRanking()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建实时指标
   */
  @Builder
  buildRealTimeMetrics() {
    Column({ space: 12 }) {
      Row() {
        Text('实时指标')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Blank()

        Text(`更新时间: ${this.formatTime(this.realTimeMetrics.lastUpdated || '')}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      Grid() {
        this.buildMetricCard('活跃用户', this.realTimeMetrics.activeUsers || 0, 'users', '#4CAF50', '+12%')
        this.buildMetricCard('总事件', this.realTimeMetrics.totalEvents || 0, 'events', '#2196F3', '+8%')
        this.buildMetricCard('平均会话', `${Math.round(this.realTimeMetrics.averageSessionDuration || 0)}s`, 'time', '#FF9800', '+5%')
        this.buildMetricCard('转化率', `${(this.realTimeMetrics.conversionRate * 100 || 0).toFixed(1)}%`, 'percentage', '#9C27B0', '-2%')
        this.buildMetricCard('参与度', this.realTimeMetrics.engagementScore || 0, 'score', '#607D8B', '+15%')
        this.buildMetricCard('流失风险', `${(this.realTimeMetrics.churnRisk * 100 || 0).toFixed(1)}%`, 'warning', '#F44336', '-3%')
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建指标卡片
   */
  @Builder
  buildMetricCard(title: string, value: number | string, type: string, color: string, change: string) {
    GridItem() {
      Column({ space: 8 }) {
        Row() {
          Image($r(`app.media.ic_${type}`))
            .width('20vp')
            .height('20vp')
            .fillColor(color)

          Blank()

          Text(change)
            .fontSize(10)
            .fontColor(change.startsWith('+') ? '#4CAF50' : '#F44336')
            .backgroundColor(change.startsWith('+') ? '#E8F5E8' : '#FFEBEE')
            .padding({ left: 4, right: 4, top: 2, bottom: 2 })
            .borderRadius(4)
        }
        .width('100%')

        Text(value.toString())
          .fontSize(20)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .width('100%')

        Text(title)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
      .alignItems(HorizontalAlign.Start)
    }
  }

  /**
   * 构建趋势图表
   */
  @Builder
  buildTrendChart() {
    Column({ space: 12 }) {
      Text('趋势分析')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      // 模拟图表区域
      Column() {
        Row() {
          Text('用户参与度趋势')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .layoutWeight(1)

          Text('过去7天')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
        .width('100%')
        .margin({ bottom: 16 })

        // 简化的折线图模拟
        this.buildSimpleChart()
      }
      .width('100%')
      .height('160vp')
      .padding(16)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建简化图表
   */
  @Builder
  buildSimpleChart() {
    Column() {
      // Y轴标签
      Row() {
        Column({ space: 8 }) {
          Text('100').fontSize(8).fontColor($r('app.color.text_secondary'))
          Text('75').fontSize(8).fontColor($r('app.color.text_secondary'))
          Text('50').fontSize(8).fontColor($r('app.color.text_secondary'))
          Text('25').fontSize(8).fontColor($r('app.color.text_secondary'))
          Text('0').fontSize(8).fontColor($r('app.color.text_secondary'))
        }
        .width('24vp')
        .height('80vp')
        .justifyContent(FlexAlign.SpaceBetween)

        // 图表区域
        Column() {
          // 模拟数据点
          Row() {
            ForEach([65, 70, 68, 75, 80, 77, 82], (value: number, index: number) => {
              Column() {
                Circle({ width: 4, height: 4 })
                  .fill($r('app.color.primary'))
                  .position({ y: 80 - (value * 0.8) })
              }
              .layoutWeight(1)
              .height('80vp')
            })
          }
          .width('100%')
          .height('80vp')

          // X轴标签
          Row() {
            ForEach(['周一', '周二', '周三', '周四', '周五', '周六', '周日'], (day: string) => {
              Text(day)
                .fontSize(8)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
                .textAlign(TextAlign.Center)
            })
          }
          .width('100%')
          .margin({ top: 8 })
        }
        .layoutWeight(1)
      }
      .width('100%')
    }
  }

  /**
   * 构建用户活跃度分布
   */
  @Builder
  buildUserActivityDistribution() {
    Column({ space: 12 }) {
      Text('用户活跃度分布')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        this.buildActivityBar('高活跃', 1250, 0.4, '#4CAF50')
        this.buildActivityBar('中活跃', 2100, 0.6, '#FF9800')
        this.buildActivityBar('低活跃', 890, 0.3, '#F44336')
        this.buildActivityBar('新用户', 567, 0.2, '#2196F3')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建活跃度条形图
   */
  @Builder
  buildActivityBar(label: string, count: number, percentage: number, color: string) {
    Column({ space: 4 }) {
      Row() {
        Text(label)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))

        Blank()

        Text(`${count} 用户`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      Row() {
        Progress({ value: percentage * 100, total: 100, type: ProgressType.Linear })
          .width('100%')
          .height('6vp')
          .color(color)
          .backgroundColor($r('app.color.surface'))
      }
      .width('100%')
    }
    .width('100%')
  }

  /**
   * 构建功能使用排行
   */
  @Builder
  buildFeatureUsageRanking() {
    Column({ space: 12 }) {
      Text('热门功能排行')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        this.buildFeatureRankItem(1, 'AI生日提醒', 3240, '+15%')
        this.buildFeatureRankItem(2, 'AI祝福语', 2890, '+22%')
        this.buildFeatureRankItem(3, '联系人管理', 2156, '+8%')
        this.buildFeatureRankItem(4, '农历转换', 1876, '+12%')
        this.buildFeatureRankItem(5, '社区互动', 1234, '+35%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建功能排行项
   */
  @Builder
  buildFeatureRankItem(rank: number, name: string, usage: number, change: string) {
    Row({ space: 12 }) {
      Text(rank.toString())
        .fontSize(14)
        .fontColor(Color.White)
        .fontWeight(FontWeight.Bold)
        .width('24vp')
        .height('24vp')
        .textAlign(TextAlign.Center)
        .backgroundColor(rank <= 3 ? '#FFD700' : $r('app.color.text_secondary'))
        .borderRadius(12)

      Column({ space: 2 }) {
        Text(name)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Text(`${usage} 次使用`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text(change)
        .fontSize(10)
        .fontColor(change.startsWith('+') ? '#4CAF50' : '#F44336')
        .backgroundColor(change.startsWith('+') ? '#E8F5E8' : '#FFEBEE')
        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
        .borderRadius(4)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .alignItems(VerticalAlign.Center)
  }

  /**
   * 构建报告标签页
   */
  @Builder
  buildReportsTab() {
    if (!this.currentReport) {
      this.buildEmptyReport();
      return;
    }

    Scroll() {
      Column({ space: 16 }) {
        // 报告信息
        this.buildReportInfo(this.currentReport)
        
        // 数据摘要
        this.buildReportSummary(this.currentReport)
        
        // 洞察
        this.buildReportInsights(this.currentReport)
        
        // 建议
        this.buildReportRecommendations(this.currentReport)
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建报告信息
   */
  @Builder
  buildReportInfo(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Text(report.title)
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)
        .width('100%')

      Text(report.description)
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(20)

      Row({ space: 16 }) {
        Text(`时间范围: ${this.getTimeRangeLabel(report.timeRange)}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Text(`生成时间: ${this.formatDate(report.createdAt)}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建报告摘要
   */
  @Builder
  buildReportSummary(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Text('数据摘要')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Grid() {
        this.buildSummaryCard('总值', report.summary.totalValue.toString(), '')
        this.buildSummaryCard('平均值', report.summary.averageValue.toFixed(2), '')
        this.buildSummaryCard('变化幅度', `${report.summary.changePercent.toFixed(1)}%`, report.summary.trend)
        this.buildSummaryCard('趋势', this.getTrendLabel(report.summary.trend), report.summary.trend)
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建摘要卡片
   */
  @Builder
  buildSummaryCard(title: string, value: string, trend: string) {
    GridItem() {
      Column({ space: 8 }) {
        Text(title)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        Text(value)
          .fontSize(18)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .width('100%')

        if (trend) {
          Image($r(`app.media.ic_trend_${trend}`))
            .width('16vp')
            .height('16vp')
            .fillColor(this.getTrendColor(trend))
        }
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
      .alignItems(HorizontalAlign.Start)
    }
  }

  /**
   * 构建报告洞察
   */
  @Builder
  buildReportInsights(report: AnalyticsReport) {
    if (report.insights.length === 0) return;

    Column({ space: 12 }) {
      Text('关键洞察')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(report.insights, (insight) => {
          this.buildInsightItem(insight)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建洞察项
   */
  @Builder
  buildInsightItem(insight: any) {
    Row({ space: 12 }) {
      Circle({ width: 8, height: 8 })
        .fill(this.getInsightColor(insight.type))

      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(insight.title)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          Text(`${Math.round(insight.confidence * 100)}%`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .backgroundColor($r('app.color.surface'))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(8)
        }
        .width('100%')

        Text(insight.description)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .lineHeight(16)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建报告建议
   */
  @Builder
  buildReportRecommendations(report: AnalyticsReport) {
    if (report.recommendations.length === 0) return;

    Column({ space: 12 }) {
      Text('改进建议')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(report.recommendations, (recommendation) => {
          this.buildRecommendationItem(recommendation)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建建议项
   */
  @Builder
  buildRecommendationItem(recommendation: any) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(recommendation.title)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(recommendation.priority)
          .fontSize(10)
          .fontColor(Color.White)
          .backgroundColor(this.getPriorityColor(recommendation.priority))
          .padding({ left: 6, right: 6, top: 2, bottom: 2 })
          .borderRadius(8)
      }
      .width('100%')

      Text(recommendation.description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(16)

      if (recommendation.actionItems && recommendation.actionItems.length > 0) {
        Column({ space: 4 }) {
          ForEach(recommendation.actionItems, (item: string) => {
            Row({ space: 6 }) {
              Circle({ width: 4, height: 4 })
                .fill($r('app.color.primary'))

              Text(item)
                .fontSize(11)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
            }
            .width('100%')
            .alignItems(VerticalAlign.Top)
          })
        }
        .width('100%')
        .alignItems(HorizontalAlign.Start)
      }

      Row({ space: 16 }) {
        Text(`预期影响: ${recommendation.expectedImpact}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`工作量: ${recommendation.effort}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`时间线: ${recommendation.timeline}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建用户群标签页
   */
  @Builder
  buildSegmentsTab() {
    if (this.userSegments.length === 0) {
      this.buildEmptySegments();
      return;
    }

    Scroll() {
      Column({ space: 16 }) {
        ForEach(this.userSegments, (segment: UserSegment) => {
          this.buildSegmentCard(segment)
        })
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建用户群卡片
   */
  @Builder
  buildSegmentCard(segment: UserSegment) {
    Column({ space: 12 }) {
      Row({ space: 8 }) {
        Text(segment.name)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(`${segment.userCount} 用户`)
          .fontSize(12)
          .fontColor($r('app.color.primary'))
          .backgroundColor($r('app.color.primary_background'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(12)
      }
      .width('100%')

      Text(segment.description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(16)

      // 用户特征
      Grid() {
        this.buildCharacteristicItem('平均年龄', `${segment.characteristics.averageAge}岁`)
        this.buildCharacteristicItem('活跃度', segment.characteristics.activityLevel)
        this.buildCharacteristicItem('参与度', `${segment.characteristics.engagementScore}分`)
        this.buildCharacteristicItem('流失风险', `${(segment.value.churnRisk * 100).toFixed(0)}%`)
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .width('100%')

      // 价值指标
      Row() {
        this.buildValueMetric('贡献收入', `${segment.value.revenueContribution.toFixed(1)}%`)
        this.buildValueMetric('生命价值', `¥${segment.value.lifetimeValue}`)
        this.buildValueMetric('增长潜力', `${(segment.value.growthPotential * 100).toFixed(0)}%`)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建特征项
   */
  @Builder
  buildCharacteristicItem(label: string, value: string) {
    GridItem() {
      Column({ space: 4 }) {
        Text(value)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Text(label)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .padding(8)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(6)
      .alignItems(HorizontalAlign.Start)
    }
  }

  /**
   * 构建价值指标
   */
  @Builder
  buildValueMetric(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(12)
        .fontColor($r('app.color.primary'))
        .fontWeight(FontWeight.Medium)

      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建预测标签页
   */
  @Builder
  buildPredictionsTab() {
    if (this.predictions.length === 0) {
      this.buildEmptyPredictions();
      return;
    }

    Scroll() {
      Column({ space: 16 }) {
        // 预测图表
        this.buildPredictionChart()
        
        // 预测详情
        this.buildPredictionDetails()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建预测图表
   */
  @Builder
  buildPredictionChart() {
    Column({ space: 12 }) {
      Text('未来30天预测')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      // 模拟预测图表
      Column() {
        Text('用户留存率预测趋势')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .margin({ bottom: 16 })

        // 简化的预测图表区域
        Column() {
          Text('📈 预测图表区域')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .opacity(0.7)
        }
        .width('100%')
        .height('120vp')
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(8)
      }
      .width('100%')
      .padding(16)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建预测详情
   */
  @Builder
  buildPredictionDetails() {
    Column({ space: 12 }) {
      Text('预测详情')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(this.predictions.slice(0, 5), (prediction: PredictionResult) => {
          this.buildPredictionItem(prediction)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建预测项
   */
  @Builder
  buildPredictionItem(prediction: PredictionResult) {
    Row({ space: 12 }) {
      Column({ space: 2 }) {
        Text(this.formatDate(prediction.date))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(prediction.predictedValue.toFixed(1))
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
      }
      .alignItems(HorizontalAlign.Start)

      Column({ space: 4 }) {
        Text(`置信区间: ${prediction.confidenceInterval.lower.toFixed(1)} - ${prediction.confidenceInterval.upper.toFixed(1)}`)
          .fontSize(11)
          .fontColor($r('app.color.text_secondary'))

        if (prediction.factors && prediction.factors.length > 0) {
          Text(`主要因子: ${prediction.factors[0].name} (${(prediction.factors[0].importance * 100).toFixed(0)}%)`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建漏斗标签页
   */
  @Builder
  buildFunnelTab() {
    if (!this.funnelAnalysis) {
      this.buildEmptyFunnel();
      return;
    }

    Scroll() {
      Column({ space: 16 }) {
        // 漏斗概览
        this.buildFunnelOverview(this.funnelAnalysis)
        
        // 漏斗步骤
        this.buildFunnelSteps(this.funnelAnalysis)
        
        // 流失分析
        this.buildDropOffAnalysis(this.funnelAnalysis)
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建漏斗概览
   */
  @Builder
  buildFunnelOverview(funnel: FunnelAnalysis) {
    Column({ space: 12 }) {
      Text(funnel.name)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Row() {
        this.buildFunnelMetric('总转化率', `${(funnel.conversionRate * 100).toFixed(1)}%`)
        this.buildFunnelMetric('流失点', `${funnel.dropOffPoints.length}个`)
        this.buildFunnelMetric('洞察数', `${funnel.insights.length}个`)
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建漏斗指标
   */
  @Builder
  buildFunnelMetric(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(18)
        .fontColor($r('app.color.primary'))
        .fontWeight(FontWeight.Bold)

      Text(label)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建漏斗步骤
   */
  @Builder
  buildFunnelSteps(funnel: FunnelAnalysis) {
    Column({ space: 12 }) {
      Text('转化步骤')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 4 }) {
        ForEach(funnel.steps, (step, index: number) => {
          this.buildFunnelStepItem(step, index, funnel.steps.length)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建漏斗步骤项
   */
  @Builder
  buildFunnelStepItem(step: any, index: number, totalSteps: number) {
    Column({ space: 8 }) {
      Row({ space: 12 }) {
        // 步骤指示器
        Column() {
          Circle({ width: 24, height: 24 })
            .fill($r('app.color.primary'))
            .overlay(
              Text((index + 1).toString())
                .fontSize(12)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
            )

          if (index < totalSteps - 1) {
            Line()
              .width('1vp')
              .height('20vp')
              .stroke($r('app.color.divider'))
          }
        }

        Column({ space: 4 }) {
          Row() {
            Text(step.name)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .fontWeight(FontWeight.Medium)
              .layoutWeight(1)

            Text(`${step.userCount} 用户`)
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')

          Row() {
            Text(`转化率: ${(step.conversionRate * 100).toFixed(1)}%`)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))

            if (step.averageTimeToNext) {
              Text(`平均时长: ${Math.round(step.averageTimeToNext / 60)}分钟`)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
            }
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .layoutWeight(1)
        .alignItems(HorizontalAlign.Start)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
    }
  }

  /**
   * 构建流失分析
   */
  @Builder
  buildDropOffAnalysis(funnel: FunnelAnalysis) {
    if (funnel.dropOffPoints.length === 0) return;

    Column({ space: 12 }) {
      Text('流失分析')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(funnel.dropOffPoints, (dropOff) => {
          this.buildDropOffItem(dropOff)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建流失项
   */
  @Builder
  buildDropOffItem(dropOff: any) {
    Column({ space: 8 }) {
      Row() {
        Text(`步骤 ${dropOff.fromStep} → ${dropOff.toStep}`)
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)

        Text(`${(dropOff.dropOffRate * 100).toFixed(1)}% 流失`)
          .fontSize(12)
          .fontColor($r('app.color.error'))
          .backgroundColor('#FFEBEE')
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(8)
      }
      .width('100%')

      Text(`${dropOff.userCount} 用户流失`)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')

      if (dropOff.commonReasons && dropOff.commonReasons.length > 0) {
        Column({ space: 4 }) {
          Text('常见原因:')
            .fontSize(11)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')

          ForEach(dropOff.commonReasons, (reason: string) => {
            Text(`• ${reason}`)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
              .width('100%')
          })
        }
        .alignItems(HorizontalAlign.Start)
      }
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
    .alignItems(HorizontalAlign.Start)
  }

  /**
   * 构建导出对话框
   */
  @Builder
  buildExportDialog() {
    Column({ space: 20 }) {
      Text('导出数据')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        Button('导出为JSON')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .width('100%')
          .onClick(() => {
            this.exportData('json');
          })

        Button('导出为CSV')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .onClick(() => {
            this.exportData('csv');
          })

        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .onClick(() => {
            this.showExportDialog = false;
          })
      }
    }
    .width('280vp')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: 4
    })
  }

  /**
   * 构建加载视图
   */
  @Builder
  buildLoadingView() {
    Column({ space: 16 }) {
      LoadingProgress()
        .width('40vp')
        .height('40vp')
        .color($r('app.color.primary'))

      Text('正在加载数据分析...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建空状态视图
   */
  @Builder
  buildEmptyReport() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_chart_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无报告数据')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Button('生成报告')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.generateReport();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  @Builder
  buildEmptySegments() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_group_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无用户群数据')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Button('执行用户细分')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.performSegmentation();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  @Builder
  buildEmptyPredictions() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_prediction_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无预测数据')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Button('生成预测')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.generatePredictions();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  @Builder
  buildEmptyFunnel() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_funnel_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无漏斗分析')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Button('创建漏斗分析')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.createFunnelAnalysis();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
  }

  // 私有方法

  /**
   * 加载仪表盘数据
   */
  private async loadDashboardData(): Promise<void> {
    try {
      this.isLoading = true;
      
      // 并行加载各种数据
      await Promise.all([
        this.loadRealTimeMetrics(),
        this.loadTabData(this.selectedTab)
      ]);
      
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load dashboard data: ${error}`);
    }
  }

  /**
   * 加载实时指标
   */
  private async loadRealTimeMetrics(): Promise<void> {
    try {
      this.realTimeMetrics = await this.analyticsService.getRealTimeMetrics();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load real-time metrics: ${error}`);
    }
  }

  /**
   * 加载标签页数据
   */
  private async loadTabData(tabIndex: number): Promise<void> {
    switch (tabIndex) {
      case 1:
        await this.loadReportData();
        break;
      case 2:
        await this.loadSegmentsData();
        break;
      case 3:
        await this.loadPredictionsData();
        break;
      case 4:
        await this.loadFunnelData();
        break;
    }
  }

  /**
   * 加载报告数据
   */
  private async loadReportData(): Promise<void> {
    try {
      this.currentReport = await this.analyticsService.generateReport(
        this.selectedMetric,
        this.selectedTimeRange
      );
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load report data: ${error}`);
    }
  }

  /**
   * 加载用户群数据
   */
  private async loadSegmentsData(): Promise<void> {
    try {
      this.userSegments = await this.analyticsService.performUserSegmentation();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load segments data: ${error}`);
    }
  }

  /**
   * 加载预测数据
   */
  private async loadPredictionsData(): Promise<void> {
    try {
      this.predictions = await this.analyticsService.performPredictiveAnalysis(
        'retention_prediction',
        'retention_rate',
        30
      );
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load predictions data: ${error}`);
    }
  }

  /**
   * 加载漏斗数据
   */
  private async loadFunnelData(): Promise<void> {
    try {
      this.funnelAnalysis = await this.analyticsService.performFunnelAnalysis(
        '用户转化漏斗',
        [
          { eventType: 'app_launch', name: '启动应用' },
          { eventType: 'view_contacts', name: '查看联系人' },
          { eventType: 'add_contact', name: '添加联系人' },
          { eventType: 'set_reminder', name: '设置提醒' }
        ],
        this.selectedTimeRange
      );
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load funnel data: ${error}`);
    }
  }

  /**
   * 开始实时更新
   */
  private startRealTimeUpdates(): void {
    this.refreshTimer = setInterval(async () => {
      if (this.selectedTab === 0) { // 概览标签页
        await this.loadRealTimeMetrics();
      }
    }, 30000); // 30秒更新一次
  }

  /**
   * 停止实时更新
   */
  private stopRealTimeUpdates(): void {
    if (this.refreshTimer >= 0) {
      clearInterval(this.refreshTimer);
      this.refreshTimer = -1;
    }
  }

  /**
   * 刷新仪表盘
   */
  private async refreshDashboard(): Promise<void> {
    this.refreshing = true;
    await this.loadDashboardData();
    this.refreshing = false;
  }

  /**
   * 生成报告
   */
  private async generateReport(): Promise<void> {
    await this.loadReportData();
  }

  /**
   * 执行用户细分
   */
  private async performSegmentation(): Promise<void> {
    await this.loadSegmentsData();
  }

  /**
   * 生成预测
   */
  private async generatePredictions(): Promise<void> {
    await this.loadPredictionsData();
  }

  /**
   * 创建漏斗分析
   */
  private async createFunnelAnalysis(): Promise<void> {
    await this.loadFunnelData();
  }

  /**
   * 导出数据
   */
  private async exportData(format: 'json' | 'csv'): Promise<void> {
    try {
      const dataType = ['events', 'reports', 'segments'][this.selectedTab] || 'events';
      const exportedData = await this.analyticsService.exportData(format, dataType, this.selectedTimeRange);
      
      // TODO: 实现文件保存或分享功能
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Data exported in ${format} format, size: ${exportedData.length}`);
      
      this.showExportDialog = false;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to export data: ${error}`);
    }
  }

  /**
   * 工具方法
   */
  private formatTime(timestamp: string): string {
    if (!timestamp) return '--';
    try {
      const date = new Date(timestamp);
      return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
    } catch {
      return '--';
    }
  }

  private formatDate(timestamp: string): string {
    if (!timestamp) return '--';
    try {
      const date = new Date(timestamp);
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    } catch {
      return '--';
    }
  }

  private getTimeRangeLabel(timeRange: TimeRange): string {
    return this.timeRangeOptions.find(option => option.value === timeRange)?.label || '';
  }

  private getTrendLabel(trend: string): string {
    const labels = { up: '上升', down: '下降', stable: '稳定' };
    return labels[trend] || trend;
  }

  private getTrendColor(trend: string): string {
    const colors = { up: '#4CAF50', down: '#F44336', stable: '#FF9800' };
    return colors[trend] || '#9E9E9E';
  }

  private getInsightColor(type: string): string {
    const colors = { positive: '#4CAF50', negative: '#F44336', neutral: '#2196F3', warning: '#FF9800' };
    return colors[type] || '#9E9E9E';
  }

  private getPriorityColor(priority: string): string {
    const colors = { high: '#F44336', medium: '#FF9800', low: '#4CAF50' };
    return colors[priority] || '#9E9E9E';
  }
}