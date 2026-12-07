local addonName, miog = ...

MIOG_GlobalConfig = {}

--[[
  ConfigManager
  A small utility for reading/writing nested configuration values using
  dot-separated paths (e.g. "graphics.resolution.width"), with tolerant
  handling of numeric vs string keys (so both `cfg["1"]` and `cfg[1]`
  resolve to the same slot).
]]

local ConfigManager = {}
ConfigManager.__index = ConfigManager

-- ---------------------------------------------------------------------
-- Internal helpers
-- ---------------------------------------------------------------------

--- Deep-copies a table, preserving metatables and handling cycles safely.
local function deepCopy(orig, seen)
    if type(orig) ~= "table" then return orig end
    seen = seen or {}
    if seen[orig] then return seen[orig] end

    local copy = {}
    seen[orig] = copy
    for k, v in pairs(orig) do
        copy[deepCopy(k, seen)] = deepCopy(v, seen)
    end
    return setmetatable(copy, getmetatable(orig))
end

--- Splits a dot-separated path into an array of keys.
--- Returns nil if the path is not a valid, non-empty string.
local function splitPath(path)
    if type(path) ~= "string" or path == "" then return nil end
    local keys = {}
    for key in string.gmatch(path, "[^.]+") do
        table.insert(keys, key)
    end
    if #keys == 0 then return nil end
    return keys
end

--- Resolves the "real" key to use on `tbl` for a given raw (string) key,
--- treating numeric strings and numbers as interchangeable.
--- Prefers an existing string-keyed entry, falls back to an existing
--- numeric-keyed entry, and otherwise defaults to the numeric form when
--- the raw key looks numeric (so `set("list.1", ...)` auto-creates
--- array-style slots). This single function is used by both get() and
--- set() so their key resolution can never disagree with each other.
local function resolveKey(tbl, rawKey)
    if tbl[rawKey] ~= nil then return rawKey end

    local numKey = tonumber(rawKey)
    if numKey ~= nil then
        if tbl[numKey] ~= nil then return numKey end
        return numKey -- neither form exists yet; default to numeric
    end

    return rawKey
end

-- ---------------------------------------------------------------------
-- Public API
-- ---------------------------------------------------------------------

function ConfigManager.new(targetTable)
    if targetTable ~= nil and type(targetTable) ~= "table" then
        error("ConfigManager.new: targetTable must be a table or nil", 2)
    end
    local self = setmetatable({}, ConfigManager)
    self.targetTable = targetTable or {}
    self.config = deepCopy(self.targetTable)
    return self
end

--- Gets the value at `path`. Returns a deep copy so callers can't mutate
--- internal state by holding on to returned tables.
function ConfigManager:GetConfig(path)
    local keys = splitPath(path)
    if not keys then return nil end

    local current = self.config
    for _, rawKey in ipairs(keys) do
        if type(current) ~= "table" then return nil end
        local key = resolveKey(current, rawKey)
        current = current[key]
        if current == nil then return nil end
    end

    return deepCopy(current)
end

function ConfigManager:ClearConfig(path)
    local keys = splitPath(path)
    if not keys then return nil end

    local current = self.config
    for _, rawKey in ipairs(keys) do
        if type(current) ~= "table" then return nil end
        local key = resolveKey(current, rawKey)
        current = current[key]
        if current == nil then return nil end
    end

    current = nil
end

--- Sets the value at `path`. By default requires the new value's type to
--- match the existing value's type (pass `allowTypeChange = true` to
--- bypass this check). Returns `true` on success, or `false, errorMessage`
--- on failure.
function ConfigManager:SetConfig(path, value, allowTypeChange)
    local keys = splitPath(path)
    if not keys then
        return false, "Invalid path: must be a non-empty string"
    end

    local current = self.config
    for i = 1, #keys - 1 do
        local key = resolveKey(current, keys[i])
        if type(current[key]) ~= "table" then
            current[key] = {}
        end
        current = current[key]
    end

    local lastKey = resolveKey(current, keys[#keys])
    local existing = current[lastKey]

    if existing ~= nil and not allowTypeChange then
        local currentType, newType = type(existing), type(value)
        if currentType ~= newType then
            local msg = string.format(
                "Type mismatch: cannot set '%s' (%s) to %s",
                path, currentType, newType
            )
            return false, msg
        end
    end

    current[lastKey] = value
    self:sync()
    return true
end

--- Pushes the working config back onto the original target table.
--- Uses a fresh deep copy so targetTable never shares table references
--- with self.config -- external code mutating targetTable's nested
--- tables can't silently corrupt the manager's internal state.
function ConfigManager:sync()
    local copy = deepCopy(self.config)
    for k in pairs(self.targetTable) do
        self.targetTable[k] = nil
    end
    for k, v in pairs(copy) do
        self.targetTable[k] = v
    end
end

miog.loadConfig = function ()
    miog.Config = ConfigManager.new(MIOG_GlobalConfig)
end