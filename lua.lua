-- code/library.lua
-- Modern Luau UI Library
-- Supports PlayerGui (Roblox Studio) and compatible CoreGui / gethui environments.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local Library = {}
Library.__index = Library
Library.Version = "1.0.0"
Library.Windows = {}

-- Default theme palette (override before calling CreateWindow to customize)
Library.Theme = {
    Background    = Color3.fromRGB(16, 17, 22),
    Surface       = Color3.fromRGB(22, 24, 31),
    Card          = Color3.fromRGB(28, 31, 40),
    CardHover     = Color3.fromRGB(36, 40, 52),
    Input         = Color3.fromRGB(18, 20, 26),
    Accent        = Color3.fromRGB(99, 102, 241),
    AccentHover   = Color3.fromRGB(129, 140, 248),
    AccentSoft    = Color3.fromRGB(43, 46, 92),
    Border        = Color3.fromRGB(44, 48, 62),
    BorderLight   = Color3.fromRGB(64, 70, 90),
    TextPrimary   = Color3.fromRGB(241, 245, 249),
    TextSecondary = Color3.fromRGB(148, 163, 184),
    TextMuted     = Color3.fromRGB(100, 116, 139),
    Success       = Color3.fromRGB(34, 197, 94),
    Warning       = Color3.fromRGB(245, 158, 11),
    Danger        = Color3.fromRGB(239, 68, 68),
    Info          = Color3.fromRGB(59, 130, 246),
}

-- Local icon map (keys omit the "lucide-" prefix).
-- Leave empty to use built-in procedural vector icons, or assign verified
-- "rbxassetid://<id>" strings directly / via Library:RegisterIcon(name, id).
Library.Icons = {
    home            = "",
    settings        = "",
    layers          = "",
    user            = "",
    info            = "",
    check           = "",
    x               = "",
    ["chevron-down"]  = "",
    ["chevron-right"] = "",
    bell            = "",
    sliders         = "",
    shield          = "",
    search          = "",
    trash           = "",
    save            = "",
    copy            = "",
    code            = "",
    zap             = "",
    folder          = "",
    eye             = "",
    discord         = "",
    palette         = "",
    keyboard        = "",
}

function Library:RegisterIcon(name, assetId)
    if type(name) ~= "string" then
        return
    end
    local normalized = string.lower(name):gsub("^lucide%-", "")
    self.Icons[normalized] = tostring(assetId or "")
end

function Library:RegisterIcons(map)
    if type(map) ~= "table" then
        return
    end
    for name, assetId in pairs(map) do
        self:RegisterIcon(name, assetId)
    end
end

-- ============================================================================
-- Internal Utility & Compatibility Helpers
-- ============================================================================

local function getGlobalFn(fnName)
    local ok, fn = pcall(function()
        if type(getfenv) == "function" then
            local env = getfenv(0)
            if env and type(env[fnName]) == "function" then
                return env[fnName]
            end
        end
        if _G and type(_G[fnName]) == "function" then
            return _G[fnName]
        end
        return nil
    end)
    if ok then
        return fn
    end
    return nil
end

local function getGuiParent()
    local gethuiFn = getGlobalFn("gethui")
    if gethuiFn then
        local ok, result = pcall(gethuiFn)
        if ok and typeof(result) == "Instance" then
            return result
        end
    end

    local okCore, coreGui = pcall(function()
        return game:GetService("CoreGui")
    end)
    if okCore and coreGui then
        local writable = pcall(function()
            local probe = Instance.new("Folder")
            probe.Parent = coreGui
            probe:Destroy()
        end)
        if writable then
            return coreGui
        end
    end

    local player = Players.LocalPlayer
    if player then
        return player:WaitForChild("PlayerGui")
    end
    return nil
end

local function copyToClipboard(text)
    local clipFn = getGlobalFn("setclipboard") or getGlobalFn("toclipboard")
    if not clipFn then
        return false
    end
    local ok = pcall(clipFn, tostring(text))
    return ok
end

local function ensureFolderPath(folderPath)
    local isFolderFn = getGlobalFn("isfolder")
    local makeFolderFn = getGlobalFn("makefolder")
    if not isFolderFn or not makeFolderFn then
        return false
    end

    local normalized = tostring(folderPath):gsub("\\", "/"):gsub("^/+", ""):gsub("/+$", "")
    if normalized == "" then
        return false
    end

    local current = ""
    for segment in normalized:gmatch("[^/]+") do
        current = (current == "") and segment or (current .. "/" .. segment)
        local okCheck, exists = pcall(isFolderFn, current)
        if not okCheck then
            return false
        end
        if not exists then
            local okMake = pcall(makeFolderFn, current)
            if not okMake then
                return false
            end
        end
    end
    return true
end

local function new(className, props, children)
    local inst = Instance.new(className)
    if props then
        for k, v in pairs(props) do
            if k ~= "Parent" then
                inst[k] = v
            end
        end
        if props.Parent then
            inst.Parent = props.Parent
        end
    end
    if children then
        for _, child in ipairs(children) do
            child.Parent = inst
        end
    end
    return inst
end

local function addCorner(parent, radius)
    return new("UICorner", {
        CornerRadius = UDim.new(0, radius or 6),
        Parent = parent,
    })
end

local function addStroke(parent, color, thickness, transparency)
    return new("UIStroke", {
        Color = color or Library.Theme.Border,
        Thickness = thickness or 1,
        Transparency = transparency or 0,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

local function addPadding(parent, top, right, bottom, left)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, top or 0),
        PaddingRight = UDim.new(0, right or top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft = UDim.new(0, left or right or top or 0),
        Parent = parent,
    })
end

local function tween(inst, duration, props, style, dir)
    if not inst or not inst.Parent then
        return nil
    end
    local t = TweenService:Create(
        inst,
        TweenInfo.new(
            duration or 0.16,
            style or Enum.EasingStyle.Quad,
            dir or Enum.EasingDirection.Out
        ),
        props
    )
    t:Play()
    return t
end

local function safeCall(label, fn, ...)
    if type(fn) ~= "function" then
        return
    end
    local ok, err = pcall(fn, ...)
    if not ok then
        warn(("[UI Library] Error in %s: %s"):format(tostring(label), tostring(err)))
    end
end

local function normalizeIconName(name)
    if type(name) ~= "string" then
        return ""
    end
    return string.lower(name):gsub("^lucide%-", ""):gsub("^%s+", ""):gsub("%s+$", "")
end

local function boolOrDefault(value, default)
    if value == nil then
        return default
    end
    return value == true
end

local function roundToStep(value, minVal, maxVal, step)
    step = (type(step) == "number" and step > 0) and step or 1
    local clamped = math.clamp(value, minVal, maxVal)
    local snapped = minVal + math.floor(((clamped - minVal) / step) + 0.5) * step
    snapped = math.clamp(snapped, minVal, maxVal)
    local decimals = 0
    local stepStr = tostring(step)
    local dot = stepStr:find("%.")
    if dot then
        decimals = #stepStr - dot
    end
    local mult = 10 ^ decimals
    return math.floor(snapped * mult + 0.5) / mult
end

local function colorToHex(c)
    return string.format(
        "#%02X%02X%02X",
        math.floor(c.R * 255 + 0.5),
        math.floor(c.G * 255 + 0.5),
        math.floor(c.B * 255 + 0.5)
    )
end

-- ============================================================================
-- Procedural Vector Icon Renderer (with rbxassetid Override Support)
-- ============================================================================

local function drawLine(parent, xScale, yScale, wPx, hPx, rot, color)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(xScale, 0, yScale, 0),
        Size = UDim2.new(0, wPx, 0, hPx),
        Rotation = rot or 0,
        BackgroundColor3 = color,
        BorderSizePixel = 0,
        Parent = parent,
    })
    addCorner(f, math.max(1, math.floor(math.min(wPx, hPx) / 2)))
    return f
end

local function drawOutlineBox(parent, xScale, yScale, wScale, hScale, radius, color, thickness)
    local f = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(xScale, 0, yScale, 0),
        Size = UDim2.new(wScale, 0, hScale, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = parent,
    })
    addCorner(f, radius or 2)
    addStroke(f, color, thickness or 1.4, 0)
    return f
end

local function createIcon(parent, iconName, sizePx, color)
    sizePx = sizePx or 14
    color = color or Library.Theme.TextSecondary
    local key = normalizeIconName(iconName)

    local holder = new("Frame", {
        Size = UDim2.new(0, sizePx, 0, sizePx),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = parent,
    })

    if key == "" then
        return holder
    end

    local mappedAsset = Library.Icons[key]
    if type(mappedAsset) == "string" and mappedAsset ~= "" then
        new("ImageLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Image = mappedAsset,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
            Parent = holder,
        })
        return holder
    end

    -- Fallback procedural shapes that scale cleanly in Roblox without external IDs
    local s = sizePx
    local t = math.max(1.4, s * 0.11)

    if key == "home" then
        drawLine(holder, 0.34, 0.28, s * 0.48, t, -42, color)
        drawLine(holder, 0.66, 0.28, s * 0.48, t, 42, color)
        drawOutlineBox(holder, 0.5, 0.62, 0.64, 0.50, 2, color, t)
        drawLine(holder, 0.5, 0.74, t * 1.4, s * 0.26, 0, color)
    elseif key == "settings" then
        drawOutlineBox(holder, 0.5, 0.5, 0.64, 0.64, s, color, t)
        drawOutlineBox(holder, 0.5, 0.5, 0.24, 0.24, s, color, t * 0.9)
        drawLine(holder, 0.5, 0.11, t, s * 0.18, 0, color)
        drawLine(holder, 0.5, 0.89, t, s * 0.18, 0, color)
        drawLine(holder, 0.11, 0.5, s * 0.18, t, 0, color)
        drawLine(holder, 0.89, 0.5, s * 0.18, t, 0, color)
    elseif key == "layers" then
        drawLine(holder, 0.5, 0.26, s * 0.82, t, 0, color)
        drawLine(holder, 0.5, 0.50, s * 0.82, t, 0, color)
        drawLine(holder, 0.5, 0.74, s * 0.82, t, 0, color)
    elseif key == "user" then
        drawOutlineBox(holder, 0.5, 0.30, 0.36, 0.36, s, color, t)
        drawOutlineBox(holder, 0.5, 0.76, 0.70, 0.34, s * 0.35, color, t)
    elseif key == "info" then
        drawOutlineBox(holder, 0.5, 0.5, 0.84, 0.84, s, color, t)
        drawLine(holder, 0.5, 0.31, t, t, 0, color)
        drawLine(holder, 0.5, 0.60, t, s * 0.32, 0, color)
    elseif key == "check" then
        drawLine(holder, 0.30, 0.58, s * 0.36, t, 45, color)
        drawLine(holder, 0.60, 0.48, s * 0.62, t, -48, color)
    elseif key == "x" then
        drawLine(holder, 0.5, 0.5, s * 0.72, t, 45, color)
        drawLine(holder, 0.5, 0.5, s * 0.72, t, -45, color)
    elseif key == "chevron-down" then
        drawLine(holder, 0.34, 0.52, s * 0.44, t, 42, color)
        drawLine(holder, 0.66, 0.52, s * 0.44, t, -42, color)
    elseif key == "chevron-right" then
        drawLine(holder, 0.52, 0.34, t, s * 0.44, -42, color)
        drawLine(holder, 0.52, 0.66, t, s * 0.44, 42, color)
    elseif key == "bell" then
        drawOutlineBox(holder, 0.5, 0.46, 0.62, 0.58, s * 0.28, color, t)
        drawLine(holder, 0.5, 0.75, s * 0.84, t, 0, color)
        drawLine(holder, 0.5, 0.89, s * 0.22, t, 0, color)
    elseif key == "sliders" then
        drawLine(holder, 0.5, 0.25, s * 0.84, t * 0.85, 0, color)
        drawLine(holder, 0.5, 0.50, s * 0.84, t * 0.85, 0, color)
        drawLine(holder, 0.5, 0.75, s * 0.84, t * 0.85, 0, color)
        drawLine(holder, 0.32, 0.25, t * 2.1, t * 2.1, 0, color)
        drawLine(holder, 0.68, 0.50, t * 2.1, t * 2.1, 0, color)
        drawLine(holder, 0.42, 0.75, t * 2.1, t * 2.1, 0, color)
    elseif key == "shield" then
        drawOutlineBox(holder, 0.5, 0.48, 0.66, 0.76, s * 0.3, color, t)
        drawLine(holder, 0.5, 0.48, t, s * 0.34, 0, color)
    elseif key == "search" then
        drawOutlineBox(holder, 0.42, 0.42, 0.56, 0.56, s, color, t)
        drawLine(holder, 0.74, 0.74, s * 0.34, t, 45, color)
    elseif key == "trash" then
        drawLine(holder, 0.5, 0.24, s * 0.78, t, 0, color)
        drawLine(holder, 0.5, 0.14, s * 0.30, t, 0, color)
        drawOutlineBox(holder, 0.5, 0.58, 0.58, 0.60, 2, color, t)
    elseif key == "save" or key == "folder" then
        drawOutlineBox(holder, 0.5, 0.52, 0.78, 0.74, 2, color, t)
        drawLine(holder, 0.5, 0.32, s * 0.42, t, 0, color)
        drawLine(holder, 0.5, 0.68, s * 0.38, s * 0.22, 0, color)
    elseif key == "copy" then
        drawOutlineBox(holder, 0.40, 0.40, 0.52, 0.56, 2, color, t)
        drawOutlineBox(holder, 0.60, 0.60, 0.52, 0.56, 2, color, t)
    elseif key == "code" then
        drawLine(holder, 0.24, 0.40, s * 0.32, t, -45, color)
        drawLine(holder, 0.24, 0.60, s * 0.32, t, 45, color)
        drawLine(holder, 0.76, 0.40, s * 0.32, t, 45, color)
        drawLine(holder, 0.76, 0.60, s * 0.32, t, -45, color)
    elseif key == "zap" then
        drawLine(holder, 0.54, 0.28, s * 0.42, t, -55, color)
        drawLine(holder, 0.50, 0.50, s * 0.46, t, 0, color)
        drawLine(holder, 0.46, 0.72, s * 0.42, t, -55, color)
    elseif key == "eye" then
        drawOutlineBox(holder, 0.5, 0.5, 0.84, 0.50, s, color, t)
        drawLine(holder, 0.5, 0.5, t * 2.2, t * 2.2, 0, color)
    elseif key == "discord" then
        drawOutlineBox(holder, 0.5, 0.5, 0.82, 0.60, s * 0.26, color, t)
        drawLine(holder, 0.37, 0.50, t * 1.6, t * 1.6, 0, color)
        drawLine(holder, 0.63, 0.50, t * 1.6, t * 1.6, 0, color)
    elseif key == "palette" then
        drawOutlineBox(holder, 0.5, 0.5, 0.80, 0.80, s, color, t)
        drawLine(holder, 0.35, 0.38, t * 1.5, t * 1.5, 0, color)
        drawLine(holder, 0.65, 0.38, t * 1.5, t * 1.5, 0, color)
        drawLine(holder, 0.38, 0.64, t * 1.5, t * 1.5, 0, color)
    elseif key == "keyboard" then
        drawOutlineBox(holder, 0.5, 0.5, 0.88, 0.58, 2, color, t)
        drawLine(holder, 0.5, 0.62, s * 0.46, t * 0.85, 0, color)
        drawLine(holder, 0.32, 0.40, t * 1.3, t * 1.3, 0, color)
        drawLine(holder, 0.50, 0.40, t * 1.3, t * 1.3, 0, color)
        drawLine(holder, 0.68, 0.40, t * 1.3, t * 1.3, 0, color)
    else
        drawOutlineBox(holder, 0.5, 0.5, 0.78, 0.78, 3, color, t)
        new("TextLabel", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = string.upper(key:sub(1, 1)),
            TextColor3 = color,
            TextSize = math.max(8, math.floor(s * 0.62)),
            Parent = holder,
        })
    end

    return holder
end

local function setIconColor(holder, color, duration)
    for _, inst in ipairs(holder:GetDescendants()) do
        if inst:IsA("ImageLabel") then
            if duration and duration > 0 then
                tween(inst, duration, { ImageColor3 = color })
            else
                inst.ImageColor3 = color
            end
        elseif inst:IsA("UIStroke") then
            if duration and duration > 0 then
                tween(inst, duration, { Color = color })
            else
                inst.Color = color
            end
        elseif inst:IsA("Frame") and inst.BackgroundTransparency < 1 then
            if duration and duration > 0 then
                tween(inst, duration, { BackgroundColor3 = color })
            else
                inst.BackgroundColor3 = color
            end
        elseif inst:IsA("TextLabel") then
            if duration and duration > 0 then
                tween(inst, duration, { TextColor3 = color })
            else
                inst.TextColor3 = color
            end
        end
    end
end

-- ============================================================================
-- Window Construction
-- ============================================================================

function Library:CreateWindow(options)
    options = (type(options) == "table") and options or {}

    local Theme = self.Theme
    local name = (type(options.Name) == "string") and options.Name or ""
    local title = (type(options.Title) == "string") and options.Title or ""
    local subtitle = (type(options.Subtitle) == "string") and options.Subtitle or ""
    local windowSize = (typeof(options.Size) == "UDim2") and options.Size or UDim2.new(0, 380, 0, 320)
    local toggleKeybind = (typeof(options.ToggleKeybind) == "EnumItem" and options.ToggleKeybind.EnumType == Enum.KeyCode)
        and options.ToggleKeybind
        or Enum.KeyCode.RightShift
    local showFPSandPing = boolOrDefault(options.ShowFPSandPing, false)
    local uiDraggable = boolOrDefault(options.UIDraggable, true)
    local preventMultiple = boolOrDefault(options.PreventMultiple, false)
    local folderName = (type(options.FolderName) == "string" and options.FolderName ~= "") and options.FolderName or nil
    local autoSave = boolOrDefault(options.AutoSave, false)

    if preventMultiple and name ~= "" then
        local existing = self.Windows[name]
        if existing and not existing._destroyed then
            warn(("[UI Library] Window '%s' already exists (PreventMultiple = true)."):format(name))
            return nil
        end
    end

    local guiParent = getGuiParent()
    if not guiParent then
        warn("[UI Library] Could not resolve a valid GUI parent (CoreGui / PlayerGui).")
        return nil
    end

    local Window = {
        _name = name,
        _folderName = folderName,
        _autoSave = autoSave,
        _toggleKeybind = toggleKeybind,
        _config = {},
        _connections = {},
        _tabs = {},
        _activeTab = nil,
        _visible = true,
        _minimized = false,
        _destroyed = false,
        _expandedSize = windowSize,
        _activeDrag = nil,
        _activeKeyListener = nil,
    }

    local function track(conn)
        table.insert(Window._connections, conn)
        return conn
    end

    local function controlKey(tabName, ctrlName)
        return tostring(tabName) .. "::" .. tostring(ctrlName)
    end

    -- Config methods defined early so controls can invoke them immediately
    function Window:SetConfigFolder(folder)
        if type(folder) == "string" and folder ~= "" then
            self._folderName = folder
        else
            self._folderName = nil
        end
    end

    function Window:EnableAutoSave(enabled)
        self._autoSave = (enabled == true)
    end

    function Window:GetConfigPath()
        if not self._folderName or self._folderName == "" or self._name == "" then
            return nil
        end
        return self._folderName .. "/" .. self._name .. ".json"
    end

    function Window:SaveConfig()
        local path = self:GetConfigPath()
        if not path then
            return false
        end
        local writeFileFn = getGlobalFn("writefile")
        if not writeFileFn then
            return false
        end
        if not ensureFolderPath(self._folderName) then
            return false
        end
        local okEncode, encoded = pcall(function()
            return HttpService:JSONEncode(self._config)
        end)
        if not okEncode then
            return false
        end
        local okWrite = pcall(writeFileFn, path, encoded)
        return okWrite
    end

    function Window:LoadConfig()
        local path = self:GetConfigPath()
        if not path then
            return false
        end
        local isFileFn = getGlobalFn("isfile")
        local readFileFn = getGlobalFn("readfile")
        if not isFileFn or not readFileFn then
            return false
        end
        local okExists, exists = pcall(isFileFn, path)
        if not okExists or not exists then
            return false
        end
        local okRead, raw = pcall(readFileFn, path)
        if not okRead or type(raw) ~= "string" or raw == "" then
            return false
        end
        local okDecode, decoded = pcall(function()
            return HttpService:JSONDecode(raw)
        end)
        if not okDecode or type(decoded) ~= "table" then
            return false
        end
        self._config = decoded
        return true
    end

    function Window:SetConfigValue(key, value)
        if key == nil then
            return
        end
        self._config[key] = value
        if self._autoSave then
            self:SaveConfig()
        end
    end

    function Window:GetConfigValue(key, defaultValue)
        if key ~= nil and self._config[key] ~= nil then
            return self._config[key]
        end
        return defaultValue
    end

    -- Silently hydrate config table if an existing config file is present
    if Window:GetConfigPath() then
        Window:LoadConfig()
    end

    -- Root ScreenGui
    local screenGui = new("ScreenGui", {
        Name = (name ~= "") and ("UILib_" .. name) or "UILib_Window",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        DisplayOrder = 100,
        Parent = guiParent,
    })
    Window._screenGui = screenGui

    -- Shadow wrapper frame (moves together with main window)
    local outerWidth = math.max(windowSize.X.Offset, 300)
    local outerHeight = math.max(windowSize.Y.Offset, 220)
    local initialSize = UDim2.new(windowSize.X.Scale, outerWidth, windowSize.Y.Scale, outerHeight)
    Window._expandedSize = initialSize

    local rootFrame = new("Frame", {
        Name = "WindowRoot",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = initialSize,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Parent = screenGui,
    })
    Window._rootFrame = rootFrame

    -- Layered drop shadows (no external texture dependency)
    for i = 3, 1, -1 do
        local spread = i * 5
        local sh = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, i * 2),
            Size = UDim2.new(1, spread * 2, 1, spread * 2),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.78 + (i * 0.05),
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = rootFrame,
        })
        addCorner(sh, 10 + spread)
    end

    -- Main rounded window container
    local mainFrame = new("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = rootFrame,
    })
    addCorner(mainFrame, 10)
    addStroke(mainFrame, Theme.Border, 1, 0)

    -- Header Bar
    local HEADER_HEIGHT = 48
    local header = new("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Parent = mainFrame,
    })
    -- Bottom square-off mask so top corners stay rounded and bottom seam stays flat
    new("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 10),
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        ZIndex = 1,
        Parent = header,
    })
    new("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = header,
    })

    -- Right-side header controls (FPS/Ping badge, Minimize, Close/Hide)
    local headerRight = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 28),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        ZIndex = 3,
        Parent = header,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = headerRight,
    })

    local fpsLabel = nil
    if showFPSandPing then
        local statsBadge = new("Frame", {
            Size = UDim2.new(0, 0, 0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            Parent = headerRight,
        })
        addCorner(statsBadge, 6)
        addStroke(statsBadge, Theme.Border, 1, 0)
        addPadding(statsBadge, 0, 8, 0, 8)

        fpsLabel = new("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = "-- FPS | -- ms",
            TextColor3 = Theme.TextSecondary,
            TextSize = 10,
            Parent = statsBadge,
        })

        local frameCount = 0
        local elapsed = 0
        track(RunService.RenderStepped:Connect(function(dt)
            frameCount += 1
            elapsed += dt
            if elapsed >= 0.5 then
                local fps = math.floor((frameCount / elapsed) + 0.5)
                local ping = 0
                local okPing, pingVal = pcall(function()
                    return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if okPing and type(pingVal) == "number" then
                    ping = math.floor(pingVal + 0.5)
                else
                    local lp = Players.LocalPlayer
                    if lp then
                        local okLp, np = pcall(function()
                            return lp:GetNetworkPing() * 1000
                        end)
                        if okLp and type(np) == "number" then
                            ping = math.floor(np + 0.5)
                        end
                    end
                end
                if fpsLabel and fpsLabel.Parent then
                    fpsLabel.Text = ("%d FPS | %d ms"):format(fps, ping)
                end
                frameCount = 0
                elapsed = 0
            end
        end))
    end

    local function makeHeaderButton(layoutOrder, iconKind)
        local btn = new("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = layoutOrder,
            Parent = headerRight,
        })
        addCorner(btn, 6)

        local iconHolder
        if iconKind == "min" then
            iconHolder = new("Frame", {
                Size = UDim2.new(0, 12, 0, 12),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                BackgroundTransparency = 1,
                Parent = btn,
            })
            drawLine(iconHolder, 0.5, 0.55, 8, 1.6, 0, Theme.TextSecondary)
        else
            iconHolder = createIcon(btn, "x", 11, Theme.TextSecondary)
            iconHolder.AnchorPoint = Vector2.new(0.5, 0.5)
            iconHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
        end

        btn.MouseEnter:Connect(function()
            local hoverBg = (iconKind == "close") and Theme.Danger or Theme.CardHover
            tween(btn, 0.14, { BackgroundColor3 = hoverBg, BackgroundTransparency = 0 })
            setIconColor(iconHolder, Theme.TextPrimary, 0.14)
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, 0.14, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.25 })
            setIconColor(iconHolder, Theme.TextSecondary, 0.14)
        end)
        return btn
    end

    local minBtn = makeHeaderButton(2, "min")
    local closeBtn = makeHeaderButton(3, "close")

    -- Dedicated drag zone spanning left of header controls
    local dragZone = new("Frame", {
        Name = "DragZone",
        Size = UDim2.new(1, -96, 1, 0),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 2,
        Parent = header,
    })

    local titleLabel = new("TextLabel", {
        Position = UDim2.new(0, 14, 0, (subtitle ~= "") and 8 or 0),
        Size = UDim2.new(1, -14, 0, (subtitle ~= "") and 18 or HEADER_HEIGHT),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = dragZone,
    })

    local subtitleLabel = new("TextLabel", {
        Position = UDim2.new(0, 14, 0, 26),
        Size = UDim2.new(1, -14, 0, 14),
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = subtitle,
        TextColor3 = Theme.TextMuted,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = (subtitle ~= ""),
        Parent = dragZone,
    })

    -- Body Container (Sidebar + Divider + Tab Pages)
    local sidebarWidth = math.clamp(math.floor(outerWidth * 0.30), 108, 150)

    local body = new("Frame", {
        Name = "Body",
        Position = UDim2.new(0, 0, 0, HEADER_HEIGHT),
        Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT),
        BackgroundTransparency = 1,
        Parent = mainFrame,
    })

    local sidebar = new("ScrollingFrame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.BorderLight,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = body,
    })
    addPadding(sidebar, 8, 8, 8, 8)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4),
        Parent = sidebar,
    })

    new("Frame", {
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = body,
    })

    local contentHolder = new("Frame", {
        Name = "ContentHolder",
        Position = UDim2.new(0, sidebarWidth + 1, 0, 0),
        Size = UDim2.new(1, -(sidebarWidth + 1), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body,
    })

    -- Notification Stack (bottom-right, independent of window visibility)
    local notifyHolder = new("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, 280, 1, -32),
        BackgroundTransparency = 1,
        ZIndex = 20,
        Parent = screenGui,
    })
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = notifyHolder,
    })

    local notifyCounter = 0

    function Window:Notify(opts)
        if self._destroyed then
            return
        end
        opts = (type(opts) == "table") and opts or {}
        local nTitle = tostring(opts.Title or "Notification")
        local nMessage = tostring(opts.Message or opts.Content or "")
        local nDuration = tonumber(opts.Duration) or 4
        local nType = string.lower(tostring(opts.Type or "info"))

        local accentColor = Theme.Accent
        local fallbackIcon = "bell"
        if nType == "success" then
            accentColor = Theme.Success
            fallbackIcon = "check"
        elseif nType == "warning" then
            accentColor = Theme.Warning
            fallbackIcon = "info"
        elseif nType == "error" or nType == "danger" then
            accentColor = Theme.Danger
            fallbackIcon = "x"
        end
        local nIcon = opts.Icon or fallbackIcon

        notifyCounter += 1
        local wrapper = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = notifyCounter,
            Parent = notifyHolder,
        })

        local card = new("TextButton", {
            Position = UDim2.new(1, 40, 0, 0),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Surface,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Parent = wrapper,
        })
        addCorner(card, 8)
        addStroke(card, Theme.BorderLight, 1, 0.15)

        local inner = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = card,
        })
        addPadding(inner, 10, 12, 13, 12)

        local iconBadge = new("Frame", {
            Size = UDim2.new(0, 22, 0, 22),
            BackgroundColor3 = accentColor,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            Parent = inner,
        })
        addCorner(iconBadge, 6)
        local iconFrame = createIcon(iconBadge, nIcon, 12, accentColor)
        iconFrame.AnchorPoint = Vector2.new(0.5, 0.5)
        iconFrame.Position = UDim2.new(0.5, 0, 0.5, 0)

        new("TextLabel", {
            Position = UDim2.new(0, 30, 0, 1),
            Size = UDim2.new(1, -30, 0, 16),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = nTitle,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = inner,
        })

        if nMessage ~= "" then
            new("TextLabel", {
                Position = UDim2.new(0, 30, 0, 18),
                Size = UDim2.new(1, -30, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = nMessage,
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = inner,
            })
        end

        local progressBar = new("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = accentColor,
            BorderSizePixel = 0,
            Parent = card,
        })

        tween(card, 0.24, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
        if nDuration > 0 then
            tween(progressBar, nDuration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
        end

        local dismissed = false
        local function dismiss()
            if dismissed or not wrapper.Parent then
                return
            end
            dismissed = true
            local out = tween(card, 0.18, { Position = UDim2.new(1, 40, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            if out then
                out.Completed:Wait()
            end
            if wrapper and wrapper.Parent then
                wrapper:Destroy()
            end
        end

        card.MouseButton1Click:Connect(function()
            task.spawn(dismiss)
        end)

        if nDuration > 0 then
            task.delay(nDuration, dismiss)
        end
    end

    -- Visibility, Minimize & Header Actions
    function Window:SetVisible(state)
        self._visible = (state == true)
        if self._rootFrame and self._rootFrame.Parent then
            self._rootFrame.Visible = self._visible
        end
    end

    function Window:Toggle()
        self:SetVisible(not self._visible)
    end

    function Window:SetTitle(newTitle)
        titleLabel.Text = tostring(newTitle or "")
    end

    function Window:SetSubtitle(newSub)
        local s = tostring(newSub or "")
        subtitleLabel.Text = s
        subtitleLabel.Visible = (s ~= "")
        titleLabel.Position = UDim2.new(0, 14, 0, (s ~= "") and 8 or 0)
        titleLabel.Size = UDim2.new(1, -14, 0, (s ~= "") and 18 or HEADER_HEIGHT)
    end

    function Window:SetToggleKeybind(keyCode)
        if typeof(keyCode) == "EnumItem" and keyCode.EnumType == Enum.KeyCode then
            self._toggleKeybind = keyCode
        end
    end

    minBtn.MouseButton1Click:Connect(function()
        Window._minimized = not Window._minimized
        if Window._minimized then
            tween(rootFrame, 0.2, {
                Size = UDim2.new(
                    Window._expandedSize.X.Scale,
                    Window._expandedSize.X.Offset,
                    0,
                    HEADER_HEIGHT
                ),
            })
        else
            tween(rootFrame, 0.2, { Size = Window._expandedSize })
        end
    end)

    closeBtn.MouseButton1Click:Connect(function()
        Window:SetVisible(false)
    end)

    -- Window Dragging (Mouse + Touch)
    if uiDraggable then
        local dragging = false
        local dragInput = nil
        local dragStart = nil
        local startPos = nil

        track(dragZone.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = rootFrame.Position

                local endedConn
                endedConn = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        if endedConn then
                            endedConn:Disconnect()
                        end
                    end
                end)
            end
        end))

        track(dragZone.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch then
                dragInput = input
            end
        end))

        track(UserInputService.InputChanged:Connect(function(input)
            if dragging and input == dragInput and dragStart and startPos then
                local delta = input.Position - dragStart
                rootFrame.Position = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
            end
        end))
    end

    -- Shared global drag/end routing for Sliders
    track(UserInputService.InputChanged:Connect(function(input)
        if Window._activeDrag and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            Window._activeDrag(input)
        end
    end))

    track(UserInputService.InputEnded:Connect(function(input)
        if Window._activeDrag and (input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch) then
            Window._activeDrag = nil
        end
    end))

    -- Global Keybind Handler (Toggle UI + Keybind Control Rebinding)
    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Window._destroyed then
            return
        end
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        if Window._activeKeyListener then
            Window._activeKeyListener(input.KeyCode)
            return
        end
        if gameProcessed or UserInputService:GetFocusedTextBox() ~= nil then
            return
        end
        if input.KeyCode == Window._toggleKeybind then
            Window:Toggle()
        end
    end))

    -- Clean Destruction
    function Window:Destroy()
        if self._destroyed then
            return
        end
        self._destroyed = true
        self._activeDrag = nil
        self._activeKeyListener = nil

        if self._name ~= "" and Library.Windows[self._name] == self then
            Library.Windows[self._name] = nil
        end

        for _, conn in ipairs(self._connections) do
            pcall(function()
                conn:Disconnect()
            end)
        end
        table.clear(self._connections)

        if self._screenGui then
            pcall(function()
                self._screenGui:Destroy()
            end)
            self._screenGui = nil
        end
    end

    -- Tab Selection
    function Window:SelectTab(tabRef)
        local target = nil
        if type(tabRef) == "table" then
            target = tabRef
        elseif type(tabRef) == "string" then
            for _, t in ipairs(self._tabs) do
                if t.Name == tabRef then
                    target = t
                    break
                end
            end
        end
        if not target or target == self._activeTab then
            return
        end
        for _, t in ipairs(self._tabs) do
            local active = (t == target)
            t._page.Visible = active
            tween(t._button, 0.16, {
                BackgroundColor3 = active and Theme.AccentSoft or Theme.Card,
                BackgroundTransparency = active and 0.15 or 1,
            })
            tween(t._indicator, 0.16, {
                Size = active and UDim2.new(0, 3, 0, 16) or UDim2.new(0, 3, 0, 0),
                BackgroundTransparency = active and 0 or 1,
            })
            tween(t._label, 0.16, {
                TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary,
            })
            if t._icon then
                setIconColor(t._icon, active and Theme.AccentHover or Theme.TextMuted, 0.16)
            end
        end
        self._activeTab = target
    end

    -- ========================================================================
    -- Tab Creation & Controls
    -- ========================================================================

    function Window:CreateTab(tabName, tabIcon)
        tabName = tostring(tabName or ("Tab " .. (#self._tabs + 1)))
        local hasIcon = type(tabIcon) == "string" and normalizeIconName(tabIcon) ~= ""

        local tabBtn = new("TextButton", {
            Name = "Tab_" .. tabName,
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = #self._tabs + 1,
            Parent = sidebar,
        })
        addCorner(tabBtn, 6)

        local indicator = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 0, 0.5, 0),
            Size = UDim2.new(0, 3, 0, 0),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Parent = tabBtn,
        })
        addCorner(indicator, 2)

        local iconHolder = nil
        local labelOffset = 10
        if hasIcon then
            iconHolder = createIcon(tabBtn, tabIcon, 14, Theme.TextMuted)
            iconHolder.AnchorPoint = Vector2.new(0, 0.5)
            iconHolder.Position = UDim2.new(0, 10, 0.5, 0)
            labelOffset = 30
        end

        local tabLabel = new("TextLabel", {
            Position = UDim2.new(0, labelOffset, 0, 0),
            Size = UDim2.new(1, -(labelOffset + 6), 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = tabName,
            TextColor3 = Theme.TextSecondary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = tabBtn,
        })

        local page = new("ScrollingFrame", {
            Name = "Page_" .. tabName,
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = Theme.BorderLight,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollingDirection = Enum.ScrollingDirection.Y,
            Visible = false,
            Parent = contentHolder,
        })
        addPadding(page, 10, 10, 12, 10)
        new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = page,
        })

        local Tab = {
            Name = tabName,
            _page = page,
            _button = tabBtn,
            _indicator = indicator,
            _label = tabLabel,
            _icon = iconHolder,
            _order = 0,
        }

        local function nextOrder()
            Tab._order += 1
            return Tab._order
        end

        tabBtn.MouseEnter:Connect(function()
            if Window._activeTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.45 })
                tween(tabLabel, 0.14, { TextColor3 = Theme.TextPrimary })
            end
        end)
        tabBtn.MouseLeave:Connect(function()
            if Window._activeTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundTransparency = 1 })
                tween(tabLabel, 0.14, { TextColor3 = Theme.TextSecondary })
            end
        end)
        tabBtn.MouseButton1Click:Connect(function()
            Window:SelectTab(Tab)
        end)

        table.insert(self._tabs, Tab)
        if #self._tabs == 1 then
            self:SelectTab(Tab)
        end

        -- Section
        function Tab:AddSection(sectionName, sectionIcon)
            local secText = tostring(sectionName or "")
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                LayoutOrder = nextOrder(),
                Parent = page,
            })

            local xOff = 2
            if type(sectionIcon) == "string" and normalizeIconName(sectionIcon) ~= "" then
                local ic = createIcon(row, sectionIcon, 12, Theme.AccentHover)
                ic.AnchorPoint = Vector2.new(0, 0.5)
                ic.Position = UDim2.new(0, 2, 0.5, 1)
                xOff = 20
            end

            local secLabel = new("TextLabel", {
                Position = UDim2.new(0, xOff, 0, 0),
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = string.upper(secText),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = row,
            })

            return {
                SetText = function(newText)
                    secLabel.Text = string.upper(tostring(newText or ""))
                end,
            }
        end

        function Tab:CreateSection(arg1, arg2)
            if type(arg1) == "table" then
                return self:AddSection(arg1.Name or arg1.Title, arg1.Icon)
            end
            return self:AddSection(arg1, arg2)
        end

        -- Divider
        function Tab:AddDivider()
            local wrap = new("Frame", {
                Size = UDim2.new(1, 0, 0, 8),
                BackgroundTransparency = 1,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
                Parent = wrap,
            })
        end

        function Tab:CreateDivider()
            return self:AddDivider()
        end

        -- Label
        function Tab:AddLabel(text)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0.45,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 7)
            addPadding(card, 8, 10, 8, 10)

            local lbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = tostring(text or ""),
                TextColor3 = Theme.TextSecondary,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })

            local handle = {}
            handle.SetText = function(newText)
                lbl.Text = tostring(newText or "")
            end
            handle.GetText = function()
                return lbl.Text
            end
            return handle
        end

        function Tab:CreateLabel(arg1)
            if type(arg1) == "table" then
                return self:AddLabel(arg1.Text or arg1.Name)
            end
            return self:AddLabel(arg1)
        end

        -- Paragraph
        function Tab:AddParagraph(pTitle, pContent)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 1, 0)
            addPadding(card, 9, 10, 9, 10)
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 3),
                Parent = card,
            })

            local tLbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(pTitle or ""),
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 1,
                Parent = card,
            })

            local cLbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = tostring(pContent or ""),
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 2,
                Parent = card,
            })

            local handle = {}
            handle.SetTitle = function(v)
                tLbl.Text = tostring(v or "")
            end
            handle.SetContent = function(v)
                cLbl.Text = tostring(v or "")
            end
            return handle
        end

        function Tab:CreateParagraph(opts)
            if type(opts) == "table" then
                return self:AddParagraph(opts.Title or opts.Name, opts.Content or opts.Message)
            end
            return self:AddParagraph(opts, "")
        end

        -- Button
        function Tab:AddButton(btnName, callback, description)
            btnName = tostring(btnName or "Button")
            local hasDesc = type(description) == "string" and description ~= ""
            local btn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 46 or 34),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(btn, 8)
            local borderStroke = addStroke(btn, Theme.Border, 1, 0)

            local lbl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, hasDesc and 7 or 0),
                Size = UDim2.new(1, -38, 0, hasDesc and 17 or 34),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = btnName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = btn,
            })

            if hasDesc then
                new("TextLabel", {
                    Position = UDim2.new(0, 12, 0, 24),
                    Size = UDim2.new(1, -38, 0, 14),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = description,
                    TextColor3 = Theme.TextMuted,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = btn,
                })
            end

            local chev = createIcon(btn, "chevron-right", 12, Theme.TextMuted)
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, -10, 0.5, 0)

            btn.MouseEnter:Connect(function()
                tween(btn, 0.14, { BackgroundColor3 = Theme.CardHover })
                tween(borderStroke, 0.14, { Color = Theme.BorderLight })
                setIconColor(chev, Theme.AccentHover, 0.14)
            end)
            btn.MouseLeave:Connect(function()
                tween(btn, 0.14, { BackgroundColor3 = Theme.Card })
                tween(borderStroke, 0.14, { Color = Theme.Border })
                setIconColor(chev, Theme.TextMuted, 0.14)
            end)
            btn.MouseButton1Down:Connect(function()
                tween(btn, 0.08, { BackgroundColor3 = Theme.AccentSoft })
            end)
            btn.MouseButton1Up:Connect(function()
                tween(btn, 0.12, { BackgroundColor3 = Theme.CardHover })
            end)
            btn.MouseButton1Click:Connect(function()
                safeCall(btnName, callback)
            end)

            local handle = {}
            handle.SetText = function(newText)
                lbl.Text = tostring(newText or "")
            end
            handle.Fire = function()
                safeCall(btnName, callback)
            end
            return handle
        end

        function Tab:CreateButton(opts)
            if type(opts) == "table" then
                return self:AddButton(opts.Name, opts.Callback, opts.Description)
            end
            return self:AddButton(opts)
        end

        -- Toggle
        function Tab:AddToggle(toggleName, defaultValue, callback, flagOverride)
            toggleName = tostring(toggleName or "Toggle")
            local cfgKey = flagOverride or controlKey(tabName, toggleName)
            local state = boolOrDefault(defaultValue, false)

            local saved = Window._config[cfgKey]
            if type(saved) == "boolean" then
                state = saved
            end

            local card = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            local borderStroke = addStroke(card, Theme.Border, 1, 0)

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -64, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = toggleName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            local track = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 36, 0, 18),
                BackgroundColor3 = state and Theme.Accent or Theme.Input,
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(track, 9)
            local trackStroke = addStroke(track, state and Theme.Accent or Theme.BorderLight, 1, 0)

            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = state and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0),
                Size = UDim2.new(0, 14, 0, 14),
                BackgroundColor3 = state and Theme.TextPrimary or Theme.TextSecondary,
                BorderSizePixel = 0,
                Parent = track,
            })
            addCorner(knob, 7)

            local function applyVisual(val, instant)
                local dur = instant and 0 or 0.16
                local bgCol = val and Theme.Accent or Theme.Input
                local stCol = val and Theme.Accent or Theme.BorderLight
                local knPos = val and UDim2.new(1, -16, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
                local knCol = val and Theme.TextPrimary or Theme.TextSecondary
                if dur == 0 then
                    track.BackgroundColor3 = bgCol
                    trackStroke.Color = stCol
                    knob.Position = knPos
                    knob.BackgroundColor3 = knCol
                else
                    tween(track, dur, { BackgroundColor3 = bgCol })
                    tween(trackStroke, dur, { Color = stCol })
                    tween(knob, dur, { Position = knPos, BackgroundColor3 = knCol })
                end
            end

            local function setValue(newVal, fireCallback)
                state = (newVal == true)
                applyVisual(state, false)
                Window:SetConfigValue(cfgKey, state)
                if fireCallback then
                    safeCall(toggleName, callback, state)
                end
            end

            card.MouseEnter:Connect(function()
                tween(card, 0.14, { BackgroundColor3 = Theme.CardHover })
                tween(borderStroke, 0.14, { Color = Theme.BorderLight })
            end)
            card.MouseLeave:Connect(function()
                tween(card, 0.14, { BackgroundColor3 = Theme.Card })
                tween(borderStroke, 0.14, { Color = Theme.Border })
            end)
            card.MouseButton1Click:Connect(function()
                setValue(not state, true)
            end)

            local handle = {}
            -- Dot notation required: Toggle.SetValue(val) / Toggle.GetValue()
            handle.SetValue = function(newVal)
                setValue(newVal, false)
            end
            handle.GetValue = function()
                return state
            end
            return handle
        end

        function Tab:CreateToggle(opts)
            if type(opts) == "table" then
                return self:AddToggle(opts.Name, opts.Default, opts.Callback, opts.Flag)
            end
            return self:AddToggle(opts)
        end

        -- Input (runs callback on FocusLost)
        function Tab:AddInput(inputName, placeholder, callback, defaultText, flagOverride, numeric)
            inputName = tostring(inputName or "Input")
            placeholder = tostring(placeholder or "Enter text...")
            local cfgKey = flagOverride or controlKey(tabName, inputName)
            local currentValue = (defaultText ~= nil) and tostring(defaultText) or ""

            local saved = Window._config[cfgKey]
            if type(saved) == "string" or type(saved) == "number" then
                currentValue = tostring(saved)
            end

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 56),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 1, 0)

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 6),
                Size = UDim2.new(1, -24, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = inputName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            local boxWrap = new("Frame", {
                Position = UDim2.new(0, 10, 0, 25),
                Size = UDim2.new(1, -20, 0, 24),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(boxWrap, 6)
            local boxStroke = addStroke(boxWrap, Theme.Border, 1, 0)

            local textBox = new("TextBox", {
                Position = UDim2.new(0, 8, 0, 0),
                Size = UDim2.new(1, -16, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = currentValue,
                PlaceholderText = placeholder,
                PlaceholderColor3 = Theme.TextMuted,
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
                Parent = boxWrap,
            })

            textBox.Focused:Connect(function()
                tween(boxStroke, 0.14, { Color = Theme.Accent })
            end)

            textBox.FocusLost:Connect(function()
                tween(boxStroke, 0.14, { Color = Theme.Border })
                local val = textBox.Text
                if numeric then
                    local num = tonumber(val)
                    if num == nil then
                        val = currentValue
                        textBox.Text = currentValue
                    else
                        val = tostring(num)
                    end
                end
                currentValue = val
                Window:SetConfigValue(cfgKey, currentValue)
                safeCall(inputName, callback, numeric and tonumber(currentValue) or currentValue)
            end)

            local handle = {}
            handle.SetValue = function(newVal)
                currentValue = tostring(newVal or "")
                textBox.Text = currentValue
                Window:SetConfigValue(cfgKey, currentValue)
            end
            handle.GetValue = function()
                return currentValue
            end
            return handle
        end

        function Tab:CreateInput(opts)
            if type(opts) == "table" then
                return self:AddInput(
                    opts.Name,
                    opts.Placeholder,
                    opts.Callback,
                    opts.Default,
                    opts.Flag,
                    opts.Numeric == true
                )
            end
            return self:AddInput(opts)
        end

        -- Dropdown (expandable accordion style for clean clipping inside small windows)
        function Tab:AddDropdown(dropName, dropOptions, defaultOption, callback, flagOverride)
            dropName = tostring(dropName or "Dropdown")
            local cfgKey = flagOverride or controlKey(tabName, dropName)
            local optionList = (type(dropOptions) == "table") and table.clone(dropOptions) or {}
            local selected = defaultOption

            if Window._config[cfgKey] ~= nil then
                selected = Window._config[cfgKey]
            end

            local isOpen = false
            local CLOSED_H = 36
            local ROW_H = 26
            local MAX_LIST_H = 132

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            local borderStroke = addStroke(card, Theme.Border, 1, 0)

            local headerBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(0.52, -12, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = dropName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = headerBtn,
            })

            local valueLabel = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -28, 0.5, 0),
                Size = UDim2.new(0.45, -16, 0, 20),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = (selected ~= nil) and tostring(selected) or "Select...",
                TextColor3 = (selected ~= nil) and Theme.AccentHover or Theme.TextMuted,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = headerBtn,
            })

            local chevron = createIcon(headerBtn, "chevron-down", 12, Theme.TextSecondary)
            chevron.AnchorPoint = Vector2.new(1, 0.5)
            chevron.Position = UDim2.new(1, -10, 0.5, 0)

            local listDivider = new("Frame", {
                Position = UDim2.new(0, 10, 0, CLOSED_H),
                Size = UDim2.new(1, -20, 0, 1),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
                Parent = card,
            })

            local listScroll = new("ScrollingFrame", {
                Position = UDim2.new(0, 8, 0, CLOSED_H + 5),
                Size = UDim2.new(1, -16, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                ScrollBarImageColor3 = Theme.BorderLight,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = card,
            })
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 2),
                Parent = listScroll,
            })

            local rowButtons = {}

            local function getListHeight()
                local count = #optionList
                if count == 0 then
                    return 28
                end
                local raw = (count * ROW_H) + (math.max(0, count - 1) * 2)
                return math.min(raw, MAX_LIST_H)
            end

            local function updateOpenHeight()
                local lh = getListHeight()
                listScroll.Size = UDim2.new(1, -16, 0, lh)
                if isOpen then
                    tween(card, 0.18, { Size = UDim2.new(1, 0, 0, CLOSED_H + lh + 11) })
                end
            end

            local function syncOptionVisuals()
                valueLabel.Text = (selected ~= nil) and tostring(selected) or "Select..."
                valueLabel.TextColor3 = (selected ~= nil) and Theme.AccentHover or Theme.TextMuted
                for _, entry in ipairs(rowButtons) do
                    local active = (entry.value == selected)
                    entry.btn.BackgroundColor3 = active and Theme.AccentSoft or Theme.Input
                    entry.btn.BackgroundTransparency = active and 0.15 or 0.55
                    entry.lbl.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
                    entry.check.Visible = active
                end
            end

            local function setOpen(openState)
                isOpen = openState
                listDivider.Visible = isOpen
                if isOpen then
                    local lh = getListHeight()
                    listScroll.Size = UDim2.new(1, -16, 0, lh)
                    tween(card, 0.18, { Size = UDim2.new(1, 0, 0, CLOSED_H + lh + 11) })
                    tween(chevron, 0.18, { Rotation = 180 })
                    tween(borderStroke, 0.16, { Color = Theme.BorderLight })
                else
                    tween(card, 0.16, { Size = UDim2.new(1, 0, 0, CLOSED_H) })
                    tween(chevron, 0.16, { Rotation = 0 })
                    tween(borderStroke, 0.16, { Color = Theme.Border })
                end
            end

            local function setValue(newVal, fireCallback)
                selected = newVal
                syncOptionVisuals()
                Window:SetConfigValue(cfgKey, selected)
                if fireCallback then
                    safeCall(dropName, callback, selected)
                end
            end

            local function buildRows()
                for _, child in ipairs(listScroll:GetChildren()) do
                    if child:IsA("GuiObject") then
                        child:Destroy()
                    end
                end
                table.clear(rowButtons)

                for i, opt in ipairs(optionList) do
                    local rowBtn = new("TextButton", {
                        Size = UDim2.new(1, 0, 0, ROW_H),
                        BackgroundColor3 = Theme.Input,
                        BackgroundTransparency = 0.55,
                        BorderSizePixel = 0,
                        Text = "",
                        AutoButtonColor = false,
                        LayoutOrder = i,
                        Parent = listScroll,
                    })
                    addCorner(rowBtn, 5)

                    local rowLbl = new("TextLabel", {
                        Position = UDim2.new(0, 8, 0, 0),
                        Size = UDim2.new(1, -28, 1, 0),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        Text = tostring(opt),
                        TextColor3 = Theme.TextSecondary,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = rowBtn,
                    })

                    local checkIc = createIcon(rowBtn, "check", 11, Theme.AccentHover)
                    checkIc.AnchorPoint = Vector2.new(1, 0.5)
                    checkIc.Position = UDim2.new(1, -7, 0.5, 0)
                    checkIc.Visible = false

                    rowBtn.MouseEnter:Connect(function()
                        if selected ~= opt then
                            tween(rowBtn, 0.12, { BackgroundTransparency = 0.1 })
                        end
                    end)
                    rowBtn.MouseLeave:Connect(function()
                        if selected ~= opt then
                            tween(rowBtn, 0.12, { BackgroundTransparency = 0.55 })
                        end
                    end)
                    rowBtn.MouseButton1Click:Connect(function()
                        setValue(opt, true)
                        setOpen(false)
                    end)

                    table.insert(rowButtons, {
                        value = opt,
                        btn = rowBtn,
                        lbl = rowLbl,
                        check = checkIc,
                    })
                end

                syncOptionVisuals()
                updateOpenHeight()
            end

            buildRows()
            listDivider.Visible = false

            headerBtn.MouseEnter:Connect(function()
                tween(card, 0.14, { BackgroundColor3 = Theme.CardHover })
            end)
            headerBtn.MouseLeave:Connect(function()
                tween(card, 0.14, { BackgroundColor3 = Theme.Card })
            end)
            headerBtn.MouseButton1Click:Connect(function()
                setOpen(not isOpen)
            end)

            local handle = {}
            handle.SetValue = function(newVal)
                setValue(newVal, false)
            end
            handle.GetValue = function()
                return selected
            end
            handle.Refresh = function(newOptions, newDefault)
                optionList = (type(newOptions) == "table") and table.clone(newOptions) or {}
                if newDefault ~= nil then
                    selected = newDefault
                    Window:SetConfigValue(cfgKey, selected)
                end
                buildRows()
            end
            return handle
        end

        function Tab:CreateDropdown(opts)
            if type(opts) == "table" then
                return self:AddDropdown(opts.Name, opts.Options, opts.Default, opts.Callback, opts.Flag)
            end
            return self:AddDropdown(opts)
        end

        -- Slider (bonus control with full config + dot-notation API)
        function Tab:AddSlider(sliderName, minVal, maxVal, defaultVal, callback, step, suffix, flagOverride)
            sliderName = tostring(sliderName or "Slider")
            minVal = tonumber(minVal) or 0
            maxVal = tonumber(maxVal) or 100
            if maxVal <= minVal then
                maxVal = minVal + 1
            end
            step = (type(step) == "number" and step > 0) and step or 1
            suffix = (type(suffix) == "string") and suffix or ""
            local cfgKey = flagOverride or controlKey(tabName, sliderName)

            local currentValue = roundToStep(tonumber(defaultVal) or minVal, minVal, maxVal, step)
            local saved = Window._config[cfgKey]
            if type(saved) == "number" then
                currentValue = roundToStep(saved, minVal, maxVal, step)
            end

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 1, 0)

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 7),
                Size = UDim2.new(0.68, -12, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = sliderName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            local valLbl = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 7),
                Size = UDim2.new(0.32, 0, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(currentValue) .. suffix,
                TextColor3 = Theme.AccentHover,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = card,
            })

            local barHit = new("TextButton", {
                Position = UDim2.new(0, 12, 0, 29),
                Size = UDim2.new(1, -24, 0, 12),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })

            local barBg = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Parent = barHit,
            })
            addCorner(barBg, 3)

            local alpha = (currentValue - minVal) / (maxVal - minVal)
            local fill = new("Frame", {
                Size = UDim2.new(alpha, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = barBg,
            })
            addCorner(fill, 3)

            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(alpha, 0, 0.5, 0),
                Size = UDim2.new(0, 12, 0, 12),
                BackgroundColor3 = Theme.TextPrimary,
                BorderSizePixel = 0,
                Parent = barBg,
            })
            addCorner(knob, 6)
            addStroke(knob, Theme.Accent, 1.5, 0)

            local function applyValue(newVal, fireCallback)
                local snapped = roundToStep(tonumber(newVal) or currentValue, minVal, maxVal, step)
                currentValue = snapped
                local pct = (snapped - minVal) / (maxVal - minVal)
                fill.Size = UDim2.new(pct, 0, 1, 0)
                knob.Position = UDim2.new(pct, 0, 0.5, 0)
                valLbl.Text = tostring(snapped) .. suffix
                Window:SetConfigValue(cfgKey, snapped)
                if fireCallback then
                    safeCall(sliderName, callback, snapped)
                end
            end

            local function updateFromInput(input)
                local width = barBg.AbsoluteSize.X
                if width <= 0 then
                    return
                end
                local rel = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / width, 0, 1)
                applyValue(minVal + rel * (maxVal - minVal), true)
            end

            barHit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    updateFromInput(input)
                    Window._activeDrag = updateFromInput
                end
            end)

            local handle = {}
            handle.SetValue = function(newVal)
                applyValue(newVal, false)
            end
            handle.GetValue = function()
                return currentValue
            end
            return handle
        end

        function Tab:CreateSlider(opts)
            if type(opts) == "table" then
                return self:AddSlider(
                    opts.Name,
                    opts.Min,
                    opts.Max,
                    opts.Default,
                    opts.Callback,
                    opts.Step,
                    opts.Suffix,
                    opts.Flag
                )
            end
            return self:AddSlider(opts)
        end

        -- Keybind (stores KeyCode.Name as JSON-safe string)
        function Tab:AddKeybind(bindName, defaultKey, callback, flagOverride)
            bindName = tostring(bindName or "Keybind")
            local cfgKey = flagOverride or controlKey(tabName, bindName)
            local currentKey = (typeof(defaultKey) == "EnumItem" and defaultKey.EnumType == Enum.KeyCode)
                and defaultKey
                or Enum.KeyCode.None

            local saved = Window._config[cfgKey]
            if type(saved) == "string" then
                local okEnum, parsed = pcall(function()
                    return Enum.KeyCode[saved]
                end)
                if okEnum and parsed then
                    currentKey = parsed
                end
            end

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 1, 0)

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -104, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = bindName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            local keyBtn = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 0, 0, 22),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamSemibold,
                Text = (currentKey == Enum.KeyCode.None) and "None" or currentKey.Name,
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                AutoButtonColor = false,
                Parent = card,
            })
            addCorner(keyBtn, 5)
            local keyStroke = addStroke(keyBtn, Theme.Border, 1, 0)
            addPadding(keyBtn, 0, 8, 0, 8)

            local function applyKey(kc)
                currentKey = (typeof(kc) == "EnumItem" and kc.EnumType == Enum.KeyCode) and kc or Enum.KeyCode.None
                keyBtn.Text = (currentKey == Enum.KeyCode.None) and "None" or currentKey.Name
                keyBtn.TextColor3 = Theme.TextSecondary
                keyStroke.Color = Theme.Border
                Window:SetConfigValue(cfgKey, currentKey.Name)
            end

            keyBtn.MouseButton1Click:Connect(function()
                keyBtn.Text = "..."
                keyBtn.TextColor3 = Theme.AccentHover
                keyStroke.Color = Theme.Accent
                Window._activeKeyListener = function(pressed)
                    Window._activeKeyListener = nil
                    if pressed == Enum.KeyCode.Escape then
                        applyKey(currentKey)
                    elseif pressed == Enum.KeyCode.Backspace then
                        applyKey(Enum.KeyCode.None)
                    else
                        applyKey(pressed)
                    end
                end
            end)

            track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed or Window._activeKeyListener or UserInputService:GetFocusedTextBox() ~= nil then
                    return
                end
                if input.UserInputType == Enum.UserInputType.Keyboard
                    and currentKey ~= Enum.KeyCode.None
                    and input.KeyCode == currentKey then
                    safeCall(bindName, callback, currentKey)
                end
            end))

            local handle = {}
            handle.SetValue = function(kc)
                applyKey(kc)
            end
            handle.GetValue = function()
                return currentKey
            end
            return handle
        end

        function Tab:CreateKeybind(opts)
            if type(opts) == "table" then
                return self:AddKeybind(opts.Name, opts.Default, opts.Callback, opts.Flag)
            end
            return self:AddKeybind(opts)
        end

        -- Color Picker (stores {R,G,B} table so JSONEncode works cleanly)
        function Tab:AddColorPicker(pickerName, defaultColor, callback, flagOverride)
            pickerName = tostring(pickerName or "Color")
            local cfgKey = flagOverride or controlKey(tabName, pickerName)
            local currentColor = (typeof(defaultColor) == "Color3") and defaultColor or Theme.Accent

            local saved = Window._config[cfgKey]
            if type(saved) == "table" and saved.R and saved.G and saved.B then
                currentColor = Color3.fromRGB(saved.R, saved.G, saved.B)
            end

            local r = math.floor(currentColor.R * 255 + 0.5)
            local g = math.floor(currentColor.G * 255 + 0.5)
            local b = math.floor(currentColor.B * 255 + 0.5)
            local isOpen = false
            local CLOSED_H = 36
            local OPEN_H = 114

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Theme.Border, 1, 0)

            local headerBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })

            new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -110, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = pickerName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = headerBtn,
            })

            local hexLbl = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -46, 0.5, 0),
                Size = UDim2.new(0, 56, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = colorToHex(currentColor),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = headerBtn,
            })

            local swatch = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 28, 0, 18),
                BackgroundColor3 = currentColor,
                BorderSizePixel = 0,
                Parent = headerBtn,
            })
            addCorner(swatch, 5)
            addStroke(swatch, Theme.BorderLight, 1, 0)

            local drawers = {}
            local function syncColor(fireCallback)
                currentColor = Color3.fromRGB(r, g, b)
                swatch.BackgroundColor3 = currentColor
                hexLbl.Text = colorToHex(currentColor)
                for _, d in ipairs(drawers) do
                    local val = (d.ch == "R") and r or ((d.ch == "G") and g or b)
                    d.fill.Size = UDim2.new(val / 255, 0, 1, 0)
                    d.num.Text = tostring(val)
                end
                Window:SetConfigValue(cfgKey, { R = r, G = g, B = b })
                if fireCallback then
                    safeCall(pickerName, callback, currentColor)
                end
            end

            local channels = {
                { key = "R", col = Color3.fromRGB(239, 68, 68), y = 44 },
                { key = "G", col = Color3.fromRGB(34, 197, 94), y = 68 },
                { key = "B", col = Color3.fromRGB(59, 130, 246), y = 92 },
            }

            for _, ch in ipairs(channels) do
                new("TextLabel", {
                    Position = UDim2.new(0, 12, 0, ch.y - 6),
                    Size = UDim2.new(0, 14, 0, 14),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.GothamBold,
                    Text = ch.key,
                    TextColor3 = ch.col,
                    TextSize = 10,
                    Parent = card,
                })

                local numLbl = new("TextLabel", {
                    AnchorPoint = Vector2.new(1, 0),
                    Position = UDim2.new(1, -12, 0, ch.y - 6),
                    Size = UDim2.new(0, 26, 0, 14),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = tostring((ch.key == "R") and r or ((ch.key == "G") and g or b)),
                    TextColor3 = Theme.TextSecondary,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = card,
                })

                local hit = new("TextButton", {
                    Position = UDim2.new(0, 30, 0, ch.y - 5),
                    Size = UDim2.new(1, -74, 0, 12),
                    BackgroundTransparency = 1,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = card,
                })
                local bg = new("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.new(0, 0, 0.5, 0),
                    Size = UDim2.new(1, 0, 0, 5),
                    BackgroundColor3 = Theme.Input,
                    BorderSizePixel = 0,
                    Parent = hit,
                })
                addCorner(bg, 3)

                local initialVal = (ch.key == "R") and r or ((ch.key == "G") and g or b)
                local chFill = new("Frame", {
                    Size = UDim2.new(initialVal / 255, 0, 1, 0),
                    BackgroundColor3 = ch.col,
                    BorderSizePixel = 0,
                    Parent = bg,
                })
                addCorner(chFill, 3)

                local function dragCh(input)
                    local w = bg.AbsoluteSize.X
                    if w <= 0 then
                        return
                    end
                    local pct = math.clamp((input.Position.X - bg.AbsolutePosition.X) / w, 0, 1)
                    local v = math.floor(pct * 255 + 0.5)
                    if ch.key == "R" then
                        r = v
                    elseif ch.key == "G" then
                        g = v
                    else
                        b = v
                    end
                    syncColor(true)
                end

                hit.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1
                        or input.UserInputType == Enum.UserInputType.Touch then
                        dragCh(input)
                        Window._activeDrag = dragCh
                    end
                end)

                table.insert(drawers, { ch = ch.key, fill = chFill, num = numLbl })
            end

            headerBtn.MouseButton1Click:Connect(function()
                isOpen = not isOpen
                tween(card, 0.18, { Size = UDim2.new(1, 0, 0, isOpen and OPEN_H or CLOSED_H) })
            end)

            local handle = {}
            handle.SetValue = function(color3)
                if typeof(color3) == "Color3" then
                    r = math.floor(color3.R * 255 + 0.5)
                    g = math.floor(color3.G * 255 + 0.5)
                    b = math.floor(color3.B * 255 + 0.5)
                    syncColor(false)
                end
            end
            handle.GetValue = function()
                return currentColor
            end
            return handle
        end

        function Tab:CreateColorPicker(opts)
            if type(opts) == "table" then
                return self:AddColorPicker(opts.Name, opts.Default, opts.Callback, opts.Flag)
            end
            return self:AddColorPicker(opts)
        end

        -- Discord Embed Component (safe clipboard fallback)
        function Tab:AddDiscord(discordTitle, invite, description, buttonText)
            local inviteStr = tostring(invite or "")
            local btnLabel = tostring(buttonText or "Copy Invite")
            local hasDesc = type(description) == "string" and description ~= ""

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, hasDesc and 78 or 60),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            addCorner(card, 8)
            addStroke(card, Color3.fromRGB(88, 101, 242), 1, 0.55)

            local badge = new("Frame", {
                Position = UDim2.new(0, 10, 0, 10),
                Size = UDim2.new(0, 28, 0, 28),
                BackgroundColor3 = Color3.fromRGB(88, 101, 242),
                BackgroundTransparency = 0.2,
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(badge, 7)
            local ic = createIcon(badge, "discord", 15, Theme.TextPrimary)
            ic.AnchorPoint = Vector2.new(0.5, 0.5)
            ic.Position = UDim2.new(0.5, 0, 0.5, 0)

            new("TextLabel", {
                Position = UDim2.new(0, 46, 0, 10),
                Size = UDim2.new(1, -56, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = tostring(discordTitle or "Discord"),
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            new("TextLabel", {
                Position = UDim2.new(0, 46, 0, 26),
                Size = UDim2.new(1, -56, 0, hasDesc and 14 or 12),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = hasDesc and description or inviteStr,
                TextColor3 = Theme.TextMuted,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })

            local copyBtn = new("TextButton", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 10, 1, -10),
                Size = UDim2.new(1, -20, 0, 24),
                BackgroundColor3 = Color3.fromRGB(88, 101, 242),
                BorderSizePixel = 0,
                Font = Enum.Font.GothamSemibold,
                Text = btnLabel,
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                AutoButtonColor = false,
                Parent = card,
            })
            addCorner(copyBtn, 6)

            copyBtn.MouseEnter:Connect(function()
                tween(copyBtn, 0.14, { BackgroundColor3 = Color3.fromRGB(108, 120, 250) })
            end)
            copyBtn.MouseLeave:Connect(function()
                tween(copyBtn, 0.14, { BackgroundColor3 = Color3.fromRGB(88, 101, 242) })
            end)
            copyBtn.MouseButton1Click:Connect(function()
                local copied = copyToClipboard(inviteStr)
                if copied then
                    Window:Notify({
                        Title = "Copied",
                        Message = "Discord invite copied to clipboard.",
                        Type = "success",
                        Duration = 3,
                    })
                else
                    Window:Notify({
                        Title = "Clipboard Unavailable",
                        Message = inviteStr,
                        Type = "warning",
                        Duration = 5,
                    })
                end
            end)
        end

        function Tab:CreateDiscord(opts)
            if type(opts) == "table" then
                return self:AddDiscord(opts.Name or opts.Title, opts.Invite, opts.Description, opts.ButtonText)
            end
            return self:AddDiscord(opts)
        end

        return Tab
    end

    if name ~= "" then
        self.Windows[name] = Window
    end

    return Window
end

return Library
