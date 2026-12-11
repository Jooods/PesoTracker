module.exports = (req, res) => {
  const url = process.env.SUPABASE_URL;
  const key = process.env.SUPABASE_PUBLISHABLE_KEY || process.env.SUPABASE_ANON_KEY;
  if (!url || !key) {
    return res.status(500).json({ error: 'Missing SUPABASE_URL or SUPABASE_PUBLISHABLE_KEY in environment variables' });
  }
  res.setHeader('Cache-Control', 'no-store');
  res.status(200).json({ supabaseUrl: url, supabasePublishableKey: key });
};