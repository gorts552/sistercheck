import { catchAsyncError } from "../../utils/api.catcher";
import { ApiResponse } from "../../utils/api.response";
import { CombinedRequest } from "../../types/auth";
import { CrystalAIService } from "./service";

const crystalAIService = new CrystalAIService();

// Type guard to check if user is a regular user
function isRegularUser(user: any): user is { _id: string } {
  return user && '_id' in user;
}

// Type guard to check if user is a patient
function isPatient(user: any): user is { patientId: string } {
  return user && 'patientId' in user;
}

// Helper function to get user ID
function getUserId(user: any): string | null {
  if (isRegularUser(user)) {
    return user._id;
  } else if (isPatient(user)) {
    return user.patientId;
  }
  return null;
}

/**
 * Send a message to Crystal AI and get a response
 */
export const talkToCrystal = catchAsyncError<CombinedRequest>(async (req, res) => {
  console.log("🤖 Crystal AI: Received request to /talk");
  console.log("🤖 Crystal AI: User object:", req.user);
  console.log("🤖 Crystal AI: Body:", req.body);
  
  const { message, sessionId } = req.body;
  if (!message) {
    console.log("🤖 Crystal AI: No message provided");
    return new ApiResponse(400, "Message is required").send(res);
  }
  
  // Get the appropriate user ID (either regular user or patient)
  const userId = getUserId(req.user);
  if (!userId) {
    console.log("🤖 Crystal AI: No user ID found");
    return new ApiResponse(401, "User ID not found").send(res);
  }
  
  console.log("🤖 Crystal AI: Processing message:", message);
  console.log("🤖 Crystal AI: Using user ID:", userId);
  const result = await crystalAIService.sendMessage(userId, message, sessionId);
  console.log("🤖 Crystal AI: Service result:", result);
  
  return new ApiResponse(200, "Crystal AI response", result).send(res);
});

/**
 * Get all chat sessions for the user
 */
export const getSessions = catchAsyncError<CombinedRequest>(async (req, res) => {
  console.log("🤖 Crystal AI: Getting sessions for user object:", req.user);
  
  // Get the appropriate user ID (either regular user or patient)
  const userId = getUserId(req.user);
  if (!userId) {
    console.log("🤖 Crystal AI: No user ID found");
    return new ApiResponse(401, "User ID not found").send(res);
  }
  
  console.log("🤖 Crystal AI: Using user ID:", userId);
  const sessions = await crystalAIService.getUserSessions(userId);
  return new ApiResponse(200, "Sessions retrieved", { sessions }).send(res);
});

/**
 * Get a session with its messages
 */
export const getSessionWithMessages = catchAsyncError<CombinedRequest>(async (req, res) => {
  const { sessionId } = req.params;
  console.log("🤖 Crystal AI: Getting session with messages:", sessionId);
  
  // Get the appropriate user ID (either regular user or patient)
  const userId = getUserId(req.user);
  if (!userId) {
    console.log("🤖 Crystal AI: No user ID found");
    return new ApiResponse(401, "User ID not found").send(res);
  }
  
  console.log("🤖 Crystal AI: Using user ID:", userId);
  const data = await crystalAIService.getSessionWithMessages(sessionId, userId);
  return new ApiResponse(200, "Session and messages retrieved", data).send(res);
});

/**
 * Delete a session and its messages
 */
export const deleteSession = catchAsyncError<CombinedRequest>(async (req, res) => {
  const { sessionId } = req.params;
  console.log("🤖 Crystal AI: Deleting session:", sessionId);
  
  // Get the appropriate user ID (either regular user or patient)
  const userId = getUserId(req.user);
  if (!userId) {
    console.log("🤖 Crystal AI: No user ID found");
    return new ApiResponse(401, "User ID not found").send(res);
  }
  
  console.log("🤖 Crystal AI: Using user ID:", userId);
  const result = await crystalAIService.deleteSession(sessionId, userId);
  return new ApiResponse(200, result.message).send(res);
}); 