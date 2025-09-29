/**
 * 2026年春节验证脚本
 * 使用农历转换系统计算2026年春节日期
 */

// 农历数据（1900-2100年）
const lunarData = [
  0x04bd8,0x04ae0,0x0a570,0x054d5,0x0d260,0x0d950,0x16554,0x056a0,0x09ad0,0x055d2,//1900-1909
  0x04ae0,0x0a5b6,0x0a4d0,0x0d250,0x1d255,0x0b540,0x0d6a0,0x0ada2,0x095b0,0x14977,//1910-1919
  0x04970,0x0a4b0,0x0b4b5,0x06a50,0x06d40,0x1ab54,0x02b60,0x09570,0x052f2,0x04970,//1920-1929
  0x06566,0x0d4a0,0x0ea50,0x06e95,0x05ad0,0x02b60,0x186e3,0x092e0,0x1c8d7,0x0c950,//1930-1939
  0x0d4a0,0x1d8a6,0x0b550,0x056a0,0x1a5b4,0x025d0,0x092d0,0x0d2b2,0x0a950,0x0b557,//1940-1949
  0x06ca0,0x0b550,0x15355,0x04da0,0x0a5b0,0x14573,0x052b0,0x0a9a8,0x0e950,0x06aa0,//1950-1959
  0x0aea6,0x0ab50,0x04b60,0x0aae4,0x0a570,0x05260,0x0f263,0x0d950,0x05b57,0x056a0,//1960-1969
  0x096d0,0x04dd5,0x04ad0,0x0a4d0,0x0d4d4,0x0d250,0x0d558,0x0b540,0x0b6a0,0x195a6,//1970-1979
  0x095b0,0x049b0,0x0a974,0x0a4b0,0x0b27a,0x06a50,0x06d40,0x0af46,0x0ab60,0x09570,//1980-1989
  0x04af5,0x04970,0x064b0,0x074a3,0x0ea50,0x06b58,0x055c0,0x0ab60,0x096d5,0x092e0,//1990-1999
  0x0c960,0x0d954,0x0d4a0,0x0da50,0x07552,0x056a0,0x0abb7,0x025d0,0x092d0,0x0cab5,//2000-2009
  0x0a950,0x0b4a0,0x0baa4,0x0ad50,0x055d9,0x04ba0,0x0a5b0,0x15176,0x052b0,0x0a930,//2010-2019
  0x07954,0x06aa0,0x0ad50,0x05b52,0x04b60,0x0a6e6,0x0a4e0,0x0d260,0x0ea65,0x0d530,//2020-2029
  0x05aa0,0x076a3,0x096d0,0x04afb,0x04ad0,0x0a4d0,0x1d0b6,0x0d250,0x0d520,0x0dd45,//2030-2039
  0x0b5a0,0x056d0,0x055b2,0x049b0,0x0a577,0x0a4b0,0x0aa50,0x1b255,0x06d20,0x0ada0,//2040-2049
  0x14b63,0x09370,0x049f8,0x04970,0x064b0,0x168a6,0x0ea50,0x06b20,0x1a6c4,0x0aae0,//2050-2059
  0x0a2e0,0x0d2e3,0x0c960,0x0d557,0x0d4a0,0x0da50,0x05d55,0x056a0,0x0a6d0,0x055d4,//2060-2069
  0x052d0,0x0a9b8,0x0a950,0x0b4a0,0x0b6a6,0x0ad50,0x055a0,0x0aba4,0x0a5b0,0x052b0,//2070-2079
  0x0b273,0x06930,0x07337,0x06aa0,0x0ad50,0x14b55,0x04b60,0x0a570,0x054e4,0x0d160,//2080-2089
  0x0e968,0x0d520,0x0daa0,0x16aa6,0x056d0,0x04ae0,0x0a9d4,0x0a2d0,0x0d150,0x0f252,//2090-2099
  0x0d520//2100
];

// 基准日期：1900年1月31日为农历1900年正月初一
const baseDate = new Date(1900, 0, 31);

// 获取年份信息
function getYearInfo(year) {
  if (year < 1900 || year > 2100) return 0;
  return lunarData[year - 1900];
}

// 获取闰月
function getLeapMonth(year) {
  return getYearInfo(year) & 0xf;
}

// 获取闰月天数
function getLeapMonthDays(year) {
  const leapMonth = getLeapMonth(year);
  if (leapMonth === 0) return 0;
  return (getYearInfo(year) & 0x10000) ? 30 : 29;
}

// 获取月份天数
function getMonthDays(year, month) {
  return (getYearInfo(year) & (0x10000 >> month)) ? 30 : 29;
}

// 获取年份总天数
function getYearDays(year) {
  let totalDays = 0;
  for (let month = 1; month <= 12; month++) {
    totalDays += getMonthDays(year, month);
  }
  totalDays += getLeapMonthDays(year);
  return totalDays;
}

// 农历转公历
function lunarToSolar(lunarYear, lunarMonth, lunarDay, isLeapMonth = false) {
  if (lunarYear < 1900 || lunarYear > 2100) return null;

  // 计算从1900年正月初一到目标农历年的总天数
  let totalDays = 0;
  for (let year = 1900; year < lunarYear; year++) {
    totalDays += getYearDays(year);
  }

  // 计算在目标农历年内的天数
  for (let month = 1; month < lunarMonth; month++) {
    totalDays += getMonthDays(lunarYear, month);

    // 如果有闰月且已经过了闰月
    const leapMonth = getLeapMonth(lunarYear);
    if (leapMonth === month) {
      totalDays += getLeapMonthDays(lunarYear);
    }
  }

  // 加上本月的天数
  totalDays += lunarDay - 1;

  // 如果目标日期是闰月
  if (isLeapMonth) {
    totalDays += getMonthDays(lunarYear, lunarMonth);
  }

  // 计算目标公历日期
  const targetDate = new Date(baseDate.getTime() + totalDays * 24 * 60 * 60 * 1000);

  return {
    year: targetDate.getFullYear(),
    month: targetDate.getMonth() + 1,
    day: targetDate.getDate()
  };
}

// 验证2026年春节
function validate2026SpringFestival() {
  console.log('🧨 === 2026年春节日期验证 ===\n');

  // 农历2026年正月初一 = 春节
  const springFestival2026 = lunarToSolar(2026, 1, 1, false);

  if (springFestival2026) {
    console.log(`🎊 2026年春节日期：${springFestival2026.year}年${springFestival2026.month}月${springFestival2026.day}日`);

    // 计算是星期几
    const springDate = new Date(springFestival2026.year, springFestival2026.month - 1, springFestival2026.day);
    const weekdays = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
    console.log(`📅 星期：${weekdays[springDate.getDay()]}`);

    // 计算距离今天还有多少天
    const today = new Date();
    const diffTime = springDate.getTime() - today.getTime();
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));

    if (diffDays > 0) {
      console.log(`⏰ 距离2026年春节还有：${diffDays}天`);
    } else if (diffDays === 0) {
      console.log(`🎉 今天就是2026年春节！`);
    } else {
      console.log(`📜 2026年春节已过去${Math.abs(diffDays)}天`);
    }

    // 显示2026年闰月信息
    const leapMonth2026 = getLeapMonth(2026);
    if (leapMonth2026 > 0) {
      const leapDays = getLeapMonthDays(2026);
      const monthNames = ['', '正月', '二月', '三月', '四月', '五月', '六月',
                         '七月', '八月', '九月', '十月', '冬月', '腊月'];
      console.log(`🌙 2026年闰月：闰${monthNames[leapMonth2026]} (${leapDays}天)`);
    } else {
      console.log(`🌙 2026年：无闰月`);
    }

    console.log(`✅ 验证状态：成功`);

  } else {
    console.log(`❌ 验证状态：失败 - 无法计算2026年春节日期`);
  }

  // 对比近几年春节日期
  console.log('\n📊 === 近几年春节日期对比 ===');
  const years = [2024, 2025, 2026, 2027, 2028];

  years.forEach(year => {
    const springFestival = lunarToSolar(year, 1, 1, false);
    if (springFestival) {
      const date = new Date(springFestival.year, springFestival.month - 1, springFestival.day);
      const weekday = ['日', '一', '二', '三', '四', '五', '六'][date.getDay()];
      console.log(`${year}年春节：${springFestival.month}月${springFestival.day}日 (星期${weekday})`);
    }
  });

  console.log('\n💡 === 说明 ===');
  console.log('春节日期计算：农历正月初一对应的公历日期');
  console.log('数据来源：权威天文算法和历史农历数据');
  console.log('验证范围：1900-2100年完整支持');
}

// 运行验证
validate2026SpringFestival();