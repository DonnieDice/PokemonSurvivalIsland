-- Pokemon Survival Island - Survival System
-- Manages hunger, thirst, temperature, and day/night cycles

SurvivalSystem = {}
SurvivalSystem.__index = SurvivalSystem

-- Constants
local HUNGER_DECAY_RATE = 1.0 -- Points per minute
local THIRST_DECAY_RATE = 1.5 -- Points per minute
local MAX_STAT_VALUE = 100
local CRITICAL_THRESHOLD = 20
local DAY_DURATION = 480 -- 8 minutes real time
local NIGHT_DURATION = 240 -- 4 minutes real time

-- Weather types
local WEATHER_TYPES = {
    SUNNY = {name = "Sunny", tempModifier = 1.2, thirstModifier = 1.5},
    CLOUDY = {name = "Cloudy", tempModifier = 1.0, thirstModifier = 1.0},
    RAINY = {name = "Rainy", tempModifier = 0.8, thirstModifier = 0.5},
    STORMY = {name = "Stormy", tempModifier = 0.7, thirstModifier = 0.3},
    FOGGY = {name = "Foggy", tempModifier = 0.9, thirstModifier = 0.8}
}

-- Create new survival system for a player
function SurvivalSystem:new(playerId)
    local self = setmetatable({}, SurvivalSystem)
    
    self.playerId = playerId
    self.hunger = MAX_STAT_VALUE
    self.thirst = MAX_STAT_VALUE
    self.temperature = 70 -- Fahrenheit
    self.health = MAX_STAT_VALUE
    self.energy = MAX_STAT_VALUE
    
    -- Status effects
    self.isHungry = false
    self.isThirsty = false
    self.isCold = false
    self.isHot = false
    self.isExhausted = false
    self.isSick = false
    
    -- Environmental factors
    self.currentWeather = WEATHER_TYPES.SUNNY
    self.isDaytime = true
    self.currentHour = 6 -- Start at 6 AM
    self.dayCount = 1
    
    -- Shelter and fire
    self.hasShelter = false
    self.hasFire = false
    self.shelterQuality = 0 -- 0-100
    
    -- Timers
    self.lastUpdateTime = 0
    self.weatherChangeTimer = 0
    
    return self
end

-- Update survival stats (called every second)
function SurvivalSystem:Update(currentTime)
    local deltaTime = currentTime - self.lastUpdateTime
    
    if deltaTime < 1 then
        return -- Update only once per second
    end
    
    self.lastUpdateTime = currentTime
    
    -- Update time of day
    self:UpdateTimeOfDay(deltaTime)
    
    -- Update weather
    self:UpdateWeather(deltaTime)
    
    -- Decay hunger and thirst
    self:UpdateHunger(deltaTime)
    self:UpdateThirst(deltaTime)
    
    -- Update temperature
    self:UpdateTemperature(deltaTime)
    
    -- Update energy based on activities
    self:UpdateEnergy(deltaTime)
    
    -- Apply status effects
    self:ApplyStatusEffects()
    
    -- Check for critical conditions
    self:CheckCriticalConditions()
end

-- Update time of day
function SurvivalSystem:UpdateTimeOfDay(deltaTime)
    -- Convert real seconds to game minutes (1 real second = 3 game minutes)
    local gameMinutes = deltaTime * 3
    local hours = gameMinutes / 60
    
    self.currentHour = self.currentHour + hours
    
    -- Handle day transition
    if self.currentHour >= 24 then
        self.currentHour = self.currentHour - 24
        self.dayCount = self.dayCount + 1
        self:OnNewDay()
    end
    
    -- Determine if day or night (6 AM to 8 PM is day)
    self.isDaytime = self.currentHour >= 6 and self.currentHour < 20
end

-- Update weather system
function SurvivalSystem:UpdateWeather(deltaTime)
    self.weatherChangeTimer = self.weatherChangeTimer + deltaTime
    
    -- Change weather every 5-10 minutes
    if self.weatherChangeTimer > math.random(300, 600) then
        self:ChangeWeather()
        self.weatherChangeTimer = 0
    end
end

-- Change to random weather
function SurvivalSystem:ChangeWeather()
    local weatherList = {"SUNNY", "CLOUDY", "RAINY", "STORMY", "FOGGY"}
    local newWeather = weatherList[math.random(#weatherList)]
    self.currentWeather = WEATHER_TYPES[newWeather]
    
    -- Notify player of weather change
    self:NotifyPlayer("Weather changed to " .. self.currentWeather.name)
end

-- Update hunger
function SurvivalSystem:UpdateHunger(deltaTime)
    local decayRate = HUNGER_DECAY_RATE / 60 -- Convert to per second
    
    -- Reduce decay if resting in shelter
    if self.hasShelter then
        decayRate = decayRate * 0.7
    end
    
    self.hunger = math.max(0, self.hunger - (decayRate * deltaTime))
    
    -- Update hungry status
    self.isHungry = self.hunger < CRITICAL_THRESHOLD
end

-- Update thirst
function SurvivalSystem:UpdateThirst(deltaTime)
    local decayRate = THIRST_DECAY_RATE / 60 -- Convert to per second
    
    -- Modify by weather
    decayRate = decayRate * self.currentWeather.thirstModifier
    
    -- Increase thirst in hot weather
    if self.isHot then
        decayRate = decayRate * 1.5
    end
    
    self.thirst = math.max(0, self.thirst - (decayRate * deltaTime))
    
    -- Update thirsty status
    self.isThirsty = self.thirst < CRITICAL_THRESHOLD
end

-- Update temperature
function SurvivalSystem:UpdateTemperature(deltaTime)
    local targetTemp = 70 -- Base temperature
    
    -- Modify by time of day
    if self.isDaytime then
        targetTemp = targetTemp + 15
    else
        targetTemp = targetTemp - 15
    end
    
    -- Modify by weather
    targetTemp = targetTemp * self.currentWeather.tempModifier
    
    -- Fire provides warmth
    if self.hasFire then
        targetTemp = targetTemp + 20
    end
    
    -- Shelter provides insulation
    if self.hasShelter then
        local insulation = self.shelterQuality / 100
        targetTemp = 70 + (targetTemp - 70) * (1 - insulation * 0.5)
    end
    
    -- Gradually adjust current temperature
    local tempDiff = targetTemp - self.temperature
    self.temperature = self.temperature + (tempDiff * 0.1 * deltaTime)
    
    -- Update temperature status
    self.isCold = self.temperature < 50
    self.isHot = self.temperature > 90
end

-- Update energy
function SurvivalSystem:UpdateEnergy(deltaTime)
    local energyDrain = 0.5 / 60 -- Base drain per second
    
    -- Increase drain if hungry or thirsty
    if self.isHungry then energyDrain = energyDrain * 2 end
    if self.isThirsty then energyDrain = energyDrain * 1.5 end
    
    -- Reduce energy
    self.energy = math.max(0, self.energy - (energyDrain * deltaTime))
    
    -- Update exhausted status
    self.isExhausted = self.energy < CRITICAL_THRESHOLD
end

-- Apply status effects based on conditions
function SurvivalSystem:ApplyStatusEffects()
    local damage = 0
    
    -- Hunger damage
    if self.hunger <= 0 then
        damage = damage + 2
        self:NotifyPlayer("You are starving!")
    elseif self.isHungry then
        damage = damage + 0.5
    end
    
    -- Thirst damage
    if self.thirst <= 0 then
        damage = damage + 3
        self:NotifyPlayer("You are dying of thirst!")
    elseif self.isThirsty then
        damage = damage + 1
    end
    
    -- Temperature damage
    if self.isCold then
        damage = damage + 1
        self:NotifyPlayer("You are freezing!")
    elseif self.isHot then
        damage = damage + 0.5
        self:NotifyPlayer("You are overheating!")
    end
    
    -- Exhaustion effects
    if self.isExhausted then
        damage = damage + 0.5
        -- Reduce movement speed and action speed
    end
    
    -- Apply health damage
    if damage > 0 then
        self.health = math.max(0, self.health - damage)
    end
    
    -- Regenerate health if all needs are met
    if not self.isHungry and not self.isThirsty and not self.isCold and not self.isHot then
        self.health = math.min(MAX_STAT_VALUE, self.health + 0.5)
    end
end

-- Check for critical conditions
function SurvivalSystem:CheckCriticalConditions()
    if self.health <= 0 then
        self:OnPlayerDeath("Died from survival conditions")
    end
end

-- Consume food
function SurvivalSystem:ConsumeFood(foodItem)
    self.hunger = math.min(MAX_STAT_VALUE, self.hunger + foodItem.hungerRestore)
    self.health = math.min(MAX_STAT_VALUE, self.health + foodItem.healthRestore)
    
    if foodItem.energyRestore then
        self.energy = math.min(MAX_STAT_VALUE, self.energy + foodItem.energyRestore)
    end
    
    self:NotifyPlayer("Consumed " .. foodItem.name)
end

-- Drink water
function SurvivalSystem:DrinkWater(amount)
    self.thirst = math.min(MAX_STAT_VALUE, self.thirst + amount)
    self:NotifyPlayer("Drank water")
end

-- Rest to restore energy
function SurvivalSystem:Rest(duration)
    local energyRestored = duration * 2 -- 2 points per second
    
    if self.hasShelter then
        energyRestored = energyRestored * 1.5
    end
    
    self.energy = math.min(MAX_STAT_VALUE, self.energy + energyRestored)
    
    -- Also restore some health while resting
    self.health = math.min(MAX_STAT_VALUE, self.health + (duration * 0.5))
end

-- Build shelter
function SurvivalSystem:BuildShelter(quality)
    self.hasShelter = true
    self.shelterQuality = math.min(100, quality)
    self:NotifyPlayer("Built shelter (Quality: " .. quality .. "%)")
end

-- Start fire
function SurvivalSystem:StartFire()
    self.hasFire = true
    self:NotifyPlayer("Started a fire")
    
    -- Fire lasts for 10 minutes
    CreateTimer(600, function()
        self.hasFire = false
        self:NotifyPlayer("Your fire has gone out")
    end)
end

-- Called when a new day starts
function SurvivalSystem:OnNewDay()
    self:NotifyPlayer("Day " .. self.dayCount .. " begins")
    
    -- Spawn more dangerous creatures at night on later days
    if self.dayCount > 5 then
        -- Increase difficulty
    end
end

-- Handle player death
function SurvivalSystem:OnPlayerDeath(cause)
    self:NotifyPlayer("You died! Cause: " .. cause)
    -- Trigger respawn or game over logic
end

-- Notify player with message
function SurvivalSystem:NotifyPlayer(message)
    -- In WC3, this would display a message to the player
    -- DisplayTextToPlayer(Player(self.playerId), 0, 0, message)
    print("[Player " .. self.playerId .. "] " .. message)
end

-- Get survival stats for UI display
function SurvivalSystem:GetStats()
    return {
        hunger = self.hunger,
        thirst = self.thirst,
        health = self.health,
        energy = self.energy,
        temperature = self.temperature,
        weather = self.currentWeather.name,
        time = string.format("%02d:%02d", math.floor(self.currentHour), math.floor((self.currentHour % 1) * 60)),
        day = self.dayCount,
        isDaytime = self.isDaytime,
        hasShelter = self.hasShelter,
        hasFire = self.hasFire
    }
end

return SurvivalSystem