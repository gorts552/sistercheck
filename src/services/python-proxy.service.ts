import axios from 'axios';

export class PythonProxyService {
  private pythonBaseUrl: string;

  constructor() {
    // Use local Python server URL
    // this.pythonBaseUrl = 'http://localhost:5001';
     this.pythonBaseUrl = 'https://jellyfish-python-amg9c.ondigitalocean.app';
  }

  async makeRequest(endpoint: string, method: string = 'GET', data?: any, params?: any): Promise<any> {
    try {
      const url = `${this.pythonBaseUrl}${endpoint}`;
      const config = {
        method: method.toLowerCase(),
        url,
        data: method !== 'GET' ? data : undefined,
        params: method === 'GET' ? params : undefined,
        headers: {
          'Content-Type': 'application/json',
        },
        timeout: 10000, // 10 second timeout
      };

      console.log(`🐍 Python Integration: Making ${method} request to ${url}`);
      console.log(`🐍 Python Integration: Request data:`, data);
      console.log(`🐍 Python Integration: Request params:`, params);

      const response = await axios(config);
      
      console.log(`🐍 Python Integration: Response status: ${response.status}`);
      console.log(`🐍 Python Integration: Response data:`, response.data);

      return {
        success: true,
        data: response.data,
        status: response.status,
      };
    } catch (error: any) {
      console.error('🐍 Python Integration: Request failed:', error);
      console.error('🐍 Python Integration: Error details:', {
        message: error?.message,
        status: error?.response?.status,
        data: error?.response?.data,
      });
      
      return {
        success: false,
        error: error?.message || 'Unknown error',
        status: error?.response?.status || 500,
        details: error?.response?.data || null,
      };
    }
  }

  // Patient Management
  async getPatients(page: number = 1, limit: number = 10): Promise<any> {
    return this.makeRequest('/patients', 'GET', undefined, { page, limit });
  }

  async searchPatients(query: string, type: string): Promise<any> {
    return this.makeRequest('/search-patients', 'GET', undefined, { q: query, type });
  }

  // Predictions and Analysis
  async predict(data: any): Promise<any> {
    return this.makeRequest('/predict', 'POST', data);
  }

  async generateCareTemplate(data: any): Promise<any> {
    return this.makeRequest('/care-template', 'POST', data);
  }

  async getRiskAssessment(data: any): Promise<any> {
    return this.makeRequest('/risk-assessment', 'POST', data);
  }

  async getCostEstimation(data: any): Promise<any> {
    return this.makeRequest('/cost-estimation', 'POST', data);
  }

  async getInventoryStatus(data: any): Promise<any> {
    return this.makeRequest('/inventory-status', 'POST', data);
  }

  async getPatientCareTemplate(patientId: string): Promise<any> {
    return this.makeRequest(`/patient/${patientId}/care-template`, 'GET');
  }

  // Health Check
  async healthCheck(): Promise<any> {
    return this.makeRequest('/health', 'GET');
  }
}

export const pythonProxyService = new PythonProxyService(); 