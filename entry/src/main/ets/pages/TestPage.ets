/**
 * 农历系统测试页面
 * 用于验证简化版农历计算功能
 */
import { SimpleLunarCalendar } from '../common/utils/SimpleLunarCalendar';

@Entry
@Component
struct TestPage {
  @State testResults: string = '';

  aboutToAppear() {
    this.runLunarTest();
  }

  private runLunarTest(): void {
    try {
      // 定义测试用例接口
      interface TestCase {
        year: number;
        month: number;
        day: number;
        desc: string;
      }
      
      // 测试关键日期
      const testCases: TestCase[] = [
        { year: 2025, month: 1, day: 29, desc: '春节测试' },
        { year: 2025, month: 2, day: 27, desc: '正月三十测试' },
        { year: 2025, month: 2, day: 28, desc: '二月初一测试' },
        { year: 2025, month: 9, day: 10, desc: '七月十九测试' }
      ];

      let results = '🎯 农历计算系统测试:\n\n';
      let passCount = 0;
      
      for (const testCase of testCases) {
        const lunarResult = SimpleLunarCalendar.solarToLunar(testCase.year, testCase.month, testCase.day);
        if (lunarResult) {
          const display = SimpleLunarCalendar.formatLunarDate(lunarResult);
          results += `${testCase.year}-${testCase.month.toString().padStart(2, '0')}-${testCase.day.toString().padStart(2, '0')}\n`;
          results += `农历: ${display}\n`;
          results += `详细: ${lunarResult.monthName}${lunarResult.dayName}\n`;
          results += `${testCase.desc}: ✅ 成功\n\n`;
          passCount++;
        } else {
          results += `${testCase.year}-${testCase.month.toString().padStart(2, '0')}-${testCase.day.toString().padStart(2, '0')}\n`;
          results += `${testCase.desc}: ❌ 失败\n\n`;
        }
      }

      results += `📊 测试总结: ${passCount}/${testCases.length} 通过\n`;
      results += `成功率: ${((passCount / testCases.length) * 100).toFixed(1)}%`;
      
      this.testResults = results;
    } catch (error) {
      this.testResults = `测试出现错误: ${error.message}`;
    }
  }

  build() {
    Column() {
      Row() {
        Text('农历系统测试')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .margin({ bottom: 20 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)

      Scroll() {
        Text(this.testResults)
          .fontSize(14)
          .fontFamily('monospace')
          .textAlign(TextAlign.Start)
          .width('100%')
          .padding(16)
          .backgroundColor('#f5f5f5')
          .borderRadius(8)
      }
      .layoutWeight(1)
      .width('100%')

      Button('重新测试')
        .width('80%')
        .margin({ top: 20 })
        .onClick(() => {
          this.runLunarTest();
        })
    }
    .width('100%')
    .height('100%')
    .padding(16)
    .backgroundColor('#ffffff')
  }
}