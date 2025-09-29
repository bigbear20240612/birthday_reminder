/**
 * 解析农历API的JSON响应
 */

const https = require('https');
const zlib = require('zlib');

class LunarAPIClient {
  
  /**
   * 访问农历API并解析JSON响应
   */
  static async getLunarInfo() {
    try {
      console.log('正在获取农历信息...');
      
      const url = 'https://www.sojson.com/open/api/lunar/json.shtml?date=2025-09-09';
      
      const data = await this.makeRequest(url);
      
      // 尝试解析JSON
      try {
        const jsonData = JSON.parse(data);
        console.log('=== 农历API响应 ===');
        console.log(JSON.stringify(jsonData, null, 2));
        
        // 提取关键信息
        if (jsonData.data) {
          console.log('\n=== 农历信息 ===');
          console.log(`公历: ${jsonData.data.gregoriandate}`);
          console.log(`农历: ${jsonData.data.lunardate}`);
          console.log(`年份: ${jsonData.data.chineseyear}`);
          console.log(`月份: ${jsonData.data.chinesemonth}`);
          console.log(`日期: ${jsonData.data.chinesedate}`);
          console.log(`生肖: ${jsonData.data.chinesezodiac}`);
          console.log(`节日: ${jsonData.data.festival || '无'}`);
        }
        
        return jsonData;
        
      } catch (parseError) {
        console.log('JSON解析失败，显示原始响应:');
        console.log(data.substring(0, 500));
        return null;
      }
      
    } catch (error) {
      console.error('获取农历信息失败:', error.message);
      return null;
    }
  }
  
  /**
   * 发送HTTP请求
   */
  static async makeRequest(url) {
    return new Promise((resolve, reject) => {
      const urlObj = new URL(url);
      const options = {
        hostname: urlObj.hostname,
        port: urlObj.port || 443,
        path: urlObj.pathname + urlObj.search,
        method: 'GET',
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
          'Accept': 'application/json, text/plain, */*',
          'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
          'Accept-Encoding': 'gzip, deflate, br',
          'Connection': 'keep-alive'
        }
      };
      
      const req = https.request(options, (res) => {
        let data = [];
        
        res.on('data', (chunk) => {
          data.push(chunk);
        });
        
        res.on('end', () => {
          const buffer = Buffer.concat(data);
          
          // 处理gzip压缩
          if (res.headers['content-encoding'] === 'gzip') {
            zlib.gunzip(buffer, (err, result) => {
              if (err) {
                reject(err);
              } else {
                resolve(result.toString());
              }
            });
          } else {
            resolve(buffer.toString());
          }
        });
      });
      
      req.on('error', (error) => {
        reject(error);
      });
      
      req.setTimeout(10000, () => {
        req.destroy();
        reject(new Error('请求超时'));
      });
      
      req.end();
    });
  }
  
  /**
   * 验证多个日期
   */
  static async verifyMultipleDates() {
    const dates = [
      '2025-01-29', // 春节
      '2025-09-09', // 目标日期
      '2025-12-31'  // 年底
    ];
    
    for (const date of dates) {
      console.log(`\n验证日期: ${date}`);
      try {
        const url = `https://www.sojson.com/open/api/lunar/json.shtml?date=${date}`;
        const data = await this.makeRequest(url);
        
        try {
          const jsonData = JSON.parse(data);
          if (jsonData.data) {
            console.log(`公历: ${jsonData.data.gregoriandate}`);
            console.log(`农历: ${jsonData.data.lunardate}`);
            console.log(`中文: ${jsonData.data.chineseyear}年${jsonData.data.chinesemonth}${jsonData.data.chinesedate}`);
          }
        } catch (parseError) {
          console.log('解析失败');
        }
        
      } catch (error) {
        console.log(`验证失败: ${error.message}`);
      }
    }
  }
}

// 运行验证
console.log('=== 农历API验证工具 ===');
LunarAPIClient.getLunarInfo().then(() => {
  console.log('\n=== 验证多个日期 ===');
  return LunarAPIClient.verifyMultipleDates();
}).catch(console.error);