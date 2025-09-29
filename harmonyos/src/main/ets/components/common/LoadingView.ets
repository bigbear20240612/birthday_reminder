/**
 * 通用加载视图组件
 * 提供统一的加载状态展示
 */

@Component
export struct LoadingView {
  @Prop message: string = '加载中...';
  @Prop size: number = 32;
  @Prop textColor: string = '#666666';
  @Prop backgroundColor: string = 'transparent';
  @Prop showBackground: boolean = false;

  build() {
    Column({ space: 16 }) {
      // 加载动画
      LoadingProgress()
        .width(this.size)
        .height(this.size)
        .color('#007AFF')
      
      // 加载文字
      Text(this.message)
        .fontSize(14)
        .fontColor(this.textColor)
        .textAlign(TextAlign.Center)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.showBackground ? this.backgroundColor : 'transparent')
  }
}

/**
 * 页面级加载视图
 */
@Component
export struct PageLoadingView {
  @Prop message: string = '页面加载中...';

  build() {
    Column() {
      LoadingView({ 
        message: this.message,
        size: 48,
        showBackground: true,
        backgroundColor: '#f5f5f5'
      })
    }
    .width('100%')
    .height('100%')
  }
}

/**
 * 列表加载更多组件
 */
@Component
export struct ListLoadingMore {
  @Prop loading: boolean = false;
  @Prop hasMore: boolean = true;
  @Prop loadingText: string = '加载更多...';
  @Prop noMoreText: string = '没有更多数据';

  build() {
    Row({ space: 12 }) {
      if (this.loading && this.hasMore) {
        LoadingProgress()
          .width(16)
          .height(16)
          .color('#007AFF')
        
        Text(this.loadingText)
          .fontSize(14)
          .fontColor('#666666')
      } else if (!this.hasMore) {
        Text(this.noMoreText)
          .fontSize(14)
          .fontColor('#999999')
      }
    }
    .width('100%')
    .height(48)
    .justifyContent(FlexAlign.Center)
    .alignItems(VerticalAlign.Center)
  }
}

/**
 * 按钮加载状态组件
 */
@Component
export struct LoadingButton {
  @Prop text: string = '确定';
  @Prop loadingText: string = '处理中...';
  @Prop loading: boolean = false;
  @Prop disabled: boolean = false;
  @Prop type: ButtonType = ButtonType.Capsule;
  @Prop backgroundColor: string = '#007AFF';
  @Prop fontColor: string = '#ffffff';
  @Prop width: number | string = '100%';
  @Prop height: number = 44;
  
  onButtonClick?: () => void;

  build() {
    Button({ type: this.type }) {
      Row({ space: 8 }) {
        if (this.loading) {
          LoadingProgress()
            .width(16)
            .height(16)
            .color(this.fontColor)
        }
        
        Text(this.loading ? this.loadingText : this.text)
          .fontSize(16)
          .fontColor(this.fontColor)
      }
    }
    .width(this.width)
    .height(this.height)
    .backgroundColor(this.disabled || this.loading ? '#cccccc' : this.backgroundColor)
    .enabled(!this.disabled && !this.loading)
    .onClick(() => {
      if (!this.loading && !this.disabled && this.onButtonClick) {
        this.onButtonClick();
      }
    })
  }
}