// 测试小红书风格的礼物推荐
const https = require('https');

const apiKey = 'sk-6b012dff56c7477890de2d62935b8173';
const url = 'https://api.deepseek.com/v1/chat/completions';

// 构建小红书风格的礼物推荐prompt
const currentMonth = new Date().getMonth() + 1;
let seasonalTip = '';
if (currentMonth >= 11 || currentMonth <= 2) {
  seasonalTip = '🎄 冬季特别提醒：可以考虑保暖、温馨类礼物';
} else if (currentMonth >= 3 && currentMonth <= 5) {
  seasonalTip = '🌸 春季特别提醒：可以考虑清新、活力类礼物';
} else if (currentMonth >= 6 && currentMonth <= 8) {
  seasonalTip = '☀️ 夏季特别提醒：可以考虑清爽、实用类礼物';
} else {
  seasonalTip = '🍂 秋季特别提醒：可以考虑温暖、舒适类礼物';
}

const prompt = `你是一位小红书上的生活博主，请为生日庆祝推荐实用又贴心的礼物～

🎯 推荐场景：生日庆祝
💰 预算参考：100-1000元
🎨 TA的爱好：读书、咖啡、旅行

📝 请按小红书种草文风格推荐6-8款礼物，每个推荐包含：

格式要求：
🎁 [礼物名称] - [价格区间]
💡 推荐理由：[为什么选这个]
✨ 使用场景：[什么时候用/怎么用]
🛒 购买建议：[哪里买/注意事项]

推荐要求：
- 价格实惠到高端都要有，满足不同预算
- 既要有实用性也要有仪式感
- 优先推荐当下热门/网红产品
- 包含具体品牌名或产品类型
- 考虑收礼人的年龄和性别特点
- 要有颜值担当，拍照好看
- 每个推荐控制在80字以内

请用小红书博主的轻松活泼语气，像在给闺蜜推荐一样自然～
直接开始推荐，不要额外的开头和结尾。

${seasonalTip}

生成标识：${Date.now()}-${Math.floor(Math.random() * 10000)}`;

const requestData = JSON.stringify({
  model: 'deepseek-chat',
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 1500,
  temperature: 0.8
});

const options = {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(requestData)
  }
};

console.log('🧪 测试小红书风格礼物推荐...\n');

const req = https.request(url, options, (res) => {
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    try {
      const response = JSON.parse(data);

      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('✅ 小红书风格礼物推荐生成成功！');
        console.log('=' * 60);
        console.log(content);
        console.log('=' * 60);

        // 分析推荐质量
        console.log('\n📊 推荐质量分析：');
        console.log(`📝 总字符数: ${content.length}`);
        console.log(`🎁 包含🎁符号: ${(content.match(/🎁/g) || []).length} 个`);
        console.log(`💡 包含💡符号: ${(content.match(/💡/g) || []).length} 个`);
        console.log(`✨ 包含✨符号: ${(content.match(/✨/g) || []).length} 个`);
        console.log(`🛒 包含🛒符号: ${(content.match(/🛒/g) || []).length} 个`);

        // 检查是否符合小红书风格
        const hasEmojis = content.includes('🎁') && content.includes('💡');
        const hasPriceInfo = content.includes('元') || content.includes('价格') || content.includes('¥');
        const hasRecommendations = content.includes('推荐理由') || content.includes('💡');
        const hasUsageScenarios = content.includes('使用场景') || content.includes('✨');

        console.log('\n🎯 小红书风格特征检查：');
        console.log(`✨ 使用表情符号: ${hasEmojis ? '✅' : '❌'}`);
        console.log(`💰 包含价格信息: ${hasPriceInfo ? '✅' : '❌'}`);
        console.log(`💡 有推荐理由: ${hasRecommendations ? '✅' : '❌'}`);
        console.log(`🎯 有使用场景: ${hasUsageScenarios ? '✅' : '❌'}`);

        // 测试解析功能
        console.log('\n🔍 解析测试：');
        const blocks = extractGiftBlocks(content);
        console.log(`📦 识别到 ${blocks.length} 个礼物推荐块`);
        blocks.forEach((block, index) => {
          console.log(`${index + 1}. ${block.substring(0, 50)}...`);
        });

      } else {
        console.log('❌ 响应格式异常');
      }
    } catch (e) {
      console.log('❌ JSON解析失败:', e.message);
      console.log('原始响应:', data.substring(0, 200));
    }
  });
});

req.on('error', (error) => {
  console.error('❌ 请求错误:', error);
});

req.write(requestData);
req.end();

// 模拟应用中的解析逻辑
function extractGiftBlocks(response) {
  const blocks = [];
  const lines = response.split('\n').map(line => line.trim());

  let currentBlock = '';
  let inGiftBlock = false;

  for (let i = 0; i < lines.length; i++) {
    const line = lines[i];

    // 检测礼物块开始
    if (line.startsWith('🎁') || line.includes('🎁')) {
      // 如果之前有块，先保存
      if (currentBlock.trim()) {
        blocks.push(currentBlock.trim());
      }
      currentBlock = line;
      inGiftBlock = true;
    }
    // 如果在礼物块中，继续添加相关行
    else if (inGiftBlock && (
      line.startsWith('💡') || line.startsWith('✨') || line.startsWith('🛒') ||
      line.includes('推荐理由') || line.includes('使用场景') || line.includes('购买建议')
    )) {
      currentBlock += '\n' + line;
    }
    // 遇到新的🎁或空行，结束当前块
    else if (inGiftBlock && (line === '' || lines[i + 1]?.startsWith('🎁'))) {
      if (currentBlock.trim()) {
        blocks.push(currentBlock.trim());
        currentBlock = '';
        inGiftBlock = false;
      }
    }
  }

  // 添加最后一个块
  if (currentBlock.trim()) {
    blocks.push(currentBlock.trim());
  }

  return blocks.slice(0, 8); // 最多8个推荐
}