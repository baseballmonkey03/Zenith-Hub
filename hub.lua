-- ZENITH HUB - MATERIAL FARM + FIRST SEA AUTO LEVEL

-- SETTINGS
local DEFAULT_RANGE = 500
local DEFAULT_SPEED = 35
local DEFAULT_HEIGHT = 15
local DEFAULT_TRAVEL_SPEED = 100
local DEFAULT_QUEST_TWEEN_SPEED = 35

local ATTACK_DISTANCE = 8
local ATTACK_COOLDOWN = 0.2
local DEFAULT_HITBOX_SIZE = 100
local questHitboxEnabled = false
local questHitboxSize = DEFAULT_HITBOX_SIZE

local MAIN_LOOP_INTERVAL = 0.05
local TARGET_SCAN_INTERVAL = 0.20

-- TRAVEL SETTINGS
local TRAVEL_STEP_TIME = 0.01
local MOVEMENT_STATUS_INTERVAL = 0.25
local TRAVEL_HEIGHT_OFFSET = 2
local QUEST_NPC_CLICK_DELAY = 0.5

local QUEST_MOUSE_OFFSET_X = 0
local QUEST_MOUSE_OFFSET_Y = 0

local questClickPositions = {
    option1 = { X = 1448, Y = 527 },
    option2 = { X = 1445, Y = 583 },
    option3 = { X = 1459, Y = 652 },
    confirmation = { X = 886, Y = 634 }
}

local FIRST_SEA_QUEST_ENEMIES_BY_AREA = {
    ["Pirate Starter"] = { "Bandit" },
    ["Jungle"] = { "Monkey", "Gorilla" },
    ["Pirate Village"] = { "Pirate", "Brute", "Chef" },
    ["Desert"] = { "Desert Bandit", "Desert Officer" },
    ["Frozen Village"] = { "Snow Bandit", "Snowman", "Yeti" },
    ["Marine Fortress"] = { "Chief Petty Officer", "Vice Admiral" },
    ["Skylands"] = {
        "God's Guard",
        "Shanda",
        "Sky Bandit",
        "Dark Master",
        "Sky Warlord"
    },
    ["Prison"] = { "Prisoner", "Dangerous Prisoner", "Warden" },
    ["Colosseum"] = { "Toga Warrior", "Gladiator" },
    ["Magma Village"] = { "Military Soldier", "Military Spy" },
    ["Underwater City"] = { "Fishman Warrior", "Fishman Commando", "Fishman Lord" },
    ["Upper Skylands"] = { "Royal Squad", "Royal Soldier", "Thunder God" },
    ["Fountain City"] = { "Galley Pirate", "Galley Captain", "Cyborg" }
}

local function isMappedFirstSeaEnemy(enemyName)
    if type(enemyName) ~= "string" then
        return false
    end

    for _, enemyNames in pairs(FIRST_SEA_QUEST_ENEMIES_BY_AREA) do
        for _, mappedName in ipairs(enemyNames) do
            if string.lower(mappedName) == string.lower(enemyName) then
                return true
            end
        end
    end

    return false
end

local FIRST_SEA_QUESTS = {
    { Area = "Pirate Starter", Giver = "Bandit Quest Giver", Enemy = "Bandit", Level = 0, RequiredKills = 5, Position = Vector3.new(1051.88, 14.82, 1552.72) },
    { Area = "Jungle", Giver = "Adventurer", Enemy = "Monkey", Level = 10, RequiredKills = 6, Position = Vector3.new(-1684.16, 49.94, 175.94) },
    { Area = "Jungle", Giver = "Adventurer", Enemy = "Gorilla", Level = 15, RequiredKills = 8, Position = Vector3.new(-1684.16, 49.94, 175.94) },
    { Area = "Pirate Village", Giver = "Pirate Adventurer", Enemy = "Pirate", Level = 30, RequiredKills = 8, Position = Vector3.new(-1150.35, 17.31, 3859.83) },
    { Area = "Pirate Village", Giver = "Pirate Adventurer", Enemy = "Brute", Level = 40, RequiredKills = 8, Position = Vector3.new(-1150.35, 17.31, 3859.83) },
    { Area = "Pirate Village", Giver = "Pirate Adventurer", Enemy = "Chef", Level = 55, RequiredKills = 1, Position = Vector3.new(-1150.35, 17.31, 3859.83) },
    { Area = "Desert", Giver = "Desert Adventurer", Enemy = "Desert Bandit", Level = 60, RequiredKills = 8, Position = Vector3.new(917.29, 5.91, 4205.11) },
    { Area = "Desert", Giver = "Desert Adventurer", Enemy = "Desert Officer", Level = 75, RequiredKills = 6, Position = Vector3.new(917.29, 5.91, 4205.11) },
    { Area = "Frozen Village", Giver = "Villager", Enemy = "Snow Bandit", Level = 90, RequiredKills = 7, Position = Vector3.new(1398.87, 78.04, -1306.78) },
    { Area = "Frozen Village", Giver = "Villager", Enemy = "Snowman", Level = 100, RequiredKills = 8, Position = Vector3.new(1398.87, 78.04, -1306.78) },
    { Area = "Frozen Village", Giver = "Villager", Enemy = "Yeti", Level = 105, RequiredKills = 1, Position = Vector3.new(1398.87, 78.04, -1306.78) },
    { Area = "Marine Fortress", Giver = "Marine Quest Giver", Enemy = "Chief Petty Officer", Level = 120, RequiredKills = 8, Position = Vector3.new(-4696.74, 5.89, 4224.34) },
    { Area = "Marine Fortress", Giver = "Marine Quest Giver", Enemy = "Vice Admiral", Level = 130, RequiredKills = 1, Position = Vector3.new(-4696.74, 5.89, 4224.34) },
    { Area = "Skylands", Giver = "Sky Adventurer", Enemy = "Sky Bandit", Level = 150, RequiredKills = 7, Position = Vector3.new(-5403.66, 410.74, -695.95) },
    { Area = "Skylands", Giver = "Sky Adventurer", Enemy = "Dark Master", Level = 175, RequiredKills = 8, Position = Vector3.new(-5403.66, 410.74, -695.95) },
    { Area = "Prison", Giver = "Jail Keeper", Enemy = "Prisoner", Level = 190, RequiredKills = 8, Position = Vector3.new(5204.18, 19.56, 736.34) },
    { Area = "Prison", Giver = "Jail Keeper", Enemy = "Dangerous Prisoner", Level = 210, RequiredKills = 8, Position = Vector3.new(5204.18, 19.56, 736.34) },
    { Area = "Prison", Giver = "Head Jailer", Enemy = "Ruthless Prisoner", Level = 225, RequiredKills = 8, Position = Vector3.new(5320.24, 19.56, 861.26) },
    { Area = "Prison", Giver = "Head Jailer", Enemy = "Warden", Level = 230, RequiredKills = 1, Position = Vector3.new(5320.24, 19.56, 861.26) },
    { Area = "Colosseum", Giver = "Colosseum Quest Giver", Enemy = "Toga Warrior", Level = 250, RequiredKills = 7, Position = Vector3.new(-1345.21, 12.49, -2926.58) },
    { Area = "Colosseum", Giver = "Colosseum Quest Giver", Enemy = "Gladiator", Level = 275, RequiredKills = 8, Position = Vector3.new(-1345.21, 12.49, -2926.58) },
    { Area = "Magma Village", Giver = "The Mayor", Enemy = "Military Soldier", Level = 300, RequiredKills = 7, Position = Vector3.new(-5310.80, 18.48, 8485.46) },
    { Area = "Magma Village", Giver = "The Mayor", Enemy = "Military Spy", Level = 325, RequiredKills = 8, Position = Vector3.new(-5310.80, 18.48, 8485.46) },
    { Area = "Underwater City", Giver = "King Neptune", Enemy = "Fishman Warrior", Level = 375, RequiredKills = 8, Position = Vector3.new(61400.97, 24.95, 1629.27), Waypoints = { Vector3.new(4018.69, 66.76, -1822.89), Vector3.new(61182.52, 37.77, 1935.90) } },
    { Area = "Underwater City", Giver = "King Neptune", Enemy = "Fishman Commando", Level = 400, RequiredKills = 7, Position = Vector3.new(61400.97, 24.95, 1629.27), Waypoints = { Vector3.new(4018.69, 66.76, -1822.89), Vector3.new(61182.52, 37.77, 1935.90) } },
    { Area = "Underwater City", Giver = "King Neptune", Enemy = "Fishman Lord", Level = 425, RequiredKills = 1, Position = Vector3.new(61400.97, 24.95, 1629.27), Waypoints = { Vector3.new(4018.69, 66.76, -1822.89), Vector3.new(61182.52, 37.77, 1935.90) } },
    { Area = "Upper Skylands", Giver = "Mole", Enemy = "God's Guard", Level = 450, RequiredKills = 7, Position = Vector3.new(-5953.71, 5469.17, 2089.51), Waypoints = { Vector3.new(-4309.71, 1087.14, -560.47), Vector3.new(-5953.71, 5469.17, 2089.51) } },
    { Area = "Upper Skylands", Giver = "Mole", Enemy = "Shanda", Level = 475, RequiredKills = 9, Position = Vector3.new(-5953.71, 5469.17, 2089.51), Waypoints = { Vector3.new(-4309.71, 1087.14, -560.47), Vector3.new(-5953.71, 5469.17, 2089.51) } },
    { Area = "Upper Skylands", Giver = "Mole", Enemy = "Sky Warlord", Level = 500, RequiredKills = 1, Position = Vector3.new(-5953.71, 5469.17, 2089.51), Waypoints = { Vector3.new(-4309.71, 1087.14, -560.47), Vector3.new(-5953.71, 5469.17, 2089.51) } },
    { Area = "Upper Skylands", Giver = "Sky Quest Giver 2", Enemy = "Royal Squad", Level = 525, RequiredKills = 8, Position = Vector3.new(-7030.29, 5591.91, 1357.19) },
    { Area = "Upper Skylands", Giver = "Sky Quest Giver 2", Enemy = "Royal Soldier", Level = 550, RequiredKills = 8, Position = Vector3.new(-7030.29, 5591.91, 1357.19) },
    { Area = "Upper Skylands", Giver = "Sky Quest Giver 2", Enemy = "Thunder God", Level = 575, RequiredKills = 1, Position = Vector3.new(-7030.29, 5591.91, 1357.19) },
    { Area = "Fountain City", Giver = "Freezeburg Quest Giver", Enemy = "Galley Pirate", Level = 625, RequiredKills = 8, Position = Vector3.new(5260.27, 76.10, 4084.54) },
    { Area = "Fountain City", Giver = "Freezeburg Quest Giver", Enemy = "Galley Captain", Level = 650, RequiredKills = 9, Position = Vector3.new(5260.27, 76.10, 4084.54) },
    { Area = "Fountain City", Giver = "Freezeburg Quest Giver", Enemy = "Cyborg", Level = 675, RequiredKills = 1, Position = Vector3.new(5260.27, 76.10, 4084.54) }
}


-- FIRST SEA ENEMY SPAWN POSITIONS
-- Used when the selected enemy is not currently present in Workspace.Enemies.
local EnemyPositions = {
    ["Bandit"] = Vector3.new(1175.84, 14.53, 1603.62),
    ["Monkey"] = Vector3.new(-1434.73, 30.44, 238.79),
    ["Gorilla"] = Vector3.new(-1344.81, 13.91, -519.14),
    ["Pirate"] = Vector3.new(-1223.42, 17.31, 3947.74),
    ["Brute"] = Vector3.new(-1200.90, 27.16, 4373.19),
    ["Chef"] = Vector3.new(-1108.54, 27.31, 4069.63),
    ["Desert Bandit"] = Vector3.new(928.88, 5.91, 4518.30),
    ["Desert Officer"] = Vector3.new(1553.24, 13.74, 4170.62),
    ["Snow Bandit"] = Vector3.new(1390.06, 78.04, -1400.41),
    ["Snowman"] = Vector3.new(1231.87, 97.40, -1614.87),
    ["Yeti"] = Vector3.new(1148.19, 97.93, -1593.58),
    ["Chief Petty Officer"] = Vector3.new(-4785.43, 14.22, 4249.06),
    ["Vice Admiral"] = Vector3.new(-4935.88, 14.22, 4341.19),
    ["Sky Bandit"] = Vector3.new(-5121.90, 279.39, -972.37),
    ["Dark Master"] = Vector3.new(-5306.87, 501.52, -406.30),
    ["Prisoner"] = Vector3.new(5284.53, 10.33, 450.25),
    ["Dangerous Prisoner"] = Vector3.new(5269.43, 10.33, 1036.19),
    ["Ruthless Prisoner"] = Vector3.new(5317.02, 19.88, 735.34),
    ["Warden"] = Vector3.new(5577.09, 3.75, 738.46),
    ["Toga Warrior"] = Vector3.new(-1658.77, 12.22, -2717.92),
    ["Gladiator"] = Vector3.new(-1193.11, 12.22, -3224.55),
    ["Military Soldier"] = Vector3.new(-5474.46, 18.48, 8426.92),
    ["Military Spy"] = Vector3.new(-5830.92, 77.33, 8782.49),
    ["Fishman Warrior"] = Vector3.new(60832.20, 24.94, 1400.72),
    ["Fishman Commando"] = Vector3.new(61918.62, 24.94, 1332.47),
    ["Fishman Lord"] = Vector3.new(61348.93, 65.23, 1130.34),
    ["God's Guard"] = Vector3.new(-4311.69, 1087.14, -443.17),
    ["Shanda"] = Vector3.new(-5957.02, 5469.17, 1820.13),
    ["Sky Warlord"] = Vector3.new(-6271.34, 5473.75, 1828.06),
    ["Royal Squad"] = Vector3.new(-6793.80, 5549.48, 1178.22),
    ["Royal Soldier"] = Vector3.new(-7049.28, 5540.59, 955.02),
    ["Thunder God"] = Vector3.new(-7121.47, 5593.60, 160.58),
    ["Galley Pirate"] = Vector3.new(5575.33, 71.14, 3994.93),
    ["Galley Captain"] = Vector3.new(5770.52, 71.14, 4803.98),
    ["Cyborg"] = Vector3.new(6230.40, 7.61, 4902.20),
}

-- Dialogue option number is the enemy's order for that quest giver.
local giverOptionCounts = {}
for _, quest in ipairs(FIRST_SEA_QUESTS) do
    giverOptionCounts[quest.Giver] = (giverOptionCounts[quest.Giver] or 0) + 1
    quest.Option = giverOptionCounts[quest.Giver]
end

local detectedPlayerLevel = nil
local progressionQuest = nil
local currentQuest = nil
local currentQuestTargetName = "None"
local nextQuestAttemptAt = 0
local acceptedQuestForProgress = nil
local questCompletionInteractionStarted = false
local questDefeatQuest = nil
local questDefeatCount = 0
local trackedQuestEnemy = nil
local trackedQuestHumanoid = nil
local trackedQuestEnemyWasAttacked = false

local TRAVEL_STOP_TOKEN = 0
local isTraveling = false
local travelGeneration = 0

local isQuestInteractionActive = false
local questOperationGeneration = 0

-- SEA DATABASE
local SEA_PLACE_IDS = {
    [2753915549] = 1,
    [4442272183] = 2,
    [7449423635] = 3
}

local function getCurrentSea()
    return SEA_PLACE_IDS[game.PlaceId]
end

local function getSeaDisplay()
    local sea = getCurrentSea()

    if sea then
        return "SEA " .. tostring(sea)
    end

    return "UNKNOWN SEA"
end

-- LOOT DATABASE
local LOOT_DATABASE = {
    ["Mini Tusk"] = {
        Sea = 3,
        NPCs = {"Mythological Pirate"},
        Island = "Floating Turtle"
    },

    ["Bones"] = {
        Sea = 3,
        NPCs = {"Reborn Skeleton"},
        Island = "Haunted Castle"
    },

    ["Nightmare Catcher"] = {
        Sea = 3,
        NPCs = {"Reborn Skeleton"},
        Island = "Haunted Castle"
    },

    ["Scrap Metal"] = {
        Sea = 3,
        NPCs = {
            "Pirate Millionaire",
            "Pistol Billionaire"
        },
        Island = "Port Town",
        SeaVariants = {
            [1] = {
                Sea = 1,
                NPCs = {"Pirate", "Brute"},
                Island = "Pirate Village"
            }
        }
    },

    ["Leather"] = {
        Sea = 3,
        NPCs = {
            "Pirate Millionaire",
            "Pistol Billionaire"
        },
        Island = "Port Town",
        SeaVariants = {
            [1] = {
                Sea = 1,
                NPCs = {"Pirate", "Brute"},
                Island = "Pirate Village"
            }
        }
    },

    ["Magma Ore"] = {
        Sea = 2,
        NPCs = {"Magma Ninja"},
        Island = "Hot and Cold",
        SeaVariants = {
            [1] = {
                Sea = 1,
                NPCs = {"Military Soldier", "Military Spy"},
                Island = "Magma Village"
            }
        }
    },

    ["Dragon Scale"] = {
        Sea = 3,
        NPCs = {"Dragon Crew Warrior"},
        Island = "Hydra Island"
    },

    ["Angel Wings"] = {
        Sea = 1,
        NPCs = {"God's Guard", "Shanda", "Wysper", "Royal Squad", "Royal Soldier", "Thunder God"},
        Island = "Upper Skylands"
    },

    ["Yeti Fur"] = {
        Sea = 1,
        NPCs = {"Yeti"},
        Island = "Frozen Village"
    },

    ["Fish Tail"] = {
        Sea = 3,
        NPCs = {"Fishman Captain"},
        Island = "Floating Turtle",
        SeaVariants = {
            [1] = {
                Sea = 1,
                NPCs = {"Fishman Warrior", "Fishman Commando", "Fishman Lord"},
                Island = "Underwater City"
            }
        }
    },

    ["Mystic Droplet"] = {
        Sea = 2,
        NPCs = {"Sea Soldier"},
        Island = "Forgotten Island"
    },

    ["Vampire Fang"] = {
        Sea = 2,
        NPCs = {"Vampire"},
        Island = "Graveyard"
    },

    ["Ectoplasm"] = {
        Sea = 2,
        NPCs = {"Ship Deckhand"},
        Island = "Cursed Ship"
    },

    ["Radioactive Material"] = {
        Sea = 2,
        NPCs = {"Factory Staff"},
        Island = "Kingdom of Rose"
    },

    ["Demonic Wisp"] = {
        Sea = 3,
        NPCs = {"Demonic Soul"},
        Island = "Haunted Castle"
    },

    ["Conjured Cocao"] = {
        Sea = 3,
        NPCs = {"Chocolate Bar Battler"},
        Island = "Sea of Treats"
    }
}

-- MATERIAL TRAVEL COORDINATES
local LOOT_TRAVEL_POSITIONS = {
    ["Mini Tusk"] = Vector3.new(-13679.68, 469.83, -7020.55),
    ["Bones"] = Vector3.new(-8765.55, 142.14, 5963.99),
    ["Nightmare Catcher"] = Vector3.new(-8765.55, 142.14, 5963.99),
    ["Scrap Metal"] = Vector3.new(-339.74, 20.65, 5549.31),
    ["Leather"] = Vector3.new(-339.74, 20.65, 5549.31),
    ["Magma Ore"] = Vector3.new(-5817.08, 29.21, -5522.05),
    ["Dragon Scale"] = Vector3.new(6778.99, 55.76, -930.13),
    ["Angel Wings"] = Vector3.new(-4322.90, 1087.14, -445.22),
    ["Fish Tail"] = Vector3.new(-10979.20, 331.80, -8959.86),
    ["Mystic Droplet"] = Vector3.new(-3031.42, 6.15, -9553.20),
    ["Vampire Fang"] = Vector3.new(-6023.21, 6.44, -1308.24),
    ["Ectoplasm"] = Vector3.new(-6527.17, 83.23, -152.95),
    ["Radioactive Material"] = Vector3.new(139.30, 73.11, -121.04),
    ["Demonic Wisp"] = Vector3.new(-9514.09, 172.14, 6163.09),
    ["Conjured Cocao"] = Vector3.new(674.90, 24.77, -12595.70)
}

-- MATERIAL DROPDOWNS
local SEA1_MATERIALS = {
    "Angel Wings"
}

local SEA2_MATERIALS = {
    "Magma Ore",
    "Mystic Droplet",
    "Vampire Fang",
    "Ectoplasm",
    "Radioactive Material"
}

local SEA3_MATERIALS = {
    "Mini Tusk",
    "Bones",
    "Nightmare Catcher",
    "Scrap Metal",
    "Leather",
    "Dragon Scale",
    "Fish Tail",
    "Demonic Wisp",
    "Conjured Cocao"
}

-- Shared materials can have different farming destinations in different seas.
local LOOT_TRAVEL_POSITION_VARIANTS = {
    ["Scrap Metal"] = {
        [1] = Vector3.new(-1223.42, 17.31, 3947.74)
    },
    ["Leather"] = {
        [1] = Vector3.new(-1223.42, 17.31, 3947.74)
    },
    ["Magma Ore"] = {
        [1] = Vector3.new(-5474.46, 18.48, 8426.92)
    },
    ["Fish Tail"] = {
        [1] = Vector3.new(60832.20, 24.94, 1400.72)
    },
    ["Yeti Fur"] = {
        [1] = Vector3.new(1148.19, 97.93, -1593.58)
    }
}

-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- STATE
local selectedLootName = nil
local selectedLootSea = nil
local selectedNPCs = {}
local selectedNPCSet = {}

local function getSelectedLootInfo()
    if not selectedLootName then
        return nil
    end

    local info = LOOT_DATABASE[selectedLootName]
    if not info then
        return nil
    end

    if selectedLootSea and info.SeaVariants and info.SeaVariants[selectedLootSea] then
        return info.SeaVariants[selectedLootSea]
    end

    return info
end

local function getSelectedLootTravelPosition()
    if not selectedLootName then
        return nil
    end

    local variants = LOOT_TRAVEL_POSITION_VARIANTS[selectedLootName]
    if selectedLootSea and variants and variants[selectedLootSea] then
        return variants[selectedLootSea]
    end

    return LOOT_TRAVEL_POSITIONS[selectedLootName]
end


local currentTarget = nil
local nextTargetScan = 0
local currentLevelTarget = nil
local nextLevelTargetScan = 0

local lastAttack = 0
local lastMovementTime = os.clock()

local farmKeybind = nil
local materialFarmKeybind = nil
local materialTravelKeybind = nil
local stopMaterialTravelKeybind = nil
local acceptedFarmKey = 0x46
local acceptedMaterialKey = 0x4D
local acceptedTravelKey = 0x54
local acceptedStopTravelKey = 0x58
local travelKeyWasDown = false
local stopTravelKeyWasDown = false
local lastMaterialKeyActive = false
local wasEnabled = false
local failedUntilKeyOff = false
local activeFarmSystem = nil
local lastFarmKeyActive = false
local lastFarmKeyDown = false
local suppressFarmToggleCallbacks = false

local lastStatus = nil
local lastMaterialStatus = nil
local lastLevelStatus = nil
local lastKnownSea = getCurrentSea()

local suppressComboCallback = false

local sea1Combo = nil
local sea2Combo = nil
local sea3Combo = nil

-- STATUS
local function setStatus(message)
    message = tostring(message)

    if lastStatus == message then
        return
    end

    lastStatus = message

end

local function setMaterialStatus(message)
    message = tostring(message)

    if lastMaterialStatus == message then
        return
    end

    lastMaterialStatus = message

    pcall(function()
        UI.SetValue("zenith_material_status", message)
    end)
end

local function setLevelStatus(message)
    message = tostring(message)

    if lastLevelStatus == message then
        return
    end

    lastLevelStatus = message

    pcall(function()
        UI.SetValue("zenith_level_status", message)
    end)
end

local function setFarmToggle(id, value)
    suppressFarmToggleCallbacks = true
    pcall(function()
        UI.SetValue(id, value)
    end)
    suppressFarmToggleCallbacks = false
end

-- CHARACTER
local function getCharacter()
    local character = LocalPlayer.Character

    if not character then
        return nil, nil, nil
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then
        return nil, nil, nil
    end

    if humanoid.Health <= 0 then
        return nil, nil, nil
    end

    return character, humanoid, root
end

-- MOVEMENT RESET
local function stopCharacterVelocity()
    local _, _, root = getCharacter()

    if root then
        pcall(function()
            root.Velocity = Vector3.zero
        end)
    end
end

local function stopMaterialMovement()
    currentTarget = nil
    nextTargetScan = 0
    stopCharacterVelocity()
end

-- Big Hitbox offsets are loaded through Matcha's documented httpget API.
-- No old offset snapshot is used: stale offsets could write to the wrong memory.
local QUEST_HITBOX_OFFSETS = {
    BasePartPrimitive = nil,
    PrimitiveSize = nil,
}
do
    local ok, body = pcall(function()
        return httpget("https://heliynn.github.io/offsets.json")
    end)
    if ok and type(body) == "string" and body ~= "" then
        local decodedOk, data = pcall(function()
            return game:GetService("HttpService"):JSONDecode(body)
        end)
        if decodedOk and type(data) == "table" and type(data.Offsets) == "table" then
            local basePart = data.Offsets.BasePart
            local primitive = data.Offsets.Primitive
            if type(basePart) == "table" and type(basePart.Primitive) == "number" and basePart.Primitive > 0 then
                QUEST_HITBOX_OFFSETS.BasePartPrimitive = basePart.Primitive
            end
            if type(primitive) == "table" and type(primitive.Size) == "number" and primitive.Size > 0 then
                QUEST_HITBOX_OFFSETS.PrimitiveSize = primitive.Size
            end
        end
    end
end

local resizedQuestTargetPart = nil
local originalQuestTargetPartSize = nil
local originalQuestTargetPartCanCollide = nil
local originalQuestTargetPrimitive = nil
local appliedQuestHitboxSize = nil

local function writeQuestPrimitiveSize(primitive, size)
    if type(primitive) ~= "number" or primitive <= 65536 or primitive >= 0x7FFFFFFFFFFF then
        return false
    end
    if not QUEST_HITBOX_OFFSETS.PrimitiveSize or not size then
        return false
    end

    local sizeAddress = primitive + QUEST_HITBOX_OFFSETS.PrimitiveSize
    local okX = pcall(memory_write, "float", sizeAddress, size.X)
    local okY = pcall(memory_write, "float", sizeAddress + 4, size.Y)
    local okZ = pcall(memory_write, "float", sizeAddress + 8, size.Z)
    return okX and okY and okZ
end

local function getQuestPrimitive(part, expectedSize)
    if not part or not QUEST_HITBOX_OFFSETS.BasePartPrimitive or not QUEST_HITBOX_OFFSETS.PrimitiveSize then
        return nil
    end

    local okAddress, address = pcall(function()
        return part.Address
    end)
    if not okAddress or type(address) ~= "number" or address <= 4096 then
        return nil
    end

    local okPrimitive, primitive = pcall(
        memory_read,
        "uintptr_t",
        address + QUEST_HITBOX_OFFSETS.BasePartPrimitive
    )
    if not okPrimitive or type(primitive) ~= "number"
        or primitive <= 65536 or primitive >= 0x7FFFFFFFFFFF then
        return nil
    end

    local sizeAddress = primitive + QUEST_HITBOX_OFFSETS.PrimitiveSize
    local okX, x = pcall(memory_read, "float", sizeAddress)
    local okY, y = pcall(memory_read, "float", sizeAddress + 4)
    local okZ, z = pcall(memory_read, "float", sizeAddress + 8)
    if not okX or not okY or not okZ
        or type(x) ~= "number" or type(y) ~= "number" or type(z) ~= "number" then
        return nil
    end

    -- Only accept the pointer when the primitive dimensions match the part's
    -- documented Size property. This guards against stale or mismatched offsets.
    if math.abs(x - expectedSize.X) > 1
        or math.abs(y - expectedSize.Y) > 1
        or math.abs(z - expectedSize.Z) > 1 then
        return nil
    end

    return primitive, Vector3.new(x, y, z)
end

local function restoreQuestTargetHitbox()
    local partStillExists = false
    if resizedQuestTargetPart and originalQuestTargetPartSize then
        pcall(function()
            if resizedQuestTargetPart.Parent then
                partStillExists = true
                resizedQuestTargetPart.Size = originalQuestTargetPartSize
                if originalQuestTargetPartCanCollide ~= nil then
                    resizedQuestTargetPart.CanCollide = originalQuestTargetPartCanCollide
                end
            end
        end)
        if partStillExists and originalQuestTargetPrimitive and originalQuestTargetPartSize then
            writeQuestPrimitiveSize(originalQuestTargetPrimitive, originalQuestTargetPartSize)
        end
    end

    resizedQuestTargetPart = nil
    originalQuestTargetPartSize = nil
    originalQuestTargetPartCanCollide = nil
    originalQuestTargetPrimitive = nil
    appliedQuestHitboxSize = nil
end

local function enlargeQuestTargetHitbox(targetModel)
    if not questHitboxEnabled or not targetModel then
        restoreQuestTargetHitbox()
        return
    end

    local targetPart = targetModel:FindFirstChild("Head")
        or targetModel:FindFirstChild("HumanoidRootPart")
        or targetModel:FindFirstChild("UpperTorso")
        or targetModel:FindFirstChild("Torso")
    if not targetPart then
        restoreQuestTargetHitbox()
        return
    end

    if resizedQuestTargetPart ~= targetPart then
        restoreQuestTargetHitbox()

        local okSize, originalSize = pcall(function()
            return targetPart.Size
        end)
        if not okSize or typeof(originalSize) ~= "Vector3" then
            return
        end

        local primitive = getQuestPrimitive(targetPart, originalSize)

        local okCollide, originalCanCollide = pcall(function()
            return targetPart.CanCollide
        end)

        resizedQuestTargetPart = targetPart
        originalQuestTargetPartSize = originalSize
        if okCollide then
            originalQuestTargetPartCanCollide = originalCanCollide
        else
            originalQuestTargetPartCanCollide = nil
        end
        originalQuestTargetPrimitive = primitive
    end

    local desiredSize = Vector3.new(questHitboxSize, questHitboxSize, questHitboxSize)
    if appliedQuestHitboxSize == questHitboxSize then
        return
    end

    pcall(function()
        targetPart.Size = desiredSize
        targetPart.CanCollide = false
    end)
    if originalQuestTargetPrimitive then
        writeQuestPrimitiveSize(originalQuestTargetPrimitive, desiredSize)
    end
    appliedQuestHitboxSize = questHitboxSize
end

local function stopLevelMovement()
    restoreQuestTargetHitbox()
    currentLevelTarget = nil
    nextLevelTargetScan = 0
    stopCharacterVelocity()
end

local function stopMovement()
    restoreQuestTargetHitbox()
    currentTarget = nil
    nextTargetScan = 0
    currentLevelTarget = nil
    nextLevelTargetScan = 0
    stopCharacterVelocity()
end

-- MATERIAL SELECTION
local function rebuildSelectedNPCs()
    selectedNPCs = {}
    selectedNPCSet = {}

    if not selectedLootName then
        return
    end

    local lootInfo = getSelectedLootInfo()

    if not lootInfo then
        return
    end

    for _, npcName in ipairs(lootInfo.NPCs) do
        table.insert(selectedNPCs, npcName)
        selectedNPCSet[npcName] = true
    end
end

local function selectMaterial(seaNumber, displayText, combo)
    if suppressComboCallback then
        return
    end

    if not displayText then
        selectedLootName = nil
        selectedLootSea = nil
        rebuildSelectedNPCs()

        currentTarget = nil
        nextTargetScan = 0

        setMaterialStatus("No material selected")
        return
    end

    -- Dropdown entries are now short material names rather than long
    -- "material - island - enemy" strings.
    local materialName = LOOT_DATABASE[displayText] and displayText
        or displayText:match("^(.-) %- ")

    if not materialName or not LOOT_DATABASE[materialName] then
        return
    end

    local currentSea = getCurrentSea()

    if currentSea ~= seaNumber then
        selectedLootName = nil
        selectedLootSea = nil
        rebuildSelectedNPCs()
        currentTarget = nil
        nextTargetScan = 0

        suppressComboCallback = true
        combo:SetValue(0)
        suppressComboCallback = false

        setMaterialStatus(
            "Go to Sea "
            .. tostring(seaNumber)
            .. " to select "
            .. materialName
        )

        return
    end

    selectedLootName = materialName
    selectedLootSea = seaNumber
    rebuildSelectedNPCs()

    currentTarget = nil
    nextTargetScan = 0
    local lootInfo = getSelectedLootInfo()
    local npcText = lootInfo and table.concat(lootInfo.NPCs, ", ") or "Unknown NPC"
    local islandText = lootInfo and lootInfo.Island or "Unknown island"
    setMaterialStatus(
        "Selected: " .. materialName
        .. " | " .. islandText
        .. " | " .. npcText
    )
end

-- TRAVEL COLLISION STATE
local travelCollisionSessions = {}
local travelCollisionPartStates = {}

local function hasTravelCollisionSession(character)
    for _, session in ipairs(travelCollisionSessions) do
        if session.Active and session.Character == character then
            return true
        end
    end

    return false
end

local function applyTravelCollision(session)
    if not session or not session.Active then
        return false, "Travel collision session is inactive"
    end

    local listSuccess, descendants = pcall(function()
        return session.Character:GetDescendants()
    end)

    if not listSuccess or not descendants then
        return false, "Could not inspect character parts for travel"
    end

    for _, part in ipairs(descendants) do
        local typeSuccess, isBasePart = pcall(function()
            return part:IsA("BasePart")
        end)

        if not typeSuccess then
            return false, "Could not inspect a character part for travel"
        end

        if isBasePart then
            local savedState = travelCollisionPartStates[part]

            if not savedState then
                local readSuccess, originalCanCollide = pcall(function()
                    return part.CanCollide
                end)

                if not readSuccess then
                    return false, "Could not read a character part collision value"
                end

                savedState = {
                    Character = session.Character,
                    Part = part,
                    CanCollide = originalCanCollide
                }

                travelCollisionPartStates[part] = savedState
            end

            local disableSuccess = pcall(function()
                part.CanCollide = false
            end)

            if not disableSuccess then
                return false, "Could not disable character part collision"
            end
        end
    end

    return true
end

local function restoreTravelCollisionForCharacter(character)
    if hasTravelCollisionSession(character) then
        return true
    end

    local restored = true

    for part, savedState in pairs(travelCollisionPartStates) do
        if savedState.Character == character then
            local restoreSuccess = pcall(function()
                part.CanCollide = savedState.CanCollide
            end)

            if restoreSuccess then
                travelCollisionPartStates[part] = nil
            else
                restored = false
            end
        end
    end

    return restored
end

local function endTravelCollision(session)
    if not session then
        return true
    end

    session.Active = false

    for index = #travelCollisionSessions, 1, -1 do
        if travelCollisionSessions[index] == session then
            table.remove(travelCollisionSessions, index)
            break
        end
    end

    return restoreTravelCollisionForCharacter(session.Character)
end

local function restoreAllTravelCollision()
    local characters = {}

    for _, session in ipairs(travelCollisionSessions) do
        if session.Active then
            session.Active = false
            characters[session.Character] = true
        end
    end

    travelCollisionSessions = {}

    for _, savedState in pairs(travelCollisionPartStates) do
        characters[savedState.Character] = true
    end

    local restored = true

    for character in pairs(characters) do
        if not restoreTravelCollisionForCharacter(character) then
            restored = false
        end
    end

    return restored
end

local function beginTravelCollision(character)
    local session = {
        Character = character,
        Active = true
    }

    table.insert(travelCollisionSessions, session)

    local applyCallSuccess, applied, failureReason = pcall(
        applyTravelCollision,
        session
    )

    if not applyCallSuccess then
        endTravelCollision(session)
        return nil, "Could not apply character collision state: " .. tostring(applied)
    end

    if not applied then
        endTravelCollision(session)
        return nil, failureReason
    end

    return session
end

-- TRAVEL MOVEMENT
-- Follows the original timed root-part path from the working script.
local function tweenToPlace(character, hrp, targetPos, speed, checkFn)
    if not character or not hrp or not targetPos then
        return false, "Travel failed: missing character, root, or destination"
    end

    local beginCallSuccess, collisionSession, collisionError = pcall(
        beginTravelCollision,
        character
    )

    if not beginCallSuccess then
        return false, "Travel failed while preparing character collision: " .. tostring(collisionSession)
    end

    if not collisionSession then
        return false, collisionError or "Could not prepare character for travel"
    end

    local runSuccess, reached, failureReason = pcall(function()
        local stopToken = TRAVEL_STOP_TOKEN
        local moveSpeed = tonumber(speed)

        if not moveSpeed or moveSpeed <= 0 then
            return false, "Travel failed: Travel Speed is not a positive number"
        end

        local startSuccess, startPosition = pcall(function()
            return hrp.Position
        end)

        if not startSuccess or not startPosition then
            return false, "Travel failed: could not read starting position"
        end

        local pivotSuccess, startPivot = pcall(function()
            return hrp:GetPivot()
        end)

        if not pivotSuccess or not startPivot then
            return false, "Travel failed: could not read character pivot"
        end

        local pivotOffset = startPivot.Position - startPosition

        local rotationCF
        local rotationSuccess = pcall(function()
            local rx, ry, rz = startPivot:ToEulerAnglesXYZ()
            rotationCF = CFrame.Angles(rx, ry, rz)
        end)

        if not rotationSuccess or not rotationCF then
            return false, "Travel failed: could not preserve character rotation"
        end

        local difference = targetPos - startPosition
        local distance = difference.Magnitude

        if distance <= 0.75 then
            pcall(function()
                hrp.Velocity = Vector3.zero
            end)

            return true
        end

        local duration = distance / moveSpeed
        local startTime = os.clock()
        local lastStatusTime = 0
        local lastRequestedStep = 0
        local lastActualStep = 0

        while true do
            if TRAVEL_STOP_TOKEN ~= stopToken then
                return false, "Travel canceled"
            end

            if checkFn and not checkFn() then
                return false, "Travel canceled: operation or character changed"
            end

            local currentCharacter, currentHumanoid, currentRoot = getCharacter()

            if currentCharacter ~= character or not currentHumanoid or currentRoot ~= hrp then
                return false, "Travel canceled: character changed or is unavailable"
            end

            local collisionApplied, collisionFailure = applyTravelCollision(collisionSession)

            if not collisionApplied then
                return false, collisionFailure or "Could not maintain character collision state"
            end

            local alpha = math.min((os.clock() - startTime) / duration, 1)
            local nextRootPosition = startPosition:Lerp(targetPos, alpha)
            local positionBeforeStep = hrp.Position
            lastRequestedStep = (nextRootPosition - positionBeforeStep).Magnitude
            local nextPivotPosition = nextRootPosition + pivotOffset
            local targetPivot = CFrame.new(
                nextPivotPosition.X,
                nextPivotPosition.Y,
                nextPivotPosition.Z
            ) * rotationCF

            local moved, moveError = pcall(function()
                hrp.CFrame = targetPivot
                hrp.Velocity = Vector3.zero
            end)

            if not moved then
                return false, "Travel failed: PivotTo error: " .. tostring(moveError)
            end

            local verifySuccess, actualPosition = pcall(function()
                return hrp.Position
            end)

            if not verifySuccess or not actualPosition then
                return false, "Travel failed: could not verify root position"
            end

            local remainingDistance = (targetPos - actualPosition).Magnitude
            lastActualStep = (actualPosition - positionBeforeStep).Magnitude

            if os.clock() - lastStatusTime >= MOVEMENT_STATUS_INTERVAL then
                lastStatusTime = os.clock()
                setStatus(
                    "Traveling | speed " .. tostring(moveSpeed)
                    .. " | step requested " .. tostring(math.floor(lastRequestedStep * 10 + 0.5) / 10)
                    .. " studs, actual " .. tostring(math.floor(lastActualStep * 10 + 0.5) / 10)
                    .. " studs | remaining " .. tostring(math.floor(remainingDistance * 10 + 0.5) / 10)
                )
            end

            if alpha >= 1 then
                if remainingDistance <= 2 then
                    return true
                end

                return false,
                    "Travel failed: final position is "
                    .. tostring(math.floor(remainingDistance * 10 + 0.5) / 10)
                    .. " studs from destination | final step requested "
                    .. tostring(math.floor(lastRequestedStep * 10 + 0.5) / 10)
                    .. " studs, actual "
                    .. tostring(math.floor(lastActualStep * 10 + 0.5) / 10)
                    .. " studs"
            end

            task.wait(TRAVEL_STEP_TIME)
        end
    end)

    local restoreCallSuccess, collisionRestored = pcall(
        endTravelCollision,
        collisionSession
    )

    if not restoreCallSuccess or not collisionRestored then
        return false, "Travel ended but a character collision value could not be restored"
    end

    if not runSuccess then
        return false, "Travel failed: " .. tostring(reached)
    end

    return reached, failureReason
end
-- START MATERIAL TRAVEL
local function travelToSelectedMaterial()
    if isQuestInteractionActive then
        questOperationGeneration = questOperationGeneration + 1
        TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
        travelGeneration = travelGeneration + 1
        isQuestInteractionActive = false
        isTraveling = false
    end

    if not selectedLootName then
        setStatus("Select a material first")
        return
    end

    local lootInfo = getSelectedLootInfo()
    local targetPosition = getSelectedLootTravelPosition()

    if not lootInfo or typeof(targetPosition) ~= "Vector3" then
        setStatus("No valid travel destination is saved for " .. tostring(selectedLootName))
        return
    end

    local currentSea = getCurrentSea()

    if currentSea ~= lootInfo.Sea then
        setStatus(
            "Go to Sea "
            .. tostring(lootInfo.Sea)
            .. " to travel to "
            .. lootInfo.Island
        )

        return
    end

    if isTraveling then
        TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
        travelGeneration = travelGeneration + 1
        isTraveling = false
    end

    local character, humanoid, root = getCharacter()

    if not character or not humanoid or not root then
        setStatus("Character is not ready")
        return
    end

    local travelSpeed = tonumber(UI.GetValue("zenith_travel_speed"))

    if not travelSpeed or travelSpeed <= 0 then
        setStatus("Travel failed: Travel Speed is not a positive number")
        return
    end

    TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
    travelGeneration = travelGeneration + 1

    local thisGeneration = travelGeneration

    stopCharacterVelocity()
    setStatus("Traveling to " .. selectedLootName .. " | " .. lootInfo.Island)


    isTraveling = true

    local spawnSuccess, spawnError = pcall(function()
        task.spawn(function()
        local runSuccess, success, failureReason = pcall(function()
            local destination = Vector3.new(
                targetPosition.X,
                targetPosition.Y + TRAVEL_HEIGHT_OFFSET,
                targetPosition.Z
            )

            return tweenToPlace(
                character,
                root,
                destination,
                travelSpeed,
                function()
                    return isTraveling
                        and travelGeneration == thisGeneration
                        and LocalPlayer.Character == character
                        and character:FindFirstChild("HumanoidRootPart") == root
                end
            )
        end)


        if travelGeneration ~= thisGeneration then
            return
        end

        isTraveling = false

        if not runSuccess then
            setStatus("Travel failed: " .. tostring(success))
        elseif success then
            setStatus("Arrived at " .. selectedLootName .. " | " .. lootInfo.Island)
        else
            setStatus(failureReason or "Travel failed")
        end
        end)
    end)

    if not spawnSuccess then
        isTraveling = false
        setStatus("Travel failed: " .. tostring(spawnError))
    end
end

-- DIALOGUE GUI HELPERS
local function guiBoundsCenter(object)
    if not object then
        return nil
    end

    local boundsSuccess, position, size = pcall(function()
        return object.AbsolutePosition, object.AbsoluteSize
    end)

    if not boundsSuccess or not position or not size then
        return nil
    end

    if size.X <= 0 or size.Y <= 0 then
        return nil
    end

    local viewportSuccess, viewportSize = pcall(function()
        return Workspace.CurrentCamera.ViewportSize
    end)

    if not viewportSuccess or not viewportSize then
        return nil
    end

    local left = math.max(position.X, 0)
    local top = math.max(position.Y, 0)
    local right = math.min(position.X + size.X, viewportSize.X)
    local bottom = math.min(position.Y + size.Y, viewportSize.Y)

    if right <= left or bottom <= top then
        return nil
    end

    return Vector2.new(
        (left + right) / 2,
        (top + bottom) / 2
    )
end

local function getDialogueOptionText(object)
    if not object then
        return nil
    end

    local ok, value = pcall(function()
        return object.Text
    end)

    if ok and type(value) == "string" and value ~= "" then
        return value
    end

    return nil
end

local function getDialogueOptionAddress(object)
    if not object then
        return nil
    end

    local address = nil

    pcall(function()
        address = object.Address
    end)

    return address
end

local function findDialogueOption(optionNumber)
    local wanted = "option" .. tostring(optionNumber)

    local okGui, dialogueGui = pcall(function()
        return LocalPlayer.PlayerGui:FindFirstChild("DialogueGui")
    end)

    if okGui and dialogueGui then
        local okDesc, descendants = pcall(function()
            return dialogueGui:GetDescendants()
        end)

        if okDesc and descendants then
            local function safeName(object)
                local ok, name = pcall(function()
                    return object.Name
                end)

                return ok and type(name) == "string"
                    and string.lower(name)
                    or ""
            end

            local function hasAncestorName(object, fragment)
                local current = object

                for _ = 1, 16 do
                    if not current or current == dialogueGui then
                        break
                    end

                    if string.find(
                        safeName(current),
                        fragment,
                        1,
                        true
                    ) then
                        return true
                    end

                    local ok, parent = pcall(function()
                        return current.Parent
                    end)

                    if not ok then
                        break
                    end

                    current = parent
                end

                return false
            end

            local function getOptionCenter(object)
                local current = object

                for _ = 1, 16 do
                    if not current or current == dialogueGui then
                        break
                    end

                    local name = safeName(current)

                    local okClass, className = pcall(function()
                        return current.ClassName
                    end)

                    local lowerClass = okClass
                        and string.lower(className)
                        or ""

                    local isButton =
                        string.find(lowerClass, "button", 1, true)
                        or string.find(name, "button", 1, true)
                        or name == wanted

                    if isButton then
                        local center = guiBoundsCenter(current)

                        if center then
                            return center
                        end
                    end

                    if name == "optionslist" then
                        break
                    end

                    local okParent, parent = pcall(function()
                        return current.Parent
                    end)

                    if not okParent then
                        break
                    end

                    current = parent
                end

                return nil
            end

            local fallback = nil

            for _, object in pairs(descendants) do
                local name = safeName(object)

                if name == "textlabel"
                    and hasAncestorName(object, "button")
                    and hasAncestorName(object, wanted)
                    and hasAncestorName(object, "optionslist") then

                    local center = getOptionCenter(object)

                    if center then
                        return object, center
                    end

                elseif name == "fill"
                    and hasAncestorName(object, "word1")
                    and hasAncestorName(object, "button")
                    and hasAncestorName(object, wanted)
                    and hasAncestorName(object, "optionslist") then

                    local center = getOptionCenter(object)

                    if center then
                        return object, center
                    end

                elseif not fallback
                    and name == "button"
                    and hasAncestorName(object, wanted) then

                    fallback = object
                end
            end

            if fallback then
                local center = getOptionCenter(fallback)

                if center then
                    return fallback, center
                end
            end
        end
    end

    -- Older dialogue layout fallback.
    local okOld, oldDialogue = pcall(function()
        return LocalPlayer.PlayerGui.Main.Dialogue
    end)

    local oldButton = okOld
        and oldDialogue
        and oldDialogue:FindFirstChild(
            "Option" .. tostring(optionNumber)
        )

    if oldButton then
        local center = guiBoundsCenter(oldButton)

        if center then
            return oldButton, center
        end
    end

    return nil, nil
end

-- DETECT THE VISIBLE QUEST ACCEPTED CONFIRMATION BY ITS UI TEXT
local function isQuestAcceptedConfirmationVisible()
    local playerGuiSuccess, playerGui = pcall(function()
        return LocalPlayer.PlayerGui
    end)

    if not playerGuiSuccess or not playerGui then
        return false
    end

    local listSuccess, descendants = pcall(function()
        return playerGui:GetDescendants()
    end)

    if not listSuccess or not descendants then
        return false
    end

    for _, object in ipairs(descendants) do
        local text = getDialogueOptionText(object)

        if text
            and string.find(
                string.lower(text),
                "[quest accepted.]",
                1,
                true
            )
            and guiBoundsCenter(object) then
            return true
        end
    end

    return false
end

local function waitForQuestAcceptedConfirmation(shouldBeVisible, timeout)
    local started = tick()

    while tick() - started < timeout do
        if isQuestAcceptedConfirmationVisible() == shouldBeVisible then
            return true
        end

        wait(0.1)
    end

    return false
end
-- WAIT FOR AN OPTION
local function waitDialogueOption(
    optionNumber,
    timeout,
    previousObject,
    previousAddress,
    previousText
)
    local started = os.clock()
    timeout = timeout or 3

    while os.clock() - started < timeout do
        local object, center = findDialogueOption(optionNumber)

        if object and center then
            local address = getDialogueOptionAddress(object)
            local optionText = getDialogueOptionText(object)

            local isNewOption = true

            if previousObject then
                isNewOption = object ~= previousObject
            end

            if previousAddress and address then
                if address == previousAddress then
                    isNewOption = false
                elseif address ~= previousAddress then
                    isNewOption = true
                end
            end

            if previousText and optionText then
                if optionText ~= previousText then
                    isNewOption = true
                elseif object == previousObject
                    or address == previousAddress then
                    isNewOption = false
                end
            end

            if isNewOption then
                return object, center, address, optionText
            end
        end

        wait(0.1)
    end

    return nil, nil, nil, nil
end

-- CALCULATE THE CURRENT QUEST BUTTON SCREEN POSITION AND MOVE THE CURSOR
local function getQuestMousePosition(centerX, centerY, applyOffsets)
    if type(centerX) ~= "number" or type(centerY) ~= "number" then
        return nil, nil
    end

    local cameraSuccess, viewportSize = pcall(function()
        local camera = Workspace.CurrentCamera
        return camera and camera.ViewportSize
    end)

    if not cameraSuccess or not viewportSize then
        return nil, nil
    end

    local offsetX = applyOffsets == false and 0 or QUEST_MOUSE_OFFSET_X
    local offsetY = applyOffsets == false and 0 or QUEST_MOUSE_OFFSET_Y
    local x = math.floor(centerX + offsetX + 0.5)
    local y = math.floor(centerY + offsetY + 0.5)
    local viewportWidth = math.floor(viewportSize.X)
    local viewportHeight = math.floor(viewportSize.Y)

    if x < 0 or y < 0 or x >= viewportWidth or y >= viewportHeight then
        return nil, nil
    end

    return x, y
end

local function moveQuestCursorToButton(centerX, centerY)
    local x, y = getQuestMousePosition(centerX, centerY)

    if x == nil or y == nil then
        return false
    end

    mousemoveabs(x, y)
    return true
end

local function moveQuestCursorInSmallCircle(centerX, centerY, applyOffsets)
    local x, y = getQuestMousePosition(centerX, centerY, applyOffsets)

    if x == nil or y == nil then
        return false
    end

    local circleOffsets = {
        { 2, 0 },
        { 2, 2 },
        { 0, 2 },
        { -2, 2 },
        { -2, 0 },
        { -2, -2 },
        { 0, -2 },
        { 2, -2 }
    }

    for _, offset in ipairs(circleOffsets) do
        mousemoveabs(x + offset[1], y + offset[2])
        wait(0.01)
    end

    mousemoveabs(x, y)
    return true
end

local function clickAtScreenPosition(centerX, centerY)
    if not moveQuestCursorToButton(centerX, centerY) then
        return false
    end

    wait(0.05)
    mouse1click()

    return true
end

local function clickAtQuestPosition(positionName, applyOffsets)
    local position = questClickPositions[positionName]

    if not position
        or type(position.X) ~= "number"
        or type(position.Y) ~= "number" then
        return false
    end

    if not moveQuestCursorInSmallCircle(
        position.X,
        position.Y,
        applyOffsets
    ) then
        return false
    end

    if not isrbxactive() then
        return false
    end

    wait(0.05)

    if not isrbxactive() then
        return false
    end

    mouse1click()

    return true
end

local function clickDialogueOption(
    optionNumber,
    timeout,
    previousObject,
    previousAddress,
    previousText
)
    local object, center, address, optionText =
        waitDialogueOption(
            optionNumber,
            timeout,
            previousObject,
            previousAddress,
            previousText
        )

    if not object or not center then
        return false, nil, nil, nil
    end

    if not clickAtScreenPosition(center.X, center.Y) then
        return false, nil, nil, nil
    end

    return true, object, address, optionText
end

local function updateQuestFarmStatus(quest, stage, targetName)
    currentQuest = quest
    currentQuestTargetName = targetName
        or (quest and quest.Enemy)
        or "None"

    if quest then
        setLevelStatus(
            stage
            .. " | Level: " .. tostring(detectedPlayerLevel or "Detecting...")
            .. " | Area: " .. quest.Area
            .. " | " .. quest.Giver
            .. " | " .. quest.Enemy
            .. " | Target: " .. currentQuestTargetName
        )
    else
        setLevelStatus("Level: " .. tostring(detectedPlayerLevel or "Detecting...") .. " | " .. stage)
    end
end

local runQuestCombat = nil

local function startQuestInteraction(questInfo)
    if not questInfo or typeof(questInfo.Position) ~= "Vector3" then
        updateQuestFarmStatus(questInfo, "No valid quest-giver destination is saved")
        return
    end

    if questInfo.Waypoints ~= nil then
        if type(questInfo.Waypoints) ~= "table" then
            updateQuestFarmStatus(questInfo, "Quest navigation points are invalid")
            return
        end

        for _, waypoint in ipairs(questInfo.Waypoints) do
            if typeof(waypoint) ~= "Vector3" then
                updateQuestFarmStatus(questInfo, "Quest navigation point is invalid")
                return
            end
        end
    end

    if isTraveling or isQuestInteractionActive then
        updateQuestFarmStatus(questInfo, "Another operation is active")
        return
    end

    if getCurrentSea() ~= 1 then
        updateQuestFarmStatus(questInfo, "First Sea quest farming requires Sea 1")
        return
    end

    local character, humanoid, root = getCharacter()

    if not character or not humanoid or not root then
        updateQuestFarmStatus(questInfo, "Character is not ready")
        return
    end

    if not isrbxactive() then
        updateQuestFarmStatus(questInfo, "Focus Roblox before accepting the quest")
        return
    end

    local travelSpeed = tonumber(UI.GetValue("zenith_quest_travel_speed"))
        or DEFAULT_QUEST_TWEEN_SPEED

    TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
    travelGeneration = travelGeneration + 1
    questOperationGeneration = questOperationGeneration + 1
    acceptedQuestForProgress = nil

    local thisGeneration = travelGeneration
    local thisQuestGeneration = questOperationGeneration

    isTraveling = true
    isQuestInteractionActive = true

    stopLevelMovement()

    updateQuestFarmStatus(questInfo, "Traveling to quest giver")

    task.spawn(function()
        local travelPoints = {}

        if questInfo.Waypoints then
            for _, waypoint in ipairs(questInfo.Waypoints) do
                table.insert(travelPoints, waypoint)
            end
        end

        if #travelPoints == 0
            or (travelPoints[#travelPoints] - questInfo.Position).Magnitude > 1 then
            table.insert(travelPoints, questInfo.Position)
        end

        for _, point in ipairs(travelPoints) do
            local destination = Vector3.new(
                point.X,
                point.Y,
                point.Z
            )

            local arrived, failureReason = tweenToPlace(
                character,
                root,
                destination,
                travelSpeed,
                function()
                    return isTraveling
                        and isQuestInteractionActive
                        and travelGeneration == thisGeneration
                        and questOperationGeneration == thisQuestGeneration
                        and LocalPlayer.Character == character
                        and character:FindFirstChild("HumanoidRootPart") == root
                end
            )

            if questOperationGeneration ~= thisQuestGeneration then
                return
            end

            if not arrived then
                isTraveling = false
                isQuestInteractionActive = false
                updateQuestFarmStatus(
                    questInfo,
                    failureReason or "Travel to quest giver failed"
                )
                return
            end
        end

        -- Confirm actual proximity before interacting.
        updateQuestFarmStatus(questInfo, "Confirming quest-giver arrival")

        local arrivalStarted = os.clock()
        local confirmedArrival = false

        while os.clock() - arrivalStarted < 3 do
            if questOperationGeneration ~= thisQuestGeneration
                or travelGeneration ~= thisGeneration
                or not isQuestInteractionActive
                or LocalPlayer.Character ~= character
                or not root.Parent then
                return
            end

            local distance = (
                root.Position - questInfo.Position
            ).Magnitude

            if distance <= 6 then
                confirmedArrival = true
                break
            end

            wait(0.05)
        end

        if not confirmedArrival then
            isTraveling = false
            isQuestInteractionActive = false

            updateQuestFarmStatus(questInfo, "Could not confirm quest-giver arrival")
            return
        end

        isTraveling = false

        updateQuestFarmStatus(questInfo, "At quest giver")

        wait(0.15)

        if questOperationGeneration ~= thisQuestGeneration then
            return
        end

        if not isrbxactive() then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Focus Roblox before quest interaction")
            return
        end

        -- INTERACT WITH THE QUEST GIVER AT A CONFIGURABLE PACE.
        updateQuestFarmStatus(questInfo, "Interacting with " .. questInfo.Giver)

        for clickNumber = 1, 4 do
            if questOperationGeneration ~= thisQuestGeneration
                or not isQuestInteractionActive then
                return
            end

            if LocalPlayer.Character ~= character then
                isQuestInteractionActive = false
                updateQuestFarmStatus(questInfo, "Character respawned during NPC interaction")
                return
            end

            if not isrbxactive() then
                isQuestInteractionActive = false
                updateQuestFarmStatus(questInfo, "Focus Roblox to continue quest interaction")
                return
            end

            mouse1click()

            if clickNumber < 4 then
                wait(QUEST_NPC_CLICK_DELAY)
            end
        end

        -- Select the quest option associated with this enemy for this quest giver.
        local optionNumber = tonumber(questInfo.Option) or 1
        updateQuestFarmStatus(
            questInfo,
            "Waiting for dialogue option " .. tostring(optionNumber)
        )

        local optionObject, optionCenter = waitDialogueOption(optionNumber, 6)
        if not optionObject or not optionCenter then
            isQuestInteractionActive = false
            updateQuestFarmStatus(
                questInfo,
                "Dialogue option " .. tostring(optionNumber) .. " did not appear"
            )
            return
        end

        updateQuestFarmStatus(
            questInfo,
            "Selecting dialogue option " .. tostring(optionNumber)
        )

        if not clickAtQuestPosition("option" .. tostring(optionNumber), false) then
            isQuestInteractionActive = false
            updateQuestFarmStatus(
                questInfo,
                "Could not click quest option " .. tostring(optionNumber)
            )
            return
        end

        updateQuestFarmStatus(questInfo, "Quest option selected")

        wait(0.4)

        if questOperationGeneration ~= thisQuestGeneration then
            return
        end

        if LocalPlayer.Character ~= character then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Character respawned before Accept")
            return
        end

        -- Wait for Option 1 on the next dialogue page.
        local acceptOption, acceptCenter =
            waitDialogueOption(1, 6)

        if not acceptOption or not acceptCenter then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Timed out waiting for Accept")
            return
        end

        if LocalPlayer.Character ~= character then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Character respawned before Accept")
            return
        end

        if questOperationGeneration ~= thisQuestGeneration then
            return
        end

        if not isrbxactive() then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Focus Roblox before accepting the quest")
            return
        end

        updateQuestFarmStatus(questInfo, "Accepting quest")

        -- First Accept click.
        if not moveQuestCursorInSmallCircle(acceptCenter.X, acceptCenter.Y) then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Could not move cursor to Accept")
            return
        end

        local acceptedClick = clickAtScreenPosition(
            acceptCenter.X,
            acceptCenter.Y
        )

        if not acceptedClick then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Could not click Accept")
            return
        end

        wait(0.5)
        updateQuestFarmStatus(questInfo, "Dismissing quest confirmation")

        if questOperationGeneration ~= thisQuestGeneration
            or not isQuestInteractionActive then
            return
        end

        if LocalPlayer.Character ~= character then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Character respawned before confirmation dismissal")
            return
        end

        if not isrbxactive() then
            isQuestInteractionActive = false
            updateQuestFarmStatus(questInfo, "Focus Roblox before dismissing confirmation")
            return
        end

        local dismissClickSuccess, dismissClickError = pcall(function()
            if not clickAtQuestPosition("confirmation", false) then
                error("Could not move and click the confirmation dismissal position")
            end
        end)

        if not dismissClickSuccess then
            isQuestInteractionActive = false
            updateQuestFarmStatus(
                questInfo,
                "Confirmation dismissal failed: " .. tostring(dismissClickError)
            )
            return
        end

        isQuestInteractionActive = false
        acceptedQuestForProgress = questInfo
        questDefeatQuest = questInfo
        questDefeatCount = 0
        trackedQuestEnemy = nil
        trackedQuestHumanoid = nil
        trackedQuestEnemyWasAttacked = false
        questCompletionInteractionStarted = false
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        updateQuestFarmStatus(
            questInfo,
            "Quest accepted; searching for " .. questInfo.Enemy
        )

        if activeFarmSystem == "level" and runQuestCombat then
            local pursuitSuccess, pursuitError = pcall(function()
                runQuestCombat(questInfo, root)
            end)

            if not pursuitSuccess then
                updateQuestFarmStatus(
                    questInfo,
                    "Pursuit failed after acceptance: " .. tostring(pursuitError)
                )
            end
        end
    end)
end

-- STOP TRAVEL / QUEST INTERACTION
local function stopTravel()
    if not isTraveling and not isQuestInteractionActive then
        setStatus("Not traveling")
        return
    end

    local collisionRestored = restoreAllTravelCollision()

    TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
    travelGeneration = travelGeneration + 1
    questOperationGeneration = questOperationGeneration + 1

    isTraveling = false
    isQuestInteractionActive = false
    local _, _, root = getCharacter()

    if root then
        pcall(function()
            root.Velocity = Vector3.zero
        end)
    end

    if collisionRestored then
        setStatus("Travel or quest interaction stopped")
    else
        setStatus("Travel stopped but collision restoration failed")
    end
end

-- TARGET SEARCH
local function findClosestLootTarget(
    maxDistance,
    playerRoot,
    targetMatcher,
    targetPartsGetter
)
    if not playerRoot then
        return nil
    end

    local enemiesFolder = Workspace:FindFirstChild("Enemies")

    if not enemiesFolder then
        return nil
    end

    local closestTarget = nil
    local closestDistance = maxDistance
    local matchingModelFound = false
    local humanoidFound = false
    local rootFound = false
    local livingTargetFound = false
    local targetOutsideRange = false

    local matchesTarget = targetMatcher
    if not matchesTarget then
        matchesTarget = function(enemy)
            return selectedNPCSet[enemy.Name] == true
        end
    end

    local getTargetParts = targetPartsGetter
    if not getTargetParts then
        getTargetParts = function(enemy)
            return
                enemy:FindFirstChildOfClass("Humanoid"),
                enemy:FindFirstChild("HumanoidRootPart")
        end
    end

    for _, enemy in ipairs(enemiesFolder:GetChildren()) do
        if matchesTarget(enemy) then
            matchingModelFound = true
            local humanoid, enemyRoot = getTargetParts(enemy)

            if humanoid then
                humanoidFound = true
            end
            if enemyRoot then
                rootFound = true
            end

            if humanoid and enemyRoot and humanoid.Health > 0 then
                livingTargetFound = true
                local distance =
                    (enemyRoot.Position - playerRoot.Position).Magnitude

                if distance < closestDistance then
                    closestDistance = distance
                    closestTarget = enemy
                elseif distance > maxDistance then
                    targetOutsideRange = true
                end
            end
        end
    end

    if closestTarget then
        return closestTarget
    end
    if not matchingModelFound then
        return nil, "No matching enemy model found in Workspace.Enemies"
    end
    if not humanoidFound then
        return nil, "Matching enemy model has no Humanoid"
    end
    if not rootFound then
        return nil, "Matching enemy model has no HumanoidRootPart or PrimaryPart"
    end
    if not livingTargetFound then
        return nil, "Matching enemies have no living Humanoid"
    end
    if targetOutsideRange then
        return nil, "Matching enemies are outside NPC Range"
    end

    return nil, "No valid matching enemy target was found"
end

local function isTargetValid(
    target,
    playerRoot,
    maxDistance,
    targetMatcher,
    targetPartsGetter
)
    if not target or not target.Parent then
        return false
    end

    local matchesTarget = targetMatcher
    if not matchesTarget then
        matchesTarget = function(enemy)
            return selectedNPCSet[enemy.Name] == true
        end
    end
    if not matchesTarget(target) then
        return false
    end

    local getTargetParts = targetPartsGetter
    if not getTargetParts then
        getTargetParts = function(enemy)
            return
                enemy:FindFirstChildOfClass("Humanoid"),
                enemy:FindFirstChild("HumanoidRootPart")
        end
    end
    local humanoid, targetRoot = getTargetParts(target)

    if not humanoid or not targetRoot or humanoid.Health <= 0 then
        return false
    end

    local distance = (targetRoot.Position - playerRoot.Position).Magnitude

    return distance <= maxDistance
end

-- ATTACK
local function attackTarget()
    local focusSuccess, isRobloxActive = pcall(function()
        return isrbxactive()
    end)

    if not focusSuccess or not isRobloxActive then
        return false, "Roblox is not the foreground window"
    end

    local now = os.clock()

    if now - lastAttack < ATTACK_COOLDOWN then
        return false, "Attack cooldown"
    end

    local clickSuccess, clickError = pcall(function()
        mouse1click()
    end)

    if not clickSuccess then
        return false, "mouse1click failed: " .. tostring(clickError)
    end

    lastAttack = now
    return true, "Attack click sent"
end

-- FARM MOVEMENT
local function moveFarmStep(playerRoot, targetPosition, speed, deltaTime)
    if not playerRoot or not targetPosition then
        return false, "Missing player root or movement target", 0, 0
    end

    local currentPosition = playerRoot.Position
    local difference = targetPosition - currentPosition
    local distance = difference.Magnitude

    if distance <= 0.5 then
        pcall(function()
            playerRoot.Velocity = Vector3.zero
        end)

        return true, nil, 0, 0
    end

    local movementSpeed = tonumber(speed)

    if not movementSpeed or movementSpeed <= 0 then
        return false, "Movement failed: configured farm speed is not positive", 0, 0
    end

    local stepTime = tonumber(deltaTime)

    if not stepTime then
        return false, "Movement failed: movement time step is unreadable", 0, 0
    end

    local stepDistance = math.min(
        movementSpeed * math.max(stepTime, 0.01),
        distance
    )

    if stepDistance <= 0 then
        return false, "Movement failed: calculated step distance is zero", 0, 0
    end

    local movement = difference.Unit * stepDistance
    local beforePosition = playerRoot.Position

    local success, movementError = pcall(function()
        playerRoot.CFrame = playerRoot.CFrame + movement
        playerRoot.Velocity = Vector3.zero
    end)

    if not success then
        return false, "Movement failed: root CFrame assignment error: " .. tostring(movementError),
            stepDistance, 0
    end

    local afterPosition
    local verifySuccess, verifyError = pcall(function()
        afterPosition = playerRoot.Position
    end)

    if not verifySuccess or not afterPosition then
        return false, "Movement failed: could not read position after PivotTo: "
            .. tostring(verifyError), stepDistance, 0
    end

    local actualDistance = (afterPosition - beforePosition).Magnitude
    return true, nil, stepDistance, actualDistance
end

-- QUEST STATE
local function getEligibleQuest(level)
    level = tonumber(level)
    if not level then
        return nil
    end

    local selected = nil
    for _, quest in ipairs(FIRST_SEA_QUESTS) do
        if isMappedFirstSeaEnemy(quest.Enemy)
            and quest.Level <= level
            and (not selected or quest.Level > selected.Level) then
            selected = quest
        end
    end

    return selected
end

local function readPlayerLevel()
    if not LocalPlayer then
        return nil
    end

    local data = LocalPlayer:FindFirstChild("Data")
    if not data then
        return nil
    end

    local levelValue = data:FindFirstChild("Level")
    if not levelValue then
        return nil
    end

    local level = tonumber(levelValue.Value)
    if not level or level < 0 then
        return nil
    end

    return math.floor(level)
end

local function getNextQuestAfter(quest)
    if not quest then
        return nil
    end

    for _, candidate in ipairs(FIRST_SEA_QUESTS) do
        if candidate.Level > quest.Level then
            return candidate
        end
    end

    return nil
end

local function getQuestTargetParts(enemy)
    local humanoid = enemy:FindFirstChildOfClass("Humanoid")
    local root = enemy:FindFirstChild("HumanoidRootPart")

    if not root and enemy:IsA("Model") then
        root = enemy.PrimaryPart
    end

    if root and not root:IsA("BasePart") then
        root = nil
    end

    return humanoid, root
end

local function isMatchingQuestEnemyName(candidateName, quest)
    if type(candidateName) ~= "string"
        or not quest
        or not isMappedFirstSeaEnemy(quest.Enemy) then
        return false
    end

    local candidate = string.lower(candidateName)
    local selectedName = currentQuestTargetName

    if type(selectedName) ~= "string" or selectedName == "" or selectedName == "None" then
        selectedName = quest.Enemy
    end

    local selected = string.lower(selectedName)
    local fallback = string.lower(quest.Enemy)

    return candidate == selected
        or string.sub(candidate, 1, #selected) == selected
        or candidate == fallback
        or string.sub(candidate, 1, #fallback) == fallback
end

local function findQuestTarget(quest, maxDistance, playerRoot)
    if not quest then
        return nil, "No active quest target is selected"
    end

    -- Search the entire enemy folder, not just the configured NPC Range.
    -- A spawned target can be far away and should still be pursued directly.
    return findClosestLootTarget(
        1000000,
        playerRoot,
        function(enemy)
            return isMatchingQuestEnemyName(enemy.Name, quest)
        end,
        getQuestTargetParts
    )
end

local function isQuestTargetValid(target, quest, playerRoot, maxDistance)
    if not quest then
        return false
    end

    return isTargetValid(
        target,
        playerRoot,
        maxDistance,
        function(enemy)
            return isMatchingQuestEnemyName(enemy.Name, quest)
        end,
        getQuestTargetParts
    )
end

local function completeQuestIfReady(quest)
    local required = tonumber(quest and quest.RequiredKills)
    if not required or required <= 0 or questDefeatCount < required then
        return false
    end

    if questCompletionInteractionStarted then
        return true
    end

    questCompletionInteractionStarted = true
    stopLevelMovement()

    -- Stay on the quest selected by the user's entered level.
    -- Once its required defeats are reached, end this quest run and
    -- let runQuestFarm accept the same quest again after a short pause.
    acceptedQuestForProgress = nil
    progressionQuest = quest
    trackedQuestEnemy = nil
    trackedQuestHumanoid = nil
    trackedQuestEnemyWasAttacked = false
    currentLevelTarget = nil
    nextLevelTargetScan = 0
    nextQuestAttemptAt = os.clock() + 2

    updateQuestFarmStatus(
        quest,
        "Completed " .. tostring(questDefeatCount) .. "/" .. tostring(required)
        .. " defeats; repeating " .. quest.Enemy
    )

    return true
end

runQuestCombat = function(quest, playerRoot)
    if not quest or not playerRoot then
        return
    end

    if currentQuest ~= quest then
        restoreQuestTargetHitbox()
        currentQuest = quest
        currentQuestTargetName = quest.Enemy
        currentLevelTarget = nil
        nextLevelTargetScan = 0
    end

    if questDefeatQuest ~= quest then
        questDefeatQuest = quest
        questDefeatCount = 0
        trackedQuestEnemy = nil
        trackedQuestHumanoid = nil
        trackedQuestEnemyWasAttacked = false
        questCompletionInteractionStarted = false
    end

    -- Count a defeat only when the currently tracked NPC's Humanoid reaches zero health.
    -- This does not inspect quest UI text or any displayed number.
    if trackedQuestHumanoid and trackedQuestHumanoid.Health <= 0 then
        restoreQuestTargetHitbox()
        local defeatedName = trackedQuestEnemy and trackedQuestEnemy.Name or quest.Enemy
        if trackedQuestEnemyWasAttacked then
            questDefeatCount = questDefeatCount + 1
            updateQuestFarmStatus(
                quest,
                "Defeated " .. defeatedName .. " | "
                .. tostring(questDefeatCount) .. "/" .. tostring(quest.RequiredKills)
                .. " required"
            )
        end
        trackedQuestEnemy = nil
        trackedQuestHumanoid = nil
        trackedQuestEnemyWasAttacked = false
        currentLevelTarget = nil
        nextLevelTargetScan = 0

        if completeQuestIfReady(quest) then
            return
        end
    end

    local maxDistance = tonumber(UI.GetValue("zenith_level_range"))
    local movementSpeed = tonumber(UI.GetValue("zenith_level_speed"))
    local heightOffset = tonumber(UI.GetValue("zenith_level_height"))

    if not movementSpeed or movementSpeed <= 0 then
        updateQuestFarmStatus(quest, "Movement blocked: invalid Tween Speed setting")
        return
    end

    if not maxDistance or maxDistance <= 0 or heightOffset == nil then
        updateQuestFarmStatus(quest, "Movement blocked: invalid NPC Range or Above NPC Height setting")
        return
    end
    local now = os.clock()
    local targetSearchReason = nil

    if now >= nextLevelTargetScan
        or not isQuestTargetValid(currentLevelTarget, quest, playerRoot, maxDistance) then
        currentLevelTarget, targetSearchReason =
            findQuestTarget(quest, maxDistance, playerRoot)
        nextLevelTargetScan = now + TARGET_SCAN_INTERVAL
    end

    local deltaTime = math.min(now - lastMovementTime, 0.1)
    lastMovementTime = now

    if trackedQuestEnemy and trackedQuestEnemy ~= currentLevelTarget then
        restoreQuestTargetHitbox()
    end

    if not currentLevelTarget then
        if completeQuestIfReady(quest) then
            return
        end

        local spawnPosition = EnemyPositions[quest.Enemy]
        if typeof(spawnPosition) == "Vector3" then
            local spawnTargetPosition = spawnPosition + Vector3.new(0, heightOffset, 0)
            local spawnDistance = (spawnTargetPosition - playerRoot.Position).Magnitude

            if spawnDistance > 6 then
                local moved, movementError, requestedStep, actualStep = moveFarmStep(
                    playerRoot,
                    spawnTargetPosition,
                    movementSpeed,
                    deltaTime
                )

                if moved then
                    updateQuestFarmStatus(
                        quest,
                        "Enemy not spawned; traveling to " .. quest.Enemy .. " spawn",
                        quest.Enemy
                    )
                else
                    updateQuestFarmStatus(
                        quest,
                        "Spawn travel blocked: " .. tostring(movementError or "movement failed")
                        .. " | requested " .. tostring(math.floor((requestedStep or 0) * 10 + 0.5) / 10)
                        .. " studs, actual " .. tostring(math.floor((actualStep or 0) * 10 + 0.5) / 10)
                        .. " studs",
                        quest.Enemy
                    )
                end
            else
                pcall(function()
                    playerRoot.Velocity = Vector3.zero
                end)
                updateQuestFarmStatus(
                    quest,
                    "At " .. quest.Enemy .. " spawn; waiting for enemy to appear",
                    quest.Enemy
                )
            end
        else
            pcall(function()
                playerRoot.Velocity = Vector3.zero
            end)
            updateQuestFarmStatus(
                quest,
                "No saved spawn position for " .. quest.Enemy
                .. " | " .. tostring(targetSearchReason or "No valid target found"),
                quest.Enemy
            )
        end
        return
    end

    if trackedQuestEnemy ~= currentLevelTarget then
        restoreQuestTargetHitbox()
        trackedQuestEnemy = currentLevelTarget
        trackedQuestHumanoid = getQuestTargetParts(currentLevelTarget)
        trackedQuestEnemyWasAttacked = false
    end

    local targetHumanoid, targetRoot = getQuestTargetParts(currentLevelTarget)
    if not targetRoot or not targetHumanoid or targetHumanoid.Health <= 0 then
        restoreQuestTargetHitbox()
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        updateQuestFarmStatus(quest, "Target blocked: enemy Humanoid or root part is unavailable")
        return
    end

    enlargeQuestTargetHitbox(currentLevelTarget)
    local targetPosition = targetRoot.Position + Vector3.new(0, heightOffset, 0)
    updateQuestFarmStatus(quest, "Targeting enemy", currentLevelTarget.Name)
    local movementSucceeded, movementError, requestedStep, actualStep = moveFarmStep(
        playerRoot,
        targetPosition,
        movementSpeed,
        deltaTime
    )

    if not movementSucceeded then
        updateQuestFarmStatus(
            quest,
            tostring(movementError or "Movement step failed")
            .. " | requested " .. tostring(math.floor((requestedStep or 0) * 10 + 0.5) / 10)
            .. " studs, actual " .. tostring(math.floor((actualStep or 0) * 10 + 0.5) / 10)
            .. " studs",
            currentLevelTarget.Name
        )
        return
    end

    local movementSample =
        " | speed " .. tostring(movementSpeed)
        .. " | step requested " .. tostring(math.floor((requestedStep or 0) * 10 + 0.5) / 10)
        .. " studs, actual " .. tostring(math.floor((actualStep or 0) * 10 + 0.5) / 10)
        .. " studs"

    local distance = (targetPosition - playerRoot.Position).Magnitude
    if distance <= ATTACK_DISTANCE then
        local attackSent, attackState = attackTarget()
        if attackSent then
            if trackedQuestEnemy == currentLevelTarget then
                trackedQuestEnemyWasAttacked = true
            end
            updateQuestFarmStatus(
                quest,
                "In attack range; attempting to attack",
                currentLevelTarget.Name
            )
        elseif attackState == "Attack cooldown" then
            updateQuestFarmStatus(
                quest,
                "In attack range; waiting for attack cooldown",
                currentLevelTarget.Name
            )
        else
            updateQuestFarmStatus(
                quest,
                "Attack blocked: " .. tostring(attackState),
                currentLevelTarget.Name
            )
        end
    else
        updateQuestFarmStatus(
            quest,
            "Moving toward enemy",
            currentLevelTarget.Name
        )
    end

    setLevelStatus(lastLevelStatus .. movementSample)

    completeQuestIfReady(quest)
end

local function runQuestFarm(playerRoot)
    local actualLevel = readPlayerLevel()
    if not actualLevel then
        stopLevelMovement()
        updateQuestFarmStatus(nil, "Unable to detect your level at Data.Level; waiting for player data")
        return
    end

    detectedPlayerLevel = actualLevel

    if actualLevel >= 700 then
        stopLevelMovement()
        if isTraveling or isQuestInteractionActive then
            stopTravel()
        end
        acceptedQuestForProgress = nil
        progressionQuest = nil
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        activeFarmSystem = nil
        setFarmToggle("zenith_farm_enabled", false)
        setLevelStatus(
            "Can't run Level Farm: your level is too high (700+). Detected level: "
            .. tostring(actualLevel)
        )
        return
    end

    if not playerRoot then
        stopLevelMovement()
        updateQuestFarmStatus(nil, "Character is not ready; waiting for respawn")
        return
    end

    if getCurrentSea() ~= 1 then
        stopLevelMovement()
        updateQuestFarmStatus(nil, "Level Farm requires Sea 1")
        return
    end

    local levelQuest = getEligibleQuest(actualLevel)
    if not levelQuest then
        stopLevelMovement()
        updateQuestFarmStatus(nil, "No mapped quest is available for your detected level")
        return
    end

    if progressionQuest ~= levelQuest then
        local previousEnemy = progressionQuest and progressionQuest.Enemy or nil
        stopLevelMovement()
        acceptedQuestForProgress = nil
        progressionQuest = levelQuest
        questDefeatQuest = levelQuest
        questDefeatCount = 0
        trackedQuestEnemy = nil
        trackedQuestHumanoid = nil
        trackedQuestEnemyWasAttacked = false
        questCompletionInteractionStarted = false
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        nextQuestAttemptAt = 0

        if previousEnemy then
            updateQuestFarmStatus(
                levelQuest,
                "Level " .. tostring(actualLevel) .. " reached; switching from "
                .. previousEnemy .. " to " .. levelQuest.Enemy
            )
        end
    end

    if acceptedQuestForProgress then
        runQuestCombat(acceptedQuestForProgress, playerRoot)
        return
    end

    local quest = progressionQuest
    if not quest then
        stopLevelMovement()
        updateQuestFarmStatus(nil, "Unable to select a quest for your detected level")
        return
    end

    currentLevelTarget = nil
    nextLevelTargetScan = 0
    stopLevelMovement()
    updateQuestFarmStatus(
        quest,
        "Traveling to " .. quest.Giver
        .. " | detected level " .. tostring(actualLevel)
        .. " selected " .. quest.Enemy
    )

    local now = os.clock()
    if now >= nextQuestAttemptAt and not isTraveling and not isQuestInteractionActive then
        nextQuestAttemptAt = now + 8
        startQuestInteraction(quest)
    end
end

-- FARM
local function runMaterialFarm()
    local _, humanoid, playerRoot = getCharacter()

    if not playerRoot or not humanoid then
        stopMaterialMovement()
        setMaterialStatus("Character is not ready; waiting for respawn")
        return
    end

    if not selectedLootName then
        stopMaterialMovement()
        setMaterialStatus("Select a material first")
        return
    end

    local lootInfo = getSelectedLootInfo()
    local currentSea = getCurrentSea()

    if not currentSea then
        stopMaterialMovement()
        setMaterialStatus("Unable to identify current sea")
        return
    end

    if not lootInfo or lootInfo.Sea ~= currentSea then
        stopMaterialMovement()

        setMaterialStatus(
            "Your selected material requires Sea "
            .. tostring(lootInfo and lootInfo.Sea or "?")
        )

        return
    end

    local maxDistance = tonumber(UI.GetValue("zenith_range"))
    local movementSpeed = tonumber(UI.GetValue("zenith_speed"))
    local heightOffset = tonumber(UI.GetValue("zenith_height"))

    if not movementSpeed or movementSpeed <= 0 then
        setMaterialStatus("Movement blocked: invalid Material Speed setting")
        return
    end

    if not maxDistance or maxDistance <= 0 or heightOffset == nil then
        setMaterialStatus("Movement blocked: invalid Material Range or Height setting")
        return
    end

    local now = os.clock()

    if now >= nextTargetScan
        or not isTargetValid(currentTarget, playerRoot, maxDistance) then

        currentTarget = findClosestLootTarget(
            maxDistance,
            playerRoot
        )

        nextTargetScan = now + TARGET_SCAN_INTERVAL
    end

    local deltaTime = math.min(
        now - lastMovementTime,
        0.1
    )

    lastMovementTime = now

    if not currentTarget then
        pcall(function()
            playerRoot.Velocity = Vector3.zero
        end)
        setMaterialStatus("Searching for " .. selectedLootName)
        return
    end

    local target = currentTarget
    local targetRoot = target:FindFirstChild("HumanoidRootPart")
    local targetHumanoid = target:FindFirstChildOfClass("Humanoid")

    if not targetRoot or not targetHumanoid
        or targetHumanoid.Health <= 0 then

        currentTarget = nil
        nextTargetScan = 0
        return
    end

    local targetPosition = targetRoot.Position + Vector3.new(
        0,
        heightOffset,
        0
    )

    local distance = (targetPosition - playerRoot.Position).Magnitude

    local movementSucceeded, movementError, requestedStep, actualStep = moveFarmStep(
        playerRoot,
        targetPosition,
        movementSpeed,
        deltaTime
    )

    local movementSample =
        " | speed " .. tostring(movementSpeed)
        .. " | step requested " .. tostring(math.floor((requestedStep or 0) * 10 + 0.5) / 10)
        .. " studs, actual " .. tostring(math.floor((actualStep or 0) * 10 + 0.5) / 10)
        .. " studs"

    if not movementSucceeded then
        setMaterialStatus(
            "Movement blocked: " .. tostring(movementError or "movement step failed")
            .. movementSample
        )
        return
    end

    if distance <= ATTACK_DISTANCE then
        attackTarget()
    end

    setMaterialStatus(
        "Farming " .. selectedLootName
        .. " | Target: " .. target.Name
        .. movementSample
    )
end

-- RESET HELPERS
local function resetMaterialCombos()
    suppressComboCallback = true

    if sea1Combo then
        sea1Combo:SetValue(0)
    end

    if sea2Combo then
        sea2Combo:SetValue(0)
    end

    if sea3Combo then
        sea3Combo:SetValue(0)
    end

    suppressComboCallback = false

    selectedLootName = nil
    selectedLootSea = nil
    rebuildSelectedNPCs()

    currentTarget = nil
    nextTargetScan = 0
end

-- ZENITH HUB UI: UE STYLE ADAPTER
-- Uses the exact window/tab adapter from the supplied UI reference only.
UI = { Controls = {} }
local Library, Window, ZenithTab, TravelTab
local function makeZenithUI()
    -- Initialize the same adapter used by the supplied UI reference.
    -- This wrapper owns tab creation/visibility and does not enable a
    -- built-in Settings/config page.
    do
        local ok, err = pcall(function()
            local libraryUrl = "https://raw.githubusercontent.com/baseballmonkey03/Zenith-Hub/refs/heads/main/ui.hub"
            if type(httpget) ~= "function" then
                error("Matcha httpget() is unavailable")
            end

            local stamp = tostring(math.floor((os.clock and os.clock() or 0) * 1000000))
            local ueSource = httpget(libraryUrl .. "?_=" .. stamp)
            if type(ueSource) ~= "string" or ueSource == "" then
                error("The ui.hub download was empty. Check the GitHub raw URL and repository file.")
            end

            -- Strip Markdown fences if the repository file was pasted from a fenced code block.
            ueSource = ueSource:gsub("^%s*```[%w_-]*%s*\r?\n", "")
            ueSource = ueSource:gsub("\r?\n%s*```%s*$", "")

            local runtimeEnvironment = (type(getgenv) == "function" and getgenv()) or _G

            -- Unload the previous UI before clearing its published references.
            local previousUE = runtimeEnvironment.UELibrary or runtimeEnvironment.Library
            if previousUE and type(previousUE.Unload) == "function" then
                pcall(function() previousUE:Unload() end)
            end

            runtimeEnvironment.__ZENITH_UE_LIBRARY = nil
            runtimeEnvironment.UELibrary = nil
            runtimeEnvironment.Library = nil

            -- Matcha drops top-level return values from loadstring chunks;
            -- the UI library publishes itself through __ZENITH_UE_LIBRARY.
            local ueChunk = loadstring(ueSource, "Zenith Hub UI Library")
            if type(ueChunk) ~= "function" then
                error("Matcha could not compile the ui.hub source")
            end
            ueChunk()

            local UE = runtimeEnvironment.__ZENITH_UE_LIBRARY
                or runtimeEnvironment.UELibrary
                or runtimeEnvironment.Library
                or (_G and (_G.__ZENITH_UE_LIBRARY or _G.UELibrary or _G.Library))
            if type(UE) ~= "table" then
                error("UE library did not initialize. Check the Matcha console for a syntax/runtime error in ui.hub.")
            end

            local controls = {}

            local function roundingFor(step, explicit)
                if tonumber(explicit) then return math.max(0, math.floor(tonumber(explicit))) end
                step = tonumber(step) or 1
                if step >= 1 then return 0 end
                local decimals = tostring(step):match("%.(%d+)")
                return decimals and #decimals or 0
            end

            local function enhanceControl(id, control)
                if not control then return control end
                controls[id] = control
                control.Set = control.SetValue
                control.SetOptions = control.SetValues
                return control
            end

            local function makeTab(rawTab)
                local tab = { Raw = rawTab, Groups = {} }

                local function columnOf(info)
                    local column = tonumber(info and info.Column) or 1
                    return column == 2 and 2 or 1
                end

                local function groupFor(self, info)
                    local column = columnOf(info)
                    local group = self.Groups[column]
                    if not group then
                        if column == 2 then group = self.Raw:AddRightGroupbox("General")
                        else group = self.Raw:AddLeftGroupbox("General") end
                        self.Groups[column] = group
                    end
                    return group
                end

                function tab:AddSection(name, info)
                    local column = columnOf(info)
                    local group
                    if column == 2 then group = self.Raw:AddRightGroupbox(name)
                    else group = self.Raw:AddLeftGroupbox(name) end
                    self.Groups[column] = group
                    return group
                end

                function tab:AddToggle(id, info)
                    info = info or {}
                    local group = groupFor(self, info)
                    local toggle = group:AddToggle(id, {
                        Text = info.Text or id,
                        Default = info.Default == true,
                        Callback = info.Callback,
                        Tooltip = info.Description,
                        Risky = info.Risky == true,
                    })
                    enhanceControl(id, toggle)
                    if info.Keybind == true then
                        local picker = toggle:AddKeyPicker(id .. "_keybind", {
                            Text = (info.Text or id) .. " key",
                            Default = "None",
                            Mode = "Toggle",
                            SyncToggleState = true,
                        })
                        enhanceControl(id .. "_keybind", picker)
                    end
                    return toggle
                end

                function tab:AddSlider(id, info)
                    info = info or {}
                    local step = tonumber(info.Step) or 1
                    local minimum = tonumber(info.Min) or 0
                    local maximum = tonumber(info.Max) or 100
                    local callback = info.Callback
                    local slider
                    local function changed(value)
                        local snapped = minimum + math.floor(((value - minimum) / step) + 0.5) * step
                        if snapped < minimum then snapped = minimum end
                        if snapped > maximum then snapped = maximum end
                        if slider then slider.Value = snapped end
                        if callback then callback(snapped) end
                    end
                    slider = groupFor(self, info):AddSlider(id, {
                        Text = info.Text or id,
                        Default = info.Default,
                        Min = minimum,
                        Max = maximum,
                        Rounding = roundingFor(step, info.Decimals),
                        Suffix = info.Suffix or "",
                        Callback = changed,
                        Tooltip = info.Description,
                    })
                    return enhanceControl(id, slider)
                end

                function tab:AddDropdown(id, info)
                    info = info or {}
                    local dropdown = groupFor(self, info):AddDropdown(id, {
                        Text = info.Text or id,
                        Default = info.Default,
                        Values = info.Options or info.Values or {},
                        Multi = info.Multi == true,
                        AllowNull = info.AllowNull == true,
                        Callback = info.Callback,
                        Tooltip = info.Description,
                        MaxVisible = info.MaxVisible,
                    })
                    if info.MaxVisible then dropdown.MaxVisible = tonumber(info.MaxVisible) end
                    return enhanceControl(id, dropdown)
                end

                function tab:AddButton(id, info)
                    info = info or {}
                    local button = groupFor(self, info):AddButton({
                        Text = info.Text or id,
                        Func = info.Callback,
                        Tooltip = info.Description,
                        DoubleClick = info.DoubleClick == true,
                    })
                    return enhanceControl(id, button)
                end

                function tab:AddPriorityList(id, info)
                    info = info or {}
                    local group = groupFor(self, info)
                    local options = info.Options or {}
                    local selected = {}
                    for index, value in ipairs(info.Default or options) do selected[index] = value end
                    local pickers = {}
                    local changing = false

                    local function emit()
                        if info.Callback then
                            local order = {}
                            for index = 1, #options do order[index] = selected[index] end
                            info.Callback(order)
                        end
                    end

                    for index = 1, #options do
                        local slot = index
                        local oldValue = selected[slot]
                        local picker
                        picker = group:AddDropdown(id .. "_" .. tostring(slot), {
                            Text = (info.Text or id) .. " " .. tostring(slot),
                            Default = selected[slot],
                            Values = options,
                            Callback = function(value)
                                if changing then return end
                                local previous = selected[slot]
                                local duplicate = nil
                                for other = 1, #selected do
                                    if other ~= slot and selected[other] == value then duplicate = other break end
                                end
                                selected[slot] = value
                                if duplicate then
                                    selected[duplicate] = previous
                                    if pickers[duplicate] then pickers[duplicate].Value = previous end
                                end
                                oldValue = value
                                emit()
                            end,
                            Tooltip = info.Description,
                        })
                        pickers[slot] = picker
                        enhanceControl(id .. "_" .. tostring(slot), picker)
                    end

                    local list = { Pickers = pickers, Value = selected }
                    function list:SetValue(order)
                        if type(order) ~= "table" then return self end
                        changing = true
                        for index = 1, math.min(#order, #pickers) do
                            selected[index] = order[index]
                            pickers[index].Value = order[index]
                        end
                        changing = false
                        emit()
                        return self
                    end
                    function list:SetValues(values)
                        for _, picker in ipairs(pickers) do picker:SetValues(values or {}) end
                        return self
                    end
                    list.SetOptions = list.SetValues
                    controls[id] = list
                    return list
                end

                function tab:ShowTab()
                    if self.Raw and self.Raw.ShowTab then self.Raw:ShowTab() end
                    return self
                end

                return tab
            end

            local Adapter = { Raw = UE, Controls = controls, Windows = {} }

            local function makePopup(adapter, info)
                info = info or {}
                local raw = adapter.Raw:CreateWindow({
                    Title = info.Title or "Settings",
                    Width = info.Width or 520,
                    Height = info.Height or 500,
                    AutoShow = false,
                    Center = true,
                    Popup = true,
                    ZBase = 200,
                })
                adapter.Raw.Toggled = true
                local page = makeTab(raw:AddTab(info.Title or "Settings"))
                local popup = { Raw = raw }
                function popup:AddSection(...) return page:AddSection(...) end
                function popup:AddToggle(...) return page:AddToggle(...) end
                function popup:AddSlider(...) return page:AddSlider(...) end
                function popup:AddDropdown(...) return page:AddDropdown(...) end
                function popup:AddButton(...) return page:AddButton(...) end
                function popup:AddPriorityList(...) return page:AddPriorityList(...) end
                function popup:Show() raw:Show() return self end
                function popup:Hide() raw:Hide() return self end
                function popup:Set(id, value)
                    local control = controls[id]
                    if control and control.SetValue then control:SetValue(value)
                    elseif control and control.Set then control:Set(value) end
                    return self
                end
                return popup
            end

            function Adapter:CreateWindow(info)
                info = info or {}
                local accent = info.Theme and info.Theme.Colors and info.Theme.Colors.Accent
                if accent then self.Raw.AccentColor = accent end
                if info.ConfigFile or info.SettingsFile then
                    self.Raw.SettingsFile = (info.ConfigFile or info.SettingsFile) .. ".ui.json"
                end
                local raw = self.Raw:CreateWindow({
                    Title = info.Title or "laced.club",
                    Width = info.Width or 540,
                    Height = info.Height or 430,
                    AutoShow = true,
                    Center = true,
                    SettingsTab = false,
                    BuiltInSettings = false,
                })
                local window = {
                    Raw = raw,
                    Tabs = {},
                    Indicator = { SetVisible = function() end },
                    Config = { IndicatorEnabled = false },
                    _lastMenuDown = false,
                }

                local configFolder = tostring(info.ConfigFolder or "laced_club_configs")
                local selectedConfig = ""
                local function safeConfigName(name)
                    name = tostring(name or ""):gsub("[^%w%._%- ]", "_"):gsub("^%s+", ""):gsub("%s+$", "")
                    if name == "" then name = "default" end
                    return name:sub(1, 64)
                end
                local function ensureConfigFolder()
                    pcall(function()
                        if not isfolder(configFolder) then makefolder(configFolder) end
                    end)
                end
                local function configPathFor(name)
                    return configFolder .. "/" .. safeConfigName(name) .. ".json"
                end
                local function listConfigNames()
                    ensureConfigFolder()
                    local names = {}
                    local ok, files = pcall(listfiles, configFolder)
                    if ok and type(files) == "table" then
                        for _, path in ipairs(files) do
                            local fileName = tostring(path):match("([^/\\]+)%.json$")
                            if fileName then table.insert(names, fileName) end
                        end
                    end
                    table.sort(names)
                    return names
                end
                local configPath = configPathFor("default")
                local function configValue(control)
                    if not control then return nil end
                    local kind = control.Type
                    if kind == "Toggle" then return control.Value == true end
                    if kind == "Slider" then return tonumber(control.Value) end
                    if kind == "KeyPicker" then
                        return type(control.Value) == "string" and control.Value or "None"
                    end
                    if kind == "Dropdown" then
                        if control.Multi then
                            local out = {}
                            for key, value in pairs(control.Value or {}) do
                                if type(key) == "string" then out[key] = value == true end
                            end
                            return out
                        end
                        return type(control.Value) == "string" and control.Value or nil
                    end
                    return nil
                end
                local function saveFeatureConfig(name)
                    name = safeConfigName(name or selectedConfig)
                    ensureConfigFolder()
                    local path = configPathFor(name)
                    local data = { version = 4, controls = {}, name = name }
                    local saved = 0
                    for id, control in pairs(controls) do
                        local value = configValue(control)
                        if value ~= nil then data.controls[id] = value; saved = saved + 1 end
                    end
                    local ok, err = pcall(function()
                        local http = game:GetService("HttpService")
                        writefile(path, http:JSONEncode(data))
                    end)
                    if ok then
                        selectedConfig = name
                        configPath = path
                        window.Config.File = path
                    end
                    return ok
                end
                local function loadFeatureConfig(name)
                    name = safeConfigName(name or selectedConfig)
                    local path = configPathFor(name)
                    local wasVisible = raw.Visible
                    local wasToggled = self.Raw.Toggled
                    local ok, data = pcall(function()
                        local http = game:GetService("HttpService")
                        return http:JSONDecode(readfile(path))
                    end)
                    if not ok or type(data) ~= "table" or data.version ~= 4 or type(data.controls) ~= "table" then
                        return false
                    end
                    local loaded = 0
                    local toggleStates = {}
                    for id, value in pairs(data.controls) do
                        local control = controls[id]
                        if control and control.Type == "Toggle" and type(value) == "boolean" then
                            toggleStates[id] = value
                        elseif control and control.SetValue then
                            local applied = pcall(function() control:SetValue(value) end)
                            if applied then loaded = loaded + 1 end
                        end
                    end
                    local previous = {}
                    for id, value in pairs(toggleStates) do
                        local control = controls[id]
                        if control then
                            previous[id] = control.Value == true
                            control.Value = value
                        end
                    end
                    for id, value in pairs(toggleStates) do
                        local control = controls[id]
                        if control and previous[id] ~= value then
                            pcall(function() if control.Callback then control.Callback(value) end end)
                            pcall(function() if control.Changed then control.Changed(value) end end)
                        end
                    end
                    for id, value in pairs(toggleStates) do
                        local control = controls[id]
                        if control then control.Value = value end
                        loaded = loaded + 1
                    end
                    raw.Visible = wasVisible
                    self.Raw.Toggled = wasToggled
                    raw._visibilityDirty = true
                    selectedConfig = name
                    configPath = path
                    window.Config.File = path
                    return true
                end
                local function refreshConfigList(dropdown)
                    local names = listConfigNames()
                    if dropdown and dropdown.SetValues then
                        pcall(function() dropdown:SetValues(names) end)
                    end
                    if selectedConfig == "" and names[1] then selectedConfig = names[1] end
                    return names
                end
                window.Config = {
                    IndicatorEnabled = false,
                    File = configPath,
                    Folder = configFolder,
                    Save = function(name) return saveFeatureConfig(name) end,
                    Load = function(name) return loadFeatureConfig(name) end,
                }

                function window:AddTab(name)
                    local tab = makeTab(raw:AddTab(name))
                    self.Tabs[name] = tab
                    return tab
                end

                function window:Set(id, value)
                    local control = controls[id]
                    if control and control.SetValue then control:SetValue(value)
                    elseif control and control.Set then control:Set(value) end
                    return self
                end

                function window:CreatePopup(popupInfo)
                    return makePopup(Adapter, popupInfo)
                end

                function window:Show() raw:Show() return self end
                function window:Hide() raw:Hide() return self end
                function window:SetVisible(value) if value then raw:Show() else raw:Hide() end return self end

                function window:Step()
                    return self
                end

                table.insert(Adapter.Windows, window)

                if self.Raw.Configs then
                    window.Config.Folder = self.Raw.Configs.Folder
                    window.Config.Save = self.Raw.Configs.Save
                    window.Config.Load = self.Raw.Configs.Load
                end
                return window
            end

            Library = Adapter
        end)
        if not ok or not Library then
            warn("Failed to load UE UI: " .. tostring(err))
            return
        end
    end

    if type(Library) ~= "table" then
        error("UI adapter did not initialize")
    end

    Window = Library:CreateWindow({
        Title = "Zenith Hub",
        Columns = 2,
        Divider = true,
        BuiltInIndicatorToggle = false,
        Width = 600,
        Height = 570,
        Theme = { Colors = { Accent = Color3.fromRGB(220, 35, 35) } }
    })

    ZenithTab = Window:AddTab("Main")
    TravelTab = Window:AddTab("Travel")

    -- The adapter returns tab wrappers; groupboxes belong to their Raw tabs.
    local left = ZenithTab.Raw:AddLeftGroupbox("LEVEL FARM")
    local right = ZenithTab.Raw:AddRightGroupbox("MATERIAL FARM")
    local travel = TravelTab.Raw:AddLeftGroupbox("TRAVEL")

    local function register(id, control)
        UI.Controls[id] = control
        return control
    end
    local function addToggle(group, id, text, default, callback, keybind)
        local toggle = group:AddToggle(id, {
            Text = text,
            Default = default == true,
            Callback = callback,
        })
        register(id, toggle)
        if keybind then
            local picker = toggle:AddKeyPicker(id .. "_keybind", {
                Text = text .. " key",
                Default = keybind,
                Mode = "Hold",
                SyncToggleState = false,
            })
            register(id .. "_keypicker", picker)
        end
        return toggle
    end
    local function addSlider(group, id, text, min, max, default, suffix, callback)
        local control = group:AddSlider(id, {
            Text = text, Min = min, Max = max, Default = default,
            Rounding = 0, Suffix = suffix or "",
            Callback = callback,
        })
        return register(id, control)
    end
    local function addStatus(group, id, text, initial)
        local control = group:AddInput(id, {
            Text = text,
            Default = tostring(initial or "Ready"),
            Finished = false,
            ClearTextOnFocus = false,
        })
        return register(id, control)
    end

    -- Level Farm
    addToggle(left, "zenith_farm_enabled", "Enable Level Farm", false, function(enabled)
        if suppressFarmToggleCallbacks then return end
        if enabled then
            activeFarmSystem = "level"
            setFarmToggle("zenith_material_farm_enabled", false)
            setLevelStatus("Reading your actual level | Level Farm enabled")
        elseif activeFarmSystem == "level" then
            activeFarmSystem = nil
            stopLevelMovement()
            setLevelStatus("Level Farm disabled")
        end
    end, "F")
    addSlider(left, "zenith_level_range", "NPC Range", 10, 5000, DEFAULT_RANGE)
    addSlider(left, "zenith_level_speed", "Tween Speed", 5, 100, DEFAULT_SPEED)
    addSlider(left, "zenith_quest_travel_speed", "Questgiver Tween", 5, 100, DEFAULT_QUEST_TWEEN_SPEED)
    addSlider(left, "zenith_level_height", "Above NPC Height", 0, 30, DEFAULT_HEIGHT)
    addToggle(left, "zenith_big_hitbox", "Big Hitbox", false, function(enabled)
        questHitboxEnabled = enabled == true
        if not questHitboxEnabled then
            restoreQuestTargetHitbox()
        end
    end)
    left:AddButton({ Text = "Reset Level Farm Settings", Func = function()
        setFarmToggle("zenith_farm_enabled", false)
        if activeFarmSystem == "level" then activeFarmSystem = nil end
        if isQuestInteractionActive then stopTravel() end
        detectedPlayerLevel = nil
        progressionQuest = nil
        acceptedQuestForProgress = nil
        questCompletionInteractionStarted = false
        UI.SetValue("zenith_level_range", DEFAULT_RANGE)
        UI.SetValue("zenith_level_speed", DEFAULT_SPEED)
        UI.SetValue("zenith_quest_travel_speed", DEFAULT_QUEST_TWEEN_SPEED)
        UI.SetValue("zenith_level_height", DEFAULT_HEIGHT)
        UI.SetValue("zenith_big_hitbox", false)
        questHitboxEnabled = false
        questHitboxSize = DEFAULT_HITBOX_SIZE
        restoreQuestTargetHitbox()
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        setLevelStatus("Level Farm settings reset | Level will be detected automatically")
    end })

    -- Material Farm
    addToggle(right, "zenith_material_farm_enabled", "Enable Material Farm", false, function(enabled)
        if suppressFarmToggleCallbacks then return end
        if enabled then
            activeFarmSystem = "material"
            setFarmToggle("zenith_farm_enabled", false)
            if isQuestInteractionActive then stopTravel() end
            stopMaterialMovement()
            setMaterialStatus((selectedLootName or "No material") .. " | Material Farm enabled")
        elseif activeFarmSystem == "material" then
            activeFarmSystem = nil
            stopMaterialMovement()
            setMaterialStatus((selectedLootName or "No material") .. " | Material Farm disabled")
        end
    end, "M")

    local function addMaterialDropdown(id, text, values, sea)
        local control = right:AddDropdown(id, {
            Text = text,
            Values = values,
            Default = nil,
            AllowNull = true,
            Multi = false,
            MaxVisible = 6,
            Tooltip = "Choose a material available in Sea " .. tostring(sea),
            Callback = function(value)
                if type(value) == "table" then
                    for name, selected in pairs(value) do
                        if selected then selectMaterial(sea, name, control); return end
                    end
                elseif value then
                    selectMaterial(sea, value, control)
                end
            end,
        })
        register(id, control)
        return control
    end
    sea1Combo = addMaterialDropdown("zenith_sea1_materials", "SEA 1  |  MATERIAL", SEA1_MATERIALS, 1)
    sea2Combo = addMaterialDropdown("zenith_sea2_materials", "SEA 2  |  MATERIAL", SEA2_MATERIALS, 2)
    sea3Combo = addMaterialDropdown("zenith_sea3_materials", "SEA 3  |  MATERIAL", SEA3_MATERIALS, 3)
    addSlider(right, "zenith_range", "Material Range", 10, 5000, DEFAULT_RANGE)
    addSlider(right, "zenith_speed", "Material Speed", 5, 150, DEFAULT_SPEED)
    addSlider(right, "zenith_height", "Material Height", 0, 30, DEFAULT_HEIGHT)
    right:AddButton({ Text = "Scan Material Target", Func = function()
        local currentSea = getCurrentSea()
        local lootInfo = selectedLootName and getSelectedLootInfo()
        local _, _, playerRoot = getCharacter()
        if not selectedLootName then setMaterialStatus("Select a material first"); return end
        if not currentSea or not lootInfo or lootInfo.Sea ~= currentSea then setMaterialStatus("Wrong sea for selected material"); return end
        if not playerRoot then setMaterialStatus("Character is not ready"); return end
        local range = UI.GetValue("zenith_range") or DEFAULT_RANGE
        local target = findClosestLootTarget(range, playerRoot)
        if target then
            currentTarget = target
            nextTargetScan = os.clock() + TARGET_SCAN_INTERVAL
            setMaterialStatus("Found: " .. target.Name)
        else
            setMaterialStatus("No matching material NPC in range")
        end
    end })
    right:AddButton({ Text = "Reset Material Farm Settings", Func = function()
        setFarmToggle("zenith_material_farm_enabled", false)
        if activeFarmSystem == "material" then activeFarmSystem = nil end
        resetMaterialCombos()
        UI.SetValue("zenith_range", DEFAULT_RANGE)
        UI.SetValue("zenith_speed", DEFAULT_SPEED)
        UI.SetValue("zenith_height", DEFAULT_HEIGHT)
        currentTarget = nil
        nextTargetScan = 0
        setMaterialStatus("No material selected | Material Farm settings reset")
    end })

    -- Travel
    addSlider(travel, "zenith_travel_speed", "Travel Speed", 25, 100, DEFAULT_TRAVEL_SPEED)
    travel:AddButton({ Text = "Travel to Selected Material", Func = function() travelToSelectedMaterial() end })
    travel:AddButton({ Text = "Stop Travel", Func = function() stopTravel() end })
    addToggle(travel, "zenith_material_travel_key_enabled", "Travel Key Enabled", true, nil)
    addToggle(travel, "zenith_stop_travel_key_enabled", "Stop Travel Key Enabled", true, nil)

    -- Keybind compatibility objects keep the existing hotkey logic intact.
    local keyMap = { F=0x46, M=0x4D, T=0x54, X=0x58, None=0 }
    local function makeKeybind(id, defaultKey)
        local picker = UI.Controls[id .. "_keypicker"]
        if not picker then
            -- Standalone picker for travel hotkeys.
            local host = travel
            picker = host:AddKeyPicker(id .. "_keypicker", {
                Text = id == "zenith_material_travel_key" and "Travel key" or "Stop Travel key",
                Default = defaultKey,
                Mode = "Hold",
            })
            register(id .. "_keypicker", picker)
        end
        local object = {}
        function object:GetKeyName()
            local value = picker.Value
            if value == nil then value = defaultKey or "None" end
            local name = tostring(value):gsub("Enum%.KeyCode%.", "")
            return name
        end
        function object:GetKey()
            local value = picker.Value
            if type(value) == "number" then
                return value
            end
            local name = self:GetKeyName()
            return keyMap[string.upper(name)] or tonumber(name) or 0
        end
        function object:SetKey(value)
            for name, code in pairs(keyMap) do
                if code == value then picker:SetValue(name); return end
            end
        end
        function object:IsEnabled()
            local code = self:GetKey()
            if code == 0 then return false end
            return iskeypressed(code)
        end
        function object:AddToHotkey() return self end
        return object
    end
    farmKeybind = makeKeybind("zenith_farm_enabled", "F")
    materialFarmKeybind = makeKeybind("zenith_material_farm_enabled", "M")
    materialTravelKeybind = makeKeybind("zenith_material_travel_key", "T")
    stopMaterialTravelKeybind = makeKeybind("zenith_stop_travel_key", "X")

    -- Explicitly select Main as the startup page; the tab system switches
    -- pages when the user clicks Travel.
    if ZenithTab and ZenithTab.ShowTab then
        ZenithTab:ShowTab()
    end
end

function UI.GetValue(id)
    local control = UI.Controls[id]
    if not control then return nil end
    local value = control.Value
    if type(value) == "table" then
        for name, selected in pairs(value) do if selected then return name end end
    end
    return value
end
function UI.SetValue(id, value)
    local control = UI.Controls[id]
    if control and control.SetValue then
        control:SetValue(value)
    elseif control and control.Set then
        control:Set(value)
    end
end

local uiOk, uiError = pcall(makeZenithUI)
if not uiOk then
    pcall(function() notify("Zenith Hub UI failed to initialize: " .. tostring(uiError), "Zenith Hub", 5) end)
end

-- MAIN LOOP
local function readBindingKey(keybind, previousKey)
    local currentKey = nil

    if keybind then
        pcall(function()
            currentKey = keybind:GetKey()
        end)
    end

    if currentKey == nil then
        return previousKey
    end

    return currentKey
end

local function getBindingName(keybind)
    if not keybind then
        return "none"
    end

    local success, name = pcall(function()
        return keybind:GetKeyName()
    end)

    if not success or name == nil then
        return "none"
    end

    return string.lower(tostring(name):gsub("Enum%.KeyCode%.", ""))
end

local function acceptDistinctKey(
    keybind,
    candidate,
    previousKey,
    otherKeys,
    otherKeybinds,
    label
)
    if candidate ~= previousKey then
        local candidateName = getBindingName(keybind)
        for index, otherKey in ipairs(otherKeys) do
            local nameMatches = otherKeybinds[index]
                and candidateName == getBindingName(otherKeybinds[index])

            if candidate == otherKey or nameMatches then
                if keybind then
                    keybind:SetKey(previousKey)
                end

                local conflictMessage = label .. " key conflicts with another action"
                if label == "Level Farm" then
                    setLevelStatus(conflictMessage)
                elseif label == "Material Farm" then
                    setMaterialStatus(conflictMessage)
                else
                    setStatus(conflictMessage)
                end
                return previousKey
            end
        end
    end

    return candidate
end

while true do
    task.wait(MAIN_LOOP_INTERVAL)

    acceptedFarmKey = acceptDistinctKey(
        farmKeybind,
        readBindingKey(farmKeybind, acceptedFarmKey),
        acceptedFarmKey,
        { acceptedMaterialKey, acceptedTravelKey, acceptedStopTravelKey },
        { materialFarmKeybind, materialTravelKeybind, stopMaterialTravelKeybind },
        "Level Farm"
    )
    acceptedMaterialKey = acceptDistinctKey(
        materialFarmKeybind,
        readBindingKey(materialFarmKeybind, acceptedMaterialKey),
        acceptedMaterialKey,
        { acceptedFarmKey, acceptedTravelKey, acceptedStopTravelKey },
        { farmKeybind, materialTravelKeybind, stopMaterialTravelKeybind },
        "Material Farm"
    )
    acceptedTravelKey = acceptDistinctKey(
        materialTravelKeybind,
        readBindingKey(materialTravelKeybind, acceptedTravelKey),
        acceptedTravelKey,
        { acceptedFarmKey, acceptedMaterialKey, acceptedStopTravelKey },
        { farmKeybind, materialFarmKeybind, stopMaterialTravelKeybind },
        "Travel"
    )
    acceptedStopTravelKey = acceptDistinctKey(
        stopMaterialTravelKeybind,
        readBindingKey(stopMaterialTravelKeybind, acceptedStopTravelKey),
        acceptedStopTravelKey,
        { acceptedFarmKey, acceptedMaterialKey, acceptedTravelKey },
        { farmKeybind, materialFarmKeybind, materialTravelKeybind },
        "Stop Travel"
    )

    local travelDown = false
    local stopTravelDown = false
    local levelKeyDown = false
    local levelKeyActive = activeFarmSystem == "level"
    local materialKeyActive = false
    local robloxWindowActive = false

    pcall(function()
        robloxWindowActive = isrbxactive()

        if robloxWindowActive then
            levelKeyDown = farmKeybind and farmKeybind:IsEnabled() or false
            materialKeyActive = materialFarmKeybind and materialFarmKeybind:IsEnabled() or false
            travelDown = materialTravelKeybind
                and materialTravelKeybind:IsEnabled()
                and UI.GetValue("zenith_material_travel_key_enabled")
            stopTravelDown = stopMaterialTravelKeybind
                and stopMaterialTravelKeybind:IsEnabled()
                and UI.GetValue("zenith_stop_travel_key_enabled")
        end
    end)

    if travelDown and not travelKeyWasDown then
        travelToSelectedMaterial()
    end

    if stopTravelDown and not stopTravelKeyWasDown then
        stopTravel()
    end

    travelKeyWasDown = travelDown
    stopTravelKeyWasDown = stopTravelDown

    -- Level Farm uses tap-to-toggle: one press enables it, the next disables it.
    if levelKeyDown and not lastFarmKeyDown then
        if activeFarmSystem == "level" then
            activeFarmSystem = nil
            setFarmToggle("zenith_farm_enabled", false)
            if isTraveling or isQuestInteractionActive then
                stopTravel()
            else
                stopLevelMovement()
            end
            setLevelStatus("Level Farm disabled")
        else
            activeFarmSystem = "level"
            stopMaterialMovement()
            setFarmToggle("zenith_material_farm_enabled", false)
            setFarmToggle("zenith_farm_enabled", true)
            setLevelStatus("Reading your actual level | Level Farm enabled")
        end
    end
    lastFarmKeyDown = levelKeyDown
    levelKeyActive = activeFarmSystem == "level"

    if materialKeyActive and not lastMaterialKeyActive then
        activeFarmSystem = "material"
        stopMaterialMovement()
        setFarmToggle("zenith_farm_enabled", false)
        setFarmToggle("zenith_material_farm_enabled", true)
        if isQuestInteractionActive then
            stopTravel()
        end
        setMaterialStatus(
            (selectedLootName or "No material") .. " | Material Farm enabled"
        )
    elseif not materialKeyActive and lastMaterialKeyActive
        and activeFarmSystem == "material" then
        activeFarmSystem = nil
        setFarmToggle("zenith_material_farm_enabled", false)
        setMaterialStatus(
            (selectedLootName or "No material") .. " | Material Farm disabled"
        )
    end

    lastFarmKeyActive = levelKeyActive
    lastMaterialKeyActive = materialKeyActive

    if not robloxWindowActive then
        if activeFarmSystem == "level" then
            activeFarmSystem = nil
            setFarmToggle("zenith_farm_enabled", false)
            setLevelStatus("Level Farm paused; focus Roblox to resume")
        elseif activeFarmSystem == "material" then
            activeFarmSystem = nil
            setFarmToggle("zenith_material_farm_enabled", false)
            setMaterialStatus("Material Farm paused; focus Roblox to resume")
        end
    end

    if getCurrentSea() ~= lastKnownSea then
        lastKnownSea = getCurrentSea()
        currentTarget = nil
        nextTargetScan = 0
        currentLevelTarget = nil
        nextLevelTargetScan = 0
        if lastKnownSea then
            setStatus("Detected Sea " .. tostring(lastKnownSea))
        else
            setStatus("Current sea could not be identified")
        end
    end

    if failedUntilKeyOff and not levelKeyActive and not materialKeyActive then
        failedUntilKeyOff = false
    end

    local farmEnabled = activeFarmSystem ~= nil and not failedUntilKeyOff
    if farmEnabled then
        wasEnabled = true

        if not isTraveling and not isQuestInteractionActive then
            local farmSuccess, farmError = pcall(function()
                if activeFarmSystem == "level" then
                    local _, _, playerRoot = getCharacter()
                    runQuestFarm(playerRoot)
                elseif activeFarmSystem == "material" then
                    runMaterialFarm()
                end
            end)

            if not farmSuccess then
                stopMovement()
                failedUntilKeyOff = true
                activeFarmSystem = nil
                setFarmToggle("zenith_farm_enabled", false)
                setFarmToggle("zenith_material_farm_enabled", false)
                wasEnabled = false
                setLevelStatus("Level Farm error: " .. tostring(farmError))
                setMaterialStatus("Material Farm error: " .. tostring(farmError))
            end
        end
    elseif wasEnabled then
        if isQuestInteractionActive then
            stopTravel()
        end
        stopMovement()
        wasEnabled = false
        setLevelStatus("Level Farm disabled")
        setMaterialStatus(
            (selectedLootName or "No material") .. " | Material Farm disabled"
        )
    end
end
