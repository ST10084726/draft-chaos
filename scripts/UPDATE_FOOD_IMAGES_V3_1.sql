/*
 # UPDATE_FOOD_IMAGES_V3_1.sql
 # Food category image corrections (fast-food, snacks, south-african-food).
 # Safe to re-run. Preserves item IDs / prices. Does not overwrite identical URLs.
*/

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Soft Serve Cone',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:soft-serve-cone'
WHERE id = '5ef1716f-63d0-45ba-a5cc-1611b38ff3ac'::uuid
  AND name = 'Soft Serve Cone'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/83/French_Fries.JPG',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/8/83/French_Fries.JPG'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Loaded Fries',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:loaded-fries'
WHERE id = '3777625c-3957-4029-8978-bbfe29e892f5'::uuid
  AND name = 'Loaded Fries'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/8/83/French_Fries.JPG';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Fish & Chips',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:fish-chips'
WHERE id = '2a1f6b9c-7e5b-4ad0-8ee2-55d1f750cbf5'::uuid
  AND name = 'Fish & Chips'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Zinger Burger',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:zinger-burger'
WHERE id = '73e95478-c3bf-4ac4-b1d2-dc55ae54e071'::uuid
  AND name = 'Zinger Burger'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: KFC Bucket',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:kfc-bucket'
WHERE id = '299be20d-7106-4aa9-88a1-b0fcaf3729f8'::uuid
  AND name = 'KFC Bucket'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/61/McDonald%27s_McChicken_sandwich.JPG',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/61/McDonald%27s_McChicken_sandwich.JPG'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: McChicken',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:mcchicken'
WHERE id = '566c5e2c-eb19-49f6-bbf5-cef5d742eb8a'::uuid
  AND name = 'McChicken'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/61/McDonald%27s_McChicken_sandwich.JPG';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Cheeseburger',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:cheeseburger'
WHERE id = '63811b6f-c473-47d6-9058-e71e0c5e5af7'::uuid
  AND name = 'Cheeseburger'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/c6/Chocolate_con_churros_%2827343655726%29.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/c/c6/Chocolate_con_churros_%2827343655726%29.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Churros',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:churros'
WHERE id = '0647bef5-400b-43ee-af50-ba3e5d235f93'::uuid
  AND name = 'Churros'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/c/c6/Chocolate_con_churros_%2827343655726%29.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/57/Falafels_2.jpg/1280px-Falafels_2.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/57/Falafels_2.jpg/1280px-Falafels_2.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Falafel Wrap',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:falafel-wrap'
WHERE id = '5c2ca03f-a90a-4c09-bf7c-da93bd439d77'::uuid
  AND name = 'Falafel Wrap'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/5/57/Falafels_2.jpg/1280px-Falafels_2.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/1280px-Pizza-3007395.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/1280px-Pizza-3007395.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Pizza Slice',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:pizza-slice'
WHERE id = 'f44858dc-d657-4433-9d72-29aaa48e5675'::uuid
  AND name = 'Pizza Slice'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/91/Pizza-3007395.jpg/1280px-Pizza-3007395.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Ribs',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:ribs'
WHERE id = '83390ca7-2478-450b-bc27-fd000a36a3d5'::uuid
  AND name = 'Ribs'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/5/51/Buffalo_wings-01.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Sliders',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:sliders'
WHERE id = '42fa7517-1d6d-4cd8-8eed-768c1cc3fcfd'::uuid
  AND name = 'Sliders'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/4/4d/Cheeseburger.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Ice Cream Tub',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:ice-cream-tub'
WHERE id = 'c421acaa-5955-407f-b83a-a43525087e42'::uuid
  AND name = 'Ice Cream Tub'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/d/da/Strawberry_ice_cream_cone_%285076899310%29.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: BBQ Chips',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:bbq-chips'
WHERE id = 'dccd345b-85f5-45c3-94aa-32ea64b114f1'::uuid
  AND name = 'BBQ Chips'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/64/Jerky_%281%29.jpg/1280px-Jerky_%281%29.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/64/Jerky_%281%29.jpg/1280px-Jerky_%281%29.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Beef Jerky',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:beef-jerky'
WHERE id = '0785bace-5424-4948-99b5-cf4f8a8344c6'::uuid
  AND name = 'Beef Jerky'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/64/Jerky_%281%29.jpg/1280px-Jerky_%281%29.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Brownies',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:brownies'
WHERE id = '99a1fa65-4dfa-4e95-b3c9-b9b111f7717f'::uuid
  AND name = 'Brownies'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/8/87/Nachos-cheese.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/8/87/Nachos-cheese.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Nachos with Cheese',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:nachos-with-cheese'
WHERE id = 'e4daf9d8-41b7-4533-8b10-e492b1632f44'::uuid
  AND name = 'Nachos with Cheese'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/8/87/Nachos-cheese.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1b/Oreo-Two-Cookies.png/1280px-Oreo-Two-Cookies.png',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1b/Oreo-Two-Cookies.png/1280px-Oreo-Two-Cookies.png'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Oreos',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:oreos'
WHERE id = 'f204075c-5ba1-482c-a5a0-68d87067e3da'::uuid
  AND name = 'Oreos'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/1/1b/Oreo-Two-Cookies.png/1280px-Oreo-Two-Cookies.png';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Instant Noodles',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:instant-noodles'
WHERE id = '8ee51795-e42b-4090-9375-382de1f82a22'::uuid
  AND name = 'Instant Noodles'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fd/2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg/1280px-2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fd/2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg/1280px-2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Trail Mix',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:trail-mix'
WHERE id = 'cb075945-ef79-48da-afef-a21c85571de9'::uuid
  AND name = 'Trail Mix'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/fd/2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg/1280px-2021-05-15_04_45_03_A_sample_of_Kirkland_Trail_Mix_in_the_Dulles_section_of_Sterling%2C_Loudoun_County%2C_Virginia.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Skittles',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:skittles'
WHERE id = '8a42339b-e8d2-48aa-a135-9f754d245cc8'::uuid
  AND name = 'Skittles'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Doritos',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:doritos'
WHERE id = '4231a101-c2cb-4e63-93d3-f68a4936cbb5'::uuid
  AND name = 'Doritos'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Cheetos',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:cheetos'
WHERE id = 'f7ed4866-0e6e-41b1-913c-67357575d45c'::uuid
  AND name = 'Cheetos'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Pringles',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:pringles'
WHERE id = 'a6a58de5-07e1-405c-9845-7433ca153aea'::uuid
  AND name = 'Pringles'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Lays Chips',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:lays-chips'
WHERE id = '918a646f-dff1-4986-9843-85f0c1cf62db'::uuid
  AND name = 'Lays Chips'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/97/Snickers-broken.png',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/9/97/Snickers-broken.png'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Twix',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:twix'
WHERE id = '42914294-3c01-430c-bda3-c838f6a303c4'::uuid
  AND name = 'Twix'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/9/97/Snickers-broken.png';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Rice Cakes',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:rice-cakes'
WHERE id = 'c0c4e896-05c9-4990-ab65-2803c37321b2'::uuid
  AND name = 'Rice Cakes'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/7/73/Mama_instant_noodle_block.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/00/Shawarma_2.jpg/1280px-Shawarma_2.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/00/Shawarma_2.jpg/1280px-Shawarma_2.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Quesadilla',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:quesadilla'
WHERE id = '2fc1a384-26be-4783-99cc-eed3974aedf2'::uuid
  AND name = 'Quesadilla'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/0/00/Shawarma_2.jpg/1280px-Shawarma_2.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/2/2d/Boerewors_rolls_with_homemade_tomato_relish.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/2/2d/Boerewors_rolls_with_homemade_tomato_relish.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Braai Broodjies',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:braai-broodjies'
WHERE id = '729d5096-aa43-4d7d-a3af-a5cccba70231'::uuid
  AND name = 'Braai Broodjies'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/2/2d/Boerewors_rolls_with_homemade_tomato_relish.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Braai T-Bone Steak',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:braai-t-bone-steak'
WHERE id = '5e50080e-33f9-4470-ad05-1fc7c7e1b188'::uuid
  AND name = 'Braai T-Bone Steak'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Gatsby Sandwich',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:gatsby-sandwich'
WHERE id = '304ac204-4bab-4a9e-bce6-70999a7863df'::uuid
  AND name = 'Gatsby Sandwich'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Durban Curry',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:durban-curry'
WHERE id = '35dac7f2-f02b-4836-b9fa-2248c1983ff1'::uuid
  AND name = 'Durban Curry'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Curry & Rice',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:curry-rice'
WHERE id = 'df063ad8-42a6-473a-a8c3-41976a31831d'::uuid
  AND name = 'Curry & Rice'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/9/93/Curry_and_rice.png/1280px-Curry_and_rice.png';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Kota (Quarter)',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:kota-quarter'
WHERE id = '460fffc7-407f-44e4-831d-ad0fa44ae0e5'::uuid
  AND name = 'Kota (Quarter)'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/7/70/Quarter_Mutton_Bunny_Chow.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Pickled Fish',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:pickled-fish'
WHERE id = '0d77080a-f13a-4b86-878a-bf27e0a12183'::uuid
  AND name = 'Pickled Fish'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/f/ff/Fish_and_chips_blackpool.jpg/1280px-Fish_and_chips_blackpool.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Fizzer',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:fizzer'
WHERE id = '495d50fd-6ebd-446f-a648-468cbdf030dd'::uuid
  AND name = 'Fizzer'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/c/ca/Skittles-Louisiana-2003.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Walkie Talkies',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:walkie-talkies'
WHERE id = '2110f61d-dc16-459c-879b-28fd66eb894d'::uuid
  AND name = 'Walkie Talkies'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/thumb/6/69/Home-Made-Fried-Chicken-Wings-20040214.jpg/1280px-Home-Made-Fried-Chicken-Wings-20040214.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Sliced_Biltong.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Sliced_Biltong.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Smiley',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:smiley'
WHERE id = '42b8bb17-3d92-4df9-af35-30b8c3dff3d5'::uuid
  AND name = 'Smiley'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/9/9f/Sliced_Biltong.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Waterblommetjie Bredie',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:waterblommetjie-bredie'
WHERE id = '28852a55-6f5f-4a13-85db-0b15bb486238'::uuid
  AND name = 'Waterblommetjie Bredie'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/d/d4/Beef_Potjie_Kos.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Simba Chips',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:simba-chips'
WHERE id = 'dc5fe2d8-c623-4e0c-a03f-899500dac0cd'::uuid
  AND name = 'Simba Chips'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/69/Potato-Chips.jpg';

UPDATE category_items SET
  image_url = 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG',
  image_source_url = coalesce(image_source_url, 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG'),
  image_licence = 'Commons / fair-use review',
  image_attribution = 'Food fill V3.1: Ouma Rusks',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1,
  canonical_entity_key = 'food:ouma-rusks'
WHERE id = '1c2e78b8-0287-47ad-ae23-85a74c1a3d9f'::uuid
  AND name = 'Ouma Rusks'
  AND coalesce(image_url, '') IS DISTINCT FROM 'https://upload.wikimedia.org/wikipedia/commons/6/68/Chocolatebrownie.JPG';

-- Clear remaining known wrong-entity food fingerprints
UPDATE category_items SET
  image_url = NULL,
  image_attribution = 'CLEARED_V3_1: wrong-entity food fingerprint',
  image_verified = false,
  image_version = coalesce(image_version, 1) + 1
WHERE image_url IS NOT NULL
  AND (
    image_url LIKE '%Irresistiblebliss%'
    OR image_url LIKE '%Blackpink%Ice_Cream%'
    OR image_url LIKE '%Duncan_Curry%'
    OR image_url LIKE '%Fitzgerald%'
    OR image_url LIKE '%Kota_Kinabalu%'
    OR image_url LIKE '%Dave_Abbruzzese%'
    OR image_url LIKE '%Smiley.svg%'
    OR image_url LIKE '%Walkie_Talkies.jpg%'
    OR image_url LIKE '%Aponogeton_distachyos%'
    OR image_url LIKE '%RiceLakeSunset%'
    OR image_url LIKE '%Chicken_BBQ.jpg%'
  );
