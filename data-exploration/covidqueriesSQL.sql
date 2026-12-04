
--select relative data, leave out the attributes that are not going to be used

SELECT Location, date, total_cases, new_cases, total_deaths, population
FROM PROJECT..CovidDeaths
ORDER BY 1,2

--death percentage

SELECT Location, date, total_cases, total_deaths, (total_deaths/total_cases)*100 as deathpercentage
FROM PROJECT..CovidDeaths
WHERE continent is not null
ORDER BY 1,2


--case percentage
SELECT Location, date, total_cases, population, (total_cases/population)*100 as casepercentage
FROM PROJECT..CovidDeaths
ORDER BY 1,2

-- the highest case rate daily 
SELECT Location, population, date, MAX(total_cases) as highestcase, MAX((total_cases/population))*100 as casepercentage
FROM PROJECT..CovidDeaths
group by location, population, date
ORDER BY casepercentage desc

--the highest case rate in general

SELECT Location, population, MAX(total_cases) as highestcase, MAX((total_cases/population))*100 as casepercentage
FROM PROJECT..CovidDeaths
group by location, population
ORDER BY casepercentage desc

--the highest death count per population

SELECT Location, MAX(cast(total_deaths as int)) as totaldeathcount
FROM PROJECT..CovidDeaths
WHERE continent is not null
group by location
ORDER BY totaldeathcount desc

--continents with total death counts

SELECT location, SUM(cast(new_deaths as int)) as totaldeathcount
FROM PROJECT..CovidDeaths
WHERE continent is null and location not in ('World', 'European Union', 'International')
group by location
ORDER BY totaldeathcount desc

 
 --daily global numbers
 
SELECT  date, SUM(new_cases) as newcases ,SUM(CAST(new_deaths as int)) as newdeaths , SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as deathpercentage
FROM PROJECT..CovidDeaths
WHERE continent is not null
GROUP BY date
ORDER BY 1,2

--total global numbers

SELECT  SUM(new_cases) as newcases ,SUM(CAST(new_deaths as int)) as newdeaths , SUM(CAST(new_deaths as int))/SUM(new_cases)*100 as deathpercentage
FROM PROJECT..CovidDeaths
WHERE continent is not null
ORDER BY 1,2




-- total population and vaccinations (adds up the new numbers to the previous ones, giving the total)


WITH Population_vaccination(continent, location, date, population, new_vaccinations, totalpeoplevaccinated) 
as
(
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) as totalpeoplevaccinated

FROM project..CovidDeaths dea
JOIN project..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent is not null


)
SELECT * ,(totalpeoplevaccinated/population)*100 as vaccinationpercentage
FROM Population_vaccination

-- rising vaccitantion and population ratio with new vaccinations

--DROP VIEW vaccPercentage --if alternation needed, first drop the view
--DROP table #vaccPercentage --if alternation needed, first drop the table
CREATE TABLE #vaccPercentage
(
continent nvarchar(255),
location nvarchar(255),
date datetime,
population numeric,
new_vaccinations numeric,
totalpeoplevaccinated numeric
)

INSERT INTO #vaccPercentage
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) as totalpeoplevaccinated

FROM project..CovidDeaths dea
JOIN project..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent is not null

SELECT * ,(totalpeoplevaccinated/population)*100 as vaccpercent
FROM #vaccPercentage

--for later visualization
--run seperately
CREATE VIEW vaccPercentage as 
SELECT dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, 
SUM(cast(vac.new_vaccinations as int)) OVER(PARTITION BY dea.location ORDER BY dea.location, dea.date) as totalpeoplevaccinated

FROM project..CovidDeaths dea
JOIN project..CovidVaccinations vac
	ON dea.location = vac.location
	and dea.date = vac.date
WHERE dea.continent is not null


