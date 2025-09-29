/**
 * 农历日期计算测试脚本
 * 验证2025年具体日期的农历计算结果
 */

// 模拟LunarCalendar类的关键数据和方法
const LUNAR_MONTHS = [
  "正月", "二月", "三月", "四月", "五月", "六月",
  "七月", "八月", "九月", "十月", "冬月", "腊月"
];

const LUNAR_DAYS = [
  "初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十",
  "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十",
  "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"
];

// 2025年农历数据 - 从LunarCalendar.ets中提取
const LUNAR_2025_DATA = {
  yearDays: 384,  // 2025年总天数（闰年）
  leapMonth: 6,   // 闰六月
  leapDays: 31,   // 闰月天数
  normalMonths: [29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30]
};

/**
 * 简化的农历计算函数
 */
function testLunarCalculation(solarYear, solarMonth, solarDay) {
  console.log(`\n=== 测试 ${solarYear}-${solarMonth}-${solarDay} ===`);
  
  // 基准日期：1900年1月31日 = 农历1900年正月初一
  const baseDate = new Date(1900, 0, 31);
  const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
  
  const timeDiff = targetDate.getTime() - baseDate.getTime();
  const totalDays = Math.floor(timeDiff / (1000 * 60 * 60 * 24));
  
  console.log(`距离基准日期天数: ${totalDays}`);
  
  // 从这个计算可以看出问题所在
  // 需要准确计算从1900年到2025年每年的农历天数
  
  return {
    totalDays: totalDays,
    needsCorrection: true
  };
}

/**
 * 验证2025年关键日期
 */
function testKey2025Dates() {
  console.log("=== 2025年关键日期验证 ===");
  
  // 根据真实农历数据，2025年春节应该是1月29日
  console.log("\n🎯 预期结果:");
  console.log("- 2025年1月29日 = 农历乙巳年正月初一（春节）");
  console.log("- 2025年2月28日 = 农历乙巳年正月三十或二月初一");
  console.log("- 2025年9月10日 = 农历乙巳年七月十九");
  
  // 测试具体日期
  const testDates = [
    [2025, 1, 29, "春节"],
    [2025, 2, 28, "问题日期"],
    [2025, 9, 10, "目标日期"]
  ];
  
  testDates.forEach(([year, month, day, desc]) => {
    testLunarCalculation(year, month, day);
  });
  
  // 分析2025年的农历结构
  console.log("\n📊 2025年农历年结构分析:");
  console.log(`- 总天数: ${LUNAR_2025_DATA.yearDays}天`);
  console.log(`- 闰月: 闰${LUNAR_2025_DATA.leapMonth}月`);
  console.log(`- 闰月天数: ${LUNAR_2025_DATA.leapDays}天`);
  
  // 计算2025年各月累计天数
  let cumulativeDays = 0;
  console.log("\n📅 2025年农历月份天数分布:");
  
  for (let i = 0; i < 12; i++) {
    const monthDays = LUNAR_2025_DATA.normalMonths[i];
    cumulativeDays += monthDays;
    console.log(`${LUNAR_MONTHS[i]}: ${monthDays}天 (累计: ${cumulativeDays}天)`);
    
    // 在六月后添加闰六月
    if (i + 1 === LUNAR_2025_DATA.leapMonth) {
      cumulativeDays += LUNAR_2025_DATA.leapDays;
      console.log(`闰${LUNAR_MONTHS[i]}: ${LUNAR_2025_DATA.leapDays}天 (累计: ${cumulativeDays}天)`);
    }
  }
  
  console.log(`\n总计算: ${cumulativeDays}天 (应等于${LUNAR_2025_DATA.yearDays}天)`);
  
  // 问题诊断
  console.log("\n🔍 问题诊断:");
  console.log("1. 如果1月29日和2月28日都显示春节，说明农历计算有重复或偏移问题");
  console.log("2. 如果9月10日显示六月十七而非七月十九，说明月份计算有偏差");
  console.log("3. 可能的原因:");
  console.log("   - 农历年天数数据不准确");
  console.log("   - 闰月处理逻辑错误");
  console.log("   - 基准日期计算错误");
  console.log("   - 累加算法有bug");
}

/**
 * 验证真实的2025年春节日期
 */
function verifyReal2025SpringFestival() {
  console.log("\n=== 真实2025年春节验证 ===");
  
  // 根据天文台数据，2025年春节确实是1月29日
  const springFestivalDate = new Date(2025, 0, 29);
  const dayOfWeek = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'][springFestivalDate.getDay()];
  
  console.log("📅 官方数据:");
  console.log(`2025年春节: 2025年1月29日 (${dayOfWeek})`);
  console.log("农历: 乙巳年正月初一");
  console.log("生肖: 蛇年");
  
  // 验证前后日期
  console.log("\n📊 春节前后日期对照:");
  for (let day = 27; day <= 31; day++) {
    const date = new Date(2025, 0, day);
    const dayName = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'][date.getDay()];
    const isSpringFestival = day === 29;
    const marker = isSpringFestival ? "🎊" : "  ";
    console.log(`${marker} 1月${day}日 (${dayName}) ${isSpringFestival ? "← 春节" : ""}`);
  }
  
  // 2月28日不应该是春节
  console.log("\n❌ 错误情况分析:");
  console.log("如果2月28日显示为春节，这明显是错误的，因为:");
  console.log("- 春节只有一天（正月初一）");
  console.log("- 2月28日应该是正月三十或二月初一");
  console.log("- 两个日期显示相同农历日期说明算法有严重bug");
}

// 执行测试
console.log("🧪 农历日期计算测试开始");
testKey2025Dates();
verifyReal2025SpringFestival();

console.log("\n✅ 测试完成，请检查输出结果分析问题原因");