/**
 * 帖子详情页面
 * 展示帖子详细内容、评论列表、互动功能
 */

import { router } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { 
  CommunityService,
  CommunityPost,
  Comment,
  UserProfile,
  ReportType
} from '../../services/social/CommunityService';
import { LogConstants } from '../../common/constants/AppConstants';

@Entry
@Component
struct PostDetailPage {
  @State private post: CommunityPost | null = null;
  @State private comments: Comment[] = [];
  @State private isLoading: boolean = true;
  @State private showCommentInput: boolean = false;
  @State private newCommentContent: string = '';
  @State private replyToComment: Comment | null = null;
  @State private showReportDialog: boolean = false;
  @State private selectedReportType: ReportType = ReportType.SPAM;
  @State private reportReason: string = '';
  @State private refreshing: boolean = false;

  private communityService = CommunityService.getInstance();
  private postId: string = '';
  private currentUser: UserProfile | null = null;

  // 举报类型选项
  private reportTypes = [
    { type: ReportType.SPAM, label: '垃圾信息', description: '重复、无关或低质量内容' },
    { type: ReportType.INAPPROPRIATE, label: '不当内容', description: '包含不适当的内容' },
    { type: ReportType.HARASSMENT, label: '骚扰行为', description: '针对他人的恶意行为' },
    { type: ReportType.COPYRIGHT, label: '版权侵犯', description: '未经授权使用他人内容' },
    { type: ReportType.FAKE_NEWS, label: '虚假信息', description: '传播不实信息' },
    { type: ReportType.OTHER, label: '其他', description: '其他违规行为' }
  ];

  aboutToAppear() {
    this.loadPageParams();
    this.loadPostDetail();
    this.currentUser = this.communityService.getCurrentUser();
  }

  build() {
    Column() {
      // 标题栏
      this.buildHeader()
      
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (!this.post) {
        this.buildErrorView()
      } else {
        // 内容区域
        this.buildContent()
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor($r('app.color.background_light'))
    .overlay(this.showReportDialog ? this.buildReportDialog() : null, { align: Alignment.Center })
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

      Text('帖子详情')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Medium)
        .layoutWeight(1)
        .textAlign(TextAlign.Center)
        .margin({ left: -44 })

      Button() {
        Image($r('app.media.ic_more'))
          .width('24vp')
          .height('24vp')
          .fillColor($r('app.color.text_primary'))
      }
      .type(ButtonType.Normal)
      .backgroundColor(Color.Transparent)
      .onClick(() => {
        this.showPostMenu();
      })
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
   * 构建内容
   */
  @Builder
  buildContent() {
    if (!this.post) return;

    Column() {
      Refresh({ refreshing: this.refreshing }) {
        Scroll() {
          Column({ space: 0 }) {
            // 帖子内容
            this.buildPostContent(this.post)
            
            // 评论区域
            this.buildCommentsSection()
          }
          .width('100%')
        }
        .layoutWeight(1)
        .scrollable(ScrollDirection.Vertical)
        .scrollBar(BarState.Auto)
      }
      .onRefreshing(() => {
        this.refreshPost();
      })

      // 评论输入栏
      this.buildCommentInputBar()
    }
    .width('100%')
    .height('100%')
  }

  /**
   * 构建帖子内容
   */
  @Builder
  buildPostContent(post: CommunityPost) {
    Column({ space: 16 }) {
      // 用户信息
      Row({ space: 12 }) {
        if (post.author.avatar) {
          Image(post.author.avatar)
            .width('48vp')
            .height('48vp')
            .borderRadius(24)
        } else {
          Circle({ width: 48, height: 48 })
            .fill($r('app.color.primary'))
            .overlay(
              Text(post.author.displayName.charAt(0))
                .fontSize(18)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
            )
        }

        Column({ space: 4 }) {
          Text(post.author.displayName)
            .fontSize(16)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(this.formatPostTime(post.createdAt))
            .fontSize(12)
            .fontColor($r('app.color.text_secondary'))
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        // 关注按钮
        if (post.author.id !== this.currentUser?.id) {
          Button('+ 关注')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .fontSize(12)
            .height('32vp')
            .onClick(() => {
              this.followUser(post.author.id);
            })
        }
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 帖子标题
      if (post.title) {
        Text(post.title)
          .fontSize(20)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Bold)
          .width('100%')
          .lineHeight(28)
      }

      // 帖子内容
      Text(post.content)
        .fontSize(16)
        .fontColor($r('app.color.text_primary'))
        .width('100%')
        .lineHeight(24)

      // 图片
      if (post.images && post.images.length > 0) {
        this.buildImageGrid(post.images)
      }

      // 标签
      if (post.tags.length > 0) {
        Scroll() {
          Row({ space: 8 }) {
            ForEach(post.tags, (tag: string) => {
              Text(`#${tag}`)
                .fontSize(12)
                .fontColor($r('app.color.primary'))
                .padding({ left: 12, right: 12, top: 6, bottom: 6 })
                .backgroundColor($r('app.color.primary_background'))
                .borderRadius(12)
            })
          }
          .padding({ right: 16 })
        }
        .scrollable(ScrollDirection.Horizontal)
        .scrollBar(BarState.Off)
        .width('100%')
      }

      // 统计信息
      Row({ space: 24 }) {
        Text(`${post.views} 浏览`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.likes} 点赞`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.comments} 评论`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))

        Text(`${post.shares} 分享`)
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')

      // 操作栏
      Row({ space: 0 }) {
        // 点赞
        Button() {
          Row({ space: 6 }) {
            Image(post.isLiked ? $r('app.media.ic_heart_filled') : $r('app.media.ic_heart'))
              .width('20vp')
              .height('20vp')
              .fillColor(post.isLiked ? '#FF3030' : $r('app.color.text_secondary'))

            Text(post.likes.toString())
              .fontSize(14)
              .fontColor(post.isLiked ? '#FF3030' : $r('app.color.text_secondary'))
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .layoutWeight(1)
        .onClick(() => {
          this.toggleLike();
        })

        // 评论
        Button() {
          Row({ space: 6 }) {
            Image($r('app.media.ic_comment'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_secondary'))

            Text(post.comments.toString())
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .layoutWeight(1)
        .onClick(() => {
          this.showCommentInput = true;
        })

        // 分享
        Button() {
          Row({ space: 6 }) {
            Image($r('app.media.ic_share'))
              .width('20vp')
              .height('20vp')
              .fillColor($r('app.color.text_secondary'))

            Text(post.shares.toString())
              .fontSize(14)
              .fontColor($r('app.color.text_secondary'))
          }
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .layoutWeight(1)
        .onClick(() => {
          this.sharePost();
        })

        // 收藏
        Button() {
          Image(post.isSaved ? $r('app.media.ic_bookmark_filled') : $r('app.media.ic_bookmark'))
            .width('20vp')
            .height('20vp')
            .fillColor(post.isSaved ? $r('app.color.primary') : $r('app.color.text_secondary'))
        }
        .type(ButtonType.Normal)
        .backgroundColor(Color.Transparent)
        .onClick(() => {
          this.toggleSave();
        })
      }
      .width('100%')
      .height('48vp')
      .alignItems(VerticalAlign.Center)

      Divider()
        .width('100%')
        .height('8vp')
        .color($r('app.color.background_light'))
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
  }

  /**
   * 构建评论区域
   */
  @Builder
  buildCommentsSection() {
    Column({ space: 0 }) {
      // 评论标题
      Row() {
        Text(`评论 (${this.comments.length})`)
          .fontSize(16)
          .fontColor($r('app.color.text_primary'))
          .fontWeight(FontWeight.Medium)

        Blank()

        Text('最新')
          .fontSize(12)
          .fontColor($r('app.color.text_secondary'))
      }
      .width('100%')
      .height('48vp')
      .alignItems(VerticalAlign.Center)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)

      // 评论列表
      if (this.comments.length > 0) {
        ForEach(this.comments, (comment: Comment, index: number) => {
          this.buildCommentItem(comment, index)
        })
      } else {
        this.buildEmptyComments()
      }
    }
    .width('100%')
  }

  /**
   * 构建评论项
   */
  @Builder
  buildCommentItem(comment: Comment, index: number) {
    Column() {
      Row({ space: 12 }) {
        // 头像
        if (comment.author.avatar) {
          Image(comment.author.avatar)
            .width('32vp')
            .height('32vp')
            .borderRadius(16)
        } else {
          Circle({ width: 32, height: 32 })
            .fill($r('app.color.primary'))
            .overlay(
              Text(comment.author.displayName.charAt(0))
                .fontSize(14)
                .fontColor(Color.White)
                .fontWeight(FontWeight.Bold)
            )
        }

        Column({ space: 4 }) {
          // 用户名和时间
          Row({ space: 8 }) {
            Text(comment.author.displayName)
              .fontSize(14)
              .fontColor($r('app.color.text_primary'))
              .fontWeight(FontWeight.Medium)

            Text(this.formatPostTime(comment.createdAt))
              .fontSize(10)
              .fontColor($r('app.color.text_secondary'))

            Blank()
          }
          .width('100%')

          // 评论内容
          Text(comment.content)
            .fontSize(14)
            .fontColor($r('app.color.text_primary'))
            .width('100%')
            .lineHeight(20)

          // 操作栏
          Row({ space: 16 }) {
            Button() {
              Row({ space: 4 }) {
                Image(comment.isLiked ? $r('app.media.ic_heart_filled') : $r('app.media.ic_heart'))
                  .width('14vp')
                  .height('14vp')
                  .fillColor(comment.isLiked ? '#FF3030' : $r('app.color.text_secondary'))

                Text(comment.likes.toString())
                  .fontSize(12)
                  .fontColor(comment.isLiked ? '#FF3030' : $r('app.color.text_secondary'))
              }
            }
            .type(ButtonType.Normal)
            .backgroundColor(Color.Transparent)
            .onClick(() => {
              this.toggleCommentLike(comment);
            })

            Button('回复')
              .type(ButtonType.Normal)
              .backgroundColor(Color.Transparent)
              .fontColor($r('app.color.text_secondary'))
              .fontSize(12)
              .onClick(() => {
                this.replyToComment = comment;
                this.showCommentInput = true;
              })

            Blank()
          }
          .width('100%')
          .height('32vp')
          .alignItems(VerticalAlign.Center)

          // 回复列表
          if (comment.replies && comment.replies.length > 0) {
            Column({ space: 8 }) {
              ForEach(comment.replies, (reply: Comment) => {
                this.buildReplyItem(reply)
              })
            }
            .width('100%')
            .padding({ left: 8, top: 8 })
            .backgroundColor($r('app.color.surface'))
            .borderRadius(8)
          }
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)

      if (index < this.comments.length - 1) {
        Divider()
          .width('100%')
          .height('1vp')
          .color($r('app.color.divider'))
          .margin({ top: 12 })
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
  }

  /**
   * 构建回复项
   */
  @Builder
  buildReplyItem(reply: Comment) {
    Row({ space: 8 }) {
      Circle({ width: 24, height: 24 })
        .fill($r('app.color.primary'))
        .overlay(
          Text(reply.author.displayName.charAt(0))
            .fontSize(10)
            .fontColor(Color.White)
            .fontWeight(FontWeight.Bold)
        )

      Column({ space: 2 }) {
        Row({ space: 4 }) {
          Text(reply.author.displayName)
            .fontSize(12)
            .fontColor($r('app.color.text_primary'))
            .fontWeight(FontWeight.Medium)

          Text(this.formatPostTime(reply.createdAt))
            .fontSize(10)
            .fontColor($r('app.color.text_secondary'))
        }

        Text(reply.content)
          .fontSize(12)
          .fontColor($r('app.color.text_primary'))
          .lineHeight(16)
          .width('100%')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
    }
    .width('100%')
    .alignItems(VerticalAlign.Top)
  }

  /**
   * 构建空评论状态
   */
  @Builder
  buildEmptyComments() {
    Column({ space: 12 }) {
      Image($r('app.media.ic_comment'))
        .width('48vp')
        .height('48vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('暂无评论')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))

      Text('快来发表第一条评论吧！')
        .fontSize(12)
        .fontColor($r('app.color.text_secondary'))
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('120vp')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(Color.White)
  }

  /**
   * 构建评论输入栏
   */
  @Builder
  buildCommentInputBar() {
    if (this.showCommentInput) {
      Column({ space: 8 }) {
        if (this.replyToComment) {
          Row() {
            Text(`回复 @${this.replyToComment.author.displayName}`)
              .fontSize(12)
              .fontColor($r('app.color.primary'))

            Blank()

            Button('取消')
              .type(ButtonType.Normal)
              .backgroundColor(Color.Transparent)
              .fontColor($r('app.color.text_secondary'))
              .fontSize(12)
              .onClick(() => {
                this.replyToComment = null;
                this.showCommentInput = false;
              })
          }
          .width('100%')
          .padding({ left: 16, right: 16 })
        }

        Row({ space: 8 }) {
          TextInput({ 
            placeholder: this.replyToComment ? '写下你的回复...' : '写下你的评论...', 
            text: this.newCommentContent 
          })
            .layoutWeight(1)
            .backgroundColor($r('app.color.surface'))
            .borderRadius(20)
            .maxLines(3)
            .onChange((value: string) => {
              this.newCommentContent = value;
            })

          Button(this.replyToComment ? '回复' : '发布')
            .type(ButtonType.Normal)
            .backgroundColor($r('app.color.primary'))
            .fontColor(Color.White)
            .height('36vp')
            .enabled(this.newCommentContent.trim().length > 0)
            .onClick(() => {
              this.sendComment();
            })
        }
        .width('100%')
        .padding(16)
      }
      .width('100%')
      .backgroundColor(Color.White)
      .shadow({
        radius: 4,
        color: Color.Black,
        offsetX: 0,
        offsetY: -2
      })
    }
  }

  /**
   * 构建图片网格
   */
  @Builder
  buildImageGrid(images: string[]) {
    if (images.length === 1) {
      Image(images[0])
        .width('100%')
        .height('240vp')
        .borderRadius(8)
        .objectFit(ImageFit.Cover)
    } else {
      Grid() {
        ForEach(images.slice(0, 9), (image: string, index: number) => {
          GridItem() {
            Stack() {
              Image(image)
                .width('100%')
                .height('100vp')
                .borderRadius(4)
                .objectFit(ImageFit.Cover)

              if (index === 8 && images.length > 9) {
                Rectangle()
                  .width('100%')
                  .height('100vp')
                  .fill('rgba(0,0,0,0.5)')
                  .borderRadius(4)
                  .overlay(
                    Text(`+${images.length - 9}`)
                      .fontSize(16)
                      .fontColor(Color.White)
                      .fontWeight(FontWeight.Bold)
                  )
              }
            }
          }
        })
      }
      .columnsTemplate('1fr 1fr 1fr')
      .rowsGap(4)
      .columnsGap(4)
      .width('100%')
    }
  }

  /**
   * 构建举报对话框
   */
  @Builder
  buildReportDialog() {
    Column({ space: 20 }) {
      Text('举报内容')
        .fontSize(18)
        .fontColor($r('app.color.text_primary'))
        .fontWeight(FontWeight.Bold)

      Column({ space: 12 }) {
        Text('请选择举报原因:')
          .fontSize(14)
          .fontColor($r('app.color.text_primary'))
          .width('100%')

        ForEach(this.reportTypes, (type) => {
          Row() {
            Radio({ value: type.type, group: 'reportGroup' })
              .checked(this.selectedReportType === type.type)
              .onChange((checked: boolean) => {
                if (checked) {
                  this.selectedReportType = type.type;
                }
              })

            Column({ space: 2 }) {
              Text(type.label)
                .fontSize(14)
                .fontColor($r('app.color.text_primary'))
                .width('100%')

              Text(type.description)
                .fontSize(10)
                .fontColor($r('app.color.text_secondary'))
                .width('100%')
            }
            .alignItems(HorizontalAlign.Start)
            .layoutWeight(1)
            .margin({ left: 8 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
        })

        TextArea({ placeholder: '请详细说明举报原因...', text: this.reportReason })
          .width('100%')
          .height('80vp')
          .backgroundColor($r('app.color.surface'))
          .borderRadius(8)
          .onChange((value: string) => {
            this.reportReason = value;
          })
      }

      Row({ space: 12 }) {
        Button('取消')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.surface'))
          .fontColor($r('app.color.text_primary'))
          .layoutWeight(1)
          .onClick(() => {
            this.showReportDialog = false;
            this.reportReason = '';
          })

        Button('提交举报')
          .type(ButtonType.Normal)
          .backgroundColor($r('app.color.error'))
          .fontColor(Color.White)
          .layoutWeight(1)
          .enabled(this.reportReason.trim().length > 0)
          .onClick(() => {
            this.submitReport();
          })
      }
      .width('100%')
    }
    .width('320vp')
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

      Text('加载中...')
        .fontSize(14)
        .fontColor($r('app.color.text_secondary'))
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  /**
   * 构建错误视图
   */
  @Builder
  buildErrorView() {
    Column({ space: 16 }) {
      Image($r('app.media.ic_error'))
        .width('80vp')
        .height('80vp')
        .fillColor($r('app.color.text_secondary'))
        .opacity(0.5)

      Text('加载失败')
        .fontSize(16)
        .fontColor($r('app.color.text_secondary'))

      Button('重试')
        .type(ButtonType.Normal)
        .backgroundColor($r('app.color.primary'))
        .fontColor(Color.White)
        .onClick(() => {
          this.loadPostDetail();
        })
    }
    .layoutWeight(1)
    .width('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  // 私有方法

  /**
   * 加载页面参数
   */
  private loadPageParams(): void {
    try {
      const params = router.getParams() as Record<string, string | number | boolean>;
      this.postId = params?.['postId'] || '';
      
      if (!this.postId) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Post ID not provided');
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load page params: ${error}`);
    }
  }

  /**
   * 加载帖子详情
   */
  private async loadPostDetail(): Promise<void> {
    try {
      this.isLoading = true;
      
      // TODO: 通过postId获取帖子详情
      // 这里使用模拟数据
      this.post = await this.getMockPost();
      this.comments = await this.communityService.getPostComments(this.postId);
      
      this.isLoading = false;
    } catch (error) {
      this.isLoading = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load post detail: ${error}`);
    }
  }

  /**
   * 刷新帖子
   */
  private async refreshPost(): Promise<void> {
    try {
      this.refreshing = true;
      await this.loadPostDetail();
      this.refreshing = false;
    } catch (error) {
      this.refreshing = false;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to refresh post: ${error}`);
    }
  }

  /**
   * 切换点赞
   */
  private async toggleLike(): Promise<void> {
    try {
      if (!this.post) return;

      if (this.post.isLiked) {
        await this.communityService.unlikePost(this.post.id);
        this.post.likes--;
      } else {
        await this.communityService.likePost(this.post.id);
        this.post.likes++;
      }
      this.post.isLiked = !this.post.isLiked;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle like: ${error}`);
    }
  }

  /**
   * 切换收藏
   */
  private async toggleSave(): Promise<void> {
    try {
      if (!this.post) return;

      await this.communityService.savePost(this.post.id);
      this.post.isSaved = !this.post.isSaved;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle save: ${error}`);
    }
  }

  /**
   * 分享帖子
   */
  private async sharePost(): Promise<void> {
    try {
      if (!this.post) return;

      await this.communityService.sharePost(this.post.id);
      this.post.shares++;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to share post: ${error}`);
    }
  }

  /**
   * 发送评论
   */
  private async sendComment(): Promise<void> {
    try {
      if (!this.post || !this.newCommentContent.trim()) return;

      const comment = await this.communityService.commentPost(
        this.post.id, 
        this.newCommentContent.trim(),
        this.replyToComment?.id
      );

      if (comment) {
        if (this.replyToComment) {
          // 添加到回复列表
          if (!this.replyToComment.replies) {
            this.replyToComment.replies = [];
          }
          this.replyToComment.replies.push(comment);
        } else {
          // 添加到主评论列表
          this.comments.unshift(comment);
        }

        this.post.comments++;
        this.newCommentContent = '';
        this.replyToComment = null;
        this.showCommentInput = false;
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to send comment: ${error}`);
    }
  }

  /**
   * 切换评论点赞
   */
  private async toggleCommentLike(comment: Comment): Promise<void> {
    try {
      // TODO: 实现评论点赞API调用
      comment.isLiked = !comment.isLiked;
      comment.likes += comment.isLiked ? 1 : -1;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to toggle comment like: ${error}`);
    }
  }

  /**
   * 关注用户
   */
  private async followUser(userId: string): Promise<void> {
    try {
      await this.communityService.followUser(userId);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `User followed: ${userId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to follow user: ${error}`);
    }
  }

  /**
   * 显示帖子菜单
   */
  private showPostMenu(): void {
    // TODO: 显示帖子操作菜单（举报、分享等）
    this.showReportDialog = true;
  }

  /**
   * 提交举报
   */
  private async submitReport(): Promise<void> {
    try {
      if (!this.post || !this.reportReason.trim()) return;

      await this.communityService.reportContent(
        'post',
        this.post.id,
        this.selectedReportType,
        this.reportReason.trim()
      );

      this.showReportDialog = false;
      this.reportReason = '';
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Report submitted');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to submit report: ${error}`);
    }
  }

  /**
   * 获取模拟帖子数据
   */
  private async getMockPost(): Promise<CommunityPost> {
    const mockUser = this.communityService.getCurrentUser() || {
      id: 'user_1',
      username: 'test_user',
      displayName: '测试用户',
      joinDate: new Date().toISOString(),
      level: 1,
      points: 0,
      badges: [],
      isVerified: false,
      isOnline: true,
      lastActive: new Date().toISOString(),
      statistics: {
        totalPosts: 0,
        totalLikes: 0,
        totalComments: 0,
        totalShares: 0,
        totalFollowers: 0,
        totalFollowing: 0,
        totalBirthdays: 0,
        joinDays: 0
      },
      preferences: {
        isPublic: true,
        allowMessages: true,
        allowNotifications: true,
        showBirthdays: true,
        showLocation: false,
        language: 'zh-CN'
      }
    };

    return {
      id: this.postId || 'post_1',
      authorId: mockUser.id,
      author: mockUser,
      type: 'birthday_wish' as any,
      title: '今天是妈妈的生日！',
      content: `今天是我妈妈的65岁生日，为她准备了一份特别的惊喜。从小到大，妈妈总是默默地为我们付出，从来不求回报。今天看到她收到生日礼物时开心的笑容，我觉得所有的努力都是值得的。

生日快乐，我最爱的妈妈！愿你身体健康，天天开心！感谢你给予我生命，教会我做人的道理。你是世界上最好的妈妈！

#妈妈生日 #感恩 #家人 #生日祝福`,
      images: ['birthday_cake.jpg', 'family_photo.jpg'],
      tags: ['妈妈生日', '感恩', '家人', '生日祝福'],
      status: 'published' as any,
      createdAt: new Date(Date.now() - 2 * 60 * 60 * 1000).toISOString(),
      updatedAt: new Date(Date.now() - 2 * 60 * 60 * 1000).toISOString(),
      likes: 234,
      comments: 56,
      shares: 12,
      views: 1589,
      isLiked: false,
      isSaved: false,
      isReported: false,
      metadata: {}
    };
  }

  /**
   * 格式化帖子时间
   */
  private formatPostTime(timestamp: string): string {
    try {
      const now = new Date();
      const postTime = new Date(timestamp);
      const diff = now.getTime() - postTime.getTime();
      
      const minutes = Math.floor(diff / (1000 * 60));
      const hours = Math.floor(diff / (1000 * 60 * 60));
      const days = Math.floor(diff / (1000 * 60 * 60 * 24));

      if (minutes < 1) return '刚刚';
      if (minutes < 60) return `${minutes}分钟前`;
      if (hours < 24) return `${hours}小时前`;
      if (days < 7) return `${days}天前`;
      
      return `${postTime.getMonth() + 1}月${postTime.getDate()}日`;
    } catch {
      return '';
    }
  }
}