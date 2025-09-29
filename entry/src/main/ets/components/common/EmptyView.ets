/**
 * 通用空状态视图组件
 * 用于展示无数据或空状态
 */

@Component
export struct EmptyView {
  @Prop message: string = '暂无数据';
  @Prop description: string = '';
  @Prop icon: Resource | null = null;
  @Prop showAction: boolean = false;
  @Prop actionText: string = '刷新';
  @Prop textColorStr: string = '#999999';
  @Prop backgroundColorStr: string = 'transparent';
  
  onAction?: () => void;

  build() {
    Column({ space: 16 }) {
      // 空状态图标
      if (this.icon) {
        Image(this.icon)
          .width('80vp')
          .height('80vp')
          .objectFit(ImageFit.Contain)
          .opacity(0.6)
      } else {
        Image($r('app.media.ic_empty'))
          .width('80vp')
          .height('80vp')
          .objectFit(ImageFit.Contain)
          .opacity(0.6)
      }
      
      // 主要消息
      Text(this.message)
        .fontSize(16)
        .fontColor(this.textColorStr)
        .fontWeight(FontWeight.Medium)
        .textAlign(TextAlign.Center)
      
      // 描述信息
      if (this.description) {
        Text(this.description)
          .fontSize(14)
          .fontColor(this.textColorStr)
          .textAlign(TextAlign.Center)
          .opacity(0.8)
          .margin({ top: -8 })
      }
      
      // 操作按钮
      if (this.showAction) {
        Button(this.actionText)
          .type(ButtonType.Capsule)
          .backgroundColor('#007AFF')
          .fontColor('#ffffff')
          .fontSize(14)
          .width('100vp')
          .height('36vp')
          .margin({ top: 8 })
          .onClick(() => {
            if (this.onAction) {
              this.onAction();
            }
          })
      }
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(this.backgroundColorStr)
    .padding(32)
  }
}

/**
 * 联系人空状态组件
 */
@Component
export struct ContactsEmptyView {
  onAddContact?: () => void;

  build() {
    EmptyView({
      message: '还没有添加联系人',
      description: '快来添加第一个联系人，开始记录美好时光',
      icon: $r('app.media.ic_contacts_empty'),
      showAction: true,
      actionText: '添加联系人',
      onAction: this.onAddContact
    })
  }
}

/**
 * 生日空状态组件
 */
@Component
export struct BirthdaysEmptyView {
  @Prop timeRange: string = '今天';

  build() {
    EmptyView({
      message: `${this.timeRange}没有生日`,
      description: '可以去添加更多联系人，记录他们的生日',
      icon: $r('app.media.ic_birthday_empty')
    })
  }
}

/**
 * 祝福语空状态组件
 */
@Component
export struct GreetingsEmptyView {
  onCreateGreeting?: () => void;

  build() {
    EmptyView({
      message: '还没有祝福语',
      description: '创建专属的祝福语，让每个生日都更有意义',
      icon: $r('app.media.ic_greetings_empty'),
      showAction: true,
      actionText: '创建祝福语',
      onAction: this.onCreateGreeting
    })
  }
}

/**
 * 搜索结果空状态组件
 */
@Component
export struct SearchEmptyView {
  @Prop searchKeyword: string = '';

  build() {
    EmptyView({
      message: '未找到相关结果',
      description: this.searchKeyword ? `没有找到"${this.searchKeyword}"的相关内容` : '请输入搜索关键词',
      icon: $r('app.media.ic_search_empty')
    })
  }
}

/**
 * 网络错误状态组件
 */
@Component
export struct NetworkErrorView {
  onRetry?: () => void;

  build() {
    EmptyView({
      message: '网络连接异常',
      description: '请检查网络设置后重试',
      icon: $r('app.media.ic_network_error'),
      showAction: true,
      actionText: '重试',
      onAction: this.onRetry
    })
  }
}

/**
 * 通用错误状态组件
 */
@Component
export struct ErrorView {
  @Prop title: string = '出错了';
  @Prop message: string = '请稍后重试';
  @Prop showRetry: boolean = true;
  
  onRetry?: () => void;

  build() {
    EmptyView({
      message: this.title,
      description: this.message,
      icon: $r('app.media.ic_error'),
      showAction: this.showRetry,
      actionText: '重试',
      onAction: this.onRetry
    })
  }
}