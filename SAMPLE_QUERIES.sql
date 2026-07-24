-- Sample queries --

-- Finding the covered and secured parking

SELECT
    pf.facility_id,
    pf.facility_name,
    pf.street_address,
    pf.facility_type,
    MIN(pr.price) AS minimum_price,
    COUNT(ps.space_id) AS available_spaces
FROM parking_facility pf
JOIN parking_space ps
    ON ps.parking_facility_id = pf.facility_id
   AND ps.current_status = 'AVAILABLE'
JOIN parking_rate pr
    ON pr.parking_facility_id = pf.facility_id
   AND pr.is_active_rate = TRUE
WHERE pf.status = 'ACTIVE'
  AND pf.covered_parking = TRUE
  AND pf.secured_parking = TRUE
GROUP BY
    pf.facility_id,
    pf.facility_name,
    pf.street_address,
    pf.facility_type
ORDER BY minimum_price;


-- Driver's can find a parking near an intersection

-- The following parameters can be entered from the mobile app UI
-- :street_a_id
-- :street_b_id
-- :radius_meters

WITH selected_intersection AS (
    SELECT
        si.intersection_id,
        si.intersection_name,
        si.geom
    FROM street_intersection si
    WHERE si.street_1_id = LEAST(
              :street_a_id::UUID,
              :street_b_id::UUID
          )
      AND si.street_2_id = GREATEST(
              :street_a_id::UUID,
              :street_b_id::UUID
          )
)
SELECT
    pf.facility_id,
    pf.facility_name,
    pf.street_address,
    pf.facility_type,
    si.intersection_name,

    ST_Distance(
        pf.geom::geography,
        si.geom::geography
    ) AS distance_from_intersection_meters,

    MIN(pr.price) AS minimum_price,
    COUNT(ps.space_id) AS available_spaces

FROM selected_intersection si

JOIN parking_facility pf
    ON ST_DWithin(
        pf.geom::geography,
        si.geom::geography,
        :radius_meters
    )
JOIN parking_space ps
    ON ps.parking_facility_id = pf.facility_id
   AND ps.current_status = 'AVAILABLE'

JOIN parking_rate pr
    ON pr.parking_facility_id = pf.facility_id
   AND pr.is_active_rate = TRUE

WHERE pf.status = 'ACTIVE'

GROUP BY
    pf.facility_id,
    pf.facility_name,
    pf.street_address,
    pf.facility_type,
    pf.geom,
    si.intersection_name,
    si.geom

ORDER BY
    distance_from_intersection_meters,
    minimum_price;


---- Finding the cheapest and nearest facility within 1 km (1000m).

-- The following parameters can be entered from the mobile app UI
-- :longitude: driver's longitude
-- :latitude: driver's latitude

SELECT  f.facility_id,
        f.facility_name,
        ST_Distance(f.geom, ST_MakePoint(:longitude, :latitude)::geography) / 1000 AS distance_in_km,
        MIN(r.price) AS lowest_hourly_price
 FROM parking_facility f
 JOIN parking_rate r ON r.parking_facility_id = f.facility_id AND r.rate_type = 'HOURLY'
 WHERE  f.status = 'ACTIVE'
        AND ST_DWithin(f.geom, ST_MakePoint(:longitude, :latitude)::geography, 1000)
 GROUP BY f.facility_id
 ORDER BY distance_in_km ASC, lowest_hourly_price ASC;