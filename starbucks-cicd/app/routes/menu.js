const express = require('express');
const router = express.Router();

const menuItems = [
  { id: 1, category: 'Hot Coffee', name: 'Caffe Americano', price: 3.45, calories: 15, description: 'Espresso shots topped with hot water' },
  { id: 2, category: 'Hot Coffee', name: 'Caffe Latte', price: 4.75, calories: 190, description: 'Rich espresso with steamed milk' },
  { id: 3, category: 'Hot Coffee', name: 'Cappuccino', price: 4.45, calories: 120, description: 'Dark espresso with steamed milk foam' },
  { id: 4, category: 'Cold Coffee', name: 'Cold Brew', price: 4.95, calories: 5, description: 'Slow-steeped for 20 hours' },
  { id: 5, category: 'Cold Coffee', name: 'Iced Caffe Latte', price: 4.75, calories: 130, description: 'Espresso with cold milk over ice' },
  { id: 6, category: 'Frappuccino', name: 'Mocha Frappuccino', price: 5.45, calories: 370, description: 'Blended mocha with whipped cream' },
  { id: 7, category: 'Frappuccino', name: 'Caramel Frappuccino', price: 5.45, calories: 380, description: 'Caramel blended with milk and ice' },
  { id: 8, category: 'Tea', name: 'Chai Tea Latte', price: 4.25, calories: 240, description: 'Black tea infused with warming spices' },
  { id: 9, category: 'Bakery', name: 'Butter Croissant', price: 3.25, calories: 260, description: 'Flaky and buttery classic croissant' },
  { id: 10, category: 'Bakery', name: 'Blueberry Muffin', price: 2.95, calories: 350, description: 'Moist muffin packed with blueberries' },
];

// GET all menu items
router.get('/', (req, res) => {
  const { category } = req.query;
  if (category) {
    const filtered = menuItems.filter(item =>
      item.category.toLowerCase() === category.toLowerCase()
    );
    return res.json(filtered);
  }
  res.json(menuItems);
});

// GET single menu item
router.get('/:id', (req, res) => {
  const item = menuItems.find(i => i.id === parseInt(req.params.id));
  if (!item) return res.status(404).json({ error: 'Item not found' });
  res.json(item);
});

module.exports = router;
