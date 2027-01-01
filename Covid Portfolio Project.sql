Select	*
From Portfolioproject..CovidDeaths
WHERE continent IS NOT NULL
Order by 3,4

--LOOKING AT THE TOTAL CASES VS TOTAL DEATHS
Select	location, date, total_cases,total_deaths, (total_deaths/total_cases)*100 DeathPercentage
From Portfolioproject..CovidDeaths
Where location like 'Ethiopia'
Order by 1,2
--Shows the Likelihood of not dying if you are in contact with covid in ETHIOPIA


--LOOKING AT TOTAL CASES VS POPULATION
--SHOWS WHAT PERCERNTAGE OF POPULATION GOT COVID
Select	location, date, total_cases,population, (total_cases/population)*100 TOTALCASESPERPOPULATION
From Portfolioproject..CovidDeaths
Where location like 'Ethiopia'
Order by 1,2


--LOOKING AT COUNTRIES WITH THE HIGHEST INFECTION RATE COMPARED TO POPULATION

Select	location, MAX(total_cases) AS HighestInfectionCount, MAX((TOTAL_CASES/POPULATION))*100 AS PercentPopulationInfected
From Portfolioproject.dbo.CovidDeaths
Group By location,population
Order by PercentPopulationInfected desc


--LET'S BREAK THINGS DOWN BY CONTINENT

Select	location, MAX(cast(total_deaths as int)) AS TOTALDEATH
From Portfolioproject.dbo.CovidDeaths
WHERE continent IS NULL
Group By location
Order by TOTALDEATH desc




--SHOWING COUNTRIES WITH HIGHEST DEATH COUNT PER POPULATION
Select	continent, MAX(cast(total_deaths as int)) AS TOTALDEATH
From Portfolioproject.dbo.CovidDeaths
WHERE continent IS NOT NULL
Group By continent
Order by TOTALDEATH desc


--GLOBAL NUMBERS

Select	date, SUM(new_cases) AS TOTALCASES, SUM(CAST(new_deaths AS INT)) AS TOTALDEATH, SUM(CAST(new_deaths AS INT))/SUM(new_cases)*100 AS DEATHPERCENTAGE
From Portfolioproject..CovidDeaths
Where continent IS NOT NULL
GROUP BY date
Order by 1,2

--LOOKING AT TOTAL POPULATION VS VACCINATION

Select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.DATE) AS RollingPeopleVaccinated
from Portfolioproject..CovidDeaths as dea
join Portfolioproject..CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
Where dea.continent is not NULL
order by 2,3


--USING CTEs

with PopvsVac(Continent, Location,Date,Population, New_Vaccinations, RollingPeopleVaccinated)
as (

Select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.DATE) AS RollingPeopleVaccinated
from Portfolioproject..CovidDeaths as dea
join Portfolioproject..CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
Where dea.continent is not NULL


)

Select *, (RollingPeopleVaccinated/Population)*100
from PopvsVac



--TEMP TABLE
DROP TABLE if exists #PercentPopulationVaccinated 
Create Table #PercentPopulationVaccinated
(
continent nvarchar(255),
Location nvarchar(255),
date datetime,
Population numeric,
New_Vaccinations numeric,
RollingPeopleVaccinated numeric)

Insert into #PercentPopulationVaccinated
Select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.DATE) AS RollingPeopleVaccinated
from Portfolioproject..CovidDeaths as dea
join Portfolioproject..CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
Where dea.continent is not NULL
Select *, (RollingPeopleVaccinated/Population)*100
from #PercentPopulationVaccinated




--Creating View to Store Data For Later Visualization


Create View PercentPopulationVaccinated as
Select dea.continent, dea.location, dea.date, population, vac.new_vaccinations, SUM(CONVERT(int,vac.new_vaccinations)) OVER (PARTITION BY dea.Location ORDER BY dea.location, dea.DATE) AS RollingPeopleVaccinated
from Portfolioproject..CovidDeaths as dea
join Portfolioproject..CovidVaccinations as vac
on dea.location = vac.location
and dea.date = vac.date
Where dea.continent is not NULL


