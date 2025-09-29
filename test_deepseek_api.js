// 测试DeepSeek API是否能正常调用
const https = require('https');

const apiKey = 'sk-6b012dff56c7477890de2d62935b8173';
const url = 'https://api.deepseek.com/v1/chat/completions';

const prompt = `我正在为我的联系人生成生日祝福语。

联系人信息：
- 姓名：李明
- 关系：大学同学
- 年龄：25岁
- 性别：男性

用户描述的情感和内容：
大学校友

请根据以上描述，转换为真实、富有情感的祝福语内容。

【重要：字数要求】请严格按照以下结构写满200字：
- 第一部分（约60字）：回忆和描述你们的关系
- 第二部分（约80字）：生日祝福的具体内容
- 第三部分（约60字）：对未来的美好祝愿

请确保内容丰富详细，每个部分都要充分展开，总字数必须达到200字左右（不少于180字）。

生成要求：
1. 风格：温馨祝福
2. 场合：生日庆祝
3. 语言：中文
4. 长度：200字
5. 包含适当的表情符号
6. 真诚、个性化、有温度

⚠️ 重要提醒：请务必写满200字，内容要详细充实，不要过于简洁！
请直接输出祝福语内容，不需要其他说明文字。`;

const requestData = JSON.stringify({
  model: 'deepseek-chat',
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 2000,
  temperature: 0.8,
  top_p: 0.8
});

const options = {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(requestData)
  }
};

console.log('Testing DeepSeek API with corrected URL...');
console.log('URL:', url);

const req = https.request(url, options, (res) => {
  console.log('Status Code:', res.statusCode);

  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    try {
      const response = JSON.parse(data);

      if (response.error) {
        console.log('❌ API Error:', response.error);
        return;
      }

      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('✅ API Call Successful!');
        console.log('Generated Content:');
        console.log('='.repeat(60));
        console.log(content);
        console.log('='.repeat(60));
        console.log('Content Length:', content.length + ' characters');

        if (response.usage) {
          console.log('Completion Tokens:', response.usage.completion_tokens);
          console.log('Total Tokens:', response.usage.total_tokens);
        }

        // 字数评估
        if (content.length >= 180 && content.length <= 220) {
          console.log('🎉 Excellent! 字数完美达标 (180-220字)');
        } else if (content.length >= 150) {
          console.log('✅ Good! 字数基本达标 (150+字)');
        } else {
          console.log('⚠️ 字数仍需改进 (<150字)');
        }
      } else {
        console.log('❌ Unexpected response format:', response);
      }
    } catch (e) {
      console.log('❌ Failed to parse JSON:', e.message);
      console.log('Raw response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('❌ Request Error:', error);
});

req.write(requestData);
req.end();