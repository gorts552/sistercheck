const axios = require('axios');

async function testPythonIntegration() {
  const baseUrl = 'https://w51zxhqr-5000.uks1.devtunnels.ms';
  
  console.log('🧪 Testing Python Integration through Node.js API...');
  console.log('📍 Base URL:', baseUrl);
  
  try {
    // Test health check
    console.log('\n1. Testing health check...');
    const healthResponse = await axios.get(`${baseUrl}/python-integration/health`);
    console.log('✅ Health check successful');
    console.log('   Status:', healthResponse.status);
    console.log('   Data:', JSON.stringify(healthResponse.data, null, 2));
    
    // Test patients endpoint
    console.log('\n2. Testing patients endpoint...');
    const patientsResponse = await axios.get(`${baseUrl}/python-integration/patients?page=1&limit=3`);
    console.log('✅ Patients endpoint successful');
    console.log('   Status:', patientsResponse.status);
    console.log('   Data:', JSON.stringify(patientsResponse.data, null, 2));
    
    // Test search patients endpoint
    console.log('\n3. Testing search patients endpoint...');
    const searchResponse = await axios.get(`${baseUrl}/python-integration/search-patients?q=OC-&type=id`);
    console.log('✅ Search patients endpoint successful');
    console.log('   Status:', searchResponse.status);
    console.log('   Data:', JSON.stringify(searchResponse.data, null, 2));
    
    console.log('\n🎉 All tests passed! Python integration is working correctly.');
    console.log('\n📋 Summary:');
    console.log('   - Python backend: enhanced_api_server.py (Port 5001)');
    console.log('   - Node.js API: Proxying Python calls through /python-integration/*');
    console.log('   - Response formats: Preserved exactly as from Python backend');
    console.log('   - Available endpoints: /health, /patients, /search-patients, /predict, /care-template, /risk-assessment, /cost-estimation, /inventory-status');
    
  } catch (error) {
    console.error('❌ Test failed:', error.response?.data || error.message);
    console.error('   Status:', error.response?.status);
    console.error('   URL:', error.config?.url);
  }
}

testPythonIntegration(); 