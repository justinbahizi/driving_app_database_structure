
-- Spatial functionality
CREATE EXTENSION IF NOT EXISTS postgis;

-- UUID generation
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- Drivers
CREATE TABLE driver (
    driver_id            UUID PRIMARY KEY,
    full_name            VARCHAR(150) NOT NULL,
    email                VARCHAR(255) NOT NULL,
    phone_number         VARCHAR(30),
    is_active            BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_driver_email
        UNIQUE (email)
);

-- Vehicles
CREATE TABLE vehicle (
    vehicle_id            UUID PRIMARY KEY,
    driver_id             UUID NOT NULL,
    license_plate         VARCHAR(30) NOT NULL,
    vehicle_length_m      NUMERIC(5,2),
    vehicle_width_m       NUMERIC(5,2),
    vehicle_height_m      NUMERIC(5,2),
    CONSTRAINT fk_vehicle_driver
        FOREIGN KEY (driver_id)
        REFERENCES driver(driver_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_vehicle_dimensions
        CHECK (
            (vehicle_length_m IS NULL OR vehicle_length_m > 0)
            AND
            (vehicle_width_m IS NULL OR vehicle_width_m > 0)
            AND
            (vehicle_height_m IS NULL OR vehicle_height_m > 0)
        )
);

-- Parking Owners
CREATE TABLE parking_owner (
    id                    UUID PRIMARY KEY,
    owner_name            VARCHAR(200) NOT NULL,
    email                 VARCHAR(255),
    phone                 VARCHAR(30),
    is_active             BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_owner_name
        UNIQUE (owner_name)
);

-- Parking Facilities
CREATE TABLE parking_facility (
    facility_id           UUID PRIMARY KEY,
    parking_owner_id      UUID,
    facility_name         VARCHAR(200) NOT NULL,
    facility_type         VARCHAR(50) NOT NULL, -- 'SURFACE_LOT', 'GARAGE','PARKING_RAMP', 'STREET_PARKING','VALET'
    street_address        VARCHAR(50) NOT NULL,
    -- Point geometry in longitude/latitude order.
    geom                   geometry(Point, 4326) NOT NULL,
    covered_parking        BOOLEAN NOT NULL DEFAULT FALSE,
    secured_parking        BOOLEAN NOT NULL DEFAULT FALSE,
    total_spaces           INTEGER NOT NULL DEFAULT 0,
    status                 VARCHAR(50) NOT NULL DEFAULT 'ACTIVE', -- 'ACTIVE', 'TEMPORARILY_CLOSED','CLOSED'
    last_updated_at        TIMESTAMP NOT NULL DEFAULT now(),

    CONSTRAINT fk_facility_owner
        FOREIGN KEY (parking_owner_id)
        REFERENCES parking_owner(id)
        ON DELETE SET NULL,

    CONSTRAINT chk_facility_total_spaces
        CHECK (total_spaces >= 0),

    CONSTRAINT chk_facility_geom_type
        CHECK (GeometryType(geom) = 'POINT'),

    CONSTRAINT chk_facility_geom_valid
        CHECK (ST_IsValid(geom))
);

CREATE INDEX idx_parking_facility_geom
    ON parking_facility
    USING GIST (geom);

CREATE INDEX idx_facility_type_status
    ON parking_facility(facility_type, status);

CREATE INDEX idx_facility_search_attributes
    ON parking_facility(
        status,
        covered_parking,
        secured_parking
    );

-- Parking Spaces - A single spot
CREATE TABLE parking_space (
    space_id              UUID PRIMARY KEY,
    parking_facility_id   UUID NOT NULL,
    space_number          VARCHAR(50) NOT NULL,
    space_type            VARCHAR(50) NOT NULL DEFAULT 'STANDARD', -- 'STANDARD', 'COMPACT', 'LARGE','MOTORCYCLE','ACCESSIBLE','E_V'
    current_status        VARCHAR(50) NOT NULL DEFAULT 'AVAILABLE', -- 'AVAILABLE', 'OCCUPIED', 'RESERVED', 'UNAVAILABLE',
    floor_number          VARCHAR(20),
    maximum_length         NUMERIC(5,2),
    maximum_width          NUMERIC(5,2),
    maximum_height         NUMERIC(5,2),
    status_updated_at      TIMESTAMP NOT NULL DEFAULT now(),

    CONSTRAINT fk_space_facility
        FOREIGN KEY (parking_facility_id)
        REFERENCES parking_facility(facility_id)
        ON DELETE CASCADE,

    CONSTRAINT uq_facility_space
        UNIQUE (parking_facility_id, space_number),

    CONSTRAINT chk_space_dimensions
        CHECK (
            (maximum_length IS NULL OR maximum_length > 0)
            AND
            (maximum_width IS NULL OR maximum_width > 0)
            AND
            (maximum_height IS NULL OR maximum_height > 0)
        )
);

CREATE INDEX idx_parking_space_facility_status
    ON parking_space(parking_facility_id, current_status);

CREATE INDEX idx_available_parking_spaces
    ON parking_space(parking_facility_id, space_type)
    WHERE current_status = 'AVAILABLE';


-- Parking Rates/Prices
CREATE TABLE parking_rate (
    rate_id                UUID PRIMARY KEY,
    parking_facility_id    UUID NOT NULL,
    rate_type              VARCHAR(50) NOT NULL, -- 'HOURLY', 'FLAT', 'DAILY', 'OVERNIGHT','WEEKEND','EVENT'
    price                  NUMERIC(12,2) NOT NULL,
    duration_minutes       INTEGER,
    day_of_week            SMALLINT,
    start_time             TIME,
    end_time               TIME,
    rate_effective_from    TIMESTAMP NOT NULL DEFAULT now(),
    rate_effective_to      TIMESTAMP,
    is_active_rate         BOOLEAN NOT NULL DEFAULT TRUE,
    last_updated_at        TIMESTAMP NOT NULL DEFAULT now(),

    CONSTRAINT fk_rate_facility
        FOREIGN KEY (parking_facility_id)
        REFERENCES parking_facility(facility_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_rate_price
        CHECK (price >= 0),

    CONSTRAINT chk_rate_duration
        CHECK (duration_minutes IS NULL OR duration_minutes > 0),

    CONSTRAINT chk_rate_day
        CHECK (day_of_week IS NULL OR day_of_week BETWEEN 0 AND 6),

    CONSTRAINT chk_rate_effective_period
        CHECK (
            rate_effective_to IS NULL
            OR rate_effective_to > rate_effective_from
        )
);

CREATE INDEX idx_parking_rate_facility_active
    ON parking_rate(parking_facility_id, is_active_rate);

CREATE INDEX idx_parking_rate_price
    ON parking_rate(price)
    WHERE is_active_rate = TRUE;

CREATE INDEX idx_parking_rate_effective_period
    ON parking_rate(rate_effective_from, rate_effective_to);

-- Streets
CREATE TABLE street (
    street_id              UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    street_name            VARCHAR(200) NOT NULL,
    street_suffix          VARCHAR(30),
    geom                    geometry(MultiLineString, 4326) NOT NULL, -- may contain multiple disconnected segments.
    CONSTRAINT uq_street_name
        UNIQUE (street_name, street_suffix),

    CONSTRAINT chk_street_geom_type
        CHECK (GeometryType(geom) = 'MULTILINESTRING'),

    CONSTRAINT chk_street_geom_valid
        CHECK (ST_IsValid(geom))
);

CREATE INDEX idx_street_geom
    ON street
    USING GIST (geom);

CREATE INDEX idx_street_name_lower
    ON street(LOWER(street_name));

-- Street Intersections
CREATE TABLE street_intersection (
    intersection_id        UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    street_1_id            UUID NOT NULL,
    street_2_id            UUID NOT NULL,
    intersection_name      VARCHAR(450),
    geom                    geometry(Point, 4326) NOT NULL, -- -- Exact intersection point
    CONSTRAINT fk_intersection_street_1
        FOREIGN KEY (street_1_id)
        REFERENCES street(street_id)
        ON DELETE CASCADE,

    CONSTRAINT fk_intersection_street_2
        FOREIGN KEY (street_2_id)
        REFERENCES street(street_id)
        ON DELETE CASCADE,

    CONSTRAINT chk_different_intersection_streets
        CHECK (street_1_id <> street_2_id),

    CONSTRAINT uq_street_intersection
        UNIQUE (street_1_id, street_2_id),

    CONSTRAINT chk_intersection_geom_type
        CHECK (GeometryType(geom) = 'POINT'),

    CONSTRAINT chk_intersection_geom_valid
        CHECK (ST_IsValid(geom))
);

CREATE INDEX idx_street_intersection_geom
    ON street_intersection
    USING GIST (geom);

CREATE INDEX idx_intersection_streets
    ON street_intersection(street_1_id, street_2_id);

-- End