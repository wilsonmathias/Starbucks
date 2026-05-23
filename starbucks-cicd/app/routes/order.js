const express = require('express');
const router = express.Router();

// In-memory order store (use a DB in production)
const orders = [];
let orderCounter = 1000;

// POST — place an order
router.post('/', (req, res) => {
  const { name, items } = req.body;

  if (!name || !items || !Array.isArray(items) || items.length === 0) {
    return res.status(400).json({ error: 'Order must include a name and at least one item.' });
  }

  const order = {
    orderId: `SB-${++orderCounter}`,
    customerName: name,
    items,
    status: 'Received',
    placedAt: new Date().toISOString(),
    estimatedReady: new Date(Date.now() + 5 * 60 * 1000).toISOString()
  };

  orders.push(order);

  res.status(201).json({
    message: `Order placed! Your order ID is ${order.orderId}`,
    order
  });
});

// GET — check order status
router.get('/:orderId', (req, res) => {
  const order = orders.find(o => o.orderId === req.params.orderId);
  if (!order) return res.status(404).json({ error: 'Order not found' });
  res.json(order);
});

// GET — all orders (admin)
router.get('/', (req, res) => {
  res.json({ total: orders.length, orders });
});

module.exports = router;
