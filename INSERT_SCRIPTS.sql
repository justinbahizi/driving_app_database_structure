-- Note: I used the default public schema.

-- Data for drivers
INSERT INTO public.driver (driver_id, full_name, email, phone_number, is_active) VALUES ('55d1860a-db65-4b2a-85b8-5d6d7b9b0c13', 'John Doe', 'john@gmail.com', '078182928219', true);
INSERT INTO public.driver (driver_id, full_name, email, phone_number, is_active) VALUES ('4bfce359-c5a5-42b0-920a-3b119c65dc09', 'Mary Jane', 'mary@yahoo.com', '078182828281', true);

-- Data for vehicles
INSERT INTO public.vehicle (vehicle_id, driver_id, license_plate, vehicle_length_m, vehicle_width_m, vehicle_height_m) VALUES ('1953ac4f-79f2-42d2-8dd7-955c5f2bf274', '55d1860a-db65-4b2a-85b8-5d6d7b9b0c13', 'CH-0012-IL', 4.23, 2.30, 2.10);

-- Data for parking owners
INSERT INTO public.parking_owner (id, owner_name, email, phone, is_active) VALUES ('4bfce359-c5a5-42b0-920a-3b119c65dc09', 'ABC Parking Company LLC', 'abcpark@abc.org', '12922992933', true);

-- Data for parking facilities
INSERT INTO public.parking_facility (facility_id, parking_owner_id, facility_name, facility_type, street_address, geom, covered_parking, secured_parking, total_spaces, status, last_updated_at) VALUES ('0348477d-6fc0-49c8-947d-b07818d6f6eb', '4bfce359-c5a5-42b0-920a-3b119c65dc09', 'Chicago Best Parking', 'GARAGE', '5 S Columbus Drive', 'POINT (-87.6206 41.8829)', true, true, 1000, 'ACTIVE', '2026-07-24 16:45:34.794500');
INSERT INTO public.parking_facility (facility_id, parking_owner_id, facility_name, facility_type, street_address, geom, covered_parking, secured_parking, total_spaces, status, last_updated_at) VALUES ('ecb80d9f-b41c-4636-9f25-4c877c5aa33c', '4bfce359-c5a5-42b0-920a-3b119c65dc09', 'North West Building', 'PARKING_RAMP', '25 N Michigan Avenue', 'POINT (-87.6237 41.8835)', true, true, 3000, 'ACTIVE', '2026-07-24 16:49:22.119052');
INSERT INTO public.parking_facility (facility_id, parking_owner_id, facility_name, facility_type, street_address, geom, covered_parking, secured_parking, total_spaces, status, last_updated_at) VALUES ('2afef19f-d5d9-4d67-93f0-154564eb6326', '4bfce359-c5a5-42b0-920a-3b119c65dc09', '215 S Wabash Avenue Parking', 'SURFACE_LOT', '215 S Wabash Avenue', 'POINT (-87.6257 41.879)', false, false, 400, 'ACTIVE', '2026-07-24 16:53:47.567444');

-- Data for parking rates
INSERT INTO public.parking_rate (rate_id, parking_facility_id, rate_type, price, duration_minutes, day_of_week, start_time, end_time, rate_effective_from, rate_effective_to, is_active_rate, last_updated_at) VALUES ('5c39cdfa-fa2e-4eeb-9b98-a6ec97d51126', '0348477d-6fc0-49c8-947d-b07818d6f6eb', 'HOURLY', 10.00, 60, 1, '06:00:00', '23:59:37', '2026-07-24 19:16:04', '2026-12-24 19:16:16', true, '2026-07-24 19:16:27');
INSERT INTO public.parking_rate (rate_id, parking_facility_id, rate_type, price, duration_minutes, day_of_week, start_time, end_time, rate_effective_from, rate_effective_to, is_active_rate, last_updated_at) VALUES ('452603df-b4d8-4d04-8476-8163b6174200', '0348477d-6fc0-49c8-947d-b07818d6f6eb', 'FLAT', 30.00, 180, 2, '19:18:30', '23:59:37', '2026-07-24 19:18:49', '2026-12-24 19:18:52', true, '2026-07-24 19:19:03');

-- Data for parking spaces
INSERT INTO public.parking_space (space_id, parking_facility_id, space_number, space_type, current_status, floor_number, maximum_length, maximum_width, maximum_height, status_updated_at) VALUES ('55d1860a-db65-4b2a-85b8-5d6d7b9b0c13', '0348477d-6fc0-49c8-947d-b07818d6f6eb', 'P-001', 'STANDARD', 'AVAILABLE', '1', 5.50, 2.50, 2.10, '2026-07-24 18:58:29');

-- Data for streets
INSERT INTO public.street (street_id, street_name, street_suffix, geom) VALUES ('1953ac4f-79f2-42d2-8dd7-955c5f2bf274', 'Michigan', 'Avenue', 'MULTILINESTRING ((-87.6244 41.876, -87.6243 41.88, -87.6242 41.884, -87.6241 41.888))');
INSERT INTO public.street (street_id, street_name, street_suffix, geom) VALUES ('777a6d30-5661-4d88-bf39-42ef405badbe', 'Washington', 'Street', 'MULTILINESTRING ((-87.635 41.883, -87.63 41.8831, -87.6242 41.8832, -87.618 41.8833))');
INSERT INTO public.street (street_id, street_name, street_suffix, geom) VALUES ('5c39cdfa-fa2e-4eeb-9b98-a6ec97d51126', 'Madison', 'Street', 'MULTILINESTRING ((-87.635 41.8818, -87.63 41.8819, -87.62425 41.882, -87.618 41.8821))');

-- Data for street intersections;
INSERT INTO public.street_intersection (intersection_id, street_1_id, street_2_id, intersection_name, geom) VALUES ('1953ac4f-79f2-42d2-8dd7-955c5f2bf274', '1953ac4f-79f2-42d2-8dd7-955c5f2bf274', '777a6d30-5661-4d88-bf39-42ef405badbe', 'Michigan Avenue and Washington Street', 'POINT (-87.6242 41.8832)');
INSERT INTO public.street_intersection (intersection_id, street_1_id, street_2_id, intersection_name, geom) VALUES ('4bfce359-c5a5-42b0-920a-3b119c65dc09', '1953ac4f-79f2-42d2-8dd7-955c5f2bf274', '5c39cdfa-fa2e-4eeb-9b98-a6ec97d51126', 'Michigan Avenue and Madison Street', 'POINT (-87.62425 41.882)');