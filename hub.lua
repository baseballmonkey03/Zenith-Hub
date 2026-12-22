-- ZENITH HUB - LOOT FARM

-- SETTINGS
local DEFAULT_RANGE = 500
local DEFAULT_SPEED = 35
local DEFAULT_HEIGHT = 5
local DEFAULT_TRAVEL_SPEED = 250

local ATTACK_DISTANCE = 8
local ATTACK_COOLDOWN = 0.2

local MAIN_LOOP_INTERVAL = 0.05
local TARGET_SCAN_INTERVAL = 0.20

-- TRAVEL SETTINGS
local TRAVEL_STEP_TIME = 0.01
local TRAVEL_HEIGHT_OFFSET = 2

local TRAVEL_STOP_TOKEN = 0
local isTraveling = false
local travelGeneration = 0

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
        Island = "Port Town"
    },

    ["Leather"] = {
        Sea = 3,
        NPCs = {
            "Pirate Millionaire",
            "Pistol Billionaire"
        },
        Island = "Port Town"
    },

    ["Magma Ore"] = {
        Sea = 2,
        NPCs = {"Magma Ninja"},
        Island = "Hot and Cold"
    },

    ["Dragon Scale"] = {
        Sea = 3,
        NPCs = {"Dragon Crew Warrior"},
        Island = "Hydra Island"
    },

    ["Angel Wings"] = {
        Sea = 1,
        NPCs = {"God's Guard"},
        Island = "Upper Skylands"
    },

    ["Fish Tail"] = {
        Sea = 3,
        NPCs = {"Fishman Captain"},
        Island = "Floating Turtle"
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
    "-- Select Sea 1 Material --",
    "Angel Wings - Upper Skylands - God's Guard"
}

local SEA2_MATERIALS = {
    "-- Select Sea 2 Material --",
    "Magma Ore - Hot and Cold - Magma Ninja",
    "Mystic Droplet - Forgotten Island - Sea Soldier",
    "Vampire Fang - Graveyard - Vampire",
    "Ectoplasm - Cursed Ship - Ship Deckhand",
    "Radioactive Material - Kingdom of Rose - Factory Staff"
}

local SEA3_MATERIALS = {
    "-- Select Sea 3 Material --",
    "Mini Tusk - Floating Turtle - Mythological Pirate",
    "Bones - Haunted Castle - Reborn Skeleton",
    "Nightmare Catcher - Haunted Castle - Reborn Skeleton",
    "Scrap Metal - Port Town - Pirate Millionaire, Pistol Billionaire",
    "Leather - Port Town - Pirate Millionaire, Pistol Billionaire",
    "Dragon Scale - Hydra Island - Dragon Crew Warrior",
    "Fish Tail - Floating Turtle - Fishman Captain",
    "Demonic Wisp - Haunted Castle - Demonic Soul",
    "Conjured Cocao - Sea of Treats - Chocolate Bar Battler"
}

-- SERVICES
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

-- STATE
local selectedLootName = nil
local selectedNPCs = {}
local selectedNPCSet = {}

local currentTarget = nil
local nextTargetScan = 0

local lastAttack = 0
local lastMovementTime = os.clock()

local farmKeybind = nil
local wasEnabled = false
local failedUntilKeyOff = false

local lastStatus = nil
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

    pcall(function()
        notify(message, "Zenith Hub", 3)
    end)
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
local function stopMovement()
    currentTarget = nil
    nextTargetScan = 0

    local _, _, root = getCharacter()

    if root then
        pcall(function()
            root.Velocity = Vector3.zero
        end)
    end
end

-- MATERIAL SELECTION
local function rebuildSelectedNPCs()
    selectedNPCs = {}
    selectedNPCSet = {}

    if not selectedLootName then
        return
    end

    local lootInfo = LOOT_DATABASE[selectedLootName]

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

    if not displayText or displayText:sub(1, 2) == "--" then
        selectedLootName = nil
        rebuildSelectedNPCs()

        currentTarget = nil
        nextTargetScan = 0

        setStatus("No material selected")
        return
    end

    local materialName = displayText:match("^(.-) %- ")

    if not materialName or not LOOT_DATABASE[materialName] then
        return
    end

    local currentSea = getCurrentSea()

    if currentSea ~= seaNumber then
        suppressComboCallback = true
        combo:SetValue(0)
        suppressComboCallback = false

        setStatus(
            "Go to Sea "
            .. tostring(seaNumber)
            .. " to select "
            .. materialName
        )

        return
    end

    selectedLootName = materialName
    rebuildSelectedNPCs()

    currentTarget = nil
    nextTargetScan = 0
end

-- TRAVEL TWEEN
local function tweenToPlace(hrp, targetPos, speed, checkFn)
    if not hrp or not targetPos then
        return false
    end

    local stopToken = TRAVEL_STOP_TOKEN

    local okStart, startPos = pcall(function()
        return hrp.Position
    end)

    if not okStart or not startPos then
        return false
    end

    local rotationCF = nil

    pcall(function()
        local rx, ry, rz = hrp.CFrame:ToEulerAnglesXYZ()
        rotationCF = CFrame.Angles(rx, ry, rz)
    end)

    local difference = targetPos - startPos
    local distance = difference.Magnitude

    if distance <= 1 then
        return true
    end

    local moveSpeed = tonumber(speed) or DEFAULT_TRAVEL_SPEED

    if moveSpeed <= 0 then
        moveSpeed = DEFAULT_TRAVEL_SPEED
    end

    local duration = distance / moveSpeed
    local startTime = os.clock()

    while true do
        if TRAVEL_STOP_TOKEN ~= stopToken then
            return false
        end

        if checkFn and not checkFn() then
            return false
        end

        if not hrp.Parent then
            return false
        end

        local alpha = math.min(
            (os.clock() - startTime) / duration,
            1
        )

        local newPosition = startPos:Lerp(targetPos, alpha)

        local success = pcall(function()
            local positionCF = CFrame.new(newPosition)

            hrp.CFrame =
                rotationCF and (positionCF * rotationCF)
                or positionCF
        end)

        if not success then
            return false
        end

        if alpha >= 1 then
            break
        end

        task.wait(TRAVEL_STEP_TIME)
    end

    pcall(function()
        hrp.Velocity = Vector3.zero
    end)

    return true
end

-- START TRAVEL
local function travelToSelectedMaterial()
    if isTraveling then
        setStatus("Already traveling")
        return
    end

    if not selectedLootName then
        setStatus("Select a material first")
        return
    end

    local lootInfo = LOOT_DATABASE[selectedLootName]
    local targetPosition = LOOT_TRAVEL_POSITIONS[selectedLootName]

    if not lootInfo or not targetPosition then
        setStatus("Travel location unavailable")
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

    local character, humanoid, root = getCharacter()

    if not character or not humanoid or not root then
        setStatus("Character is not ready")
        return
    end

    local travelSpeed =
        UI.GetValue("zenith_travel_speed")
        or DEFAULT_TRAVEL_SPEED

    TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
    travelGeneration = travelGeneration + 1

    local thisGeneration = travelGeneration

    isTraveling = true

    stopMovement()

    setStatus("Traveling to " .. lootInfo.Island)

    task.spawn(function()
        local destination = Vector3.new(
            targetPosition.X,
            targetPosition.Y + TRAVEL_HEIGHT_OFFSET,
            targetPosition.Z
        )

        local success = tweenToPlace(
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

        if travelGeneration ~= thisGeneration then
            return
        end

        isTraveling = false

        if success then
            setStatus("Arrived at " .. lootInfo.Island)
        else
            setStatus("Travel stopped")
        end
    end)
end

-- STOP TRAVEL
local function stopTravel()
    if not isTraveling then
        setStatus("Not traveling")
        return
    end

    TRAVEL_STOP_TOKEN = TRAVEL_STOP_TOKEN + 1
    travelGeneration = travelGeneration + 1
    isTraveling = false

    local _, _, root = getCharacter()

    if root then
        pcall(function()
            root.Velocity = Vector3.zero
        end)
    end

    setStatus("Travel stopped")
end

-- TARGET SEARCH
local function findClosestLootTarget(maxDistance, playerRoot)
    if not selectedLootName or #selectedNPCs == 0 then
        return nil
    end

    local enemiesFolder = Workspace:FindFirstChild("Enemies")

    if not enemiesFolder then
        return nil
    end

    local closestTarget = nil
    local closestDistance = maxDistance

    for _, enemy in ipairs(enemiesFolder:GetChildren()) do
        if selectedNPCSet[enemy.Name] then
            local humanoid = enemy:FindFirstChildOfClass("Humanoid")
            local enemyRoot = enemy:FindFirstChild("HumanoidRootPart")

            if humanoid and enemyRoot and humanoid.Health > 0 then
                local distance =
                    (enemyRoot.Position - playerRoot.Position).Magnitude

                if distance < closestDistance then
                    closestDistance = distance
                    closestTarget = enemy
                end
            end
        end
    end

    return closestTarget
end

local function isTargetValid(target, playerRoot, maxDistance)
    if not target or not target.Parent then
        return false
    end

    if not selectedNPCSet[target.Name] then
        return false
    end

    local humanoid = target:FindFirstChildOfClass("Humanoid")
    local targetRoot = target:FindFirstChild("HumanoidRootPart")

    if not humanoid or not targetRoot or humanoid.Health <= 0 then
        return false
    end

    local distance = (targetRoot.Position - playerRoot.Position).Magnitude

    return distance <= maxDistance
end

-- ATTACK
local function attackTarget()
    if not isrbxactive() then
        return
    end

    local now = os.clock()

    if now - lastAttack < ATTACK_COOLDOWN then
        return
    end

    lastAttack = now
    mouse1click()
end

-- FARM MOVEMENT
-- Keeps correcting position even when close to the NPC.
local function moveFarmStep(playerRoot, targetPosition, speed, deltaTime)
    if not playerRoot or not targetPosition then
        return false
    end

    local currentPosition = playerRoot.Position
    local difference = targetPosition - currentPosition
    local distance = difference.Magnitude

    if distance <= 0.5 then
        pcall(function()
            playerRoot.Velocity = Vector3.zero
        end)

        return true
    end

    local movementSpeed = tonumber(speed) or DEFAULT_SPEED

    if movementSpeed <= 0 then
        movementSpeed = DEFAULT_SPEED
    end

    local stepDistance = math.min(
        movementSpeed * math.max(deltaTime, 0.01),
        distance
    )

    if stepDistance <= 0 then
        return true
    end

    local movement = difference.Unit * stepDistance

    local success = pcall(function()
        playerRoot.CFrame = playerRoot.CFrame + movement
        playerRoot.Velocity = Vector3.zero
    end)

    return success
end

-- FARM
local function runFarm()
    local _, humanoid, playerRoot = getCharacter()

    if not playerRoot or not humanoid then
        stopMovement()
        return
    end

    if not selectedLootName then
        stopMovement()
        setStatus("Select a material first")
        return
    end

    local lootInfo = LOOT_DATABASE[selectedLootName]
    local currentSea = getCurrentSea()

    if not currentSea then
        stopMovement()
        setStatus("Unable to identify current sea")
        return
    end

    if not lootInfo or lootInfo.Sea ~= currentSea then
        stopMovement()

        setStatus(
            "Your selected material requires Sea "
            .. tostring(lootInfo and lootInfo.Sea or "?")
        )

        return
    end

    local maxDistance = UI.GetValue("zenith_range") or DEFAULT_RANGE
    local movementSpeed = UI.GetValue("zenith_speed") or DEFAULT_SPEED
    local heightOffset = UI.GetValue("zenith_height") or DEFAULT_HEIGHT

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

    -- Always maintain the selected height and position.
    moveFarmStep(
        playerRoot,
        targetPosition,
        movementSpeed,
        deltaTime
    )

    -- Attack when close enough.
    if distance <= ATTACK_DISTANCE then
        attackTarget()
    end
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
    rebuildSelectedNPCs()

    currentTarget = nil
    nextTargetScan = 0
end

-- USER INTERFACE
UI.AddTab("Zenith Hub", function(tab)

    local dashboard = tab:Section("FARM", "Left")

    dashboard:Toggle(
        "zenith_farm_enabled",
        "Enable Farm",
        false
    )

    farmKeybind = dashboard:Keybind(
        "zenith_farm_key",
        0x46,
        "toggle"
    )

    farmKeybind:AddToHotkey(
        "Loot Farm",
        "zenith_farm_enabled"
    )

    dashboard:SliderInt(
        "zenith_range",
        "Range",
        10,
        5000,
        DEFAULT_RANGE
    )

    dashboard:SliderInt(
        "zenith_speed",
        "Speed",
        5,
        150,
        DEFAULT_SPEED
    )

    dashboard:SliderInt(
        "zenith_height",
        "Height",
        0,
        30,
        DEFAULT_HEIGHT
    )

    dashboard:Button("Scan Target", function()
        local currentSea = getCurrentSea()

        if not selectedLootName then
            setStatus("Select a material first")
            return
        end

        local lootInfo = LOOT_DATABASE[selectedLootName]

        if not currentSea or not lootInfo
            or lootInfo.Sea ~= currentSea then

            setStatus("Wrong sea for selected material")
            return
        end

        local _, _, playerRoot = getCharacter()

        if not playerRoot then
            setStatus("Character is not ready")
            return
        end

        local range = UI.GetValue("zenith_range") or DEFAULT_RANGE
        local target = findClosestLootTarget(range, playerRoot)

        if target then
            currentTarget = target
            nextTargetScan = os.clock() + TARGET_SCAN_INTERVAL
            setStatus("Found: " .. target.Name)
        else
            setStatus("No matching NPC in range")
        end
    end)

    dashboard:Button("Reset", function()
        UI.SetValue("zenith_farm_enabled", false)
        UI.SetValue("zenith_range", DEFAULT_RANGE)
        UI.SetValue("zenith_speed", DEFAULT_SPEED)
        UI.SetValue("zenith_height", DEFAULT_HEIGHT)
        UI.SetValue("zenith_travel_speed", DEFAULT_TRAVEL_SPEED)

        stopTravel()
        resetMaterialCombos()

        failedUntilKeyOff = false
        wasEnabled = false

        stopMovement()
        setStatus("Settings reset")
    end)

    local materials = tab:Section("MATERIALS", "Right")

    sea1Combo = materials:Combo(
        "zenith_sea1_materials",
        "Sea 1",
        SEA1_MATERIALS,
        0,
        function(index, text)
            selectMaterial(1, text, sea1Combo)
        end
    )

    sea2Combo = materials:Combo(
        "zenith_sea2_materials",
        "Sea 2",
        SEA2_MATERIALS,
        0,
        function(index, text)
            selectMaterial(2, text, sea2Combo)
        end
    )

    sea3Combo = materials:Combo(
        "zenith_sea3_materials",
        "Sea 3",
        SEA3_MATERIALS,
        0,
        function(index, text)
            selectMaterial(3, text, sea3Combo)
        end
    )

    local travel = tab:Section("TRAVEL", "Right")

    travel:SliderInt(
        "zenith_travel_speed",
        "Travel Speed",
        25,
        1000,
        DEFAULT_TRAVEL_SPEED
    )

    travel:Button("Travel to Selected Material", function()
        travelToSelectedMaterial()
    end)

    travel:Button("Stop Travel", function()
        stopTravel()
    end)
end)

-- MAIN LOOP
while true do
    task.wait(MAIN_LOOP_INTERVAL)

    if not farmKeybind then
        continue
    end

    local currentSea = getCurrentSea()

    if currentSea ~= lastKnownSea then
        lastKnownSea = currentSea

        if currentSea then
            setStatus("Detected Sea " .. tostring(currentSea))
        else
            setStatus("Current sea could not be identified")
        end

        currentTarget = nil
        nextTargetScan = 0
    end

    local keyEnabled = farmKeybind:IsEnabled()

    UI.SetValue("zenith_farm_enabled", keyEnabled)

    if failedUntilKeyOff and not keyEnabled then
        failedUntilKeyOff = false
    end

    local enabled = keyEnabled and not failedUntilKeyOff

    if enabled then
        wasEnabled = true

        if not isTraveling then
            local success, err = pcall(runFarm)

            if not success then
                stopMovement()

                failedUntilKeyOff = true
                UI.SetValue("zenith_farm_enabled", false)

                wasEnabled = false

                setStatus("Error: " .. tostring(err))
            end
        end

    elseif wasEnabled then
        stopMovement()
        wasEnabled = false

        setStatus("Farm disabled")
    end
end