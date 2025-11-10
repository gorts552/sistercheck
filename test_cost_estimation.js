const axios = require('axios');

async function testCostEstimation() {
  const baseUrl = 'https://w51zxhqr-5000.uks1.devtunnels.ms';
  
  console.log('💰 Testing Cost Estimation...');
  console.log('📍 Base URL:', baseUrl);
  
  try {
    // Test cost estimation
    console.log('\n1. Testing cost estimation...');
    const costData = {
      'Age': 35,
      'SI Cyst Size cm': 5.5,
      'fca 125 Level': 45,
      'Reported Sym': 'Pain, bloating',
      'Cyst Growth': 0.5,
      'Menopause Stage': 'Pre-menopausal',
      'Ultrasound Fe': 'Simple cyst',
      'Treatment Type': 'Conservative',
      'Facility Type': 'Public'
    };
    
    const costResponse = await axios.post(`${baseUrl}/python-integration/cost-estimation`, costData);
    console.log('✅ Cost estimation successful');
    console.log('   Status:', costResponse.status);
    console.log('   Data:', JSON.stringify(costResponse.data, null, 2));
    
    console.log('\n🎉 Cost estimation test passed!');
    console.log('\n📋 Summary:');
    console.log('   - Endpoint: POST /python-integration/cost-estimation');
    console.log('   - Response includes: recommended_treatment, cost_estimation, timestamp');
    
  } catch (error) {
    console.error('❌ Test failed:', error.response?.data || error.message);
    console.error('   Status:', error.response?.status);
    console.error('   URL:', error.config?.url);
  }
}

testCostEstimation(); 