/*

Cleaning Data in SQL Queries

*/

Select *
from analytics_portfolio.dbo.NH

----------------------------------------------------------------------------------------------------------------------

--Standardize Date Format

Select SalesDateConverted, CONVERT(Date,SaleDate)
from analytics_portfolio.dbo.NH

Update NH
SET SaleDate= Convert (Date, SaleDate)

alter table NH
add SalesDateConverted Date;

Update NH
SET SalesDateConverted= Convert (Date, SaleDate)

----------------------------------------------------------------------------------------------------------------------

--Populate Property Address Data

Select *
from analytics_portfolio.dbo.NH
--where PropertyAddress is null
Order by ParcelID

Select a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
from analytics_portfolio.dbo.NH a
join analytics_portfolio.dbo.NH b
     on a.ParcelID=b.ParcelID
	 AND a.UniqueID <> b.UniqueID
where a.PropertyAddress is null

Update a
SET PropertyAddress= ISNULL(a.PropertyAddress, b.PropertyAddress)
from analytics_portfolio.dbo.NH a
join analytics_portfolio.dbo.NH b
     on a.ParcelID=b.ParcelID
	 AND a.UniqueID <> b.UniqueID
where a.PropertyAddress is null

----------------------------------------------------------------------------------------------------------------------

-- Breaking Addresses into Indivisual Columns (Address, City, State)

Select PropertyAddress
from analytics_portfolio.dbo.NH

Select 
substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) as Address
,substring(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) as Address
from analytics_portfolio.dbo.NH

ALTER TABLE NH
add PropertySplitAddress Nvarchar(255);

Update NH
SET PropertySplitAddress= substring(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)

alter table NH
add PropertySplitCity Nvarchar(255);

Update NH
SET PropertySplitCity= substring(PropertyAddress, CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress))

Select *
from analytics_portfolio.dbo.NH


Select OwnerAddress
from analytics_portfolio.dbo.NH

Select
PARSENAME(REPLACE(OwnerAddress, ',', '.') , 3),
PARSENAME(REPLACE(OwnerAddress, ',', '.') , 2),
PARSENAME(REPLACE(OwnerAddress, ',', '.') , 1)
From analytics_portfolio.dbo.NH


ALTER TABLE NH
add OwnerSplitAddress Nvarchar(255);

Update NH
SET OwnerSplitAddress= PARSENAME(REPLACE(OwnerAddress, ',', '.') , 3)

alter table NH
add OwnerSplitCity Nvarchar(255);

Update NH
SET OwnerSplitCity= PARSENAME(REPLACE(OwnerAddress, ',', '.') , 2)

alter table NH
add OwnerSplitState Nvarchar(255);

Update NH
SET OwnerSplitState= PARSENAME(REPLACE(OwnerAddress, ',', '.') , 1)


Select *
from analytics_portfolio.dbo.NH


------------------------------------------------------------------------------------------------------------


-- Change Y and N to Yes and No in "Sold as Vacant" field


Select DISTINCT(SoldAsVacant), Count(SoldAsVacant)
from analytics_portfolio.dbo.NH
Group by SoldAsVacant
Order by 2


Select SoldAsVacant
, CASE When SoldAsVacant= 'Y' THEN 'Yes'
	   When SoldAsVacant= 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END
from analytics_portfolio.dbo.NH

Update NH
SET SoldAsVacant= CASE When SoldAsVacant= 'Y' THEN 'Yes'
	   When SoldAsVacant= 'N' THEN 'No'
	   ELSE SoldAsVacant
	   END


--------------------------------------------------------------------------------------------------------

-- Remove Duplicates


WITH RowNumCTE AS(
select *,
	ROW_NUMBER() OVER(
	PARTITION BY ParcelID,
	             PropertyAddress,
				 SalePrice,
				 SaleDate,
				 LegalReference
				 ORDER BY
					UniqueID
					) row_num


from analytics_portfolio.dbo.NH
)
--Select *
DELETE
From RowNumCTE
Where row_num>1
--Order BY PropertyAddress


------------------------------------------------------------------------------------------------------

-- Delete Unused Columns


Select *
From analytics_portfolio.dbo.NH


Alter TABLE analytics_portfolio.dbo.NH
DROP COLUMN OwnerAddress, TaxDistrict, PropertyAddress

Alter TABLE analytics_portfolio.dbo.NH
DROP COLUMN SaleDate