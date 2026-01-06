const express = require('express');
const app = express();

app.use(express.json());

app.get('/', (req, res) => {
  res.json({ 
    message: 'Sample Microservice API',
    version: '1.0.0',
    endpoints: {
      health: '/health',
      add: '/api/add?a=1&b=2'
    }
  });
});

app.get('/health', (req, res) => {
  res.status(200).json({ status: 'healthy', timestamp: new Date().toISOString() });
});

app.get('/api/add', (req, res) => {
  const { a, b } = req.query;
  const result = parseInt(a) + parseInt(b);
  res.json({ result });
});

// Start server if running directly (not in tests)
if (require.main === module) {
  const PORT = process.env.PORT || 3000;
  app.listen(PORT, () => {
    console.log(`Server running on port ${PORT}`);
    console.log(`Health check: http://localhost:${PORT}/health`);
  });
}

module.exports = app;
