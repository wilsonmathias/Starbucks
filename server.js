const express = require('express');
const path = require('path');
const app = express();

app.use(express.json());
app.use(express.urlencoded({ extended: true }));
app.use(express.static(path.join(__dirname, 'public')));

// Routes
const menuRoutes = require('./routes/menu');
const orderRoutes = require('./routes/order');

app.use('/menu', menuRoutes);
app.use('/order', orderRoutes);

// Health check endpoint (used by Docker/Jenkins to verify deployment)
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    app: 'Starbucks App',
    version: process.env.APP_VERSION || '1.0.0',
    timestamp: new Date().toISOString()
  });
});

// Home route
app.get('/', (req, res) => {
  res.sendFile(path.join(__dirname, 'public', 'index.html'));
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, () => {
  console.log(`☕ Starbucks App running on port ${PORT}`);
  console.log(`   Health check: http://localhost:${PORT}/health`);
});

module.exports = app;
