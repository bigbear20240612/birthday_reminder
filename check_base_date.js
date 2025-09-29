/**
 * 检查基准日期问题
 */

class BaseDateChecker {
  
  /**
   * 检查不同的基准日期
   */
  static checkDifferentBaseDates() {
    console.log('=== 检查不同基准日期的影响 ===\n');
    
    // 我们当前使用的基准日期
    const currentBase = new Date(1900, 0, 31); // 1900年1月31日
    console.log(`当前基准日期: ${currentBase.toISOString().split('T')[0]}`);
    
    // 检查2025年春节到基准日期的天数
    const springFestival = new Date(2025, 0, 29); // 2025年1月29日
    const daysToSpring = Math.floor((springFestival.getTime() - currentBase.getTime()) / (24 * 60 * 60 * 1000));
    console.log(`到2025年春节的天数: ${daysToSpring} 天`);
    
    // 检查如果基准日期是1900年1月1日
    const base1900_01_01 = new Date(1900, 0, 1);
    const daysToSpringFrom1900 = Math.floor((springFestival.getTime() - base1900_01_01.getTime()) / (24 * 60 * 60 * 1000));
    console.log(`从1900-01-01到2025年春节的天数: ${daysToSpringFrom1900} 天`);
    
    // 检查如果基准日期是1899年12月31日
    const base1899_12_31 = new Date(1899, 11, 31);
    const daysToSpringFrom1899 = Math.floor((springFestival.getTime() - base1899_12_31.getTime()) / (24 * 60 * 60 * 1000));
    console.log(`从1899-12-31到2025年春节的天数: ${daysToSpringFrom1899} 天`);
    
    console.log('\n=== 分析 ===');
    console.log('如果我们的计算结果是七月十七，但实际是七月十八，');
    console.log('说明我们的计算少了一天。这可能是由于:');
    console.log('1. 基准日期选择不当');
    console.log('2. 日期计算逻辑有误');
    console.log('3. 月份天数分配需要调整');
    
    return {
      currentBase: currentBase.toISOString().split('T')[0],
      daysToSpring: daysToSpring,
      daysToSpringFrom1900: daysToSpringFrom1900,
      daysToSpringFrom1899: daysToSpringFrom1899
    };
  }
  
  /**
   * 验证已知的农历转换结果
   */
  static verifyKnownConversions() {
    console.log('\n=== 验证已知转换结果 ===');
    
    // 根据权威资料，2025年9月9日应该是七月十八
    console.log('权威资料显示:');
    console.log('2025年9月9日 → 2025年七月十八');
    console.log('我们的算法计算: 2025年9月9日 → 2025年七月十七');
    console.log('差异: 少1天');
    
    // 如果我们的算法少1天，那么可能需要调整基准日期或月份天数
    console.log('\n可能的解决方案:');
    console.log('1. 将基准日期从1900-01-31改为1900-01-30');
    console.log('2. 或者将某个月份的天数增加1天');
    console.log('3. 或者调整闰月的天数分配');
  }
}

// 运行检查
BaseDateChecker.checkDifferentBaseDates();
BaseDateChecker.verifyKnownConversions();