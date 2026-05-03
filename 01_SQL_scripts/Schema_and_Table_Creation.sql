-- ==============================================
-- Phase 1. Database Setup Expectations
-- ==============================================

USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'LogisticDB')
BEGIN
    ALTER DATABASE LogisticDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE LogisticDB;
END
GO

CREATE DATABASE LogisticDB;
GO

USE LogisticDB;
GO

CREATE SCHEMA LogisticSchema;
GO

-- ==========================================
-- Table 1: `customers`
-- ==========================================

CREATE TABLE LogisticSchema.customers (
	customer_id VARCHAR(50) PRIMARY KEY NOT NULL,
	customer_name VARCHAR(50),
	customer_type VARCHAR(50), 
	credit_terms_days INT,
	primary_freight_type VARCHAR(50),
	account_status VARCHAR(50),
	contract_start_date DATE,
	annual_revenue_potential INT
);
GO

-- ==========================================
-- Table 2: `facilities`
-- ==========================================

CREATE TABLE LogisticSchema.facilities (
	facility_id VARCHAR(50) PRIMARY KEY NOT NULL,
	facility_name VARCHAR(50),
	facility_type VARCHAR(50),
	state VARCHAR(50),
	latitude FLOAT,
	longitude FLOAT,
	dock_doors INT,
	operating_hours VARCHAR(50)
);
GO

-- ==========================================
-- Table 3: `drivers`
-- ==========================================

CREATE TABLE LogisticSchema.drivers (
	driver_id VARCHAR(50) PRIMARY KEY NOT NULL,
	first_name VARCHAR(50), 
	last_name VARCHAR(50),
	hire_date DATE,
	termination_date DATE,
	license_number VARCHAR(50),
	license_state VARCHAR(50),
	date_of_birth DATE,
	home_terminal VARCHAR(50),
	employment_status VARCHAR(50),
	cdl_class VARCHAR(10),
	years_experience INT

);
GO

-- ==========================================
-- Table 5: `trucks`
-- ==========================================

CREATE TABLE LogisticSchema.trucks (
	truck_id VARCHAR(50) PRIMARY KEY NOT NULL,
	unit_number INT,
	make VARCHAR(50),
	model_year INT,
	vin VARCHAR(50),
	acquisition_date DATE,
	acquisition_mileage INT,
	fuel_type VARCHAR(50),
	tank_capacity_gallons INT,
	status VARCHAR(50),
	home_terminal VARCHAR(50)
);
GO

-- ==========================================
-- Table 6: `driver_monthly_metrics`
-- ==========================================

CREATE TABLE LogisticSchema.driver_monthly_metrics (
	driver_id VARCHAR(50),
	month DATE,
	trips_completed INT,
	total_miles INT,
	total_revenue FLOAT,
	average_mpg FLOAT,
	total_fuel_gallons FLOAT,
	on_time_delivery_rate FLOAT,
	average_idle_hours FLOAT,

	PRIMARY KEY (driver_id, month)
);
GO


-- ==========================================
-- Table 9: `routes`
-- ==========================================

CREATE TABLE LogisticSchema.routes (
	route_id VARCHAR(50) PRIMARY KEY NOT NULL,
	origin_city VARCHAR(50),
	origin_state VARCHAR(50),
	destination_city VARCHAR(50),
	destination_state VARCHAR(50),
	typical_distance_miles INT,
	base_rate_per_mile FLOAT,
	fuel_surcharge_rate FLOAT,
	typical_transit_days INT
);
GO

-- ==========================================
-- Table 11: `trailers`
-- ==========================================

CREATE TABLE LogisticSchema.trailers (
	trailer_id VARCHAR(50) PRIMARY KEY NOT NULL,
	trailer_number INT,trailer_type VARCHAR(50),
	length_feet INT,
	model_year INT,
	vin VARCHAR(50),
	acquisition_date DATE,
	status VARCHAR(50),
	current_location VARCHAR(50)
);
GO

-- ==========================================
-- Table 7: `loads`
-- ==========================================

CREATE TABLE LogisticSchema.loads (
	load_id VARCHAR(50) PRIMARY KEY NOT NULL,
	customer_id VARCHAR(50),
	route_id VARCHAR(50),
	load_date DATE,
	load_type VARCHAR(50),
	weight_lbs INT,
	pieces INT,
	revenue FLOAT,
	fuel_surcharge FLOAT,
	accessorial_charges INT,
	load_status VARCHAR(50),
	booking_type VARCHAR(50),

	FOREIGN KEY (customer_id) REFERENCES LogisticSchema.customers(customer_id),
	FOREIGN KEY (route_id) REFERENCES LogisticSchema.routes(route_id)
);
GO

-- ==========================================
-- Table 8: `maintenance_records`
-- ==========================================

CREATE TABLE LogisticSchema.maintenance_records (
	maintenance_id VARCHAR(50) PRIMARY KEY NOT NULL,
	truck_id VARCHAR(50),
	maintenance_date DATE,
	maintenance_type VARCHAR(50),
	odometer_reading INT,
	labor_hours FLOAT,
	labor_cost FLOAT,
	parts_cost FLOAT,
	total_cost FLOAT,
	facility_location VARCHAR(50),
	downtime_hours FLOAT,
	service_description VARCHAR(50),

	FOREIGN KEY (truck_id) REFERENCES LogisticSchema.trucks(truck_id)
);
GO


-- ==========================================
-- Table 13: `truck_utilization_metrics`
-- ==========================================

CREATE TABLE LogisticSchema.truck_utilization_metrics (
	truck_id VARCHAR(50),
	month DATE,
	trips_completed INT,
	total_miles INT,
	total_revenue FLOAT,
	average_mpg FLOAT,
	maintenance_events INT,
	maintenance_cost FLOAT,
	downtime_hours FLOAT,
	utilization_rate FLOAT,

	PRIMARY KEY (truck_id, month)
);
GO

-- ==========================================
-- Table 12: `trips`
-- ==========================================

CREATE TABLE LogisticSchema.trips (
	trip_id VARCHAR(50) PRIMARY KEY NOT NULL,
	load_id VARCHAR(50),
	driver_id VARCHAR(50),
	truck_id VARCHAR(50),
	trailer_id VARCHAR(50),
	dispatch_date DATE,
	actual_distance_miles INT,
	actual_duration_hours FLOAT,
	fuel_gallons_used FLOAT,
	average_mpg FLOAT,
	idle_time_hours FLOAT,
	trip_status VARCHAR(50),

	FOREIGN KEY (load_id) REFERENCES LogisticSchema.loads(load_id),
	FOREIGN KEY (driver_id) REFERENCES LogisticSchema.drivers(driver_id),
	FOREIGN KEY (truck_id) REFERENCES LogisticSchema.trucks(truck_id),
	FOREIGN KEY (trailer_id) REFERENCES LogisticSchema.trailers(trailer_id)
);
GO

-- ==========================================
-- Table 10: `safety_incidents`
-- ==========================================

CREATE TABLE LogisticSchema.safety_incidents (
	incident_id VARCHAR(50) PRIMARY KEY,
	trip_id VARCHAR(50),
	truck_id VARCHAR(50),
	driver_id VARCHAR(50),
	incident_date DATETIME,
	incident_type VARCHAR(50),
	location_city VARCHAR(50),
	location_state VARCHAR(50),
	at_fault_flag VARCHAR(50),
	injury_flag VARCHAR(50),
	vehicle_damage_cost FLOAT,
	cargo_damage_cost FLOAT,
	claim_amount FLOAT,
	preventable_flag VARCHAR(50),
	description VARCHAR(255),

	FOREIGN KEY (trip_id) REFERENCES LogisticSchema.trips(trip_id),
	FOREIGN KEY (truck_id) REFERENCES LogisticSchema.trucks(truck_id),
	FOREIGN KEY (driver_id) REFERENCES LogisticSchema.drivers(driver_id)
);
GO



-- ==========================================
-- Table 4: `delivery_events`
-- ==========================================

CREATE TABLE LogisticSchema.delivery_events (
	event_id VARCHAR(50) PRIMARY KEY NOT NULL,
	load_id VARCHAR(50),
	trip_id VARCHAR(50),
	event_type VARCHAR(50),
	facility_id VARCHAR(50),
	scheduled_datetime DATETIME,
	actual_datetime DATETIME,
	detention_minutes INT,
	on_time_flag VARCHAR(50),
	location_city VARCHAR(50),
	location_state VARCHAR(50),

	FOREIGN KEY (load_id) REFERENCES LogisticSchema.loads(load_id),
	FOREIGN KEY (trip_id) REFERENCES LogisticSchema.trips(trip_id)
);
GO

-- ==========================================
-- Table 14: `fuel_purchases`
-- ==========================================

CREATE TABLE LogisticSchema.fuel_purchases (
	fuel_purchase_id VARCHAR(50) PRIMARY KEY NOT NULL,
	trip_id VARCHAR(50),
	truck_id VARCHAR(50),
	driver_id VARCHAR(50),
	purchase_date DATETIME,
	location_city VARCHAR(50),
	location_state VARCHAR(50),
	gallons FLOAT,
	price_per_gallons FLOAT,
	total_cost FLOAT,
	fuel_card_number VARCHAR(50),

	FOREIGN KEY (trip_id) REFERENCES LogisticSchema.trips(trip_id),
	FOREIGN KEY (truck_id) REFERENCES LogisticSchema.trucks(truck_id),
	FOREIGN KEY (driver_id) REFERENCES LogisticSchema.drivers(driver_id)
);
GO




ALTER TABLE LogisticSchema.facilities
	ADD  city VARCHAR(50)
;
GO

-- Disable all foreign key constraints in the database
EXEC sp_msforeachtable "ALTER TABLE ? NOCHECK CONSTRAINT all";
GO

EXEC sp_msforeachtable "ALTER TABLE ? WITH NOCHECK CHECK CONSTRAINT all";
GO

SELECT 'customers' AS Table_Name, COUNT(*) AS Row_Count FROM LogisticSchema.customers
UNION ALL
SELECT 'delivery_events', COUNT(*) FROM LogisticSchema.delivery_events
UNION ALL
SELECT 'driver_monthly_metrics', COUNT(*) FROM LogisticSchema.driver_monthly_metrics
UNION ALL
SELECT 'drivers', COUNT(*) FROM LogisticSchema.drivers
UNION ALL
SELECT 'facilities', COUNT(*) FROM LogisticSchema.facilities
UNION ALL
SELECT 'fuel_purchases', COUNT(*) FROM LogisticSchema.fuel_purchases
UNION ALL
SELECT 'loads', COUNT(*) FROM LogisticSchema.loads
UNION ALL
SELECT 'maintenance_records', COUNT(*) FROM LogisticSchema.maintenance_records
UNION ALL
SELECT 'routes', COUNT(*) FROM LogisticSchema.routes
UNION ALL
SELECT 'safety_incidents', COUNT(*) FROM LogisticSchema.safety_incidents
UNION ALL
SELECT 'trailers', COUNT(*) FROM LogisticSchema.trailers
UNION ALL
SELECT 'trips', COUNT(*) FROM LogisticSchema.trips
UNION ALL
SELECT 'truck_utilization_metrics', COUNT(*) FROM LogisticSchema.truck_utilization_metrics
UNION ALL
SELECT 'trucks', COUNT(*) FROM LogisticSchema.trucks
ORDER BY Table_Name;

/*
	customers & routes: The foundation of revenue, defining who the logistics company ships for and the physical lanes (origin/destination) they travel.

	loads: The core business transaction. It links a customer to a route and defines the freight being moved and the revenue generated.

	facilities: The physical locations (warehouses, terminals) where pickups and deliveries occur.

	drivers, trucks, & trailers: The physical assets and human capital required to move the freight.

	trips: The operational execution. It ties together the load, driver, and equipment to record the actual journey.

	delivery_events, fuel_purchases, maintenance_records, & safety_incidents: The granular events that happen during a trip that impact operational efficiency, costs, and compliance.

	driver_monthly_metrics & truck_utilization_metrics: Aggregated performance tables used for high-level analytics, answering questions about efficiency, ROI, and reliability over time.
*/

-- ====================================================
-- Phase 2. Data Understanding and Validation
-- ====================================================

-- Data dictionary describing every column

-- ====================================================
-- Table1: `customers`
-- ====================================================

/*
	{
		'customer_id': 'a unique identifier (primary key) used to distinguish one customer from another and link their personal details to specific orders, shipments, or payments across the database. ',
		'customer_name': 'the descriptive field that stores the full legal name or trade name of the individual or business entity responsible for the shipment.',
		'customer_type': 'a classification field used to categorize clients based on their business relationship, such as distinguishing between individual retail consumers (B2C) and corporate business entities (B2B).',
		'credit_terms_days':  'the agreed-upon number of days a customer has to pay their invoice after the billing date before the payment is considered overdue.',
		'primary_freight_type': ' the default mode or category of transport a customer predominantly uses, such as Less-than-Truckload (LTL), Full Truckload (FTL), or Intermodal, to streamline automated carrier selection and rate quoting.',
		'account_status': 'the current standing of a customer's account—such as Active, Inactive, or On Hold—to determine if they are authorized to book new shipments or if services should be restricted due to payment issues.',
		'contract_start_date': 'the official calendar day when the service agreement between the provider and the customer begins, signifying the point from which negotiated rates and terms become legally effective.',
		'annual_revenue_potential': 'the estimated total dollar amount a customer is expected to spend on shipping services over a year, used to prioritize high-value accounts and allocate sales resources effectively',
	}
*/
USE LogisticDB;
GO

-- ====================================================
-- Table2: `delivery_events`
-- ====================================================

/*
	{
		'event_id': 'a unique identifier (primary key) for a specific milestone or tracking event during a trip.',
		'load_id': 'a foreign key linking the event to the specific freight shipment being moved.',
		'trip_id': 'a foreign key linking the event to the specific dispatch/journey.',
		'event_type': 'the category of the logged event, such as Pickup, Delivery, Check-call, or Delay.',
		'facility_id': 'a foreign key linking to the specific terminal or warehouse where the event occurred.',
		'scheduled_datetime': 'the original planned date and time for the pickup or delivery to take place.',
		'actual_datetime': 'the exact timestamp when the truck actually arrived or the event physically occurred.',
		'detention_minutes': 'the amount of time a driver spent waiting at a facility beyond the allotted free time, often used to calculate penalty fees.',
		'on_time_flag': 'a binary indicator (e.g., Yes/No) showing whether the event occurred on or before the scheduled appointment time.',
		'location_city': 'the city where the tracking event was recorded.',
		'location_state': 'the state where the tracking event was recorded.'
	}
*/

-- ====================================================
-- Table 3: `facilities`
-- ====================================================

/*
	{
		'facility_id': 'a unique identifier (primary key) for a physical location within the logistics network.',
		'facility_name': 'the operational or commercial name of the building, terminal, or warehouse.',
		'facility_type': 'the classification of the location, such as Cross-dock, Warehouse, Drop-yard, or Maintenance Shop.',
		'state': 'the geographic state where the facility is located.',
		'latitude': 'the geographic coordinate used for routing, mapping, and distance calculations.',
		'longitude': 'the geographic coordinate used for routing, mapping, and distance calculations.',
		'dock_doors': 'the total number of loading docks available, indicating the volume capacity of the facility.',
		'operating_hours': 'the standard open and close times of the facility, impacting scheduling and delivery windows.'
	}
*/

-- ====================================================
-- Table 4: `drivers`
-- ====================================================

/*
	{
		'driver_id': 'a unique identifier (primary key) for an individual truck driver employed or contracted by the company.',
		'first_name': 'the legal first name of the driver.',
		'last_name': 'the legal last name of the driver.',
		'hire_date': 'the calendar day the driver was officially employed or contracted.',
		'termination_date': 'the calendar day the driver left the company, if applicable (NULL for active drivers).',
		'license_number': 'the official alphanumeric string on the driver''s Commercial Driver''s License (CDL).',
		'license_state': 'the issuing state of the driver''s CDL.',
		'date_of_birth': 'the driver''s date of birth, used for demographic tracking and insurance compliance.',
		'home_terminal': 'the primary facility or hub that the driver is dispatched out of or returns to.',
		'employment_status': 'the current working state of the driver, such as Active, Terminated, or On Leave.',
		'cdl_class': 'the classification of the driver''s license (e.g., Class A) dictating the type of equipment they can legally operate.',
		'years_experience': 'the total number of years the individual has been driving commercial vehicles.'
	}
*/

-- ====================================================
-- Table 5: `trucks`
-- ====================================================

/*
	{
		'truck_id': 'a unique identifier (primary key) for a specific tractor/power unit in the fleet.',
		'unit_number': 'an internal asset tracking number painted on or assigned to the truck.',
		'make': 'the manufacturer of the truck (e.g., Freightliner, Peterbilt, Volvo).',
		'model_year': 'the manufacturing year of the vehicle, used to determine lifecycle and depreciation.',
		'vin': 'the 17-character Vehicle Identification Number assigned by the manufacturer.',
		'acquisition_date': 'the date the company purchased or leased the truck.',
		'acquisition_mileage': 'the number of miles on the odometer at the time the truck entered the fleet.',
		'fuel_type': 'the type of fuel the engine requires, typically Diesel.',
		'tank_capacity_gallons': 'the maximum amount of fuel the truck can hold, used for range and routing calculations.',
		'status': 'the current operational state of the truck (e.g., Active, In Shop, Sold).',
		'home_terminal': 'the physical yard or location where the truck is permanently assigned.'
	}
*/

-- ====================================================
-- Table 6: `driver_monthly_metrics`
-- ====================================================

/*
	{
		'driver_id': 'a foreign key linking to the driver being evaluated (part of the composite primary key).',
		'month': 'the specific calendar month and year being aggregated (part of the composite primary key).',
		'trips_completed': 'the total number of assigned dispatch trips successfully finished by the driver in that month.',
		'total_miles': 'the aggregate distance driven by the driver over the course of the month.',
		'total_revenue': 'the total gross revenue generated by the loads this specific driver moved.',
		'average_mpg': 'the driver''s monthly average Miles Per Gallon, a key metric for driving efficiency and fuel savings.',
		'total_fuel_gallons': 'the absolute volume of fuel consumed by the driver over the month.',
		'on_time_delivery_rate': 'the percentage of the driver''s deliveries that arrived on or before the appointment time.',
		'average_idle_hours': 'the average amount of time the truck engine was left running while parked, indicating fuel waste.'
	}
*/

-- ====================================================
-- Table 7: `routes`
-- ====================================================

/*
	{
		'route_id': 'a unique identifier (primary key) for a specific origin-to-destination shipping lane.',
		'origin_city': 'the starting city for this specific freight lane.',
		'origin_state': 'the starting state for this specific freight lane.',
		'destination_city': 'the ending city for this specific freight lane.',
		'destination_state': 'the ending state for this specific freight lane.',
		'typical_distance_miles': 'the standard expected mileage to travel between the origin and destination.',
		'base_rate_per_mile': 'the standard contractual dollar amount charged to a customer per mile driven on this lane.',
		'fuel_surcharge_rate': 'an additional per-mile charge applied to offset fluctuating diesel prices for this lane.',
		'typical_transit_days': 'the standard expected number of days required to move freight from the origin to the destination.'
	}
*/

-- ====================================================
-- Table 8: `trailers`
-- ====================================================

/*
	{
		'trailer_id': 'a unique identifier (primary key) for a specific piece of trailing equipment.',
		'trailer_number': 'the internal tracking number printed on the trailer.',
		'trailer_type': 'the physical design of the trailer, such as Dry Van, Reefer (Refrigerated), or Flatbed.',
		'length_feet': 'the physical length of the trailer (e.g., 48, 53), determining cargo volume capacity.',
		'model_year': 'the manufacturing year of the trailer.',
		'vin': 'the unique Vehicle Identification Number for the trailer.',
		'acquisition_date': 'the date the trailer was added to the company''s fleet.',
		'status': 'the operational condition of the trailer (e.g., Active, Maintenance, Out of Service).',
		'current_location': 'the last known facility or terminal where the trailer was dropped or located.'
	}
*/

-- ====================================================
-- Table 9: `loads`
-- ====================================================

/*
	{
		'load_id': 'a unique identifier (primary key) for a specific shipment order requested by a customer.',
		'customer_id': 'a foreign key linking the load to the paying customer.',
		'route_id': 'a foreign key linking the load to the specific geographic lane it travels.',
		'load_date': 'the date the shipment is officially booked or scheduled to move.',
		'load_type': 'the configuration of the freight, such as Full Truckload (FTL) or Less-Than-Truckload (LTL).',
		'weight_lbs': 'the total physical weight of the cargo, critical for legal road limits and equipment selection.',
		'pieces': 'the physical count of pallets, boxes, or units comprising the shipment.',
		'revenue': 'the primary dollar amount billed to the customer for moving this specific load.',
		'fuel_surcharge': 'the specific fuel offset fee charged to the customer for this load.',
		'accessorial_charges': 'extra fees applied for additional services (e.g., tarping, inside delivery, lumper fees).',
		'load_status': 'the current lifecycle state of the order, such as Booked, In Transit, or Delivered.',
		'booking_type': 'the method by which the freight was acquired, such as Contract or Spot Market.'
	}
*/

-- ====================================================
-- Table 10: `maintenance_records`
-- ====================================================

/*
	{
		'maintenance_id': 'a unique identifier (primary key) for a specific repair or service event on a piece of equipment.',
		'truck_id': 'a foreign key linking the maintenance record to the specific truck that was serviced.',
		'maintenance_date': 'the date the service was performed.',
		'maintenance_type': 'the category of service, such as Preventative, Emergency Repair, or Tire Replacement.',
		'odometer_reading': 'the exact mileage on the truck at the moment the service was performed.',
		'labor_hours': 'the total number of mechanic hours billed for the service.',
		'labor_cost': 'the dollar amount spent on mechanic labor.',
		'parts_cost': 'the dollar amount spent on physical replacement parts and fluids.',
		'total_cost': 'the combined total expense (labor + parts) for the maintenance event.',
		'facility_location': 'the shop or terminal where the work was executed.',
		'downtime_hours': 'the total hours the truck was physically out of service and unable to generate revenue.',
		'service_description': 'a brief text summary of the exact work performed during the maintenance event.'
	}
*/

-- ====================================================
-- Table 11: `truck_utilization_metrics`
-- ====================================================

/*
	{
		'truck_id': 'a foreign key linking to the specific asset being evaluated (part of the composite primary key).',
		'month': 'the specific calendar month and year being aggregated (part of the composite primary key).',
		'trips_completed': 'the total number of individual dispatches this truck completed in the month.',
		'total_miles': 'the total physical distance the truck covered over the month.',
		'total_revenue': 'the gross revenue generated by loads transported in this specific truck.',
		'average_mpg': 'the monthly fuel efficiency of the physical truck engine.',
		'maintenance_events': 'the total count of times this truck was brought into the shop during the month.',
		'maintenance_cost': 'the total dollar amount spent on repairs for this truck over the month.',
		'downtime_hours': 'the aggregate number of hours the truck was broken down or in the shop.',
		'utilization_rate': 'the percentage of available monthly hours the truck was actively assigned to loads.'
	}
*/

-- ====================================================
-- Table 12: `trips`
-- ====================================================

/*
	{
		'trip_id': 'a unique identifier (primary key) for the operational execution of moving a load.',
		'load_id': 'a foreign key linking the trip to the commercial customer order.',
		'driver_id': 'a foreign key assigning a specific human operator to the journey.',
		'truck_id': 'a foreign key assigning a specific power unit to the journey.',
		'trailer_id': 'a foreign key assigning a specific trailing unit to the journey.',
		'dispatch_date': 'the calendar day the driver was officially told to begin the trip.',
		'actual_distance_miles': 'the real-world mileage driven to complete the trip, which may differ from the route''s typical distance.',
		'actual_duration_hours': 'the total time taken from dispatch to final delivery completion.',
		'fuel_gallons_used': 'the exact volume of fuel consumed during this specific trip.',
		'average_mpg': 'the fuel efficiency achieved on this specific journey.',
		'idle_time_hours': 'the amount of time the truck was left idling during this trip.',
		'trip_status': 'the operational state of the journey, such as Dispatched, En Route, or Completed.'
	}
*/

-- ====================================================
-- Table 13: `safety_incidents`
-- ====================================================

/*
	{
		'incident_id': 'a unique identifier (primary key) for a recorded safety event, accident, or compliance violation.',
		'trip_id': 'a foreign key linking the incident to the specific trip where it occurred.',
		'truck_id': 'a foreign key linking the incident to the physical vehicle involved.',
		'driver_id': 'a foreign key linking the incident to the operator driving at the time.',
		'incident_date': 'the exact date and time the safety event happened.',
		'incident_type': 'the classification of the event, such as Collision, DOT Violation, or Cargo Damage.',
		'location_city': 'the city where the incident occurred.',
		'location_state': 'the state where the incident occurred.',
		'at_fault_flag': 'a binary indicator of whether the company/driver was legally determined to be at fault.',
		'injury_flag': 'a binary indicator of whether any party was physically hurt during the incident.',
		'vehicle_damage_cost': 'the estimated or actual dollar amount required to repair the company's equipment.',
		'cargo_damage_cost': 'the dollar value of customer freight ruined or lost during the incident.',
		'claim_amount': 'the total financial insurance claim filed as a result of the incident.',
		'preventable_flag': 'an internal safety classification indicating if the driver could have reasonably avoided the incident.',
		'description': 'a narrative text summary detailing how the incident unfolded.'
	}
*/

-- ====================================================
-- Table 14: `fuel_purchases`
-- ====================================================

/*
	{
		'fuel_purchase_id': 'a unique identifier (primary key) for a specific fuel transaction at a pump.',
		'trip_id': 'a foreign key linking the fuel purchase to the active trip occurring at that time.',
		'truck_id': 'a foreign key linking the fuel purchase to the specific truck being filled.',
		'driver_id': 'a foreign key linking the fuel purchase to the driver who swiped the card.',
		'purchase_date': 'the exact date and time the transaction was processed.',
		'location_city': 'the city where the truck stop or fuel station is located.',
		'location_state': 'the state where the truck stop or fuel station is located.',
		'gallons': 'the precise volume of diesel pumped into the truck.',
		'price_per_gallons': 'the cost of one gallon of fuel at that specific station on that day.',
		'total_cost': 'the total dollar amount billed to the company for the transaction.',
		'fuel_card_number': 'the identifier for the physical corporate credit card used to authorize the purchase.'
	}
*/


-- check for nulls
-- Table 1: `customers`

SELECT
	count(*) Total_Nr_of_rows,
	SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS CID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN customer_name IS NULL THEN 1 ELSE 0 END) AS Cname_Total_Nr_OF_Nulls,
	SUM(CASE WHEN customer_type IS NULL THEN 1 ELSE 0 END) AS Ctype_Total_Nr_OF_Nulls,
	SUM(CASE WHEN credit_terms_days IS NULL THEN 1 ELSE 0 END) AS CreditTermsDays_Total_Nr_OF_Nulls,
	SUM(CASE WHEN primary_freight_type IS NULL THEN 1 ELSE 0 END) AS PFT_Total_Nr_OF_Nulls,
	SUM(CASE WHEN account_status IS NULL THEN 1 ELSE 0 END) AS AcctStats_Total_Nr_OF_Nulls,
	SUM(CASE WHEN contract_start_date IS NULL THEN 1 ELSE 0 END) AS CSD_Total_Nr_OF_Nulls,
	SUM(CASE WHEN annual_revenue_potential IS NULL THEN 1 ELSE 0 END) AS ARP_Total_Nr_OF_Nulls
FROM LogisticSchema.customers;
GO

-- Table 2 : `delivery_events`

SELECT
	count(*) AS Total_Nr_of_rows,
	SUM(CASE WHEN event_id IS NULL THEN 1 ELSE 0 END) AS EID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN load_id IS NULL THEN 1 ELSE 0 END) AS LID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trip_id IS NULL THEN 1 ELSE 0 END) AS TID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN event_type IS NULL THEN 1 ELSE 0 END) AS EventType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN facility_id IS NULL THEN 1 ELSE 0 END) AS FID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN scheduled_datetime IS NULL THEN 1 ELSE 0 END) AS SD_Total_Nr_OF_Nulls,
	SUM(CASE WHEN actual_datetime IS NULL THEN 1 ELSE 0 END) AS AD_Total_Nr_OF_Nulls,
	SUM(CASE WHEN detention_minutes IS NULL THEN 1 ELSE 0 END) AS Dmin_Total_Nr_OF_Nulls,
	SUM(CASE WHEN on_time_flag IS NULL THEN 1 ELSE 0 END) AS OTF_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_city IS NULL THEN 1 ELSE 0 END) AS LocCity_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_state IS NULL THEN 1 ELSE 0 END) AS LocState_Total_Nr_OF_Nulls
FROM LogisticSchema.delivery_events
GO

-- Table 3: `driver_monthly_metrics`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN driver_id IS NULL THEN 1 ELSE 0 END) AS DID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN month IS NULL THEN 1 ELSE 0 END) AS month_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trips_completed IS NULL THEN 1 ELSE 0 END) AS TC_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_miles IS NULL THEN 1 ELSE 0 END) AS Tmiles_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_revenue IS NULL THEN 1 ELSE 0 END) AS TRevenue_Total_Nr_OF_Nulls,
	SUM(CASE WHEN average_mpg IS NULL THEN 1 ELSE 0 END) AS AMPG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_fuel_gallons IS NULL THEN 1 ELSE 0 END) AS TFG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN on_time_delivery_rate IS NULL THEN 1 ELSE 0 END) AS OTDR_Total_Nr_OF_Nulls,
	SUM(CASE WHEN average_idle_hours IS NULL THEN 1 ELSE 0 END) AS ADH_Total_Nr_OF_Nulls
FROM [LogisticSchema].[driver_monthly_metrics]

-- Table 4: `drivers`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN driver_id IS NULL THEN 1 ELSE 0 END) AS DID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN first_name IS NULL THEN 1 ELSE 0 END) AS FName_Total_Nr_OF_Nulls,
	SUM(CASE WHEN last_name IS NULL THEN 1 ELSE 0 END) AS LName_Total_Nr_OF_Nulls,
	SUM(CASE WHEN hire_date IS NULL THEN 1 ELSE 0 END) AS HireDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN termination_date IS NULL THEN 1 ELSE 0 END) AS Tdate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN license_number IS NULL THEN 1 ELSE 0 END) AS LNumber_Total_Nr_OF_Nulls,
	SUM(CASE WHEN license_state IS NULL THEN 1 ELSE 0 END) AS Lstate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN date_of_birth IS NULL THEN 1 ELSE 0 END) AS DOB_Total_Nr_OF_Nulls,
	SUM(CASE WHEN home_terminal IS NULL THEN 1 ELSE 0 END) AS HomeTerminal_Total_Nr_OF_Nulls,
	SUM(CASE WHEN employment_status IS NULL THEN 1 ELSE 0 END) AS EmploymentStats_Total_Nr_OF_Nulls,
	SUM(CASE WHEN cdl_class IS NULL THEN 1 ELSE 0 END) AS CClass_Total_Nr_OF_Nulls,
	SUM(CASE WHEN years_experience IS NULL THEN 1 ELSE 0 END) AS YrsXp_Total_Nr_OF_Nulls
FROM [LogisticSchema].[drivers]

-- Table 5: `facilities`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN facility_id IS NULL THEN 1 ELSE 0 END) AS FID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN facility_name IS NULL THEN 1 ELSE 0 END) AS FName_Total_Nr_OF_Nulls,
	SUM(CASE WHEN facility_type IS NULL THEN 1 ELSE 0 END) AS FType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN state IS NULL THEN 1 ELSE 0 END) AS state_Total_Nr_OF_Nulls,
	SUM(CASE WHEN latitude IS NULL THEN 1 ELSE 0 END) AS lat_Total_Nr_OF_Nulls,
	SUM(CASE WHEN longitude IS NULL THEN 1 ELSE 0 END) AS lon_Total_Nr_OF_Nulls,
	SUM(CASE WHEN dock_doors IS NULL THEN 1 ELSE 0 END) AS DDorrs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN operating_hours IS NULL THEN 1 ELSE 0 END) AS OpHrs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN city IS NULL THEN 1 ELSE 0 END) AS city_Total_Nr_OF_Nulls
FROM [LogisticSchema].[facilities];
GO

-- Table 6: `fuel_purchases`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN fuel_purchase_id IS NULL THEN 1 ELSE 0 END) AS FPID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trip_id IS NULL THEN 1 ELSE 0 END) AS TripID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TruckID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN driver_id IS NULL THEN 1 ELSE 0 END) AS DID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN purchase_date IS NULL THEN 1 ELSE 0 END) AS PDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_city IS NULL THEN 1 ELSE 0 END) AS LocCity_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_state IS NULL THEN 1 ELSE 0 END) AS LocState_Total_Nr_OF_Nulls,
	SUM(CASE WHEN gallons IS NULL THEN 1 ELSE 0 END) AS galllons_Total_Nr_OF_Nulls,
	SUM(CASE WHEN price_per_gallons IS NULL THEN 1 ELSE 0 END) AS PPG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_cost IS NULL THEN 1 ELSE 0 END) AS TC_Total_Nr_OF_Nulls,
	SUM(CASE WHEN fuel_card_number IS NULL THEN 1 ELSE 0 END) AS FCN_Total_Nr_OF_Nulls
FROM [LogisticSchema].[fuel_purchases];
GO

-- Table 7: `loads`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN load_id IS NULL THEN 1 ELSE 0 END) AS LID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS CID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN route_id IS NULL THEN 1 ELSE 0 END) AS RID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN load_date IS NULL THEN 1 ELSE 0 END) AS LDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN load_type IS NULL THEN 1 ELSE 0 END) AS LType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN weight_lbs IS NULL THEN 1 ELSE 0 END) AS Wlbs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN pieces IS NULL THEN 1 ELSE 0 END) AS pieces_Total_Nr_OF_Nulls,
	SUM(CASE WHEN revenue IS NULL THEN 1 ELSE 0 END) AS revenue_Total_Nr_OF_Nulls,
	SUM(CASE WHEN fuel_surcharge IS NULL THEN 1 ELSE 0 END) AS FuelSur_Total_Nr_OF_Nulls,
	SUM(CASE WHEN accessorial_charges IS NULL THEN 1 ELSE 0 END) AS AcceCharges_Total_Nr_OF_Nulls,
	SUM(CASE WHEN load_status IS NULL THEN 1 ELSE 0 END) AS LStatus_Total_Nr_OF_Nulls,
	SUM(CASE WHEN booking_type IS NULL THEN 1 ELSE 0 END) AS BType_Total_Nr_OF_Nulls
FROM [LogisticSchema].[loads];
GO

-- Table 8: `maintenance_records`

SELECT 
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN maintenance_id IS NULL THEN 1 ELSE 0 END) AS MID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN maintenance_date IS NULL THEN 1 ELSE 0 END) AS MDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN maintenance_type IS NULL THEN 1 ELSE 0 END) AS OReading_Total_Nr_OF_Nulls,
	SUM(CASE WHEN labor_hours IS NULL THEN 1 ELSE 0 END) AS LHours_Total_Nr_OF_Nulls,
	SUM(CASE WHEN labor_cost IS NULL THEN 1 ELSE 0 END) AS LCost_Total_Nr_OF_Nulls,
	SUM(CASE WHEN parts_cost IS NULL THEN 1 ELSE 0 END) AS PCost_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_cost IS NULL THEN 1 ELSE 0 END) AS TCost_Total_Nr_OF_Nulls,
	SUM(CASE WHEN facility_location IS NULL THEN 1 ELSE 0 END) AS FLoc_Total_Nr_OF_Nulls,
	SUM(CASE WHEN downtime_hours IS NULL THEN 1 ELSE 0 END) AS Dhrs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN service_description IS NULL THEN 1 ELSE 0 END) AS SDescription_Total_Nr_OF_Nulls
FROM  [LogisticSchema].[maintenance_records];
GO

-- Table 9: `routes`

SELECT
	count(*) AS Total_NR_Of_Rows,
	SUM(CASE WHEN route_id IS NULL THEN 1 ELSE 0 END) AS RID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN origin_city IS NULL THEN 1 ELSE 0 END) AS OCity_Total_Nr_OF_Nulls,
	SUM(CASE WHEN origin_state IS NULL THEN 1 ELSE 0 END) AS OState_Total_Nr_OF_Nulls,
	SUM(CASE WHEN destination_city IS NULL THEN 1 ELSE 0 END) AS DCity_Total_Nr_OF_Nulls,
	SUM(CASE WHEN destination_state IS NULL THEN 1 ELSE 0 END) AS DState_Total_Nr_OF_Nulls,
	SUM(CASE WHEN typical_distance_miles IS NULL THEN 1 ELSE 0 END) AS TDM_Total_Nr_OF_Nulls,
	SUM(CASE WHEN base_rate_per_mile IS NULL THEN 1 ELSE 0 END) AS BRPM_Total_Nr_OF_Nulls,
	SUM(CASE WHEN fuel_surcharge_rate IS NULL THEN 1 ELSE 0 END) AS FSR_Total_Nr_OF_Nulls,
	SUM(CASE WHEN typical_transit_days IS NULL THEN 1 ELSE 0 END) AS TTD_Total_Nr_OF_Nulls
FROM [LogisticSchema].[routes];
GO

-- Table 10: `safety_incidents`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN incident_id IS NULL THEN 1 ELSE 0 END) AS IID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trip_id IS NULL THEN 1 ELSE 0 END) AS TripID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TruckID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN driver_id IS NULL THEN 1 ELSE 0 END) AS DID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN incident_date IS NULL THEN 1 ELSE 0 END) AS IDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN incident_type IS NULL THEN 1 ELSE 0 END) AS IType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_city IS NULL THEN 1 ELSE 0 END) AS locCity_Total_Nr_OF_Nulls,
	SUM(CASE WHEN location_state IS NULL THEN 1 ELSE 0 END) AS locState_Total_Nr_OF_Nulls,
	SUM(CASE WHEN at_fault_flag IS NULL THEN 1 ELSE 0 END) AS AFF_Total_Nr_OF_Nulls,
	SUM(CASE WHEN injury_flag IS NULL THEN 1 ELSE 0 END) AS IFlag_Total_Nr_OF_Nulls,
	SUM(CASE WHEN vehicle_damage_cost IS NULL THEN 1 ELSE 0 END) AS VDC_Total_Nr_OF_Nulls,
	SUM(CASE WHEN cargo_damage_cost IS NULL THEN 1 ELSE 0 END) AS CDC_Total_Nr_OF_Nulls,
	SUM(CASE WHEN claim_amount IS NULL THEN 1 ELSE 0 END) AS ClAmt_Total_Nr_OF_Nulls,
	SUM(CASE WHEN preventable_flag IS NULL THEN 1 ELSE 0 END) AS PrevFlag_Total_Nr_OF_Nulls,
	SUM(CASE WHEN description IS NULL THEN 1 ELSE 0 END) AS Description_Total_Nr_OF_Nulls
FROM [LogisticSchema].[safety_incidents];
GO

-- Table 11: `trailers`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN trailer_id IS NULL THEN 1 ELSE 0 END) AS TID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trailer_number IS NULL THEN 1 ELSE 0 END) AS TNr_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trailer_type IS NULL THEN 1 ELSE 0 END) AS TType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN length_feet IS NULL THEN 1 ELSE 0 END) AS LFeet_Total_Nr_OF_Nulls,
	SUM(CASE WHEN model_year IS NULL THEN 1 ELSE 0 END) AS Myear_Total_Nr_OF_Nulls,
	SUM(CASE WHEN vin IS NULL THEN 1 ELSE 0 END) AS vin_Total_Nr_OF_Nulls,
	SUM(CASE WHEN acquisition_date IS NULL THEN 1 ELSE 0 END) AS AcqDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS status_Total_Nr_OF_Nulls,
	SUM(CASE WHEN current_location IS NULL THEN 1 ELSE 0 END) AS CLoc_Total_Nr_OF_Nulls
FROM [LogisticSchema].[trailers];
GO

-- Table 12: `trips`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN trip_id IS NULL THEN 1 ELSE 0 END) AS TripID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN load_id IS NULL THEN 1 ELSE 0 END) AS LID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN driver_id IS NULL THEN 1 ELSE 0 END) AS DID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TruckID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trailer_id IS NULL THEN 1 ELSE 0 END) AS TrailerID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN dispatch_date IS NULL THEN 1 ELSE 0 END) AS DDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN actual_distance_miles IS NULL THEN 1 ELSE 0 END) AS ADM_Total_Nr_OF_Nulls,
	SUM(CASE WHEN actual_duration_hours IS NULL THEN 1 ELSE 0 END) AS ADH_Total_Nr_OF_Nulls,
	SUM(CASE WHEN fuel_gallons_used IS NULL THEN 1 ELSE 0 END) AS FGU_Total_Nr_OF_Nulls,
	SUM(CASE WHEN average_mpg IS NULL THEN 1 ELSE 0 END) AS AMPG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN idle_time_hours IS NULL THEN 1 ELSE 0 END) AS ITHrs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trip_status IS NULL THEN 1 ELSE 0 END) AS TripStatus_Total_Nr_OF_Nulls
FROM [LogisticSchema].[trips];
GO

-- Table 13: `truck_utilization_metrics`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TruckID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN month IS NULL THEN 1 ELSE 0 END) AS month_Total_Nr_OF_Nulls,
	SUM(CASE WHEN trips_completed IS NULL THEN 1 ELSE 0 END) AS Tcompleted_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_miles IS NULL THEN 1 ELSE 0 END) AS TMiles_Total_Nr_OF_Nulls,
	SUM(CASE WHEN total_revenue IS NULL THEN 1 ELSE 0 END) AS TRev_Total_Nr_OF_Nulls,
	SUM(CASE WHEN average_mpg IS NULL THEN 1 ELSE 0 END) AS AMPG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN maintenance_events IS NULL THEN 1 ELSE 0 END) AS MEvents_Total_Nr_OF_Nulls,
	SUM(CASE WHEN maintenance_cost IS NULL THEN 1 ELSE 0 END) AS MCost_Total_Nr_OF_Nulls,
	SUM(CASE WHEN downtime_hours IS NULL THEN 1 ELSE 0 END) AS DHrs_Total_Nr_OF_Nulls,
	SUM(CASE WHEN utilization_rate IS NULL THEN 1 ELSE 0 END) AS URate_Total_Nr_OF_Nulls
FROM [LogisticSchema].[truck_utilization_metrics];
GO

-- Table 14: `Trucks`

SELECT
	count(*) AS Total_Nr_Of_Rows,
	SUM(CASE WHEN truck_id IS NULL THEN 1 ELSE 0 END) AS TID_Total_Nr_OF_Nulls,
	SUM(CASE WHEN unit_number IS NULL THEN 1 ELSE 0 END) AS UnitNr_Total_Nr_OF_Nulls,
	SUM(CASE WHEN make IS NULL THEN 1 ELSE 0 END) AS make_Total_Nr_OF_Nulls,
	SUM(CASE WHEN model_year IS NULL THEN 1 ELSE 0 END) AS MYr_Total_Nr_OF_Nulls,
	SUM(CASE WHEN vin IS NULL THEN 1 ELSE 0 END) AS vin_Total_Nr_OF_Nulls,
	SUM(CASE WHEN acquisition_date IS NULL THEN 1 ELSE 0 END) AS AcqDate_Total_Nr_OF_Nulls,
	SUM(CASE WHEN acquisition_mileage IS NULL THEN 1 ELSE 0 END) AS AcqMil_Total_Nr_OF_Nulls,
	SUM(CASE WHEN fuel_type IS NULL THEN 1 ELSE 0 END) AS FType_Total_Nr_OF_Nulls,
	SUM(CASE WHEN tank_capacity_gallons IS NULL THEN 1 ELSE 0 END) AS TCG_Total_Nr_OF_Nulls,
	SUM(CASE WHEN status IS NULL THEN 1 ELSE 0 END) AS satus_Total_Nr_OF_Nulls,
	SUM(CASE WHEN home_terminal IS NULL THEN 1 ELSE 0 END) AS HTerm_Total_Nr_OF_Nulls
FROM [LogisticSchema].[trucks];
GO

-- check for duplicates in `customer` table

WITH CTE_customer_duplicate AS (
	SELECT
		customer_id,
		ROW_NUMBER() OVER ( PARTITION BY customer_name,
										  customer_type,
										  credit_terms_days,
										  primary_freight_type,
										  account_status, 
										  contract_start_date,
										  annual_revenue_potential 
							ORDER BY customer_id ) AS duplicate_check
	FROM LogisticSchema.customers
)
	SELECT
		count(*) AS Customer_Total_Nr_Of_Duplicate
	FROM CTE_customer_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `delivery_events` table

WITH CTE_delivery_events_duplicate AS (
	SELECT
		event_id,
		ROW_NUMBER() OVER ( PARTITION BY load_id, 
										 trip_id, 
										 event_type, 
										 facility_id, 
										 scheduled_datetime,
										 actual_datetime,
										 detention_minutes,
										 on_time_flag,
										 location_city, 
										 location_state 
							ORDER BY event_id) AS duplicate_check
	FROM LogisticSchema.delivery_events
)
	SELECT
		count(*) AS Devents_Total_Nr_Of_Duplicate
	FROM CTE_delivery_events_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `delivery_events` table

WITH CTE_delivery_events_duplicate AS (
	SELECT
		event_id,
		ROW_NUMBER() OVER ( PARTITION BY load_id, 
										 trip_id, 
										 event_type, 
										 facility_id, 
										 scheduled_datetime,
										 actual_datetime,
										 detention_minutes,
										 on_time_flag,
										 location_city, 
										 location_state 
							ORDER BY event_id) AS duplicate_check
	FROM LogisticSchema.delivery_events
)
	SELECT
		count(*) AS Devents_Total_Nr_Of_Duplicate
	FROM CTE_delivery_events_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `driver_monthly_metrics` table
USE LogisticDB;
GO

WITH CTE_driver_monthly_metrics_duplicate AS (
	SELECT
		driver_id,
		ROW_NUMBER() OVER ( PARTITION BY month,
										 trips_completed,
										 total_miles,
										 total_revenue, 
										 average_mpg,
										 total_fuel_gallons,
										 on_time_delivery_rate,
										 average_idle_hours
							ORDER BY driver_id, month ) AS duplicate_check
	FROM LogisticSchema.driver_monthly_metrics
)
	SELECT
		count(*) AS DMM_Total_Nr_Of_Duplicate
	FROM CTE_driver_monthly_metrics_duplicate
	WHERE duplicate_check > 1;
	GO


-- check for duplicates in `drivers` table

WITH CTE_drivers_duplicate AS (
	SELECT
		driver_id,
		ROW_NUMBER() OVER ( PARTITION BY first_name, 
										 last_name, 
										 hire_date,
										 termination_date, 
										 license_number, 
										 license_state, 
										 date_of_birth, 
										 home_terminal,
										 employment_status, 
										 cdl_class, 
										 years_experience
							ORDER BY driver_id ) AS duplicate_check
	FROM LogisticSchema.drivers
)
	SELECT
		count(*) AS drivers_Total_Nr_Of_Duplicate
	FROM CTE_drivers_duplicate
	WHERE duplicate_check > 1;
	GO

USE LogisticDB;
GO

-- check for duplicates in `facilities` table

WITH CTE_facilities_duplicate AS (
	SELECT
		facility_id,
		ROW_NUMBER() OVER ( PARTITION BY facility_name, 
										 facility_type, 
										 state, 
										 latitude, 
										 longitude, 
										 dock_doors,
										 operating_hours, 
										 city
							ORDER BY facility_id ) AS duplicate_check
	FROM LogisticSchema.facilities
)
	SELECT
		count(*) AS facilities_Total_Nr_Of_Duplicate
	FROM CTE_facilities_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `fuel_purchases` table

WITH CTE_fuel_purchases_duplicate AS (
	SELECT
		fuel_purchase_id,
		ROW_NUMBER() OVER ( PARTITION BY trip_id, 
										 truck_id, 
										 driver_id, 
										 purchase_date, 
										 location_city, 
										 location_state, 
										 gallons, 
										 price_per_gallons, 
										 total_cost, 
										 fuel_card_number
							ORDER BY fuel_purchase_id) AS duplicate_check
	FROM LogisticSchema.fuel_purchases
)
	SELECT
		count(*) AS fuel_purchases_Total_Nr_Of_Duplicate
	FROM CTE_fuel_purchases_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `loads` table

WITH CTE_loads_duplicate AS (
	SELECT
		load_id,
		ROW_NUMBER() OVER ( PARTITION BY customer_id, 
										 route_id, 
										 load_date, 
										 load_type, 
										 weight_lbs, 
										 pieces, 
										 revenue,
										 fuel_surcharge, 
										 accessorial_charges,
										 load_status,
										 booking_type
							ORDER BY load_id) AS duplicate_check
	FROM LogisticSchema.loads
)
	SELECT
		count(*) AS loads_Total_Nr_Of_Duplicate
	FROM CTE_loads_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `maintenance_records` table

WITH CTE_maintenance_records_duplicate AS (
	SELECT
		maintenance_id,
		ROW_NUMBER() OVER ( PARTITION BY truck_id, 
										 maintenance_date, 
										 maintenance_type, 
										 labor_hours, 
										 labor_cost, 
										 parts_cost, 
										 total_cost, 
										 facility_location, 
										 downtime_hours, 
										 service_description
							ORDER BY maintenance_id) AS duplicate_check
	FROM LogisticSchema.maintenance_records
)
	SELECT
		count(*) AS maintenance_records_Total_Nr_Of_Duplicate
	FROM CTE_maintenance_records_duplicate
	WHERE duplicate_check > 1;
	GO

WITH CTE_routes_duplicate AS (
	SELECT
		route_id,
		ROW_NUMBER() OVER ( PARTITION BY origin_city, 
										 origin_state, 
										 destination_city, 
										 destination_state, 
										 typical_distance_miles, 
										 base_rate_per_mile, 
										 fuel_surcharge_rate, 
										 typical_transit_days
							ORDER BY route_id) AS duplicate_check
	FROM LogisticSchema.routes
)
	SELECT
		count(*) AS Routes_Total_Nr_Of_Duplicate
	FROM CTE_routes_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `safety_incidents` table

WITH CTE_safety_incidents_duplicate AS (
	SELECT
		incident_id,
		ROW_NUMBER() OVER ( PARTITION BY trip_id, 
										 truck_id, 
										 driver_id, 
										 incident_date, 
										 incident_type, 
										 location_city, 
										 location_state, 
										 at_fault_flag, 
										 injury_flag, 
										 vehicle_damage_cost, 
										 cargo_damage_cost, 
										 claim_amount, 
										 preventable_flag, 
										description
							ORDER BY incident_id) AS duplicate_check
	FROM LogisticSchema.safety_incidents
)
	SELECT
		count(*) AS safety_incidents_Total_Nr_Of_Duplicate
	FROM CTE_safety_incidents_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `trailers` table

WITH CTE_trailers_duplicate AS (
	SELECT
		trailer_id,
		ROW_NUMBER() OVER ( PARTITION BY trailer_number, 
										 trailer_type, 
										 length_feet, 
										 model_year, 
										 vin, 
										 acquisition_date, 
										 status, 
										 current_location
							ORDER BY trailer_id) AS duplicate_check
	FROM LogisticSchema.trailers
)
	SELECT
		count(*) AS trailers_Total_Nr_Of_Duplicate
	FROM CTE_trailers_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `trips` table

WITH CTE_trips_duplicate AS (
	SELECT
		trip_id,
		ROW_NUMBER() OVER ( PARTITION BY load_id, 
										 driver_id, 
										 truck_id, 
										 trailer_id, 
										 dispatch_date, 
										 actual_distance_miles, 
										 actual_duration_hours, 
										 fuel_gallons_used, 
										 average_mpg, 
										 idle_time_hours, 
										 trip_status
							ORDER BY trip_id) AS duplicate_check
	FROM LogisticSchema.trips
)
	SELECT
		count(*) AS trips_Total_Nr_Of_Duplicate
	FROM CTE_trips_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `truck_utilization_metrics` table

WITH CTE_truck_utilization_metrics_duplicate AS (
	SELECT
		truck_id,
		ROW_NUMBER() OVER ( PARTITION BY month, 
										 trips_completed, 
										 total_miles, 
										 total_revenue, 
										 average_mpg, 
										 maintenance_events, 
										 maintenance_cost, 
										 downtime_hours, 
										 utilization_rate
							ORDER BY truck_id, month) AS duplicate_check
	FROM LogisticSchema.truck_utilization_metrics
)
	SELECT
		count(*) AS TUM_Total_Nr_Of_Duplicate
	FROM CTE_truck_utilization_metrics_duplicate
	WHERE duplicate_check > 1;
	GO

-- check for duplicates in `trucks` table

WITH CTE_trucks_duplicate AS (
	SELECT
		truck_id,
		ROW_NUMBER() OVER ( PARTITION BY unit_number, 
										 make, 
										 model_year, 
										 vin, 
										 acquisition_date, 
										 acquisition_mileage, 
										 fuel_type, 
										 tank_capacity_gallons, 
										 status, 
										 home_terminal
							ORDER BY truck_id) AS duplicate_check
	FROM LogisticSchema.trucks
)
	SELECT
		count(*) AS trucks_Total_Nr_Of_Duplicate
	FROM CTE_trucks_duplicate
	WHERE duplicate_check > 1;
	GO
USE LogisticDB;
GO

/*
====================================================================
PHASE 2: DATA QUALITY & VALIDATION REPORT
====================================================================
1. Missing Values (NULLs):
   - Conducted a full dataset scan using SUM(CASE WHEN...) logic.
   - RESULT: 0 NULL values found across all tables. The data is fully populated. its because it is kaggle dataset

2. Duplicate Records:
   - Utilized ROW_NUMBER() and window functions to partition the data by all 
     descriptive columns to identify exact cloned records.
   - RESULT: No duplicates found in all dataset.

====================================================================
*/

USE LogisticDB;
GO

-- ===================================================
-- Phase 3. Foundational Analysis Tasks
-- ===================================================

-- Total number of trucks and trailers

SELECT 'Total number of Trucks' AS feature_count, count(truck_id) AS Total_number FROM logisticSchema.trucks
UNION ALL
SELECT 'Total number of Trailers', count(trailer_id) FROM logisticSchema.trailers;
GO

-- Number of drivers and customers
SELECT 'Total number of drivers' AS feature_count, count(driver_id) AS Total_number FROM logisticSchema.drivers
UNION ALL
SELECT 'Total number of customers', count(customer_id) FROM logisticSchema.customers;
GO

-- identifying the total active power units compared to the total customer base 
--  establishes a baseline understanding of the company's operational capacity and market reach

-- Count of completed trips
SELECT COUNT(trip_id) AS count_of_completed_trips
FROM LogisticSchema.trips
WHERE trip_status = 'Completed';
GO

-- this total volume represents the core revenue-generating 
--  activity successfully executed by the operations team

-- Delivery event outcomes 
SELECT
    on_time_flag AS Delivery_Outcome,
    COUNT(event_id) AS Total_Events
FROM LogisticSchema.delivery_events
GROUP BY on_time_flag;
GO

-- you can note that tracking the ratio of on-time versus delayed events 
--  establishes a fundamental baseline for customer service levels and network reliability.

USE LogisticDB;
GO

-- ===================================================
-- Phase 4. Driver and Performance Analysis
-- ===================================================

-- Top drivers by number of completed trips (PERFECTED!)
SELECT TOP 10
	t.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS drivers_name,
	COUNT(t.trip_id) AS number_Of_Completed_trips
FROM LogisticSchema.trips as t
JOIN LogisticSchema.drivers AS d ON d.driver_id = t.driver_id
WHERE trip_status = 'Completed'
GROUP BY 
	t.driver_id, 
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
ORDER BY number_Of_Completed_trips DESC;
GO

-- Monthly performance metrics across drivers
SELECT
	DMM.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS drivers_name,
	FORMAT(DMM.month, 'MMM yyyy') AS month,
	SUM(DMM.trips_completed) AS total_trips_completed,
	AVG(DMM.average_mpg) AS avg_MPG,
	SUM(DMM.total_revenue) AS total_revenue
FROM LogisticSchema.driver_monthly_metrics AS DMM
JOIN LogisticSchema.drivers AS d ON d.driver_id = DMM.driver_id
GROUP BY 
	DMM.driver_id, 
	DMM.month,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
ORDER BY DMM.driver_id, DMM.month;
GO

-- Safety incident count by driver (Including those with 0 incidents!)
SELECT
	d.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS drivers_name,
	COUNT(i.incident_id) AS safety_incident_count
FROM LogisticSchema.drivers AS d
LEFT JOIN LogisticSchema.safety_incidents AS i ON d.driver_id = i.driver_id
GROUP BY 
	d.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
ORDER BY safety_incident_count DESC;
GO

-- Average delivery time per driver
SELECT
	d.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS drivers_name,
	ROUND(AVG(t.actual_duration_hours), 2) AS avg_delivery_time_hours
FROM LogisticSchema.drivers AS d
JOIN LogisticSchema.trips AS t ON d.driver_id = t.driver_id
WHERE t.actual_duration_hours IS NOT NULL
GROUP BY 
	d.driver_id,
	COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
ORDER BY avg_delivery_time_hours ASC;
GO

