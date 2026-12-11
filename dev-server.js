const express = require('express');
require('dotenv').config();
const app = express();
const PORT = process.env.PORT || 3000;
app.use(express.json());
app.get('/api/config', (req, res) => {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_PUBLISHABLE_KEY || process.env.SUPABASE_ANON_KEY;
  if (!url || !key) return res.status(500).json({ error: 'Missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY in .env' });
  res.json({ supabaseUrl: url, supabasePublishableKey: key });
});
app.use(express.static('public')); // still useful locally
if (require.main === module) {
  app.listen(PORT, () => console.log(`Expense Tracker: http://localhost:${PORT}`));
}
module.exports = app;
      