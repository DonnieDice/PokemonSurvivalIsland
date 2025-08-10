-- Pokemon Survival Island - Main Game Controller
-- Warcraft 3 Reforged Map Script
-- This is the main entry point that initializes and manages all game systems

-- Load modules
local PokemonData = require("pokemon_data")
local SurvivalSystem = require("survival_system")
local BattleSystem = require("battle_system")
local CraftingSystem = require("crafting_system")

-- Global game state
GameState = {
    players = {},
    worldTime = 0,
    isDay = true,
    weather = "SUNNY",
    wildPokemonSpawns = {},
    resourceNodes = {},
    buildings = {}
}

-- Player data structure
local function CreatePlayerData(playerId)
    return {
        id = playerId,
        name = GetPlayerName(Player(playerId)),
        
        -- Systems
        survival = SurvivalSystem:new(playerId),
        crafting = CraftingSystem:new(playerId),
        
        -- Pokemon team
        pokemonTeam = {},
        activePokemon = nil,
        pokemonStorage = {},
        
        -- Position and movement
        position = {x = 0, y = 0},
        currentBiome = "BEACH",
        
        -- Stats
        level = 1,
        experience = 0,
        daysGettingBy = 0,
        pokemonCaught = 0,
        
        -- Current activity
        currentBattle = nil,
        isCrafting = false,
        isBuilding = false,
        isFishing = false
    }
end

-- Initialize game
function InitializeGame()
    print("Pokemon Survival Island - Initializing...")
    
    -- Set up map settings
    SetTimeOfDay(6.0) -- Start at 6 AM
    SetTimeOfDayScale(0.5) -- Slower day/night cycle
    
    -- Initialize players
    for i = 0, 7 do
        if GetPlayerSlotState(Player(i)) == PLAYER_SLOT_STATE_PLAYING then
            GameState.players[i] = CreatePlayerData(i)
            InitializePlayer(i)
        end
    end
    
    -- Spawn initial resources
    SpawnResources()
    
    -- Start game timers
    TimerStart(CreateTimer(), 1.0, true, UpdateGameLoop)
    TimerStart(CreateTimer(), 60.0, true, SpawnWildPokemon)
    TimerStart(CreateTimer(), 300.0, true, ChangeWeather)
    
    -- Register triggers
    RegisterGameTriggers()
    
    print("Game initialized successfully!")
end

-- Initialize individual player
function InitializePlayer(playerId)
    local player = GameState.players[playerId]
    
    -- Create player's starting unit (trainer)
    local startX = GetStartLocationX(playerId)
    local startY = GetStartLocationY(playerId)
    local trainer = CreateUnit(Player(playerId), FourCC("H000"), startX, startY, 0)
    
    player.trainerUnit = trainer
    player.position = {x = startX, y = startY}
    
    -- Show starter Pokemon selection
    ShowStarterSelection(playerId)
    
    -- Display initial UI
    UpdatePlayerUI(playerId)
    
    -- Welcome message
    DisplayTextToPlayer(Player(playerId), 0, 0, "|cff00ff00Welcome to Pokemon Survival Island!|r")
    DisplayTextToPlayer(Player(playerId), 0, 0, "Choose your starter Pokemon to begin your adventure.")
end

-- Starter Pokemon selection
function ShowStarterSelection(playerId)
    local dialog = DialogCreate()
    local buttons = {}
    
    DialogSetMessage(dialog, "Choose your starter Pokemon:")
    
    -- Add starter options
    buttons[1] = DialogAddButton(dialog, "Charmander (Fire)", 1)
    buttons[2] = DialogAddButton(dialog, "Squirtle (Water)", 2)
    buttons[3] = DialogAddButton(dialog, "Bulbasaur (Grass/Poison)", 3)
    
    -- Show dialog
    DialogDisplay(Player(playerId), dialog, true)
    
    -- Register trigger for selection
    local trigger = CreateTrigger()
    TriggerRegisterDialogEvent(trigger, dialog)
    TriggerAddAction(trigger, function()
        local clicked = GetClickedButton()
        local starterName = nil
        
        if clicked == buttons[1] then
            starterName = "CHARMANDER"
        elseif clicked == buttons[2] then
            starterName = "SQUIRTLE"
        elseif clicked == buttons[3] then
            starterName = "BULBASAUR"
        end
        
        if starterName then
            GiveStarterPokemon(playerId, starterName)
        end
        
        DialogDestroy(dialog)
    end)
end

-- Give starter Pokemon to player
function GiveStarterPokemon(playerId, pokemonName)
    local player = GameState.players[playerId]
    local pokemonData = PokemonData.Pokemon[pokemonName]
    
    if not pokemonData then return end
    
    -- Create Pokemon instance
    local pokemon = {
        id = GenerateUniqueId(),
        species = pokemonName,
        nickname = pokemonData.name,
        level = 5,
        exp = 0,
        
        -- Copy base stats
        baseHP = pokemonData.baseHP,
        baseAttack = pokemonData.baseAttack,
        baseDefense = pokemonData.baseDefense,
        baseSpeed = pokemonData.baseSpeed,
        
        -- Set current stats
        currentHP = CalculateHP(pokemonData.baseHP, 5),
        maxHP = CalculateHP(pokemonData.baseHP, 5),
        
        -- Copy data
        type1 = pokemonData.type1,
        type2 = pokemonData.type2,
        moves = pokemonData.moves,
        evolutionLevel = pokemonData.evolutionLevel,
        evolvesTo = pokemonData.evolvesTo,
        
        -- Individual values (IVs)
        ivHP = math.random(0, 31),
        ivAttack = math.random(0, 31),
        ivDefense = math.random(0, 31),
        ivSpeed = math.random(0, 31),
        
        -- Effort values (EVs)
        evHP = 0,
        evAttack = 0,
        evDefense = 0,
        evSpeed = 0,
        
        -- Other
        nature = GetRandomNature(),
        catchDate = os.time(),
        originalTrainer = player.name
    }
    
    -- Add to team
    table.insert(player.pokemonTeam, pokemon)
    player.activePokemon = pokemon
    
    DisplayTextToPlayer(Player(playerId), 0, 0, 
        "|cff00ff00You received " .. pokemonData.name .. "!|r")
    DisplayTextToPlayer(Player(playerId), 0, 0, 
        "Your journey begins now. Survive, explore, and catch 'em all!")
end

-- Main game update loop (runs every second)
function UpdateGameLoop()
    GameState.worldTime = GameState.worldTime + 1
    
    -- Update each player
    for playerId, player in pairs(GameState.players) do
        if player then
            -- Update survival system
            player.survival:Update(GameState.worldTime)
            
            -- Check for critical conditions
            CheckPlayerStatus(playerId)
            
            -- Update UI
            if GameState.worldTime % 5 == 0 then -- Update UI every 5 seconds
                UpdatePlayerUI(playerId)
            end
        end
    end
    
    -- Update wild Pokemon
    UpdateWildPokemon()
    
    -- Update resource respawning
    if GameState.worldTime % 60 == 0 then
        RespawnResources()
    end
end

-- Check player status
function CheckPlayerStatus(playerId)
    local player = GameState.players[playerId]
    local stats = player.survival:GetStats()
    
    -- Check if player died
    if stats.health <= 0 then
        OnPlayerDeath(playerId)
    end
    
    -- Warning messages
    if stats.hunger < 20 and GameState.worldTime % 30 == 0 then
        DisplayTextToPlayer(Player(playerId), 0, 0, "|cffff0000Warning: You are very hungry!|r")
    end
    
    if stats.thirst < 20 and GameState.worldTime % 30 == 0 then
        DisplayTextToPlayer(Player(playerId), 0, 0, "|cffff0000Warning: You are very thirsty!|r")
    end
end

-- Handle player death
function OnPlayerDeath(playerId)
    local player = GameState.players[playerId]
    
    DisplayTextToPlayer(Player(playerId), 0, 0, "|cffff0000You have died!|r")
    DisplayTextToPlayer(Player(playerId), 0, 0, "You survived for " .. player.survival.dayCount .. " days.")
    
    -- Respawn player
    TimerStart(CreateTimer(), 5.0, false, function()
        RespawnPlayer(playerId)
    end)
end

-- Respawn player
function RespawnPlayer(playerId)
    local player = GameState.players[playerId]
    
    -- Reset survival stats
    player.survival = SurvivalSystem:new(playerId)
    
    -- Keep Pokemon but heal them
    for _, pokemon in ipairs(player.pokemonTeam) do
        pokemon.currentHP = pokemon.maxHP
    end
    
    -- Move to spawn
    local startX = GetStartLocationX(playerId)
    local startY = GetStartLocationY(playerId)
    SetUnitPosition(player.trainerUnit, startX, startY)
    player.position = {x = startX, y = startY}
    
    -- Lose some items
    local itemsToKeep = math.floor(#player.crafting.inventory / 2)
    while #player.crafting.inventory > itemsToKeep do
        table.remove(player.crafting.inventory, math.random(#player.crafting.inventory))
    end
    
    DisplayTextToPlayer(Player(playerId), 0, 0, "|cff00ff00You have respawned at the beach.|r")
    DisplayTextToPlayer(Player(playerId), 0, 0, "You lost some items, but kept your Pokemon.")
end

-- Spawn wild Pokemon
function SpawnWildPokemon()
    -- Define spawn points by biome
    local biomes = {
        {name = "FOREST", x = 1000, y = 1000, radius = 500},
        {name = "MOUNTAIN", x = -1000, y = 1000, radius = 500},
        {name = "WATER", x = 0, y = -1500, radius = 500},
        {name = "CAVE", x = -1000, y = -1000, radius = 300}
    }
    
    for _, biome in ipairs(biomes) do
        -- Spawn 2-3 Pokemon per biome
        local spawnCount = math.random(2, 3)
        
        for i = 1, spawnCount do
            local pokemon = PokemonData:GetRandomPokemonByHabitat(biome.name, false)
            
            if pokemon then
                -- Random position within biome
                local angle = math.random() * 2 * math.pi
                local distance = math.random() * biome.radius
                local x = biome.x + math.cos(angle) * distance
                local y = biome.y + math.sin(angle) * distance
                
                -- Create wild Pokemon unit
                local unit = CreateUnit(Player(PLAYER_NEUTRAL_AGGRESSIVE), 
                    FourCC("n000"), x, y, math.random(360))
                
                -- Store Pokemon data on unit
                local wildPokemon = {
                    unit = unit,
                    data = pokemon,
                    level = math.random(3, 10),
                    position = {x = x, y = y}
                }
                
                table.insert(GameState.wildPokemonSpawns, wildPokemon)
                
                -- Set unit name
                BlzSetUnitName(unit, pokemon.name .. " (Lv." .. wildPokemon.level .. ")")
            end
        end
    end
end

-- Spawn resources
function SpawnResources()
    -- Trees (wood)
    for i = 1, 50 do
        local x = math.random(-2000, 2000)
        local y = math.random(-2000, 2000)
        local tree = CreateDestructable(FourCC("LTlt"), x, y, 0, 1, 0)
    end
    
    -- Rocks (stone)
    for i = 1, 30 do
        local x = math.random(-2000, 2000)
        local y = math.random(-2000, 2000)
        local rock = CreateDestructable(FourCC("B000"), x, y, 0, 1, 0)
    end
    
    -- Berry bushes
    for i = 1, 20 do
        local x = math.random(-2000, 2000)
        local y = math.random(-2000, 2000)
        local bush = CreateDestructable(FourCC("B001"), x, y, 0, 1, 0)
    end
end

-- Respawn resources
function RespawnResources()
    -- Simple respawn - in real implementation, track depleted resources
    local resourceTypes = {
        {fourcc = FourCC("LTlt"), count = 5}, -- Trees
        {fourcc = FourCC("B000"), count = 3}, -- Rocks
        {fourcc = FourCC("B001"), count = 2}  -- Berries
    }
    
    for _, resType in ipairs(resourceTypes) do
        for i = 1, resType.count do
            local x = math.random(-2000, 2000)
            local y = math.random(-2000, 2000)
            CreateDestructable(resType.fourcc, x, y, 0, 1, 0)
        end
    end
end

-- Update player UI
function UpdatePlayerUI(playerId)
    local player = GameState.players[playerId]
    local stats = player.survival:GetStats()
    
    -- Create multiboard if not exists
    if not player.multiboard then
        player.multiboard = CreateMultiboard()
        MultiboardSetRowCount(player.multiboard, 10)
        MultiboardSetColumnCount(player.multiboard, 2)
        MultiboardSetTitleText(player.multiboard, "Pokemon Survival Island")
    end
    
    -- Update display
    local mb = player.multiboard
    
    -- Survival stats
    MultiboardSetItemText(MultiboardGetItem(mb, 0, 0), "Health:")
    MultiboardSetItemText(MultiboardGetItem(mb, 0, 1), math.floor(stats.health) .. "/100")
    
    MultiboardSetItemText(MultiboardGetItem(mb, 1, 0), "Hunger:")
    MultiboardSetItemText(MultiboardGetItem(mb, 1, 1), math.floor(stats.hunger) .. "/100")
    
    MultiboardSetItemText(MultiboardGetItem(mb, 2, 0), "Thirst:")
    MultiboardSetItemText(MultiboardGetItem(mb, 2, 1), math.floor(stats.thirst) .. "/100")
    
    MultiboardSetItemText(MultiboardGetItem(mb, 3, 0), "Energy:")
    MultiboardSetItemText(MultiboardGetItem(mb, 3, 1), math.floor(stats.energy) .. "/100")
    
    -- Environment
    MultiboardSetItemText(MultiboardGetItem(mb, 4, 0), "Time:")
    MultiboardSetItemText(MultiboardGetItem(mb, 4, 1), stats.time .. " Day " .. stats.day)
    
    MultiboardSetItemText(MultiboardGetItem(mb, 5, 0), "Weather:")
    MultiboardSetItemText(MultiboardGetItem(mb, 5, 1), stats.weather)
    
    -- Pokemon
    if player.activePokemon then
        MultiboardSetItemText(MultiboardGetItem(mb, 6, 0), "Pokemon:")
        MultiboardSetItemText(MultiboardGetItem(mb, 6, 1), 
            player.activePokemon.nickname .. " Lv." .. player.activePokemon.level)
    end
    
    -- Display to player
    MultiboardDisplay(mb, GetLocalPlayer() == Player(playerId))
end

-- Register game triggers
function RegisterGameTriggers()
    -- Unit enters region (wild Pokemon encounter)
    local encounterTrigger = CreateTrigger()
    TriggerRegisterAnyUnitEventBJ(encounterTrigger, EVENT_PLAYER_UNIT_ATTACKED)
    TriggerAddAction(encounterTrigger, OnUnitEncounter)
    
    -- Resource gathering
    local gatherTrigger = CreateTrigger()
    TriggerRegisterAnyUnitEventBJ(gatherTrigger, EVENT_PLAYER_UNIT_SPELL_EFFECT)
    TriggerAddAction(gatherTrigger, OnResourceGather)
    
    -- Chat commands
    for i = 0, 7 do
        if GameState.players[i] then
            local chatTrigger = CreateTrigger()
            TriggerRegisterPlayerChatEvent(chatTrigger, Player(i), "-", false)
            TriggerAddAction(chatTrigger, OnPlayerChat)
        end
    end
end

-- Handle wild Pokemon encounters
function OnUnitEncounter()
    local attacker = GetAttacker()
    local target = GetTriggerUnit()
    
    -- Check if it's a wild Pokemon being attacked
    for _, wild in ipairs(GameState.wildPokemonSpawns) do
        if wild.unit == target then
            local playerId = GetPlayerId(GetOwningPlayer(attacker))
            local player = GameState.players[playerId]
            
            if player and player.activePokemon then
                -- Start battle
                StartPokemonBattle(playerId, wild)
            end
            break
        end
    end
end

-- Start Pokemon battle
function StartPokemonBattle(playerId, wildPokemon)
    local player = GameState.players[playerId]
    
    -- Create enemy Pokemon instance
    local enemyPokemon = {
        name = wildPokemon.data.name,
        level = wildPokemon.level,
        baseHP = wildPokemon.data.baseHP,
        baseAttack = wildPokemon.data.baseAttack,
        baseDefense = wildPokemon.data.baseDefense,
        baseSpeed = wildPokemon.data.baseSpeed,
        type1 = wildPokemon.data.type1,
        type2 = wildPokemon.data.type2,
        moves = wildPokemon.data.moves,
        catchRate = wildPokemon.data.catchRate
    }
    
    -- Create battle instance
    local battle = BattleSystem:new(player.activePokemon, enemyPokemon, true)
    player.currentBattle = battle
    
    -- Start battle
    battle:StartBattle()
    
    -- Pause unit
    PauseUnit(player.trainerUnit, true)
    
    DisplayTextToPlayer(Player(playerId), 0, 0, "|cffff9900Battle started!|r")
    ShowBattleMenu(playerId)
end

-- Show battle menu
function ShowBattleMenu(playerId)
    local player = GameState.players[playerId]
    local battle = player.currentBattle
    
    if not battle then return end
    
    local dialog = DialogCreate()
    DialogSetMessage(dialog, "What will you do?")
    
    local fightBtn = DialogAddButton(dialog, "Fight", 1)
    local itemBtn = DialogAddButton(dialog, "Item", 2)
    local pokemonBtn = DialogAddButton(dialog, "Pokemon", 3)
    local runBtn = DialogAddButton(dialog, "Run", 4)
    
    DialogDisplay(Player(playerId), dialog, true)
    
    -- Handle selection
    local trigger = CreateTrigger()
    TriggerRegisterDialogEvent(trigger, dialog)
    TriggerAddAction(trigger, function()
        local clicked = GetClickedButton()
        
        if clicked == fightBtn then
            ShowMoveSelection(playerId)
        elseif clicked == itemBtn then
            ShowItemSelection(playerId)
        elseif clicked == runBtn then
            local success = battle:PlayerAttemptFlee()
            if battle.state == "FLED" then
                EndBattle(playerId)
            else
                ShowBattleMenu(playerId)
            end
        end
        
        DialogDestroy(dialog)
    end)
end

-- End battle
function EndBattle(playerId)
    local player = GameState.players[playerId]
    
    PauseUnit(player.trainerUnit, false)
    player.currentBattle = nil
    
    DisplayTextToPlayer(Player(playerId), 0, 0, "|cff00ff00Battle ended!|r")
end

-- Handle chat commands
function OnPlayerChat()
    local playerId = GetPlayerId(GetTriggerPlayer())
    local player = GameState.players[playerId]
    local message = GetEventPlayerChatString()
    
    -- Parse command
    local command = string.lower(message)
    
    if command == "-help" then
        DisplayTextToPlayer(Player(playerId), 0, 0, "Commands:")
        DisplayTextToPlayer(Player(playerId), 0, 0, "-craft : Open crafting menu")
        DisplayTextToPlayer(Player(playerId), 0, 0, "-inventory : Show inventory")
        DisplayTextToPlayer(Player(playerId), 0, 0, "-pokemon : Show Pokemon team")
        DisplayTextToPlayer(Player(playerId), 0, 0, "-stats : Show survival stats")
    elseif command == "-craft" then
        ShowCraftingMenu(playerId)
    elseif command == "-inventory" then
        ShowInventory(playerId)
    elseif command == "-pokemon" then
        ShowPokemonTeam(playerId)
    elseif command == "-stats" then
        ShowSurvivalStats(playerId)
    end
end

-- Helper functions
function CalculateHP(baseHP, level)
    return math.floor((baseHP * 2 * level) / 100) + level + 10
end

function GenerateUniqueId()
    return tostring(os.time()) .. tostring(math.random(1000, 9999))
end

function GetRandomNature()
    local natures = {"Hardy", "Lonely", "Brave", "Adamant", "Naughty",
                    "Bold", "Docile", "Relaxed", "Impish", "Lax",
                    "Timid", "Hasty", "Serious", "Jolly", "Naive",
                    "Modest", "Mild", "Quiet", "Bashful", "Rash",
                    "Calm", "Gentle", "Sassy", "Careful", "Quirky"}
    return natures[math.random(#natures)]
end

-- Initialize the game when the map starts
InitializeGame()