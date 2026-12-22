-- Create Database
--CREATE DATABASE EcommerceCustomerAnalytics;

-- Switch to the database
--EcommerceCustomerAnalytics;

--CREATE TABLES FOR BOTH YEARS .

CREATE TABLE year_2009_2010(Invoice varchar(100),
             StockCode varchar(100),
             Description varchar(100),
             Quantity int,
             InvoiceDate timestamp,
             Price Numeric(10,2),
             Customer_ID int,
             Country varchar(100)
);



CREATE TABLE year_2010_2011(Invoice varchar(100),
             StockCode varchar(100),
             Description varchar(100),
             Quantity int,
             InvoiceDate timestamp,
             Price Numeric(10,2),
             Customer_ID int,
             Country varchar(100)
);

drop table if exists year_2009_2010;
drop table if exists year_2010_2011;


SELECT * FROM year_2009_2010;
SELECT * FROM year_2010_2011;

-- (Import Data into year_2009_2010 Table
--COPY year_2009_2010(Invoice, StockCode,	Description, Quantity, InvoiceDate,	Price,	Customer_ID, Country) 
--FROM '' 
--CSV HEADER;)


SELECT COUNT(*) AS ROWS_2009_2010 FROM year_2009_2010;
SELECT COUNT(*) AS ROWS_2009_2010 FROM year_2010_2011;

select invoicedate from year_2009_2010;
select invoicedate from year_2010_2011;


CREATE TABLE public.retailcombined AS 

SELECT 
     Invoice,
     StockCode,
	 Description,
	 Quantity,
	 InvoiceDate,
	 Price,
	 Customer_ID,
	 Country,
	 '2009-2010' AS sourcesheet
FROM year_2009_2010

UNION ALL

SELECT 
     Invoice,
     StockCode,
	 Description,
	 Quantity,
	 InvoiceDate,
	 Price,
	 Customer_ID,
	 Country,
	 '2010-2011' AS sourcesheet
FROM year_2010_2011;

SELECT COUNT(*) AS Total_Rows FROM public.retailcombined;
SELECT COUNT(*) AS Total_Rows FROM public.retailcombined WHERE invoicedate IS NULL;
SELECT COUNT(*) AS Total_Rows FROM public.retailcombined WHERE price IS NULL;


--CHECK 1 - MISSING CUSTOMER ID
SELECT COUNT(*) AS Missing_CustomerID 
FROM public.retailcombined WHERE customer_ID IS NULL;


--CHECK 2 - NEGATIVE OR ZERO QUANTITY

SELECT COUNT (*) AS Negative_Qty 
FROM public.retailcombined WHERE Quantity <= 0;


--CHECK 3 - MISSING DESCRIPTION
SELECT COUNT(*) AS Missing_Description 
FROM public.retailcombined WHERE Description IS NULL;



--CHECK 4 - EXACT DUPLICATE ROWS

SELECT 
     Invoice,
     StockCode,
	 Description,
	 Quantity,
	 InvoiceDate,
	 Price,
	 Customer_ID,
	 Country,
	 COUNT(*) AS ExactDupeCount
FROM public.retailcombined
GROUP BY
     Invoice,
     StockCode,
	 Description,
	 Quantity,
	 InvoiceDate,
	 Price,
	 Customer_ID,
	 Country
HAVING COUNT(*)>1 ;


--DEDUPLICATE AND PRODUCE THE FINAL CLEANED TABLE

CREATE TABLE Retailcleaned AS 

WITH Deduped AS (
      SELECT *,
	      ROW_NUMBER() OVER (
              PARTITION BY Invoice,StockCode, Description,
			               Quantity, InvoiceDate, Price,
						   Customer_ID, Country
			  ORDER BY NULL
			  ) AS RowNum
	 FROM public.retailcombined		  
)

SELECT 
     Invoice,
     StockCode,
	 Description,
	 Quantity,
	 InvoiceDate,
	 Price,
	 Customer_ID,
	 Country,
	 sourcesheet

FROM Deduped
WHERE RowNum = 1 ;

SELECT * FROM Retailcleaned;

SELECT * FROM 