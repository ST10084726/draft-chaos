/*
 # SETUP_CATALOG_MANAGER_V2_3.sql
 # Catalog create/edit RPCs, list columns, Childhood Crushes revamp. Run after V2.2.
*/

ALTER TABLE public.category_items
  ADD COLUMN IF NOT EXISTS source_franchise text;

COMMENT ON COLUMN public.category_items.source_franchise IS
  'Franchise, show, or game source for admin catalog display.';

DROP FUNCTION IF EXISTS public.list_image_catalog_admin(text, text, uuid, text, text, integer, integer);

CREATE OR REPLACE FUNCTION public.list_image_catalog_admin(
  p_token text,
  p_category_slug text DEFAULT NULL,
  p_category_id uuid DEFAULT NULL,
  p_search text DEFAULT NULL,
  p_status text DEFAULT 'all',
  p_limit integer DEFAULT 30,
  p_offset integer DEFAULT 0
)
RETURNS TABLE (
  item_id uuid,
  item_name text,
  category_id uuid,
  category_slug text,
  category_name text,
  price integer,
  description text,
  source_franchise text,
  meme_tag text,
  image_url text,
  image_source_url text,
  image_attribution text,
  image_review_status text,
  image_verified boolean,
  approved_asset_id uuid,
  canonical_entity_key text,
  is_active boolean
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  PERFORM assert_image_admin(p_token);
  RETURN QUERY
  SELECT
    ci.id,
    ci.name,
    c.id,
    c.slug,
    c.name,
    ci.price,
    ci.description,
    ci.source_franchise,
    ci.meme_tag,
    ci.image_url,
    ci.image_source_url,
    ci.image_attribution,
    ci.image_review_status,
    ci.image_verified,
    ci.approved_asset_id,
    ci.canonical_entity_key,
    ci.is_active
  FROM category_items ci
  JOIN categories c ON c.id = ci.category_id
  WHERE (p_category_id IS NULL OR c.id = p_category_id)
    AND (p_category_id IS NOT NULL OR p_category_slug IS NULL OR c.slug = p_category_slug)
    AND (p_search IS NULL OR p_search = '' OR ci.name ILIKE '%' || p_search || '%')
    AND (
      p_status = 'disabled' AND NOT ci.is_active
      OR p_status <> 'disabled' AND (
        CASE
          WHEN p_status = 'all' THEN ci.is_active
          WHEN p_status = 'approved' THEN ci.is_active AND ci.image_review_status = 'approved'
          WHEN p_status = 'pending' THEN ci.is_active AND ci.image_review_status IN ('pending', 'missing')
          WHEN p_status = 'missing' THEN ci.is_active AND (
            ci.image_url IS NULL OR length(trim(ci.image_url)) = 0 OR ci.image_review_status = 'missing'
          )
          WHEN p_status = 'rejected' THEN ci.is_active AND ci.image_review_status IN ('rejected', 'excluded')
          ELSE ci.is_active
        END
      )
    )
  ORDER BY c.slug, lower(ci.name), ci.id
  LIMIT greatest(1, least(p_limit, 100))
  OFFSET greatest(0, p_offset);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_create_catalog_item(
  p_token text,
  p_category_id uuid,
  p_name text,
  p_price integer,
  p_description text DEFAULT '',
  p_source_franchise text DEFAULT NULL,
  p_meme_tag text DEFAULT NULL,
  p_family text DEFAULT NULL,
  p_is_active boolean DEFAULT false,
  p_image_url text DEFAULT NULL,
  p_image_source_url text DEFAULT NULL,
  p_image_attribution text DEFAULT NULL,
  p_approve_image boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_id uuid;
  v_name text;
  v_active boolean;
  v_url text;
BEGIN
  PERFORM assert_image_admin(p_token);
  v_name := trim(p_name);
  IF v_name = '' THEN
    RAISE EXCEPTION 'VALIDATION_NAME_REQUIRED';
  END IF;
  IF p_price IS NULL OR p_price < 1 OR p_price > 10 THEN
    RAISE EXCEPTION 'VALIDATION_PRICE_RANGE';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM categories WHERE id = p_category_id) THEN
    RAISE EXCEPTION 'CATEGORY_NOT_FOUND';
  END IF;
  IF EXISTS (
    SELECT 1 FROM category_items ci
    WHERE ci.category_id = p_category_id AND lower(ci.name) = lower(v_name)
  ) THEN
    RAISE EXCEPTION 'DUPLICATE_ITEM_IN_CATEGORY';
  END IF;

  v_url := NULLIF(trim(p_image_url), '');
  v_active := p_is_active;
  IF v_active AND (v_url IS NULL OR NOT p_approve_image) THEN
    v_active := false;
  END IF;

  INSERT INTO category_items (
    category_id, name, price, description, meme_tag, family, source_franchise,
    image_url, image_source_url, image_attribution,
    is_active, image_review_status, image_verified
  ) VALUES (
    p_category_id, v_name, p_price, coalesce(p_description, ''), p_meme_tag, NULLIF(p_family, ''),
    NULLIF(trim(p_source_franchise), ''),
    v_url, NULLIF(trim(p_image_source_url), ''), NULLIF(trim(p_image_attribution), ''),
    v_active,
    CASE
      WHEN v_url IS NULL THEN 'missing'
      WHEN p_approve_image THEN 'pending'
      ELSE 'pending'
    END,
    false
  )
  RETURNING id INTO v_id;

  IF v_url IS NOT NULL AND p_approve_image THEN
    PERFORM public.admin_approve_item_image(
      p_token, v_id, v_url, p_image_source_url, p_image_attribution, NULL, NULL, NULL
    );
    IF v_active THEN
      UPDATE category_items SET is_active = true WHERE id = v_id;
    END IF;
  END IF;

  RETURN jsonb_build_object('ok', true, 'item_id', v_id, 'item_name', v_name);
END;
$$;

CREATE OR REPLACE FUNCTION public.admin_update_catalog_item(
  p_token text,
  p_item_id uuid,
  p_category_id uuid,
  p_name text,
  p_price integer,
  p_description text DEFAULT '',
  p_source_franchise text DEFAULT NULL,
  p_meme_tag text DEFAULT NULL,
  p_family text DEFAULT NULL,
  p_is_active boolean DEFAULT false,
  p_image_url text DEFAULT NULL,
  p_image_source_url text DEFAULT NULL,
  p_image_attribution text DEFAULT NULL,
  p_approve_image boolean DEFAULT false
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_name text;
  v_active boolean;
  v_url text;
  v_prev_cat uuid;
BEGIN
  PERFORM assert_image_admin(p_token);
  v_name := trim(p_name);
  IF v_name = '' THEN RAISE EXCEPTION 'VALIDATION_NAME_REQUIRED'; END IF;
  IF p_price IS NULL OR p_price < 1 OR p_price > 10 THEN RAISE EXCEPTION 'VALIDATION_PRICE_RANGE'; END IF;

  SELECT category_id INTO v_prev_cat FROM category_items WHERE id = p_item_id FOR UPDATE;
  IF v_prev_cat IS NULL THEN RAISE EXCEPTION 'ITEM_NOT_FOUND'; END IF;

  IF EXISTS (
    SELECT 1 FROM category_items ci
    WHERE ci.category_id = p_category_id AND lower(ci.name) = lower(v_name) AND ci.id <> p_item_id
  ) THEN
    RAISE EXCEPTION 'DUPLICATE_ITEM_IN_CATEGORY';
  END IF;

  v_url := NULLIF(trim(p_image_url), '');
  v_active := p_is_active;
  IF v_active AND v_url IS NOT NULL AND NOT p_approve_image THEN
    IF NOT EXISTS (
      SELECT 1 FROM category_items WHERE id = p_item_id AND image_review_status = 'approved' AND image_url IS NOT NULL
    ) THEN
      v_active := false;
    END IF;
  ELSIF v_active AND v_url IS NULL THEN
    IF NOT EXISTS (
      SELECT 1 FROM category_items WHERE id = p_item_id AND image_review_status = 'approved'
    ) THEN
      v_active := false;
    END IF;
  END IF;

  UPDATE category_items SET
    category_id = p_category_id,
    name = v_name,
    price = p_price,
    description = coalesce(p_description, ''),
    source_franchise = NULLIF(trim(p_source_franchise), ''),
    meme_tag = p_meme_tag,
    family = NULLIF(p_family, ''),
    image_source_url = COALESCE(NULLIF(trim(p_image_source_url), ''), image_source_url),
    image_attribution = COALESCE(NULLIF(trim(p_image_attribution), ''), image_attribution),
    is_active = v_active
  WHERE id = p_item_id;

  IF v_url IS NOT NULL AND p_approve_image THEN
    PERFORM public.admin_approve_item_image(
      p_token, p_item_id, v_url, p_image_source_url, p_image_attribution, NULL, NULL, NULL
    );
    IF p_is_active THEN
      UPDATE category_items SET is_active = true WHERE id = p_item_id;
    END IF;
  ELSIF v_url IS NOT NULL AND NOT p_approve_image THEN
    UPDATE category_items SET
      image_url = v_url,
      image_review_status = 'pending',
      image_verified = false
    WHERE id = p_item_id AND image_review_status <> 'approved';
  END IF;

  RETURN jsonb_build_object('ok', true, 'item_id', p_item_id);
END;
$$;

GRANT EXECUTE ON FUNCTION public.list_image_catalog_admin(text, text, uuid, text, text, integer, integer) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_create_catalog_item(text, uuid, text, integer, text, text, text, text, boolean, text, text, text, boolean) TO authenticated, anon;
GRANT EXECUTE ON FUNCTION public.admin_update_catalog_item(text, uuid, uuid, text, integer, text, text, text, text, boolean, text, text, text, boolean) TO authenticated, anon;

-- Childhood Crushes revamp (idempotent)
UPDATE public.categories
SET
  description = 'The iconic female characters we grew up watching.',
  objective = 'Draft the ultimate lineup of nostalgic fictional heroines from TV, film, and animation.'
WHERE slug = 'childhood-crushes';

UPDATE public.category_items ci
SET is_active = false
FROM public.categories c
WHERE c.id = ci.category_id AND c.slug = 'childhood-crushes'
  AND ci.name = ANY (ARRAY[
    'Flynn Rider','Li Shang','Prince Naveen','Robin Hood (Disney)','Aladdin','Gaston','Beast',
    'Prince Eric','Hercules','Tarzan','Dimitri','Jack Frost','Max Goof','Powerline','Metro Man',
    'Danny Zuko','Ferris Bueller','Sam Spade','Indiana Jones','James Bond','Neo'
  ]::text[]);

INSERT INTO public.category_items (category_id, name, price, description, meme_tag, source_franchise, is_active, image_review_status)
SELECT c.id, v.name, v.price, v.description, v.meme_tag, v.franchise, false, 'missing'
FROM public.categories c
CROSS JOIN (VALUES
  ('Ariel', 6, 'Princess of the sea.', 'underrated', 'The Little Mermaid'),
  ('Rapunzel', 7, 'Tower royalty.', 'sleeper', 'Tangled'),
  ('Kida', 8, 'Atlantis royalty.', 'fan-favourite', 'Atlantis: The Lost Empire'),
  ('Tiana', 5, 'Dreams and gumbo.', 'wildcard', 'The Princess and the Frog'),
  ('Elsa', 9, 'Ice queen energy.', 'certified', 'Frozen'),
  ('Anna', 6, 'Optimistic royalty.', 'underrated', 'Frozen'),
  ('Katara', 8, 'Waterbender icon.', 'fan-favourite', 'Avatar: The Last Airbender'),
  ('Azula', 9, 'Fire Nation prodigy.', 'certified', 'Avatar: The Last Airbender'),
  ('Ty Lee', 5, 'Acrobat ace.', 'wildcard', 'Avatar: The Last Airbender'),
  ('Mai', 4, 'Deadpan dagger queen.', 'solid-value', 'Avatar: The Last Airbender'),
  ('Korra', 8, 'Avatar successor.', 'fan-favourite', 'The Legend of Korra'),
  ('Asami Sato', 7, 'Engineer and inventor.', 'sleeper', 'The Legend of Korra'),
  ('Sam Manson', 5, 'Goth best friend goals.', 'wildcard', 'Danny Phantom'),
  ('Ember McLain', 6, 'Ghost rockstar.', 'underrated', 'Danny Phantom'),
  ('Valerie Gray', 4, 'Hunts ghosts on principle.', 'solid-value', 'Danny Phantom'),
  ('Jenny Wakeman', 7, 'Teen robot superhero.', 'sleeper', 'My Life as a Teenage Robot'),
  ('Raven', 8, 'Brooding Titan.', 'fan-favourite', 'Teen Titans'),
  ('Starfire', 7, 'Optimistic alien princess.', 'sleeper', 'Teen Titans'),
  ('Blackfire', 6, 'Chaotic older sister.', 'underrated', 'Teen Titans'),
  ('Gwen Tennyson', 7, 'Magic and attitude.', 'sleeper', 'Ben 10'),
  ('Daphne Blake', 5, 'Mystery fashion icon.', 'wildcard', 'Scooby-Doo'),
  ('Velma Dinkley', 6, 'Brains of the operation.', 'underrated', 'Scooby-Doo'),
  ('Sam (Totally Spies)', 6, 'Spy trio leader.', 'underrated', 'Totally Spies'),
  ('Clover (Totally Spies)', 5, 'Fashion-forward spy.', 'wildcard', 'Totally Spies'),
  ('Alex (Totally Spies)', 4, 'Athletic spy.', 'solid-value', 'Totally Spies'),
  ('Bloom', 7, 'Fairy of Domino.', 'sleeper', 'Winx Club'),
  ('Stella', 6, 'Sun fairy royalty.', 'underrated', 'Winx Club'),
  ('Flora', 5, 'Nature fairy.', 'wildcard', 'Winx Club'),
  ('Musa', 4, 'Music fairy.', 'solid-value', 'Winx Club'),
  ('Tecna', 5, 'Tech fairy.', 'wildcard', 'Winx Club'),
  ('Aisha', 6, 'Wave fairy warrior.', 'underrated', 'Winx Club'),
  ('Lola Bunny', 7, 'Courtside legend.', 'sleeper', 'Looney Tunes'),
  ('Alex Russo', 8, 'Chaotic wizard teen.', 'fan-favourite', 'Wizards of Waverly Place'),
  ('Harper Finkle', 4, 'Bestie energy.', 'solid-value', 'Wizards of Waverly Place'),
  ('London Tipton', 6, 'Hotel heiress.', 'underrated', 'The Suite Life'),
  ('Maddie Fitzpatrick', 4, 'Candy counter philosopher.', 'solid-value', 'The Suite Life'),
  ('Hannah Montana', 9, 'Double life pop star.', 'certified', 'Hannah Montana'),
  ('Lilly Truscott', 5, 'Ride-or-die best friend.', 'wildcard', 'Hannah Montana'),
  ('Lizzie McGuire', 7, 'Animated alter ego era.', 'sleeper', 'Lizzie McGuire'),
  ('Raven Baxter', 8, 'Future visions and comedy.', 'fan-favourite', 'That''s So Raven'),
  ('Rocky Blue', 6, 'Dancer with hustle.', 'underrated', 'Shake It Up'),
  ('CeCe Jones', 7, 'Spotlight seeker.', 'sleeper', 'Shake It Up'),
  ('Jade West', 8, 'Scene-stealing drama.', 'fan-favourite', 'Victorious'),
  ('Tori Vega', 7, 'Hollywood Arts lead.', 'sleeper', 'Victorious'),
  ('Cat Valentine', 6, 'Sugary chaos.', 'underrated', 'Victorious'),
  ('Trina Vega', 5, 'Older sister main character syndrome.', 'wildcard', 'Victorious'),
  ('Carly Shay', 8, 'Web show host.', 'fan-favourite', 'iCarly'),
  ('Sam Puckett', 7, 'Food-driven icon.', 'sleeper', 'iCarly'),
  ('Zoey Brooks', 8, 'Boarding school lead.', 'fan-favourite', 'Zoey 101'),
  ('Lola Martinez', 5, 'New girl energy.', 'wildcard', 'Zoey 101'),
  ('Quinn Pensky', 6, 'Science experiment enthusiast.', 'underrated', 'Zoey 101'),
  ('Phoebe Thunderman', 7, 'Superhero sibling.', 'sleeper', 'The Thundermans')
) AS v(name, price, description, meme_tag, franchise)
WHERE c.slug = 'childhood-crushes'
ON CONFLICT (category_id, name) DO UPDATE SET
  price = EXCLUDED.price,
  description = EXCLUDED.description,
  meme_tag = EXCLUDED.meme_tag,
  source_franchise = COALESCE(category_items.source_franchise, EXCLUDED.source_franchise);

UPDATE public.category_items ci
SET source_franchise = COALESCE(ci.source_franchise, v.franchise)
FROM public.categories c,
LATERAL (VALUES
  ('Kim Possible', 'Kim Possible'),
  ('Shego', 'Kim Possible'),
  ('Jasmine', 'Aladdin'),
  ('Belle', 'Beauty and the Beast'),
  ('Mulan', 'Mulan'),
  ('Megara', 'Hercules'),
  ('Esmeralda', 'The Hunchback of Notre Dame'),
  ('Chel', 'The Road to El Dorado'),
  ('Jessica Rabbit', 'Who Framed Roger Rabbit')
) AS v(name, franchise)
WHERE c.slug = 'childhood-crushes' AND ci.category_id = c.id AND ci.name = v.name;

CREATE OR REPLACE FUNCTION public.image_manager_rules_version()
RETURNS text
LANGUAGE sql
STABLE
AS $$
  SELECT 'v2.3'::text;
$$;