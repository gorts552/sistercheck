import { Router } from "express";
import * as Controller from "./controller";
import { authUser } from "../../middleware/auth/auth-user";
import { authPatient } from "../../middleware/auth/auth-patient";

const router = Router();

// Test route without authentication
router.get("/test", (req, res) => {
  console.log("🤖 Crystal AI: Test route hit");
  res.json({ message: "Crystal AI routes are working!" });
});

// Custom middleware to handle both user and patient authentication
const authUserOrPatient = async (req: any, res: any, next: any) => {
  console.log("🤖 Crystal AI: Checking authentication...");
  
  try {
    // Try user authentication first
    let token = req.cookies?.token;
    if (!token && req.headers.authorization && req.headers.authorization.startsWith('Bearer ')) {
      token = req.headers.authorization.split(' ')[1];
    }

    if (!token) {
      return res.status(401).json({
        success: false,
        message: "Access denied. No token provided."
      });
    }

    const jwt = require('jsonwebtoken');
    const { JWT_SECRET } = require('../../config/env');
    const User = require('../../routes/users/model').default;
    const { Patient } = require('../../routes/patients/model');

    try {
      // Try to decode as user token
      const decoded = jwt.verify(token, JWT_SECRET) as { id: string };
      const user = await User.findById(decoded.id).lean();
      
      if (user) {
        console.log("🤖 Crystal AI: User authentication successful");
        req.user = user;
        return next();
      }
    } catch (userError) {
      console.log("🤖 Crystal AI: User auth failed, trying patient auth...");
    }

    try {
      // Try to decode as patient token
      const decoded = jwt.verify(token, JWT_SECRET) as { patientId: string; type: string };
      
      if (decoded.type === 'patient') {
        const patient = await Patient.findById(decoded.patientId).lean();
        
        if (patient) {
          console.log("🤖 Crystal AI: Patient authentication successful");
          req.user = {
            patientId: patient._id,
            email: patient.email,
            type: 'patient'
          };
          return next();
        }
      }
    } catch (patientError) {
      console.log("🤖 Crystal AI: Patient auth failed");
    }

    console.log("🤖 Crystal AI: Both user and patient auth failed");
    return res.status(401).json({
      success: false,
      message: "Unauthorized - both user and patient authentication failed"
    });
  } catch (error) {
    console.log("🤖 Crystal AI: Authentication error:", error);
    return res.status(401).json({
      success: false,
      message: "Authentication error"
    });
  }
};

router.use(authUserOrPatient);

// Send a message to Crystal AI
router.post("/talk", Controller.talkToCrystal);

// Get all chat sessions for the user
router.get("/sessions", Controller.getSessions);

// Get a session with its messages
router.get("/sessions/:sessionId", Controller.getSessionWithMessages);

// Delete a session and its messages
router.delete("/sessions/:sessionId", Controller.deleteSession);

export default router; 