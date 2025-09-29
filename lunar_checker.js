/**
 * 尝试访问其他农历查询网站
 */

const https = require('https');

class LunarCalendarChecker {
  
  /**
   * 尝试访问农历查询网站
   */
  static async checkLunarDate() {
    const sites = [
      {
        name: '农历转换API',
        url: 'https://www.sojson.com/open/api/lunar/json.shtml',
        params: '?date=2025-09-09'
      },
      {
        name: '万年历',
        url: 'https://wannianli.tianqi.com/',
        params: '?q=2025年9月9日'
      }
    ];
    
    for (const site of sites) {
      try {
        console.log(`尝试访问: ${site.name}`);
        await this.accessSite(site.url + site.params);
      } catch (error) {
        console.log(`${site.name} 访问失败: ${error.message}`);
      }
    }
  }
  
  /**
   * 访问指定网站
   */
  static async accessSite(url) {
    return new Promise((resolve, reject) => {
      const urlObj = new URL(url);
      const options = {
        hostname: urlObj.hostname,
        port: urlObj.port || 443,
        path: urlObj.pathname + urlObj.search,
        method: 'GET',
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8',
          'Accept-Language': 'zh-CN,zh;q=0.9,en;q=0.8',
          'Accept-Encoding': 'gzip, deflate, br',
          'Connection': 'keep-alive',
          'Upgrade-Insecure-Requests': '1'
        }
      };
      
      const req = https.request(options, (res) => {
        let data = '';
        
        res.on('data', (chunk) => {
          data += chunk;
        });
        
        res.on('end', () => {
          console.log(`状态码: ${res.statusCode}`);
          console.log(`响应头: ${JSON.stringify(res.headers, null, 2)}`);
          
          if (res.statusCode === 200) {
            console.log(`响应长度: ${data.length} 字符`);
            
            // 尝试提取农历信息
            if (data.includes('农历') || data.includes('七月') || data.includes('十八')) {
              console.log('找到农历相关信息!');
              
              // 提取包含农历信息的行
              const lines = data.split('\n');
              const lunarLines = lines.filter(line => 
                line.includes('农历') || 
                line.includes('七月') || 
                line.includes('十八') ||
                line.includes('十七')
              );
              
              console.log('相关行:');
              lunarLines.slice(0, 10).forEach(line => {
                console.log(line.trim());
              });
            }
          }
          
          resolve(data);
        });
      });
      
      req.on('error', (error) => {
        reject(error);
      });
      
      req.setTimeout(5000, () => {
        req.destroy();
        reject(new Error('请求超时'));
      });
      
      req.end();
    });
  }
}

// 运行检查
LunarCalendarChecker.checkLunarDate().catch(console.error);