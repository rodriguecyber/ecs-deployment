# Simple Node.js Web Application

A simple Node.js web application built with Express.js that displays a webpage and includes comprehensive tests.

## Features

- 🚀 Express.js web server
- 📱 Responsive HTML/CSS frontend
- 🧪 Jest unit tests with Supertest
- 💡 API endpoints for testing
- 🔧 Simple and easy to understand

## Project Structure

```
.
├── public/
│   └── index.html          # Frontend HTML file
├── server.js               # Express server
├── server.test.js          # Test file
├── jest.config.js          # Jest configuration
├── package.json            # Dependencies and scripts
└── README.md               # This file
```

## Installation

1. Make sure you have Node.js installed (v14 or higher)
2. Clone or download this project
3. Install dependencies:

```bash
npm install
```

## Usage

### Running the Application

Start the development server:

```bash
npm start
```

Or with auto-reload on file changes:

```bash
npm run dev
```

The application will be available at `http://localhost:3000`

### Running Tests

Run all tests once:

```bash
npm test
```

Run tests in watch mode (rerun on file changes):

```bash
npm run test:watch
```

## API Endpoints

- **GET `/`** - Serves the homepage (index.html)
- **GET `/api/hello`** - Returns a JSON message: `{ "message": "Hello from Node.js!" }`
- **GET `/health`** - Health check endpoint returns: `{ "status": "OK" }`

## Testing

The project includes 6 test cases covering:

- Homepage serving
- API endpoint response format and content
- Health check endpoint
- 404 error handling
- HTTP method validation

Tests are written using Jest and Supertest for HTTP request testing.

## Technologies Used

- **Express.js** - Web framework for Node.js
- **Jest** - Testing framework
- **Supertest** - HTTP assertion library for testing Express apps

## License

MIT
