-- Pokemon Survival Island - Battle System
-- Handles Pokemon battles, moves, and combat mechanics

BattleSystem = {}
BattleSystem.__index = BattleSystem

local PokemonData = require("pokemon_data")

-- Battle states
local BATTLE_STATE = {
    INIT = "INIT",
    PLAYER_TURN = "PLAYER_TURN",
    ENEMY_TURN = "ENEMY_TURN",
    ANIMATION = "ANIMATION",
    VICTORY = "VICTORY",
    DEFEAT = "DEFEAT",
    CAPTURE = "CAPTURE",
    FLED = "FLED"
}

-- Move categories
local MOVE_CATEGORY = {
    PHYSICAL = "PHYSICAL",
    SPECIAL = "SPECIAL",
    STATUS = "STATUS"
}

-- Status conditions
local STATUS = {
    NONE = "NONE",
    BURN = "BURN",
    FREEZE = "FREEZE",
    PARALYSIS = "PARALYSIS",
    POISON = "POISON",
    SLEEP = "SLEEP",
    CONFUSION = "CONFUSION"
}

-- Move definitions
local MOVES = {
    -- Basic moves
    Tackle = {
        name = "Tackle",
        type = "NORMAL",
        category = MOVE_CATEGORY.PHYSICAL,
        power = 40,
        accuracy = 100,
        pp = 35,
        description = "A physical attack"
    },
    Scratch = {
        name = "Scratch",
        type = "NORMAL",
        category = MOVE_CATEGORY.PHYSICAL,
        power = 40,
        accuracy = 100,
        pp = 35,
        description = "Scratches with sharp claws"
    },
    
    -- Fire moves
    Ember = {
        name = "Ember",
        type = "FIRE",
        category = MOVE_CATEGORY.SPECIAL,
        power = 40,
        accuracy = 100,
        pp = 25,
        statusChance = 10,
        statusEffect = STATUS.BURN,
        description = "A weak fire attack that may burn"
    },
    Flamethrower = {
        name = "Flamethrower",
        type = "FIRE",
        category = MOVE_CATEGORY.SPECIAL,
        power = 90,
        accuracy = 100,
        pp = 15,
        statusChance = 10,
        statusEffect = STATUS.BURN,
        description = "A powerful fire blast"
    },
    
    -- Water moves
    ["Water Gun"] = {
        name = "Water Gun",
        type = "WATER",
        category = MOVE_CATEGORY.SPECIAL,
        power = 40,
        accuracy = 100,
        pp = 25,
        description = "Squirts water to attack"
    },
    ["Hydro Pump"] = {
        name = "Hydro Pump",
        type = "WATER",
        category = MOVE_CATEGORY.SPECIAL,
        power = 110,
        accuracy = 80,
        pp = 5,
        description = "A powerful water cannon"
    },
    
    -- Grass moves
    ["Vine Whip"] = {
        name = "Vine Whip",
        type = "GRASS",
        category = MOVE_CATEGORY.PHYSICAL,
        power = 45,
        accuracy = 100,
        pp = 25,
        description = "Strikes with slender vines"
    },
    ["Solar Beam"] = {
        name = "Solar Beam",
        type = "GRASS",
        category = MOVE_CATEGORY.SPECIAL,
        power = 120,
        accuracy = 100,
        pp = 10,
        chargeTime = 1,
        description = "Absorbs light, then attacks"
    },
    
    -- Electric moves
    ["Thunder Shock"] = {
        name = "Thunder Shock",
        type = "ELECTRIC",
        category = MOVE_CATEGORY.SPECIAL,
        power = 40,
        accuracy = 100,
        pp = 30,
        statusChance = 10,
        statusEffect = STATUS.PARALYSIS,
        description = "An electric shock that may paralyze"
    },
    Thunderbolt = {
        name = "Thunderbolt",
        type = "ELECTRIC",
        category = MOVE_CATEGORY.SPECIAL,
        power = 90,
        accuracy = 100,
        pp = 15,
        statusChance = 10,
        statusEffect = STATUS.PARALYSIS,
        description = "A strong electric blast"
    },
    
    -- Status moves
    ["Sleep Powder"] = {
        name = "Sleep Powder",
        type = "GRASS",
        category = MOVE_CATEGORY.STATUS,
        power = 0,
        accuracy = 75,
        pp = 15,
        statusEffect = STATUS.SLEEP,
        description = "Puts the foe to sleep"
    },
    ["Poison Powder"] = {
        name = "Poison Powder",
        type = "POISON",
        category = MOVE_CATEGORY.STATUS,
        power = 0,
        accuracy = 75,
        pp = 35,
        statusEffect = STATUS.POISON,
        description = "Poisons the foe"
    },
    ["Thunder Wave"] = {
        name = "Thunder Wave",
        type = "ELECTRIC",
        category = MOVE_CATEGORY.STATUS,
        power = 0,
        accuracy = 90,
        pp = 20,
        statusEffect = STATUS.PARALYSIS,
        description = "Paralyzes the foe"
    }
}

-- Create a new battle instance
function BattleSystem:new(playerPokemon, enemyPokemon, isWild)
    local self = setmetatable({}, BattleSystem)
    
    self.playerPokemon = playerPokemon
    self.enemyPokemon = enemyPokemon
    self.isWildBattle = isWild or true
    self.state = BATTLE_STATE.INIT
    self.turn = 1
    self.battleLog = {}
    
    -- Initialize Pokemon battle stats
    self:InitializePokemon(playerPokemon)
    self:InitializePokemon(enemyPokemon)
    
    return self
end

-- Initialize Pokemon for battle
function BattleSystem:InitializePokemon(pokemon)
    -- Calculate actual stats based on level
    local level = pokemon.level or 5
    
    pokemon.maxHP = math.floor((pokemon.baseHP * 2 * level) / 100) + level + 10
    pokemon.currentHP = pokemon.currentHP or pokemon.maxHP
    pokemon.attack = math.floor((pokemon.baseAttack * 2 * level) / 100) + 5
    pokemon.defense = math.floor((pokemon.baseDefense * 2 * level) / 100) + 5
    pokemon.speed = math.floor((pokemon.baseSpeed * 2 * level) / 100) + 5
    
    -- Initialize battle-specific stats
    pokemon.status = STATUS.NONE
    pokemon.statusTurns = 0
    pokemon.confused = false
    pokemon.confusedTurns = 0
    pokemon.flinched = false
    
    -- Stat stages (for stat modifications during battle)
    pokemon.stages = {
        attack = 0,
        defense = 0,
        speed = 0,
        accuracy = 0,
        evasion = 0
    }
    
    -- Initialize PP for moves
    pokemon.movePP = {}
    for _, moveName in ipairs(pokemon.moves) do
        if MOVES[moveName] then
            pokemon.movePP[moveName] = MOVES[moveName].pp
        end
    end
end

-- Start the battle
function BattleSystem:StartBattle()
    self.state = BATTLE_STATE.INIT
    self:AddToLog("A wild " .. self.enemyPokemon.name .. " appeared!")
    self:AddToLog("Go, " .. self.playerPokemon.name .. "!")
    
    -- Determine who goes first based on speed
    if self.playerPokemon.speed >= self.enemyPokemon.speed then
        self.state = BATTLE_STATE.PLAYER_TURN
    else
        self.state = BATTLE_STATE.ENEMY_TURN
        self:ExecuteEnemyTurn()
    end
end

-- Execute player's chosen action
function BattleSystem:PlayerAction(action, data)
    if self.state ~= BATTLE_STATE.PLAYER_TURN then
        return false, "Not player's turn"
    end
    
    if action == "FIGHT" then
        return self:PlayerUseMove(data.move)
    elseif action == "ITEM" then
        return self:PlayerUseItem(data.item)
    elseif action == "POKEMON" then
        return self:PlayerSwitchPokemon(data.pokemon)
    elseif action == "RUN" then
        return self:PlayerAttemptFlee()
    end
    
    return false, "Invalid action"
end

-- Player uses a move
function BattleSystem:PlayerUseMove(moveName)
    local move = MOVES[moveName]
    if not move then
        return false, "Invalid move"
    end
    
    -- Check PP
    if self.playerPokemon.movePP[moveName] <= 0 then
        return false, "No PP left for this move"
    end
    
    -- Check if Pokemon can move (status effects)
    local canMove, message = self:CheckCanMove(self.playerPokemon)
    if not canMove then
        self:AddToLog(message)
        self:EndTurn()
        return true, message
    end
    
    -- Use PP
    self.playerPokemon.movePP[moveName] = self.playerPokemon.movePP[moveName] - 1
    
    -- Execute the move
    self:ExecuteMove(self.playerPokemon, self.enemyPokemon, move)
    
    -- Check if enemy fainted
    if self.enemyPokemon.currentHP <= 0 then
        self:OnPokemonFaint(self.enemyPokemon, false)
    else
        self:EndTurn()
    end
    
    return true, "Move executed"
end

-- Execute a move
function BattleSystem:ExecuteMove(attacker, defender, move)
    self:AddToLog(attacker.name .. " used " .. move.name .. "!")
    
    -- Check accuracy
    if not self:CheckAccuracy(move, attacker, defender) then
        self:AddToLog("The attack missed!")
        return
    end
    
    if move.category == MOVE_CATEGORY.STATUS then
        -- Status move
        self:ApplyStatusMove(move, defender)
    else
        -- Damage move
        local damage = self:CalculateDamage(attacker, defender, move)
        self:DealDamage(defender, damage)
        
        -- Check for status effect
        if move.statusEffect and math.random(100) <= (move.statusChance or 0) then
            self:ApplyStatus(defender, move.statusEffect)
        end
    end
end

-- Calculate damage
function BattleSystem:CalculateDamage(attacker, defender, move)
    -- Get type effectiveness
    local effectiveness = PokemonData:GetTypeEffectiveness(
        move.type,
        defender.type1,
        defender.type2
    )
    
    -- Get attack and defense stats
    local attackStat = move.category == MOVE_CATEGORY.PHYSICAL and attacker.attack or attacker.attack
    local defenseStat = move.category == MOVE_CATEGORY.PHYSICAL and defender.defense or defender.defense
    
    -- Apply stat stages
    attackStat = self:ApplyStatStage(attackStat, attacker.stages.attack)
    defenseStat = self:ApplyStatStage(defenseStat, defender.stages.defense)
    
    -- Calculate base damage
    local level = attacker.level or 5
    local baseDamage = (((2 * level + 10) / 250) * (attackStat / defenseStat) * move.power + 2)
    
    -- Apply modifiers
    local damage = baseDamage
    
    -- STAB (Same Type Attack Bonus)
    if move.type == attacker.type1 or move.type == attacker.type2 then
        damage = damage * 1.5
    end
    
    -- Type effectiveness
    damage = damage * effectiveness
    
    -- Random factor (85-100%)
    damage = damage * (math.random(85, 100) / 100)
    
    -- Critical hit (6.25% chance)
    if math.random(100) <= 6.25 then
        damage = damage * 1.5
        self:AddToLog("Critical hit!")
    end
    
    -- Type effectiveness message
    if effectiveness > 1 then
        self:AddToLog("It's super effective!")
    elseif effectiveness < 1 and effectiveness > 0 then
        self:AddToLog("It's not very effective...")
    elseif effectiveness == 0 then
        self:AddToLog("It has no effect!")
    end
    
    return math.floor(damage)
end

-- Deal damage to a Pokemon
function BattleSystem:DealDamage(pokemon, damage)
    pokemon.currentHP = math.max(0, pokemon.currentHP - damage)
    self:AddToLog(pokemon.name .. " took " .. damage .. " damage!")
end

-- Check if a Pokemon can move
function BattleSystem:CheckCanMove(pokemon)
    -- Check status conditions
    if pokemon.status == STATUS.SLEEP then
        pokemon.statusTurns = pokemon.statusTurns - 1
        if pokemon.statusTurns <= 0 then
            pokemon.status = STATUS.NONE
            self:AddToLog(pokemon.name .. " woke up!")
            return true
        end
        return false, pokemon.name .. " is fast asleep!"
    elseif pokemon.status == STATUS.FREEZE then
        if math.random(100) <= 20 then
            pokemon.status = STATUS.NONE
            self:AddToLog(pokemon.name .. " thawed out!")
            return true
        end
        return false, pokemon.name .. " is frozen solid!"
    elseif pokemon.status == STATUS.PARALYSIS then
        if math.random(100) <= 25 then
            return false, pokemon.name .. " is paralyzed! It can't move!"
        end
    end
    
    -- Check confusion
    if pokemon.confused then
        pokemon.confusedTurns = pokemon.confusedTurns - 1
        if pokemon.confusedTurns <= 0 then
            pokemon.confused = false
            self:AddToLog(pokemon.name .. " snapped out of confusion!")
        else
            if math.random(100) <= 33 then
                local confusionDamage = math.floor(pokemon.maxHP / 8)
                self:DealDamage(pokemon, confusionDamage)
                return false, pokemon.name .. " hurt itself in confusion!"
            end
        end
    end
    
    return true
end

-- Check move accuracy
function BattleSystem:CheckAccuracy(move, attacker, defender)
    local accuracy = move.accuracy or 100
    
    -- Apply accuracy/evasion stages
    accuracy = accuracy * self:GetAccuracyMultiplier(attacker.stages.accuracy - defender.stages.evasion)
    
    return math.random(100) <= accuracy
end

-- Apply status condition
function BattleSystem:ApplyStatus(pokemon, status)
    if pokemon.status ~= STATUS.NONE then
        self:AddToLog(pokemon.name .. " is already affected by a status condition!")
        return false
    end
    
    pokemon.status = status
    
    if status == STATUS.SLEEP then
        pokemon.statusTurns = math.random(1, 3)
        self:AddToLog(pokemon.name .. " fell asleep!")
    elseif status == STATUS.BURN then
        self:AddToLog(pokemon.name .. " was burned!")
    elseif status == STATUS.FREEZE then
        self:AddToLog(pokemon.name .. " was frozen!")
    elseif status == STATUS.PARALYSIS then
        self:AddToLog(pokemon.name .. " was paralyzed!")
    elseif status == STATUS.POISON then
        self:AddToLog(pokemon.name .. " was poisoned!")
    end
    
    return true
end

-- Player attempts to catch Pokemon
function BattleSystem:PlayerUseItem(item)
    if item.type == "POKEBALL" then
        if not self.isWildBattle then
            self:AddToLog("You can't catch a trainer's Pokemon!")
            return false
        end
        
        local catchRate = self:CalculateCatchRate(item)
        
        self:AddToLog("You threw a " .. item.name .. "!")
        
        -- Shake animation (simplified)
        for i = 1, 3 do
            if math.random(100) > catchRate then
                self:AddToLog("The Pokemon broke free!")
                self:EndTurn()
                return true
            end
        end
        
        -- Caught!
        self:AddToLog("Gotcha! " .. self.enemyPokemon.name .. " was caught!")
        self.state = BATTLE_STATE.CAPTURE
        return true
    elseif item.type == "POTION" then
        local healAmount = item.healAmount or 20
        self.playerPokemon.currentHP = math.min(
            self.playerPokemon.maxHP,
            self.playerPokemon.currentHP + healAmount
        )
        self:AddToLog(self.playerPokemon.name .. " recovered " .. healAmount .. " HP!")
        self:EndTurn()
        return true
    end
    
    return false
end

-- Calculate catch rate
function BattleSystem:CalculateCatchRate(pokeball)
    local ballModifier = pokeball.catchModifier or 1
    local hpModifier = (3 * self.enemyPokemon.maxHP - 2 * self.enemyPokemon.currentHP) / (3 * self.enemyPokemon.maxHP)
    local statusModifier = 1
    
    if self.enemyPokemon.status == STATUS.SLEEP or self.enemyPokemon.status == STATUS.FREEZE then
        statusModifier = 2
    elseif self.enemyPokemon.status ~= STATUS.NONE then
        statusModifier = 1.5
    end
    
    local catchRate = self.enemyPokemon.catchRate or 45
    local finalRate = ((hpModifier * ballModifier * statusModifier * catchRate) / 255) * 100
    
    return math.min(100, finalRate)
end

-- Player attempts to flee
function BattleSystem:PlayerAttemptFlee()
    if not self.isWildBattle then
        self:AddToLog("You can't run from a trainer battle!")
        return false
    end
    
    local escapeChance = (self.playerPokemon.speed / self.enemyPokemon.speed) * 100
    
    if math.random(100) <= escapeChance then
        self:AddToLog("Got away safely!")
        self.state = BATTLE_STATE.FLED
        return true
    else
        self:AddToLog("Can't escape!")
        self:EndTurn()
        return true
    end
end

-- Execute enemy turn (AI)
function BattleSystem:ExecuteEnemyTurn()
    if self.state ~= BATTLE_STATE.ENEMY_TURN then
        return
    end
    
    -- Simple AI: Choose a random available move
    local availableMoves = {}
    for _, moveName in ipairs(self.enemyPokemon.moves) do
        if self.enemyPokemon.movePP[moveName] > 0 then
            table.insert(availableMoves, moveName)
        end
    end
    
    if #availableMoves == 0 then
        self:AddToLog(self.enemyPokemon.name .. " has no moves left!")
        self:EndTurn()
        return
    end
    
    -- Check if Pokemon can move
    local canMove, message = self:CheckCanMove(self.enemyPokemon)
    if not canMove then
        self:AddToLog(message)
        self:EndTurn()
        return
    end
    
    -- Choose and execute move
    local chosenMove = availableMoves[math.random(#availableMoves)]
    local move = MOVES[chosenMove]
    
    self.enemyPokemon.movePP[chosenMove] = self.enemyPokemon.movePP[chosenMove] - 1
    self:ExecuteMove(self.enemyPokemon, self.playerPokemon, move)
    
    -- Check if player Pokemon fainted
    if self.playerPokemon.currentHP <= 0 then
        self:OnPokemonFaint(self.playerPokemon, true)
    else
        self:EndTurn()
    end
end

-- Handle Pokemon fainting
function BattleSystem:OnPokemonFaint(pokemon, isPlayer)
    self:AddToLog(pokemon.name .. " fainted!")
    
    if isPlayer then
        self.state = BATTLE_STATE.DEFEAT
        -- Check if player has more Pokemon
    else
        self.state = BATTLE_STATE.VICTORY
        -- Award experience and items
        self:AwardExperience()
    end
end

-- Award experience points
function BattleSystem:AwardExperience()
    local baseExp = self.enemyPokemon.baseExp or 100
    local level = self.enemyPokemon.level or 5
    local expGained = math.floor((baseExp * level) / 7)
    
    self:AddToLog(self.playerPokemon.name .. " gained " .. expGained .. " experience points!")
    
    -- Check for level up
    self.playerPokemon.exp = (self.playerPokemon.exp or 0) + expGained
    local expNeeded = self:CalculateExpNeeded(self.playerPokemon.level + 1)
    
    if self.playerPokemon.exp >= expNeeded then
        self:LevelUp(self.playerPokemon)
    end
end

-- Level up Pokemon
function BattleSystem:LevelUp(pokemon)
    pokemon.level = pokemon.level + 1
    self:AddToLog(pokemon.name .. " grew to level " .. pokemon.level .. "!")
    
    -- Recalculate stats
    self:InitializePokemon(pokemon)
    
    -- Check for evolution
    if pokemon.evolutionLevel and pokemon.level >= pokemon.evolutionLevel then
        self:AddToLog(pokemon.name .. " is evolving!")
        -- Trigger evolution
    end
end

-- Calculate experience needed for level
function BattleSystem:CalculateExpNeeded(level)
    return level * level * level -- Cubic growth
end

-- End current turn
function BattleSystem:EndTurn()
    -- Apply end-of-turn effects
    self:ApplyEndOfTurnEffects(self.playerPokemon)
    self:ApplyEndOfTurnEffects(self.enemyPokemon)
    
    -- Switch turns
    if self.state == BATTLE_STATE.PLAYER_TURN then
        self.state = BATTLE_STATE.ENEMY_TURN
        self:ExecuteEnemyTurn()
    else
        self.state = BATTLE_STATE.PLAYER_TURN
    end
    
    self.turn = self.turn + 1
end

-- Apply end-of-turn effects
function BattleSystem:ApplyEndOfTurnEffects(pokemon)
    if pokemon.currentHP <= 0 then
        return
    end
    
    -- Burn damage
    if pokemon.status == STATUS.BURN then
        local damage = math.floor(pokemon.maxHP / 16)
        self:DealDamage(pokemon, damage)
        self:AddToLog(pokemon.name .. " is hurt by its burn!")
    end
    
    -- Poison damage
    if pokemon.status == STATUS.POISON then
        local damage = math.floor(pokemon.maxHP / 8)
        self:DealDamage(pokemon, damage)
        self:AddToLog(pokemon.name .. " is hurt by poison!")
    end
end

-- Apply stat stage multiplier
function BattleSystem:ApplyStatStage(baseStat, stage)
    local multiplier = 1
    
    if stage > 0 then
        multiplier = (2 + stage) / 2
    elseif stage < 0 then
        multiplier = 2 / (2 - stage)
    end
    
    return math.floor(baseStat * multiplier)
end

-- Get accuracy multiplier from stages
function BattleSystem:GetAccuracyMultiplier(stage)
    local multipliers = {
        [-6] = 0.33,
        [-5] = 0.36,
        [-4] = 0.43,
        [-3] = 0.5,
        [-2] = 0.6,
        [-1] = 0.75,
        [0] = 1,
        [1] = 1.33,
        [2] = 1.66,
        [3] = 2,
        [4] = 2.5,
        [5] = 2.66,
        [6] = 3
    }
    
    return multipliers[math.max(-6, math.min(6, stage))] or 1
end

-- Add message to battle log
function BattleSystem:AddToLog(message)
    table.insert(self.battleLog, {
        turn = self.turn,
        message = message,
        timestamp = os.time()
    })
    
    -- In WC3, this would display the message
    print("[Battle] " .. message)
end

-- Get battle status for UI
function BattleSystem:GetBattleStatus()
    return {
        state = self.state,
        turn = self.turn,
        playerPokemon = {
            name = self.playerPokemon.name,
            level = self.playerPokemon.level,
            currentHP = self.playerPokemon.currentHP,
            maxHP = self.playerPokemon.maxHP,
            status = self.playerPokemon.status
        },
        enemyPokemon = {
            name = self.enemyPokemon.name,
            level = self.enemyPokemon.level,
            currentHP = self.enemyPokemon.currentHP,
            maxHP = self.enemyPokemon.maxHP,
            status = self.enemyPokemon.status
        },
        canCatch = self.isWildBattle,
        battleLog = self.battleLog
    }
end

return BattleSystem