// 测试使用glm-4模型（非flash版本）
const https = require('https');

const apiKey = '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd';
const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

// 使用分段式提示，强制生成更长内容
const prompt = `请为我的大学同学李明（25岁男性）写一段200字的生日祝福语。

要求你按照以下结构来写，确保每部分都充分展开：

第一段（约60字）：回忆大学时光，具体描述我们的友情
第二段（约70字）：表达对他25岁生日的祝福，要具体而温馨
第三段（约70字）：对他未来的美好祝愿，要详细具体

整体要求：
- 总字数必须在190-210字之间
- 语言温馨真诚，充满感情
- 包含表情符号
- 体现大学校友的深厚友情

请现在开始写，确保内容丰富饱满，达到200字要求：`;

const requestData = JSON.stringify({
  model: 'glm-4',  // 使用完整版glm-4而非flash
  messages: [
    {
      role: 'user',
      content: prompt
    }
  ],
  max_tokens: 1000,
  temperature: 0.7
});

const options = {
  method: 'POST',
  headers: {
    'Authorization': `Bearer ${apiKey}`,
    'Content-Type': 'application/json',
    'Content-Length': Buffer.byteLength(requestData)
  }
};

console.log('Testing with glm-4 (full version) and structured prompt...');

const req = https.request(url, options, (res) => {
  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    try {
      const response = JSON.parse(data);
      console.log('Status:', res.statusCode);
      if (response.error) {
        console.log('API Error:', response.error);
        return;
      }

      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('Generated Content:');
        console.log('='.repeat(60));
        console.log(content);
        console.log('='.repeat(60));
        console.log('Content Length:', content.length + ' characters');
        console.log('Completion Tokens:', response.usage.completion_tokens);

        if (content.length >= 190 && content.length <= 210) {
          console.log('✅ 完美达标！字数在190-210字范围内');
        } else if (content.length >= 180) {
          console.log('⚠️ 接近目标，字数180+');
        } else {
          console.log('❌ 字数不足，需要改进');
        }
      }
    } catch (e) {
      console.log('Response parsing error:', e.message);
      console.log('Raw response:', data);
    }
  });
});

req.on('error', (error) => {
  console.error('Request Error:', error);
});

req.write(requestData);
req.end();