/**
 * 游戏中心页面
 * 展示用户等级、积分、成就、每日任务、排行榜等游戏化内容
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  GameificationService,
  UserGameData,
  UserLevel,
  Achievement,
  DailyTask,
  LeaderboardEntry,
  TaskDifficulty,
  AchievementRarity,
  GameAction
} from '../../services/game/GameificationService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct GameCenterPage {
  @State private gameData: UserGameData | null = null;
  @State private achievements: Achievement[] = [];
  @State private dailyTasks: DailyTask[] = [];
  @State private leaderboard: LeaderboardEntry[] = [];
  @State private selectedTab: number = 0;
  @State private isLoading: boolean = true;
  @State private canCheckIn: boolean = true;

  private gameService = GameificationService.getInstance();

  // 标签页
  private tabs = ['概览', '成就', '任务', '排行榜'];

  aboutToAppear() {
    this.loadGameData();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      // 用户等级信息
      this.buildUserLevelSection()
      
      // 标签栏
      this.buildTabBar()
      
      // 内容区域
      if (this.isLoading) {
        this.buildLoadingView()
      } else {
        this.buildTabContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
  }

  /**
   * 构建头部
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

      Text('游戏中心')
        .fontSize(20)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Blank().width('44vp')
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
   * 构建用户等级信息
   */
  @Builder
  buildUserLevelSection() {
    Column({ space: 12 }) {
      // 等级头像和基本信息
      Row({ space: 16 }) {
        // 等级头像
        Stack() {
          Circle({ width: 80, height: 80 })
            .fill(this.gameData?.level.color || '#4CAF50')
            .opacity(0.2)

          Circle({ width: 60, height: 60 })
            .fill(this.gameData?.level.color || '#4CAF50')
            .overlay(
              Text(this.gameData?.level.level.toString() || '1')
                .fontSize(24)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
            )
        }

        Column({ space: 4 }) {
          Text(this.gameData?.level.title || '新手')
            .fontSize(18)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(this.gameData?.level.description || '')
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
            .maxLines(2)

          // 经验进度条
          this.buildExpProgressBar()
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 签到按钮
        Button('签到')
          .type(ButtonType.Normal)
          .backgroundColor(this.canCheckIn ? $r('app.color.primary') : $r('app.color.surface'))
          .fontColor(this.canCheckIn ? Color.White : $r('app.color.text_secondary'))
          .fontSize(14)
          .width('60vp')
          .height('32vp')
          .enabled(this.canCheckIn)
          .onClick(() => {
            this.performCheckIn();
          })
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 积分和统计信息
      Row({ space: 20 }) {
        this.buildStatItem('总积分', this.gameData?.totalPoints.toString() || '0', '#FF9800')
        this.buildStatItem('可用积分', this.gameData?.availablePoints.toString() || '0', '#4CAF50')
        this.buildStatItem('成就数', this.achievements.filter(a => a.isUnlocked).length.toString(), '#9C27B0')
        this.buildStatItem('等级', this.gameData?.level.level.toString() || '1', '#2196F3')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceEvenly)
    }
    .width('100%')
    .padding(20)
    .backgroundColor(Color.White)
    .borderRadius(16)
    .margin({ top: 8, left: 16, right: 16 })
    .shadow({
      radius: 8,
      color: Color.Black,
      offsetX: 0,
      offsetY: 2
    })
  }

  /**
   * 构建经验进度条
   */
  @Builder
  buildExpProgressBar() {
    if (!this.gameData) return;

    const currentExp = this.gameData.experience - this.gameData.level.requiredExp;
    const nextLevelExp = this.gameData.level.nextLevelExp;
    const progress = nextLevelExp > 0 ? (currentExp / (nextLevelExp - this.gameData.level.requiredExp)) : 1;

    Column({ space: 4 }) {
      Row() {
        Text(`经验值: ${currentExp}`)
          .fontSize(10)
          .fontColor($r('app.color.text_secondary'))

        Blank()

        if (nextLevelExp > 0) {
          Text(`下一级: ${nextLevelExp - this.gameData.level.requiredExp}`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        } else {
          Text('已满级')
            .fontSize(10)
            .fontColor($r('app.color.primary'))
        }
      }
      .width('100%')

      Progress({
        value: progress * 100,
        total: 100,
        type: ProgressType.Linear
      })
        .width('100%')
        .height('6vp')
        .backgroundColor($r('app.color.surface'))
        .color($r('app.color.primary'))
    }
    .width('100%')
  }

  /**
   * 构建统计项
   */
  @Builder
  buildStatItem(title: string, value: string, color: string) {
    Column({ space: 4 }) {
      Text(value)
        .fontSize(20)
        .fontColor(color)
        .fontWeight(FontWeight.Bold)

      Text(title)
        .fontSize(10)
        .fontColor($r('app.color.text_secondary'))
    }
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建标签栏
   */
  @Builder
  buildTabBar() {
    Row() {
      ForEach(this.tabs, (tab: string, index: number) => {
        Column({ space: 4 }) {
          Text(tab)
            .fontSize(14)
            .fontColor(this.selectedTab === index ? $r('app.color.primary') : $r('app.color.text_secondary'))
            .fontWeight(this.selectedTab === index ? FontWeight.Medium : FontWeight.Normal)

          if (this.selectedTab === index) {
            Divider()
              .width('20vp')
              .height('2vp')
              .color($r('app.color.primary'))
          }
        }
        .layoutWeight(1)
        .height('44vp')
        .justifyContent(FlexAlign.Center)
        .onClick(() => {
          this.selectedTab = index;
        })
      })
    }
    .width('100%')
    .backgroundColor(Color.White)
    .margin({ top: 8 })
  }

  /**
   * 构建标签内容
   */
  @Builder
  buildTabContent() {
    Column() {
      switch (this.selectedTab) {
        case 0:
          this.buildOverviewTab();
          break;
        case 1:
          this.buildAchievementsTab();
          break;
        case 2:
          this.buildTasksTab();
          break;
        case 3:
          this.buildLeaderboardTab();
          break;
      }
    }
    .layoutWeight(1)
    .width('100%')
  }

  /**
   * 构建概览标签
   */
  @Builder
  buildOverviewTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 今日任务预览
        this.buildTodayTasksPreview()
        
        // 最新成就
        this.buildLatestAchievements()
        
        // 连击统计
        this.buildStreakStats()

        // 等级福利
        this.buildLevelBenefits()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
    .scrollBar(BarState.Auto)
  }

  /**
   * 构建今日任务预览
   */
  @Builder
  buildTodayTasksPreview() {
    Column({ space: 12 }) {
      Row() {
        Text('今日任务')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Blank()

        Text(`${this.dailyTasks.filter(t => t.isCompleted).length}/${this.dailyTasks.length}`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      ForEach(this.dailyTasks.slice(0, 3), (task: DailyTask) => {
        this.buildTaskItem(task, true);
      })

      if (this.dailyTasks.length > 3) {
        Button('查看全部任务')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.primary'))
          .fontSize(12)
          .height('32vp')
          .onClick(() => {
            this.selectedTab = 2;
          })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建最新成就
   */
  @Builder
  buildLatestAchievements() {
    Column({ space: 12 }) {
      Text('最新成就')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      const recentAchievements = this.achievements
        .filter(a => a.isUnlocked)
        .sort((a, b) => new Date(b.unlockedAt || '').getTime() - new Date(a.unlockedAt || '').getTime())
        .slice(0, 3);

      if (recentAchievements.length > 0) {
        ForEach(recentAchievements, (achievement: Achievement) => {
          this.buildAchievementItem(achievement, true);
        })
      } else {
        Text('暂无解锁的成就')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建连击统计
   */
  @Builder
  buildStreakStats() {
    if (!this.gameData || this.gameData.streaks.size === 0) return;

    Column({ space: 12 }) {
      Text('连击统计')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Grid() {
        const streakArray = Array.from(this.gameData.streaks.entries());
        ForEach(streakArray.slice(0, 4), ([key, streak]) => {
          GridItem() {
            Column({ space: 4 }) {
              Text(streak.current.toString())
                .fontSize(18)
                .fontColor($r('app.color.primary'))
                .fontWeight(FontWeight.Bold)

              Text(this.getStreakName(key))
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .maxLines(2)
                .textAlign(TextAlign.Center)

              Text(`最高: ${streak.best}`)
                .fontSize(9)
                .fontColor($r('app.color.text_secondary'))
            }
            .width('100%')
            .padding(8)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(8)
            .justifyContent(FlexAlign.Center)
          }
        })
      }
      .columnsTemplate('1fr 1fr')
      .rowsGap(8)
      .columnsGap(8)
      .width('100%')
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建等级福利
   */
  @Builder
  buildLevelBenefits() {
    if (!this.gameData || this.gameData.level.benefits.length === 0) return;

    Column({ space: 12 }) {
      Text('当前福利')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      ForEach(this.gameData.level.benefits, (benefit) => {
        Row({ space: 12 }) {
          Image($r('app.media.ic_gift'))
            .width('16vp')
            .height('16vp')
            .fillColor($r('app.color.primary'))

          Text(benefit.description)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .layoutWeight(1)

          Text(`+${benefit.value}${benefit.type === 'extra_points' ? '%' : ''}`)
            .fontSize(12)
            .fontColor($r('app.color.primary'))
        }
        .width('100%')
        .padding(8)
        .backgroundColor($r('app.color.surface'))
        .borderRadius(6)
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建成就标签
   */
  @Builder
  buildAchievementsTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 成就统计
        this.buildAchievementStats()

        // 成就列表
        this.buildAchievementsList()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
  }

  /**
   * 构建成就统计
   */
  @Builder
  buildAchievementStats() {
    const unlockedCount = this.achievements.filter(a => a.isUnlocked).length;
    const totalCount = this.achievements.filter(a => !a.isHidden || a.isUnlocked).length;
    const progress = totalCount > 0 ? (unlockedCount / totalCount) : 0;

    Column({ space: 12 }) {
      Text('成就进度')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      Row() {
        Text(`${unlockedCount} / ${totalCount}`)
          .fontSize(24)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Bold)

        Blank()

        Text(`${Math.round(progress * 100)}%`)
          .fontSize(14)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      Progress({
        value: progress * 100,
        total: 100,
        type: ProgressType.Linear
      })
        .width('100%')
        .height('8vp')
        .backgroundColor($r('app.color.surface'))
        .color($r('app.color.primary'))
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建成就列表
   */
  @Builder
  buildAchievementsList() {
    Column({ space: 8 }) {
      Text('所有成就')
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .width('100%')

      ForEach(this.achievements, (achievement: Achievement) => {
        this.buildAchievementItem(achievement, false);
      })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建成就项
   */
  @Builder
  buildAchievementItem(achievement: Achievement, isCompact: boolean) {
    Row({ space: 12 }) {
      // 成就图标
      Stack() {
        Circle({ width: isCompact ? 32 : 40, height: isCompact ? 32 : 40 })
          .fill(this.getAchievementColor(achievement.rarity))
          .opacity(achievement.isUnlocked ? 1.0 : 0.3)

        Image($r(`app.media.${achievement.icon}`))
          .width(isCompact ? 16 : 20)
          .height(isCompact ? 16 : 20)
          .fillColor(achievement.isUnlocked ? Color.White : $r('app.color.text_secondary'))
      }

      Column({ space: 4 }) {
        Text(achievement.name)
          .fontSize(isCompact ? 12 : 14)
          .fontColor(achievement.isUnlocked ? $r('app.color.text_primary') : $r('app.color.text_secondary'))
          .fontWeight(FontWeight.Medium)

        Text(achievement.description)
          .fontSize(isCompact ? 10 : 12)
          .fontColor($r('app.color.text_secondary'))
          .maxLines(2)

        if (!achievement.isUnlocked && achievement.progress < achievement.maxProgress) {
          Progress({
            value: achievement.progress,
            total: achievement.maxProgress,
            type: ProgressType.Linear
          })
            .width('100%')
            .height('4vp')
            .backgroundColor($r('app.color.surface'))
            .color($r('app.color.primary'))
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column({ space: 2 }) {
        Text(`${achievement.points}`)
          .fontSize(isCompact ? 10 : 12)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Bold)

        Text('积分')
          .fontSize(8)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(8)
    .backgroundColor(achievement.isUnlocked ? $r('app.color.surface') : Color.Transparent)
    .borderRadius(6)
    .opacity(achievement.isUnlocked ? 1.0 : 0.6)
  }

  /**
   * 构建任务标签
   */
  @Builder
  buildTasksTab() {
    Scroll() {
      Column({ space: 16 }) {
        // 任务进度
        this.buildTaskProgress()

        // 每日任务列表
        this.buildTasksList()
      }
      .width('100%')
      .padding(16)
    }
    .layoutWeight(1)
    .scrollable(ScrollDirection.Vertical)
  }

  /**
   * 构建任务进度
   */
  @Builder
  buildTaskProgress() {
    const completedCount = this.dailyTasks.filter(t => t.isCompleted).length;
    const totalCount = this.dailyTasks.length;

    Column({ space: 12 }) {
      Row() {
        Text('今日任务')
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Blank()

        Text(`${completedCount}/${totalCount}`)
          .fontSize(14)
          .fontColor(completedCount === totalCount ? $r('app.color.success') : $r('app.color.text_secondary'))
      }
      .width('100%')

      if (totalCount > 0) {
        Progress({
          value: completedCount,
          total: totalCount,
          type: ProgressType.Linear
        })
          .width('100%')
          .height('6vp')
          .backgroundColor($r('app.color.surface'))
          .color($r('app.color.primary'))
      }

      if (completedCount === totalCount && totalCount > 0) {
        Text('🎉 今日任务全部完成！')
          .fontSize(12)
          .fontColor($r('app.color.success'))
          .textAlign(TextAlign.Center)
          .width('100%')
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建任务列表
   */
  @Builder
  buildTasksList() {
    Column({ space: 8 }) {
      ForEach(this.dailyTasks, (task: DailyTask) => {
        this.buildTaskItem(task, false);
      })

      if (this.dailyTasks.length === 0) {
        Text('暂无任务')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(40)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  /**
   * 构建任务项
   */
  @Builder
  buildTaskItem(task: DailyTask, isCompact: boolean) {
    Row({ space: 12 }) {
      // 任务图标
      Circle({ width: isCompact ? 24 : 32, height: isCompact ? 24 : 32 })
        .fill(this.getTaskDifficultyColor(task.difficulty))
        .overlay(
          Image($r(`app.media.${task.icon}`))
            .width(isCompact ? 12 : 16)
            .height(isCompact ? 12 : 16)
            .fillColor(Color.White)
        )

      Column({ space: 4 }) {
        Row() {
          Text(task.name)
            .fontSize(isCompact ? 12 : 14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          if (task.isCompleted) {
            Image($r('app.media.ic_check'))
              .width('16vp')
              .height('16vp')
              .fillColor($r('app.color.success'))
              .margin({ left: 8 })
          }
        }

        Text(task.description)
          .fontSize(isCompact ? 10 : 12)
          .fontColor($r('app.color.text_secondary'))

        if (!task.isCompleted) {
          Row({ space: 8 }) {
            Progress({
              value: task.progress,
              total: task.target,
              type: ProgressType.Linear
            })
              .layoutWeight(1)
              .height('4vp')
              .backgroundColor($r('app.color.surface'))
              .color($r('app.color.primary'))

            Text(`${task.progress}/${task.target}`)
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))
          }
          .width('100%')
        }
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Column({ space: 2 }) {
        Text(`${task.points}`)
          .fontSize(isCompact ? 10 : 12)
          .fontColor($r('app.color.primary'))
          .fontWeight(FontWeight.Bold)

        Text('积分')
          .fontSize(8)
          .fontColor($r('app.color.text_secondary'))
      }
      .alignItems(HorizontalAlign.Center)
    }
    .width('100%')
    .padding(12)
    .backgroundColor(task.isCompleted ? $r('app.color.success_light') : Color.White)
    .borderRadius(8)
    .borderWidth(task.isCompleted ? 1 : 0)
    .borderColor($r('app.color.success'))
  }

  /**
   * 构建排行榜标签
   */
  @Builder
  buildLeaderboardTab() {
    Column({ space: 16 }) {
      // 排行榜类型选择
      Row({ space: 12 }) {
        Button('积分榜')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.primary'))
          .fontColor(Color.White)
          .fontSize(12)
          .layoutWeight(1)

        Button('等级榜')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .fontSize(12)
          .layoutWeight(1)

        Button('成就榜')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .fontSize(12)
          .layoutWeight(1)
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16 })

      // 排行榜列表
      Scroll() {
        Column({ space: 8 }) {
          ForEach(this.leaderboard, (entry: LeaderboardEntry, index: number) => {
            this.buildLeaderboardItem(entry, index);
          })

          if (this.leaderboard.length === 0) {
            Text('排行榜加载中...')
              .fontSize(12)
              .fontColor($r('app.color.text_secondary'))
              .textAlign(TextAlign.Center)
              .width('100%')
              .padding(40)
          }
        }
        .width('100%')
        .padding(16)
      }
      .layoutWeight(1)
      .backgroundColor(Color.White)
      .borderRadius({ topLeft: 16, topRight: 16 })
    }
    .width('100%')
    .layoutWeight(1)
  }

  /**
   * 构建排行榜项
   */
  @Builder
  buildLeaderboardItem(entry: LeaderboardEntry, index: number) {
    Row({ space: 12 }) {
      // 排名
      Stack() {
        Circle({ width: 32, height: 32 })
          .fill(index < 3 ? this.getRankColor(index) : $r('app.color.surface'))

        Text(`${entry.rank}`)
          .fontSize(14)
          .fontColor(index < 3 ? Color.White : $r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
      }

      // 用户信息
      Row({ space: 8 }) {
        if (entry.avatar) {
          Image(entry.avatar)
            .width('24vp')
            .height('24vp')
            .borderRadius(12)
        } else {
          Circle({ width: 24, height: 24 })
            .fill($r('app.color.primary'))
            .overlay(
              Text(entry.username.charAt(0))
                .fontSize(10)
                .fontColor(Color.White)
            )
        }

        Column({ space: 2 }) {
          Text(entry.username)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(`Lv.${entry.level}`)
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
      }
      .layoutWeight(1)

      // 积分和变化
      Column({ space: 2 }) {
        Text(entry.points.toString())
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)

        if (entry.change !== 0) {
          Row({ space: 2 }) {
            Image(entry.change > 0 ? $r('app.media.ic_arrow_up') : $r('app.media.ic_arrow_down'))
              .width('8vp')
              .height('8vp')
              .fillColor(entry.change > 0 ? $r('app.color.success') : $r('app.color.error'))

            Text(Math.abs(entry.change).toString())
              .fontSize(8)
              .fontColor(entry.change > 0 ? $r('app.color.success') : $r('app.color.error'))
          }
        }
      }
      .alignItems(HorizontalAlign.End)
    }
    .width('100%')
    .padding(8)
    .backgroundColor(index < 3 ? $r('app.color.surface') : Color.Transparent)
    .borderRadius(6)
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

      Text('加载中...')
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
   * 加载游戏数据
   */
  private async loadGameData(): Promise<void> {
    try {
      this.isLoading = true;

      this.gameData = this.gameService.getUserGameData();
      this.achievements = this.gameService.getAchievements();
      this.dailyTasks = this.gameService.getDailyTasks();
      this.leaderboard = await this.gameService.getLeaderboard();

      // 检查是否可以签到
      const today = new Date().toDateString();
      this.canCheckIn = this.gameData?.lastCheckIn !== today;

      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load game data: ${error}`);
    }
  }

  /**
   * 执行签到
   */
  private async performCheckIn(): Promise<void> {
    try {
      await this.gameService.dailyCheckIn();
      this.canCheckIn = false;
      
      // 重新加载数据
      await this.loadGameData();

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Daily check-in completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to check in: ${error}`);
    }
  }

  /**
   * 获取成就颜色
   */
  private getAchievementColor(rarity: AchievementRarity): string {
    switch (rarity) {
      case AchievementRarity.COMMON:
        return '#9E9E9E';
      case AchievementRarity.UNCOMMON:
        return '#4CAF50';
      case AchievementRarity.RARE:
        return '#2196F3';
      case AchievementRarity.EPIC:
        return '#9C27B0';
      case AchievementRarity.LEGENDARY:
        return '#FF9800';
      default:
        return '#9E9E9E';
    }
  }

  /**
   * 获取任务难度颜色
   */
  private getTaskDifficultyColor(difficulty: TaskDifficulty): string {
    switch (difficulty) {
      case TaskDifficulty.EASY:
        return '#4CAF50';
      case TaskDifficulty.MEDIUM:
        return '#FF9800';
      case TaskDifficulty.HARD:
        return '#F44336';
      default:
        return '#4CAF50';
    }
  }

  /**
   * 获取排名颜色
   */
  private getRankColor(index: number): string {
    switch (index) {
      case 0:
        return '#FFD700'; // 金色
      case 1:
        return '#C0C0C0'; // 银色
      case 2:
        return '#CD7F32'; // 铜色
      default:
        return '#9E9E9E';
    }
  }

  /**
   * 获取连击名称
   */
  private getStreakName(key: string): string {
    switch (key) {
      case 'check_in':
        return '签到连击';
      case GameAction.SEND_GREETING.toString():
        return '祝福连击';
      case GameAction.ADD_CONTACT.toString():
        return '添加联系人';
      default:
        return key.replace('_', ' ');
    }
  }
}