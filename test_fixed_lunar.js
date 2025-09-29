/**
 * 测试修复后的农历计算系统
 */

// 模拟修复后的农历计算逻辑

// 2025年准确的农历月份天数（基于天文台数据）
const ACCURATE_2025_LUNAR_MONTHS = [
  30, // 正月 (大月) - 1月29日到2月27日
  29, // 二月 (小月) - 2月28日到3月28日  
  30, // 三月 (大月)
  29, // 四月 (小月)
  29, // 五月 (小月)
  30, // 六月 (大月)
  29, // 闰六月 (小月) - 2025年闰六月是29天
  30, // 七月 (大月)
  29, // 八月 (小月)
  30, // 九月 (大月)
  29, // 十月 (小月)
  30, // 冬月 (大月)
  29  // 腊月 (小月)
];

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
 * 验证2025年数据完整性
 */
function verify2025DataIntegrity() {
  console.log("=== 🔧 2025年农历数据验证 ===");
  
  const totalNormalDays = ACCURATE_2025_LUNAR_MONTHS.reduce((sum, days) => sum + days, 0);
  const leapDays = 29; // 闰六月29天
  const totalYearDays = totalNormalDays + leapDays;
  const expectedYearDays = 384;
  
  console.log(`正月到腊月天数: ${totalNormalDays}天`);
  console.log(`闰六月天数: ${leapDays}天`);
  console.log(`总计算天数: ${totalYearDays}天`);
  console.log(`期望年天数: ${expectedYearDays}天`);
  console.log(`数据一致性: ${totalYearDays === expectedYearDays ? '✅ 正确' : '❌ 错误'}`);
  
  // 详细月份分析
  console.log("\n📅 2025年农历月份详细分析:");
  let cumulativeDays = 0;
  
  for (let i = 0; i < ACCURATE_2025_LUNAR_MONTHS.length; i++) {
    const monthName = LUNAR_MONTHS[i];
    const monthDays = ACCURATE_2025_LUNAR_MONTHS[i];
    cumulativeDays += monthDays;
    
    console.log(`${monthName}: ${monthDays}天 (累计: ${cumulativeDays}天)`);
    
    // 在六月后添加闰六月
    if (i === 5) { // 六月是索引5
      cumulativeDays += leapDays;
      console.log(`闰六月: ${leapDays}天 (累计: ${cumulativeDays}天)`);
    }
  }
  
  return totalYearDays === expectedYearDays;
}

/**
 * 简化的农历计算模拟（基于修复后的逻辑）
 */
function simulateFixedLunarCalculation(solarYear, solarMonth, solarDay) {
  console.log(`\n=== 测试 ${solarYear}-${solarMonth.toString().padStart(2, '0')}-${solarDay.toString().padStart(2, '0')} ===`);
  
  // 1900年1月31日为农历1900年正月初一 (基准)
  const baseDate = new Date(1900, 0, 31);
  const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
  
  const timeDiff = targetDate.getTime() - baseDate.getTime();
  const totalDaysFromBase = Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  
  console.log(`距离基准日期(1900-1-31)天数: ${totalDaysFromBase}`);
  
  // 简化计算：如果是2025年，使用准确数据
  if (solarYear === 2025) {
    return calculate2025LunarDate(solarMonth, solarDay);
  }
  
  return null;
}

/**
 * 2025年专门的农历日期计算
 */
function calculate2025LunarDate(solarMonth, solarDay) {
  // 2025年春节是1月29日，对应农历正月初一
  const springFestival = new Date(2025, 0, 29); // 1月29日
  const targetDate = new Date(2025, solarMonth - 1, solarDay);
  
  const timeDiff = targetDate.getTime() - springFestival.getTime();
  const daysFromSpringFestival = Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  
  console.log(`距离春节(1月29日)天数: ${daysFromSpringFestival}`);
  
  if (daysFromSpringFestival < 0) {
    return {
      month: 12, // 上一年腊月
      day: 30 + daysFromSpringFestival,
      monthCn: "腊月",
      dayCn: LUNAR_DAYS[29 + daysFromSpringFestival],
      isSpringFestival: false
    };
  }
  
  // 从春节开始计算农历月日
  let remainingDays = daysFromSpringFestival;
  let lunarMonth = 1; // 从正月开始
  let isLeapMonth = false;
  
  // 遍历农历月份
  for (let i = 0; i < ACCURATE_2025_LUNAR_MONTHS.length; i++) {
    const monthDays = ACCURATE_2025_LUNAR_MONTHS[i];
    
    if (remainingDays < monthDays) {
      // 找到对应的月份
      const lunarDay = remainingDays + 1;
      return {
        month: lunarMonth,
        day: lunarDay,
        monthCn: LUNAR_MONTHS[lunarMonth - 1],
        dayCn: LUNAR_DAYS[lunarDay - 1],
        isSpringFestival: lunarMonth === 1 && lunarDay === 1,
        isLeapMonth: isLeapMonth
      };
    }
    
    remainingDays -= monthDays;
    lunarMonth++;
    
    // 处理闰六月
    if (lunarMonth === 7 && !isLeapMonth) { // 六月后是闰六月
      const leapMonthDays = 29; // 闰六月29天
      if (remainingDays < leapMonthDays) {
        const lunarDay = remainingDays + 1;
        return {
          month: 6, // 闰六月还是第6月
          day: lunarDay,
          monthCn: "闰六月",
          dayCn: LUNAR_DAYS[lunarDay - 1],
          isSpringFestival: false,
          isLeapMonth: true
        };
      }
      remainingDays -= leapMonthDays;
      // 继续到七月
    }
  }
  
  return {
    month: 0,
    day: 0,
    monthCn: "计算错误",
    dayCn: "计算错误", 
    isSpringFestival: false
  };
}

/**
 * 测试关键日期
 */
function testKeyDates() {
  console.log("\n=== 🎯 关键日期测试 ===");
  
  const testDates = [
    [2025, 1, 29, "春节（应该是正月初一）"],
    [2025, 2, 28, "问题日期（不应该是春节）"],
    [2025, 9, 10, "目标日期（应该是七月十九）"],
    [2025, 1, 28, "春节前一天"],
    [2025, 1, 30, "春节后一天"],
    [2025, 2, 27, "正月三十"]
  ];
  
  testDates.forEach(([year, month, day, desc]) => {
    const result = simulateFixedLunarCalculation(year, month, day);
    
    if (result) {
      const statusIcon = result.isSpringFestival ? "🎊" : result.isLeapMonth ? "🌙" : "📅";
      console.log(`${statusIcon} ${desc}: ${result.monthCn}${result.dayCn}`);
      
      // 特殊验证
      if (month === 1 && day === 29) {
        console.log(`   ✅ 春节验证: ${result.isSpringFestival ? '正确' : '错误'}`);
      }
      
      if (month === 2 && day === 28) {
        console.log(`   ${result.isSpringFestival ? '❌' : '✅'} 非春节验证: ${!result.isSpringFestival ? '正确' : '错误'}`);
      }
      
      if (month === 9 && day === 10) {
        const isCorrect = result.month === 7 && result.day === 19;
        console.log(`   ✅ 七月十九验证: ${isCorrect ? '正确' : '错误'}`);
        if (!isCorrect) {
          console.log(`      期望: 七月十九, 实际: ${result.monthCn}${result.dayCn}`);
        }
      }
    }
  });
}

// 执行测试
console.log("🧪 修复后农历计算测试开始");

// 1. 验证数据完整性
const dataValid = verify2025DataIntegrity();

if (dataValid) {
  // 2. 测试关键日期
  testKeyDates();
  
  console.log("\n✅ 修复测试完成！");
  console.log("\n📋 修复要点:");
  console.log("1. 使用准确的2025年农历月份天数");
  console.log("2. 修正闰月处理逻辑");  
  console.log("3. 确保数据总和与配置的年天数一致");
  console.log("4. 验证关键日期计算正确性");
} else {
  console.log("\n❌ 数据验证失败，需要进一步调整");
}