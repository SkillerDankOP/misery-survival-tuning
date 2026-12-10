local Tweaks = {}

local function valid(object)
    if object == nil then return false end
    local ok, result = pcall(function() return object:IsValid() end)
    return ok and result == true
end

local function try(fn)
    local ok, result = pcall(fn)
    if ok then return result end
end
Tweaks.valid, Tweaks.try = valid, try

local AMOUNT = "Amount_5_B1108F3144BDFD4786C78A942C851804"
local MAX_STACK = "MaxStack_18_C57243124FFDE0AB28797AA6F2C1E5F5"
local ALLOW_STACKING = "AllowStacking_48_02CFD0D74B05709E8E432E824709C714"
local MASTER_ITEMS = "/Game/SurvivalGameKitV2/Blueprints/Items/MasterLists/MasterItemList.MasterItemList"
local RANGE_CLASS = "/Game/SurvivalGameKitV2/Blueprints/Items/HoldableItems/BP_MasterRangeWeapon.BP_MasterRangeWeapon_C"
local EPSILON = 1e-6

local function differs(a, b)
    return type(a) ~= "number" or math.abs(a - b) > EPSILON
end

local function scaleArray(live, base, factor)
    local count = try(function() return live:GetArrayNum() end) or 0
    if count == 0 or count ~= (try(function() return base:GetArrayNum() end) or 0) then return 0 end
    local changed = 0
    for index = 1, count do
        local original = try(function() return base[index][AMOUNT] end)
        if type(original) == "number" then
            local target = original * factor
            if differs(try(function() return live[index][AMOUNT] end), target) then
                pcall(function() live[index][AMOUNT] = target end)
                changed = changed + 1
            end
        end
    end
    return changed
end

local function scaleMap(live, base, factor)
    local originals = {}
    pcall(function() base:ForEach(function(key, value) originals[key:get()] = value:get() end) end)
    local changed = 0
    pcall(function()
        live:ForEach(function(key, value)
            local original = originals[key:get()]
            if type(original) == "number" and differs(value:get(), original * factor) then
                value:set(original * factor)
                changed = changed + 1
            end
        end)
    end)
    return changed
end

function Tweaks.needs(player, factors)
    if not valid(player) then return 0 end
    local base = try(function() return player:GetClass():GetCDO() end)
    if not valid(base) then return 0 end
    local changed = 0
    changed = changed + scaleArray(player.HungerReduction, base.HungerReduction, factors.hunger)
    changed = changed + scaleArray(player.ThirstReduction, base.ThirstReduction, factors.thirst)
    changed = changed + scaleMap(player.StaminaReduction, base.StaminaReduction, factors.stamina)
    return changed
end

function Tweaks.needsDrifted(player, factors)
    if not valid(player) then return false end
    local base = try(function() return player:GetClass():GetCDO() end)
    if not valid(base) then return false end
    for field, factor in pairs({ HungerReduction = factors.hunger, ThirstReduction = factors.thirst }) do
        local original = try(function() return base[field][1][AMOUNT] end)
        if type(original) == "number" and differs(try(function() return player[field][1][AMOUNT] end), original * factor) then return true end
    end
    return false
end

function Tweaks.readNeeds(player)
    if not valid(player) then return nil end
    local read = { hunger = {}, thirst = {}, stamina = {} }
    pcall(function() player.HungerReduction:ForEach(function(_, entry) read.hunger[#read.hunger + 1] = entry:get()[AMOUNT] end) end)
    pcall(function() player.ThirstReduction:ForEach(function(_, entry) read.thirst[#read.thirst + 1] = entry:get()[AMOUNT] end) end)
    pcall(function() player.StaminaReduction:ForEach(function(key, value) read.stamina[tostring(key:get())] = value:get() end) end)
    return read
end

-- WHY: originals come from the rows on first sight; restoreAll on unload puts them back, so a reload reads them unchanged.
local stackOriginals = {}

function Tweaks.stacks(factor)
    local list = StaticFindObject(MASTER_ITEMS)
    if not valid(list) then return nil end
    local changed, skipped = 0, 0
    local ok = pcall(function()
        list:ForEachRow(function(name, row)
            local id = tostring(name)
            local original = stackOriginals[id]
            if not original then
                original = { max = row[MAX_STACK], allow = row[ALLOW_STACKING] }
                stackOriginals[id] = original
            end
            if original.allow == true and type(original.max) == "number" and original.max > 1 then
                local target = math.max(1, math.floor(original.max * factor + 0.5))
                if row[MAX_STACK] ~= target then
                    row[MAX_STACK] = target
                    changed = changed + 1
                end
            else
                skipped = skipped + 1
            end
        end)
    end)
    if not ok then return nil end
    return changed, skipped
end

function Tweaks.readStack(id)
    local list = StaticFindObject(MASTER_ITEMS)
    local live
    if valid(list) then
        pcall(function() list:ForEachRow(function(name, row) if tostring(name) == id then live = row[MAX_STACK] end end) end)
    end
    return { live = live, original = stackOriginals[id] and stackOriginals[id].max }
end

local rangeClass = nil

local function isRange(holdable)
    if not valid(rangeClass) then rangeClass = StaticFindObject(RANGE_CLASS) end
    return valid(rangeClass) and try(function() return holdable:IsA(rangeClass) end) == true
end

local function scaleField(holdable, base, field, factor)
    local original = try(function() return base[field] end)
    if type(original) ~= "number" then return 0 end
    local target = original * factor
    if differs(try(function() return holdable[field] end), target) then
        pcall(function() holdable[field] = target end)
        return 1
    end
    return 0
end

function Tweaks.sway(pawn, factor)
    if not valid(pawn) then return 0 end
    local changed = 0
    for _, holdable in ipairs(FindAllOf("BP_MasterHoldable_C") or {}) do
        if valid(holdable) then
            local owner = try(function() return holdable:GetOwner() end)
            if valid(owner) and owner:GetAddress() == pawn:GetAddress() then
                local base = try(function() return holdable:GetClass():GetCDO() end)
                if valid(base) then
                    changed = changed + scaleField(holdable, base, "StandardSway", factor)
                    changed = changed + scaleField(holdable, base, "MaxSway", factor)
                    if isRange(holdable) then changed = changed + scaleField(holdable, base, "AimedSway", factor) end
                end
            end
        end
    end
    return changed
end

function Tweaks.readSway(player)
    local held = valid(player) and try(function() return player.NewHoldingItem end)
    if not valid(held) then return nil end
    local read = { item = try(function() return held:GetClass():GetFName():ToString() end) }
    for _, field in ipairs({ "StandardSway", "MaxSway" }) do read[field] = try(function() return held[field] end) end
    if isRange(held) then read.AimedSway = try(function() return held.AimedSway end) end
    return read
end

return Tweaks
