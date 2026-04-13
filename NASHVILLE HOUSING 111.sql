 --SHOWING ALL DATASET
 SELECT *
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']

/*
STANDERDIZE DATE FORMAT
*/ 

SELECT SaleDateconverted, COnvert(Date,SaleDate)
FROM ['Nashville Housing Data for Data$']

UPDATE ['Nashville Housing Data for Data$']
SET SaleDate =  COnvert(Date,SaleDate)

ALTER TABLE  ['Nashville Housing Data for Data$']
ADD SaleDateconverted date;

UPDATE ['Nashville Housing Data for Data$']
set SaleDateconverted = CONVERT(Date,SaleDate)


--populate propert address date

SELECT *
FROM ['Nashville Housing Data for Data$']
--WHERE PropertyAddress is null
ORDER BY ParcelID

SELECT a.ParcelID, a.PropertyAddress, b.ParcelID, b.PropertyAddress, ISNULL(a.PropertyAddress, b.PropertyAddress)
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$'] a
join [SECOND PROJECT].dbo.['Nashville Housing Data for Data$'] b
  on a.ParcelID = b.ParcelID
  and a.[UniqueID ] <> b.[UniqueID ]
  where a.PropertyAddress is null

  update a
  SET PropertyAddress = ISNULL(a.PropertyAddress, b.PropertyAddress)
  FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$'] a
join [SECOND PROJECT].dbo.['Nashville Housing Data for Data$'] b
  on a.ParcelID = b.ParcelID
  and a.[UniqueID ] <> b.[UniqueID ]
   where a.PropertyAddress is null


   --creating out address into individual column (address, city , state)

   SELECT PropertyAddress
FROM  [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']
--WHERE PropertyAddress is null
--ORDER BY ParcelID

SELECT 
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) as Address,
 CHARINDEX(',', PropertyAddress)
FROM  [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']

SELECT 
SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1) as Address,
 SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress)) as address
FROM  [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']



ALTER TABLE  ['Nashville Housing Data for Data$']
ADD PropertysplitAddress NVARCHAR(255);

UPDATE ['Nashville Housing Data for Data$']
set  PropertysplitAddress = SUBSTRING(PropertyAddress, 1, CHARINDEX(',', PropertyAddress) -1)



ALTER TABLE  ['Nashville Housing Data for Data$']
ADD PropertysplitsCity nvarchar(255);

UPDATE ['Nashville Housing Data for Data$']
set  PropertysplitsCity = SUBSTRING(PropertyAddress,CHARINDEX(',', PropertyAddress) +1, LEN(PropertyAddress))

SELECT *
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']

SELECT OwnerAddress
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']


SELECT
PARSENAME(REPLACE(OwnerAddress,',', '.'), 3),
PARSENAME(REPLACE(OwnerAddress,',', '.'), 2),
PARSENAME(REPLACE(OwnerAddress,',', '.'), 1)
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']


ALTER TABLE  ['Nashville Housing Data for Data$']
ADD OwnersplitsAddress nvarchar(255);

UPDATE ['Nashville Housing Data for Data$']
set  OwnersplitsAddress = PARSENAME(REPLACE(OwnerAddress,',', '.'), 3)

ALTER TABLE  ['Nashville Housing Data for Data$']
ADD OwnersplitCity nvarchar(255);

UPDATE ['Nashville Housing Data for Data$']
set  Ownersplitcity = PARSENAME(REPLACE(OwnerAddress,',', '.'), 2)



ALTER TABLE  ['Nashville Housing Data for Data$']
ADD OwnersplitState nvarchar(255);

UPDATE ['Nashville Housing Data for Data$']
set  OwnersplitState = PARSENAME(REPLACE(OwnerAddress,',', '.'), 1)


SELECT *
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']


--change y and s to yes and no to "sold as vacant" fiels

SELECT DISTINCT(SoldAsVacant), COUNT(SoldAsVacant)
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']
GROUP BY SoldAsVacant
ORDER BY 2

SELECT SoldAsVacant
, CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
      WHEN SoldAsVacant = 'N' THEN 'NO'
	  ELSE SoldAsVacant
	  END
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']

UPDATE ['Nashville Housing Data for Data$']
SET SoldAsVacant = CASE WHEN SoldAsVacant = 'Y' THEN 'YES'
      WHEN SoldAsVacant = 'N' THEN 'NO'
	  ELSE SoldAsVacant
	  END

	  --REMOVING DUBLICATE



WITH ROW_NUMCTE AS(
SELECT *,
  ROW_NUMBER() OVER (
  PARTITION BY ParcelID,
               PropertyAddress,
			   SalePrice,
			   SaleDate,
			   LegalReference
			   ORDER BY
			   UniqueID
			  ) ROW_NUM
			   
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']
--order by ParcelID
)
SELECT *
FROM ROW_NUMCTE
WHERE ROW_NUM > 1
ORDER BY PropertyAddress

--DELETE UNUSED COLUMNS


SELECT *
FROM [SECOND PROJECT].dbo.['Nashville Housing Data for Data$']