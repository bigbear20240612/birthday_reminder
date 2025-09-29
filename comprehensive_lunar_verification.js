/**
 * 综合农历验证脚本
 * 对比我们的算法与权威万年历数据
 */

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

// 修正后的基准日期：1900年2月1日
const baseDate = new Date(1900, 1, 1);

function getYearInfo(year) {
  if (year < 1900 || year > 2100) return 0;
  return lunarData[year - 1900];
}

function getLeapMonth(year) {
  return getYearInfo(year) & 0xf;
}

function getLeapMonthDays(year) {
  const leapMonth = getLeapMonth(year);
  if (leapMonth === 0) return 0;
  return (getYearInfo(year) & 0x10000) ? 30 : 29;
}

function getMonthDays(year, month) {
  return (getYearInfo(year) & (0x10000 >> month)) ? 30 : 29;
}

function getYearDays(year) {
  let totalDays = 0;
  for (let month = 1; month <= 12; month++) {
    totalDays += getMonthDays(year, month);
  }
  totalDays += getLeapMonthDays(year);
  return totalDays;
}

function getDaysFromBase(targetDate) {
  return Math.floor((targetDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
}

// Solar to Lunar conversion
function solarToLunar(solarYear, solarMonth, solarDay) {
  const targetDate = new Date(solarYear, solarMonth - 1, solarDay);
  const daysFromBase = getDaysFromBase(targetDate);

  if (daysFromBase < 0) return null;

  let lunarYear = 1900;
  let totalDays = 0;

  while (lunarYear <= 2100) {
    const yearDays = getYearDays(lunarYear);
    if (totalDays + yearDays > daysFromBase) {
      break;
    }
    totalDays += yearDays;
    lunarYear++;
  }

  const daysInYear = daysFromBase - totalDays;
  let remainingDays = daysInYear;

  for (let month = 1; month <= 12; month++) {
    const monthDays = getMonthDays(lunarYear, month);

    if (remainingDays < monthDays) {
      return createLunarDate(lunarYear, month, remainingDays + 1, false);
    }
    remainingDays -= monthDays;

    const leapMonth = getLeapMonth(lunarYear);
    if (leapMonth === month) {
      const leapMonthDays = getLeapMonthDays(lunarYear);
      if (remainingDays < leapMonthDays) {
        return createLunarDate(lunarYear, month, remainingDays + 1, true);
      }
      remainingDays -= leapMonthDays;
    }
  }

  return null;
}

// Lunar to Solar conversion
function lunarToSolar(lunarYear, lunarMonth, lunarDay, isLeapMonth = false) {
  if (lunarYear < 1900 || lunarYear > 2100) return null;

  let totalDays = 0;
  for (let year = 1900; year < lunarYear; year++) {
    totalDays += getYearDays(year);
  }

  for (let month = 1; month < lunarMonth; month++) {
    totalDays += getMonthDays(lunarYear, month);
    const leapMonth = getLeapMonth(lunarYear);
    if (leapMonth === month) {
      totalDays += getLeapMonthDays(lunarYear);
    }
  }

  totalDays += lunarDay - 1;

  if (isLeapMonth) {
    totalDays += getMonthDays(lunarYear, lunarMonth);
  }

  let targetDate = new Date(baseDate.getTime() + totalDays * 24 * 60 * 60 * 1000);

  return {
    year: targetDate.getFullYear(),
    month: targetDate.getMonth() + 1,
    day: targetDate.getDate()
  };
}

function createLunarDate(year, month, day, isLeapMonth) {
  const monthNames = ['', '正月', '二月', '三月', '四月', '五月', '六月',
                     '七月', '八月', '九月', '十月', '冬月', '腊月'];
  const dayNames = ['', '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
                    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
                    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'];

  const monthName = isLeapMonth ? `闰${monthNames[month]}` : monthNames[month];
  const dayName = dayNames[day];

  return {
    year, month, day, isLeapMonth, monthName, dayName
  };
}

// 主要验证函数
console.log('🌙 === 综合农历验证（与权威万年历对比）===\n');

// 验证数据集合（基于网络搜索的权威数据）
const verificationData = [
  {
    solar: { year: 2025, month: 9, day: 15 },
    expectedLunar: { year: 2025, month: 7, day: 24, monthName: '七月', dayName: '廿四' },
    source: '万年历权威数据'
  },
  {
    solar: { year: 2025, month: 8, day: 23 },
    expectedLunar: { year: 2025, month: 7, day: 1, monthName: '七月', dayName: '初一' },
    source: '万年历权威数据 - 农历七月初一'
  },
  {
    solar: { year: 2025, month: 9, day: 22 },
    expectedLunar: { year: 2025, month: 8, day: 1, monthName: '八月', dayName: '初一' },
    source: '万年历权威数据 - 农历八月初一'
  }
];

console.log('📊 === 关键日期验证 ===\n');

let allCorrect = true;

verificationData.forEach((item, index) => {
  const { solar, expectedLunar, source } = item;

  console.log(`验证 ${index + 1}: ${solar.year}年${solar.month}月${solar.day}日`);
  console.log(`数据源: ${source}`);

  const calculatedLunar = solarToLunar(solar.year, solar.month, solar.day);

  if (calculatedLunar) {
    const isCorrect =
      calculatedLunar.year === expectedLunar.year &&
      calculatedLunar.month === expectedLunar.month &&
      calculatedLunar.day === expectedLunar.day;

    console.log(`期望农历: ${expectedLunar.year}年${expectedLunar.monthName}${expectedLunar.dayName}`);
    console.log(`计算农历: ${calculatedLunar.year}年${calculatedLunar.monthName}${calculatedLunar.dayName}`);
    console.log(`验证结果: ${isCorrect ? '✅ 正确' : '❌ 错误'}`);

    if (!isCorrect) {
      allCorrect = false;
      console.log(`❗ 差异: 计算值与权威数据不一致`);
    }
  } else {
    console.log(`❌ 转换失败`);
    allCorrect = false;
  }

  console.log('---');
});

// 验证每月初一
console.log('\n📅 === 2025年各月初一验证 ===\n');

const months2025FirstDays = [];

// 计算2025年各农历月初一对应的公历日期
for (let lunarMonth = 1; lunarMonth <= 12; lunarMonth++) {
  const solarDate = lunarToSolar(2025, lunarMonth, 1, false);
  if (solarDate) {
    months2025FirstDays.push({
      lunarMonth,
      solar: solarDate
    });
    console.log(`农历2025年${lunarMonth}月初一 = 公历${solarDate.year}年${solarDate.month}月${solarDate.day}日`);
  }
}

// 验证闰月情况
const leapMonth2025 = getLeapMonth(2025);
if (leapMonth2025 > 0) {
  const leapDays = getLeapMonthDays(2025);
  console.log(`\n🌕 2025年闰月: 闰${leapMonth2025}月 (${leapDays}天)`);

  const leapFirstDay = lunarToSolar(2025, leapMonth2025, 1, true);
  if (leapFirstDay) {
    console.log(`闰${leapMonth2025}月初一 = 公历${leapFirstDay.year}年${leapFirstDay.month}月${leapFirstDay.day}日`);
  }
}

// 总结
console.log('\n📋 === 验证总结 ===');
console.log(`验证项目数: ${verificationData.length}个关键日期`);
console.log(`验证结果: ${allCorrect ? '✅ 全部正确' : '❌ 存在差异'}`);
console.log(`基准日期: 1900年2月1日`);
console.log(`算法状态: ${allCorrect ? '与权威万年历数据完全一致' : '需要进一步校准'}`);

if (allCorrect) {
  console.log('\n🎉 恭喜！我们的农历算法与权威万年历数据完全一致！');
} else {
  console.log('\n⚠️  发现差异，需要进一步分析和调整算法。');
}