/**
 * 网络访问工具 - 使用Node.js访问百度搜索农历信息
 */

const https = require('https');
const http = require('http');

class WebAccessTool {
  
  /**
   * 访问百度搜索
   * @param query 搜索查询
   * @returns Promise<string> 搜索结果
   */
  static async searchBaidu(query) {
    return new Promise((resolve, reject) => {
      const encodedQuery = encodeURIComponent(query);
      const options = {
        hostname: 'www.baidu.com',
        port: 443,
        path: `/s?wd=${encodedQuery}`,
        method: 'GET',
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
        }
      };
      
      const req = https.request(options, (res) => {
        let data = '';
        
        res.on('data', (chunk) => {
          data += chunk;
        });
        
        res.on('end', () => {
          resolve(data);
        });
      });
      
      req.on('error', (error) => {
        reject(error);
      });
      
      req.end();
    });
  }
  
  /**
   * 提取搜索结果中的有用信息
   * @param html 百度搜索结果的HTML
   * @returns 提取的信息
   */
  static extractSearchResults(html) {
    const results = [];
    
    // 简单的标题提取
    const titleRegex = /<title>(.*?)<\/title>/i;
    const titleMatch = html.match(titleRegex);
    if (titleMatch) {
      results.push(`页面标题: ${titleMatch[1]}`);
    }
    
    // 提取搜索结果
    const resultRegex = /<div class="result c-container[^>]*>.*?<h3 class="t"[^>]*>.*?<a[^>]*>(.*?)<\/a>.*?<\/div>/gis;
    const matches = html.match(resultRegex);
    
    if (matches) {
      results.push('搜索结果摘要:');
      matches.slice(0, 5).forEach((match, index) => {
        // 提取标题文本
        const titleText = match.replace(/<[^>]*>/g, '').replace(/\s+/g, ' ').trim();
        if (titleText.length > 0 && titleText.length < 200) {
          results.push(`${index + 1}. ${titleText}`);
        }
      });
    }
    
    return results;
  }
  
  /**
   * 搜索2025年9月9日的农历信息
   */
  static async searchLunarInfo() {
    try {
      console.log('正在搜索2025年9月9日的农历信息...');
      
      const query = '2025年9月9日 农历';
      const html = await this.searchBaidu(query);
      
      console.log('搜索完成，正在提取结果...');
      const results = this.extractSearchResults(html);
      
      console.log('\n=== 搜索结果 ===');
      results.forEach(result => {
        console.log(result);
      });
      
      // 保存原始HTML到文件以便进一步分析
      const fs = require('fs');
      fs.writeFileSync('baidu_search_result.html', html, 'utf8');
      console.log('\n原始HTML已保存到 baidu_search_result.html');
      
      return results;
      
    } catch (error) {
      console.error('搜索失败:', error.message);
      return [];
    }
  }
  
  /**
   * 测试网络连接
   */
  static async testConnection() {
    try {
      console.log('测试网络连接...');
      
      const options = {
        hostname: 'www.baidu.com',
        port: 443,
        path: '/',
        method: 'GET',
        headers: {
          'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
        }
      };
      
      const req = https.request(options, (res) => {
        console.log(`✅ 连接成功！状态码: ${res.statusCode}`);
        console.log(`响应头: ${JSON.stringify(res.headers, null, 2)}`);
      });
      
      req.on('error', (error) => {
        console.error('❌ 连接失败:', error.message);
      });
      
      req.end();
      
    } catch (error) {
      console.error('❌ 测试失败:', error.message);
    }
  }
}

// 使用示例
if (require.main === module) {
  // 如果直接运行此文件，执行搜索
  WebAccessTool.searchLunarInfo().catch(console.error);
}

module.exports = WebAccessTool;