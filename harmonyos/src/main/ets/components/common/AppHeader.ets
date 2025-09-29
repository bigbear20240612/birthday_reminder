/**
 * 通用应用头部组件
 * 提供统一的页面标题栏样式
 */

import { appRouter } from '../../common/router/AppRouter';

@Component
export struct AppHeader {
  @Prop title: string = '';
  @Prop showBack: boolean = true;
  @Prop showAction: boolean = false;
  @Prop actionText: string = '';
  @Prop actionIcon: Resource | null = null;
  @Prop backgroundColor: string = '#ffffff';
  @Prop textColor: string = '#333333';
  @Prop elevation: boolean = true;
  
  // 回调函数
  onBack?: () => void;
  onAction?: () => void;

  build() {
    Row() {
      // 左侧返回按钮
      if (this.showBack) {
        Row({ space: 8 }) {
          Image($r('app.media.ic_back'))
            .width(24)
            .height(24)
            .objectFit(ImageFit.Contain)
            .fillColor(this.textColor)
          
          Text('返回')
            .fontSize(16)
            .fontColor(this.textColor)
        }
        .padding({ left: 4, right: 4, top: 8, bottom: 8 })
        .borderRadius(8)
        .onClick(() => {
          if (this.onBack) {
            this.onBack();
          } else {
            appRouter.back();
          }
        })
      } else {
        // 占位空间
        Row().width(60)
      }
      
      // 中间标题
      Text(this.title)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor(this.textColor)
        .textAlign(TextAlign.Center)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
        .layoutWeight(1)
        .margin({ left: 16, right: 16 })
      
      // 右侧操作按钮
      if (this.showAction) {
        Row({ space: 8 }) {
          if (this.actionIcon) {
            Image(this.actionIcon)
              .width(24)
              .height(24)
              .objectFit(ImageFit.Contain)
              .fillColor(this.textColor)
          }
          
          if (this.actionText) {
            Text(this.actionText)
              .fontSize(16)
              .fontColor(this.textColor)
          }
        }
        .padding({ left: 4, right: 4, top: 8, bottom: 8 })
        .borderRadius(8)
        .onClick(() => {
          if (this.onAction) {
            this.onAction();
          }
        })
      } else {
        // 占位空间
        Row().width(60)
      }
    }
    .width('100%')
    .height(56)
    .padding({ left: 16, right: 16 })
    .backgroundColor(this.backgroundColor)
    .justifyContent(FlexAlign.SpaceBetween)
    .alignItems(VerticalAlign.Center)
    .shadow(this.elevation ? {
      radius: 4,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    } : null)
  }
}