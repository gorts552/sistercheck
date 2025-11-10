import { Request, Response } from 'express';
import { catchAsyncError } from '../../utils/api.catcher';
import { ApiResponse } from '../../utils/api.response';
import { pythonProxyService } from '../../services/python-proxy.service';

// Patient Management
export const getPatientsFromPython = catchAsyncError(async (req: Request, res: Response) => {
  const { page = 1, limit = 10 } = req.query;
  
  console.log('🐍 Python Integration: Getting patients from Python API');
  const result = await pythonProxyService.getPatients(Number(page), Number(limit));
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get patients from Python API', { error: result.error }).send(res);
  }
});

export const searchPatientsFromPython = catchAsyncError(async (req: Request, res: Response) => {
  const { q, type } = req.query;
  
  if (!q || !type) {
    return new ApiResponse(400, 'Query and type parameters are required').send(res);
  }
  
  console.log('🐍 Python Integration: Searching patients from Python API');
  const result = await pythonProxyService.searchPatients(String(q), String(type));
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to search patients from Python API', { error: result.error }).send(res);
  }
});

// Predictions and Analysis
export const predictFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Making prediction request');
  const result = await pythonProxyService.predict(req.body);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get prediction from Python API', { error: result.error }).send(res);
  }
});

export const generateCareTemplateFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Generating care template');
  const result = await pythonProxyService.generateCareTemplate(req.body);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to generate care template from Python API', { error: result.error }).send(res);
  }
});

export const getPatientCareTemplateFromPython = catchAsyncError(async (req: Request, res: Response) => {
  const { patientId } = req.params;
  
  console.log('🐍 Python Integration: Getting patient care template');
  const result = await pythonProxyService.getPatientCareTemplate(patientId);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get patient care template from Python API', { error: result.error }).send(res);
  }
});

export const getRiskAssessmentFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Risk assessment request body:', req.body);
  
  // Extract the patient data from the answers field
  const patientData = req.body.answers || req.body;
  console.log('🐍 Python Integration: Sending patient data to Python:', patientData);
  
  const result = await pythonProxyService.getRiskAssessment(patientData);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get risk assessment from Python API', { error: result.error }).send(res);
  }
});

export const getCostEstimationFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Cost estimation request body:', req.body);
  
  // Extract the patient data from the answers field if it exists
  const patientData = req.body.answers || req.body;
  console.log('🐍 Python Integration: Sending patient data to Python:', patientData);
  
  const result = await pythonProxyService.getCostEstimation(patientData);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get cost estimation from Python API', { error: result.error }).send(res);
  }
});

export const getInventoryStatusFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Inventory status request body:', req.body);
  
  // Extract the patient data from the answers field if it exists
  const patientData = req.body.answers || req.body;
  console.log('🐍 Python Integration: Sending patient data to Python:', patientData);
  
  const result = await pythonProxyService.getInventoryStatus(patientData);
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Failed to get inventory status from Python API', { error: result.error }).send(res);
  }
});

// Health Check
export const healthCheckFromPython = catchAsyncError(async (req: Request, res: Response) => {
  console.log('🐍 Python Integration: Health check request');
  const result = await pythonProxyService.healthCheck();
  
  if (result.success) {
    // Preserve exact Python response format
    return res.status(200).json(result.data);
  } else {
    return new ApiResponse(500, 'Python API is not healthy', { error: result.error }).send(res);
  }
}); 