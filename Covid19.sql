select * 
from ProjectPortofolio..CovidDeaths
where iso_code= 'AFG' ;

--select *
--from ProjectPortofolio..CovidVaccinations
--order by 3,4;

--Select Data that we are going to be using

select location, date, total_cases, new_cases, total_deaths, population
from ProjectPortofolio..CovidDeaths
order by 3,4;

--Looking at Total Cases vs Total Deaths where condition Total Cases > 0 and Total Deaths > 0

select location, date, total_cases, total_deaths, (total_deaths/total_cases) *100 as DeathPercentage 
from ProjectPortofolio..CovidDeaths
where location like '%indonesia%' and total_deaths > 0 and total_cases > 0
order by 1,2;

--Looking Total Cases vs Populations
--Shows what percentage of populations got covid
select location, date, total_cases, population, (total_cases/population) *100 as PercentPopulationInfected 
from ProjectPortofolio..CovidDeaths
where location like '%states%' and total_deaths > 0 
order by 1,2;

--Looking at countries with highest infection rate compared to population
select location, population, max(total_cases)  as HighestInfectionCount, max((total_cases/population)) *100 as PercentPopulationInfected 
from ProjectPortofolio..CovidDeaths
where total_cases > 0
group by location, population
order by PercentPopulationInfected desc;

--Showing Countries with Highest Death Count per Population
select location,population, max(cast(total_deaths as int))  as TotalDeathCount 
from ProjectPortofolio..CovidDeaths
--where total_deaths > 0
where continent is not null
group by location, population
order by TotalDeathCount desc;

--LET'S BREAK THINGS DOWN BY CONTINENT
select continent, max(cast(total_deaths as int))  as TotalDeathCount 
from ProjectPortofolio..CovidDeaths
--where total_deaths > 0
where continent is not null
group by continent
order by TotalDeathCount desc;

select location, max(cast(total_deaths as int))  as TotalDeathCount 
from ProjectPortofolio..CovidDeaths
--where total_deaths > 0
where continent is null
group by location
order by TotalDeathCount desc;

--Showing continents with the highest death count per population
select location, max(cast(total_deaths as int))  as TotalDeathCount 
from ProjectPortofolio..CovidDeaths
--where total_deaths > 0
where continent is null
group by location
order by TotalDeathCount desc;

--GLOBAL NUMBERS
select date, total_cases, total_deaths, (total_deaths/total_cases) *100 as DeathPercentage 
from ProjectPortofolio..CovidDeaths
where continent is not null and total_deaths > 0 and total_cases > 0
order by 1,2;

select date, sum(new_cases) as TotalCases, sum(cast(new_deaths as bigint)) as TotalDeaths, (sum(cast(new_deaths as bigint)) / sum(new_cases)) *100 as DeathPercentage --, total_deaths, (total_deaths/total_cases) *100 as DeathPercentage 
from ProjectPortofolio..CovidDeaths
where continent is not null 
group by date
order by 1,2;

select sum(new_cases) as TotalCases, sum(cast(new_deaths as bigint)) as TotalDeaths, (sum(cast(new_deaths as bigint)) / sum(new_cases)) *100 as DeathPercentage --, total_deaths, (total_deaths/total_cases) *100 as DeathPercentage 
from ProjectPortofolio..CovidDeaths
where continent is not null 
--group by date
order by 1,2;

--Looking at Total Population vs Vaccinations

select * 
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
	on dea.location = vac.location
	and dea.date = vac.date;

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null
order by 2,3;

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location)
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null 
order by 2,3;

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null 
order by 2,3;

--CTE
with PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null 
--order by 2,3
)
select * from PopvsVac;

--CTE2

with PopvsVac (continent, location, date, population, new_vaccinations, RollingPeopleVaccinated)
as
(
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
where dea.continent is not null 
--order by 2,3
)
select *, (RollingPeopleVaccinated / population) *100
from PopvsVac;

--TEMP TABLE
create table #PercentPopulationVaccinated
(
continent					nvarchar (255),
location					nvarchar (255),
date						datetime,
population					numeric,
new_vaccinations			numeric,
rollingpeoplevaccinated		numeric
)

insert into #PercentPopulationVaccinated

select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location and dea.date = vac.date
--where dea.continent is not null 
--order by 2,3

select *, (RollingPeopleVaccinated / population) *100
from #PercentPopulationVaccinated;

--Creating View To Store Data For Later Visualizations
create view PercentPopulationVaccinated 
as
select dea.continent, dea.location, dea.date, dea.population, vac.new_vaccinations, sum(cast(vac.new_vaccinations as bigint)) over(partition by dea.location order by dea.location, dea.date) as RollingPeopleVaccinated
from ProjectPortofolio..CovidDeaths dea
join ProjectPortofolio..CovidVaccinations vac
on dea.location = vac.location 
and dea.date = vac.date
where dea.continent is not null 
--order by 2,3
;

drop view PercentPopulationVaccinated;

select * from PercentPopulationVaccinated;

























































