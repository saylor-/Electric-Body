#!/bin/bash
# Inject Supabase keys from Netlify environment variables into admin.html
sed -i "s|YOUR_SUPABASE_URL|${SUPABASE_URL}|g" admin.html
sed -i "s|YOUR_SUPABASE_ANON_KEY|${SUPABASE_ANON_KEY}|g" admin.html
