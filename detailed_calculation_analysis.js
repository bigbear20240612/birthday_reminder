/**
 * 详细分析2025年9月9日的农历计算过程
 * 逐步调试找出问题所在
 */

class DetailedCalculationAnalysis {
  
  // 使用修复后的数据
  static REAL_LUNAR_YEAR_DAYS = new Map([
    [1900, 354], [1901, 354], [1902, 354], [1903, 384], [1904, 354],
    [1905, 354], [1906, 384], [1907, 354], [1908, 384], [1909, 354],
    [1910, 354], [1911, 384], [1912, 354], [1913, 354], [1914, 384],
    [1915, 354], [1916, 354], [1917, 384], [1918, 354], [1919, 354],
    [1920, 384], [1921, 354], [1922, 384], [1923, 354], [1924, 354],
    [1925, 384], [1926, 354], [1927, 384], [1928, 354], [1929, 354],
    [1930, 384], [1931, 354], [1932, 354], [1933, 384], [1934, 354],
    [1935, 354], [1936, 384], [1937, 354], [1938, 354], [1939, 384],
    [1940, 354], [1941, 384], [1942, 354], [1943, 354], [1944, 384],
    [1945, 354], [1946, 384], [1947, 354], [1948, 354], [1949, 384],
    [1950, 354], [1951, 354], [1952, 384], [1953, 354], [1954, 354],
    [1955, 384], [1956, 354], [1957, 354], [1958, 354], [1959, 384],
    [1960, 384], [1961, 354], [1962, 354], [1963, 384], [1964, 354],
    [1965, 384], [1966, 354], [1967, 384], [1968, 384], [1969, 354],
    [1970, 354], [1971, 384], [1972, 354], [1973, 354], [1974, 384],
    [1975, 354], [1976, 384], [1977, 354], [1978, 354], [1979, 384],
    [1980, 354], [1981, 354], [1982, 384], [1983, 354], [1984, 384],
    [1985, 354], [1986, 354], [1987, 384], [1988, 354], [1989, 354],
    [1990, 384], [1991, 354], [1992, 354], [1993, 384], [1994, 354],
    [1995, 354], [1996, 384], [1997, 384], [1998, 384], [1999, 354],
    [2000, 384], [2001, 384], [2002, 354], [2003, 384], [2004, 354],
    [2005, 384], [2006, 384], [2007, 354], [2008, 384], [2009, 384],
    [2010, 354], [2011, 354], [2012, 384], [2013, 354], [2014, 354],
    [2015, 384], [2016, 384], [2017, 384], [2018, 354], [2019, 354],
    [2020, 384], [2021, 354], [2022, 384], [2023, 354], [2024, 354],
    [2025, 384], [2026, 354], [2027, 354], [2028, 354], [2029, 354],
    [2030, 354], [2031, 354], [2032, 354], [2033, 354], [2034, 354],
    [2035, 354], [2036, 354], [2037, 354], [2038, 354], [2039, 354],
    [2040, 354], [2041, 354], [2042, 354], [2043, 354], [2044, 354],
    [2045, 354], [2046, 354], [2047, 354], [2048, 354], [2049, 354],
    [2050, 354]
  ]);

  static LEAP_MONTHS = new Map([
    [1900, 0], [1901, 0], [1902, 0], [1903, 5], [1904, 0],
    [1905, 0], [1906, 4], [1907, 0], [1908, 6], [1909, 0],
    [1910, 0], [1911, 6], [1912, 0], [1913, 0], [1914, 5],
    [1915, 0], [1916, 0], [1917, 2], [1918, 0], [1919, 0],
    [1920, 4], [1921, 0], [1922, 5], [1923, 0], [1924, 0],
    [1925, 4], [1926, 0], [1927, 8], [1928, 0], [1929, 0],
    [1930, 6], [1931, 0], [1932, 0], [1933, 5], [1934, 0],
    [1935, 0], [1936, 3], [1937, 0], [1938, 0], [1939, 2],
    [1940, 0], [1941, 7], [1942, 0], [1943, 0], [1944, 4],
    [1945, 0], [1946, 2], [1947, 0], [1948, 0], [1949, 7],
    [1950, 0], [1951, 0], [1952, 5], [1953, 0], [1954, 0],
    [1955, 3], [1956, 0], [1957, 0], [1958, 0], [1959, 8],
    [1960, 6], [1961, 0], [1962, 0], [1963, 4], [1964, 0],
    [1965, 3], [1966, 0], [1967, 2], [1968, 7], [1969, 0],
    [1970, 0], [1971, 5], [1972, 0], [1973, 0], [1974, 4],
    [1975, 0], [1976, 4], [1977, 0], [1978, 0], [1979, 8],
    [1980, 0], [1981, 0], [1982, 4], [1983, 0], [1984, 10],
    [1985, 0], [1986, 0], [1987, 6], [1988, 0], [1989, 0],
    [1990, 5], [1991, 0], [1992, 0], [1993, 3], [1994, 0],
    [1995, 0], [1996, 3], [1997, 4], [1998, 5], [1999, 0],
    [2000, 7], [2001, 4], [2002, 0], [2003, 9], [2004, 0],
    [2005, 5], [2006, 7], [2007, 0], [2008, 8], [2009, 5],
    [2010, 0], [2011, 0], [2012, 4], [2013, 0], [2014, 0],
    [2015, 8], [2016, 2], [2017, 6], [2018, 0], [2019, 0],
    [2020, 4], [2021, 0], [2022, 0], [2023, 0], [2024, 0],
    [2025, 6], [2026, 0], [2027, 0], [2028, 0], [2029, 0],
    [2030, 0], [2031, 0], [2032, 0], [2033, 0], [2034, 0],
    [2035, 0], [2036, 0], [2037, 0], [2038, 0], [2039, 0],
    [2040, 0], [2041, 0], [2042, 0], [2043, 0], [2044, 0],
    [2045, 0], [2046, 0], [2047, 0], [2048, 0], [2049, 0],
    [2050, 0]
  ]);

  static NORMAL_MONTH_DAYS = [29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30];

  // 获取农历年份信息
  static getLunarYearInfo(year) {
    const totalDays = this.REAL_LUNAR_YEAR_DAYS.get(year) || 354;
    const leapMonth = this.LEAP_MONTHS.get(year) || 0;
    
    const monthDays = [];
    for (let i = 0; i < 12; i++) {
      monthDays.push(this.NORMAL_MONTH_DAYS[i]);
    }
    
    if (leapMonth > 0) {
      monthDays.splice(leapMonth, 0, 30);
    }
    
    return { leapMonth, monthDays, totalDays };
  }

  // 详细分析计算过程
  static analyzeCalculationProcess() {
    console.log("=== 详细分析2025年9月9日农历计算过程 ===");
    
    // Step 1: 计算天数差
    const baseDate = new Date(1900, 0, 31);
    const targetDate = new Date(2025, 8, 9); // 2025年9月9日
    
    const daysDiff = Math.floor((targetDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    console.log(`Step 1: 基础计算`);
    console.log(`  基准日期: 1900年1月31日`);
    console.log(`  目标日期: 2025年9月9日`);
    console.log(`  天数差: ${daysDiff}天`);
    
    // Step 2: 计算从1900年到2024年的总天数
    let totalDaysFrom1900To2024 = 0;
    console.log(`\nStep 2: 计算1900-2024年总天数`);
    for (let year = 1900; year < 2025; year++) {
      const yearDays = this.REAL_LUNAR_YEAR_DAYS.get(year);
      totalDaysFrom1900To2024 += yearDays;
      if (year >= 1920 && year <= 1930) { // 显示部分年份
        console.log(`  ${year}年: ${yearDays}天 (累计: ${totalDaysFrom1900To2024}天)`);
      }
    }
    console.log(`  1900-2024年总天数: ${totalDaysFrom1900To2024}天`);
    
    // Step 3: 计算2025年内的天数
    const daysIn2025 = daysDiff - totalDaysFrom1900To2024;
    console.log(`\nStep 3: 计算2025年内的天数`);
    console.log(`  2025年内的天数: ${daysIn2025}天`);
    
    // Step 4: 分析2025年的月份结构
    const year2025Info = this.getLunarYearInfo(2025);
    console.log(`\nStep 4: 2025年农历结构分析`);
    console.log(`  2025年总天数: ${year2025Info.totalDays}天`);
    console.log(`  闰月: ${year2025Info.leapMonth > 0 ? year2025Info.leapMonth + '月' : '无'}`);
    console.log(`  月份天数数组: [${year2025Info.monthDays.join(', ')}]`);
    
    // Step 5: 逐月累加找到对应月份
    console.log(`\nStep 5: 逐月累加分析`);
    let remainingDays = daysIn2025;
    let foundMonth = 0;
    let foundDay = 0;
    let isLeapMonth = false;
    
    for (let i = 0; i < year2025Info.monthDays.length; i++) {
      const monthDays = year2025Info.monthDays[i];
      const isLeap = year2025Info.leapMonth > 0 && i === year2025Info.leapMonth;
      const monthNum = isLeap ? year2025Info.leapMonth : (i > year2025Info.leapMonth ? i : i + 1);
      const monthName = isLeap ? `闰${monthNum}月` : `${monthNum}月`;
      
      console.log(`  ${monthName}: ${monthDays}天, 剩余: ${remainingDays}天`);
      
      if (remainingDays < monthDays) {
        foundMonth = monthNum;
        foundDay = remainingDays + 1;
        isLeapMonth = isLeap;
        console.log(`    ✅ 找到目标: ${monthName}${foundDay}日`);
        break;
      }
      
      remainingDays -= monthDays;
    }
    
    // Step 6: 结果汇总
    console.log(`\nStep 6: 最终结果`);
    console.log(`  农历年份: 2025`);
    console.log(`  农历月份: ${foundMonth}`);
    console.log(`  农历日期: ${foundDay}`);
    console.log(`  闰月: ${isLeapMonth ? '是' : '否'}`);
    
    // Step 7: 验证分析
    console.log(`\nStep 7: 验证分析`);
    console.log(`  期望结果: 2025年七月十八`);
    console.log(`  实际结果: 2025年${foundMonth}月${foundDay}日`);
    
    if (foundMonth === 7 && foundDay === 18) {
      console.log(`  ✅ 结果正确！`);
    } else {
      console.log(`  ❌ 结果错误`);
      console.log(`  月份差异: ${foundMonth - 7}`);
      console.log(`  日期差异: ${foundDay - 18}`);
      
      // 分析可能的原因
      console.log(`\n  可能的原因分析:`);
      console.log(`  1. 2025年春节日期可能不准确`);
      console.log(`  2. 农历年天数分配可能需要调整`);
      console.log(`  3. 闰月位置可能影响计算`);
    }
    
    return {
      totalDaysFrom1900To2024,
      daysIn2025,
      foundMonth,
      foundDay,
      isLeapMonth
    };
  }

  // 验证2025年春节日期
  static validate2025SpringFestival() {
    console.log(`\n=== 验证2025年春节日期 ===`);
    
    // 已知2025年春节是1月29日
    const springFestival2025 = new Date(2025, 0, 29);
    const baseDate = new Date(1900, 0, 31);
    
    const daysFromBase = Math.floor((springFestival2025.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    console.log(`2025年春节: ${springFestival2025.toLocaleDateString()}`);
    console.log(`距离1900年1月31日: ${daysFromBase}天`);
    
    // 计算我们的数据是否匹配
    let calculatedDays = 0;
    for (let year = 1900; year < 2025; year++) {
      calculatedDays += this.REAL_LUNAR_YEAR_DAYS.get(year);
    }
    
    console.log(`我们的数据计算: ${calculatedDays}天`);
    console.log(`实际天数差: ${daysFromBase}天`);
    console.log(`差异: ${Math.abs(calculatedDays - daysFromBase)}天`);
    
    if (Math.abs(calculatedDays - daysFromBase) <= 1) {
      console.log(`✅ 春节日期验证通过`);
    } else {
      console.log(`❌ 春节日期验证失败`);
      console.log(`需要调整${Math.abs(calculatedDays - daysFromBase)}天的误差`);
    }
    
    return {
      actualDays: daysFromBase,
      calculatedDays,
      difference: Math.abs(calculatedDays - daysFromBase)
    };
  }

  // 运行完整分析
  static runCompleteAnalysis() {
    console.log("=== 2025年9月9日农历计算详细分析 ===");
    console.log("目标: 找出为什么显示'四月初十'而不是'七月十八'\n");
    
    const springValidation = this.validate2025SpringFestival();
    const calculationAnalysis = this.analyzeCalculationProcess();
    
    console.log(`\n=== 分析总结 ===`);
    console.log(`春节验证差异: ${springValidation.difference}天`);
    console.log(`月份计算结果: ${calculationAnalysis.foundMonth}月${calculationAnalysis.foundDay}日`);
    console.log(`期望结果: 7月18日`);
    
    if (calculationAnalysis.foundMonth === 7 && calculationAnalysis.foundDay === 18) {
      console.log(`✅ 算法正确`);
    } else {
      console.log(`❌ 算法需要调整`);
      console.log(`建议: 根据春节日期差异调整年天数分配`);
    }
    
    return {
      springValidation,
      calculationAnalysis
    };
  }
}

// 运行分析
DetailedCalculationAnalysis.runCompleteAnalysis();