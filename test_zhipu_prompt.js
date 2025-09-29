// 测试使用应用相同prompt格式的智谱AI调用
const https = require('https');

const apiKey = '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd';
const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

// 模拟应用的prompt构建
const prompt = `我正在为我的联系人生成生日祝福语。

联系人信息：
- 姓名：李明
- 关系：大学同学
- 年龄：25岁
- 性别：男性

用户描述的情感和内容：
大学校友

请根据以上描述，转换为真实、富有情感的祝福语内容。

生成要求：
1. 风格：温馨祝福
2. 场合：生日庆祝
3. 语言：中文
4. 长度：200字左右
5. 包含适当的表情符号
6. 在祝福语中体现年龄信息
7. 体现你们的关系
8. 真诚、个性化、有温度
9. 将用户描述的情感转换为感人的祝福语表达
10. 每次生成都要有不同的表达方式和角度
11. 避免重复常见的祝福语句式
12. 创意方向：从温暖的回忆开始
13. 语言风格：请使用流畅自然的表达
14. 多样性要求：请确保这次生成的内容与之前完全不同，采用全新的词汇、句式和表达角度

请直接输出祝福语内容，不需要其他说明文字。`;

const requestData = JSON.stringify({
  model: 'glm-4-flash',
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 600,  // 增加token数量以支持200字要求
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

console.log('Testing 智谱AI with App-style prompt...');
console.log('Request max_tokens:', 600);
console.log('Expected length: 200字左右');

const req = https.request(url, options, (res) => {
  console.log('Status Code:', res.statusCode);

  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    try {
      const response = JSON.parse(data);
      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('Generated Content:', content);
        console.log('Content Length:', content.length + ' characters');
        console.log('Completion Tokens:', response.usage.completion_tokens);
        console.log('Total Tokens:', response.usage.total_tokens);

        // 验证是否达到200字要求
        if (content.length >= 180 && content.length <= 220) {
          console.log('✅ Word count requirement met (200字左右)');
        } else {
          console.log('❌ Word count requirement NOT met');
        }
      }
    } catch (e) {
      console.log('Failed to parse JSON response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('Request Error:', error);
});

req.write(requestData);
req.end();