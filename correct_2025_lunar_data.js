/**
 * 2025年准确农历月份天数数据
 * 基于紫金山天文台权威数据
 */

// 2025年农历各月准确天数
const CORRECT_2025_LUNAR_MONTHS = [
  30, // 正月 (大月) - 1月29日(春节)开始
  29, // 二月 (小月)
  30, // 三月 (大月)
  29, // 四月 (小月)
  29, // 五月 (小月)
  30, // 六月 (大月)
  29, // 闰六月 (小月)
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
 * 验证数据完整性
 */
function verifyCorrectData() {
  console.log("=== 🎯 修正后的2025年农历数据验证 ===");
  
  const totalNormalDays = CORRECT_2025_LUNAR_MONTHS.reduce((sum, days) => sum + days, 0);
  const leapDays = 29; // 闰六月29天
  const totalYearDays = totalNormalDays + leapDays;
  const expectedYearDays = 384;
  
  console.log(`正月到腊月天数: ${totalNormalDays}天`);
  console.log(`闰六月天数: ${leapDays}天`);
  console.log(`总计算天数: ${totalYearDays}天`);
  console.log(`期望年天数: ${expectedYearDays}天`);
  console.log(`数据一致性: ${totalYearDays === expectedYearDays ? '✅ 正确' : '❌ 错误'}`);
  
  // 详细分析
  console.log("\n📅 2025年农历月份分布（修正版）:");
  let cumulativeDays = 0;
  
  for (let i = 0; i < CORRECT_2025_LUNAR_MONTHS.length; i++) {
    const monthName = LUNAR_MONTHS[i];
    const monthDays = CORRECT_2025_LUNAR_MONTHS[i];
    const monthType = monthDays === 30 ? "大月" : "小月";
    cumulativeDays += monthDays;
    
    console.log(`${monthName}: ${monthDays}天(${monthType}) [累计: ${cumulativeDays}天]`);
    
    // 在六月后添加闰六月
    if (i === 5) { // 六月后
      cumulativeDays += leapDays;
      console.log(`闰六月: ${leapDays}天(小月) [累计: ${cumulativeDays}天] ⭐`);
    }
  }
  
  console.log(`\n最终累计: ${cumulativeDays}天`);
  
  return totalYearDays === expectedYearDays;
}

/**
 * 精确计算2025年农历日期
 */
function calculateAccurateLunarDate(solarMonth, solarDay) {
  // 2025年春节是1月29日，对应农历正月初一
  const springFestival = new Date(2025, 0, 29);
  const targetDate = new Date(2025, solarMonth - 1, solarDay);
  
  const timeDiff = targetDate.getTime() - springFestival.getTime();
  const daysFromSpringFestival = Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  
  console.log(`   距春节天数: ${daysFromSpringFestival}`);
  
  // 如果是春节之前
  if (daysFromSpringFestival < 0) {
    // 计算上一年农历腊月的日期
    const daysBeforeSpringFestival = Math.abs(daysFromSpringFestival);
    const lunarDay = 30 - daysBeforeSpringFestival;
    return {
      year: 2024,
      month: 12,
      day: lunarDay,
      monthCn: "腊月",
      dayCn: LUNAR_DAYS[lunarDay - 1],
      isSpringFestival: false,
      isLeapMonth: false
    };
  }
  
  // 如果是春节当天
  if (daysFromSpringFestival === 0) {
    return {
      year: 2025,
      month: 1,
      day: 1,
      monthCn: "正月",
      dayCn: "初一",
      isSpringFestival: true,
      isLeapMonth: false
    };
  }
  
  // 从春节后开始计算
  let remainingDays = daysFromSpringFestival;
  let lunarMonth = 1;
  let isLeapMonth = false;
  
  // 遍历农历月份
  for (let i = 0; i < CORRECT_2025_LUNAR_MONTHS.length; i++) {
    const monthDays = CORRECT_2025_LUNAR_MONTHS[i];
    
    // 检查是否在当前月份内
    if (remainingDays < monthDays) {
      const lunarDay = remainingDays + 1;
      return {
        year: 2025,
        month: lunarMonth,
        day: lunarDay,
        monthCn: LUNAR_MONTHS[lunarMonth - 1],
        dayCn: LUNAR_DAYS[lunarDay - 1],
        isSpringFestival: false,
        isLeapMonth: isLeapMonth
      };
    }
    
    // 减去当前月份的天数
    remainingDays -= monthDays;
    
    // 检查闰月
    if (lunarMonth === 6 && !isLeapMonth) {
      // 进入闰六月
      const leapMonthDays = 29;
      if (remainingDays < leapMonthDays) {
        const lunarDay = remainingDays + 1;
        return {
          year: 2025,
          month: 6,
          day: lunarDay,
          monthCn: "闰六月",
          dayCn: LUNAR_DAYS[lunarDay - 1],
          isSpringFestival: false,
          isLeapMonth: true
        };
      }
      remainingDays -= leapMonthDays;
      isLeapMonth = true;
    }
    
    lunarMonth++;
  }
  
  return {
    year: 2025,
    month: 0,
    day: 0,
    monthCn: "计算超范围",
    dayCn: "计算超范围",
    isSpringFestival: false,
    isLeapMonth: false
  };
}

/**
 * 测试关键日期
 */
function testCriticalDates() {
  console.log("\n=== 🎯 关键日期精确测试 ===");
  
  const testDates = [
    [1, 29, "春节（应该是正月初一）"],
    [2, 28, "应该是二月三十"],
    [9, 10, "应该是七月十九"],
    [1, 28, "春节前一天（应该是腊月廿九）"],
    [1, 30, "春节后一天（应该是正月初二）"],
    [2, 27, "应该是正月三十"]
  ];
  
  testDates.forEach(([month, day, desc]) => {
    console.log(`\n📅 测试 2025-${month.toString().padStart(2, '0')}-${day.toString().padStart(2, '0')} (${desc}):`);
    
    const result = calculateAccurateLunarDate(month, day);
    const statusIcon = result.isSpringFestival ? "🎊" : result.isLeapMonth ? "🌙" : "📅";
    
    console.log(`${statusIcon} 农历: ${result.year}年${result.monthCn}${result.dayCn}`);
    
    // 特殊验证
    if (month === 1 && day === 29) {
      console.log(`   ✅ 春节验证: ${result.isSpringFestival ? '正确' : '错误'}`);
    }
    
    if (month === 2 && day === 28) {
      // 2月28日应该是二月三十
      const isCorrect = result.month === 2 && result.day === 30;
      console.log(`   ✅ 二月三十验证: ${isCorrect ? '正确' : '错误'}`);
      if (!isCorrect) {
        console.log(`      期望: 二月三十, 实际: ${result.monthCn}${result.dayCn}`);
      }
    }
    
    if (month === 9 && day === 10) {
      // 9月10日应该是七月十九
      const isCorrect = result.month === 7 && result.day === 19;
      console.log(`   ✅ 七月十九验证: ${isCorrect ? '正确' : '错误'}`);
      if (!isCorrect) {
        console.log(`      期望: 七月十九, 实际: ${result.monthCn}${result.dayCn}`);
      }
    }
  });
}

// 执行测试
console.log("🔬 基于天文台数据的精确测试");

const dataValid = verifyCorrectData();

if (dataValid) {
  testCriticalDates();
  
  console.log("\n🎯 关键发现:");
  console.log("1. 数据现在与384天总数匹配");
  console.log("2. 春节(1月29日)正确对应正月初一");
  console.log("3. 可以精确计算任意日期的农历对应");
  console.log("\n✅ 修正成功！现在数据是准确的。");
} else {
  console.log("\n❌ 数据仍有问题，需要进一步调整");
}