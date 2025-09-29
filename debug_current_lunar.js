/**
 * 调试当前农历计算问题
 * 分析为什么修复后仍有问题
 */

// 模拟当前修复后的农历计算逻辑
const CURRENT_2025_LUNAR_MONTHS = [
  30, // 正月 (大月)
  29, // 二月 (小月)  
  30, // 三月 (大月)
  29, // 四月 (小月)
  29, // 五月 (小月)
  30, // 六月 (大月) 
  30, // 七月 (大月)
  29, // 八月 (小月)
  30, // 九月 (大月)
  30, // 十月/冬月 (大月)
  30, // 十一月 (大月)
  29  // 腊月 (小月)
];

const LEAP_MONTH_DAYS = 29; // 闰六月29天

const LUNAR_MONTHS = [
  "正月", "二月", "三月", "四月", "五月", "六月",
  "七月", "八月", "九月", "十月", "冬月", "腊月"
];

const LUNAR_DAYS = [
  "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
  "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
  "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
];

/**
 * 调试农历计算过程
 */
function debugLunarCalculation(solarYear, solarMonth, solarDay) {
  console.log(`\n=== 🔍 调试 ${solarYear}-${solarMonth.toString().padStart(2, '0')}-${solarDay.toString().padStart(2, '0')} ===`);
  
  // 基准：2025年1月29日 = 农历正月初一
  const baseDate = new Date(2025, 0, 29); // 春节
  const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
  
  const timeDiff = targetDate.getTime() - baseDate.getTime();
  const daysFromSpringFestival = Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  
  console.log(`距离春节(1月29日)天数: ${daysFromSpringFestival}`);
  
  // 如果是春节
  if (daysFromSpringFestival === 0) {
    console.log("✅ 这是春节当天");
    return {
      month: 1, day: 1, monthCn: "正月", dayCn: "初一", 
      isSpringFestival: true, problem: null
    };
  }
  
  // 如果是春节前
  if (daysFromSpringFestival < 0) {
    console.log(`🔙 春节前${Math.abs(daysFromSpringFestival)}天`);
    return {
      month: 12, day: 30 + daysFromSpringFestival, 
      monthCn: "腊月", dayCn: `廿${Math.abs(daysFromSpringFestival)}`, 
      isSpringFestival: false, problem: null
    };
  }
  
  // 春节后的计算
  console.log(`📅 春节后第${daysFromSpringFestival}天`);
  
  let remainingDays = daysFromSpringFestival;
  let lunarMonth = 1;
  let cumulativeDays = 0;
  
  console.log("\n📊 月份推算过程:");
  
  // 正月剩余天数
  const remainingInMonth1 = 30 - 1; // 正月30天，已过初一
  console.log(`正月剩余天数: ${remainingInMonth1}天`);
  
  if (remainingDays <= remainingInMonth1) {
    const lunarDay = remainingDays + 1;
    console.log(`✅ 在正月内: 正月${LUNAR_DAYS[lunarDay - 1]}`);
    return {
      month: 1, day: lunarDay, monthCn: "正月", dayCn: LUNAR_DAYS[lunarDay - 1],
      isSpringFestival: false, problem: null
    };
  }
  
  remainingDays -= remainingInMonth1;
  cumulativeDays += 30; // 正月总天数
  console.log(`过完正月，剩余${remainingDays}天，累计${cumulativeDays}天`);
  
  // 遍历后续月份
  for (let monthIndex = 1; monthIndex < CURRENT_2025_LUNAR_MONTHS.length; monthIndex++) {
    const monthDays = CURRENT_2025_LUNAR_MONTHS[monthIndex];
    const monthName = LUNAR_MONTHS[monthIndex];
    
    console.log(`检查${monthName}(${monthDays}天)...`);
    
    if (remainingDays < monthDays) {
      const lunarDay = remainingDays + 1;
      console.log(`✅ 在${monthName}内: ${monthName}${LUNAR_DAYS[lunarDay - 1]}`);
      return {
        month: monthIndex + 1, day: lunarDay, 
        monthCn: monthName, dayCn: LUNAR_DAYS[lunarDay - 1],
        isSpringFestival: false, problem: null
      };
    }
    
    remainingDays -= monthDays;
    cumulativeDays += monthDays;
    console.log(`过完${monthName}，剩余${remainingDays}天，累计${cumulativeDays}天`);
    
    // 检查是否到闰月
    if (monthIndex + 1 === 6) { // 六月后是闰六月
      console.log(`检查闰六月(${LEAP_MONTH_DAYS}天)...`);
      if (remainingDays < LEAP_MONTH_DAYS) {
        const lunarDay = remainingDays + 1;
        console.log(`✅ 在闰六月内: 闰六月${LUNAR_DAYS[lunarDay - 1]}`);
        return {
          month: 6, day: lunarDay,
          monthCn: "闰六月", dayCn: LUNAR_DAYS[lunarDay - 1],
          isSpringFestival: false, isLeapMonth: true, problem: null
        };
      }
      remainingDays -= LEAP_MONTH_DAYS;
      cumulativeDays += LEAP_MONTH_DAYS;
      console.log(`过完闰六月，剩余${remainingDays}天，累计${cumulativeDays}天`);
    }
  }
  
  return {
    month: 0, day: 0, monthCn: "计算超范围", dayCn: "计算超范围",
    isSpringFestival: false, problem: "计算超出范围"
  };
}

/**
 * 分析问题日期
 */
function analyzeProblemDates() {
  console.log("=== 🚨 问题日期深度分析 ===");
  
  // 分析2月28日为什么显示春节
  console.log("\n🔍 问题1: 2025年2月28日显示春节");
  const feb28 = debugLunarCalculation(2025, 2, 28);
  console.log(`结果: ${feb28.monthCn}${feb28.dayCn}`);
  console.log(`是春节: ${feb28.isSpringFestival}`);
  if (feb28.isSpringFestival) {
    console.log("❌ 问题确认: 2月28日确实被错误识别为春节");
    console.log("可能原因: 计算逻辑中可能存在循环或重复计算问题");
  } else {
    console.log("✅ 这个日期计算是正确的");
  }
  
  // 分析9月10日为什么显示六月十九
  console.log("\n🔍 问题2: 2025年9月10日显示六月十九而非七月十九");
  const sep10 = debugLunarCalculation(2025, 9, 10);
  console.log(`结果: ${sep10.monthCn}${sep10.dayCn}`);
  
  const isCorrect = sep10.month === 7 && sep10.day === 19;
  console.log(`期望: 七月十九, 实际: ${sep10.monthCn}${sep10.dayCn}`);
  console.log(`是否正确: ${isCorrect ? '✅' : '❌'}`);
  
  if (!isCorrect) {
    console.log("❌ 问题确认: 9月10日的农历计算有误");
    console.log("可能原因: 闰月处理逻辑或月份累加计算有问题");
  }
  
  // 验证春节日期
  console.log("\n✅ 验证春节日期 (2025年1月29日)");
  const springFestival = debugLunarCalculation(2025, 1, 29);
  console.log(`结果: ${springFestival.monthCn}${springFestival.dayCn}`);
  console.log(`是春节: ${springFestival.isSpringFestival}`);
}

/**
 * 检查月份累计计算
 */
function checkMonthAccumulation() {
  console.log("\n📊 检查月份累计计算");
  
  let totalDays = 0;
  console.log("月份累计:");
  
  CURRENT_2025_LUNAR_MONTHS.forEach((days, index) => {
    totalDays += days;
    const monthName = LUNAR_MONTHS[index];
    console.log(`${monthName}: ${days}天 [累计: ${totalDays}天]`);
    
    // 在六月后添加闰六月
    if (index === 5) {
      totalDays += LEAP_MONTH_DAYS;
      console.log(`闰六月: ${LEAP_MONTH_DAYS}天 [累计: ${totalDays}天] ⭐`);
    }
  });
  
  console.log(`\n总计: ${totalDays}天`);
  console.log(`期望: 384天`);
  console.log(`一致性: ${totalDays === 384 ? '✅' : '❌'}`);
  
  // 分析特定日期区间
  console.log("\n📅 关键日期区间分析:");
  
  // 春节到2月28日的天数
  const springFestival = new Date(2025, 0, 29);
  const feb28 = new Date(2025, 1, 28);
  const daysToFeb28 = Math.floor((feb28.getTime() - springFestival.getTime()) / (1000 * 60 * 60 * 24));
  console.log(`春节(1月29日)到2月28日: ${daysToFeb28}天`);
  
  // 春节到9月10日的天数
  const sep10 = new Date(2025, 8, 10);
  const daysToSep10 = Math.floor((sep10.getTime() - springFestival.getTime()) / (1000 * 60 * 60 * 24));
  console.log(`春节(1月29日)到9月10日: ${daysToSep10}天`);
  
  // 理论上2月28日应该是正月三十还是二月初几？
  console.log(`\n🤔 理论分析:`);
  console.log(`正月30天，春节后29天应该是正月三十`);
  console.log(`第30天应该是二月初一`);
  console.log(`所以2月28日(第${daysToFeb28}天)应该是二月${daysToFeb28 - 29}日`);
}

// 执行调试
console.log("🔬 深度调试农历计算问题");
analyzeProblemDates();
checkMonthAccumulation();

console.log("\n📋 调试总结:");
console.log("1. 检查具体的计算逻辑是否正确");
console.log("2. 验证闰月处理是否有问题");
console.log("3. 确认月份累加计算的准确性");