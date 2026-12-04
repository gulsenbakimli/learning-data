

--see the table 

select *
from cleaningproject.dbo.housing

--altering the SaleDate data type to date only

alter table dbo.housing 
alter column SaleDate date;

select SaleDate
from cleaningproject.dbo.housing


-- there are nulls in the property address column
-- find addresses of these properties through same parcelIDs

select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress,b.PropertyAddress)
from cleaningproject.dbo.housing a
join cleaningproject.dbo.housing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

--update the property address columns' null entries   

update a 
set PropertyAddress = ISNULL(a.propertyAddress,b.PropertyAddress)
from cleaningproject.dbo.housing a
join cleaningproject.dbo.housing b
	on a.ParcelID = b.ParcelID
	and a.[UniqueID ] <> b.[UniqueID ]
where a.PropertyAddress is null

--check the columns to see if there are any nulls

select PropertyAddress
from cleaningproject.dbo.housing
where PropertyAddress is null


--breaking the address into seperate columns as address, city

select
SUBSTRING(PropertyAddress,1, CHARINDEX(',', PropertyAddress) -1) as Address,
SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) as Address
from cleaningproject.dbo.housing	

--alter the table to add the split address and city columns
--update the property address values with the split address entries 

ALTER TABLE cleaningproject.dbo.housing
ADD 
	SplitAddress Nvarchar(255) ,
	SplitCity Nvarchar(255); 
 
update cleaningproject.dbo.housing 
set 
	SplitAddress = SUBSTRING(PropertyAddress,1, CHARINDEX(',', PropertyAddress) -1),
	SplitCity = SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)),
	PropertyAddress =SplitAddress;
	
--drop the split adress column 

ALTER TABLE cleaningproject.dbo.housing
DROP COLUMN SplitAddress;

--dropping another unused column

ALTER TABLE cleaningproject.dbo.housing
DROP COLUMN TaxDistrict

--see the seperate addresses

select PropertyAddress, SplitCity
from cleaningproject.dbo.housing

--seperate the owner address information with dots instead to be able to use PARSENAME 

select
PARSENAME(REPLACE(OwnerAddress, ',', '.'),3),
PARSENAME(REPLACE(OwnerAddress, ',', '.'),2),
PARSENAME(REPLACE(OwnerAddress, ',', '.'),1)
from cleaningproject.dbo.housing

--seperate the owner address into address, city and state

ALTER TABLE cleaningproject.dbo.housing
ADD  
	OwnerCity Nvarchar(255),
	OwnerState Nvarchar(255);

update cleaningproject.dbo.housing
set 
	OwnerCity= PARSENAME(REPLACE(OwnerAddress, ',', '.'),2),
	OwnerState= PARSENAME(REPLACE(OwnerAddress, ',', '.'),1)

update cleaningproject.dbo.housing
set OwnerAddress = PARSENAME(REPLACE(OwnerAddress, ',', '.'),3)

--see the seperate addresses 

select OwnerAddress, OwnerCity, OwnerState 
from cleaningproject.dbo.housing

-- change the Y and N to Yes and No

select SoldAsVacant ,
CASE
	 WHEN SoldAsVacant ='Y' THEN 'Yes'
	 WHEN SoldAsVacant ='N' THEN 'No'
	 ELSE SoldAsVacant
	 END
FROM cleaningproject.dbo.housing


Update cleaningproject.dbo.housing 
SET SoldAsVacant = CASE
	 WHEN SoldAsVacant ='Y' THEN 'Yes'
	 WHEN SoldAsVacant ='N' THEN 'No'
	 ELSE SoldAsVacant
	 END

select distinct(SoldAsVacant), count(SoldAsVacant)
from cleaningproject.dbo.housing
group by SoldAsVacant
order by 2

--removing duplicates

WITH RowNumCTE AS (
SELECT *, 
	ROW_NUMBER() OVER (
	PARTITION BY ParcelID, 
				 PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY
					UniqueID
				 )row_num 
from cleaningproject.dbo.housing
)

DELETE
from RowNumCTE
where row_num > 1



