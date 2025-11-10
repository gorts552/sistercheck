import { Router } from 'express';
import {
  getPatientsFromPython,
  searchPatientsFromPython,
  predictFromPython,
  generateCareTemplateFromPython,
  getPatientCareTemplateFromPython,
  getRiskAssessmentFromPython,
  getCostEstimationFromPython,
  getInventoryStatusFromPython,
  healthCheckFromPython,
} from './controller';

const router = Router();

// Patient Management Routes
router.get('/patients', getPatientsFromPython);
router.get('/search-patients', searchPatientsFromPython);

// Predictions and Analysis Routes
router.post('/predict', predictFromPython);
router.post('/care-template', generateCareTemplateFromPython);
router.get('/patient/:patientId/care-template', getPatientCareTemplateFromPython);

// Risk Assessment and Analysis Routes
router.post('/risk-assessment', getRiskAssessmentFromPython);
router.post('/cost-estimation', getCostEstimationFromPython);
router.post('/inventory-status', getInventoryStatusFromPython);

// System and Health Routes
router.get('/health', healthCheckFromPython);

export default router; 