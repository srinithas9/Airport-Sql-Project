create database airport_db;
use airport_db;
show tables;
select * from airport limit 5;


#problem statement 1:-total number of passengers travelling
#insight:=>1.most freq route 2.no of passengers details  3.take decison to streamline the airport operations:
select Origin_airport,Destination_airport,
SUM(Passengers) as total_Passengers
from airport
group by Origin_airport,Destination_airport
order by total_Passengers desc ;


#problem statement 2:-highest and lowest seat occupancy
#insight:=>optimize flight occupancy and imporove efficiency
select Origin_airport,Destination_airport,
AVG(CAST(Passengers as FLOAT)/NULLif(Seats,0))*100 as average_seats_occ
from airport
group by Origin_airport,Destination_airport
order by average_seats_occ desc ;


#most freq route
select Origin_airport,Destination_airport,
SUM(Passengers) as total_Passengers
from airport
group by Origin_airport,Destination_airport
order by total_Passengers desc 
limit 5;

#problem statement 3:=>
#3)find out activity level at various origin city
#insights=>1.find keyhub 2.capacity management 3.take decisions
select Origin_city ,
count(Flights) as total_flights, sum(Passengers) as total_passengers
from airport
group by Origin_city
order by total_passengers desc;


#problem statement 4
#4)travel trends and highest travel distance
select Origin_airport ,
sum(distance) as total_distance
from airport
group by Origin_airport
order by total_distance desc
limit 3;

#problem statement 5
#5)seasonal trends which year or month as most flights
select YEAR(fly_date) as year ,month(fly_date) as month ,
avg(distance) as total_distance,count(Flights) as total_flights, 
SUM(Passengers) as total_Passengers
from airport
group by year , month 
order by total_Passengers desc;


#problem statement 6
#6) find under utilized routes
#insight := know which routes are under utilized and make correction to solve it
SELECT 
    Origin_airport,
    Destination_airport,
    SUM(Passengers) AS total_Passengers,
    SUM(Seats) AS total_seats,
    (SUM(Passengers) * 1.0 / NULLIF(SUM(Seats), 0)) * 100 AS passengers_to_seat_ratio
FROM 
    airport
GROUP BY 
    Origin_airport, Destination_airport
HAVING 
    (SUM(Passengers) * 1.0 / NULLIF(SUM(Seats), 0)) * 100 <= 0.5
ORDER BY 
    passengers_to_seat_ratio DESC;
    
#problem statement 8:
#find most active airports
select Origin_airport ,
count(Flights) as total_flights
from airport
group by Origin_airport
order by total_flights desc
limit 3;    


#problem statement 9:
#find total flights on particular location(destination) coming from different location(origin) using city 
select Origin_city ,
count(Flights) as total_flights,
sum(Passengers) as total_passengers
from airport
where Destination_city ='Bend, OR' and
origin_city <> 'Bend, OR'
group by Origin_city
order by total_flights desc
limit 3;    


#problem statement 10:
#find maximum distance which is covered by a flight from source to destination
select Origin_airport,Destination_airport,
max(distance) as max_distance
from airport
group by Origin_airport,Destination_airport
order by max_distance desc
limit 3 ;


#problem statement 11:
#seasonal trends => find most and least count of flights accross a months
with monthly_flight as
(select month(fly_date) month,
sum(flights) as total_flights
from airport
group by  month
order by total_flights desc)
select month,total_flights,
case 
     when total_flights=(select max(total_flights) from monthly_flight ) then " most busy"
     when total_flights=(select min(total_flights) from monthly_flight ) then " least busy"
     else NULL
     end as status
     from monthly_flight
     where 
     total_flights=(select max(total_flights) from monthly_flight ) or
     total_flights=(select min(total_flights) from monthly_flight );
     
#problem statement 12:#passenger traffic trends over time 
with passenger_summary as 
(select Origin_airport,Destination_airport,year(fly_date) as year,
SUM(Passengers) as total_Passengers
from airport
group by Origin_airport,Destination_airport,year
order by total_Passengers desc ),
passenger_growth as
(select  Origin_airport,Destination_airport,year, total_Passengers,
lag( total_Passengers) over (partition by Origin_airport,Destination_airport order by year) as prev_year_passengers
from passenger_summary)
select
Origin_airport,Destination_airport,year, total_Passengers,
case
when prev_year_passengers is not null then
(total_passengers- prev_year_passengers) * 100/nullif(prev_year_passengers,0)
end as growth_percentage
from passenger_growth
order by Origin_airport,Destination_airport,year desc;

#problem statement 13
#trends se 
#consistency in growth
-- growth percentage
#growth per year
with flight_summary as 
(select Origin_airport,Destination_airport,year(fly_date) as year,
count(flights) as total_flights
from airport
group by Origin_airport,Destination_airport,year
order by total_flights desc),
flight_growth as (select 
 Origin_airport,Destination_airport,year, total_flights,lag(total_flights) over (partition by  Origin_airport,Destination_airport order by year) as 
 previous_year_flights
 from flight_summary),
 Growth_rate as
 (select  Origin_airport,Destination_airport,year, total_flights,
 case
 when previous_year_flights is not null and previous_year_flights>0 then
 ((total_flights - previous_year_flights )* 100.0/previous_year_flights)
 else null
 end as growth_rate,
 case when previous_year_flights is not null and total_flights > previous_year_flights then
 1
 else 
 0
 end as growth_indicator
 from flight_growth)
 #for consistency
 select  Origin_airport,Destination_airport,
 min(Growth_rate) as minimum_grwoth_rate,
 max(Growth_rate) as maximum_growth_rate 
 from Growth_rate
 where  growth_indicator= 1
 group by Origin_airport,Destination_airport
 order by  Origin_airport,Destination_airport;
 
 
 #problem statement :14
 #14)
 # top 3 aiports which has high flight volumes and good operational efficiency
 #passenger_to_seat_ratio--> flights volume
with utilization_ratio as (select Origin_airport,
    Destination_airport,
    SUM(Passengers) AS total_Passengers,
    SUM(Seats) AS total_seats,
    count(flights) as total_flights ,
    (SUM(Passengers) * 1.0 / NULLIF(SUM(Seats), 0)) * 100 AS passengers_to_seat_ratio
FROM 
    airport
GROUP BY 
    Origin_airport, Destination_airport ),
        
    weighted_utilization_ratio as(select 
    Origin_airport,
    Destination_airport,
    total_Passengers,
	total_seats,
    total_flights ,
   passengers_to_seat_ratio,
   (passengers_to_seat_ratio) * (total_flights) / sum(total_flights)  
   over () as weighted_utilization_ratio 
   from utilization_ratio)
   select 
    Origin_airport,
    Destination_airport,
    total_Passengers,
	total_seats,
    total_flights ,
    weighted_utilization_ratio 
    from weighted_utilization_ratio 
    order by weighted_utilization_ratio desc
    limit 3;
    
    #problem statement 15:
    #15)peak traffic month from each city with highest numbers of passengers travelling with repitations
    with monthly_passenger_count as (select Origin_city,
    year(Fly_date) as year,
    month(Fly_date) as month,
    sum(passengers) as total_passengers
    from airport
    group by Origin_city,
    year,
    month),
    max_passenger_per_city as (select Origin_city,
    max(total_passengers) as peak_passengers
    from  monthly_passenger_count
    group by origin_city)
    select mpc.origin_city,
    mpc.year,
    mpc.month,mpc.total_passengers
    from monthly_passenger_count   mpc
    join     max_passenger_per_city mp on mpc.origin_city=mp.origin_city and mpc.total_passengers = mp. peak_passengers
    order by mpc.origin_city,
    mpc.year,
    mpc.month;
    
    
    #problem statement 17
    #17) find routes which demand is reduced
    #identify routes(s-d pair) that have experienced largest decline in passengers over years
WITH yearly_passenger_count AS (
    SELECT 
        Origin_airport, 
        Destination_airport, 
        YEAR(fly_date) AS year,  
        SUM(passengers) AS total_passengers  
    FROM airport  
    GROUP BY Origin_airport, Destination_airport, YEAR(fly_date)
) ,
yearly_declined as(SELECT 
    y1.Origin_airport,     
    y1.Destination_airport,     
    y1.year AS year1,     
    y2.year AS year2,     
    y1.total_passengers AS year1_total_passengers,     
    y2.total_passengers AS year2_total_passengers,  
    ((y2.total_passengers - y1.total_passengers) / NULLIF(y1.total_passengers, 0)) * 100 AS percentage_change
FROM yearly_passenger_count y1
JOIN yearly_passenger_count y2
    ON y1.Origin_airport = y2.Origin_airport
    AND y1.Destination_airport = y2.Destination_airport
    AND y1.year = y2.year + 1)
    select
    Origin_airport,     
    Destination_airport,     
    year1,     
    year2,     
	year1_total_passengers,     
    year2_total_passengers,  
    percentage_change
    from yearly_declined
    where  percentage_change<0 -- coz only we need declaining routessssssssss
    order by percentage_change
    limit 50;
    
    
#problem statement 17
#17)highlight underperforming routes
-- for atleast 10 flights and is less than 50 % then its under performing
with flight_stats as (SELECT 
        Origin_airport, 
        Destination_airport, 
        sum(passengers) as total_passengers,
        count(flights) as total_flights,
        sum(seats) as total_seats,
        (sum(passengers) / nullif(sum(seats),0)) as avg_seat_utilization
        from airport
        group by 
       Origin_airport, 
        Destination_airport)
select        
   Origin_airport, 
        Destination_airport, 
		total_passengers,
        total_flights,
        total_seats,
		round((avg_seat_utilization) * 100,2)  as avg_seat_utilization_percentage
        from flight_stats
        where
        total_flights >= 10
         and
         round((avg_seat_utilization) * 100,2)  < 50
         order by  avg_seat_utilization_percentage desc;
         
        
#problem statement 18:
#18)longest average distance route
with distance_stat as (select origin_city,destination_city,avg(distance) as avg_flight_distance 
from airport
group by origin_city,destination_city)
select origin_city,destination_city,round(avg_flight_distance,2) as  avg_flight_distance 
from  distance_stat
order by   avg_flight_distance  desc;

#problem statement 19
#calculate total no of flights and passengers for each year
#so growth of flights and growth os passengers in percentage is to be found
 with year_wise_summary as (
Select 
year(fly_date) as year,
count(flights) as total_flights,
sum(passengers) as total_passengers
from airport
group by year),
yearly_growth as (
select year,
total_flights,
total_passengers,
lag(total_flights) over (order by year) as prev_year_flights,
lag(total_passengers) over (order by year) as prev_year_passengers
from year_wise_summary)
select
 year,
total_flights,
total_passengers,
round((total_passengers-prev_year_passengers)/nullif(prev_year_passengers,0),2) * 100 as growth_passenger_percentage,
round((total_flights-prev_year_flights)/nullif(prev_year_flights,0),2) * 100 as growth_flights_percentage
from yearly_growth
order by year desc;


#problem statement 20:
-- 20)most significant route interms of distance and total flights
with routes_distance as(select 
	origin_airport,destination_airport,
	count(flights) as total_flights,
	sum(distance) as total_distance 
	from airport
	group by 
	origin_airport,destination_airport),
    weighted_route_distance  as
    (select
    origin_airport,destination_airport,
	total_flights,
	total_distance ,
    total_distance * total_flights as weighted_route_distance 
    from  routes_distance)
    select
    origin_airport,destination_airport,
	total_flights,
	total_distance ,
    weighted_route_distance
    from weighted_route_distance
    order by weighted_route_distance desc
    limit 5;
 
    
    






      



