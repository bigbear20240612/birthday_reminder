/**
 * 分析报告展示页面
 * 展示历史分析报告、报告详情、导出和分享功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  AdvancedAnalyticsService,
  AnalyticsReport,
  MetricType,
  TimeRange
} from '../../services/analytics/AdvancedAnalyticsService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct ReportsPage {
  @State private reports: AnalyticsReport[] = [];
  @State private selectedReport: AnalyticsReport | null = null;
  @State private isLoading: boolean = true;
  @State private selectedFilter: string = 'all';
  @State private searchText: string = '';
  @State private showCreateDialog: boolean = false;
  @State private showReportDetail: boolean = false;
  @State private sortBy: string = 'createdAt';
  @State private sortOrder: 'asc' | 'desc' = 'desc';

  private analyticsService = AdvancedAnalyticsService.getInstance();

  // 筛选选项
  private filterOptions = [
    { value: 'all', label: '全部报告', icon: 'all' },
    { value: 'user_engagement', label: '用户参与', icon: 'engagement' },
    { value: 'feature_usage', label: '功能使用', icon: 'feature' },
    { value: 'retention', label: '用户留存', icon: 'retention' },
    { value: 'performance', label: '应用性能', icon: 'performance' }
  ];

  // 排序选项
  private sortOptions = [
    { value: 'createdAt', label: '创建时间' },
    { value: 'type', label: '报告类型' },
    { value: 'timeRange', label: '时间范围' }
  ];

  aboutToAppear() {
    this.loadReports();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (this.showReportDetail && this.selectedReport) {
        this.buildReportDetail()
      } else {
        Column() {
          // 搜索和筛选
          this.buildSearchAndFilter()
          
          // 报告列表
          this.buildReportsList()
        }
        .width('100%')
        .layoutWeight(1)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showCreateDialog ? this.buildCreateDialog() : null, { align: Alignment.Center })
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
        if (this.showReportDetail) {
          this.showReportDetail = false;
          this.selectedReport = null;
        } else {
          router.back();
        }
      })

      Text(this.showReportDetail ? '报告详情' : '分析报告')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      if (!this.showReportDetail) {
        Row({ space: 8 }) {
          // 排序按钮
          Button() {
            Image($r('app.media.ic_sort'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_primary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('40vp')
          .height('40vp')
          .onClick(() => {
            this.toggleSortOrder();
          })

          // 添加报告按钮
          Button() {
            Image($r('app.media.ic_add'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_primary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('40vp')
          .height('40vp')
          .onClick(() => {
            this.showCreateDialog = true;
          })
        }
      } else {
        Row({ space: 8 }) {
          // 分享按钮
          Button() {
            Image($r('app.media.ic_share'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_primary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('40vp')
          .height('40vp')
          .onClick(() => {
            this.shareReport();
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
            this.exportReport();
          })
        }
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
   * 构建搜索和筛选
   */
  @Builder
  buildSearchAndFilter() {
    Column({ space: 12 }) {
      // 搜索框
      Row({ space: 8 }) {
        Image($r('app.media.ic_search'))
          .width('20vp')
          .height('20vp')
          .fillColor($r('app.color.text_secondary'))

        TextInput({ text: this.searchText, placeholder: '搜索报告...' })
          .backgroundColor(Color.Transparent)
          .fontSize(14)
          .layoutWeight(1)
          .onChange((value: string) => {
            this.searchText = value;
            this.filterReports();
          })

        if (this.searchText) {
          Button() {
            Image($r('app.media.ic_clear'))
              .width('16vp')
              .height('16vp')
              .fillColor($r('app.color.text_secondary'))
          }
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .width('32vp')
          .height('32vp')
          .onClick(() => {
            this.searchText = '';
            this.filterReports();
          })
        }
      }
      .width('100%')
      .height('40vp')
      .padding({ left: 12, right: 12 })
      .backgroundColor(Color.White)
      .borderRadius(20)

      // 筛选标签
      Scroll() {
        Row({ space: 8 }) {
          ForEach(this.filterOptions, (option) => {
            Button() {
              Row({ space: 6 }) {
                Image($r(`app.media.ic_${option.icon}`))
                  .width('16vp')
                  .height('16vp')
                  .fillColor(this.selectedFilter === option.value ? 
                    Color.White : $r('app.color.text_secondary'))

                Text(option.label)
                  .fontSize(12)
                  .fontColor(this.selectedFilter === option.value ? 
                    Color.White : $r('app.color.text_primary'))
              }
            }
            .type(ButtonType.Normal)
            .backgroundColor(this.selectedFilter === option.value ? 
              $r('app.color.primary') : Color.White)
            .height('32vp')
            .padding({ left: 12, right: 12 })
            .onClick(() => {
              this.selectedFilter = option.value;
              this.filterReports();
            })
          })
        }
        .padding({ right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor($r('app.color.background_light'))
  }

  /**
   * 构建报告列表
   */
  @Builder
  buildReportsList() {
    if (this.getFilteredReports().length === 0) {
      this.buildEmptyState();
      return;
    }

    Scroll() {
      Column({ space: 8 }) {
        ForEach(this.getFilteredReports(), (report: AnalyticsReport) => {
          this.buildReportCard(report)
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
   * 构建报告卡片
   */
  @Builder
  buildReportCard(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        // 报告类型图标
        Circle({ width: 40, height: 40 })
          .fill(this.getReportTypeColor(report.type))
          .overlay(
            Image($r(`app.media.ic_${this.getReportTypeIcon(report.type)}`))
              .width('20vp')
              .height('20vp')
              .fillColor(Color.White)
          )

        Column({ space: 4 }) {
          Text(report.title)
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')

          Text(report.description)
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .width('100%')
            .lineHeight(16)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Button() {
          Image($r('app.media.ic_more_vert'))
            .width('16vp')
            .height('16vp')
            .fillColor($r('app.color.text_secondary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .width('32vp')
        .height('32vp')
        .onClick(() => {
          this.showReportMenu(report);
        })
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      // 报告统计
      Row() {
        this.buildReportStat('总值', report.summary.totalValue.toString())
        this.buildReportStat('平均值', report.summary.averageValue.toFixed(2))
        this.buildReportStat('变化', `${report.summary.changePercent.toFixed(1)}%`)
        this.buildReportStat('趋势', this.getTrendLabel(report.summary.trend))
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceAround)

      // 洞察和建议数量
      Row({ space: 16 }) {
        Row({ space: 4 }) {
          Image($r('app.media.ic_insight'))
            .width('14vp')
            .height('14vp')
            .fillColor($r('app.color.primary'))

          Text(`${report.insights.length} 洞察`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }

        Row({ space: 4 }) {
          Image($r('app.media.ic_recommendation'))
            .width('14vp')
            .height('14vp')
            .fillColor($r('app.color.success'))

          Text(`${report.recommendations.length} 建议`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }

        Blank()

        Text(this.formatReportDate(report.createdAt))
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      // 时间范围标签
      Row() {
        Text(`${this.getTimeRangeLabel(report.timeRange)} • ${this.formatDateRange(report.startDate, report.endDate)}`)
          .fontSize(10)
          .fontColor($r('app.color.primary'))
          .backgroundColor($r('app.color.primary_background'))
          .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          .borderRadius(8)

        Blank()
      }
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .onClick(() => {
      this.viewReportDetail(report);
    })
  }

  /**
   * 构建报告统计项
   */
  @Builder
  buildReportStat(label: string, value: string) {
    Column({ space: 2 }) {
      Text(value)
        .fontSize(14)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)

      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建报告详情
   */
  @Builder
  buildReportDetail() {
    if (!this.selectedReport) return;

    Scroll() {
      Column({ space: 16 }) {
        // 报告头部信息
        this.buildReportHeader(this.selectedReport)
        
        // 数据可视化
        this.buildReportVisualization(this.selectedReport)
        
        // 详细摘要
        this.buildDetailedSummary(this.selectedReport)
        
        // 洞察分析
        this.buildInsightAnalysis(this.selectedReport)
        
        // 改进建议
        this.buildImprovementRecommendations(this.selectedReport)
        
        // 数据附录
        this.buildDataAppendix(this.selectedReport)
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建报告头部
   */
  @Builder
  buildReportHeader(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Row({ space: 12 }) {
        Circle({ width: 50, height: 50 })
          .fill(this.getReportTypeColor(report.type))
          .overlay(
            Image($r(`app.media.ic_${this.getReportTypeIcon(report.type)}`))
              .width('24vp')
              .height('24vp')
              .fillColor(Color.White)
          )

        Column({ space: 4 }) {
          Text(report.title)
            .fontSize(20)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Bold)
            .width('100%')

          Text(report.description)
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .width('100%')
            .lineHeight(20)
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')

      // 报告元信息
      Column({ space: 8 }) {
        Row() {
          Text('报告类型:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('80vp')

          Text(this.getMetricTypeLabel(report.type))
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
        }
        .width('100%')

        Row() {
          Text('时间范围:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('80vp')

          Text(`${this.getTimeRangeLabel(report.timeRange)} (${this.formatDateRange(report.startDate, report.endDate)})`)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
        }
        .width('100%')

        Row() {
          Text('生成时间:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('80vp')

          Text(this.formatFullDate(report.createdAt))
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
        }
        .width('100%')

        Row() {
          Text('数据点数:')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .width('80vp')

          Text(`${report.data.length} 个`)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)
        }
        .width('100%')
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建报告可视化
   */
  @Builder
  buildReportVisualization(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Text('数据可视化')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      // 主要指标卡片
      Grid() {
        this.buildMetricCard('总值', report.summary.totalValue.toString(), 'total', '#2196F3')
        this.buildMetricCard('平均值', report.summary.averageValue.toFixed(2), 'average', '#4CAF50')
        this.buildMetricCard('最高值', report.summary.highestValue.value.toString(), 'high', '#FF9800')
        this.buildMetricCard('最低值', report.summary.lowestValue.value.toString(), 'low', '#F44336')
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(12)
      .columnsGap(12)
      .width('100%')

      // 趋势图表
      Column({ space: 8 }) {
        Text('趋势分析')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)
          .width('100%')

        // 模拟图表区域
        Column() {
          Text('📊 数据趋势图表')
            .fontSize(14)
            .fontColor($r('app.color.text_secondary'))
            .opacity(0.7)
        }
        .width('100%')
        .height('120vp')
        .justifyContent(FlexAlign.Center)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(8)

        // 期间对比
        Row() {
          this.buildComparisonItem('上期数值', report.summary.periodComparison.previousPeriodValue.toFixed(2))
          this.buildComparisonItem('本期数值', report.summary.periodComparison.currentPeriodValue.toFixed(2))
          this.buildComparisonItem('变化幅度', `${report.summary.periodComparison.changePercent.toFixed(1)}%`)
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
      }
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
  buildMetricCard(title: string, value: string, type: string, color: string) {
    GridItem() {
      Column({ space: 8 }) {
        Circle({ width: 32, height: 32 })
          .fill(color)
          .overlay(
            Image($r(`app.media.ic_${type}`))
              .width('16vp')
              .height('16vp')
              .fillColor(Color.White)
          )

        Text(value)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Center)
          .width('100%')

        Text(title)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }
      .width('100%')
      .padding(12)
      .backgroundColor($r('app.color.surface'))
      .borderRadius(8)
    }
  }

  /**
   * 构建对比项
   */
  @Builder
  buildComparisonItem(label: string, value: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)

      Text(label)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建详细摘要
   */
  @Builder
  buildDetailedSummary(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Text('详细摘要')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        this.buildSummaryRow('数据总量', report.summary.totalValue.toString())
        this.buildSummaryRow('数据平均值', report.summary.averageValue.toFixed(2))
        this.buildSummaryRow('变化百分比', `${report.summary.changePercent.toFixed(2)}%`)
        this.buildSummaryRow('趋势方向', this.getTrendLabel(report.summary.trend))
        this.buildSummaryRow('峰值时间', this.formatTime(report.summary.highestValue.timestamp))
        this.buildSummaryRow('谷值时间', this.formatTime(report.summary.lowestValue.timestamp))
        this.buildSummaryRow('改进状况', report.summary.periodComparison.isImprovement ? '有所改善' : '需要改进')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建摘要行
   */
  @Builder
  buildSummaryRow(label: string, value: string) {
    Row() {
      Text(`${label}:`)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100vp')

      Text(value)
        .fontSize(12)
        .fontColor($r('app.color.text_primary'))
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 4, bottom: 4 })
  }

  /**
   * 构建洞察分析
   */
  @Builder
  buildInsightAnalysis(report: AnalyticsReport) {
    if (report.insights.length === 0) return;

    Column({ space: 12 }) {
      Text(`洞察分析 (${report.insights.length})`)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(report.insights, (insight, index: number) => {
          this.buildDetailedInsight(insight, index + 1)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建详细洞察
   */
  @Builder
  buildDetailedInsight(insight: any, index: number) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(`${index}.`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('20vp')

        Row({ space: 8 }) {
          Circle({ width: 8, height: 8 })
            .fill(this.getInsightColor(insight.type))

          Text(insight.title)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)

          Text(`${Math.round(insight.confidence * 100)}%`)
            .fontSize(10)
            .fontColor(Color.White)
            .backgroundColor($r('app.color.primary'))
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .borderRadius(8)
        }
        .layoutWeight(1)
      }
      .width('100%')

      Text(insight.description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(16)
        .margin({ left: 28 })

      Row({ space: 16 }) {
        Text(`影响程度: ${insight.impact}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`类型: ${insight.type}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Text(`数据点: ${insight.dataPoints.length}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .margin({ left: 28 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
  }

  /**
   * 构建改进建议
   */
  @Builder
  buildImprovementRecommendations(report: AnalyticsReport) {
    if (report.recommendations.length === 0) return;

    Column({ space: 12 }) {
      Text(`改进建议 (${report.recommendations.length})`)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 8 }) {
        ForEach(report.recommendations, (recommendation, index: number) => {
          this.buildDetailedRecommendation(recommendation, index + 1)
        })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建详细建议
   */
  @Builder
  buildDetailedRecommendation(recommendation: any, index: number) {
    Column({ space: 8 }) {
      Row({ space: 8 }) {
        Text(`${index}.`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .width('20vp')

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
        .layoutWeight(1)
      }
      .width('100%')

      Text(recommendation.description)
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .width('100%')
        .lineHeight(16)
        .margin({ left: 28 })

      if (recommendation.actionItems && recommendation.actionItems.length > 0) {
        Column({ space: 4 }) {
          Text('具体行动:')
            .fontSize(11)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)
            .width('100%')

          ForEach(recommendation.actionItems, (item: string, itemIndex: number) => {
            Row({ space: 6 }) {
              Text(`${itemIndex + 1}.`)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .width('16vp')

              Text(item)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .layoutWeight(1)
                .lineHeight(14)
            }
            .width('100%')
          })
        }
        .width('100%')
        .margin({ left: 28 })
        .alignItems(HorizontalAlign.Start)
      }

      Grid() {
        this.buildRecommendationDetail('预期影响', recommendation.expectedImpact)
        this.buildRecommendationDetail('工作量', recommendation.effort)
        this.buildRecommendationDetail('时间线', recommendation.timeline)
        this.buildRecommendationDetail('类别', recommendation.category)
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(6)
      .columnsGap(6)
      .width('100%')
      .margin({ left: 28 })
    }
    .width('100%')
    .padding(12)
    .backgroundColor($r('app.color.surface'))
    .borderRadius(8)
  }

  /**
   * 构建建议详情项
   */
  @Builder
  buildRecommendationDetail(label: string, value: string) {
    GridItem() {
      Column({ space: 2 }) {
        Text(label)
          .fontSize(9)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')

        Text(value)
          .fontSize(10)
          .fontColor($r('app.color.text_primary'))
          .width('100%')
          .maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      .width('100%')
      .padding(6)
      .backgroundColor('#F8F9FA')
      .borderRadius(4)
      .alignItems(HorizontalAlign.Start)
    }
  }

  /**
   * 构建数据附录
   */
  @Builder
  buildDataAppendix(report: AnalyticsReport) {
    Column({ space: 12 }) {
      Text('数据附录')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Column({ space: 4 }) {
        // 表头
        Row() {
          Text('时间')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
            .width('100vp')
            .textAlign(TextAlign.Center)

          Text('数值')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('标签')
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .fontWeight(FontWeight.Medium)
            .width('80vp')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .height('32vp')
        .backgroundColor($r('app.color.surface'))

        // 数据行
        Column({ space: 1 }) {
          ForEach(report.data.slice(0, 10), (dataPoint) => {
            Row() {
              Text(this.formatTime(dataPoint.timestamp))
                .fontSize(10)
                .fontColor($r('app.color.text_primary'))
                .width('100vp')
                .textAlign(TextAlign.Center)

              Text(dataPoint.value.toFixed(2))
                .fontSize(10)
                .fontColor($r('app.color.text_primary'))
                .layoutWeight(1)
                .textAlign(TextAlign.Center)

              Text(dataPoint.label || '--')
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .width('80vp')
                .textAlign(TextAlign.Center)
                .maxLines(1)
                .textOverflow({ overflow: TextOverflow.Ellipsis })
            }
            .width('100%')
            .height('28vp')
            .backgroundColor(Color.White)
          })
        }

        if (report.data.length > 10) {
          Text(`显示前10条，共${report.data.length}条数据`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
            .textAlign(TextAlign.Center)
            .width('100%')
            .padding(8)
        }
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建创建对话框
   */
  @Builder
  buildCreateDialog() {
    Column({ space: 20 }) {
      Text('创建新报告')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        ForEach(this.filterOptions.slice(1), (option) => {
          Button(option.label)
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.surface'))
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .onClick(() => {
              this.createReport(option.value as MetricType);
            })
        })

        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor(Color.Transparent)
          .fontColor($r('app.color.text_secondary'))
          .width('100%')
          .onClick(() => {
            this.showCreateDialog = false;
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
   * 构建空状态
   */
  @Builder
  buildEmptyState() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_report_empty'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无分析报告')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))

      Text('点击右上角"+"创建第一个报告')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))

      Button('创建报告')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.showCreateDialog = true;
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(40)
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

      Text('加载报告中...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  // 私有方法

  /**
   * 加载报告列表
   */
  private async loadReports(): Promise<void> {
    try {
      this.isLoading = true;
      this.reports = this.analyticsService.getStoredReports();
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load reports: ${error}`);
    }
  }

  /**
   * 筛选报告
   */
  private filterReports(): void {
    // 此方法在getFilteredReports中实现
  }

  /**
   * 获取筛选后的报告
   */
  private getFilteredReports(): AnalyticsReport[] {
    let filtered = this.reports;

    // 类型筛选
    if (this.selectedFilter !== 'all') {
      filtered = filtered.filter(report => report.type === this.selectedFilter);
    }

    // 搜索筛选
    if (this.searchText.trim()) {
      const searchLower = this.searchText.toLowerCase();
      filtered = filtered.filter(report => 
        report.title.toLowerCase().includes(searchLower) ||
        report.description.toLowerCase().includes(searchLower)
      );
    }

    // 排序
    filtered.sort((a, b) => {
      let aValue: any = a[this.sortBy];
      let bValue: any = b[this.sortBy];

      if (this.sortBy === 'createdAt') {
        aValue = new Date(aValue).getTime();
        bValue = new Date(bValue).getTime();
      }

      if (this.sortOrder === 'asc') {
        return aValue > bValue ? 1 : -1;
      } else {
        return aValue < bValue ? 1 : -1;
      }
    });

    return filtered;
  }

  /**
   * 切换排序顺序
   */
  private toggleSortOrder(): void {
    this.sortOrder = this.sortOrder === 'asc' ? 'desc' : 'asc';
  }

  /**
   * 查看报告详情
   */
  private viewReportDetail(report: AnalyticsReport): void {
    this.selectedReport = report;
    this.showReportDetail = true;
  }

  /**
   * 显示报告菜单
   */
  private showReportMenu(report: AnalyticsReport): void {
    // TODO: 实现上下文菜单
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Show menu for report: ${report.id}`);
  }

  /**
   * 创建报告
   */
  private async createReport(metricType: MetricType): Promise<void> {
    try {
      this.showCreateDialog = false;
      this.isLoading = true;
      
      const report = await this.analyticsService.generateReport(
        metricType,
        TimeRange.LAST_7_DAYS
      );
      
      this.reports.unshift(report);
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to create report: ${error}`);
    }
  }

  /**
   * 分享报告
   */
  private shareReport(): void {
    // TODO: 实现分享功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Share report');
  }

  /**
   * 导出报告
   */
  private exportReport(): void {
    // TODO: 实现导出功能
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Export report');
  }

  /**
   * 工具方法
   */
  private getReportTypeColor(type: MetricType): string {
    const colors = {
      [MetricType.USER_ENGAGEMENT]: '#4CAF50',
      [MetricType.FEATURE_USAGE]: '#2196F3',
      [MetricType.RETENTION]: '#FF9800',
      [MetricType.CONVERSION]: '#9C27B0',
      [MetricType.PERFORMANCE]: '#F44336',
      [MetricType.SOCIAL_INTERACTION]: '#607D8B'
    };
    return colors[type] || '#9E9E9E';
  }

  private getReportTypeIcon(type: MetricType): string {
    const icons = {
      [MetricType.USER_ENGAGEMENT]: 'engagement',
      [MetricType.FEATURE_USAGE]: 'feature',
      [MetricType.RETENTION]: 'retention',
      [MetricType.CONVERSION]: 'conversion',
      [MetricType.PERFORMANCE]: 'performance',
      [MetricType.SOCIAL_INTERACTION]: 'social'
    };
    return icons[type] || 'report';
  }

  private getMetricTypeLabel(type: MetricType): string {
    const labels = {
      [MetricType.USER_ENGAGEMENT]: '用户参与度',
      [MetricType.FEATURE_USAGE]: '功能使用率',
      [MetricType.RETENTION]: '用户留存率',
      [MetricType.CONVERSION]: '转化率',
      [MetricType.PERFORMANCE]: '应用性能',
      [MetricType.SOCIAL_INTERACTION]: '社交互动'
    };
    return labels[type] || '未知类型';
  }

  private getTimeRangeLabel(timeRange: TimeRange): string {
    const labels = {
      [TimeRange.LAST_7_DAYS]: '过去7天',
      [TimeRange.LAST_30_DAYS]: '过去30天',
      [TimeRange.LAST_90_DAYS]: '过去90天',
      [TimeRange.LAST_YEAR]: '过去一年',
      [TimeRange.CUSTOM]: '自定义'
    };
    return labels[timeRange] || '';
  }

  private getTrendLabel(trend: string): string {
    switch (trend) {
      case 'up': return '上升';
      case 'down': return '下降';
      case 'stable': return '稳定';
      default: return trend;
    }
  }

  private getInsightColor(type: string): string {
    switch (type) {
      case 'positive': return '#4CAF50';
      case 'negative': return '#F44336';
      case 'neutral': return '#2196F3';
      case 'warning': return '#FF9800';
      default: return '#9E9E9E';
    }
  }

  private getPriorityColor(priority: string): string {
    switch (priority) {
      case 'high': return '#F44336';
      case 'medium': return '#FF9800';
      case 'low': return '#4CAF50';
      default: return '#9E9E9E';
    }
  }

  private formatReportDate(timestamp: string): string {
    try {
      const date = new Date(timestamp);
      return `${date.getMonth() + 1}月${date.getDate()}日`;
    } catch {
      return '';
    }
  }

  private formatDateRange(startDate: string, endDate: string): string {
    try {
      const start = new Date(startDate);
      const end = new Date(endDate);
      return `${start.getMonth() + 1}/${start.getDate()} - ${end.getMonth() + 1}/${end.getDate()}`;
    } catch {
      return '';
    }
  }

  private formatFullDate(timestamp: string): string {
    try {
      const date = new Date(timestamp);
      return `${date.getFullYear()}年${date.getMonth() + 1}月${date.getDate()}日 ${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
    } catch {
      return '';
    }
  }

  private formatTime(timestamp: string): string {
    try {
      const date = new Date(timestamp);
      return `${date.getHours().toString().padStart(2, '0')}:${date.getMinutes().toString().padStart(2, '0')}`;
    } catch {
      return '--';
    }
  }
}