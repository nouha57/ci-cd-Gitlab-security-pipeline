const request = require('supertest');
const app = require('../app');

describe('App Tests', () => {
  test('GET / should return API info', async () => {
    const response = await request(app).get('/');
    expect(response.status).toBe(200);
    expect(response.body.message).toBe('Sample Microservice API');
    expect(response.body.version).toBe('1.0.0');
    expect(response.body.endpoints).toBeDefined();
  });

  test('GET /health should return healthy status', async () => {
    const response = await request(app).get('/health');
    expect(response.status).toBe(200);
    expect(response.body.status).toBe('healthy');
    expect(response.body.timestamp).toBeDefined();
  });

  test('GET /api/add should add two numbers', async () => {
    const response = await request(app).get('/api/add?a=5&b=3');
    expect(response.status).toBe(200);
    expect(response.body.result).toBe(8);
  });

  test('GET /api/add should handle zero', async () => {
    const response = await request(app).get('/api/add?a=0&b=0');
    expect(response.status).toBe(200);
    expect(response.body.result).toBe(0);
  });
});
