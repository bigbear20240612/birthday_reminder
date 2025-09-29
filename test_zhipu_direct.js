// 直接测试智谱AI API连接
const https = require('https');

const apiKey = '038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd';
const url = 'https://open.bigmodel.cn/api/paas/v4/chat/completions';

const requestData = JSON.stringify({
  model: 'glm-4-flash',
  messages: [
    {
      role: 'user',
      content: '请为我的大学校友生成一段200字的生日祝福语，要求温馨友好，体现同学情深。'
    }
  ],
  max_tokens: 500,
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

console.log('Testing 智谱AI API...');
console.log('URL:', url);
console.log('Request Data:', requestData);

const req = https.request(url, options, (res) => {
  console.log('Status Code:', res.statusCode);
  console.log('Headers:', res.headers);

  let data = '';
  res.on('data', (chunk) => {
    data += chunk;
  });

  res.on('end', () => {
    console.log('Response:', data);
    try {
      const response = JSON.parse(data);
      if (response.choices && response.choices[0] && response.choices[0].message) {
        const content = response.choices[0].message.content;
        console.log('Generated Content:', content);
        console.log('Content Length:', content.length);
      }
    } catch (e) {
      console.log('Failed to parse JSON response');
    }
  });
});

req.on('error', (error) => {
  console.error('Request Error:', error);
});

req.write(requestData);
req.end();