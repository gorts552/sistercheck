const axios = require('axios');

async function testPythonIntegration() {
  const baseUrl = 'https://w51zxhqr-5000.uks1.devtunnels.ms';
  
  console.log('🧪 Testing Python Integration through Node.js API...');
  
  try {
    // Test health check
    console.log('\n1. Testing health check...');
    const healthResponse = await axios.get(`${baseUrl}/python-integration/health`);
    console.log('✅ Health check successful:', healthResponse.data);
    
    // Test patients endpoint
    console.log('\n2. Testing patients endpoint...');
    const patientsResponse = await axios.get(`${baseUrl}/python-integration/patients?page=1&limit=5`);
    console.log('✅ Patients endpoint successful:', patientsResponse.data);
    
    // Test model info
    console.log('\n3. Testing model info...');
    const modelResponse = await axios.get(`${baseUrl}/python-integration/model-info`);
    console.log('✅ Model info successful:', modelResponse.data);
    
    console.log('\n🎉 All tests passed! Python integration is working correctly.');
    
  } catch (error) {
    console.error('❌ Test failed:', error.response?.data || error.message);
  }
}

testPythonIntegration(); 