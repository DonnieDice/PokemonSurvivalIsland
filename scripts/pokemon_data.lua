-- Pokemon Survival Island - Pokemon Data Definitions
-- This file contains all Pokemon stats, types, and evolution data

PokemonData = {}

-- Type effectiveness chart
PokemonData.TypeChart = {
    -- Attacker -> Defender -> Multiplier
    FIRE = {
        WATER = 0.5,
        GRASS = 2.0,
        FIRE = 0.5,
        ICE = 2.0,
        BUG = 2.0,
        ROCK = 0.5,
        STEEL = 2.0
    },
    WATER = {
        FIRE = 2.0,
        WATER = 0.5,
        GRASS = 0.5,
        GROUND = 2.0,
        ROCK = 2.0
    },
    GRASS = {
        FIRE = 0.5,
        WATER = 2.0,
        GRASS = 0.5,
        GROUND = 2.0,
        ROCK = 2.0,
        FLYING = 0.5,
        BUG = 0.5
    },
    ELECTRIC = {
        WATER = 2.0,
        ELECTRIC = 0.5,
        GRASS = 0.5,
        GROUND = 0.0,
        FLYING = 2.0
    },
    PSYCHIC = {
        FIGHTING = 2.0,
        POISON = 2.0,
        PSYCHIC = 0.5,
        DARK = 0.0,
        STEEL = 0.5
    },
    NORMAL = {
        ROCK = 0.5,
        GHOST = 0.0,
        STEEL = 0.5
    },
    FIGHTING = {
        NORMAL = 2.0,
        ICE = 2.0,
        ROCK = 2.0,
        DARK = 2.0,
        STEEL = 2.0,
        FLYING = 0.5,
        PSYCHIC = 0.5,
        BUG = 0.5,
        GHOST = 0.0
    },
    FLYING = {
        GRASS = 2.0,
        FIGHTING = 2.0,
        BUG = 2.0,
        ROCK = 0.5,
        ELECTRIC = 0.5,
        STEEL = 0.5
    },
    POISON = {
        GRASS = 2.0,
        POISON = 0.5,
        GROUND = 0.5,
        ROCK = 0.5,
        GHOST = 0.5,
        STEEL = 0.0
    },
    GROUND = {
        FIRE = 2.0,
        ELECTRIC = 2.0,
        POISON = 2.0,
        ROCK = 2.0,
        STEEL = 2.0,
        GRASS = 0.5,
        BUG = 0.5,
        FLYING = 0.0
    },
    ROCK = {
        FIRE = 2.0,
        ICE = 2.0,
        FLYING = 2.0,
        BUG = 2.0,
        FIGHTING = 0.5,
        GROUND = 0.5,
        STEEL = 0.5
    },
    BUG = {
        GRASS = 2.0,
        PSYCHIC = 2.0,
        DARK = 2.0,
        FIRE = 0.5,
        FIGHTING = 0.5,
        FLYING = 0.5,
        POISON = 0.5,
        GHOST = 0.5,
        STEEL = 0.5
    },
    GHOST = {
        PSYCHIC = 2.0,
        GHOST = 2.0,
        NORMAL = 0.0,
        DARK = 0.5
    },
    STEEL = {
        ICE = 2.0,
        ROCK = 2.0,
        FIRE = 0.5,
        WATER = 0.5,
        ELECTRIC = 0.5,
        STEEL = 0.5
    },
    ICE = {
        GRASS = 2.0,
        GROUND = 2.0,
        FLYING = 2.0,
        FIRE = 0.5,
        WATER = 0.5,
        ICE = 0.5,
        STEEL = 0.5
    },
    DARK = {
        PSYCHIC = 2.0,
        GHOST = 2.0,
        FIGHTING = 0.5,
        DARK = 0.5
    }
}

-- Pokemon definitions
PokemonData.Pokemon = {
    -- Starter Pokemon
    CHARMANDER = {
        id = 1,
        name = "Charmander",
        type1 = "FIRE",
        type2 = nil,
        baseHP = 39,
        baseAttack = 52,
        baseDefense = 43,
        baseSpeed = 65,
        catchRate = 45,
        evolutionLevel = 16,
        evolvesTo = "CHARMELEON",
        moves = {"Scratch", "Ember", "Smokescreen", "Dragon Rage"},
        habitat = "MOUNTAIN",
        rarity = "STARTER"
    },
    CHARMELEON = {
        id = 2,
        name = "Charmeleon",
        type1 = "FIRE",
        type2 = nil,
        baseHP = 58,
        baseAttack = 64,
        baseDefense = 58,
        baseSpeed = 80,
        catchRate = 45,
        evolutionLevel = 36,
        evolvesTo = "CHARIZARD",
        moves = {"Slash", "Flamethrower", "Fire Spin", "Scary Face"},
        habitat = "MOUNTAIN",
        rarity = "EVOLUTION"
    },
    CHARIZARD = {
        id = 3,
        name = "Charizard",
        type1 = "FIRE",
        type2 = "FLYING",
        baseHP = 78,
        baseAttack = 84,
        baseDefense = 78,
        baseSpeed = 100,
        catchRate = 45,
        evolutionLevel = nil,
        evolvesTo = nil,
        moves = {"Air Slash", "Dragon Claw", "Flare Blitz", "Heat Wave"},
        habitat = "MOUNTAIN",
        rarity = "EVOLUTION"
    },
    SQUIRTLE = {
        id = 4,
        name = "Squirtle",
        type1 = "WATER",
        type2 = nil,
        baseHP = 44,
        baseAttack = 48,
        baseDefense = 65,
        baseSpeed = 43,
        catchRate = 45,
        evolutionLevel = 16,
        evolvesTo = "WARTORTLE",
        moves = {"Tackle", "Water Gun", "Withdraw", "Bubble"},
        habitat = "WATER",
        rarity = "STARTER"
    },
    WARTORTLE = {
        id = 5,
        name = "Wartortle",
        type1 = "WATER",
        type2 = nil,
        baseHP = 59,
        baseAttack = 63,
        baseDefense = 80,
        baseSpeed = 58,
        catchRate = 45,
        evolutionLevel = 36,
        evolvesTo = "BLASTOISE",
        moves = {"Water Pulse", "Bite", "Rapid Spin", "Protect"},
        habitat = "WATER",
        rarity = "EVOLUTION"
    },
    BLASTOISE = {
        id = 6,
        name = "Blastoise",
        type1 = "WATER",
        type2 = nil,
        baseHP = 79,
        baseAttack = 83,
        baseDefense = 100,
        baseSpeed = 78,
        catchRate = 45,
        evolutionLevel = nil,
        evolvesTo = nil,
        moves = {"Hydro Pump", "Skull Bash", "Ice Beam", "Flash Cannon"},
        habitat = "WATER",
        rarity = "EVOLUTION"
    },
    BULBASAUR = {
        id = 7,
        name = "Bulbasaur",
        type1 = "GRASS",
        type2 = "POISON",
        baseHP = 45,
        baseAttack = 49,
        baseDefense = 49,
        baseSpeed = 45,
        catchRate = 45,
        evolutionLevel = 16,
        evolvesTo = "IVYSAUR",
        moves = {"Tackle", "Vine Whip", "Poison Powder", "Leech Seed"},
        habitat = "FOREST",
        rarity = "STARTER"
    },
    IVYSAUR = {
        id = 8,
        name = "Ivysaur",
        type1 = "GRASS",
        type2 = "POISON",
        baseHP = 60,
        baseAttack = 62,
        baseDefense = 63,
        baseSpeed = 60,
        catchRate = 45,
        evolutionLevel = 32,
        evolvesTo = "VENUSAUR",
        moves = {"Razor Leaf", "Sweet Scent", "Sleep Powder", "Take Down"},
        habitat = "FOREST",
        rarity = "EVOLUTION"
    },
    VENUSAUR = {
        id = 9,
        name = "Venusaur",
        type1 = "GRASS",
        type2 = "POISON",
        baseHP = 80,
        baseAttack = 82,
        baseDefense = 83,
        baseSpeed = 80,
        catchRate = 45,
        evolutionLevel = nil,
        evolvesTo = nil,
        moves = {"Solar Beam", "Sludge Bomb", "Earthquake", "Synthesis"},
        habitat = "FOREST",
        rarity = "EVOLUTION"
    },
    -- Common Wild Pokemon
    PIDGEY = {
        id = 10,
        name = "Pidgey",
        type1 = "NORMAL",
        type2 = "FLYING",
        baseHP = 40,
        baseAttack = 45,
        baseDefense = 40,
        baseSpeed = 56,
        catchRate = 255,
        evolutionLevel = 18,
        evolvesTo = "PIDGEOTTO",
        moves = {"Tackle", "Gust", "Quick Attack", "Sand Attack"},
        habitat = "FOREST",
        rarity = "COMMON"
    },
    RATTATA = {
        id = 11,
        name = "Rattata",
        type1 = "NORMAL",
        type2 = nil,
        baseHP = 30,
        baseAttack = 56,
        baseDefense = 35,
        baseSpeed = 72,
        catchRate = 255,
        evolutionLevel = 20,
        evolvesTo = "RATICATE",
        moves = {"Tackle", "Quick Attack", "Bite", "Hyper Fang"},
        habitat = "FOREST",
        rarity = "COMMON"
    },
    CATERPIE = {
        id = 12,
        name = "Caterpie",
        type1 = "BUG",
        type2 = nil,
        baseHP = 45,
        baseAttack = 30,
        baseDefense = 35,
        baseSpeed = 45,
        catchRate = 255,
        evolutionLevel = 7,
        evolvesTo = "METAPOD",
        moves = {"Tackle", "String Shot", "Bug Bite"},
        habitat = "FOREST",
        rarity = "COMMON"
    },
    PIKACHU = {
        id = 13,
        name = "Pikachu",
        type1 = "ELECTRIC",
        type2 = nil,
        baseHP = 35,
        baseAttack = 55,
        baseDefense = 40,
        baseSpeed = 90,
        catchRate = 190,
        evolutionLevel = nil, -- Needs Thunder Stone
        evolvesTo = "RAICHU",
        moves = {"Thunder Shock", "Quick Attack", "Thunder Wave", "Thunderbolt"},
        habitat = "FOREST",
        rarity = "UNCOMMON"
    },
    GEODUDE = {
        id = 14,
        name = "Geodude",
        type1 = "ROCK",
        type2 = "GROUND",
        baseHP = 40,
        baseAttack = 80,
        baseDefense = 100,
        baseSpeed = 20,
        catchRate = 255,
        evolutionLevel = 25,
        evolvesTo = "GRAVELER",
        moves = {"Tackle", "Rock Throw", "Magnitude", "Rock Slide"},
        habitat = "MOUNTAIN",
        rarity = "COMMON"
    },
    ZUBAT = {
        id = 15,
        name = "Zubat",
        type1 = "POISON",
        type2 = "FLYING",
        baseHP = 40,
        baseAttack = 45,
        baseDefense = 35,
        baseSpeed = 55,
        catchRate = 255,
        evolutionLevel = 22,
        evolvesTo = "GOLBAT",
        moves = {"Leech Life", "Supersonic", "Bite", "Wing Attack"},
        habitat = "CAVE",
        rarity = "COMMON"
    },
    MAGIKARP = {
        id = 16,
        name = "Magikarp",
        type1 = "WATER",
        type2 = nil,
        baseHP = 20,
        baseAttack = 10,
        baseDefense = 55,
        baseSpeed = 80,
        catchRate = 255,
        evolutionLevel = 20,
        evolvesTo = "GYARADOS",
        moves = {"Splash", "Tackle", "Flail"},
        habitat = "WATER",
        rarity = "COMMON"
    },
    GYARADOS = {
        id = 17,
        name = "Gyarados",
        type1 = "WATER",
        type2 = "FLYING",
        baseHP = 95,
        baseAttack = 125,
        baseDefense = 79,
        baseSpeed = 81,
        catchRate = 45,
        evolutionLevel = nil,
        evolvesTo = nil,
        moves = {"Bite", "Dragon Rage", "Hydro Pump", "Hyper Beam"},
        habitat = "WATER",
        rarity = "EVOLUTION"
    },
    -- Rare Pokemon
    DRATINI = {
        id = 18,
        name = "Dratini",
        type1 = "DRAGON",
        type2 = nil,
        baseHP = 41,
        baseAttack = 64,
        baseDefense = 45,
        baseSpeed = 50,
        catchRate = 45,
        evolutionLevel = 30,
        evolvesTo = "DRAGONAIR",
        moves = {"Wrap", "Thunder Wave", "Dragon Rage", "Slam"},
        habitat = "WATER",
        rarity = "RARE"
    },
    EEVEE = {
        id = 19,
        name = "Eevee",
        type1 = "NORMAL",
        type2 = nil,
        baseHP = 55,
        baseAttack = 55,
        baseDefense = 50,
        baseSpeed = 55,
        catchRate = 45,
        evolutionLevel = nil, -- Needs evolution stones
        evolvesTo = nil, -- Multiple evolutions
        moves = {"Tackle", "Quick Attack", "Bite", "Swift"},
        habitat = "FOREST",
        rarity = "RARE"
    },
    SNORLAX = {
        id = 20,
        name = "Snorlax",
        type1 = "NORMAL",
        type2 = nil,
        baseHP = 160,
        baseAttack = 110,
        baseDefense = 65,
        baseSpeed = 30,
        catchRate = 25,
        evolutionLevel = nil,
        evolvesTo = nil,
        moves = {"Tackle", "Rest", "Body Slam", "Hyper Beam"},
        habitat = "FOREST",
        rarity = "RARE"
    }
}

-- Helper function to get type effectiveness
function PokemonData:GetTypeEffectiveness(attackType, defenderType1, defenderType2)
    local multiplier = 1.0
    
    if self.TypeChart[attackType] and self.TypeChart[attackType][defenderType1] then
        multiplier = multiplier * self.TypeChart[attackType][defenderType1]
    end
    
    if defenderType2 and self.TypeChart[attackType] and self.TypeChart[attackType][defenderType2] then
        multiplier = multiplier * self.TypeChart[attackType][defenderType2]
    end
    
    return multiplier
end

-- Get Pokemon by ID
function PokemonData:GetPokemonByID(id)
    for name, data in pairs(self.Pokemon) do
        if data.id == id then
            return data
        end
    end
    return nil
end

-- Get Pokemon by name
function PokemonData:GetPokemonByName(name)
    return self.Pokemon[string.upper(name)]
end

-- Get random Pokemon by habitat
function PokemonData:GetRandomPokemonByHabitat(habitat, includeRare)
    local validPokemon = {}
    
    for name, data in pairs(self.Pokemon) do
        if data.habitat == habitat then
            if includeRare or (data.rarity ~= "RARE" and data.rarity ~= "STARTER") then
                table.insert(validPokemon, data)
            end
        end
    end
    
    if #validPokemon > 0 then
        return validPokemon[math.random(#validPokemon)]
    end
    
    return nil
end

return PokemonData