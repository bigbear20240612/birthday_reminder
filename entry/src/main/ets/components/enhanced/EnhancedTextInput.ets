/**
 * 改进的文本输入组件
 * 支持多种状态、验证和交互效果
 */

import { DesignSystem } from '../../common/design/DesignSystem';

export interface TextInputProps {
  placeholder?: string;
  value?: string;
  label?: string;
  helperText?: string;
  errorText?: string;
  maxLength?: number;
  type?: 'text' | 'password' | 'email' | 'number';
  disabled?: boolean;
  required?: boolean;
  multiline?: boolean;
  rows?: number;
  prefix?: string;
  suffix?: string;
  onValueChange?: (value: string) => void;
  onFocus?: () => void;
  onBlur?: () => void;
}

@Component
export struct EnhancedTextInput {
  private placeholder: string = '';
  @State private value: string = '';
  private label?: string;
  private helperText?: string;
  private errorText?: string;
  private maxLength?: number;
  private type: 'text' | 'password' | 'email' | 'number' = 'text';
  private disabled: boolean = false;
  private required: boolean = false;
  private multiline: boolean = false;
  private rows: number = 1;
  private prefix?: string;
  private suffix?: string;
  private onValueChangeCallback?: (value: string) => void;
  private onFocusCallback?: () => void;
  private onBlurCallback?: () => void;

  @State private isFocused: boolean = false;
  @State private isHovered: boolean = false;
  @State private showPassword: boolean = false;

  build() {
    Column({ space: DesignSystem.SPACING.xs }) {
      // 标签
      if (this.label) {
        this.buildLabel()
      }

      // 输入框容器
      this.buildInputContainer()

      // 帮助文本或错误文本
      if (this.errorText || this.helperText) {
        this.buildHelperText()
      }
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
  }

  @Builder
  private buildLabel() {
    Row() {
      Text(this.label)
        .fontSize(DesignSystem.TYPOGRAPHY.labelMedium.fontSize)
        .fontWeight(DesignSystem.TYPOGRAPHY.labelMedium.fontWeight)
        .fontColor(this.getLabelColor())

      if (this.required) {
        Text(' *')
          .fontSize(DesignSystem.TYPOGRAPHY.labelMedium.fontSize)
          .fontColor(DesignSystem.COLORS.error)
      }
    }
    .margin({ bottom: DesignSystem.SPACING.xs })
  }

  @Builder
  private buildInputContainer() {
    Row() {
      // 前缀
      if (this.prefix) {
        Text(this.prefix)
          .fontSize(DesignSystem.TYPOGRAPHY.bodyMedium.fontSize)
          .fontColor(DesignSystem.COLORS.onSurfaceVariant)
          .margin({ right: DesignSystem.SPACING.sm })
      }

      // 输入框
      if (this.multiline) {
        TextArea({
          placeholder: this.placeholder,
          text: $$this.value
        })
          .fontSize(DesignSystem.TYPOGRAPHY.bodyMedium.fontSize)
          .fontColor(this.getTextColor())
          .backgroundColor('transparent')
          .border({ width: 0 })
          .padding(0)
          .placeholderColor(DesignSystem.COLORS.onSurfaceVariant)
          .maxLength(this.maxLength)
          .enabled(!this.disabled)
          .layoutWeight(1)
          .onFocus(() => this.handleFocus())
          .onBlur(() => this.handleBlur())
          .onChange((value) => this.handleValueChange(value))
      } else {
        TextInput({
          placeholder: this.placeholder,
          text: $$this.value
        })
          .fontSize(DesignSystem.TYPOGRAPHY.bodyMedium.fontSize)
          .fontColor(this.getTextColor())
          .backgroundColor('transparent')
          .border({ width: 0 })
          .padding(0)
          .placeholderColor(DesignSystem.COLORS.onSurfaceVariant)
          .type(this.getInputType())
          .maxLength(this.maxLength)
          .enabled(!this.disabled)
          .layoutWeight(1)
          .onFocus(() => this.handleFocus())
          .onBlur(() => this.handleBlur())
          .onChange((value) => this.handleValueChange(value))
      }

      // 密码显示切换按钮
      if (this.type === 'password') {
        this.buildPasswordToggle()
      }

      // 后缀
      if (this.suffix) {
        Text(this.suffix)
          .fontSize(DesignSystem.TYPOGRAPHY.bodyMedium.fontSize)
          .fontColor(DesignSystem.COLORS.onSurfaceVariant)
          .margin({ left: DesignSystem.SPACING.sm })
      }

      // 字符计数
      if (this.maxLength && this.value.length > 0) {
        this.buildCharacterCount()
      }
    }
    .width('100%')
    .height(this.getInputHeight())
    .padding(this.getInputPadding())
    .backgroundColor(this.getBackgroundColor())
    .borderRadius(DesignSystem.RADIUS.medium)
    .border(this.getBorder())
    .onHover((isHover) => {
      if (!this.disabled) {
        this.isHovered = isHover;
      }
    })
    .animation({
      duration: DesignSystem.ANIMATIONS.duration.short,
      curve: DesignSystem.ANIMATIONS.curve.standard
    })
  }

  @Builder
  private buildPasswordToggle() {
    Text(this.showPassword ? '🙈' : '👁️')
      .fontSize(16)
      .margin({ left: DesignSystem.SPACING.sm })
      .onClick(() => {
        this.showPassword = !this.showPassword;
      })
  }

  @Builder
  private buildCharacterCount() {
    Text(`${this.value.length}/${this.maxLength}`)
      .fontSize(DesignSystem.TYPOGRAPHY.labelSmall.fontSize)
      .fontColor(this.getCharacterCountColor())
      .margin({ left: DesignSystem.SPACING.sm })
  }

  @Builder
  private buildHelperText() {
    Text(this.errorText || this.helperText || '')
      .fontSize(DesignSystem.TYPOGRAPHY.labelSmall.fontSize)
      .fontColor(this.getHelperTextColor())
      .margin({ top: DesignSystem.SPACING.xs })
  }

  private getInputHeight(): number {
    if (this.multiline) {
      return DesignSystem.SIZES.input.medium.height * (this.rows || 1);
    }
    return DesignSystem.SIZES.input.medium.height;
  }

  private getInputPadding(): Padding {
    return {
      left: DesignSystem.SIZES.input.medium.paddingHorizontal,
      right: DesignSystem.SIZES.input.medium.paddingHorizontal,
      top: DesignSystem.SPACING.sm,
      bottom: DesignSystem.SPACING.sm
    };
  }

  private getInputType(): InputType {
    if (this.type === 'password' && !this.showPassword) {
      return InputType.Password;
    } else if (this.type === 'email') {
      return InputType.Email;
    } else if (this.type === 'number') {
      return InputType.Number;
    }
    return InputType.Normal;
  }

  private getBackgroundColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.surfaceVariant;
    }

    if (this.errorText) {
      return DesignSystem.withOpacity(DesignSystem.COLORS.error, 0.04);
    }

    if (this.isFocused) {
      return DesignSystem.withOpacity(DesignSystem.COLORS.primary, 0.04);
    }

    if (this.isHovered) {
      return DesignSystem.withOpacity(DesignSystem.COLORS.onSurface, 0.04);
    }

    return DesignSystem.COLORS.surfaceVariant;
  }

  private getBorder(): BorderOptions {
    let color: string;
    let width: number = 1;

    if (this.disabled) {
      color = DesignSystem.COLORS.outline;
    } else if (this.errorText) {
      color = DesignSystem.COLORS.error;
      width = 2;
    } else if (this.isFocused) {
      color = DesignSystem.COLORS.primary;
      width = 2;
    } else {
      color = DesignSystem.COLORS.outline;
    }

    return {
      width,
      color,
      style: BorderStyle.Solid
    };
  }

  private getTextColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.disabledText;
    }
    return DesignSystem.COLORS.onSurface;
  }

  private getLabelColor(): string {
    if (this.disabled) {
      return DesignSystem.COLORS.disabledText;
    } else if (this.errorText) {
      return DesignSystem.COLORS.error;
    } else if (this.isFocused) {
      return DesignSystem.COLORS.primary;
    }
    return DesignSystem.COLORS.onSurfaceVariant;
  }

  private getHelperTextColor(): string {
    if (this.errorText) {
      return DesignSystem.COLORS.error;
    }
    return DesignSystem.COLORS.onSurfaceVariant;
  }

  private getCharacterCountColor(): string {
    if (this.maxLength && this.value.length >= this.maxLength) {
      return DesignSystem.COLORS.error;
    } else if (this.maxLength && this.value.length >= this.maxLength * 0.8) {
      return DesignSystem.COLORS.warning;
    }
    return DesignSystem.COLORS.onSurfaceVariant;
  }

  private handleFocus(): void {
    this.isFocused = true;
    if (this.onFocusCallback) {
      this.onFocusCallback();
    }
  }

  private handleBlur(): void {
    this.isFocused = false;
    if (this.onBlurCallback) {
      this.onBlurCallback();
    }
  }

  private handleValueChange(value: string): void {
    this.value = value;
    if (this.onValueChangeCallback) {
      this.onValueChangeCallback(value);
    }
  }

  // 链式调用方法
  placeholder(value: string): EnhancedTextInput {
    this.placeholder = value;
    return this;
  }

  setValue(value: string): EnhancedTextInput {
    this.value = value;
    return this;
  }

  label(value: string): EnhancedTextInput {
    this.label = value;
    return this;
  }

  helperText(value: string): EnhancedTextInput {
    this.helperText = value;
    return this;
  }

  errorText(value: string): EnhancedTextInput {
    this.errorText = value;
    return this;
  }

  maxLength(value: number): EnhancedTextInput {
    this.maxLength = value;
    return this;
  }

  type(value: 'text' | 'password' | 'email' | 'number'): EnhancedTextInput {
    this.type = value;
    return this;
  }

  disabled(value: boolean): EnhancedTextInput {
    this.disabled = value;
    return this;
  }

  required(value: boolean): EnhancedTextInput {
    this.required = value;
    return this;
  }

  multiline(value: boolean): EnhancedTextInput {
    this.multiline = value;
    return this;
  }

  rows(value: number): EnhancedTextInput {
    this.rows = value;
    return this;
  }

  prefix(value: string): EnhancedTextInput {
    this.prefix = value;
    return this;
  }

  suffix(value: string): EnhancedTextInput {
    this.suffix = value;
    return this;
  }

  onValueChange(callback: (value: string) => void): EnhancedTextInput {
    this.onValueChangeCallback = callback;
    return this;
  }

  onFocus(callback: () => void): EnhancedTextInput {
    this.onFocusCallback = callback;
    return this;
  }

  onBlur(callback: () => void): EnhancedTextInput {
    this.onBlurCallback = callback;
    return this;
  }
}