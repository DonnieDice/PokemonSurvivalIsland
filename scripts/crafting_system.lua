-- Pokemon Survival Island - Crafting & Inventory System
-- Manages items, crafting recipes, and player inventory

CraftingSystem = {}
CraftingSystem.__index = CraftingSystem

-- Item categories
local ITEM_CATEGORY = {
    RESOURCE = "RESOURCE",
    FOOD = "FOOD",
    TOOL = "TOOL",
    POKEBALL = "POKEBALL",
    POTION = "POTION",
    BUILDING = "BUILDING",
    EQUIPMENT = "EQUIPMENT",
    KEY_ITEM = "KEY_ITEM"
}

-- Item definitions
local ITEMS = {
    -- Resources
    WOOD = {
        id = 1,
        name = "Wood",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Basic building material from trees"
    },
    STONE = {
        id = 2,
        name = "Stone",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Sturdy material from rocks"
    },
    FIBER = {
        id = 3,
        name = "Plant Fiber",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Fibrous material from plants"
    },
    APRICORN_RED = {
        id = 4,
        name = "Red Apricorn",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Used to craft Pokeballs"
    },
    APRICORN_BLUE = {
        id = 5,
        name = "Blue Apricorn",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Used to craft Great Balls"
    },
    APRICORN_BLACK = {
        id = 6,
        name = "Black Apricorn",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 99,
        description = "Used to craft Ultra Balls"
    },
    METAL_SCRAP = {
        id = 7,
        name = "Metal Scrap",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 50,
        description = "Salvaged metal pieces"
    },
    LEATHER = {
        id = 8,
        name = "Leather",
        category = ITEM_CATEGORY.RESOURCE,
        stackSize = 50,
        description = "Tanned hide from Pokemon"
    },
    
    -- Food
    BERRY = {
        id = 10,
        name = "Berry",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 99,
        hungerRestore = 10,
        healthRestore = 5,
        description = "A common edible berry"
    },
    ORAN_BERRY = {
        id = 11,
        name = "Oran Berry",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 99,
        hungerRestore = 15,
        healthRestore = 10,
        description = "Restores a Pokemon's HP"
    },
    COOKED_MEAT = {
        id = 12,
        name = "Cooked Meat",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 20,
        hungerRestore = 40,
        healthRestore = 15,
        energyRestore = 10,
        description = "Nutritious cooked meat"
    },
    RAW_MEAT = {
        id = 13,
        name = "Raw Meat",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 20,
        hungerRestore = 15,
        healthRestore = -5,
        description = "Uncooked meat, better cook it"
    },
    FRESH_WATER = {
        id = 14,
        name = "Fresh Water",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 10,
        thirstRestore = 50,
        description = "Clean drinking water"
    },
    COOKED_FISH = {
        id = 15,
        name = "Cooked Fish",
        category = ITEM_CATEGORY.FOOD,
        stackSize = 20,
        hungerRestore = 30,
        healthRestore = 10,
        description = "Grilled fish"
    },
    
    -- Tools
    STONE_AXE = {
        id = 20,
        name = "Stone Axe",
        category = ITEM_CATEGORY.TOOL,
        stackSize = 1,
        durability = 50,
        toolType = "AXE",
        efficiency = 1,
        description = "Basic tool for chopping wood"
    },
    STONE_PICKAXE = {
        id = 21,
        name = "Stone Pickaxe",
        category = ITEM_CATEGORY.TOOL,
        stackSize = 1,
        durability = 50,
        toolType = "PICKAXE",
        efficiency = 1,
        description = "Basic tool for mining stone"
    },
    FISHING_ROD = {
        id = 22,
        name = "Fishing Rod",
        category = ITEM_CATEGORY.TOOL,
        stackSize = 1,
        durability = 100,
        toolType = "FISHING",
        efficiency = 1,
        description = "Used to catch water Pokemon and fish"
    },
    IRON_AXE = {
        id = 23,
        name = "Iron Axe",
        category = ITEM_CATEGORY.TOOL,
        stackSize = 1,
        durability = 150,
        toolType = "AXE",
        efficiency = 2,
        description = "Improved tool for chopping wood"
    },
    IRON_PICKAXE = {
        id = 24,
        name = "Iron Pickaxe",
        category = ITEM_CATEGORY.TOOL,
        stackSize = 1,
        durability = 150,
        toolType = "PICKAXE",
        efficiency = 2,
        description = "Improved tool for mining"
    },
    
    -- Pokeballs
    POKEBALL = {
        id = 30,
        name = "Pokeball",
        category = ITEM_CATEGORY.POKEBALL,
        stackSize = 99,
        catchModifier = 1,
        description = "Basic ball for catching Pokemon"
    },
    GREAT_BALL = {
        id = 31,
        name = "Great Ball",
        category = ITEM_CATEGORY.POKEBALL,
        stackSize = 99,
        catchModifier = 1.5,
        description = "Better than a regular Pokeball"
    },
    ULTRA_BALL = {
        id = 32,
        name = "Ultra Ball",
        category = ITEM_CATEGORY.POKEBALL,
        stackSize = 99,
        catchModifier = 2,
        description = "High-performance Pokeball"
    },
    
    -- Potions
    POTION = {
        id = 40,
        name = "Potion",
        category = ITEM_CATEGORY.POTION,
        stackSize = 99,
        healAmount = 20,
        description = "Restores 20 HP to a Pokemon"
    },
    SUPER_POTION = {
        id = 41,
        name = "Super Potion",
        category = ITEM_CATEGORY.POTION,
        stackSize = 99,
        healAmount = 50,
        description = "Restores 50 HP to a Pokemon"
    },
    HYPER_POTION = {
        id = 42,
        name = "Hyper Potion",
        category = ITEM_CATEGORY.POTION,
        stackSize = 99,
        healAmount = 120,
        description = "Restores 120 HP to a Pokemon"
    },
    ANTIDOTE = {
        id = 43,
        name = "Antidote",
        category = ITEM_CATEGORY.POTION,
        stackSize = 99,
        curesStatus = "POISON",
        description = "Cures poison"
    },
    
    -- Building materials
    WOODEN_WALL = {
        id = 50,
        name = "Wooden Wall",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 99,
        placeableType = "WALL",
        description = "Basic wooden wall for shelter"
    },
    WOODEN_DOOR = {
        id = 51,
        name = "Wooden Door",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 99,
        placeableType = "DOOR",
        description = "Entrance for your shelter"
    },
    CAMPFIRE = {
        id = 52,
        name = "Campfire",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 5,
        placeableType = "CAMPFIRE",
        description = "Provides warmth and cooking"
    },
    CHEST = {
        id = 53,
        name = "Storage Chest",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 10,
        placeableType = "STORAGE",
        storageSlots = 20,
        description = "Store your items"
    },
    BED = {
        id = 54,
        name = "Bed",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 5,
        placeableType = "BED",
        description = "Rest to restore energy"
    },
    WORKBENCH = {
        id = 55,
        name = "Workbench",
        category = ITEM_CATEGORY.BUILDING,
        stackSize = 5,
        placeableType = "CRAFTING",
        description = "Unlocks advanced crafting recipes"
    }
}

-- Crafting recipes
local RECIPES = {
    -- Basic tools
    {
        result = "STONE_AXE",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 2},
            {item = "STONE", count = 3},
            {item = "FIBER", count = 1}
        },
        craftingStation = nil, -- Can craft anywhere
        unlocked = true
    },
    {
        result = "STONE_PICKAXE",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 2},
            {item = "STONE", count = 3},
            {item = "FIBER", count = 1}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "FISHING_ROD",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 3},
            {item = "FIBER", count = 5}
        },
        craftingStation = nil,
        unlocked = true
    },
    
    -- Pokeballs
    {
        result = "POKEBALL",
        resultCount = 1,
        ingredients = {
            {item = "APRICORN_RED", count = 1},
            {item = "STONE", count = 1}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "GREAT_BALL",
        resultCount = 1,
        ingredients = {
            {item = "APRICORN_BLUE", count = 1},
            {item = "METAL_SCRAP", count = 1}
        },
        craftingStation = "WORKBENCH",
        unlocked = false
    },
    {
        result = "ULTRA_BALL",
        resultCount = 1,
        ingredients = {
            {item = "APRICORN_BLACK", count = 1},
            {item = "METAL_SCRAP", count = 2}
        },
        craftingStation = "WORKBENCH",
        unlocked = false
    },
    
    -- Potions
    {
        result = "POTION",
        resultCount = 1,
        ingredients = {
            {item = "ORAN_BERRY", count = 2},
            {item = "FRESH_WATER", count = 1}
        },
        craftingStation = nil,
        unlocked = true
    },
    
    -- Building
    {
        result = "WOODEN_WALL",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 5}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "WOODEN_DOOR",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 6},
            {item = "FIBER", count = 2}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "CAMPFIRE",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 5},
            {item = "STONE", count = 5}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "CHEST",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 8},
            {item = "METAL_SCRAP", count = 1}
        },
        craftingStation = nil,
        unlocked = true
    },
    {
        result = "BED",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 6},
            {item = "FIBER", count = 10},
            {item = "LEATHER", count = 2}
        },
        craftingStation = "WORKBENCH",
        unlocked = false
    },
    {
        result = "WORKBENCH",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 10},
            {item = "STONE", count = 4}
        },
        craftingStation = nil,
        unlocked = true
    },
    
    -- Advanced tools
    {
        result = "IRON_AXE",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 2},
            {item = "METAL_SCRAP", count = 3},
            {item = "LEATHER", count = 1}
        },
        craftingStation = "WORKBENCH",
        unlocked = false
    },
    {
        result = "IRON_PICKAXE",
        resultCount = 1,
        ingredients = {
            {item = "WOOD", count = 2},
            {item = "METAL_SCRAP", count = 3},
            {item = "LEATHER", count = 1}
        },
        craftingStation = "WORKBENCH",
        unlocked = false
    }
}

-- Create new crafting system
function CraftingSystem:new(playerId)
    local self = setmetatable({}, CraftingSystem)
    
    self.playerId = playerId
    self.inventory = {}
    self.maxSlots = 30
    self.unlockedRecipes = {}
    self.nearbyStations = {}
    
    -- Initialize starting items
    self:AddItem("BERRY", 5)
    self:AddItem("FRESH_WATER", 2)
    
    -- Unlock basic recipes
    for i, recipe in ipairs(RECIPES) do
        if recipe.unlocked then
            self.unlockedRecipes[i] = true
        end
    end
    
    return self
end

-- Add item to inventory
function CraftingSystem:AddItem(itemName, count)
    count = count or 1
    local item = ITEMS[itemName]
    
    if not item then
        return false, "Invalid item"
    end
    
    -- Find existing stack or empty slot
    local added = 0
    
    -- First, try to add to existing stacks
    for i, slot in ipairs(self.inventory) do
        if slot.itemName == itemName and slot.count < item.stackSize then
            local spaceInStack = item.stackSize - slot.count
            local toAdd = math.min(spaceInStack, count - added)
            slot.count = slot.count + toAdd
            added = added + toAdd
            
            if added >= count then
                return true, "Added " .. count .. " " .. item.name
            end
        end
    end
    
    -- Then create new stacks
    while added < count and #self.inventory < self.maxSlots do
        local toAdd = math.min(item.stackSize, count - added)
        table.insert(self.inventory, {
            itemName = itemName,
            count = toAdd,
            durability = item.durability
        })
        added = added + toAdd
    end
    
    if added < count then
        return false, "Inventory full! Only added " .. added .. " items"
    end
    
    return true, "Added " .. count .. " " .. item.name
end

-- Remove item from inventory
function CraftingSystem:RemoveItem(itemName, count)
    count = count or 1
    local removed = 0
    
    for i = #self.inventory, 1, -1 do
        local slot = self.inventory[i]
        if slot.itemName == itemName then
            if slot.count <= count - removed then
                removed = removed + slot.count
                table.remove(self.inventory, i)
            else
                slot.count = slot.count - (count - removed)
                removed = count
            end
            
            if removed >= count then
                return true
            end
        end
    end
    
    return false, "Not enough items"
end

-- Check if player has items
function CraftingSystem:HasItems(itemName, count)
    count = count or 1
    local total = 0
    
    for _, slot in ipairs(self.inventory) do
        if slot.itemName == itemName then
            total = total + slot.count
            if total >= count then
                return true
            end
        end
    end
    
    return false
end

-- Get item count
function CraftingSystem:GetItemCount(itemName)
    local total = 0
    
    for _, slot in ipairs(self.inventory) do
        if slot.itemName == itemName then
            total = total + slot.count
        end
    end
    
    return total
end

-- Craft an item
function CraftingSystem:CraftItem(recipeIndex)
    local recipe = RECIPES[recipeIndex]
    
    if not recipe then
        return false, "Invalid recipe"
    end
    
    -- Check if recipe is unlocked
    if not recipe.unlocked and not self.unlockedRecipes[recipeIndex] then
        return false, "Recipe not unlocked"
    end
    
    -- Check crafting station requirement
    if recipe.craftingStation and not self.nearbyStations[recipe.craftingStation] then
        return false, "Requires " .. recipe.craftingStation
    end
    
    -- Check ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        if not self:HasItems(ingredient.item, ingredient.count) then
            local item = ITEMS[ingredient.item]
            return false, "Need " .. ingredient.count .. " " .. item.name
        end
    end
    
    -- Remove ingredients
    for _, ingredient in ipairs(recipe.ingredients) do
        self:RemoveItem(ingredient.item, ingredient.count)
    end
    
    -- Add crafted item
    self:AddItem(recipe.result, recipe.resultCount)
    
    local resultItem = ITEMS[recipe.result]
    return true, "Crafted " .. recipe.resultCount .. " " .. resultItem.name
end

-- Get available recipes
function CraftingSystem:GetAvailableRecipes()
    local available = {}
    
    for i, recipe in ipairs(RECIPES) do
        if recipe.unlocked or self.unlockedRecipes[i] then
            -- Check if player has ingredients
            local canCraft = true
            local missing = {}
            
            for _, ingredient in ipairs(recipe.ingredients) do
                if not self:HasItems(ingredient.item, ingredient.count) then
                    canCraft = false
                    table.insert(missing, {
                        item = ITEMS[ingredient.item].name,
                        needed = ingredient.count,
                        have = self:GetItemCount(ingredient.item)
                    })
                end
            end
            
            -- Check crafting station
            local stationAvailable = true
            if recipe.craftingStation then
                stationAvailable = self.nearbyStations[recipe.craftingStation] ~= nil
            end
            
            table.insert(available, {
                index = i,
                recipe = recipe,
                canCraft = canCraft and stationAvailable,
                missing = missing,
                needsStation = recipe.craftingStation and not stationAvailable
            })
        end
    end
    
    return available
end

-- Unlock a recipe
function CraftingSystem:UnlockRecipe(recipeIndex)
    self.unlockedRecipes[recipeIndex] = true
    local recipe = RECIPES[recipeIndex]
    local item = ITEMS[recipe.result]
    return "Unlocked recipe: " .. item.name
end

-- Set nearby crafting station
function CraftingSystem:SetNearbyStation(stationType, isNearby)
    if isNearby then
        self.nearbyStations[stationType] = true
    else
        self.nearbyStations[stationType] = nil
    end
end

-- Use an item
function CraftingSystem:UseItem(itemName, target)
    local item = ITEMS[itemName]
    
    if not item then
        return false, "Invalid item"
    end
    
    if not self:HasItems(itemName, 1) then
        return false, "Don't have this item"
    end
    
    -- Handle different item types
    if item.category == ITEM_CATEGORY.FOOD then
        -- Consume food
        self:RemoveItem(itemName, 1)
        return true, {
            type = "CONSUME",
            hungerRestore = item.hungerRestore,
            thirstRestore = item.thirstRestore,
            healthRestore = item.healthRestore,
            energyRestore = item.energyRestore
        }
    elseif item.category == ITEM_CATEGORY.TOOL then
        -- Equip tool
        return true, {
            type = "EQUIP",
            toolType = item.toolType,
            efficiency = item.efficiency
        }
    elseif item.category == ITEM_CATEGORY.POKEBALL then
        -- Use in battle
        return true, {
            type = "POKEBALL",
            item = item
        }
    elseif item.category == ITEM_CATEGORY.POTION then
        -- Use on Pokemon
        return true, {
            type = "POTION",
            healAmount = item.healAmount,
            curesStatus = item.curesStatus
        }
    elseif item.category == ITEM_CATEGORY.BUILDING then
        -- Place building
        return true, {
            type = "PLACE",
            placeableType = item.placeableType,
            item = item
        }
    end
    
    return false, "Can't use this item"
end

-- Get inventory display
function CraftingSystem:GetInventoryDisplay()
    local display = {}
    
    for i, slot in ipairs(self.inventory) do
        local item = ITEMS[slot.itemName]
        table.insert(display, {
            slot = i,
            name = item.name,
            count = slot.count,
            category = item.category,
            description = item.description,
            durability = slot.durability
        })
    end
    
    return display
end

-- Save inventory data
function CraftingSystem:SaveData()
    return {
        inventory = self.inventory,
        unlockedRecipes = self.unlockedRecipes
    }
end

-- Load inventory data
function CraftingSystem:LoadData(data)
    self.inventory = data.inventory or {}
    self.unlockedRecipes = data.unlockedRecipes or {}
end

return CraftingSystem