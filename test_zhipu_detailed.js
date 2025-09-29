// 测试更严格的200字要求
const https = require('https');

const apiKey = '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd';
const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

// 更强调字数要求的prompt
const prompt = `你是一个专业的祝福语生成助手。请为以下联系人生成一段200字的生日祝福语（必须严格达到200字，不能少于190字）：

联系人信息：
- 姓名：李明
- 关系：大学同学
- 年龄：25岁
- 性别：男性

用户描述：大学校友

重要要求：
1. 必须写满200字（约190-210字之间）
2. 内容要丰富详细，包含：
   - 对大学时光的回忆
   - 对友情的珍惜
   - 对生日的祝福
   - 对未来的美好祝愿
   - 具体的生活祝福
3. 语言要温馨、真诚、有情感
4. 包含适当的表情符号

请确保字数达到200字左右，内容要充实饱满，不要过于简洁。`;

const requestData = JSON.stringify({
  model: 'glm-4-flash',
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 800,  // 进一步增加token限制
  temperature: 0.7,
  top_p: 0.9
});

const options = {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(requestData)
  }
};

console.log('Testing with stricter 200-word requirement...');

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
        console.log('Generated Content:');
        console.log('=' * 50);
        console.log(content);
        console.log('=' * 50);
        console.log('Content Length:', content.length + ' characters');
        console.log('Completion Tokens:', response.usage.completion_tokens);

        // 字数分析
        if (content.length >= 190 && content.length <= 210) {
          console.log('✅ 字数要求达标 (190-210字)');
        } else if (content.length >= 180) {
          console.log('⚠️ 字数接近但未达标 (180+字)');
        } else {
          console.log('❌ 字数严重不足 (<180字)');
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