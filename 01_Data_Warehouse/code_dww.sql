select 'Srinivas' as Names
union all
select 'Hello Srinivas';

SELECT 'HELLO';

SELECT 'Hello' as Greeting;

SHOW DATABASES;

SHOW SCHEMAS;



--SESSION-04
create or replace table ROOT_DEPTH (
   ROOT_DEPTH_ID number(1), 
   ROOT_DEPTH_CODE text(1), 
   ROOT_DEPTH_NAME text(7), 
   UNIT_OF_MEASURE text(2),
   RANGE_MIN number(2),
   RANGE_MAX number(2)
   ); 


create or replace TABLE GARDEN_PLANTS.VEGGIES.ROOT_DEPTH (
	ROOT_DEPTH_ID NUMBER(1,0),
	ROOT_DEPTH_CODE VARCHAR(1),
	ROOT_DEPTH_NAME VARCHAR(7),
	UNIT_OF_MEASURE VARCHAR(2),
	RANGE_MIN NUMBER(2,0),
	RANGE_MAX NUMBER(2,0)
);

insert into GARDEN_PLANTS.VEGGIES.root_depth 
values
(
    1,
    'S',
    'Shallow',
    'cm',
    30,
    45
)
;


SELECT * FROM root_depth;

SELECT *
FROM ROOT_DEPTH
LIMIT 1;


--To add more than one row at a time
insert into GARDEN_PLANTS.VEGGIES.root_depth (root_depth_id, root_depth_code
                        , root_depth_name, unit_of_measure
                        , range_min, range_max)  
values
                        (5,'X','short','in',66,77)
                       ,(8,'Y','tall','cm',98,99)
;

-- To remove a row you do not want in the table
delete from root_depth
where root_depth_id = 9;

--To change a value in a column for one particular row
update root_depth
set root_depth_id = 7
where root_depth_id = 9;

--To remove all the rows and start over
truncate table root_depth;

SELECT * FROM GARDEN_PLANTS.VEGGIES.ROOT_DEPTH;

--dora01

use role accountadmin;

create or replace api integration dora_api_integration
api_provider = aws_api_gateway
api_aws_role_arn = 'arn:aws:iam::321463406630:role/snowflakeLearnerAssumedRole'
enabled = true
api_allowed_prefixes = ('https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora');

use role accountadmin;  

create or replace external function util_db.public.grader(
      step varchar
    , passed boolean
    , actual integer
    , expected integer
    , description varchar)
returns variant
api_integration = dora_api_integration 
context_headers = (current_timestamp, current_account, current_statement, current_account_name) 
as 'https://awy6hshxy4.execute-api.us-west-2.amazonaws.com/dev/edu_dora/grader'
; 

use role accountadmin;
use database util_db; 
use schema public; 

select grader(step, (actual = expected), actual, expected, description) as graded_results from
(SELECT 
 'DORA_IS_WORKING' as step
 ,(select 123) as actual
 ,123 as expected
 ,'Dora is working!' as description
); 


show functions in account;

select * 
from garden_plants.information_schema.schemata;

SELECT * 
FROM GARDEN_PLANTS.INFORMATION_SCHEMA.SCHEMATA
where schema_name in ('FLOWERS','FRUITS','VEGGIES');


select count(*) as schemas_found, '3' as schemas_expected 
from GARDEN_PLANTS.INFORMATION_SCHEMA.SCHEMATA
where schema_name in ('FLOWERS','FRUITS','VEGGIES');


--
--You can run this code, or you can use the drop lists in your worksheet to get the context settings right.
use database UTIL_DB;
use schema PUBLIC;
use role ACCOUNTADMIN;

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT
 'DWW01' as step
 ,( select count(*)  
   from GARDEN_PLANTS.INFORMATION_SCHEMA.SCHEMATA 
   where schema_name in ('FLOWERS','VEGGIES','FRUITS')) as actual
  ,3 as expected
  ,'Created 3 Garden Plant schemas' as description
); 

use database UTIL_DB;
use schema PUBLIC;
use role ACCOUNTADMIN;


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW02' as step 
 ,( select count(*) 
   from GARDEN_PLANTS.INFORMATION_SCHEMA.SCHEMATA 
   where schema_name = 'PUBLIC') as actual 
 , 0 as expected 
 ,'Deleted PUBLIC schema.' as description
); 


--dw3
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW03' as step 
 ,( select count(*) 
   from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
   where table_name = 'ROOT_DEPTH') as actual 
 , 1 as expected 
 ,'ROOT_DEPTH Table Exists' as description
); 

--D4
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW04' as step
 ,( select count(*) as SCHEMAS_FOUND 
   from UTIL_DB.INFORMATION_SCHEMA.SCHEMATA) as actual
 , 2 as expected
 , 'UTIL_DB Schemas' as description
);

--D5
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from ( 
 SELECT 'DWW05' as step 
,( select row_count 
  from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
  where table_name = 'ROOT_DEPTH') as actual 
, 0 as expected 
,'ROOT_DEPTH row count' as description
); 


select * from ROOT_DEPTH;
-- [
--   {
--     "_": "✅",
--     "actual": 2,
--     "description": "UTIL_DB Schemas",
--     "expected": 2,
--     "passed": true,
--     "step": "DWW04"
--   }
-- ]

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from ( 
 SELECT 'DWW05' as step 
,( select row_count
  from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
  where table_name = 'ROOT_DEPTH') as actual 
, 3 as expected 
,'ROOT_DEPTH row count' as description
); 


--d6

create table garden_plants.veggies.vegetable_details
(
plant_name varchar(25)
, root_depth_code varchar(1)    
);

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW06' as step
 ,( select count(*) 
   from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
   where table_name = 'VEGETABLE_DETAILS') as actual
 , 1 as expected
 ,'VEGETABLE_DETAILS Table' as description
); 


select * from garden_plants.veggies.vegetable_details;

DELETE FROM garden_plants.veggies.vegetable_details
WHERE PLANT_NAME='Spinach' AND ROOT_DEPTH_CODE = 'D';
--d7
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW07' as step
 ,( select row_count 
   from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
   where table_name = 'VEGETABLE_DETAILS') as actual
 , 41 as expected
 , 'VEG_DETAILS row count' as description
);


create or replace TABLE GARDEN_PLANTS.flowers.FLOWER_DETAILS (
	PLANT_NAME VARCHAR(25),
	ROOT_DEPTH_CODE VARCHAR(1)
);



--D8
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from ( 
   SELECT 'DWW08' as step 
   ,( select iff(count(*)=0, 0, count(*)/count(*))
      from table(information_schema.query_history())
      where query_text like 'execute NOTEBOOK%Uncle Yer%') as actual 
   , 1 as expected 
   , 'Notebook success!' as description 
); 


--d9
select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW09' as step
 ,( select iff(count(*)=0, 0, count(*)/count(*)) 
    from snowflake.account_usage.query_history
    where query_text like 'execute streamlit "GARDEN_PLANTS"."FRUITS".%'
   ) as actual
 , 1 as expected
 ,'SiS App Works' as description
);


select * from GARDEN_PLANTS.FRUITS.FRUIT_DETAILS;

CREATE OR REPLACE TABLE GARDEN_PLANTS.FRUITS.FRUIT_DETAILS (
    FRUIT_NAME VARCHAR(25),
    ROOT_DEPTH_CODE VARCHAR(1)
);


TRUNCATE TABLE GARDEN_PLANTS.FRUITS.FRUIT_DETAILS;
insert into garden_plants.fruits.fruit_details select 'Apricot','S';

SHOW TABLES LIKE 'FRUIT_DETAILS' IN SCHEMA GARDEN_PLANTS.FRUITS;


--session -09
-- first class is pending

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
 SELECT 'DWW10' as step
  ,( select count(*) 
    from UTIL_DB.INFORMATION_SCHEMA.stages
    where stage_name='MY_INTERNAL_STAGE' 
    and stage_type is null) as actual
  , 1 as expected
  , 'Internal stage created' as description
 );


create or replace table GARDEN_PLANTS.VEGGIES.vegetable_details_soil_type
( plant_name varchar(25)
 ,soil_type number(1,0)
);


create file format garden_plants.veggies.PIPECOLSEP_ONEHEADROW 
    type = 'CSV'--csv is used for any flat file (tsv, pipe-separated, etc)
    field_delimiter = '|' --pipes as column separators
    skip_header = 1 --one header row to skip
    ;

copy into garden_plants.veggies.vegetable_details_soil_type
from @util_db.public.my_internal_stage
files = ( 'VEG_NAME_TO_SOIL_TYPE_PIPE.txt')
file_format = ( format_name=GARDEN_PLANTS.VEGGIES.PIPECOLSEP_ONEHEADROW);


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (
  SELECT 'DWW11' as step
  ,( select row_count 
    from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
    where table_name = 'VEGETABLE_DETAILS_SOIL_TYPE') as actual
  , 42 as expected
  , 'Veg Det Soil Type Count' as description
 ); 


 create file format garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW 
    TYPE = 'CSV'--csv for comma separated files
    FIELD_DELIMITER = ',' --commas as column separators
    SKIP_HEADER = 1 --one header row  
    FIELD_OPTIONALLY_ENCLOSED_BY = '"' --this means that some values will be wrapped in double-quotes bc they have commas in them
    ;


--The data in the file, with no FILE FORMAT specified
select $1
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv;

--Same file but with one of the file formats we created earlier  
select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.COMMASEP_DBLQUOT_ONEHEADROW);

--Same file but with the other file format we created earlier
select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.PIPECOLSEP_ONEHEADROW );


 create file format garden_plants.veggies.L9_CHALLENGE_FF 
    TYPE = 'CSV'--csv for comma separated files
    FIELD_DELIMITER = '\t' --commas as column separators
    SKIP_HEADER = 1 --one header row  
    FIELD_OPTIONALLY_ENCLOSED_BY = '"' --this means that some values will be wrapped in double-quotes bc they have commas in them
    ;


select $1, $2, $3
from @util_db.public.my_internal_stage/LU_SOIL_TYPE.tsv
(file_format => garden_plants.veggies.L9_CHALLENGE_FF );


create or replace table garden_plants.veggies.LU_SOIL_TYPE(
SOIL_TYPE_ID number,	
SOIL_TYPE varchar(15),
SOIL_DESCRIPTION varchar(75)
 );

copy into garden_plants.veggies.LU_SOIL_TYPE
from @util_db.public.my_internal_stage
files = ('LU_SOIL_TYPE.tsv')
file_format = (format_name=GARDEN_PLANTS.VEGGIES.L9_CHALLENGE_FF);



--

-- plant_name	UOM	Low_End_of_Range	High_End_of_Range

create or replace table garden_plants.veggies.VEGETABLE_DETAILS_PLANT_HEIGHT (
plant_name varchar(50),	
UOM varchar(10),
Low_End_of_Range int,
High_End_of_Range int

 );


SELECT * FROM garden_plants.veggies.VEGETABLE_DETAILS_PLANT_HEIGHT;

create file format garden_plants.veggies.PIPECOLSEP_ONEHEADROW 
    type = 'CSV'--csv is used for any flat file (tsv, pipe-separated, etc)
    field_delimiter = '|' --pipes as column separators
    skip_header = 1 --one header row to skip
    ;


create file format garden_plants.veggies.VEGETABLE_DETAILS_PLANT_HEIGHT_FF 
    type = 'CSV'--csv is used for any flat file (tsv, pipe-separated, etc)
    field_delimiter = ',' --pipes as column separators
    skip_header = 1 --one header row to skip
    ;

CREATE OR REPLACE FILE FORMAT garden_plants.veggies.VEGETABLE_DETAILS_PLANT_HEIGHT_FF 
    TYPE = 'CSV'                  -- CSV for comma-separated data
    FIELD_DELIMITER = ','         -- Comma as column separator
    SKIP_HEADER = 1               -- Skip the first header line
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'  -- To handle values with commas or parentheses safely
    NULL_IF = ('', 'NULL')        -- Treat empty strings or 'NULL' as NULLs
    EMPTY_FIELD_AS_NULL = TRUE;   -- Optional, for better NULL handling


copy into garden_plants.veggies.VEGETABLE_DETAILS_PLANT_HEIGHT
from @util_db.public.my_internal_stage
files = ('veg_plant_height.csv')
file_format = (format_name=GARDEN_PLANTS.VEGGIES.VEGETABLE_DETAILS_PLANT_HEIGHT_FF);


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (  
      SELECT 'DWW12' as step 
      ,( select row_count 
        from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
        where table_name = 'VEGETABLE_DETAILS_PLANT_HEIGHT') as actual 
      , 41 as expected 
      , 'Veg Detail Plant Height Count' as description   
); 


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (  
     SELECT 'DWW13' as step 
     ,( select row_count 
       from GARDEN_PLANTS.INFORMATION_SCHEMA.TABLES 
       where table_name = 'LU_SOIL_TYPE') as actual 
     , 8 as expected 
     ,'Soil Type Look Up Table' as description   
); 

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from ( 
     SELECT 'DWW14' as step 
     ,( select count(*) 
       from GARDEN_PLANTS.INFORMATION_SCHEMA.FILE_FORMATS 
       where FILE_FORMAT_NAME='L9_CHALLENGE_FF' 
       and FIELD_DELIMITER = '\t') as actual 
     , 1 as expected 
     ,'Challenge File Format Created' as description  
); 



use role sysadmin;

// Create a new database and set the context to use the new database
create database library_card_catalog comment = 'DWW Lesson 10 ';

//Set the worksheet context to use the new database
use database library_card_catalog;


use database library_card_catalog;
use role sysadmin;

// Create the book table and use AUTOINCREMENT to generate a UID for each new row

create or replace table book
( book_uid number autoincrement
 , title varchar(50)
 , year_published number(4,0)
);

// Insert records into the book table
// You don't have to list anything for the
// BOOK_UID field because the AUTOINCREMENT property 
// will take care of it for you

insert into book(title, year_published)
values
 ('Food',2001)
,('Food',2006)
,('Food',2008)
,('Food',2016)
,('Food',2015);

// Check your table. Does each row have a unique id? 
select * from book;

-- / Create Author table
create or replace table author (
   author_uid number 
  ,first_name varchar(50)
  ,middle_name varchar(50)
  ,last_name varchar(50)
);

// Insert the first two authors into the Author table
insert into author(author_uid, first_name, middle_name, last_name)  
values
(1, 'Fiona', '','Macdonald')
,(2, 'Gian','Paulo','Faleschini');

// Look at your table with it's new rows
select * 
from author;


use role sysadmin;

create or replace sequence LIBRARY_CARD_CATALOG.PUBLIC.SEQ_AUTHOR_UID 
start with 1 increment by 1 order;

//See how the nextval function works
select seq_author_uid.nextval;

select seq_author_uid.nextval,seq_author_uid.nextval;

SHOW SEQUENCES;


use role sysadmin;

//Drop and recreate the counter (sequence) so that it starts at 3 
// then we'll add the other author records to our author table
create or replace sequence library_card_catalog.public.seq_author_uid
start = 3 
increment = 1 
ORDER
comment = 'Use this to fill in the AUTHOR_UID every time you add a row';

//Add the remaining author records and use the nextval function instead 
//of putting in the numbers
insert into author(author_uid,first_name, middle_name, last_name) 
values
(seq_author_uid.nextval, 'Laura', 'K','Egendorf')
,(seq_author_uid.nextval, 'Jan', '','Grover')
,(seq_author_uid.nextval, 'Jennifer', '','Clapp')
,(seq_author_uid.nextval, 'Kathleen', '','Petelinsek');


--15
use database library_card_catalog;
use role sysadmin;


// Create the relationships table
// this is sometimes called a "Many-to-Many table"
create table book_to_author
( book_uid number
  ,author_uid number
);

//Insert rows of the known relationships
insert into book_to_author(book_uid, author_uid)
values
 (1,1)  // This row links the 2001 book to Fiona Macdonald
,(1,2)  // This row links the 2001 book to Gian Paulo Faleschini
,(2,3)  // Links 2006 book to Laura K Egendorf
,(3,4)  // Links 2008 book to Jan Grover
,(4,5)  // Links 2016 book to Jennifer Clapp
,(5,6); // Links 2015 book to Kathleen Petelinsek


//Check your work by joining the 3 tables together
//You should get 1 row for every author
select * 
from book_to_author ba 
join author a 
on ba.author_uid = a.author_uid 
join book b 
on b.book_uid=ba.book_uid; 

select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (  
     SELECT 'DWW15' as step 
     ,( select count(*) 
      from LIBRARY_CARD_CATALOG.PUBLIC.Book_to_Author ba 
      join LIBRARY_CARD_CATALOG.PUBLIC.author a 
      on ba.author_uid = a.author_uid 
      join LIBRARY_CARD_CATALOG.PUBLIC.book b 
      on b.book_uid=ba.book_uid) as actual 
     , 6 as expected 
     , '3NF DB was Created.' as description  
); 


// JSON DDL Scripts
use database library_card_catalog;
use role sysadmin;

// Create an Ingestion Table for JSON Data
create table library_card_catalog.public.author_ingest_json
(
  raw_author variant
);


//Create File Format for JSON Data 
CREATE FILE FORMAT library_card_catalog.public.json_file_format
    TYPE = 'JSON' 
    COMPRESSION = 'AUTO' 
    ENABLE_OCTAL = FALSE              -- Usually set to FALSE unless your JSON uses octal literals
    ALLOW_DUPLICATE = FALSE           -- Rejects duplicate field names within JSON objects
    STRIP_OUTER_ARRAY = TRUE          -- Removes the top-level [ ... ] array and flattens each element as a separate record
    STRIP_NULL_VALUES = FALSE         -- Keeps null fields in the JSON instead of removing them
    IGNORE_UTF8_ERRORS = TRUE;        -- Ignores invalid UTF-8 characters instead of failing the loa


COPY INTO library_card_catalog.public.author_ingest_json
FROM @UTIL_DB.PUBLIC.MY_INTERNAL_STAGE/author_with_header.json
FILE_FORMAT = (FORMAT_NAME = library_card_catalog.public.json_file_format)
ON_ERROR = 'CONTINUE';

SELECT * FROM library_card_catalog.public.author_ingest_json;

//returns AUTHOR_UID value from top-level object's attribute
select raw_author:AUTHOR_UID
from library_card_catalog.public.author_ingest_json;

//returns the data in a way that makes it look like a normalized table
SELECT 
 raw_author:AUTHOR_UID
,raw_author:FIRST_NAME::STRING as FIRST_NAME
,raw_author:MIDDLE_NAME::STRING as MIDDLE_NAME
,raw_author:LAST_NAME::STRING as LAST_NAME
FROM library_card_catalog.public.author_ingest_json;


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
  SELECT 'DWW16' as step
  ,( select row_count 
    from LIBRARY_CARD_CATALOG.INFORMATION_SCHEMA.TABLES 
    where table_name = 'AUTHOR_INGEST_JSON') as actual
  ,6 as expected
  ,'Check number of rows' as description
 ); 


 // Create an Ingestion Table for the NESTED JSON Data
create or replace table library_card_catalog.public.nested_ingest_json 
(
  raw_nested_book VARIANT
);


CREATE FILE FORMAT library_card_catalog.public.book_author_json_ff
    TYPE = 'JSON'
    COMPRESSION = 'AUTO'
    ENABLE_OCTAL = FALSE
    ALLOW_DUPLICATE = FALSE
    STRIP_OUTER_ARRAY = TRUE       -- ✅ Breaks outer [ ... ] into individual book records
    STRIP_NULL_VALUES = FALSE
    IGNORE_UTF8_ERRORS = TRUE;


COPY INTO library_card_catalog.public.nested_ingest_json
FROM @UTIL_DB.PUBLIC.MY_INTERNAL_STAGE/NESTED_INGEST_JSON.json
FILE_FORMAT = (FORMAT_NAME = library_card_catalog.public.book_author_json_ff)
ON_ERROR = 'CONTINUE';

//a few simple queries
select raw_nested_book
from library_card_catalog.public.nested_ingest_json;

select raw_nested_book:year_published
from library_card_catalog.public.nested_ingest_json;

select raw_nested_book:authors
from library_card_catalog.public.nested_ingest_json;


--
//Use these example flatten commands to explore flattening the nested book and author data
select value:first_name
from library_card_catalog.public.nested_ingest_json
,lateral flatten(input => raw_nested_book:authors);

select value:first_name
from library_card_catalog.public.nested_ingest_json
,table(flatten(raw_nested_book:authors));

//Add a CAST command to the fields returned
SELECT value:first_name::varchar, value:last_name::varchar
from library_card_catalog.public.nested_ingest_json
,lateral flatten(input => raw_nested_book:authors);

//Assign new column  names to the columns using "AS"
select value:first_name::varchar as first_nm
, value:last_name::varchar as last_nm
from library_card_catalog.public.nested_ingest_json
,lateral flatten(input => raw_nested_book:authors);


select GRADER(step, (actual = expected), actual, expected, description) as graded_results from (   
     SELECT 'DWW17' as step 
      ,( select row_count 
        from LIBRARY_CARD_CATALOG.INFORMATION_SCHEMA.TABLES 
        where table_name = 'NESTED_INGEST_JSON') as actual 
      , 5 as expected 
      ,'Check number of rows' as description  
); 



--1888




CREATE OR REPLACE DATABASE SOCIAL_MEDIA_FLOODGATES;


create or replace database SOCIAL_MEDIA_FLOODGATES;



USE DATABASE SOCIAL_MEDIA_FLOODGATES;
USE SCHEMA PUBLIC;

CREATE OR REPLACE TABLE public.TWEET_INGEST  (
    RAW_STATUS VARIANT
);

CREATE OR REPLACE FILE FORMAT SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_JSON_FF
    TYPE = 'JSON'
    COMPRESSION = 'AUTO'
    ENABLE_OCTAL = FALSE
    ALLOW_DUPLICATE = FALSE
    STRIP_OUTER_ARRAY = TRUE    -- ✅ Treats each element of the top-level array as a separate row
    STRIP_NULL_VALUES = FALSE
    IGNORE_UTF8_ERRORS = TRUE;

CREATE OR REPLACE FILE FORMAT TWEET_JSON_FF
  TYPE = 'JSON'
  STRIP_OUTER_ARRAY = TRUE;


COPY INTO SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INGEST
FROM @UTIL_DB.PUBLIC.MY_INTERNAL_STAGE/nutrition_tweets.json
FILE_FORMAT = (FORMAT_NAME = SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_JSON_FF);
ON_ERROR = 'CONTINUE'
-- purge = true
-- force = true
;
//simple select statements -- are you seeing 9 rows?
select raw_status
from tweet_ingest;

select raw_status:entities
from tweet_ingest;

select raw_status:entities:hashtags
from tweet_ingest;

//Explore looking at specific hashtags by adding bracketed numbers
//This query returns just the first hashtag in each tweet
select raw_status:entities:hashtags[0].text
from tweet_ingest;

//This version adds a WHERE clause to get rid of any tweet that 
//doesn't include any hashtags
select raw_status:entities:hashtags[0].text
from tweet_ingest
where raw_status:entities:hashtags[0].text is not null;

//Perform a simple CAST on the created_at key
//Add an ORDER BY clause to sort by the tweet's creation date
select raw_status:created_at::date
from tweet_ingest
order by raw_status:created_at::date;

//Flatten statements can return nested entities only (and ignore the higher level objects)
select value
from tweet_ingest
,lateral flatten
(input => raw_status:entities:urls);

select value
from tweet_ingest
,table(flatten(raw_status:entities:urls));

-- /Flatten and return just the hashtag text, CAST the text as VARCHAR
select value:text::varchar as hashtag_used
from tweet_ingest
,lateral flatten
(input => raw_status:entities:hashtags);

//Add the Tweet ID and User ID to the returned table so we could join the hashtag back to it's source tweet
select raw_status:user:name::text as user_name
,raw_status:id as tweet_id
,value:text::varchar as hashtag_used
from tweet_ingest
,lateral flatten
(input => raw_status:entities:hashtags);


select util_db.public.GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
   SELECT 'DWW18' as step
  ,( select row_count 
    from SOCIAL_MEDIA_FLOODGATES.INFORMATION_SCHEMA.TABLES 
    where table_name = 'TWEET_INGEST') as actual
  , 9 as expected
  ,'Check number of rows' as description  
 ); 


--19
 select util_db.public.GRADER(step, (actual = expected), actual, expected, description) as graded_results from ( SELECT 'DWW18' as step ,( select row_count from SOCIAL_MEDIA_FLOODGATES.INFORMATION_SCHEMA.TABLES where table_name = 'TWEET_INGEST') as actual , 9 as expected ,'Check number of rows' as description );


 create or replace view social_media_floodgates.public.urls_normalized as
(select raw_status:user:name::text as user_name
,raw_status:id as tweet_id
,value:display_url::text as url_used
from tweet_ingest
,lateral flatten
(input => raw_status:entities:urls)
);


select * from social_media_floodgates.public.urls_normalized;


CREATE OR REPLACE VIEW SOCIAL_MEDIA_FLOODGATES.PUBLIC.HASHTAGS_NORMALIZED AS
SELECT
 RAW_STATUS:user:screen_name::STRING AS USERNAME,
    RAW_STATUS:id::STRING AS TWEET_ID,
    HASH.value:text::STRING AS HASHTAG
FROM SOCIAL_MEDIA_FLOODGATES.PUBLIC.TWEET_INGEST,
     LATERAL FLATTEN(INPUT => RAW_STATUS:entities:hashtags) AS HASH;

SELECT * 
FROM SOCIAL_MEDIA_FLOODGATES.PUBLIC.HASHTAGS_NORMALIZED;


select util_db.public.GRADER(step, (actual = expected), actual, expected, description) as graded_results from
(
  SELECT 'DWW19' as step
  ,( select count(*) 
    from SOCIAL_MEDIA_FLOODGATES.INFORMATION_SCHEMA.VIEWS 
    where table_name = 'HASHTAGS_NORMALIZED') as actual
  , 1 as expected
  ,'Check number of rows' as description
 ); 




 