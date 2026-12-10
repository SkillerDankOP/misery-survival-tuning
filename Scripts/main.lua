local Tweaks = require("tweaks")

local TAG = "[MiseryTuning] "
local function log(message) print(TAG .. message .. "\n") end
local valid, try = Tweaks.valid, Tweaks.try

local T = Hub.translate({
    ru = {
        ["Survival Tuning"] = "Настройка выживания",
        ["Sliders for hunger, thirst and stamina drain, stack sizes and weapon sway. Changes apply live and the game's values come back when you reset them or turn the mod off."] = "Ползунки для расхода голода, жажды и выносливости, размера стопок и раскачки оружия. Изменения применяются сразу, а значения игры возвращаются при сбросе или отключении мода.",
        ["Needs"] = "Потребности",
        ["Hunger drain"] = "Расход сытости",
        ["Thirst drain"] = "Расход воды",
        ["Stamina drain"] = "Расход выносливости",
        ["100% is the game's own rate. Works for the host and in single-player."] = "100%: скорость самой игры. Работает у хоста и в одиночной игре.",
        ["Items"] = "Предметы",
        ["Stack size multiplier"] = "Множитель размера стопок",
        ["Multiplies the stack limit of items that already stack; others stay single. Works for the host and in single-player."] = "Умножает предел стопки у предметов, которые и так складываются; остальные не меняются. Работает у хоста и в одиночной игре.",
        ["Weapons"] = "Оружие",
        ["Weapon sway"] = "Раскачка оружия",
        ["How much held items and aimed guns sway. 0% holds them still. Works for every player, guests included."] = "Насколько раскачиваются предметы в руках и оружие при прицеливании. При 0% раскачки нет. Работает у всех игроков, включая гостей.",
    },
})

local settings = Hub.settings({
    title = "Survival Tuning",
    description = "Sliders for hunger, thirst and stamina drain, stack sizes and weapon sway. Changes apply live and the game's values come back when you reset them or turn the mod off.",
    translate = T,
    {
        key = "hunger", label = "Hunger drain", type = "number", display = "percent", min = 0, max = 3, step = 0.05, default = 1, group = "Needs",
        description = "100% is the game's own rate. Works for the host and in single-player.",
    },
    { key = "thirst", label = "Thirst drain", type = "number", display = "percent", min = 0, max = 3, step = 0.05, default = 1, group = "Needs" },
    { key = "stamina", label = "Stamina drain", type = "number", display = "percent", min = 0, max = 3, step = 0.05, default = 1, group = "Needs" },
    {
        key = "stacks", label = "Stack size multiplier", type = "number", min = 1, max = 10, step = 1, default = 1, group = "Items",
        description = "Multiplies the stack limit of items that already stack; others stay single. Works for the host and in single-player.",
    },
    {
        key = "sway", label = "Weapon sway", type = "number", display = "percent", min = 0, max = 2, step = 0.05, default = 1, group = "Weapons",
        description = "How much held items and aimed guns sway. 0% holds them still. Works for every player, guests included.",
    },
})

local CHECK_MS, COMMAND_MS, SLOW_MS, NEEDS_RECHECK = 1000, 500, 4, 10
local DEFAULTS = { hunger = 1, thirst = 1, stamina = 1, stacks = 1, sway = 1 }
local state = { client = false, stacksApplied = nil, last = {}, slowest = 0, active = true, parts = {}, needsKey = nil, needsAt = 0 }

local function wanted(key)
    if not state.active then return DEFAULTS[key] end
    if state.client and key ~= "sway" then return DEFAULTS[key] end
    local value = tonumber(settings[key])
    return value or DEFAULTS[key]
end

local function applyStacks()
    local factor = wanted("stacks")
    if state.stacksApplied == factor then return end
    local started = os.clock()
    local changed, skipped = Tweaks.stacks(factor)
    if changed == nil then return end
    state.stacksApplied = factor
    state.last.stacks = { factor = factor, changed = changed, skipped = skipped, ms = math.floor((os.clock() - started) * 1000 + 0.5) }
    log(string.format("stacks x%g: %d rows changed, %d left alone, %d ms", factor, changed, skipped, state.last.stacks.ms))
end

local function timed(part, started)
    local ms = (os.clock() - started) * 1000
    state.parts[part] = math.max(state.parts[part] or 0, ms)
    return os.clock()
end

local function applyPlayer()
    local started = os.clock()
    local player = Hub.player()
    started = timed("player", started)
    if not valid(player) then return end
    local key = string.format("%s:%g:%g:%g", tostring(player:GetAddress()), wanted("hunger"), wanted("thirst"), wanted("stamina"))
    local changed = 0
    local factors = { hunger = wanted("hunger"), thirst = wanted("thirst"), stamina = wanted("stamina") }
    local due = os.clock() - state.needsAt >= NEEDS_RECHECK
    if key ~= state.needsKey or (due and Tweaks.needsDrifted(player, factors)) then
        changed = Tweaks.needs(player, factors)
        state.needsKey = key
    end
    if due then state.needsAt = os.clock() end
    started = timed("needs", started)
    if changed > 0 then
        state.last.needs = changed
        log(string.format("needs: hunger %g, thirst %g, stamina %g (%d values)", wanted("hunger"), wanted("thirst"), wanted("stamina"), changed))
    end
    local pawn = try(function() return player.SGKCharacter end)
    local swayed = Tweaks.sway(pawn, wanted("sway"))
    timed("sway", started)
    if swayed > 0 then state.last.sway = swayed end
end

local function step()
    local started = os.clock()
    applyStacks()
    applyPlayer()
    local ms = (os.clock() - started) * 1000
    if ms > state.slowest then state.slowest = ms end
    if ms >= SLOW_MS then log(string.format("slow frame %.1fms", ms)) end
end

local function restoreAll()
    state.active = false
    pcall(applyStacks)
    pcall(applyPlayer)
end

settings.onChange(function() pcall(step) end)
LoopInGameThreadWithDelay(CHECK_MS, function()
    local ok, problem = pcall(step)
    if not ok and not state.reported then
        state.reported = true
        log("apply failed: " .. tostring(problem))
    end
end)

if Hub.events then
    Hub.events.on("load", function(load)
        state.client = load and load.client == true
        pcall(step)
    end)
end

local COMMAND_FILE = Hub.dataPath("command.txt")
LoopInGameThreadWithDelay(COMMAND_MS, function()
    local file = io.open(COMMAND_FILE, "r")
    if not file then return end
    local command = (file:read("a") or ""):gsub("%s+$", "")
    file:close()
    os.remove(COMMAND_FILE)
    local verb, key, value = command:match("^(%S+)%s*(%S*)%s*(%S*)$")
    if verb == "set" and DEFAULTS[key] then
        log("command set " .. key .. " " .. value .. ": " .. tostring(settings.set(key, tonumber(value))))
    elseif verb == "reset" and DEFAULTS[key] then
        log("command reset " .. key .. ": " .. tostring(settings.set(key, DEFAULTS[key])))
    else
        log("unknown command: " .. command)
    end
end)

Hub.share({
    debug = function()
        local player = Hub.player()
        local values = {}
        for key in pairs(DEFAULTS) do values[key] = wanted(key) end
        return {
            wanted = values, client = state.client, last = state.last, slowest = state.slowest, parts = state.parts,
            needs = Tweaks.readNeeds(player), sway = Tweaks.readSway(player),
            stack9mm = Tweaks.readStack("Ammo_9mm"), stackScrap = Tweaks.readStack("Resource_Scrap"), stackRifle = Tweaks.readStack("Weapon_AK74"),
        }
    end,
})

Hub.onUnload(restoreAll)
log("START")
