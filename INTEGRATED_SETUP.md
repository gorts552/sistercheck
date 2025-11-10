# Integrated Python-Node.js Backend Setup

This setup integrates the Python API server with the Node.js backend, making it easier to deploy and manage.

## Architecture

```
Flutter App → Node.js API (Port 8000) → Python API (Port 5001)
```

The Node.js server acts as a proxy for the Python API, so the Flutter app only needs to communicate with one backend.

## Benefits

1. **Single Deployment**: Only need to deploy one server (Node.js)
2. **Unified Authentication**: All requests go through Node.js authentication
3. **Better Error Handling**: Node.js can handle Python server failures gracefully
4. **Simplified Network**: Flutter app only needs one API endpoint

## Setup Instructions

### 1. Install Dependencies

```bash
# Node.js dependencies
cd sistercheck-api
npm install

# Python dependencies
cd ../sistercheck-python
pip install -r requirements.txt
```

### 2. Start the Integrated Server

```bash
cd sistercheck-api
node start-integrated.js
```

This will:
- Start the Python server on port 5001
- Start the Node.js server on port 8000
- Proxy Python API calls through Node.js

### 3. API Endpoints

All Python API endpoints are now available through the Node.js server:

- `GET /python-api/patients` - Get all patients
- `GET /python-api/search-patients` - Search patients
- `POST /python-api/predict` - Make predictions
- `POST /python-api/care-template` - Generate care templates
- `GET /python-api/health` - Health check

### 4. Flutter App Configuration

The Flutter app is already configured to use the integrated approach:

- All Python API calls go through `/python-api/*` endpoints
- Uses Node.js authentication
- Single network provider for all requests

## Development Workflow

1. **Start Development**: Run `node start-integrated.js`
2. **Python Changes**: Edit files in `sistercheck-python/`
3. **Node.js Changes**: Edit files in `sistercheck-api/`
4. **Flutter Changes**: Edit files in `codeher/`

## Production Deployment

For production, you can:

1. **Docker Approach**: Create a Docker container with both Python and Node.js
2. **Microservices**: Deploy Python and Node.js as separate services
3. **Serverless**: Convert Python functions to serverless functions

## Troubleshooting

### Python Server Not Starting
- Check if Python dependencies are installed
- Verify `patient_data.csv` exists in `sistercheck-python/`
- Check if port 5001 is available

### Node.js Server Not Starting
- Check if Node.js dependencies are installed
- Verify MongoDB is running
- Check if port 8000 is available

### API Calls Failing
- Check if both servers are running
- Verify the dev tunnel is active
- Check network connectivity

## API Response Format

All responses follow the Node.js format:

```json
{
  "success": true,
  "message": "Operation completed successfully",
  "data": {
    // Python API response data
  }
}
```

## Migration from Separate Servers

If you were previously using separate Python and Node.js servers:

1. Update Flutter app to use `/python-api/*` endpoints
2. Remove direct Python API calls
3. Use Node.js authentication for all requests
4. Update network constants to use Node.js URL only 