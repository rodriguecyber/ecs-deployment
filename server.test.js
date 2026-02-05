const request = require('supertest');
const app = require('./server');

describe('Express Server Tests', () => {
  describe('GET /', () => {
    it('should return the homepage (index.html)', async () => {
      const res = await request(app).get('/');
      expect(res.statusCode).toBe(200);
      expect(res.text).toContain('Welcome');
    });
  });

  describe('GET /api/hello', () => {
    it('should return a JSON message', async () => {
      const res = await request(app).get('/api/hello');
      expect(res.statusCode).toBe(200);
      expect(res.body).toEqual({ message: 'Hello from Node.js!' });
      expect(res.body.message).toBe('Hello from Node.js!');
    });

    it('should return correct content type', async () => {
      const res = await request(app).get('/api/hello');
      expect(res.headers['content-type']).toMatch(/json/);
    });
  });

  describe('GET /health', () => {
    it('should return health status', async () => {
      const res = await request(app).get('/health');
      expect(res.statusCode).toBe(200);
      expect(res.body).toEqual({ status: 'OK' });
    });
  });

  describe('GET /nonexistent', () => {
    it('should return 404 for non-existent routes', async () => {
      const res = await request(app).get('/nonexistent');
      expect(res.statusCode).toBe(404);
      expect(res.body).toEqual({ error: 'Page not found' });
    });
  });

  describe('GET /api/hello with different methods', () => {
    it('should not accept POST requests to /api/hello', async () => {
      const res = await request(app).post('/api/hello');
      expect(res.statusCode).toBe(404);
    });
  });
});

afterAll((done) => {
  require('http').globalAgent.keepSocketAlive = false;
  done();
});
