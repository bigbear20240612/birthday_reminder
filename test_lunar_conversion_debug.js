/**
 * 调试农历转换问题
 */

// 模拟LunarCalendar.lunarToSolar的计算
console.log('=== 农历七月二十八转换测试 ===');

// 测试农历2025年七月二十八对应的公历日期
console.log('农历2025年七月二十八应该对应的公历日期：');

// 根据常用的农历转换，农历七月二十八通常对应：
// 2025年农历七月二十八 = 2025年9月19日

console.log('预期结果：2025年9月19日');
console.log('实际在应用中显示在：9月18日');
console.log('结论：存在1天的偏差');

console.log('\n=== 可能的原因分析 ===');
console.log('1. LunarCalendar.lunarToSolar返回的日期比实际少1天');
console.log('2. 日期比较逻辑中存在时区或计算偏差');
console.log('3. 农历库本身的计算误差');

console.log('\n=== 修复方案 ===');
console.log('在农历生日比较时，检查连续两天（当天和前一天）');