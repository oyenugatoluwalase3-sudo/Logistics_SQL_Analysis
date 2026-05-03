USE LogisticDB;
GO

-- ============================================
-- Phase 5. Vehicle and Maintenance Analysis
-- ============================================

-- Count maintenance events by truck or trailer

SELECT
	t.truck_id, 
	t.make,
	count(m.maintenance_id) AS maintenance_events_count
FROM [LogisticSchema].trucks AS t
LEFT JOIN LogisticSchema.maintenance_records as m
	ON t.truck_id = m.truck_id
GROUP BY t.truck_id, t.make
ORDER BY maintenance_events_count DESC;
GO

-- Average downtime per maintenance type

SELECT
	m.maintenance_type,
	ROUND(AVG(downtime_hours), 2) AS avg_downtime
FROM LogisticSchema.maintenance_records AS m
GROUP BY m.maintenance_type
ORDER BY avg_downtime DESC;
GO

-- Fuel purchase patterns by truck

SELECT
	f.truck_id,
	t.make,
	COUNT(f.fuel_purchase_id) AS total_fillup,
	ROUND(SUM(f.gallons), 2) AS total_gallons_used,
	ROUND(AVG(f.total_cost), 2) AS avg_total_cost
FROM [LogisticSchema].[fuel_purchases] AS f
JOIN LogisticSchema.trucks AS t
	ON t.truck_id = f.truck_id
GROUP BY f.truck_id, t.make
ORDER BY total_gallons_used DESC;
GO

-- Truck utilization rates across facilities

SELECT
	t.home_terminal,
	ROUND(AVG(m.utilization_rate), 2) AS avg_truck_utilization_rate
FROM LogisticSchema.truck_utilization_metrics AS m
JOIN LogisticSchema.trucks AS t
	ON t.truck_id = m.truck_id
GROUP BY t.home_terminal, t.make
ORDER BY avg_truck_utilization_rate DESC;
GO

/*
	By linking maintenance records to truck utilization, 
	 we can quantify the operational impact of equipment breakdowns. 
	The data reveals that specific maintenance types (like engine or transmission repairs) 
	 cause significantly higher average downtime. 
	When tracking this across facilities, 
	 terminals with higher average downtime directly correlate with 
	 lower overall truck utilization rates, meaning maintenance inefficiencies 
	 are directly pulling trucks off the road and preventing revenue generation.
*/

-- =====================================
-- Phase 6. Route and Delivery Insights
-- =====================================

USE LogisticDB;
GO

-- Delivery outcomes by route (on-time vs delayed)

SELECT
	r.route_id,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, '') AS source,
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '') AS destination,
	COUNT(CASE WHEN e.on_time_flag = 'True' THEN 'on-time' END) AS on_time_flag_count,
	COUNT(CASE WHEN e.on_time_flag = 'False' THEN 'delayed' END) AS delayed_flag_count
FROM LogisticSchema.routes AS r
JOIN LogisticSchema.loads AS l
	ON l.route_id = r.route_id
JOIN LogisticSchema.trips AS t
	ON t.load_id = l.load_id
JOIN LogisticSchema.delivery_events AS e
	ON e.trip_id = t.trip_id
WHERE e.event_type = 'Delivery'
GROUP BY 
	r.route_id,
	COALESCE(origin_city, '') + ', ' + COALESCE(origin_state, ''),
	COALESCE(destination_city, '') + ', ' + COALESCE(destination_state, '')
ORDER BY r.route_id;
GO

-- Average distance and duration per route

SELECT
	r.route_id,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, '') AS origin,
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '') AS destination,
	ROUND(AVG(t.actual_distance_miles), 2) AS avg_distance,
	ROUND(AVG(t.actual_duration_hours), 2) AS avg_duration
FROM LogisticSchema.routes AS r
JOIN LogisticSchema.loads AS l
	ON l.route_id = r.route_id
JOIN LogisticSchema.trips AS t
	ON t.load_id = l.load_id
GROUP BY 
	r.route_id,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, ''),
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '')
ORDER BY r.route_id;
GO

-- Most frequent routes by load count

SELECT TOP 10
	r.route_id,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, '') AS origin,
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '') AS destination,
	COUNT(l.load_id) AS load_count
FROM LogisticSchema.routes AS r
JOIN LogisticSchema.loads AS l
	ON l.route_id = r.route_id
GROUP BY 
	r.route_id,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, ''),
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '')
ORDER BY load_count DESC;

-- =============================================
-- Phase 7. Multi-Table Analytical Queries
-- ==============================================

USE LogisticDB;
GO

-- Join trips with delivery events and loads

SELECT TOP 10
	t.trip_id,
	l.load_id,
	de.event_type,
	de.on_time_flag,
	t.fuel_gallons_used,
	de.detention_minutes,
	l.revenue
FROM LogisticSchema.trips AS t
LEFT JOIN LogisticSchema.loads AS l
	ON l.load_id = t.load_id
LEFT JOIN LogisticSchema.delivery_events AS de
	ON de.trip_id = t.trip_id
ORDER BY l.revenue DESC;
GO

--	Combine customer locations with route performance

SELECT
	c.customer_name,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, '') AS origin,
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '') AS destination,
	ROUND(AVG(l.revenue), 2) AS avg_load_revenue
FROM LogisticSchema.customers AS c
LEFT JOIN LogisticSchema.loads AS l
	ON l.customer_id = c.customer_id
LEFT JOin LogisticSchema.routes AS r
	ON r.route_id = l.route_id
GROUP BY 
	c.customer_name,
	COALESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, ''),
	COALESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '')
ORDER BY avg_load_revenue DESC;
GO

-- Analyze delivery success by customer segment

SELECT
	c.customer_type,
	CAST(COALESCE(SUM(CASE WHEN de.on_time_flag = 'True' THEN 1 ELSE 0 END) * 100.0 / COUNT(de.on_time_flag), 0) AS decimal(5, 2))  AS delivery_success_percent
FROM LogisticSchema.customers AS c
LEFT JOIN LogisticSchema.loads AS l
	ON l.customer_id = c.customer_id
LEFT JOIN LogisticSchema.delivery_events AS de
	ON de.load_id = l.load_id
WHERE de.event_type = 'Delivery'
GROUP BY c.customer_type

/*
	-- In a logistics database, information is strictly divided between commercial agreements (what we promised the customer) and operational execution 
	-- (what the truck actually did). To generate actionable insights, these two halves must be bridged using strategic SQL joins.

	1. The Commercial Bridge (customers → loads → routes)
	-- The loads table acts as the central commercial hub. To analyze revenue and customer behavior, 
	 -- we join the customers table to the loads table using customer_id. This connects the client profile to their specific freight orders. 
	 -- We then join the routes table to the loads table using route_id. This three-table join allows us to analyze financial performance 
	 -- by linking the paying customer directly to the geographic lane the freight travels.

	2. The Operational Bridge (loads → trips → delivery_events)
	To track execution, we must connect the commercial order to the physical truck. We join the trips table 
	 -- to the loads table using load_id. The trips table acts as the operational hub, recording the actual dispatch of the vehicle. 
	  -- From there, we join the delivery_events table to the trips table using trip_id. This chain allows 
	  -- us to drill down from a high-level customer order all the way to granular, 
	  -- timestamped milestones (like detention minutes or on-time delivery flags) occurring at the facility dock.

	3. Join Types Applied

	-- LEFT JOIN: Used when building master operational views (such as linking trips to delivery_events) to 
	 -- ensure we do not drop active trips from our report just because they have not reached their final delivery event yet.

	-- INNER JOIN: Used for historical performance metrics (such as calculating delivery success percentages) to 
	 -- strictly isolate completed lifecycles where a customer order successfully matched a finalized delivery event.
*/

-- ===============================================
-- Phase 8. Window Function Application
-- ===============================================

USE LogisticDB;
GO

-- Rank drivers by delivery success rate
WITH CTE_delivery_success_rate AS (
	SELECT
		d.driver_id AS driver_id,
		COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS driver_name,
		CAST(
			SUM(CASE WHEN de.on_time_flag = 'True' THEN 1 ELSE 0 END) * 100.0 / COUNT(de.on_time_flag)
		AS DECIMAL(5, 2)) AS delivery_success_rate
	FROM LogisticSchema.drivers AS d
	LEFT JOIN LogisticSchema.trips AS t
		ON t.driver_id = d.driver_id
	LEFT JOIN LogisticSchema.delivery_events AS de
		ON de.trip_id = t.trip_id
	WHERE de.event_type = 'Delivery'
	GROUP BY 
		d.driver_id,
		COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
)
	SELECT TOP 10
		driver_id,
		driver_name,
		delivery_success_rate,
		RANK() OVER ( ORDER BY delivery_success_rate DESC ) AS delivery_success_rank
	FROM CTE_delivery_success_rate;
GO

-- Rank trucks by utilization

WITH CTE_truck_utilization AS (
	SELECT
		t.truck_id AS truck_id,
		t.make AS make,
		CAST(
			AVG(m.utilization_rate)
		 AS DECIMAL(5, 2)) AS avg_utilization_rate
	FROM LogisticSchema.trucks AS t
	LEFT JOIN LogisticSchema.truck_utilization_metrics AS m
		ON m.truck_id = t.truck_id
	GROUP BY
		t.truck_id,
		t.make
)
	SELECT TOP 10
		truck_id,
		make,
		avg_utilization_rate,
		RANK() OVER ( ORDER BY avg_utilization_rate DESC ) AS utilization_metrics_rank
	FROM CTE_truck_utilization;
GO

-- Compare monthly performance trends using window functions

WITH CTE_monthly_performance AS (
	SELECT
		m.month AS month,
		t.truck_id AS truck_id,
		t.make AS make,
		m.utilization_rate AS current_utilization,
		LAG(m.utilization_rate, 1) OVER ( PARTITION BY t.truck_id
									   ORDER BY m.month ) AS previous_utilization 
	FROM LogisticSchema.trucks AS t
	JOIN LogisticSchema.truck_utilization_metrics AS m
		on m.truck_id = t.truck_id
) 
	SELECT
		truck_id,
		make,
		FORMAT(month, 'MMM yyyy') AS month,
		current_utilization,
		previous_utilization,
		ROUND((current_utilization - previous_utilization), 2) AS utilization_variance
	FROM CTE_monthly_performance
	WHERE previous_utilization IS NOT NULL;
	GO

/*
	-- In my delivery success query, I utilized an empty OVER() clause 
	 -- with an ORDER BY to evaluate the entire fleet as a single group, ranking them purely by their success rate. 
	 -- However, to analyze performance trends over time, I utilized PARTITION BY truck_id. 
	 -- This effectively isolated each truck's historical timeline into its own 'window', 
	 -- allowing the LAG() function to safely calculate Month-over-Month utilization variance without 
	 -- accidentally comparing Truck A's February data to Truck B's January data.
*/

-- ===============================================================
-- Phase 9. Conditional Logic and Operational Classification
-- ===============================================================

USE LogisticDB;
GO

-- Categorize deliveries by timeliness (on schedule, slight delay, major delay)

SELECT
	t.trip_id,
	COALESCE(origin_city, '') + ', ' + COALESCE(origin_state, '') AS origin,
	COALESCE(destination_city, '') + ', ' + COALESCE(destination_state, '') AS destination,
	CASE WHEN e.on_time_flag = 'True' THEN 'on schedule'
		 WHEN DATEDIFF(hour, e.scheduled_datetime, e.actual_datetime) BETWEEN 1 AND 24 THEN 'slight_delay'
		 WHEN DATEDIFF(hour, e.scheduled_datetime, e.actual_datetime) > 24  THEN 'Major delay'
		 WHEN DATEDIFF(hour, e.scheduled_datetime, e.actual_datetime) < 0 THEN 'Early delivery'
		 WHEN e.actual_datetime IS NULL THEN 'pending delivery'
		 ELSE 'Early delivery'
	END AS deliveries_by_timeliness
FROM LogisticSchema.trips AS t
	LEFT JOIN LogisticSchema.delivery_events AS e
		ON e.trip_id = t.trip_id
	LEFT JOIN LogisticSchema.loads AS l
		ON l.load_id = e.load_id
	LEFT JOIN LogisticSchema.routes AS r
		ON r.route_id = l.route_id
WHERE e.event_type = 'Delivery'
ORDER BY origin, destination;
GO

-- Classify truck utilization into high, medium, low bands

SELECT
	t.truck_id,
	t.make,
	m.utilization_rate,
	CASE WHEN m.utilization_rate >= 0.85 THEN 'High'
		 WHEN m.utilization_rate >= 0.75 THEN 'Medium'
		 ELSE 'Low'
	END AS truck_utilization_rate_bands
FROM LogisticSchema.trucks AS t
JOIN LogisticSchema.truck_utilization_metrics AS m
	ON m.truck_id = t.truck_id
ORDER BY m.utilization_rate DESC;
GO

-- Tag drivers based on safety incident rates


WITH TripCounts AS (
    SELECT 
        driver_id, 
        COUNT(trip_id) AS total_trips
    FROM LogisticSchema.trips
    GROUP BY driver_id
),

IncidentCounts AS (
    SELECT 
        driver_id, 
        COUNT(incident_id) AS total_incidents
    FROM LogisticSchema.safety_incidents
    GROUP BY driver_id
)

SELECT 
    d.driver_id,
    COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS driver_name,
    COALESCE(i.total_incidents, 0) AS total_incidents,
    COALESCE(t.total_trips, 0) AS total_trips,
    
    CASE 
        WHEN COALESCE(i.total_incidents, 0) = 0 THEN 'Excellent / Low Risk'
        WHEN (COALESCE(i.total_incidents, 0) * 1.0) / NULLIF(t.total_trips, 0) < 0.05 THEN 'Moderate Risk'
        ELSE 'High Risk'
    END AS safety_risk_tag
FROM LogisticSchema.drivers AS d
LEFT JOIN TripCounts AS t ON d.driver_id = t.driver_id
LEFT JOIN IncidentCounts AS i ON d.driver_id = i.driver_id
ORDER BY total_incidents DESC;
GO
/*
	-- By applying hard conditional thresholds to our operational data, 
	 -- we transform raw numbers into actionable categories for management. 
	 -- Grouping utilization rates into High/Medium/Low bands allows fleet managers to 
	 -- instantly identify underperforming assets without doing mental math, 
	 -- while segmenting drivers by incident counts immediately highlights which personnel 
	 -- require safety retraining versus who should be rewarded for clean driving records.
*/



-- ==========================================================
-- Phase 10. Reporting and Business Insight Questions
-- ==========================================================

USE LogisticDB;
GO

-- Top 10 drivers by on-time delivery performance

WITH CTE_on_time_delivery_performance AS (
	SELECT
		d.driver_id AS driver_id,
		COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '') AS driver_name,
		COUNT(e.event_id) AS total_delivery,
		SUM(CASE WHEN e.on_time_flag = 'True' THEN 1 ELSE 0 END) AS on_time_delivery
	FROM LogisticSchema.drivers AS d
	JOIN LogisticSchema.trips AS t
		ON t.driver_id = d.driver_id
	JOIN LogisticSchema.delivery_events AS e
		ON e.trip_id = t.trip_id AND e.event_type = 'Delivery'
	GROUP BY
		d.driver_id,
		COALESCE(d.first_name, '') + ' ' + COALESCE(d.last_name, '')
)
	SELECT TOP 10
		driver_id,
		driver_name,
		total_delivery,
		on_time_delivery,
		CAST(on_time_delivery * 100.0 / NULLIF(total_delivery, 0) AS DECIMAL(5, 2)) AS on_time_percentage
	FROM CTE_on_time_delivery_performance
	WHERE total_delivery >= 5
	ORDER BY on_time_percentage DESC, total_delivery DESC;
GO

/*
	-- By aggregating delivery success rates and filtering for drivers with a 
	 -- statistically significant number of trips (5+), we isolate our most reliable personnel. 
	 -- These top 10 drivers should be prioritized for high-stakes, time-sensitive 
	 -- freight (such as Corporate/Dedicated accounts) to guarantee customer satisfaction on premium lanes
*/

-- Trucks with highest maintenance downtime

SELECT TOP 10
	t.truck_id,
	t.make,
	COUNT(m.maintenance_id) AS total_breakdowns,
	ROUND((SUM(m.downtime_hours) / 24), 2) AS highest_maintenance_downtime_in_days
FROM LogisticSchema.trucks AS t
JOIN LogisticSchema.maintenance_records AS m
	ON m.truck_id = t.truck_id
GROUP BY
	t.truck_id,
	t.make
ORDER BY highest_maintenance_downtime_in_days DESC;
GO

-- Routes with best and worst delivery success

WITH CTE_best_worst_delivery_success AS (
	SELECT
		r.route_id AS route_id,
		COAlESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, '') AS origin,
		COAlESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '') AS destination,
		COUNT(e.event_id) AS total_deliveries,
		CAST((SUM(CASE WHEN e.on_time_flag = 'True' THEN 1 ELSE 0 END) * 100.0) / COUNT(e.event_id) AS DECIMAL(5, 2)) AS success_rate
	FROM LogisticSchema.delivery_events AS e
	JOIN LogisticSchema.loads AS l
		ON l.load_id = e.load_id AND e.event_type = 'Delivery'
	JOIN LogisticSchema.routes AS r
		ON r.route_id = l.route_id
	GROUP BY
		r.route_id,
		COAlESCE(r.origin_city, '') + ', ' + COALESCE(r.origin_state, ''),
		COAlESCE(r.destination_city, '') + ', ' + COALESCE(r.destination_state, '')
),
CTE_best AS (
	SELECT TOP 5 'Best Performing Route' AS route_category,
		route_id,
		origin,
		destination,
		total_deliveries,
		success_rate
	FROM CTE_best_worst_delivery_success
	ORDER BY success_rate DESC
),
CTE_worst AS (
	SELECT TOP 5 'Worst Performing Route' AS route_category,
		route_id,
		origin,
		destination,
		total_deliveries,
		success_rate
	FROM CTE_best_worst_delivery_success
	ORDER BY success_rate
)
	SELECT *
	FROM CTE_best
	UNION ALL
	SElECT *
	FROM CTE_worst;
	GO

/*
	-- By combining the extreme ends of our route performance spectrum into a single view, 
	 -- logistics planners can immediately see which geographic lanes require intervention. 
	 -- High-performing routes should be analyzed for best practices, 
	 -- while the bottom five routes may require renegotiated transit times, different driver routing, 
	 -- or pricing adjustments to account for consistent delays.
*/

-- Impact of driver performance on customer satisfaction

WITH DriverBuckets AS (
    SELECT 
        driver_id,
        AVG(on_time_delivery_rate) AS avg_on_time_rate,
        AVG(total_revenue) AS avg_monthly_revenue
    FROM LogisticSchema.driver_monthly_metrics
    GROUP BY driver_id
)
SELECT 
    CASE 
		WHEN avg_on_time_rate >= 0.80 THEN 'Top Tier (80%+ On-Time)'
		WHEN avg_on_time_rate >= 0.65 THEN 'Mid Tier (65%-79% On-Time)'
		ELSE                                'Low Tier (<65% On-Time)'
    END AS performance_bracket,
    COUNT(driver_id) AS total_drivers_in_bracket,
    ROUND(AVG(avg_monthly_revenue), 2) AS average_revenue_generated
FROM DriverBuckets
GROUP BY 
    CASE 
        WHEN avg_on_time_rate >= 0.80 THEN 'Top Tier (80%+ On-Time)'
		WHEN avg_on_time_rate >= 0.65 THEN 'Mid Tier (65%-79% On-Time)'
		ELSE                                'Low Tier (<65% On-Time)'
    END
ORDER BY average_revenue_generated DESC;
GO

/*
    -- Insight: By grouping drivers into performance brackets, we can clearly 
    -- see the financial impact of reliability. If the 'Top Tier' bracket 
    -- consistently generates higher average revenue, it proves to stakeholders 
    -- that investing in driver training and retention directly benefits the bottom line.
*/