create database rapido;
use rapido;
-- A. Booking & Revenue Analysis
-- Find the total number of bookings in the dataset.
select count(booking_id) as total_bookings from data;
-- Find the total revenue generated (sum of Booking_Value).
select sum(booking_value) as total_revenue from data;
-- Calculate the average booking value.
select avg(booking_value) as average_booking_value from data ;
-- Find the highest and lowest booking value.
select max(booking_value) as highest_value ,min(booking_value) as lowest_value from data;
-- Count how many bookings are Completed, Incomplete, and Canceled.
select booking_status , count(*) as bookings from data group by booking_status;
-- Find the percentage of completed bookings.
select round((sum(case when booking_status='completed' then 1 else 0 end)*100.0)/ count(*), 2 )
 as
 booking_percentage 
from data;
-- Retrieve the top 10 highest-value bookings.
select booking_value , booking_id from data order by booking_value desc limit 10 ;
-- Find the total revenue generated per city (Pickup_Location).
select pickup_location,sum(booking_value) as total_revenue from data
group by pickup_location order by total_revenue desc;
-- Find the total revenue generated per drop city (Drop_Location).
select drop_location, sum(booking_value) as total_revenue from data 
group by drop_location order by total_revenue desc;
-- Calculate the average ride distance for each Pickup_Location.
select pickup_location, avg(ride_distance)as avg_distance from data 
group by pickup_location order by avg_distance desc;


-- B. Customer Analysis
-- Find how many unique customers used the service.
select count(distinct(customer_id) ) as customers from data ;
-- Find the customer with the highest number of bookings.
select customer_id, count(*) as total_bookings from data group by customer_id order by tottal_bookings desc limit 1;
-- Find customers who canceled rides more than 3 times.
select customer_id ,sum(canceled_rides_by_customer) as canceled_more_then_3_rides from data group by customer_id having(sum(
canceled_rides_by_customer))>3;
-- Calculate the average customer rating per city.
select pickup_location,
round(avg(customer_rating),2) as Average_customer_rating
from data
group by pickup_location
order by Average_customer_rating desc;
-- List customers whose average booking value is above the dataset average.
select customer_id , round(avg(booking_value),2) as average_booking_value from data
group by customer_id having round(avg(booking_value),2)<(select round(avg(booking_value),2) from data)
order by average_booking_value desc
limit 5;
-- Find all customers who gave a rating less than 3.
select customer_id,
customer_rating
from data
where 
customer_rating<=3
limit 5;
-- Identify customers with both canceled rides and incomplete rides.
select distinct customer_id from data where canceled_rides_by_customer >0 and incomplete_rides >0 ;


-- C. Driver Analysis
-- Find the total number of drivers.
select count(distinct(driver_id)) as total_drivers from data;
-- Find the driver with the highest average ride rating.
select driver_id ,round(avg(driver_rating),2) as highest_avg_rating from data 
group by driver_id order by highest_avg_rating desc limit 1;
-- Count how many bookings each driver has completed.
select driver_id, count(*) as completed_bookings from data 
where booking_status ='completed' group by driver_id order by completed_bookings desc;
-- Find drivers with more than 5 cancellations.
select driver_id ,sum(canceled_rides_by_driver) as canceled_rides from data group by driver_id 
having sum(canceled_rides_by_driver)>5;
-- List the top 5 drivers with the highest revenue generated.
select driver_id ,round(sum(booking_value),2) as revenue from data group by driver_id 
order by revenue desc limit 5;
-- Find the average rating for each driver.
select driver_id ,round(avg(customer_rating),2) as avg_rating from data group by 
driver_id order by avg_rating desc ;
-- Find drivers who completed rides above the system-wide average ride-time.
select driver_id ,round(avg(`ride_time(min)`),2) as avg_ride_time from data 
where booking_status = 'completed' group by driver_id having avg(`ride_time(min)`)>
(select avg(`ride_time(min)`) from data where booking_status = 'completed');


-- D. Distance, Time & Performance
-- Calculate the average ride distance.
select round(avg(ride_distance),2) as avg_distance from data;
-- Calculate the average ride time.
select round(avg(`ride_time(min)`),2) as avg_distance from data;
-- Find rides where distance is more than 20 km.
select booking_id ,ride_distance from data where ride_distance > 20 ;
-- Identify the fastest ride (lowest Ride_Time).
select booking_id,ride_distance,`ride_time(min)` from data order by `ride_time(min)` asc  ;
-- Identify the longest ride (highest Ride_Distance).
select booking_id,ride_distance,`ride_time(min)` from data order by ride_distance desc ;
-- Find the correlation-like insight:
-- Do longer distances lead to higher booking value?

-- E. Payment & Financial Insights
-- Find the most used payment method.
select payment_method,count(payment_method) as popular_payment_method from data group by payment_method
order by popular_payment_method desc ;
-- Calculate the total revenue collected by each payment method.
select payment_method ,round(sum(booking_value),2) as total_revenue 
from data group by payment_method  order by total_revenue desc ;
-- Find the average booking value per payment method.
select payment_method ,round(avg(booking_value),2) as avg_booking_value
from data group by payment_method ;
-- Count how many high-value rides (> ₹200) used UPI.
select count(booking_value), payment_method from data where booking_value>200 and 
payment_method = 'UPI';


-- F. Ride Behavior & Cancellation
-- Count rides marked Incomplete_Rides = 1.
select count(*) as incomplete_rides from data where incomplete_rides = 1;
-- Find the reason-wise count for Incomplete_Rides_Reason.
select incomplete_rides_reason,count(*) as incomplete_reasons from data where incomplete_rides = 1 
group by incomplete_rides_reason order by incomplete_reasons desc;
-- Find the cancellation percentage city-wise.
select pickup_location,count(*) as total_bookings,
sum(canceled_rides_by_customer + canceled_rides_by_driver) as total_canceled_rides,
round(
(sum(canceled_rides_by_customer+canceled_rides_by_driver)/count(*))*100,2 )as canceled_percentage 
from data group by pickup_location order by canceled_percentage desc ; 
-- List all bookings where Canceled_Percentage > 50%.
select * from data where canceled_percentage > 50;


-- G. Vehicle & Operational Insights
-- Find the most used Vehicle_Type in bookings.
select vehicle_type,count(vehicle_type) as vehicle from data group by vehicle_type order by vehicle desc ;
-- Calculate average ride distance for each Vehicle_Type.
select vehicle_type , round(avg(ride_distance),2) as avg_ride_distance from data group by vehicle_type order by avg_ride_distance desc;
-- Count bookings where Vehicle_Image is NULL or missing.
select count(*) from data where vehicle_image is null OR Vehicle_Image = ''
       OR Vehicle_Image = 'NA'
       OR Vehicle_Image = 'N/A';
-- Analyze booking distribution by time of day from the Time column:Morning,Afternoon,Evening,Night
select 
case
when hour(time)between 6 and 12 then 'Morning'
when hour(time)between 12 and 18 then 'Afternoon'
when hour (time)between 18 and 24 then 'Evening'
else 'Night'
end as Time_of_day,
count(*)as Total_bookings
from data
group by time_of_day
order by total_bookings desc;














    


