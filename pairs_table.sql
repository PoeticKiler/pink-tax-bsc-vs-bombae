-- For adding match_quality

/*
CREATE TABLE match_quality_lookup (
  bombae_var_id BIGINT PRIMARY KEY,
  match_quality TEXT NOT NULL CHECK (match_quality IN ('weak','exclude'))
);

INSERT INTO match_quality_lookup VALUES
  (52823171400047, 'weak'),
  (52629798355311, 'weak'),
  (40275236454595, 'weak'),
  (52466769068399, 'exclude'),
  (42447129280707, 'exclude');
*/

-- CTE - 1 items that pass size tests - pack and quantity counts, blades rules, same prod type etc.

CREATE VIEW peer_links AS
WITH my_cte AS (
  SELECT
    bsc.variant_id       AS bsc_var_id,
    bombae.variant_id    AS bombae_var_id,
    bsc.product_name     AS bsc_name,
    bombae.product_name  AS bombae_name,
    bsc.subcategory      AS subcategory,
    bsc.product_type     AS bsc_product_type,
    bombae.product_type  AS bombae_product_type,
    bsc.unit_price_basis AS unit_price_basis,
    bsc.size_per_item    AS bsc_size_per_item,
    bombae.size_per_item AS bombae_size_per_item,
    bsc.pack_count       AS bsc_pack_count,
    bombae.pack_count    AS bombae_pack_count,
    bsc.total_quantity   AS bsc_quantity,
    bombae.total_quantity AS bombae_quantity,
    bsc.blades_per_cartridge    AS bsc_blades,
    bombae.blades_per_cartridge AS bombae_blades,
    ROUND(GREATEST(bsc.total_quantity, bombae.total_quantity)
      / LEAST(bsc.total_quantity, bombae.total_quantity), 2) AS size_ratio,
    bsc.unit_mrp    AS bsc_unit_mrp,
    bombae.unit_mrp AS bombae_unit_mrp,
    bsc.unit_sp     AS bsc_unit_sp,
    bombae.unit_sp  AS bombae_unit_sp
  FROM bsc
  INNER JOIN bombae
    ON bsc.subcategory = bombae.subcategory
   AND bsc.unit_price_basis = bombae.unit_price_basis
),
sec_cte AS (
  SELECT * FROM my_cte
  WHERE bsc_product_type = bombae_product_type
    AND ((size_ratio <= 2 AND bsc_size_per_item IS NOT NULL)
         OR bsc_size_per_item IS NULL)
    AND bsc_pack_count = bombae_pack_count
),
final_cte AS (
  SELECT * FROM sec_cte
  WHERE (bsc_blades IS NULL AND bombae_blades IS NULL)
     OR ABS(bsc_blades - bombae_blades) <= 1
)
SELECT
  *
FROM final_cte;




-- View for items that also passes closest peer check.

CREATE VIEW kept_pairs AS
WITH closest_cte AS (
  SELECT *,
         MIN(size_ratio) OVER (PARTITION BY bombae_var_id) AS min_ratio
  FROM peer_links
)
SELECT c.*,
       COALESCE(m.match_quality, 'strong') AS match_quality
FROM closest_cte c
LEFT JOIN match_quality_lookup m
  ON m.bombae_var_id = c.bombae_var_id
WHERE c.size_ratio = c.min_ratio;


-- Final collapsed pairs 1 v 1. (1 bombae raw each)
CREATE OR REPLACE VIEW pairs AS
SELECT
  bombae_var_id,
  MIN(bombae_name)         AS bombae_name,
  MIN(subcategory)         AS subcategory,
  MIN(bombae_product_type) AS product_type,
  MIN(min_ratio)           AS min_ratio,
  MIN(bombae_unit_mrp)     AS bombae_unit_mrp,
  MIN(bombae_unit_sp)      AS bombae_unit_sp,
  COUNT(*)                 AS peer_count,
  MIN(bsc_unit_mrp)        AS bsc_min_mrp,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY bsc_unit_mrp)::numeric, 2) AS bsc_median_mrp,
  MAX(bsc_unit_mrp)        AS bsc_max_mrp,
  ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY bsc_unit_sp)::numeric, 2)  AS bsc_median_sp,
  MIN(match_quality)       AS match_quality
FROM kept_pairs
GROUP BY bombae_var_id;
  
-- REMEMBER SIZE EFFECT
-- LAEGE CANS COST LESS THAN SMALL ONES SIGNIFICANTLLY
-- size within 2x (<= 2); multipacks handled by requiring equal pack_count



SELECT *
FROM peer_links
 

SELECT *
FROM kept_pairs

CREATE VIEW results_premium AS
	SELECT p.*,
		b.category,
		ROUND(((bombae_unit_mrp - bsc_median_mrp) / bsc_median_mrp) * 100, 2) AS pink_tax_med_mrp,
		ROUND(((bombae_unit_sp - bsc_median_sp) / bsc_median_sp) * 100, 2) AS pink_tax_med_sp
	FROM pairs p
	LEFT JOIN bombae b
	ON p.bombae_var_id = b.variant_id;




SELECT *
FROM results_premium



-- BELOW CODE WAS USED TO ADD PRODUCT_TYPE!!
/*
LTER TABLE bsc    ADD COLUMN product_type TEXT;
ALTER TABLE bombae ADD COLUMN product_type TEXT;

PDATE bsc    SET product_type = subcategory;
UPDATE bombae SET product_type = subcategory;

-- BSC overrides
UPDATE bsc SET product_type = 'aftershave_balm_gel' WHERE variant_id IN (46887041958042, 36370544230554);
UPDATE bsc SET product_type = 'aftershave_lotion' WHERE variant_id IN (49021595975834, 41898747592858);
UPDATE bsc SET product_type = 'soothing_spray' WHERE variant_id IN (46869121499290);
UPDATE bsc SET product_type = 'comb' WHERE variant_id IN (47691229331610);
UPDATE bsc SET product_type = 'toiletry_bag' WHERE variant_id IN (47092311261338);
UPDATE bsc SET product_type = 'towel' WHERE variant_id IN (35798441361562);
UPDATE bsc SET product_type = 'travel_bag' WHERE variant_id IN (44869836046490, 45379728474266);
UPDATE bsc SET product_type = 'razor_cartridge' WHERE variant_id IN (43792548003994, 44176828858522, 45902673445018, 43792549544090, 44176839803034, 43792545349786, 44176809459866, 44284363997338, 49224479211674, 49224479244442, 49187396026522, 49224464171162, 46693791891610, 46693989974170);
UPDATE bsc SET product_type = 'safety_razor_blade' WHERE variant_id IN (46838669475994);
UPDATE bsc SET product_type = 'deo_spray' WHERE variant_id IN (45955569975450, 45242737229978, 42282119135386, 44141226164378, 45242765148314, 46029717864602, 42282083090586, 44138294411418);
UPDATE bsc SET product_type = 'roll_on_deo' WHERE variant_id IN (45581427409050);
UPDATE bsc SET product_type = 'face_pack' WHERE variant_id IN (42903641718979);
UPDATE bsc SET product_type = 'nose_strip' WHERE variant_id IN (51770959921519);
UPDATE bsc SET product_type = 'peel_off_mask' WHERE variant_id IN (43695006318746, 42903641653443);
UPDATE bsc SET product_type = 'sheet_mask' WHERE variant_id IN (35844805460122);
UPDATE bsc SET product_type = 'hr_cream_intimate' WHERE variant_id IN (45506626093210);
UPDATE bsc SET product_type = 'hr_spray' WHERE variant_id IN (46845229629594, 45175539302554, 46592214139034);
UPDATE bsc SET product_type = 'lip_care' WHERE variant_id IN (45451478859930);
UPDATE bsc SET product_type = 'perfume_pen' WHERE variant_id IN (48659138936986);
UPDATE bsc SET product_type = 'cartridge_razor' WHERE variant_id IN (43762399477914, 43762382569626, 46693639913626);
UPDATE bsc SET product_type = 'disposable_razor' WHERE variant_id IN (44485222039706, 67833947914394, 44161656389786);
UPDATE bsc SET product_type = 'safety_razor' WHERE variant_id IN (45216538656922);
UPDATE bsc SET product_type = 'body_trimmer' WHERE variant_id IN (48214819504282, 43929835864218, 45326040826010, 45326378270874);
UPDATE bsc SET product_type = 'face_beard_trimmer' WHERE variant_id IN (45401152618650, 44818728616090, 43929806373018, 45015719182490, 45421666795674, 40559642149018);
UPDATE bsc SET product_type = 'head_shaver' WHERE variant_id IN (48994960244890, 43929260097690);
UPDATE bsc SET product_type = 'intimate_trimmer' WHERE variant_id IN (43385950011546);
UPDATE bsc SET product_type = 'multi_groomer' WHERE variant_id IN (45637592154266, 45360085172378, 68377252364442, 45100261245082, 68004852433050, 68407544971418);
UPDATE bsc SET product_type = NULL WHERE variant_id IN (46817192607898);

-- Bombae overrides
UPDATE bombae SET product_type = 'aftershave_balm_gel' WHERE variant_id IN (40275236454595, 51649703706991, 51680334676335);
UPDATE bombae SET product_type = 'soothing_spray' WHERE variant_id IN (52699700167023);
UPDATE bombae SET product_type = 'rug' WHERE variant_id IN (68020723843439);
UPDATE bombae SET product_type = 'toiletry_bag' WHERE variant_id IN (52466769068399);
UPDATE bombae SET product_type = 'tote_bag' WHERE variant_id IN (52824075829615);
UPDATE bombae SET product_type = 'travel_bag' WHERE variant_id IN (42447129280707);
UPDATE bombae SET product_type = 'body_yogurt' WHERE variant_id IN (41745548607683);
UPDATE bombae SET product_type = 'razor_cartridge' WHERE variant_id IN (40930388672707, 42420544504003);
UPDATE bombae SET product_type = 'roll_on_deo' WHERE variant_id IN (51694580498799);
UPDATE bombae SET product_type = 'acne_patch' WHERE variant_id IN (53096147943791);
UPDATE bombae SET product_type = 'eye_patch' WHERE variant_id IN (53191201554799);
UPDATE bombae SET product_type = 'sheet_mask' WHERE variant_id IN (41848161796291, 41699950821571, 41856473432259);
UPDATE bombae SET product_type = 'hr_cream_body' WHERE variant_id IN (41425143005379, 42443181949123, 42524580741315, 42222142161091);
UPDATE bombae SET product_type = 'hr_cream_intimate' WHERE variant_id IN (51694580760943);
UPDATE bombae SET product_type = 'hr_spray' WHERE variant_id IN (42393347883203, 43468146213059);
UPDATE bombae SET product_type = 'hand_care' WHERE variant_id IN (53288876343663);
UPDATE bombae SET product_type = 'lip_care' WHERE variant_id IN (52629798355311);
UPDATE bombae SET product_type = 'bikini_razor' WHERE variant_id IN (41963879858371);
UPDATE bombae SET product_type = 'cartridge_razor' WHERE variant_id IN (40275139264707, 42473990160579, 42621530996931, 42471542456515, 52937545482607);
UPDATE bombae SET product_type = 'disposable_razor' WHERE variant_id IN (52631126966639, 52289184104815, 52287077876079, 41059305095363);
UPDATE bombae SET product_type = 'face_razor' WHERE variant_id IN (42537526853827, 42091864719555, 41038419591363);
UPDATE bombae SET product_type = 'body_trimmer' WHERE variant_id IN (52952478712175);
UPDATE bombae SET product_type = 'face_beard_trimmer' WHERE variant_id IN (43854643232963, 52683689197935, 41842468847811, 51648484606319);
UPDATE bombae SET product_type = 'intimate_trimmer' WHERE variant_id IN (43851468505283);

*/






