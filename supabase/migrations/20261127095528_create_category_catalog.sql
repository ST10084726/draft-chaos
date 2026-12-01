/*
# Create category catalog schema

1. Plain-English summary
   Draft Chaos needs a shared, server-side catalog of draft categories and the
   items players can buy inside them. This migration creates that catalog so all
   players in a room draft from the same verified data, and future categories can
   be added without app-code changes.

2. New Tables
   - `categories`
     - `id` (uuid, primary key)
     - `slug` (text, unique, not null) — stable identifier used by the app
     - `name` (text, not null)
     - `description` (text, not null)
     - `objective` (text, not null) — draft goal shown before drafting and during winner voting
     - `emoji` (text, not null) — cover illustration
     - `group_name` (text, not null) — browsing group, e.g. Football, Celebrities
     - `accent` (text, not null) — UI colour accent: lime | grape | punch
     - `memes` (jsonb) — optional category-specific meme reaction messages
     - `is_active` (boolean, default true) — inactive categories are hidden from play
     - `sort_order` (integer, default 0)
     - `created_at` (timestamptz)
   - `category_items`
     - `id` (uuid, primary key)
     - `category_id` (uuid, not null, references categories.id on delete cascade)
     - `name` (text, not null)
     - `price` (integer, not null, check 1-10) — virtual draft dollars
     - `description` (text, not null) — short humorous blurb
     - `image_url` (text, nullable) — optional licensed artwork
     - `image_attribution` (text, nullable) — attribution where required
     - `meme_tag` (text, nullable) — e.g. premium, wild, budget, WAIFU-tier etc.
     - `family` (text, nullable) — base character family so multiple transformations of one character cannot be drafted together
     - `is_active` (boolean, default true)
     - `created_at` (timestamptz)
     - Unique constraint: (category_id, name) — guarantees no duplicate item names within a category

3. Indexes
   - `category_items_category_id_idx` on category_items(category_id)
   - `categories_group_idx` on categories(group_name)
   - `categories_is_active_idx` on categories(is_active)

4. Security
   - RLS enabled on both tables.
   - Catalog is intentionally public read-only game content (no sign-in exists):
     - SELECT granted to anon + authenticated with USING (true) policies.
   - No write policies: content management happens through the admin area in a
     later phase using the service role. Writes from the anon key are denied.
   - Grants: SELECT on both tables to anon, authenticated.
*/

CREATE TABLE IF NOT EXISTS categories (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  slug text UNIQUE NOT NULL,
  name text NOT NULL,
  description text NOT NULL,
  objective text NOT NULL DEFAULT '',
  emoji text NOT NULL DEFAULT '🎲',
  group_name text NOT NULL DEFAULT 'Random & Chaotic',
  accent text NOT NULL DEFAULT 'lime',
  memes jsonb NOT NULL DEFAULT '[]'::jsonb,
  is_active boolean NOT NULL DEFAULT true,
  sort_order integer NOT NULL DEFAULT 0,
  created_at timestamptz NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS category_items (
  id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
  category_id uuid NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  name text NOT NULL,
  price integer NOT NULL CHECK (price >= 1 AND price <= 10),
  description text NOT NULL DEFAULT '',
  image_url text,
  image_attribution text,
  meme_tag text,
  family text,
  is_active boolean NOT NULL DEFAULT true,
  created_at timestamptz NOT NULL DEFAULT now(),
  UNIQUE (category_id, name)
);

CREATE INDEX IF NOT EXISTS category_items_category_id_idx ON category_items(category_id);
CREATE INDEX IF NOT EXISTS categories_group_idx ON categories(group_name);
CREATE INDEX IF NOT EXISTS categories_is_active_idx ON categories(is_active);

ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE category_items ENABLE ROW LEVEL SECURITY;

GRANT SELECT ON categories TO anon, authenticated;
GRANT SELECT ON category_items TO anon, authenticated;

DROP POLICY IF EXISTS "Catalog is public readable" ON categories;
CREATE POLICY "Catalog is public readable"
ON categories FOR SELECT
TO anon, authenticated
USING (true);

DROP POLICY IF EXISTS "Catalog items are public readable" ON category_items;
CREATE POLICY "Catalog items are public readable"
ON category_items FOR SELECT
TO anon, authenticated
USING (true);
