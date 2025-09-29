/**
 * 测试修复后的农历算法
 */

const FIXED_2025_LUNAR_MONTHS = [
  30, // 正月
  29, // 二月  
  30, // 三月
  29, // 四月
  29, // 五月
  30, // 六月
  30, // 七月
  29, // 八月
  30, // 九月
  30, // 十月
  30, // 十一月
  29  // 腊月
];

const LEAP_MONTH = 6;
const LEAP_MONTH_DAYS = 29;

const LUNAR_MONTHS = ["正月", "二月", "三月", "四月", "五月", "六月", "七月", "八月", "九月", "十月", "冬月", "腊月"];
const LUNAR_DAYS = ["初一", "初二", "初三", "初四", "初五", "初六", "初七", "初八", "初九", "初十", "十一", "十二", "十三", "十四", "十五", "十六", "十七", "十八", "十九", "二十", "廿一", "廿二", "廿三", "廿四", "廿五", "廿六", "廿七", "廿八", "廿九", "三十"];

function simulateFixedAlgorithm(solarYear, solarMonth, solarDay) {
  console.log(`\n=== 测试 ${solarYear}-${solarMonth.toString().padStart(2, '0')}-${solarDay.toString().padStart(2, '0')} ===`);
  
  if (solarYear === 2025) {
    const springFestival = new Date(2025, 0, 29);
    const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
    const daysFromSpringFestival = Math.floor((targetDate.getTime() - springFestival.getTime()) / (1000 * 60 * 60 * 24));
    
    console.log(`距离春节天数: ${daysFromSpringFestival}`);
    
    if (daysFromSpringFestival === 0) {
      return { year: 2025, month: 1, day: 1, monthCn: "正月", dayCn: "初一", isSpringFestival: true, isLeapMonth: false };
    }
    
    if (daysFromSpringFestival < 0) {
      return { year: 2024, month: 12, day: 30 + daysFromSpringFestival, monthCn: "腊月", dayCn: `廿${Math.abs(daysFromSpringFestival)}`, isSpringFestival: false, isLeapMonth: false };
    }
    
    let dayCount = daysFromSpringFestival;
    
    // 正月剩余天数
    const remainingInMonth1 = FIXED_2025_LUNAR_MONTHS[0] - 1;
    if (dayCount < remainingInMonth1) {
      const lunarDay = dayCount + 1;
      return { year: 2025, month: 1, day: lunarDay, monthCn: "正月", dayCn: LUNAR_DAYS[lunarDay - 1], isSpringFestival: false, isLeapMonth: false };
    }
    
    dayCount -= remainingInMonth1;
    
    // 遍历后续月份
    for (let month = 2; month <= 12; month++) {
      const monthDays = FIXED_2025_LUNAR_MONTHS[month - 1];
      
      if (dayCount < monthDays) {
        const lunarDay = dayCount + 1;
        return { year: 2025, month: month, day: lunarDay, monthCn: LUNAR_MONTHS[month - 1], dayCn: LUNAR_DAYS[lunarDay - 1], isSpringFestival: false, isLeapMonth: false };
      }
      
      dayCount -= monthDays;
      
      if (month === LEAP_MONTH) {
        if (dayCount < LEAP_MONTH_DAYS) {
          const lunarDay = dayCount + 1;
          return { year: 2025, month: month, day: lunarDay, monthCn: `闰${LUNAR_MONTHS[month - 1]}`, dayCn: LUNAR_DAYS[lunarDay - 1], isSpringFestival: false, isLeapMonth: true };
        }
        dayCount -= LEAP_MONTH_DAYS;
      }
    }
  }
  
  return null;
}

console.log("🧪 测试新算法");

const testDates = [
  [2025, 1, 29, "春节"],
  [2025, 2, 28, "问题日期"],
  [2025, 9, 10, "目标日期"]
];

testDates.forEach(([year, month, day, desc]) => {
  const result = simulateFixedAlgorithm(year, month, day);
  if (result) {
    const statusIcon = result.isSpringFestival ? "🎊" : result.isLeapMonth ? "🌙" : "📅";
    console.log(`${statusIcon} ${desc}: ${result.monthCn}${result.dayCn}`);
    
    if (month === 1 && day === 29) {
      console.log(`   春节验证: ${result.isSpringFestival ? '✅ 正确' : '❌ 错误'}`);
    }
    if (month === 2 && day === 28) {
      console.log(`   非春节验证: ${!result.isSpringFestival ? '✅ 正确' : '❌ 仍是春节'}`);
    }
    if (month === 9 && day === 10) {
      const isCorrect = result.month === 7 && result.day === 19;
      console.log(`   七月十九验证: ${isCorrect ? '✅ 正确' : '❌ 错误'} (实际: ${result.monthCn}${result.dayCn})`);
    }
  }
});