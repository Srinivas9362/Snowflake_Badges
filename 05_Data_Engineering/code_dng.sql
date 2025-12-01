show warehouses;

use role sysadmin;

show databases;

select current_user();

alter user SRINIVASNAGESH set default_role = 'SYSADMIN';
alter user SRINIVASNAGESH set default_warehouse = 'COMPUTE_WH';
alter user SRINIVASNAGESH set default_namespace = 'UTIL_DB.PUBLIC';

use role accountadmin;

select util_db.public.grader(step, (actual = expected), actual, expected, description) as graded_results from
(SELECT 
 'DORA_IS_WORKING' as step
 ,(select 123 ) as actual
 ,123 as expected
 ,'Dora is working!' as description
); 


--project starts here
Use role SYSADMIN;
Create or replace  database  AGS_GAME_AUDIENCE;
Drop schema PUBLIC ;
Create or replace schema  RAW;

show grants on database AGS_GAME_AUDIENCE;


USE ROLE SYSADMIN;
USE DATABASE AGS_GAME_AUDIENCE;
USE SCHEMA RAW;

CREATE OR REPLACE FILE FORMAT FF_JSON_LOGS
    TYPE = 'JSON'
    STRIP_OUTER_ARRAY = TRUE;

list @uni_kishore;

select $1 from @uni_kishore/kickoff
(file_format => FF_JSON_LOGS);

show tables;

copy into GAME_LOGS
from @uni_kishore/kickoff
file_format = (format_name = FF_JSON_LOGS);


select * from GAME_LOGS;


select raw_log:agent::text as agent,
raw_log:user_event::text as user_event,
raw_log:datetime_iso8601::TIMESTAMP_NTZ as datetime_iso8601,
raw_log:user_login::text as user_login,
*
from GAME_LOGS;



create or replace view LOGS AS select raw_log:agent::text as agent,
raw_log:user_event::text as user_event,
raw_log:datetime_iso8601::TIMESTAMP_NTZ as datetime_iso8601,
raw_log:user_login::text as user_login,
*
from GAME_LOGS;


SELECT * FROM LOGS;

USE ROLE SYSADMIN;

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
 SELECT
 'DNGW01' as step
  ,(
      select count(*)  
      from ags_game_audience.raw.logs
      where is_timestamp_ntz(to_variant(datetime_iso8601))= TRUE 
   ) as actual
, 250 as expected
, 'Project DB and Log File Set Up Correctly' as description
); 


--2ND CHAPTER
SELECT current_timestamp();


--what time zone is your account(and/or session) currently set to? Is it -0700?
select current_timestamp();

--worksheets are sometimes called sessions -- we'll be changing the worksheet time zone
alter session set timezone = 'UTC';
select current_timestamp();

--how did the time differ after changing the time zone for the worksheet?
alter session set timezone = 'Africa/Nairobi';
select current_timestamp();

alter session set timezone = 'Pacific/Funafuti';
select current_timestamp();

alter session set timezone = 'Asia/Shanghai';
select current_timestamp();

--show the account parameter called timezone
show parameters like 'timezone';

SELECT * FROM LOGS;

ALTER TABLE RAW.GAME_LOGS
DROP COLUMN IP_ADDRESS ;

SELECT * FROM GAME_LOGS;

LIST @UNI_KISHORE;

copy into GAME_LOGS
from @uni_kishore/updated_feed
file_format = (format_name = FF_JSON_LOGS);

CREATE OR REPLACE VIEW LOGS AS
select raw_log:agent::text as agent,
raw_log:user_event::text as user_event,
raw_log:datetime_iso8601::TIMESTAMP_NTZ as datetime_iso8601,
raw_log:user_login::text as user_login,
RAW_LOG:ip_address::VARCHAR AS IP_ADDRESS,
*
from GAME_LOGS;


SELECT * FROM LOGS
WHERE AGENT IS NULL;


--looking for empty AGENT column

select * 
from ags_game_audience.raw.LOGS
where agent is null;

--looking for non-empty IP_ADDRESS column
select 
RAW_LOG:ip_address::text as IP_ADDRESS
,*
from ags_game_audience.raw.LOGS
where RAW_LOG:ip_address::text is not null;

CREATE OR REPLACE VIEW LOGS AS
select RAW_LOG:ip_address::VARCHAR AS IP_ADDRESS,
raw_log:user_event::text as user_event,
raw_log:user_login::text as user_login,
raw_log:datetime_iso8601::TIMESTAMP_NTZ as datetime_iso8601,
*
from GAME_LOGS
WHERE raw_log:agent::text IS NULL;

SELECT * FROM LOGS;

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
SELECT
   'DNGW02' as step
   ,( select sum(tally) from(
        select (count(*) * -1) as tally
        from ags_game_audience.raw.logs 
        union all
        select count(*) as tally
        from ags_game_audience.raw.game_logs)     
     ) as actual
   ,250 as expected
   ,'View is filtered' as description
); 


SELECT PARSE_IP('192.168.1.10', 'inet') AS parsed_ip;


SELECT
    PARSE_IP(ip_address, 'inet') AS parsed_ip
FROM RAW.LOGS;


select parse_ip('107.217.231.17','inet'):host;

select parse_ip('107.217.231.17','inet'):family;

select start_ip, end_ip, start_ip_int, end_ip_int, city, region, country, timezone
from IPINFO_GEOLOC.demo.location
where parse_ip('100.41.16.160', 'inet'):ipv4 --Kishore's Headset's IP Address
BETWEEN start_ip_int AND end_ip_int;

select logs.*
       , loc.city
       , loc.region
       , loc.country
       , loc.timezone
from AGS_GAME_AUDIENCE.RAW.LOGS logs
join IPINFO_GEOLOC.demo.location loc
where parse_ip(logs.ip_address, 'inet'):ipv4 
BETWEEN start_ip_int AND end_ip_int;

SELECT logs.ip_address
, logs.user_login
, logs.user_event
, logs.datetime_iso8601
, city
, region
, country
, timezone 
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int;


SELECT logs.ip_address
, logs.user_login
, logs.user_event
, logs.datetime_iso8601
, city
, region
, country
, timezone ,
CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601 ) as game_event_ltz
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int;


SELECT logs.ip_address
, logs.user_login
, logs.user_event
, logs.datetime_iso8601
, city
, region
, country
, timezone ,
CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601 ) as game_event_ltz,
DAYNAME(logs.datetime_iso8601) AS DOW_NAME
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int;

create table ags_game_audience.raw.time_of_day_lu
(  hour number
   ,tod_name varchar(25)
);

insert into time_of_day_lu
values
(6,'Early morning'),
(7,'Early morning'),
(8,'Early morning'),
(9,'Mid-morning'),
(10,'Mid-morning'),
(11,'Late morning'),
(12,'Late morning'),
(13,'Early afternoon'),
(14,'Early afternoon'),
(15,'Mid-afternoon'),
(16,'Mid-afternoon'),
(17,'Late afternoon'),
(18,'Late afternoon'),
(19,'Early evening'),
(20,'Early evening'),
(21,'Late evening'),
(22,'Late evening'),
(23,'Late evening'),
(0,'Late at night'),
(1,'Late at night'),
(2,'Late at night'),
(3,'Toward morning'),
(4,'Toward morning'),
(5,'Toward morning');

select tod_name, listagg(hour,',') 
from time_of_day_lu 
group by tod_name;

SELECT * FROM time_of_day_lu;


SELECT logs.ip_address
, logs.user_login
, logs.user_event
, logs.datetime_iso8601
, city
, region
, country
, timezone ,
CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601 ) as game_event_ltz,
DAYNAME(logs.datetime_iso8601) AS DOW_NAME,
tod_name
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN time_of_day_lu TD
ON TD.HOUR = HOUR(GAME_EVENT_LTZ);


-- logs.user_login should be renamed to GAMER_NAME
--  logs.user_event should be renamed to GAME_EVENT_NAME
--  logs.datetime_iso8601 should be renamed to GAME_EVENT_UTC
-- timezone should be renamed GAMER_LTZ_NAME


SELECT logs.ip_address
, logs.user_login AS GAMER_NAME
, logs.user_event AS GAME_EVENT_NAME
, logs.datetime_iso8601 AS GAME_EVENT_UTC
, city
, region
, country
, timezone AS GAMER_LTZ_NAME,
CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601 ) as game_event_ltz,
DAYNAME(logs.datetime_iso8601) AS DOW_NAME,
tod_name
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN time_of_day_lu TD
ON TD.HOUR = HOUR(GAME_EVENT_LTZ);


CREATE OR REPLACE SCHEMA enhanced;

create OR REPLACE table ags_game_audience.enhanced.logs_enhanced as(
    SELECT logs.ip_address
, logs.user_login AS GAMER_NAME
, logs.user_event AS GAME_EVENT_NAME
, logs.datetime_iso8601 AS GAME_EVENT_UTC
, city
, region
, country
, timezone AS GAMER_LTZ_NAME,
CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601 ) as game_event_ltz,
DAYNAME(game_event_ltz) AS DOW_NAME,
-- DAYNAME(logs.datetime_iso8601) AS DOW_NAME,
tod_name
from AGS_GAME_AUDIENCE.RAW.LOGS logs
JOIN IPINFO_GEOLOC.demo.location loc 
ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU TD
ON TD.HOUR = HOUR(game_event_ltz)
);
SELECT * FROM AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU TD;

select *
      from ags_game_audience.enhanced.logs_enhanced
      where  gamer_name like '%prajina';

SELECT * FROM ags_game_audience.enhanced.logs_enhanced;


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
  SELECT
   'DNGW03' as step
   ,( select count(*) 
      from ags_game_audience.enhanced.logs_enhanced
      where dow_name = 'Sat'
      and tod_name = 'Early evening'   
      and gamer_name like '%prajina'
     ) as actual
   ,2 as expected
   ,'Playing the game on a Saturday evening' as description
);




--LEVEL-05
--first we dump all the rows out of the table
truncate table ags_game_audience.enhanced.LOGS_ENHANCED;

--then we put them all back in
INSERT INTO ags_game_audience.enhanced.LOGS_ENHANCED (
SELECT logs.ip_address 
, logs.user_login as GAMER_NAME
, logs.user_event as GAME_EVENT_NAME
, logs.datetime_iso8601 as GAME_EVENT_UTC
, city
, region
, country
, timezone as GAMER_LTZ_NAME
, CONVERT_TIMEZONE( 'UTC',timezone,logs.datetime_iso8601) as game_event_ltz
, DAYNAME(game_event_ltz) as DOW_NAME
, TOD_NAME
from ags_game_audience.raw.LOGS logs
JOIN ipinfo_geoloc.demo.location loc 
ON ipinfo_geoloc.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
AND ipinfo_geoloc.public.TO_INT(logs.ip_address) 
BETWEEN start_ip_int AND end_ip_int
JOIN ags_game_audience.raw.TIME_OF_DAY_LU tod
ON HOUR(game_event_ltz) = tod.hour);

--Hey! We should do this every 5 minutes from now until the next millennium - Y3K!!!
--Alexa, play Yeah by Usher!


select * from ags_game_audience.enhanced.LOGS_ENHANCED;


--clone the table to save this version as a backup (BU stands for Back Up)
create table ags_game_audience.enhanced.LOGS_ENHANCED_BU 
clone ags_game_audience.enhanced.LOGS_ENHANCED;


MERGE INTO ENHANCED.LOGS_ENHANCED e
USING RAW.LOGS r
ON r.user_login = e.GAMER_NAME
AND r.datetime_iso8601 = e.GAME_EVENT_UTC
and r.user_event = e.game_event_name
WHEN MATCHED THEN
UPDATE SET IP_ADDRESS = 'Hey I updated matching rows!';

select * from ENHANCED.LOGS_ENHANCED;

truncate table ENHANCED.LOGS_ENHANCED;

insert into ENHANCED.LOGS_ENHANCED
select * from ENHANCED.LOGS_ENHANCED  at (offset => -10*60);


MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
) r
ON  r.gamer_name      = e.GAMER_NAME
AND r.game_event_utc  = e.GAME_EVENT_UTC
AND r.game_event_name = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
          IP_ADDRESS
        , GAMER_NAME
        , GAME_EVENT_NAME
        , GAME_EVENT_UTC
        , CITY
        , REGION
        , COUNTRY
        , GAMER_LTZ_NAME
        , GAME_EVENT_LTZ
        , DOW_NAME
        , TOD_NAME
    )
    VALUES (
          r.ip_address
        , r.gamer_name
        , r.game_event_name
        , r.game_event_utc
        , r.city
        , r.region
        , r.country
        , r.gamer_ltz_name
        , r.game_event_ltz
        , r.dow_name
        , r.TOD_NAME
    );



create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as SELECT 'HELLO';



use role accountadmin;
--You have to run this grant or you won't be able to test your tasks while in SYSADMIN role
--this is true even if SYSADMIN owns the task!!
grant execute task on account to role SYSADMIN;

use role sysadmin; 

--Now you should be able to run the task, even if your role is set to SYSADMIN
execute task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

--the SHOW command might come in handy to look at the task 
show tasks in account;

--you can also look at any task more in depth using DESCRIBE
describe task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;


EXECUTE TASK AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

execute task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;


create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as 
INSERT INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED 
SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour;


--make a note of how many rows you have in the table
select count(*)
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

--Run the task to load more rows
execute task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

--check to see how many rows were added (if any! HINT: Probably NONE!)
select count(*)
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;


--let's truncate so we can start the load over again
truncate table AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;


create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
) r
ON  r.gamer_name      = e.GAMER_NAME
AND r.game_event_utc  = e.GAME_EVENT_UTC
AND r.game_event_name = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
          IP_ADDRESS
        , GAMER_NAME
        , GAME_EVENT_NAME
        , GAME_EVENT_UTC
        , CITY
        , REGION
        , COUNTRY
        , GAMER_LTZ_NAME
        , GAME_EVENT_LTZ
        , DOW_NAME
        , TOD_NAME
    )
    VALUES (
          r.ip_address
        , r.gamer_name
        , r.game_event_name
        , r.game_event_utc
        , r.city
        , r.region
        , r.country
        , r.gamer_ltz_name
        , r.game_event_ltz
        , r.dow_name
        , r.TOD_NAME
    );

--Run the task to load more rows
execute task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

--check to see how many rows were added (if any! HINT: Probably NONE!)
select count(*)
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;


SELECT COUNT(*) FROM AGS_GAME_AUDIENCE.RAW.LOGS;


--
--Testing cycle for MERGE. Use these commands to make sure the Merge works as expected

--Write down the number of records in your table 
select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

--Run the Merge a few times. No new rows should be added at this time 
EXECUTE TASK AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

--Check to see if your row count changed 
select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

--Insert a test record into your Raw Table 
--You can change the user_event field each time to create "new" records 
--editing the ip_address or datetime_iso8601 can complicate things more than they need to 
--editing the user_login will make it harder to remove the fake records after you finish testing 
INSERT INTO ags_game_audience.raw.game_logs 
select PARSE_JSON('{"datetime_iso8601":"2025-01-01 00:00:00.000", "ip_address":"196.197.196.255", "user_event":"fake event", "user_login":"fake user"}');

--After inserting a new row, run the Merge again 
EXECUTE TASK AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;

--Check to see if any rows were added 
select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

--When you are confident your merge is working, you can delete the raw records 
delete from ags_game_audience.raw.game_logs where raw_log like '%fake user%';

--You should also delete the fake rows from the enhanced table
delete from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED
where gamer_name = 'fake user';

--Row count should be back to what it was in the beginning
select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED; 


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
SELECT
'DNGW04' as step
 ,( select count(*)/iff (count(*) = 0, 1, count(*))
  from table(ags_game_audience.information_schema.task_history
              (task_name=>'LOAD_LOGS_ENHANCED'))) as actual
 ,1 as expected
 ,'Task exists and has been run at least once' as description 
 ); 



 --LEVEL 06
 create or replace TABLE AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS  (
	RAW_LOG VARIANT
);


SELECT * FROM PL_GAME_LOGS;

copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = FF_JSON_LOGS)
FORCE = TRUE;

SELECT * FROM PL_GAME_LOGS;


TRUNCATE TABLE  PL_GAME_LOGS;

copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = FF_JSON_LOGS)
FORCE = FALSE;

list @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE;

create or replace task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as 
copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = FF_JSON_LOGS)
FORCE = FALSE; 


--After inserting a new row, run the Merge again 
EXECUTE TASK AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES;


create or replace view AGS_GAME_AUDIENCE.RAW.PL_LOGS(
	IP_ADDRESS,
	USER_EVENT,
	USER_LOGIN,
	DATETIME_ISO8601,
	RAW_LOG
) as
select RAW_LOG:ip_address::VARCHAR AS IP_ADDRESS,
raw_log:user_event::text as user_event,
raw_log:user_login::text as user_login,
raw_log:datetime_iso8601::TIMESTAMP_NTZ as datetime_iso8601,
*
from PL_GAME_LOGS
WHERE raw_log:agent::text IS NULL;


SELECT * FROM AGS_GAME_AUDIENCE.RAW.PL_LOGS;


create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	warehouse=COMPUTE_WH
	schedule='5 minute'
	as 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.PL_LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
) r
ON  r.gamer_name      = e.GAMER_NAME
AND r.game_event_utc  = e.GAME_EVENT_UTC
AND r.game_event_name = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
          IP_ADDRESS
        , GAMER_NAME
        , GAME_EVENT_NAME
        , GAME_EVENT_UTC
        , CITY
        , REGION
        , COUNTRY
        , GAMER_LTZ_NAME
        , GAME_EVENT_LTZ
        , DOW_NAME
        , TOD_NAME
    )
    VALUES (
          r.ip_address
        , r.gamer_name
        , r.game_event_name
        , r.game_event_utc
        , r.city
        , r.region
        , r.country
        , r.gamer_ltz_name
        , r.game_event_ltz
        , r.dow_name
        , r.TOD_NAME
    );


EXECUTE TASK AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED;


SELECT * FROM AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

-- TRUNCATE   table ENHANCED.LOGS_ENHANCED;


--Turning on a task is done with a RESUME command
alter task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES resume;
alter task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED resume;

--Turning OFF a task is done with a SUSPEND command
alter task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES suspend;
alter task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED suspend;


--Step 1 - how many files in the bucket?
list @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE;

--Step 2 - number of rows in raw table (should be file count x 10)
select count(*) from AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS;

--Step 3 - number of rows in raw view (should be file count x 10)
select count(*) from AGS_GAME_AUDIENCE.RAW.PL_LOGS;

--Step 4 - number of rows in enhanced table (should be file count x 10 but fewer rows is okay because not all IP addresses are available from the IPInfo share)
select count(*) from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;



use role accountadmin;
grant EXECUTE MANAGED TASK on account to SYSADMIN;

--switch back to sysadmin
use role sysadmin;

-- USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'

create or replace task AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
	USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
	schedule='10 minute'
	as 
copy into AGS_GAME_AUDIENCE.RAW.PL_GAME_LOGS
from @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
file_format = (format_name = FF_JSON_LOGS)
FORCE = FALSE; 

create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    after AGS_GAME_AUDIENCE.RAW.GET_NEW_FILES
	as 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.PL_LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
) r
ON  r.gamer_name      = e.GAMER_NAME
AND r.game_event_utc  = e.GAME_EVENT_UTC
AND r.game_event_name = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
          IP_ADDRESS
        , GAMER_NAME
        , GAME_EVENT_NAME
        , GAME_EVENT_UTC
        , CITY
        , REGION
        , COUNTRY
        , GAMER_LTZ_NAME
        , GAME_EVENT_LTZ
        , DOW_NAME
        , TOD_NAME
    )
    VALUES (
          r.ip_address
        , r.gamer_name
        , r.game_event_name
        , r.game_event_utc
        , r.city
        , r.region
        , r.country
        , r.gamer_ltz_name
        , r.game_event_ltz
        , r.dow_name
        , r.TOD_NAME
    );


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
SELECT
'DNGW05' as step
 ,(
   select max(tally) from (
       select CASE WHEN SCHEDULED_FROM = 'SCHEDULE' 
                         and STATE= 'SUCCEEDED' 
              THEN 1 ELSE 0 END as tally 
   from table(ags_game_audience.information_schema.task_history (task_name=>'GET_NEW_FILES')))
  ) as actual
 ,1 as expected
 ,'Task succeeds from schedule' as description
 ); 


select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;


--step-06
SELECT 
    METADATA$FILENAME as log_file_name --new metadata column
  , METADATA$FILE_ROW_NUMBER as log_file_row_id --new metadata column
  , current_timestamp(0) as load_ltz --new local time of load
  , get($1,'datetime_iso8601')::timestamp_ntz as DATETIME_ISO8601
  , get($1,'user_event')::text as USER_EVENT
  , get($1,'user_login')::text as USER_LOGIN
  , get($1,'ip_address')::text as IP_ADDRESS    
  FROM @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
  (file_format => 'ff_json_logs');

-- create or replace table AGS_GAME_AUDIENCE.raw.ED_PIPELINE_LOGS as
-- select * from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;

CREATE OR REPLACE TABLE AGS_GAME_AUDIENCE.RAW.ED_PIPELINE_LOGS (
      LOG_FILE_NAME     VARCHAR(100)
    , LOG_FILE_ROW_ID   NUMBER(18,0)
    , LOAD_LTZ          TIMESTAMP_LTZ(0)
    , DATETIME_ISO8601  TIMESTAMP_NTZ(0)
    , USER_EVENT        VARCHAR(25)
    , USER_LOGIN        VARCHAR(100)
    , IP_ADDRESS        VARCHAR(100)
);

select * from AGS_GAME_AUDIENCE.raw.ED_PIPELINE_LOGS;

truncate table ED_PIPELINE_LOGS;

COPY INTO ED_PIPELINE_LOGS
FROM (
    SELECT 
    METADATA$FILENAME as log_file_name 
  , METADATA$FILE_ROW_NUMBER as log_file_row_id 
  , current_timestamp(0) as load_ltz 
  , get($1,'datetime_iso8601')::timestamp_ntz as DATETIME_ISO8601
  , get($1,'user_event')::text as USER_EVENT
  , get($1,'user_login')::text as USER_LOGIN
  , get($1,'ip_address')::text as IP_ADDRESS    
  FROM @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
)
file_format = (format_name = ff_json_logs);


select * from AGS_GAME_AUDIENCE.raw.ED_PIPELINE_LOGS;


-- Kishore's Snowpipe Set Up (NOT YOURS)  ▪️


--PIPE CREATION
CREATE OR REPLACE PIPE PIPE_GET_NEW_FILES
auto_ingest=true
aws_sns_topic='arn:aws:sns:us-west-2:321463406630:dngw_topic'
AS 
COPY INTO ED_PIPELINE_LOGS
FROM (
    SELECT 
    METADATA$FILENAME as log_file_name 
  , METADATA$FILE_ROW_NUMBER as log_file_row_id 
  , current_timestamp(0) as load_ltz 
  , get($1,'datetime_iso8601')::timestamp_ntz as DATETIME_ISO8601
  , get($1,'user_event')::text as USER_EVENT
  , get($1,'user_login')::text as USER_LOGIN
  , get($1,'ip_address')::text as IP_ADDRESS    
  FROM @AGS_GAME_AUDIENCE.RAW.UNI_KISHORE_PIPELINE
)
file_format = (format_name = ff_json_logs);


--STEPS TO TEST THE PIPE 
TRUNCATE TABLE AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;




create or replace task AGS_GAME_AUDIENCE.RAW.LOAD_LOGS_ENHANCED
	USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE = 'XSMALL'
    SCHEDULE = '5 Minutes'
	as 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
    SELECT
          logs.ip_address
        , logs.user_login        AS gamer_name
        , logs.user_event        AS game_event_name
        , logs.datetime_iso8601  AS game_event_utc
        , city
        , region
        , country
        , timezone AS gamer_ltz_name
        , CONVERT_TIMEZONE('UTC', timezone, logs.datetime_iso8601) AS game_event_ltz
        , DAYNAME(game_event_ltz) AS dow_name
        , tod.TOD_NAME
    FROM AGS_GAME_AUDIENCE.RAW.ED_PIPELINE_LOGS logs
    JOIN IPINFO_GEOLOC.demo.location loc
        ON IPINFO_GEOLOC.public.TO_JOIN_KEY(logs.ip_address) = loc.join_key
       AND IPINFO_GEOLOC.public.TO_INT(logs.ip_address)
           BETWEEN start_ip_int AND end_ip_int
    JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
) r
ON  r.gamer_name      = e.GAMER_NAME
AND r.game_event_utc  = e.GAME_EVENT_UTC
AND r.game_event_name = e.GAME_EVENT_NAME
WHEN NOT MATCHED THEN
    INSERT (
          IP_ADDRESS
        , GAMER_NAME
        , GAME_EVENT_NAME
        , GAME_EVENT_UTC
        , CITY
        , REGION
        , COUNTRY
        , GAMER_LTZ_NAME
        , GAME_EVENT_LTZ
        , DOW_NAME
        , TOD_NAME
    )
    VALUES (
          r.ip_address
        , r.gamer_name
        , r.game_event_name
        , r.game_event_utc
        , r.city
        , r.region
        , r.country
        , r.gamer_ltz_name
        , r.game_event_ltz
        , r.dow_name
        , r.TOD_NAME
    );



SELECT * FROM AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;



ALTER PIPE ags_game_audience.raw.PIPE_GET_NEW_FILES REFRESH;

SHOW PIPES;

select parse_json(SYSTEM$PIPE_STATUS( 'ags_game_audience.raw.PIPE_GET_NEW_FILES' ));

--create a stream that will keep track of changes to the table
create or replace stream ags_game_audience.raw.ed_cdc_stream 
on table AGS_GAME_AUDIENCE.RAW.ED_PIPELINE_LOGS;

--look at the stream you created
show streams;

--check to see if any changes are pending (expect FALSE the first time you run it)
--after the Snowpipe loads a new file, expect to see TRUE
select system$stream_has_data('ed_cdc_stream');


--query the stream
select * 
from ags_game_audience.raw.ed_cdc_stream; 

--check to see if any changes are pending
select system$stream_has_data('ed_cdc_stream');

--if your stream remains empty for more than 10 minutes, make sure your PIPE is running
select SYSTEM$PIPE_STATUS('PIPE_GET_NEW_FILES');

--if you need to pause or unpause your pipe
--alter pipe PIPE_GET_NEW_FILES set pipe_execution_paused = true;
--alter pipe PIPE_GET_NEW_FILES set pipe_execution_paused = false;



 ---
 --make a note of how many rows are in the stream
select * 
from ags_game_audience.raw.ed_cdc_stream; 

 
--process the stream by using the rows in a merge 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
        SELECT cdc.ip_address 
        , cdc.user_login as GAMER_NAME
        , cdc.user_event as GAME_EVENT_NAME
        , cdc.datetime_iso8601 as GAME_EVENT_UTC
        , city
        , region
        , country
        , timezone as GAMER_LTZ_NAME
        , CONVERT_TIMEZONE( 'UTC',timezone,cdc.datetime_iso8601) as game_event_ltz
        , DAYNAME(game_event_ltz) as DOW_NAME
        , TOD_NAME
        from ags_game_audience.raw.ed_cdc_stream cdc
        JOIN ipinfo_geoloc.demo.location loc 
        ON ipinfo_geoloc.public.TO_JOIN_KEY(cdc.ip_address) = loc.join_key
        AND ipinfo_geoloc.public.TO_INT(cdc.ip_address) 
        BETWEEN start_ip_int AND end_ip_int
        JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
      ) r
ON r.GAMER_NAME = e.GAMER_NAME
AND r.GAME_EVENT_UTC = e.GAME_EVENT_UTC
AND r.GAME_EVENT_NAME = e.GAME_EVENT_NAME 
WHEN NOT MATCHED THEN 
INSERT (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME
        , GAME_EVENT_UTC, CITY, REGION
        , COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ
        , DOW_NAME, TOD_NAME)
        VALUES
        (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME
        , GAME_EVENT_UTC, CITY, REGION
        , COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ
        , DOW_NAME, TOD_NAME);
 
--Did all the rows from the stream disappear? 
select * 
from ags_game_audience.raw.ed_cdc_stream; 

SELECT * FROM AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED;


--Create a new task that uses the MERGE you just tested
create or replace task AGS_GAME_AUDIENCE.RAW.CDC_LOAD_LOGS_ENHANCED
	USER_TASK_MANAGED_INITIAL_WAREHOUSE_SIZE='XSMALL'
	SCHEDULE = '5 minutes'
    WHEN  system$stream_has_data('ed_cdc_stream')
	as 
MERGE INTO AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED e
USING (
        SELECT cdc.ip_address 
        , cdc.user_login as GAMER_NAME
        , cdc.user_event as GAME_EVENT_NAME
        , cdc.datetime_iso8601 as GAME_EVENT_UTC
        , city
        , region
        , country
        , timezone as GAMER_LTZ_NAME
        , CONVERT_TIMEZONE( 'UTC',timezone,cdc.datetime_iso8601) as game_event_ltz
        , DAYNAME(game_event_ltz) as DOW_NAME
        , TOD_NAME
        from ags_game_audience.raw.ed_cdc_stream cdc
        JOIN ipinfo_geoloc.demo.location loc 
        ON ipinfo_geoloc.public.TO_JOIN_KEY(cdc.ip_address) = loc.join_key
        AND ipinfo_geoloc.public.TO_INT(cdc.ip_address) 
        BETWEEN start_ip_int AND end_ip_int
        JOIN AGS_GAME_AUDIENCE.RAW.TIME_OF_DAY_LU tod
        ON HOUR(game_event_ltz) = tod.hour
      ) r
ON r.GAMER_NAME = e.GAMER_NAME
AND r.GAME_EVENT_UTC = e.GAME_EVENT_UTC
AND r.GAME_EVENT_NAME = e.GAME_EVENT_NAME 
WHEN NOT MATCHED THEN 
INSERT (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME
        , GAME_EVENT_UTC, CITY, REGION
        , COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ
        , DOW_NAME, TOD_NAME)
        VALUES
        (IP_ADDRESS, GAMER_NAME, GAME_EVENT_NAME
        , GAME_EVENT_UTC, CITY, REGION
        , COUNTRY, GAMER_LTZ_NAME, GAME_EVENT_LTZ
        , DOW_NAME, TOD_NAME);
        
--Resume the task so it is running
alter task AGS_GAME_AUDIENCE.RAW.CDC_LOAD_LOGS_ENHANCED resume;


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
SELECT
'DNGW06' as step
 ,(
   select CASE WHEN pipe_status:executionState::text = 'RUNNING' THEN 1 ELSE 0 END 
   from(
   select parse_json(SYSTEM$PIPE_STATUS( 'ags_game_audience.raw.PIPE_GET_NEW_FILES' )) as pipe_status)
  ) as actual
 ,1 as expected
 ,'Pipe exists and is RUNNING' as description
 ); 



 ---lesson-09
 alter pipe PIPE_GET_NEW_FILES set pipe_execution_paused = true;


 Create a SCHEMA named CURATED in the AGS_GAME_AUDIENCE database;


 CREATE OR REPLACE SCHEMA CURATED;


 --You can run this code in a WORKSHEET

--the ListAgg function can put both login and logout into a single column in a single row
-- if we don't have a logout, just one timestamp will appear
select GAMER_NAME
      , listagg(GAME_EVENT_LTZ,' / ') as login_and_logout
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED 
group by gamer_name;



select GAMER_NAME
       ,game_event_ltz as login 
       ,lead(game_event_ltz) 
                OVER (
                    partition by GAMER_NAME 
                    order by GAME_EVENT_LTZ
                ) as logout
       ,coalesce(datediff('mi', login, logout),0) as game_session_length
from AGS_GAME_AUDIENCE.ENHANCED.LOGS_ENHANCED
order by game_session_length desc;


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
SELECT
'DNGW07' as step
 ,( select count(*)/count(*) from snowflake.account_usage.query_history
    where query_text like '%case when game_session_length < 10%'
  ) as actual
 ,1 as expected
 ,'Curated Data Lesson completed' as description
 ); 
