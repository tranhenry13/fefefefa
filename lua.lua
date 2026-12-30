-- code/library.lua (v2.0.0)
-- Modern Luau UI Library
-- Compatible with PlayerGui (Roblox Studio) and CoreGui / gethui client environments.

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local Stats = game:GetService("Stats")

local Library = {}
Library.__index = Library
Library.Version = "2.0.0"
Library.Windows = {}

-- ============================================================================
-- Built-in Theme Presets (instant, lag-free swaps via ThemeRegistry)
-- ============================================================================

Library.Themes = {
    Obsidian = {
        Background    = Color3.fromRGB(13, 14, 19),
        Surface       = Color3.fromRGB(19, 21, 28),
        Sidebar       = Color3.fromRGB(16, 18, 24),
        Card          = Color3.fromRGB(25, 28, 37),
        CardHover     = Color3.fromRGB(33, 37, 49),
        Input         = Color3.fromRGB(15, 17, 23),
        Accent        = Color3.fromRGB(99, 102, 241),
        AccentHover   = Color3.fromRGB(129, 140, 248),
        AccentSoft    = Color3.fromRGB(39, 42, 82),
        Border        = Color3.fromRGB(43, 47, 62),
        BorderLight   = Color3.fromRGB(68, 75, 98),
        GlassStart    = Color3.fromRGB(120, 130, 165),
        GlassEnd      = Color3.fromRGB(36, 40, 54),
        TextPrimary   = Color3.fromRGB(244, 246, 251),
        TextSecondary = Color3.fromRGB(158, 170, 190),
        TextMuted     = Color3.fromRGB(102, 115, 136),
        Success       = Color3.fromRGB(34, 197, 94),
        Warning       = Color3.fromRGB(245, 158, 11),
        Danger        = Color3.fromRGB(239, 68, 68),
        Info          = Color3.fromRGB(59, 130, 246),
        CodeBg        = Color3.fromRGB(11, 13, 18),
    },
    Midnight = {
        Background    = Color3.fromRGB(10, 14, 24),
        Surface       = Color3.fromRGB(15, 21, 35),
        Sidebar       = Color3.fromRGB(12, 17, 29),
        Card          = Color3.fromRGB(20, 28, 46),
        CardHover     = Color3.fromRGB(28, 38, 61),
        Input         = Color3.fromRGB(12, 17, 28),
        Accent        = Color3.fromRGB(56, 189, 248),
        AccentHover   = Color3.fromRGB(125, 211, 252),
        AccentSoft    = Color3.fromRGB(20, 52, 78),
        Border        = Color3.fromRGB(34, 48, 74),
        BorderLight   = Color3.fromRGB(58, 80, 118),
        GlassStart    = Color3.fromRGB(92, 160, 215),
        GlassEnd      = Color3.fromRGB(28, 42, 68),
        TextPrimary   = Color3.fromRGB(240, 249, 255),
        TextSecondary = Color3.fromRGB(148, 179, 207),
        TextMuted     = Color3.fromRGB(94, 121, 148),
        Success       = Color3.fromRGB(52, 211, 153),
        Warning       = Color3.fromRGB(251, 191, 36),
        Danger        = Color3.fromRGB(248, 113, 113),
        Info          = Color3.fromRGB(56, 189, 248),
        CodeBg        = Color3.fromRGB(8, 12, 20),
    },
    Nord = {
        Background    = Color3.fromRGB(36, 41, 51),
        Surface       = Color3.fromRGB(46, 52, 64),
        Sidebar       = Color3.fromRGB(41, 46, 57),
        Card          = Color3.fromRGB(59, 66, 82),
        CardHover     = Color3.fromRGB(67, 76, 94),
        Input         = Color3.fromRGB(42, 47, 58),
        Accent        = Color3.fromRGB(136, 192, 208),
        AccentHover   = Color3.fromRGB(163, 212, 224),
        AccentSoft    = Color3.fromRGB(62, 86, 98),
        Border        = Color3.fromRGB(76, 86, 106),
        BorderLight   = Color3.fromRGB(102, 115, 138),
        GlassStart    = Color3.fromRGB(145, 170, 190),
        GlassEnd      = Color3.fromRGB(68, 76, 94),
        TextPrimary   = Color3.fromRGB(236, 239, 244),
        TextSecondary = Color3.fromRGB(203, 210, 222),
        TextMuted     = Color3.fromRGB(140, 152, 172),
        Success       = Color3.fromRGB(163, 190, 140),
        Warning       = Color3.fromRGB(235, 203, 139),
        Danger        = Color3.fromRGB(191, 97, 106),
        Info          = Color3.fromRGB(129, 161, 193),
        CodeBg        = Color3.fromRGB(32, 36, 45),
    },
    Emerald = {
        Background    = Color3.fromRGB(11, 17, 15),
        Surface       = Color3.fromRGB(16, 25, 21),
        Sidebar       = Color3.fromRGB(13, 21, 18),
        Card          = Color3.fromRGB(22, 34, 29),
        CardHover     = Color3.fromRGB(29, 45, 38),
        Input         = Color3.fromRGB(13, 20, 17),
        Accent        = Color3.fromRGB(16, 185, 129),
        AccentHover   = Color3.fromRGB(52, 211, 153),
        AccentSoft    = Color3.fromRGB(18, 62, 48),
        Border        = Color3.fromRGB(36, 56, 47),
        BorderLight   = Color3.fromRGB(55, 86, 72),
        GlassStart    = Color3.fromRGB(78, 170, 134),
        GlassEnd      = Color3.fromRGB(28, 44, 37),
        TextPrimary   = Color3.fromRGB(236, 253, 245),
        TextSecondary = Color3.fromRGB(148, 184, 168),
        TextMuted     = Color3.fromRGB(92, 125, 110),
        Success       = Color3.fromRGB(34, 197, 94),
        Warning       = Color3.fromRGB(245, 158, 11),
        Danger        = Color3.fromRGB(239, 68, 68),
        Info          = Color3.fromRGB(56, 189, 248),
        CodeBg        = Color3.fromRGB(9, 14, 12),
    },
    Rose = {
        Background    = Color3.fromRGB(18, 13, 17),
        Surface       = Color3.fromRGB(25, 18, 24),
        Sidebar       = Color3.fromRGB(21, 15, 20),
        Card          = Color3.fromRGB(34, 24, 32),
        CardHover     = Color3.fromRGB(45, 32, 42),
        Input         = Color3.fromRGB(20, 14, 19),
        Accent        = Color3.fromRGB(244, 63, 94),
        AccentHover   = Color3.fromRGB(251, 113, 133),
        AccentSoft    = Color3.fromRGB(78, 27, 40),
        Border        = Color3.fromRGB(59, 41, 55),
        BorderLight   = Color3.fromRGB(92, 63, 84),
        GlassStart    = Color3.fromRGB(215, 108, 134),
        GlassEnd      = Color3.fromRGB(46, 32, 42),
        TextPrimary   = Color3.fromRGB(255, 241, 242),
        TextSecondary = Color3.fromRGB(196, 162, 174),
        TextMuted     = Color3.fromRGB(134, 104, 116),
        Success       = Color3.fromRGB(52, 211, 153),
        Warning       = Color3.fromRGB(251, 191, 36),
        Danger        = Color3.fromRGB(244, 63, 94),
        Info          = Color3.fromRGB(96, 165, 250),
        CodeBg        = Color3.fromRGB(14, 10, 13),
    },
    Light = {
        Background    = Color3.fromRGB(242, 244, 248),
        Surface       = Color3.fromRGB(255, 255, 255),
        Sidebar       = Color3.fromRGB(248, 249, 252),
        Card          = Color3.fromRGB(255, 255, 255),
        CardHover     = Color3.fromRGB(238, 241, 248),
        Input         = Color3.fromRGB(241, 244, 249),
        Accent        = Color3.fromRGB(79, 70, 229),
        AccentHover   = Color3.fromRGB(99, 102, 241),
        AccentSoft    = Color3.fromRGB(224, 227, 255),
        Border        = Color3.fromRGB(218, 223, 233),
        BorderLight   = Color3.fromRGB(185, 194, 210),
        GlassStart    = Color3.fromRGB(255, 255, 255),
        GlassEnd      = Color3.fromRGB(195, 204, 220),
        TextPrimary   = Color3.fromRGB(17, 24, 39),
        TextSecondary = Color3.fromRGB(75, 85, 99),
        TextMuted     = Color3.fromRGB(120, 130, 148),
        Success       = Color3.fromRGB(22, 163, 74),
        Warning       = Color3.fromRGB(217, 119, 6),
        Danger        = Color3.fromRGB(220, 38, 38),
        Info          = Color3.fromRGB(37, 99, 235),
        CodeBg        = Color3.fromRGB(234, 238, 245),
    },
}

-- Active global theme (mutable reference table, kept compatible with v1)
Library.Theme = table.clone(Library.Themes.Obsidian)

function Library:RegisterTheme(name, palette)
    if type(name) ~= "string" or type(palette) ~= "table" then
        return
    end
    local merged = table.clone(self.Themes.Obsidian)
    for k, v in pairs(palette) do
        if typeof(v) == "Color3" then
            merged[k] = v
        end
    end
    self.Themes[name] = merged
end

function Library:GetThemes()
    local names = {}
    for k in pairs(self.Themes) do
        table.insert(names, k)
    end
    table.sort(names)
    return names
end

-- Local icon map (keys omit "lucide-"). Procedural vector icons render if empty.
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
    lock            = "",
    refresh         = "",
    terminal        = "",
    star            = "",
    ["alert-triangle"] = "",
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
-- Safe Environment & Utility Helpers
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
    return ok and fn or nil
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
    return pcall(clipFn, tostring(text))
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
            if not pcall(makeFolderFn, current) then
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
        CornerRadius = UDim.new(0, radius or 8),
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

-- Roblox glass border: pure white UIStroke + child UIGradient (required for gradient to show)
local function addGlassStroke(parent, theme, thickness, transparency, rotation)
    local stroke = new("UIStroke", {
        Color = Color3.new(1, 1, 1),
        Thickness = thickness or 1,
        Transparency = transparency or 0.35,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
    local grad = new("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, theme.GlassStart),
            ColorSequenceKeypoint.new(0.5, theme.Border),
            ColorSequenceKeypoint.new(1, theme.GlassEnd),
        }),
        Rotation = rotation or 135,
        Parent = stroke,
    })
    return stroke, grad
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

-- Optional native UIBlur probe (Studio Beta Dec 2026); safely ignored if unavailable
local function tryAddUIBlur(parent, tintColor, transparency)
    local ok, blur = pcall(function()
        local b = Instance.new("UIBlur")
        if tintColor then
            b.Color = tintColor
        end
        b.Transparency = transparency or 0.15
        b.Enabled = true
        b.Parent = parent
        return b
    end)
    return ok and blur or nil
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
        warn(("[UI Library v2] Error in %s: %s"):format(tostring(label), tostring(err)))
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

local function hexToColor(str)
    if type(str) ~= "string" then
        return nil
    end
    local hex = str:gsub("#", ""):gsub("%s+", "")
    if #hex == 3 then
        hex = hex:sub(1, 1):rep(2) .. hex:sub(2, 2):rep(2) .. hex:sub(3, 3):rep(2)
    end
    if #hex ~= 6 then
        return nil
    end
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    if not r or not g or not b then
        return nil
    end
    return Color3.fromRGB(r, g, b)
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
    elseif key == "info" or key == "alert-triangle" then
        drawOutlineBox(holder, 0.5, 0.5, 0.84, 0.84, key == "info" and s or 3, color, t)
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
    elseif key == "code" or key == "terminal" then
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
    elseif key == "lock" then
        drawOutlineBox(holder, 0.5, 0.62, 0.68, 0.48, 2, color, t)
        drawOutlineBox(holder, 0.5, 0.32, 0.42, 0.38, s, color, t)
    elseif key == "refresh" then
        drawOutlineBox(holder, 0.5, 0.5, 0.74, 0.74, s, color, t)
        drawLine(holder, 0.76, 0.28, s * 0.28, t, 35, color)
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
    elseif key == "star" then
        drawLine(holder, 0.5, 0.5, s * 0.72, t, 0, color)
        drawLine(holder, 0.5, 0.5, t, s * 0.72, 0, color)
        drawLine(holder, 0.5, 0.5, s * 0.55, t, 45, color)
        drawLine(holder, 0.5, 0.5, s * 0.55, t, -45, color)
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
    if not holder then
        return
    end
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
-- Theme Registry & Shared Element Utilities (Lock, Tooltip, Dependency)
-- ============================================================================

local function createThemeRegistry(initialTheme)
    local registry = {
        Theme = table.clone(initialTheme),
        Bindings = {},
        Gradients = {},
        Callbacks = {},
    }

    function registry:Bind(inst, prop, key)
        if inst and prop and key then
            inst[prop] = self.Theme[key]
            table.insert(self.Bindings, { inst = inst, prop = prop, key = key })
        end
        return inst
    end

    function registry:BindGlassGradient(grad)
        if grad then
            table.insert(self.Gradients, grad)
        end
        return grad
    end

    function registry:OnChange(fn)
        if type(fn) == "function" then
            table.insert(self.Callbacks, fn)
        end
    end

    function registry:Apply(newTheme)
        for k, v in pairs(newTheme) do
            self.Theme[k] = v
        end
        -- Prune destroyed instances while updating live ones (instant, zero tween lag)
        for i = #self.Bindings, 1, -1 do
            local entry = self.Bindings[i]
            if not entry.inst or not entry.inst.Parent then
                table.remove(self.Bindings, i)
            else
                local c = self.Theme[entry.key]
                if c then
                    entry.inst[entry.prop] = c
                end
            end
        end
        local seq = ColorSequence.new({
            ColorSequenceKeypoint.new(0, self.Theme.GlassStart),
            ColorSequenceKeypoint.new(0.5, self.Theme.Border),
            ColorSequenceKeypoint.new(1, self.Theme.GlassEnd),
        })
        for i = #self.Gradients, 1, -1 do
            local g = self.Gradients[i]
            if not g or not g.Parent then
                table.remove(self.Gradients, i)
            else
                g.Color = seq
            end
        end
        for _, fn in ipairs(self.Callbacks) do
            safeCall("ThemeOnChange", fn, self.Theme)
        end
    end

    function registry:Clear()
        table.clear(self.Bindings)
        table.clear(self.Gradients)
        table.clear(self.Callbacks)
    end

    return registry
end

local function attachElementBase(Window, card, searchText, tooltipText)
    local Theme = Window._theme
    local lockOverlay = nil
    local locked = false
    local token = 0

    local base = {
        _card = card,
        _search = string.lower(tostring(searchText or "")),
        _locked = false,
        _depVisible = true,
        _searchVisible = true,
    }

    local function refreshVisibility()
        if card and card.Parent then
            card.Visible = (base._depVisible and base._searchVisible)
        end
    end

    function base.Lock(reason)
        if locked then
            if lockOverlay and reason then
                local r = lockOverlay:FindFirstChild("Reason")
                if r then r.Text = tostring(reason) end
            end
            return
        end
        locked = true
        base._locked = true
        lockOverlay = new("TextButton", {
            Name = "LockOverlay",
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.42,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 12,
            Parent = card,
        })
        addCorner(lockOverlay, 8)
        local pill = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, 0),
            Size = UDim2.new(0, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = lockOverlay,
        })
        addCorner(pill, 10)
        addStroke(pill, Theme.BorderLight, 1, 0.2)
        addPadding(pill, 0, 8, 0, 6)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = pill,
        })
        createIcon(pill, "lock", 11, Theme.Warning)
        new("TextLabel", {
            Name = "Reason",
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = tostring(reason or "Locked"),
            TextColor3 = Theme.TextPrimary,
            TextSize = 10,
            Parent = pill,
        })
    end

    function base.Unlock()
        locked = false
        base._locked = false
        if lockOverlay then
            lockOverlay:Destroy()
            lockOverlay = nil
        end
    end

    function base.SetVisible(state)
        base._depVisible = (state == true)
        refreshVisibility()
    end

    function base.Destroy()
        if card and card.Parent then
            card:Destroy()
        end
    end

    function base._setSearchMatch(matched)
        base._searchVisible = (matched == true)
        refreshVisibility()
    end

    if type(tooltipText) == "string" and tooltipText ~= "" then
        card.MouseEnter:Connect(function()
            token += 1
            local myToken = token
            task.delay(0.35, function()
                if myToken == token and card.Parent and Window._showTooltip then
                    Window._showTooltip(tooltipText, card)
                end
            end)
        end)
        card.MouseLeave:Connect(function()
            token += 1
            if Window._hideTooltip then
                Window._hideTooltip()
            end
        end)
    end

    return base
end

-- ============================================================================
-- Draggable Floating OpenButton (fixes mobile/minimized reopen ergonomics)
-- ============================================================================

local function buildOpenButton(Window, screenGui, opts)
    local TR = Window._themeReg
    local Theme = Window._theme
    local labelText = (type(opts) == "table" and opts.Title) or (Window._title ~= "" and Window._title) or "Open UI"
    local iconName = (type(opts) == "table" and opts.Icon) or "layers"

    local pill = new("TextButton", {
        Name = "OpenButton",
        Position = UDim2.new(0, 18, 0.5, -18),
        Size = UDim2.new(0, 0, 0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.08,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 40,
        Parent = screenGui,
    })
    TR:Bind(pill, "BackgroundColor3", "Surface")
    addCorner(pill, 17)
    local _, grad = addGlassStroke(pill, Theme, 1.2, 0.2, 135)
    TR:BindGlassGradient(grad)
    addPadding(pill, 0, 12, 0, 10)

    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = pill,
    })

    local ic = createIcon(pill, iconName, 14, Theme.AccentHover)
    TR:OnChange(function(t)
        setIconColor(ic, t.AccentHover, 0)
    end)

    local lbl = new("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamSemibold,
        Text = tostring(labelText),
        TextColor3 = Theme.TextPrimary,
        TextSize = 12,
        Parent = pill,
    })
    TR:Bind(lbl, "TextColor3", "TextPrimary")

    -- Distinguish quick tap/click from drag
    local dragging = false
    local moved = false
    local dragStart, startPos, dragInput

    pill.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            moved = false
            dragStart = input.Position
            startPos = pill.Position
            local conn
            conn = input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    conn:Disconnect()
                end
            end)
        end
    end)
    pill.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    table.insert(Window._connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and input == dragInput and dragStart and startPos then
            local delta = input.Position - dragStart
            if delta.Magnitude > 6 then
                moved = true
            end
            pill.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end))

    pill.MouseButton1Click:Connect(function()
        if not moved then
            Window:SetVisible(true)
        end
    end)

    return pill
end

-- ============================================================================
-- Modal Dialog Builder (Fluent / MacLib / WindUI style)
-- ============================================================================

local function openDialog(Window, mainFrame, opts)
    opts = (type(opts) == "table") and opts or {}
    local Theme = Window._theme
    local title = tostring(opts.Title or "Confirm")
    local content = tostring(opts.Content or opts.Message or "")
    local buttons = (type(opts.Buttons) == "table" and #opts.Buttons > 0)
        and opts.Buttons
        or { { Title = "OK", Variant = "Primary" } }

    local backdrop = new("TextButton", {
        Name = "DialogBackdrop",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.fromRGB(0, 0, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 30,
        Parent = mainFrame,
    })

    local box = new("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 14),
        Size = UDim2.new(0, 290, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 31,
        Parent = backdrop,
    })
    addCorner(box, 12)
    addGlassStroke(box, Theme, 1.1, 0.25, 135)
    addPadding(box, 16, 16, 14, 16)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 10),
        Parent = box,
    })

    local headerRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 22),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = box,
    })
    local txOff = 0
    if opts.Icon then
        local ic = createIcon(headerRow, opts.Icon, 16, Theme.AccentHover)
        ic.AnchorPoint = Vector2.new(0, 0.5)
        ic.Position = UDim2.new(0, 0, 0.5, 0)
        txOff = 24
    end
    new("TextLabel", {
        Position = UDim2.new(0, txOff, 0, 0),
        Size = UDim2.new(1, -txOff, 1, 0),
        BackgroundTransparency = 1,
        Font = Enum.Font.GothamBold,
        Text = title,
        TextColor3 = Theme.TextPrimary,
        TextSize = 14,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = headerRow,
    })

    if content ~= "" then
        new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = content,
            TextColor3 = Theme.TextSecondary,
            TextSize = 12,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            Parent = box,
        })
    end

    local btnRow = new("Frame", {
        Size = UDim2.new(1, 0, 0, 30),
        BackgroundTransparency = 1,
        LayoutOrder = 3,
        Parent = box,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = btnRow,
    })

    local closed = false
    local function close()
        if closed then return end
        closed = true
        tween(backdrop, 0.14, { BackgroundTransparency = 1 })
        tween(box, 0.14, { BackgroundTransparency = 1, Position = UDim2.new(0.5, 0, 0.5, 10) })
        task.delay(0.16, function()
            if backdrop and backdrop.Parent then
                backdrop:Destroy()
            end
        end)
    end

    for _, def in ipairs(buttons) do
        local variant = string.lower(tostring(def.Variant or "secondary"))
        local bgCol = Theme.Card
        local fgCol = Theme.TextPrimary
        if variant == "primary" then
            bgCol = Theme.Accent
            fgCol = Color3.fromRGB(255, 255, 255)
        elseif variant == "danger" then
            bgCol = Theme.Danger
            fgCol = Color3.fromRGB(255, 255, 255)
        end

        local b = new("TextButton", {
            Size = UDim2.new(0, 0, 0, 28),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = bgCol,
            BorderSizePixel = 0,
            Font = Enum.Font.GothamSemibold,
            Text = tostring(def.Title or def.Name or "OK"),
            TextColor3 = fgCol,
            TextSize = 11,
            AutoButtonColor = false,
            Parent = btnRow,
        })
        addCorner(b, 7)
        if variant == "secondary" then
            addStroke(b, Theme.BorderLight, 1, 0.2)
        end
        addPadding(b, 0, 12, 0, 12)
        b.MouseButton1Click:Connect(function()
            close()
            safeCall("Dialog:" .. b.Text, def.Callback)
        end)
    end

    tween(backdrop, 0.18, { BackgroundTransparency = 0.45 })
    tween(box, 0.22, { BackgroundTransparency = 0, Position = UDim2.new(0.5, 0, 0.5, 0) }, Enum.EasingStyle.Quint)

    return { Close = close }
end

-- ============================================================================
-- Window Construction
-- ============================================================================

function Library:CreateWindow(options)
    options = (type(options) == "table") and options or {}

    local themeName = (type(options.Theme) == "string" and self.Themes[options.Theme])
        and options.Theme or "Obsidian"
    local themeReg = createThemeRegistry(self.Themes[themeName])
    local Theme = themeReg.Theme
    self.Theme = Theme

    local name = (type(options.Name) == "string") and options.Name or ""
    local title = (type(options.Title) == "string") and options.Title or ""
    local subtitle = (type(options.Subtitle) == "string") and options.Subtitle or ""
    local windowSize = (typeof(options.Size) == "UDim2") and options.Size or UDim2.new(0, 380, 0, 320)
    local minSize = (typeof(options.MinSize) == "Vector2") and options.MinSize or Vector2.new(340, 250)
    local maxSize = (typeof(options.MaxSize) == "Vector2") and options.MaxSize or Vector2.new(980, 760)
    local toggleKeybind = (typeof(options.ToggleKeybind) == "EnumItem" and options.ToggleKeybind.EnumType == Enum.KeyCode)
        and options.ToggleKeybind or Enum.KeyCode.RightShift
    local showFPSandPing = boolOrDefault(options.ShowFPSandPing, false)
    local uiDraggable = boolOrDefault(options.UIDraggable, true)
    local resizable = boolOrDefault(options.Resizable, true)
    local preventMultiple = boolOrDefault(options.PreventMultiple, false)
    local folderName = (type(options.FolderName) == "string" and options.FolderName ~= "") and options.FolderName or nil
    local autoSave = boolOrDefault(options.AutoSave, false)
    local autoLoad = boolOrDefault(options.AutoLoad, true)
    local glass = boolOrDefault(options.Glass, boolOrDefault(options.Acrylic, true))
    local winTrans = math.clamp(tonumber(options.Transparency) or (glass and 0.06 or 0), 0, 0.5)
    local hideSearchBar = boolOrDefault(options.HideSearchBar, false)
    local showOpenButton = boolOrDefault(options.ShowOpenButton, true)
    local showUser = boolOrDefault(options.ShowUser, false)
    local anonymous = boolOrDefault(options.Anonymous, false)

    if preventMultiple and name ~= "" then
        local existing = self.Windows[name]
        if existing and not existing._destroyed then
            warn(("[UI Library v2] Window '%s' already exists (PreventMultiple = true)."):format(name))
            return nil
        end
    end

    local guiParent = getGuiParent()
    if not guiParent then
        warn("[UI Library v2] Could not resolve a valid GUI parent (CoreGui / PlayerGui).")
        return nil
    end

    local Window = {
        _name = name,
        _title = title,
        _folderName = folderName,
        _autoSave = autoSave,
        _toggleKeybind = toggleKeybind,
        _themeName = themeName,
        _theme = Theme,
        _themeReg = themeReg,
        _config = {},
        _connections = {},
        _tabs = {},
        _activeTab = nil,
        _visible = true,
        _minimized = false,
        _destroyed = false,
        _winTransparency = winTrans,
        _expandedSize = windowSize,
        _activeDrag = nil,
        _activeKeyListener = nil,
    }

    local function track(conn)
        table.insert(Window._connections, conn)
        return conn
    end

    -- Config API (full v1 parity + ListConfigs / DeleteConfig / ResetConfig)
    function Window:SetConfigFolder(folder)
        self._folderName = (type(folder) == "string" and folder ~= "") and folder or nil
    end

    function Window:EnableAutoSave(enabled)
        self._autoSave = (enabled == true)
    end

    function Window:GetConfigPath(customName)
        local file = (type(customName) == "string" and customName ~= "") and customName or self._name
        if not self._folderName or self._folderName == "" or file == "" then
            return nil
        end
        return self._folderName .. "/" .. file .. ".json"
    end

    function Window:SaveConfig(customName)
        local path = self:GetConfigPath(customName)
        local writeFileFn = getGlobalFn("writefile")
        if not path or not writeFileFn or not ensureFolderPath(self._folderName) then
            return false
        end
        local okEncode, encoded = pcall(function()
            return HttpService:JSONEncode(self._config)
        end)
        if not okEncode then
            return false
        end
        return pcall(writeFileFn, path, encoded)
    end

    function Window:LoadConfig(customName)
        local path = self:GetConfigPath(customName)
        local isFileFn = getGlobalFn("isfile")
        local readFileFn = getGlobalFn("readfile")
        if not path or not isFileFn or not readFileFn then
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

    function Window:DeleteConfig(customName)
        local path = self:GetConfigPath(customName)
        local isFileFn = getGlobalFn("isfile")
        local delFileFn = getGlobalFn("delfile")
        if not path or not isFileFn or not delFileFn then
            return false
        end
        local okExists, exists = pcall(isFileFn, path)
        if not okExists or not exists then
            return false
        end
        return pcall(delFileFn, path)
    end

    function Window:ListConfigs()
        local listFn = getGlobalFn("listfiles")
        local isFolderFn = getGlobalFn("isfolder")
        if not listFn or not isFolderFn or not self._folderName then
            return {}
        end
        local okFolder, exists = pcall(isFolderFn, self._folderName)
        if not okFolder or not exists then
            return {}
        end
        local okList, files = pcall(listFn, self._folderName)
        if not okList or type(files) ~= "table" then
            return {}
        end
        local out = {}
        for _, f in ipairs(files) do
            local fname = tostring(f):match("([^/\\]+)%.json$")
            if fname then
                table.insert(out, fname)
            end
        end
        table.sort(out)
        return out
    end

    function Window:ResetConfig()
        table.clear(self._config)
        if self._autoSave then
            self:SaveConfig()
        end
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

    if autoLoad and Window:GetConfigPath() then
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

    -- Tooltip floating pill
    local tooltipFrame = new("Frame", {
        Size = UDim2.new(0, 0, 0, 24),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
        Parent = screenGui,
    })
    themeReg:Bind(tooltipFrame, "BackgroundColor3", "Surface")
    addCorner(tooltipFrame, 6)
    addStroke(tooltipFrame, Theme.BorderLight, 1, 0.15)
    addPadding(tooltipFrame, 0, 8, 0, 8)
    local tooltipLbl = new("TextLabel", {
        Size = UDim2.new(0, 0, 1, 0),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        Font = Enum.Font.Gotham,
        Text = "",
        TextColor3 = Theme.TextPrimary,
        TextSize = 11,
        ZIndex = 61,
        Parent = tooltipFrame,
    })
    themeReg:Bind(tooltipLbl, "TextColor3", "TextPrimary")

    function Window._showTooltip(text, target)
        if not target or not target.Parent then return end
        tooltipLbl.Text = tostring(text)
        local mouse = UserInputService:GetMouseLocation()
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local tx = math.clamp(mouse.X + 12, 8, vp.X - 200)
        local ty = math.clamp(mouse.Y - 30, 8, vp.Y - 32)
        tooltipFrame.Position = UDim2.fromOffset(tx, ty)
        tooltipFrame.Visible = true
    end

    function Window._hideTooltip()
        tooltipFrame.Visible = false
    end

    -- Root Window Wrapper + Soft Layered Drop Shadows
    local outerW = math.max(windowSize.X.Offset, minSize.X)
    local outerH = math.max(windowSize.Y.Offset, minSize.Y)
    local initialSize = UDim2.new(windowSize.X.Scale, outerW, windowSize.Y.Scale, outerH)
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

    for i = 3, 1, -1 do
        local spread = i * 6
        local sh = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0.5, 0, 0.5, i * 2),
            Size = UDim2.new(1, spread * 2, 1, spread * 2),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.78 + (i * 0.055),
            BorderSizePixel = 0,
            ZIndex = 0,
            Parent = rootFrame,
        })
        addCorner(sh, 12 + spread)
    end

    -- Main Glass Container
    local mainFrame = new("Frame", {
        Name = "MainFrame",
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Theme.Background,
        BackgroundTransparency = winTrans,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 1,
        Parent = rootFrame,
    })
    themeReg:Bind(mainFrame, "BackgroundColor3", "Background")
    addCorner(mainFrame, 12)
    local _, mainGrad = addGlassStroke(mainFrame, Theme, 1.2, 0.25, 135)
    themeReg:BindGlassGradient(mainGrad)

    -- Optional native UIBlur backdrop (Studio Beta Dec 2026)
    local uiBlur = glass and tryAddUIBlur(mainFrame, Theme.Background, 0.18) or nil

    -- Subtle top header chrome
    local HEADER_HEIGHT = 48
    local header = new("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
        BackgroundColor3 = Theme.Surface,
        BackgroundTransparency = math.min(winTrans * 0.65, 0.35),
        BorderSizePixel = 0,
        Parent = mainFrame,
    })
    themeReg:Bind(header, "BackgroundColor3", "Surface")

    local headerSep = new("Frame", {
        AnchorPoint = Vector2.new(0, 1),
        Position = UDim2.new(0, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        ZIndex = 2,
        Parent = header,
    })
    themeReg:Bind(headerSep, "BackgroundColor3", "Border")

    -- Top subtle accent shimmer strip
    local accentStrip = new("Frame", {
        Size = UDim2.new(1, 0, 0, 2),
        BackgroundColor3 = Theme.Accent,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        ZIndex = 3,
        Parent = header,
    })
    themeReg:Bind(accentStrip, "BackgroundColor3", "Accent")
    new("UIGradient", {
        Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(0.25, 0),
            NumberSequenceKeypoint.new(0.75, 0),
            NumberSequenceKeypoint.new(1, 1),
        }),
        Parent = accentStrip,
    })

    -- Right Header Stack (Tags, FPS/Ping, Minimize, Close)
    local headerRight = new("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 28),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        ZIndex = 4,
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

    local tagHost = new("Frame", {
        Size = UDim2.new(0, 0, 0, 22),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Parent = headerRight,
    })
    new("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 4),
        Parent = tagHost,
    })

    function Window:AddTag(tagOpts)
        tagOpts = (type(tagOpts) == "table") and tagOpts or { Title = tostring(tagOpts) }
        local color = (typeof(tagOpts.Color) == "Color3") and tagOpts.Color or Theme.Accent
        local pill = new("Frame", {
            Size = UDim2.new(0, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = color,
            BackgroundTransparency = 0.78,
            BorderSizePixel = 0,
            Parent = tagHost,
        })
        addCorner(pill, tonumber(tagOpts.Radius) or 10)
        addStroke(pill, color, 1, 0.5)
        addPadding(pill, 0, 7, 0, 7)
        local lbl = new("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = tostring(tagOpts.Title or "Tag"),
            TextColor3 = color,
            TextSize = 10,
            Parent = pill,
        })
        return {
            SetTitle = function(v) lbl.Text = tostring(v) end,
            SetColor = function(c)
                if typeof(c) == "Color3" then
                    pill.BackgroundColor3 = c
                    lbl.TextColor3 = c
                end
            end,
            Destroy = function() pill:Destroy() end,
        }
    end

    if type(options.Tags) == "table" then
        for _, t in ipairs(options.Tags) do
            Window:AddTag(t)
        end
    end

    if showFPSandPing then
        local statsBadge = new("Frame", {
            Size = UDim2.new(0, 0, 0, 22),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            LayoutOrder = 2,
            Parent = headerRight,
        })
        themeReg:Bind(statsBadge, "BackgroundColor3", "Card")
        addCorner(statsBadge, 6)
        local sbStroke = addStroke(statsBadge, Theme.Border, 1, 0)
        themeReg:Bind(sbStroke, "Color", "Border")
        addPadding(statsBadge, 0, 8, 0, 8)

        local fpsLabel = new("TextLabel", {
            Size = UDim2.new(0, 0, 1, 0),
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamMedium,
            Text = "-- FPS | -- ms",
            TextColor3 = Theme.TextSecondary,
            TextSize = 10,
            Parent = statsBadge,
        })
        themeReg:Bind(fpsLabel, "TextColor3", "TextSecondary")

        local frames, elapsed = 0, 0
        track(RunService.RenderStepped:Connect(function(dt)
            frames += 1
            elapsed += dt
            if elapsed >= 0.5 then
                local fps = math.floor((frames / elapsed) + 0.5)
                local ping = 0
                local okPing, pv = pcall(function()
                    return Stats.Network.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if okPing and type(pv) == "number" then
                    ping = math.floor(pv + 0.5)
                elseif Players.LocalPlayer then
                    local okLp, np = pcall(function()
                        return Players.LocalPlayer:GetNetworkPing() * 1000
                    end)
                    if okLp and type(np) == "number" then
                        ping = math.floor(np + 0.5)
                    end
                end
                if fpsLabel.Parent then
                    fpsLabel.Text = ("%d FPS | %d ms"):format(fps, ping)
                end
                frames, elapsed = 0, 0
            end
        end))
    end

    local function makeHeaderBtn(order, kind)
        local btn = new("TextButton", {
            Size = UDim2.new(0, 24, 0, 24),
            BackgroundColor3 = Theme.Card,
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = order,
            Parent = headerRight,
        })
        themeReg:Bind(btn, "BackgroundColor3", "Card")
        addCorner(btn, 6)
        local holder
        if kind == "min" then
            holder = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                Size = UDim2.new(0, 12, 0, 12),
                BackgroundTransparency = 1,
                Parent = btn,
            })
            drawLine(holder, 0.5, 0.56, 8, 1.6, 0, Theme.TextSecondary)
        else
            holder = createIcon(btn, "x", 11, Theme.TextSecondary)
            holder.AnchorPoint = Vector2.new(0.5, 0.5)
            holder.Position = UDim2.new(0.5, 0, 0.5, 0)
        end
        themeReg:OnChange(function(t)
            setIconColor(holder, t.TextSecondary, 0)
        end)
        btn.MouseEnter:Connect(function()
            tween(btn, 0.14, { BackgroundColor3 = (kind == "close") and Theme.Danger or Theme.CardHover, BackgroundTransparency = 0 })
            setIconColor(holder, (kind == "close") and Color3.new(1, 1, 1) or Theme.TextPrimary, 0.14)
        end)
        btn.MouseLeave:Connect(function()
            tween(btn, 0.14, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.25 })
            setIconColor(holder, Theme.TextSecondary, 0.14)
        end)
        return btn
    end

    local minBtn = makeHeaderBtn(3, "min")
    local closeBtn = makeHeaderBtn(4, "close")

    -- Header Drag Zone + Title/Subtitle
    local dragZone = new("Frame", {
        Name = "DragZone",
        Size = UDim2.new(1, -135, 1, 0),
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
    themeReg:Bind(titleLabel, "TextColor3", "TextPrimary")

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
    themeReg:Bind(subtitleLabel, "TextColor3", "TextMuted")

    -- Body (Sidebar + User Footer + Content Area)
    local sidebarWidth = tonumber(options.SideBarWidth) or math.clamp(math.floor(outerW * 0.28), 112, 160)
    local body = new("Frame", {
        Name = "Body",
        Position = UDim2.new(0, 0, 0, HEADER_HEIGHT),
        Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT),
        BackgroundTransparency = 1,
        Parent = mainFrame,
    })

    local sidebarWrap = new("Frame", {
        Name = "SidebarWrap",
        Size = UDim2.new(0, sidebarWidth, 1, 0),
        BackgroundColor3 = Theme.Sidebar,
        BackgroundTransparency = math.min(winTrans * 0.55 + 0.15, 0.55),
        BorderSizePixel = 0,
        Parent = body,
    })
    themeReg:Bind(sidebarWrap, "BackgroundColor3", "Sidebar")

    local userFooterH = showUser and 44 or 0
    local sidebar = new("ScrollingFrame", {
        Name = "Sidebar",
        Size = UDim2.new(1, 0, 1, -userFooterH),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = Theme.BorderLight,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ScrollingDirection = Enum.ScrollingDirection.Y,
        Parent = sidebarWrap,
    })
    themeReg:Bind(sidebar, "ScrollBarImageColor3", "BorderLight")
    addPadding(sidebar, 8, 8, 8, 8)
    new("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = sidebar,
    })

    if showUser and Players.LocalPlayer then
        local lp = Players.LocalPlayer
        local uBar = new("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, userFooterH),
            BackgroundTransparency = 1,
            Parent = sidebarWrap,
        })
        local sep = new("Frame", {
            Size = UDim2.new(1, -16, 0, 1),
            Position = UDim2.new(0, 8, 0, 0),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = uBar,
        })
        themeReg:Bind(sep, "BackgroundColor3", "Border")

        local av = new("ImageLabel", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.new(0, 26, 0, 26),
            BackgroundColor3 = Theme.Card,
            BorderSizePixel = 0,
            Parent = uBar,
        })
        addCorner(av, 13)
        if not anonymous then
            task.spawn(function()
                local ok, img = pcall(function()
                    return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48)
                end)
                if ok and av.Parent then
                    av.Image = img
                end
            end)
        end

        local uName = new("TextLabel", {
            Position = UDim2.new(0, 40, 0, 8),
            Size = UDim2.new(1, -46, 0, 14),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamSemibold,
            Text = anonymous and "Anonymous" or lp.DisplayName,
            TextColor3 = Theme.TextPrimary,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = uBar,
        })
        themeReg:Bind(uName, "TextColor3", "TextPrimary")

        local uSub = new("TextLabel", {
            Position = UDim2.new(0, 40, 0, 22),
            Size = UDim2.new(1, -46, 0, 12),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = anonymous and "@hidden" or ("@" .. lp.Name),
            TextColor3 = Theme.TextMuted,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = uBar,
        })
        themeReg:Bind(uSub, "TextColor3", "TextMuted")
    end

    local vSep = new("Frame", {
        Position = UDim2.new(0, sidebarWidth, 0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = body,
    })
    themeReg:Bind(vSep, "BackgroundColor3", "Border")

    -- Content Top Search Bar + Page Holder
    local contentWrap = new("Frame", {
        Name = "ContentWrap",
        Position = UDim2.new(0, sidebarWidth + 1, 0, 0),
        Size = UDim2.new(1, -(sidebarWidth + 1), 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = body,
    })

    local searchHeight = hideSearchBar and 0 or 38
    local searchBox = nil

    if not hideSearchBar then
        local searchBarWrap = new("Frame", {
            Position = UDim2.new(0, 10, 0, 8),
            Size = UDim2.new(1, -20, 0, 26),
            BackgroundColor3 = Theme.Input,
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            Parent = contentWrap,
        })
        themeReg:Bind(searchBarWrap, "BackgroundColor3", "Input")
        addCorner(searchBarWrap, 7)
        local sbSt = addStroke(searchBarWrap, Theme.Border, 1, 0.25)
        themeReg:Bind(sbSt, "Color", "Border")

        local sIcon = createIcon(searchBarWrap, "search", 12, Theme.TextMuted)
        sIcon.AnchorPoint = Vector2.new(0, 0.5)
        sIcon.Position = UDim2.new(0, 8, 0.5, 0)
        themeReg:OnChange(function(t)
            setIconColor(sIcon, t.TextMuted, 0)
        end)

        searchBox = new("TextBox", {
            Position = UDim2.new(0, 26, 0, 0),
            Size = UDim2.new(1, -34, 1, 0),
            BackgroundTransparency = 1,
            Font = Enum.Font.Gotham,
            Text = "",
            PlaceholderText = "Search controls...",
            PlaceholderColor3 = Theme.TextMuted,
            TextColor3 = Theme.TextPrimary,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
            Parent = searchBarWrap,
        })
        themeReg:Bind(searchBox, "TextColor3", "TextPrimary")
        themeReg:Bind(searchBox, "PlaceholderColor3", "TextMuted")

        searchBox.Focused:Connect(function()
            tween(sbSt, 0.12, { Color = Theme.Accent, Transparency = 0 })
        end)
        searchBox.FocusLost:Connect(function()
            tween(sbSt, 0.12, { Color = Theme.Border, Transparency = 0.25 })
        end)
        searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            local q = string.lower(searchBox.Text)
            if Window._activeTab then
                Window._activeTab:_applySearch(q)
            end
        end)
    end

    local contentHolder = new("Frame", {
        Name = "ContentHolder",
        Position = UDim2.new(0, 0, 0, searchHeight),
        Size = UDim2.new(1, 0, 1, -searchHeight),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        Parent = contentWrap,
    })

    -- Bottom-right Resize Grip (WindUI-style)
    if resizable then
        local grip = new("TextButton", {
            Name = "ResizeGrip",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.new(0, 16, 0, 16),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
            Parent = mainFrame,
        })
        drawLine(grip, 0.62, 0.62, 8, 1.4, -45, Theme.BorderLight)
        drawLine(grip, 0.78, 0.78, 5, 1.4, -45, Theme.BorderLight)

        local resizing, startMouse, startSize
        grip.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                startMouse = input.Position
                startSize = rootFrame.AbsoluteSize
                Window._minimized = false
                local c
                c = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        resizing = false
                        c:Disconnect()
                    end
                end)
            end
        end)
        track(UserInputService.InputChanged:Connect(function(input)
            if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - startMouse
                local nw = math.clamp(startSize.X + delta.X, minSize.X, maxSize.X)
                local nh = math.clamp(startSize.Y + delta.Y, minSize.Y, maxSize.Y)
                local sz = UDim2.fromOffset(nw, nh)
                rootFrame.Size = sz
                Window._expandedSize = sz
            end
        end))
    end

    -- Floating OpenButton
    local openBtn = showOpenButton and buildOpenButton(Window, screenGui, options.OpenButton) or nil

    -- Notifications stack (independent of window visibility)
    local notifyHolder = new("Frame", {
        Name = "Notifications",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -16, 1, -16),
        Size = UDim2.new(0, 290, 1, -32),
        BackgroundTransparency = 1,
        ZIndex = 25,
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
        if self._destroyed then return end
        opts = (type(opts) == "table") and opts or {}
        local nTitle = tostring(opts.Title or "Notification")
        local nMsg = tostring(opts.Message or opts.Content or "")
        local nDur = tonumber(opts.Duration) or 4
        local nType = string.lower(tostring(opts.Type or "info"))

        local accentCol, fbIcon = Theme.Accent, "bell"
        if nType == "success" then accentCol, fbIcon = Theme.Success, "check"
        elseif nType == "warning" then accentCol, fbIcon = Theme.Warning, "alert-triangle"
        elseif nType == "error" or nType == "danger" then accentCol, fbIcon = Theme.Danger, "x" end

        notifyCounter += 1
        local wrapper = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = notifyCounter,
            Parent = notifyHolder,
        })
        local card = new("TextButton", {
            Position = UDim2.new(1, 44, 0, 0),
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = Theme.Surface,
            BackgroundTransparency = 0.05,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            Parent = wrapper,
        })
        addCorner(card, 10)
        addGlassStroke(card, Theme, 1, 0.28, 135)

        local inner = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = card,
        })
        addPadding(inner, 10, 12, 13, 12)

        local badge = new("Frame", {
            Size = UDim2.new(0, 24, 0, 24),
            BackgroundColor3 = accentCol,
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            Parent = inner,
        })
        addCorner(badge, 7)
        local ic = createIcon(badge, opts.Icon or fbIcon, 13, accentCol)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.new(0.5, 0, 0.5, 0)

        new("TextLabel", {
            Position = UDim2.new(0, 32, 0, 1),
            Size = UDim2.new(1, -32, 0, 16),
            BackgroundTransparency = 1,
            Font = Enum.Font.GothamBold,
            Text = nTitle,
            TextColor3 = Theme.TextPrimary,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = inner,
        })
        if nMsg ~= "" then
            new("TextLabel", {
                Position = UDim2.new(0, 32, 0, 18),
                Size = UDim2.new(1, -32, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = nMsg,
                TextColor3 = Theme.TextSecondary,
                TextSize = 11,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = inner,
            })
        end

        local bar = new("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = accentCol,
            BorderSizePixel = 0,
            Parent = card,
        })

        tween(card, 0.24, { Position = UDim2.new(0, 0, 0, 0) }, Enum.EasingStyle.Quint)
        if nDur > 0 then
            tween(bar, nDur, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)
        end

        local dismissed = false
        local function dismiss()
            if dismissed or not wrapper.Parent then return end
            dismissed = true
            local out = tween(card, 0.18, { Position = UDim2.new(1, 44, 0, 0) }, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
            if out then out.Completed:Wait() end
            if wrapper.Parent then wrapper:Destroy() end
        end

        card.MouseButton1Click:Connect(function() task.spawn(dismiss) end)
        if nDur > 0 then task.delay(nDur, dismiss) end
    end

    function Window:Dialog(opts)
        return openDialog(self, mainFrame, opts)
    end

    -- Window State Methods
    function Window:SetTheme(newThemeNameOrTable)
        local palette = (type(newThemeNameOrTable) == "string") and Library.Themes[newThemeNameOrTable] or newThemeNameOrTable
        if type(palette) ~= "table" then
            return false
        end
        if type(newThemeNameOrTable) == "string" then
            self._themeName = newThemeNameOrTable
        end
        self._themeReg:Apply(palette)
        if uiBlur then
            pcall(function() uiBlur.Color = self._theme.Background end)
        end
        if self._activeTab then
            self:_syncTabStyles()
        end
        return true
    end

    function Window:SetTransparency(val)
        local t = math.clamp(tonumber(val) or 0, 0, 0.5)
        self._winTransparency = t
        mainFrame.BackgroundTransparency = t
        header.BackgroundTransparency = math.min(t * 0.65, 0.35)
        sidebarWrap.BackgroundTransparency = math.min(t * 0.55 + 0.15, 0.55)
    end

    function Window:SetSize(sz)
        if typeof(sz) == "UDim2" then
            self._expandedSize = sz
            if not self._minimized then
                tween(rootFrame, 0.2, { Size = sz }, Enum.EasingStyle.Quint)
            end
        end
    end

    function Window:SetVisible(state)
        self._visible = (state == true)
        if self._rootFrame and self._rootFrame.Parent then
            self._rootFrame.Visible = self._visible
        end
        if openBtn then
            openBtn.Visible = (not self._visible)
        end
        Window._hideTooltip()
    end

    function Window:Toggle()
        self:SetVisible(not self._visible)
    end

    function Window:SetTitle(newTitle)
        self._title = tostring(newTitle or "")
        titleLabel.Text = self._title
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
        tween(rootFrame, 0.2, {
            Size = Window._minimized
                and UDim2.new(Window._expandedSize.X.Scale, Window._expandedSize.X.Offset, 0, HEADER_HEIGHT)
                or Window._expandedSize,
        }, Enum.EasingStyle.Quint)
    end)

    closeBtn.MouseButton1Click:Connect(function()
        Window:SetVisible(false)
    end)

    -- Window Dragging (Mouse + Touch)
    if uiDraggable then
        local dragging, dragInput, dragStart, startPos
        track(dragZone.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1
                or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = rootFrame.Position
                local ended
                ended = input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                        ended:Disconnect()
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
                    startPos.X.Scale, startPos.X.Offset + delta.X,
                    startPos.Y.Scale, startPos.Y.Offset + delta.Y
                )
            end
        end))
    end

    -- Shared drag routing for Sliders & ColorPicker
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

    -- Global Keybind Listener
    track(UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if Window._destroyed or input.UserInputType ~= Enum.UserInputType.Keyboard then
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

    function Window:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self._activeDrag = nil
        self._activeKeyListener = nil
        if self._name ~= "" and Library.Windows[self._name] == self then
            Library.Windows[self._name] = nil
        end
        self._themeReg:Clear()
        for _, conn in ipairs(self._connections) do
            pcall(function() conn:Disconnect() end)
        end
        table.clear(self._connections)
        if self._screenGui then
            pcall(function() self._screenGui:Destroy() end)
            self._screenGui = nil
        end
    end

    -- Tab Switching & Styling
    function Window:_syncTabStyles()
        for _, t in ipairs(self._tabs) do
            local active = (t == self._activeTab)
            t._page.Visible = active
            t._button.BackgroundColor3 = active and Theme.AccentSoft or Theme.Card
            t._button.BackgroundTransparency = active and 0.15 or 1
            t._indicator.BackgroundColor3 = Theme.Accent
            t._indicator.Size = active and UDim2.new(0, 3, 0, 16) or UDim2.new(0, 3, 0, 0)
            t._indicator.BackgroundTransparency = active and 0 or 1
            t._label.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
            if t._icon then
                setIconColor(t._icon, active and Theme.AccentHover or Theme.TextMuted, 0)
            end
        end
    end

    function Window:SelectTab(tabRef)
        local target = nil
        if type(tabRef) == "table" then
            target = tabRef
        elseif type(tabRef) == "string" then
            for _, t in ipairs(self._tabs) do
                if t.Name == tabRef then target = t break end
            end
        end
        if not target or target == self._activeTab then return end
        self._activeTab = target
        self:_syncTabStyles()
        if searchBox and searchBox.Text ~= "" then
            target:_applySearch(string.lower(searchBox.Text))
        end
    end

    function Window:AddTabDivider()
        local div = new("Frame", {
            Size = UDim2.new(1, 0, 0, 10),
            BackgroundTransparency = 1,
            LayoutOrder = #sidebar:GetChildren(),
            Parent = sidebar,
        })
        local line = new("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, 0),
            Size = UDim2.new(1, -12, 0, 1),
            BackgroundColor3 = Theme.Border,
            BorderSizePixel = 0,
            Parent = div,
        })
        themeReg:Bind(line, "BackgroundColor3", "Border")
    end

    -- ========================================================================
    -- Control Builder Attachment (reused by Tabs, Boxed Sections, Groups)
    -- ========================================================================

    local function attachControls(target, tabName, parentContainer, entriesList, orderCounterFn)
        local function cfgKeyFor(ctrlName, flagOverride)
            return flagOverride or (tostring(tabName) .. "::" .. tostring(ctrlName))
        end

        local function regEntry(baseObj)
            table.insert(entriesList, baseObj)
            return baseObj
        end

        -- Divider
        function target:AddDivider()
            local wrap = new("Frame", {
                Size = UDim2.new(1, 0, 0, 8),
                BackgroundTransparency = 1,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            local l = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
                Parent = wrap,
            })
            themeReg:Bind(l, "BackgroundColor3", "Border")
        end
        function target:CreateDivider() return self:AddDivider() end

        -- Label
        function target:AddLabel(text)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Card,
                BackgroundTransparency = 0.5,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 8)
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
            themeReg:Bind(lbl, "TextColor3", "TextSecondary")
            local h = regEntry(attachElementBase(Window, card, text))
            h.SetText = function(v) lbl.Text = tostring(v or "") end
            h.GetText = function() return lbl.Text end
            return h
        end
        function target:CreateLabel(a)
            return self:AddLabel((type(a) == "table") and (a.Text or a.Name) or a)
        end

        -- Paragraph
        function target:AddParagraph(pTitle, pContent)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.15)
            themeReg:Bind(st, "Color", "Border")
            addPadding(card, 9, 11, 9, 11)
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = card })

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
            themeReg:Bind(tLbl, "TextColor3", "TextPrimary")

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
            themeReg:Bind(cLbl, "TextColor3", "TextSecondary")

            local h = regEntry(attachElementBase(Window, card, tostring(pTitle) .. " " .. tostring(pContent)))
            h.SetTitle = function(v) tLbl.Text = tostring(v or "") end
            h.SetContent = function(v) cLbl.Text = tostring(v or "") end
            return h
        end
        function target:CreateParagraph(o)
            return (type(o) == "table") and self:AddParagraph(o.Title or o.Name, o.Content or o.Message) or self:AddParagraph(o, "")
        end

        -- Inline Tag pill row
        function target:AddTag(tagName, color)
            local col = (typeof(color) == "Color3") and color or Theme.Accent
            local wrap = new("Frame", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            local pill = new("Frame", {
                Size = UDim2.new(0, 0, 0, 20),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = col,
                BackgroundTransparency = 0.8,
                BorderSizePixel = 0,
                Parent = wrap,
            })
            addCorner(pill, 10)
            addStroke(pill, col, 1, 0.45)
            addPadding(pill, 0, 9, 0, 9)
            local lbl = new("TextLabel", {
                Size = UDim2.new(0, 0, 1, 0),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = tostring(tagName or "Badge"),
                TextColor3 = col,
                TextSize = 10,
                Parent = pill,
            })
            local h = regEntry(attachElementBase(Window, wrap, tagName))
            h.SetText = function(v) lbl.Text = tostring(v or "") end
            return h
        end
        function target:CreateTag(o)
            return (type(o) == "table") and self:AddTag(o.Title or o.Name, o.Color) or self:AddTag(o)
        end

        -- Copyable Code Block (WindUI pattern)
        function target:AddCode(codeTitle, codeText)
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.CodeBg,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "CodeBg")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.15)
            themeReg:Bind(st, "Color", "Border")

            local top = new("Frame", { Size = UDim2.new(1, 0, 0, 26), BackgroundTransparency = 1, Parent = card })
            local tLbl = new("TextLabel", {
                Position = UDim2.new(0, 10, 0, 0),
                Size = UDim2.new(1, -66, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(codeTitle or "Code"),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = top,
            })
            themeReg:Bind(tLbl, "TextColor3", "TextSecondary")

            local copyBtn = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -6, 0.5, 0),
                Size = UDim2.new(0, 48, 0, 18),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamMedium,
                Text = "Copy",
                TextColor3 = Theme.TextPrimary,
                TextSize = 10,
                AutoButtonColor = false,
                Parent = top,
            })
            themeReg:Bind(copyBtn, "BackgroundColor3", "Card")
            themeReg:Bind(copyBtn, "TextColor3", "TextPrimary")
            addCorner(copyBtn, 5)

            local bodyLbl = new("TextLabel", {
                Position = UDim2.new(0, 10, 0, 26),
                Size = UDim2.new(1, -20, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = Enum.Font.RobotoMono,
                Text = tostring(codeText or ""),
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Parent = card,
            })
            themeReg:Bind(bodyLbl, "TextColor3", "TextPrimary")
            addPadding(card, 0, 0, 10, 0)

            local curCode = tostring(codeText or "")
            copyBtn.MouseButton1Click:Connect(function()
                local ok = copyToClipboard(curCode)
                copyBtn.Text = ok and "Copied" or "N/A"
                task.delay(1.4, function()
                    if copyBtn.Parent then copyBtn.Text = "Copy" end
                end)
            end)

            local h = regEntry(attachElementBase(Window, card, codeTitle))
            h.SetCode = function(v)
                curCode = tostring(v or "")
                bodyLbl.Text = curCode
            end
            return h
        end
        function target:CreateCode(o)
            return (type(o) == "table") and self:AddCode(o.Title or o.Name, o.Code or o.Text) or self:AddCode("Code", o)
        end

        -- ProgressBar (WindUI pattern)
        function target:AddProgressBar(barName, defaultPct, suffix)
            barName = tostring(barName or "Progress")
            suffix = (type(suffix) == "string") and suffix or "%"
            local pct = math.clamp(tonumber(defaultPct) or 0, 0, 100)

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 44),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local nLbl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 7),
                Size = UDim2.new(0.7, -12, 0, 15),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = barName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })
            themeReg:Bind(nLbl, "TextColor3", "TextPrimary")

            local vLbl = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 7),
                Size = UDim2.new(0.3, 0, 0, 15),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(math.floor(pct + 0.5)) .. suffix,
                TextColor3 = Theme.AccentHover,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = card,
            })
            themeReg:Bind(vLbl, "TextColor3", "AccentHover")

            local bg = new("Frame", {
                Position = UDim2.new(0, 12, 0, 29),
                Size = UDim2.new(1, -24, 0, 6),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Parent = card,
            })
            themeReg:Bind(bg, "BackgroundColor3", "Input")
            addCorner(bg, 3)

            local fill = new("Frame", {
                Size = UDim2.new(pct / 100, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = bg,
            })
            themeReg:Bind(fill, "BackgroundColor3", "Accent")
            addCorner(fill, 3)

            local h = regEntry(attachElementBase(Window, card, barName))
            h.SetValue = function(v)
                pct = math.clamp(tonumber(v) or 0, 0, 100)
                tween(fill, 0.2, { Size = UDim2.new(pct / 100, 0, 1, 0) })
                vLbl.Text = tostring(math.floor(pct + 0.5)) .. suffix
            end
            h.GetValue = function() return pct end
            h.SetLabel = function(v) nLbl.Text = tostring(v or "") end
            return h
        end
        function target:CreateProgressBar(o)
            return (type(o) == "table") and self:AddProgressBar(o.Name or o.Title, o.Default or o.Value, o.Suffix) or self:AddProgressBar(o)
        end

        -- Button (supports Variant, Icon, DoubleClick confirmation, Tooltip, Lock)
        function target:AddButton(btnName, callback, description, extra)
            btnName = tostring(btnName or "Button")
            extra = (type(extra) == "table") and extra or {}
            local hasDesc = type(description) == "string" and description ~= ""
            local variant = string.lower(tostring(extra.Variant or "default"))
            local doubleClick = (extra.DoubleClick == true)
            local iconName = extra.Icon

            local baseBg = (variant == "primary") and Theme.Accent
                or ((variant == "danger") and Theme.Danger or Theme.Card)
            local textCol = (variant == "primary" or variant == "danger") and Color3.new(1, 1, 1) or Theme.TextPrimary

            local btn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, hasDesc and 46 or 34),
                BackgroundColor3 = baseBg,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            if variant == "default" then
                themeReg:Bind(btn, "BackgroundColor3", "Card")
            elseif variant == "primary" then
                themeReg:Bind(btn, "BackgroundColor3", "Accent")
            elseif variant == "danger" then
                themeReg:Bind(btn, "BackgroundColor3", "Danger")
            end
            addCorner(btn, 9)
            local bStroke = addStroke(btn, variant == "default" and Theme.Border or baseBg, 1, variant == "default" and 0.1 or 0.45)
            if variant == "default" then themeReg:Bind(bStroke, "Color", "Border") end

            local txOff = 12
            if type(iconName) == "string" and normalizeIconName(iconName) ~= "" then
                local ic = createIcon(btn, iconName, 14, textCol)
                ic.AnchorPoint = Vector2.new(0, 0.5)
                ic.Position = UDim2.new(0, 11, 0.5, 0)
                txOff = 32
                if variant == "default" then
                    themeReg:OnChange(function(t) setIconColor(ic, t.TextPrimary, 0) end)
                end
            end

            local lbl = new("TextLabel", {
                Position = UDim2.new(0, txOff, 0, hasDesc and 7 or 0),
                Size = UDim2.new(1, -(txOff + 26), 0, hasDesc and 17 or 34),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = btnName,
                TextColor3 = textCol,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = btn,
            })
            if variant == "default" then themeReg:Bind(lbl, "TextColor3", "TextPrimary") end

            if hasDesc then
                local dl = new("TextLabel", {
                    Position = UDim2.new(0, txOff, 0, 24),
                    Size = UDim2.new(1, -(txOff + 26), 0, 14),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = description,
                    TextColor3 = (variant == "default") and Theme.TextMuted or Color3.fromRGB(235, 240, 250),
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = btn,
                })
                if variant == "default" then themeReg:Bind(dl, "TextColor3", "TextMuted") end
            end

            local chev = createIcon(btn, "chevron-right", 12, (variant == "default") and Theme.TextMuted or Color3.new(1, 1, 1))
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, -10, 0.5, 0)

            local base = attachElementBase(Window, btn, btnName .. " " .. tostring(description or ""), extra.Tooltip)
            local armed = false

            btn.MouseEnter:Connect(function()
                if variant == "default" then
                    tween(btn, 0.14, { BackgroundColor3 = Theme.CardHover })
                    tween(bStroke, 0.14, { Color = Theme.BorderLight })
                else
                    tween(btn, 0.14, { BackgroundTransparency = 0.12 })
                end
            end)
            btn.MouseLeave:Connect(function()
                if variant == "default" then
                    tween(btn, 0.14, { BackgroundColor3 = Theme.Card })
                    tween(bStroke, 0.14, { Color = Theme.Border })
                else
                    tween(btn, 0.14, { BackgroundTransparency = 0 })
                end
            end)
            btn.MouseButton1Click:Connect(function()
                if base._locked then return end
                if doubleClick and not armed then
                    armed = true
                    local prev = lbl.Text
                    lbl.Text = "Click again to confirm"
                    task.delay(2.5, function()
                        if armed and lbl.Parent then
                            armed = false
                            lbl.Text = prev
                        end
                    end)
                    return
                end
                armed = false
                lbl.Text = btnName
                safeCall(btnName, callback)
            end)

            local h = regEntry(base)
            h.SetText = function(v) btnName = tostring(v or "") lbl.Text = btnName end
            h.Fire = function() if not base._locked then safeCall(btnName, callback) end end
            return h
        end
        function target:CreateButton(o)
            if type(o) == "table" then
                return self:AddButton(o.Name or o.Title, o.Callback, o.Description or o.Desc, o)
            end
            return self:AddButton(o)
        end

        -- Toggle (glass pill switch)
        function target:AddToggle(toggleName, defaultValue, callback, flagOverride, extra)
            toggleName = tostring(toggleName or "Toggle")
            extra = (type(extra) == "table") and extra or {}
            local desc = (type(extra.Description or extra.Desc) == "string") and (extra.Description or extra.Desc) or nil
            local cfgKey = cfgKeyFor(toggleName, flagOverride)
            local state = boolOrDefault(defaultValue, false)
            if type(Window._config[cfgKey]) == "boolean" then
                state = Window._config[cfgKey]
            end

            local card = new("TextButton", {
                Size = UDim2.new(1, 0, 0, desc and 46 or 34),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local tl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, desc and 7 or 0),
                Size = UDim2.new(1, -64, 0, desc and 17 or 34),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = toggleName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            themeReg:Bind(tl, "TextColor3", "TextPrimary")

            if desc then
                local dl = new("TextLabel", {
                    Position = UDim2.new(0, 12, 0, 24),
                    Size = UDim2.new(1, -64, 0, 14),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = desc,
                    TextColor3 = Theme.TextMuted,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = card,
                })
                themeReg:Bind(dl, "TextColor3", "TextMuted")
            end

            local track = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 38, 0, 20),
                BackgroundColor3 = state and Theme.Accent or Theme.Input,
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(track, 10)
            local trStroke = addStroke(track, state and Theme.Accent or Theme.BorderLight, 1, 0)
            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = state and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                Size = UDim2.new(0, 14, 0, 14),
                BackgroundColor3 = state and Color3.new(1, 1, 1) or Theme.TextSecondary,
                BorderSizePixel = 0,
                Parent = track,
            })
            addCorner(knob, 7)

            local listeners = {}
            local function syncVisual(val)
                tween(track, 0.16, { BackgroundColor3 = val and Theme.Accent or Theme.Input })
                tween(trStroke, 0.16, { Color = val and Theme.Accent or Theme.BorderLight })
                tween(knob, 0.16, {
                    Position = val and UDim2.new(1, -17, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                    BackgroundColor3 = val and Color3.new(1, 1, 1) or Theme.TextSecondary,
                })
            end
            themeReg:OnChange(function() syncVisual(state) end)

            local function setValue(newVal, fireCallback)
                state = (newVal == true)
                syncVisual(state)
                Window:SetConfigValue(cfgKey, state)
                for _, fn in ipairs(listeners) do safeCall(toggleName .. ":OnChanged", fn, state) end
                if fireCallback then safeCall(toggleName, callback, state) end
            end

            local base = attachElementBase(Window, card, toggleName .. " " .. tostring(desc or ""), extra.Tooltip)
            card.MouseEnter:Connect(function() tween(card, 0.14, { BackgroundColor3 = Theme.CardHover }) end)
            card.MouseLeave:Connect(function() tween(card, 0.14, { BackgroundColor3 = Theme.Card }) end)
            card.MouseButton1Click:Connect(function()
                if not base._locked then setValue(not state, true) end
            end)

            local h = regEntry(base)
            h.SetValue = function(v) setValue(v, false) end
            h.GetValue = function() return state end
            h.OnChanged = function(fn) if type(fn) == "function" then table.insert(listeners, fn) end end
            return h
        end
        function target:CreateToggle(o)
            if type(o) == "table" then
                return self:AddToggle(o.Name or o.Title, o.Default, o.Callback, o.Flag, o)
            end
            return self:AddToggle(o)
        end

        -- Checkbox (LinoriaLib / Obsidian style)
        function target:AddCheckbox(chkName, defaultValue, callback, flagOverride, extra)
            chkName = tostring(chkName or "Checkbox")
            extra = (type(extra) == "table") and extra or {}
            local cfgKey = cfgKeyFor(chkName, flagOverride)
            local state = boolOrDefault(defaultValue, false)
            if type(Window._config[cfgKey]) == "boolean" then state = Window._config[cfgKey] end

            local card = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 32),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 8)
            local st = addStroke(card, Theme.Border, 1, 0.12)
            themeReg:Bind(st, "Color", "Border")

            local box = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 10, 0.5, 0),
                Size = UDim2.new(0, 16, 0, 16),
                BackgroundColor3 = state and Theme.Accent or Theme.Input,
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(box, 5)
            local bxStroke = addStroke(box, state and Theme.Accent or Theme.BorderLight, 1, 0)
            local ck = createIcon(box, "check", 11, Color3.new(1, 1, 1))
            ck.AnchorPoint = Vector2.new(0.5, 0.5)
            ck.Position = UDim2.new(0.5, 0, 0.5, 0)
            ck.Visible = state

            local lbl = new("TextLabel", {
                Position = UDim2.new(0, 34, 0, 0),
                Size = UDim2.new(1, -44, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = chkName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            themeReg:Bind(lbl, "TextColor3", "TextPrimary")

            local listeners = {}
            local function syncVisual(v)
                box.BackgroundColor3 = v and Theme.Accent or Theme.Input
                bxStroke.Color = v and Theme.Accent or Theme.BorderLight
                ck.Visible = v
            end
            themeReg:OnChange(function() syncVisual(state) end)

            local function setValue(v, fireCb)
                state = (v == true)
                syncVisual(state)
                Window:SetConfigValue(cfgKey, state)
                for _, fn in ipairs(listeners) do safeCall(chkName .. ":OnChanged", fn, state) end
                if fireCb then safeCall(chkName, callback, state) end
            end

            local base = attachElementBase(Window, card, chkName, extra.Tooltip)
            card.MouseButton1Click:Connect(function() if not base._locked then setValue(not state, true) end end)

            local h = regEntry(base)
            h.SetValue = function(v) setValue(v, false) end
            h.GetValue = function() return state end
            h.OnChanged = function(fn) if type(fn) == "function" then table.insert(listeners, fn) end end
            return h
        end
        function target:CreateCheckbox(o)
            if type(o) == "table" then
                return self:AddCheckbox(o.Name or o.Title, o.Default, o.Callback, o.Flag, o)
            end
            return self:AddCheckbox(o)
        end

        -- Input (supports Numeric, Live/Finished, MultiLine, MaxLength, Tooltip)
        function target:AddInput(inputName, placeholder, callback, defaultText, flagOverride, extra)
            inputName = tostring(inputName or "Input")
            placeholder = tostring(placeholder or "Enter text...")
            extra = (type(extra) == "table") and extra or {}
            local numeric = (extra.Numeric == true)
            local live = (extra.Live == true or extra.Finished == false)
            local multiLine = (extra.MultiLine == true)
            local maxLen = tonumber(extra.MaxLength)
            local cfgKey = cfgKeyFor(inputName, flagOverride)
            local currentValue = (defaultText ~= nil) and tostring(defaultText) or ""
            local saved = Window._config[cfgKey]
            if type(saved) == "string" or type(saved) == "number" then
                currentValue = tostring(saved)
            end

            local boxH = multiLine and 54 or 24
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 32 + boxH),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local nLbl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 6),
                Size = UDim2.new(1, -24, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = inputName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })
            themeReg:Bind(nLbl, "TextColor3", "TextPrimary")

            local boxWrap = new("Frame", {
                Position = UDim2.new(0, 10, 0, 25),
                Size = UDim2.new(1, -20, 0, boxH),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Parent = card,
            })
            themeReg:Bind(boxWrap, "BackgroundColor3", "Input")
            addCorner(boxWrap, 6)
            local bxSt = addStroke(boxWrap, Theme.Border, 1, 0)
            themeReg:Bind(bxSt, "Color", "Border")

            local textBox = new("TextBox", {
                Position = UDim2.new(0, 8, 0, multiLine and 5 or 0),
                Size = UDim2.new(1, -16, 1, multiLine and -10 or 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = currentValue,
                PlaceholderText = placeholder,
                PlaceholderColor3 = Theme.TextMuted,
                TextColor3 = Theme.TextPrimary,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = multiLine and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
                MultiLine = multiLine,
                TextWrapped = multiLine,
                ClearTextOnFocus = false,
                Parent = boxWrap,
            })
            themeReg:Bind(textBox, "TextColor3", "TextPrimary")
            themeReg:Bind(textBox, "PlaceholderColor3", "TextMuted")

            local base = attachElementBase(Window, card, inputName, extra.Tooltip)

            textBox.Focused:Connect(function()
                if base._locked then textBox:ReleaseFocus() return end
                tween(bxSt, 0.14, { Color = Theme.Accent })
            end)

            local function commit(val, fireCb)
                if maxLen and #val > maxLen then val = val:sub(1, maxLen) textBox.Text = val end
                if numeric then
                    local num = tonumber(val)
                    if num == nil then val = currentValue textBox.Text = currentValue
                    else val = tostring(num) end
                end
                currentValue = val
                Window:SetConfigValue(cfgKey, currentValue)
                if fireCb then safeCall(inputName, callback, numeric and tonumber(currentValue) or currentValue) end
            end

            if live then
                textBox:GetPropertyChangedSignal("Text"):Connect(function()
                    commit(textBox.Text, true)
                end)
            end

            textBox.FocusLost:Connect(function()
                tween(bxSt, 0.14, { Color = Theme.Border })
                if not live then
                    commit(textBox.Text, true)
                end
            end)

            local h = regEntry(base)
            h.SetValue = function(v)
                currentValue = tostring(v or "")
                textBox.Text = currentValue
                Window:SetConfigValue(cfgKey, currentValue)
            end
            h.GetValue = function() return currentValue end
            return h
        end
        function target:CreateInput(o)
            if type(o) == "table" then
                return self:AddInput(o.Name or o.Title, o.Placeholder, o.Callback, o.Default, o.Flag, o)
            end
            return self:AddInput(o)
        end

        -- Dropdown (Single & Multi-Select + built-in Search Filter + Refresh)
        function target:AddDropdown(dropName, dropOptions, defaultOption, callback, flagOverride, extra)
            dropName = tostring(dropName or "Dropdown")
            extra = (type(extra) == "table") and extra or {}
            local isMulti = (extra.Multi == true)
            local searchable = (extra.Searchable ~= false)
            local cfgKey = cfgKeyFor(dropName, flagOverride)
            local optionList = (type(dropOptions) == "table") and table.clone(dropOptions) or {}

            local selected = defaultOption
            local selectedSet = {}

            local function loadFromVal(val)
                if isMulti then
                    table.clear(selectedSet)
                    if type(val) == "table" then
                        for k, v in pairs(val) do
                            if type(k) == "number" then
                                selectedSet[v] = true
                            elseif v == true then
                                selectedSet[k] = true
                            end
                        end
                    elseif val ~= nil then
                        selectedSet[val] = true
                    end
                else
                    selected = val
                end
            end

            local function getMultiArray()
                local arr = {}
                for _, opt in ipairs(optionList) do
                    if selectedSet[opt] then table.insert(arr, opt) end
                end
                return arr
            end

            loadFromVal((Window._config[cfgKey] ~= nil) and Window._config[cfgKey] or defaultOption)

            local isOpen = false
            local CLOSED_H = 36
            local ROW_H = 26
            local MAX_LIST_H = 132

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local headerBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })
            local nl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(0.48, -12, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = dropName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = headerBtn,
            })
            themeReg:Bind(nl, "TextColor3", "TextPrimary")

            local valueLbl = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -28, 0.5, 0),
                Size = UDim2.new(0.48, -12, 0, 20),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = "Select...",
                TextColor3 = Theme.AccentHover,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Right,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = headerBtn,
            })
            themeReg:Bind(valueLbl, "TextColor3", "AccentHover")

            local chev = createIcon(headerBtn, "chevron-down", 12, Theme.TextSecondary)
            chev.AnchorPoint = Vector2.new(1, 0.5)
            chev.Position = UDim2.new(1, -10, 0.5, 0)
            themeReg:OnChange(function(t) setIconColor(chev, t.TextSecondary, 0) end)

            local div = new("Frame", {
                Position = UDim2.new(0, 10, 0, CLOSED_H),
                Size = UDim2.new(1, -20, 0, 1),
                BackgroundColor3 = Theme.Border,
                BorderSizePixel = 0,
                Visible = false,
                Parent = card,
            })
            themeReg:Bind(div, "BackgroundColor3", "Border")

            local filterH = 0
            local filterBox = nil
            local filterWrap = nil
            if searchable then
                filterH = 26
                filterWrap = new("Frame", {
                    Position = UDim2.new(0, 8, 0, CLOSED_H + 5),
                    Size = UDim2.new(1, -16, 0, 22),
                    BackgroundColor3 = Theme.Input,
                    BorderSizePixel = 0,
                    Visible = false,
                    Parent = card,
                })
                themeReg:Bind(filterWrap, "BackgroundColor3", "Input")
                addCorner(filterWrap, 5)
                filterBox = new("TextBox", {
                    Position = UDim2.new(0, 8, 0, 0),
                    Size = UDim2.new(1, -16, 1, 0),
                    BackgroundTransparency = 1,
                    Font = Enum.Font.Gotham,
                    Text = "",
                    PlaceholderText = "Filter options...",
                    PlaceholderColor3 = Theme.TextMuted,
                    TextColor3 = Theme.TextPrimary,
                    TextSize = 10,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                    Parent = filterWrap,
                })
                themeReg:Bind(filterBox, "TextColor3", "TextPrimary")
            end

            local listScroll = new("ScrollingFrame", {
                Position = UDim2.new(0, 8, 0, CLOSED_H + 6 + filterH),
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
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = listScroll })

            local rowButtons = {}
            local listeners = {}

            local function getVisibleFilterCount()
                local c = 0
                for _, e in ipairs(rowButtons) do
                    if e.btn.Visible then c += 1 end
                end
                return c
            end

            local function getListHeight()
                local count = getVisibleFilterCount()
                if count == 0 then return 24 end
                return math.min((count * ROW_H) + (math.max(0, count - 1) * 2), MAX_LIST_H)
            end

            local function refreshCardSize()
                local showFilter = searchable and (#optionList > 5)
                local effFilterH = showFilter and filterH or 0
                if filterWrap then filterWrap.Visible = isOpen and showFilter end
                listScroll.Position = UDim2.new(0, 8, 0, CLOSED_H + 6 + effFilterH)
                local lh = getListHeight()
                listScroll.Size = UDim2.new(1, -16, 0, lh)
                if isOpen then
                    tween(card, 0.16, { Size = UDim2.new(1, 0, 0, CLOSED_H + effFilterH + lh + 12) })
                end
            end

            local function syncVisuals()
                if isMulti then
                    local arr = getMultiArray()
                    if #arr == 0 then
                        valueLbl.Text = "None"
                    elseif #arr <= 2 then
                        local names = {}
                        for _, v in ipairs(arr) do table.insert(names, tostring(v)) end
                        valueLbl.Text = table.concat(names, ", ")
                    else
                        valueLbl.Text = ("%d selected"):format(#arr)
                    end
                else
                    valueLbl.Text = (selected ~= nil) and tostring(selected) or "Select..."
                end
                for _, e in ipairs(rowButtons) do
                    local active = isMulti and (selectedSet[e.value] == true) or (e.value == selected)
                    e.btn.BackgroundColor3 = active and Theme.AccentSoft or Theme.Input
                    e.btn.BackgroundTransparency = active and 0.1 or 0.5
                    e.lbl.TextColor3 = active and Theme.TextPrimary or Theme.TextSecondary
                    e.check.Visible = active
                end
            end

            local function setValue(val, fireCb)
                loadFromVal(val)
                syncVisuals()
                local outVal = isMulti and getMultiArray() or selected
                Window:SetConfigValue(cfgKey, outVal)
                for _, fn in ipairs(listeners) do safeCall(dropName .. ":OnChanged", fn, outVal) end
                if fireCb then safeCall(dropName, callback, outVal) end
            end

            local function setOpen(openState)
                isOpen = openState
                div.Visible = isOpen
                if isOpen then
                    refreshCardSize()
                    tween(chev, 0.16, { Rotation = 180 })
                    tween(st, 0.16, { Color = Theme.BorderLight })
                else
                    if filterWrap then filterWrap.Visible = false end
                    tween(card, 0.16, { Size = UDim2.new(1, 0, 0, CLOSED_H) })
                    tween(chev, 0.16, { Rotation = 0 })
                    tween(st, 0.16, { Color = Theme.Border })
                end
            end

            local function buildRows()
                for _, ch in ipairs(listScroll:GetChildren()) do
                    if ch:IsA("GuiObject") then ch:Destroy() end
                end
                table.clear(rowButtons)
                for i, opt in ipairs(optionList) do
                    local rb = new("TextButton", {
                        Size = UDim2.new(1, 0, 0, ROW_H),
                        BackgroundColor3 = Theme.Input,
                        BackgroundTransparency = 0.5,
                        BorderSizePixel = 0,
                        Text = "",
                        AutoButtonColor = false,
                        LayoutOrder = i,
                        Parent = listScroll,
                    })
                    addCorner(rb, 5)
                    local rl = new("TextLabel", {
                        Position = UDim2.new(0, 8, 0, 0),
                        Size = UDim2.new(1, -28, 1, 0),
                        BackgroundTransparency = 1,
                        Font = Enum.Font.Gotham,
                        Text = tostring(opt),
                        TextColor3 = Theme.TextSecondary,
                        TextSize = 11,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = rb,
                    })
                    local ck = createIcon(rb, "check", 11, Theme.AccentHover)
                    ck.AnchorPoint = Vector2.new(1, 0.5)
                    ck.Position = UDim2.new(1, -7, 0.5, 0)
                    ck.Visible = false

                    rb.MouseButton1Click:Connect(function()
                        if isMulti then
                            selectedSet[opt] = (not selectedSet[opt]) or nil
                            syncVisuals()
                            local arr = getMultiArray()
                            Window:SetConfigValue(cfgKey, arr)
                            for _, fn in ipairs(listeners) do safeCall(dropName .. ":OnChanged", fn, arr) end
                            safeCall(dropName, callback, arr)
                        else
                            setValue(opt, true)
                            setOpen(false)
                        end
                    end)
                    table.insert(rowButtons, { value = opt, btn = rb, lbl = rl, check = ck })
                end
                syncVisuals()
                refreshCardSize()
            end

            if filterBox then
                filterBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local q = string.lower(filterBox.Text)
                    for _, e in ipairs(rowButtons) do
                        e.btn.Visible = (q == "") or (string.find(string.lower(tostring(e.value)), q, 1, true) ~= nil)
                    end
                    refreshCardSize()
                end)
            end

            buildRows()
            themeReg:OnChange(syncVisuals)

            local base = attachElementBase(Window, card, dropName, extra.Tooltip)
            headerBtn.MouseEnter:Connect(function() tween(card, 0.14, { BackgroundColor3 = Theme.CardHover }) end)
            headerBtn.MouseLeave:Connect(function() tween(card, 0.14, { BackgroundColor3 = Theme.Card }) end)
            headerBtn.MouseButton1Click:Connect(function() if not base._locked then setOpen(not isOpen) end end)

            local h = regEntry(base)
            h.SetValue = function(v) setValue(v, false) end
            h.GetValue = function() return isMulti and getMultiArray() or selected end
            h.Refresh = function(newOpts, newDef)
                optionList = (type(newOpts) == "table") and table.clone(newOpts) or {}
                if newDef ~= nil then
                    loadFromVal(newDef)
                    Window:SetConfigValue(cfgKey, isMulti and getMultiArray() or selected)
                end
                buildRows()
            end
            h.OnChanged = function(fn) if type(fn) == "function" then table.insert(listeners, fn) end end
            return h
        end
        function target:CreateDropdown(o)
            if type(o) == "table" then
                return self:AddDropdown(o.Name or o.Title, o.Options or o.Values, o.Default, o.Callback, o.Flag, o)
            end
            return self:AddDropdown(o)
        end

        -- Slider (upgraded with inline editable value box!)
        function target:AddSlider(sliderName, minVal, maxVal, defaultVal, callback, step, suffix, flagOverride, extra)
            sliderName = tostring(sliderName or "Slider")
            extra = (type(extra) == "table") and extra or {}
            minVal = tonumber(minVal) or 0
            maxVal = tonumber(maxVal) or 100
            if maxVal <= minVal then maxVal = minVal + 1 end
            step = (type(step) == "number" and step > 0) and step or 1
            suffix = (type(suffix) == "string") and suffix or ""
            local cfgKey = cfgKeyFor(sliderName, flagOverride)
            local cur = roundToStep(tonumber(defaultVal) or minVal, minVal, maxVal, step)
            if type(Window._config[cfgKey]) == "number" then
                cur = roundToStep(Window._config[cfgKey], minVal, maxVal, step)
            end

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 48),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local nl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 6),
                Size = UDim2.new(0.65, -12, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = sliderName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            themeReg:Bind(nl, "TextColor3", "TextPrimary")

            local valBox = new("TextBox", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -10, 0, 6),
                Size = UDim2.new(0, 56, 0, 18),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(cur) .. suffix,
                TextColor3 = Theme.AccentHover,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Center,
                ClearTextOnFocus = false,
                Parent = card,
            })
            themeReg:Bind(valBox, "BackgroundColor3", "Input")
            themeReg:Bind(valBox, "TextColor3", "AccentHover")
            addCorner(valBox, 5)

            local barHit = new("TextButton", {
                Position = UDim2.new(0, 12, 0, 30),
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
            themeReg:Bind(barBg, "BackgroundColor3", "Input")
            addCorner(barBg, 3)

            local pct0 = (cur - minVal) / (maxVal - minVal)
            local fill = new("Frame", {
                Size = UDim2.new(pct0, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = barBg,
            })
            themeReg:Bind(fill, "BackgroundColor3", "Accent")
            addCorner(fill, 3)

            local knob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(pct0, 0, 0.5, 0),
                Size = UDim2.new(0, 13, 0, 13),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = barBg,
            })
            addCorner(knob, 7)
            local kSt = addStroke(knob, Theme.Accent, 1.8, 0)
            themeReg:Bind(kSt, "Color", "Accent")

            local base = attachElementBase(Window, card, sliderName, extra.Tooltip)

            local function applyValue(v, fireCb)
                cur = roundToStep(tonumber(v) or cur, minVal, maxVal, step)
                local p = (cur - minVal) / (maxVal - minVal)
                fill.Size = UDim2.new(p, 0, 1, 0)
                knob.Position = UDim2.new(p, 0, 0.5, 0)
                valBox.Text = tostring(cur) .. suffix
                Window:SetConfigValue(cfgKey, cur)
                if fireCb then safeCall(sliderName, callback, cur) end
            end

            valBox.FocusLost:Connect(function()
                if base._locked then valBox.Text = tostring(cur) .. suffix return end
                local num = tonumber(valBox.Text:gsub("[^%d%.%-]", ""))
                if num then applyValue(num, true) else valBox.Text = tostring(cur) .. suffix end
            end)

            local function dragUpdate(input)
                if base._locked then return end
                local w = barBg.AbsoluteSize.X
                if w <= 0 then return end
                local rel = math.clamp((input.Position.X - barBg.AbsolutePosition.X) / w, 0, 1)
                applyValue(minVal + rel * (maxVal - minVal), true)
            end

            barHit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.Touch then
                    dragUpdate(input)
                    Window._activeDrag = dragUpdate
                end
            end)

            local h = regEntry(base)
            h.SetValue = function(v) applyValue(v, false) end
            h.GetValue = function() return cur end
            return h
        end
        function target:CreateSlider(o)
            if type(o) == "table" then
                return self:AddSlider(o.Name or o.Title, o.Min, o.Max, o.Default, o.Callback, o.Step or o.Rounding, o.Suffix, o.Flag, o)
            end
            return self:AddSlider(o)
        end

        -- Keybind (Modes: "Trigger" default, "Toggle", "Hold", "Always")
        function target:AddKeybind(bindName, defaultKey, callback, flagOverride, extra)
            bindName = tostring(bindName or "Keybind")
            extra = (type(extra) == "table") and extra or {}
            local mode = tostring(extra.Mode or "Trigger")
            local changedCb = extra.ChangedCallback or extra.OnChanged
            local cfgKey = cfgKeyFor(bindName, flagOverride)
            local currentKey = (typeof(defaultKey) == "EnumItem" and defaultKey.EnumType == Enum.KeyCode)
                and defaultKey or Enum.KeyCode.None
            local saved = Window._config[cfgKey]
            if type(saved) == "string" then
                local okE, p = pcall(function() return Enum.KeyCode[saved] end)
                if okE and p then currentKey = p end
            end
            local toggled = (mode == "Always")

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local nl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -110, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = bindName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            themeReg:Bind(nl, "TextColor3", "TextPrimary")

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
            themeReg:Bind(keyBtn, "BackgroundColor3", "Input")
            themeReg:Bind(keyBtn, "TextColor3", "TextSecondary")
            addCorner(keyBtn, 5)
            local kSt = addStroke(keyBtn, Theme.Border, 1, 0)
            themeReg:Bind(kSt, "Color", "Border")
            addPadding(keyBtn, 0, 8, 0, 8)

            local base = attachElementBase(Window, card, bindName, extra.Tooltip)

            local function applyKey(kc, fireChanged)
                currentKey = (typeof(kc) == "EnumItem" and kc.EnumType == Enum.KeyCode) and kc or Enum.KeyCode.None
                keyBtn.Text = (currentKey == Enum.KeyCode.None) and "None" or currentKey.Name
                keyBtn.TextColor3 = Theme.TextSecondary
                kSt.Color = Theme.Border
                Window:SetConfigValue(cfgKey, currentKey.Name)
                if fireChanged then safeCall(bindName .. ":Changed", changedCb, currentKey) end
            end

            keyBtn.MouseButton1Click:Connect(function()
                if base._locked then return end
                keyBtn.Text = "..."
                keyBtn.TextColor3 = Theme.AccentHover
                kSt.Color = Theme.Accent
                Window._activeKeyListener = function(pressed)
                    Window._activeKeyListener = nil
                    if pressed == Enum.KeyCode.Escape then
                        applyKey(currentKey, false)
                    elseif pressed == Enum.KeyCode.Backspace then
                        applyKey(Enum.KeyCode.None, true)
                    else
                        applyKey(pressed, true)
                    end
                end
            end)

            table.insert(Window._connections, UserInputService.InputBegan:Connect(function(input, gp)
                if base._locked or gp or Window._activeKeyListener or UserInputService:GetFocusedTextBox() ~= nil then return end
                if input.UserInputType == Enum.UserInputType.Keyboard and currentKey ~= Enum.KeyCode.None and input.KeyCode == currentKey then
                    if mode == "Trigger" then
                        safeCall(bindName, callback, currentKey)
                    elseif mode == "Toggle" then
                        toggled = not toggled
                        safeCall(bindName, callback, toggled, currentKey)
                    elseif mode == "Hold" then
                        toggled = true
                        safeCall(bindName, callback, true, currentKey)
                    elseif mode == "Always" then
                        safeCall(bindName, callback, true, currentKey)
                    end
                end
            end))

            table.insert(Window._connections, UserInputService.InputEnded:Connect(function(input)
                if mode == "Hold" and toggled and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == currentKey then
                    toggled = false
                    safeCall(bindName, callback, false, currentKey)
                end
            end))

            local h = regEntry(base)
            h.SetValue = function(kc) applyKey(kc, false) end
            h.GetValue = function() return currentKey end
            h.GetState = function() return (mode == "Always") and true or toggled end
            return h
        end
        function target:CreateKeybind(o)
            if type(o) == "table" then
                return self:AddKeybind(o.Name or o.Title, o.Default, o.Callback, o.Flag, o)
            end
            return self:AddKeybind(o)
        end

        -- ColorPicker (HSV Saturation-Value square + Hue bar + Hex input + Alpha)
        function target:AddColorPicker(pickerName, defaultColor, callback, flagOverride, extra)
            pickerName = tostring(pickerName or "Color")
            extra = (type(extra) == "table") and extra or {}
            local cfgKey = cfgKeyFor(pickerName, flagOverride)
            local currentColor = (typeof(defaultColor) == "Color3") and defaultColor or Theme.Accent
            local alpha = math.clamp(tonumber(extra.Transparency) or 0, 0, 1)

            local saved = Window._config[cfgKey]
            if type(saved) == "table" and saved.R and saved.G and saved.B then
                currentColor = Color3.fromRGB(saved.R, saved.G, saved.B)
                if type(saved.A) == "number" then alpha = math.clamp(saved.A, 0, 1) end
            end

            local hue, sat, val = currentColor:ToHSV()
            local isOpen = false
            local CLOSED_H = 36
            local OPEN_H = 166

            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            local st = addStroke(card, Theme.Border, 1, 0.1)
            themeReg:Bind(st, "Color", "Border")

            local headerBtn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, CLOSED_H),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })
            local nl = new("TextLabel", {
                Position = UDim2.new(0, 12, 0, 0),
                Size = UDim2.new(1, -110, 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamMedium,
                Text = pickerName,
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = headerBtn,
            })
            themeReg:Bind(nl, "TextColor3", "TextPrimary")

            local hexPreview = new("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -46, 0.5, 0),
                Size = UDim2.new(0, 56, 0, 18),
                BackgroundTransparency = 1,
                Font = Enum.Font.RobotoMono,
                Text = colorToHex(currentColor),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Right,
                Parent = headerBtn,
            })
            themeReg:Bind(hexPreview, "TextColor3", "TextSecondary")

            local swatch = new("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.new(0, 28, 0, 18),
                BackgroundColor3 = currentColor,
                BackgroundTransparency = alpha,
                BorderSizePixel = 0,
                Parent = headerBtn,
            })
            addCorner(swatch, 5)
            addStroke(swatch, Theme.BorderLight, 1, 0)

            -- 2D HSV Square
            local svFrame = new("TextButton", {
                Position = UDim2.new(0, 12, 0, 44),
                Size = UDim2.new(1, -50, 0, 82),
                BackgroundColor3 = Color3.fromHSV(hue, 1, 1),
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })
            addCorner(svFrame, 6)
            local whiteLayer = new("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = svFrame,
            })
            addCorner(whiteLayer, 6)
            new("UIGradient", {
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = whiteLayer,
            })
            local blackLayer = new("Frame", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundColor3 = Color3.new(0, 0, 0),
                BorderSizePixel = 0,
                Parent = svFrame,
            })
            addCorner(blackLayer, 6)
            new("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0),
                }),
                Parent = blackLayer,
            })
            local svKnob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(sat, 0, 1 - val, 0),
                Size = UDim2.new(0, 10, 0, 10),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ZIndex = 4,
                Parent = svFrame,
            })
            addCorner(svKnob, 5)
            addStroke(svKnob, Color3.new(1, 1, 1), 1.8, 0)

            -- Vertical Hue Bar
            local hueBar = new("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, -12, 0, 44),
                Size = UDim2.new(0, 18, 0, 82),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })
            addCorner(hueBar, 6)
            new("UIGradient", {
                Rotation = 90,
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
                    ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
                    ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
                    ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
                    ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
                    ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
                    ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0)),
                }),
                Parent = hueBar,
            })
            local hueKnob = new("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0.5, 0, hue, 0),
                Size = UDim2.new(1, 4, 0, 4),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                Parent = hueBar,
            })
            addCorner(hueKnob, 2)

            -- Bottom Hex Input Row
            local hexBox = new("TextBox", {
                Position = UDim2.new(0, 12, 0, 134),
                Size = UDim2.new(0, 82, 0, 22),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Font = Enum.Font.RobotoMono,
                Text = colorToHex(currentColor),
                TextColor3 = Theme.TextPrimary,
                TextSize = 10,
                ClearTextOnFocus = false,
                Parent = card,
            })
            themeReg:Bind(hexBox, "BackgroundColor3", "Input")
            themeReg:Bind(hexBox, "TextColor3", "TextPrimary")
            addCorner(hexBox, 5)

            local alphaLbl = new("TextLabel", {
                Position = UDim2.new(0, 104, 0, 134),
                Size = UDim2.new(0, 38, 0, 22),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = ("A: %.0f%%"):format((1 - alpha) * 100),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })
            themeReg:Bind(alphaLbl, "TextColor3", "TextSecondary")

            local alphaHit = new("TextButton", {
                Position = UDim2.new(0, 146, 0, 139),
                Size = UDim2.new(1, -158, 0, 12),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                Parent = card,
            })
            local alphaBg = new("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 0),
                Size = UDim2.new(1, 0, 0, 5),
                BackgroundColor3 = Theme.Input,
                BorderSizePixel = 0,
                Parent = alphaHit,
            })
            addCorner(alphaBg, 3)
            local alphaFill = new("Frame", {
                Size = UDim2.new(1 - alpha, 0, 1, 0),
                BackgroundColor3 = Theme.Accent,
                BorderSizePixel = 0,
                Parent = alphaBg,
            })
            themeReg:Bind(alphaFill, "BackgroundColor3", "Accent")
            addCorner(alphaFill, 3)

            local function syncColor(fireCb)
                currentColor = Color3.fromHSV(hue, sat, val)
                svFrame.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
                svKnob.Position = UDim2.new(sat, 0, 1 - val, 0)
                hueKnob.Position = UDim2.new(0.5, 0, hue, 0)
                swatch.BackgroundColor3 = currentColor
                swatch.BackgroundTransparency = alpha
                alphaFill.Size = UDim2.new(1 - alpha, 0, 1, 0)
                alphaLbl.Text = ("A: %.0f%%"):format((1 - alpha) * 100)
                local hex = colorToHex(currentColor)
                hexPreview.Text = hex
                hexBox.Text = hex
                Window:SetConfigValue(cfgKey, {
                    R = math.floor(currentColor.R * 255 + 0.5),
                    G = math.floor(currentColor.G * 255 + 0.5),
                    B = math.floor(currentColor.B * 255 + 0.5),
                    A = alpha,
                })
                if fireCb then safeCall(pickerName, callback, currentColor, alpha) end
            end

            local base = attachElementBase(Window, card, pickerName, extra.Tooltip)

            svFrame.InputBegan:Connect(function(input)
                if base._locked then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local function upd(inp)
                        local sz = svFrame.AbsoluteSize
                        if sz.X <= 0 or sz.Y <= 0 then return end
                        sat = math.clamp((inp.Position.X - svFrame.AbsolutePosition.X) / sz.X, 0, 1)
                        val = 1 - math.clamp((inp.Position.Y - svFrame.AbsolutePosition.Y) / sz.Y, 0, 1)
                        syncColor(true)
                    end
                    upd(input)
                    Window._activeDrag = upd
                end
            end)

            hueBar.InputBegan:Connect(function(input)
                if base._locked then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local function upd(inp)
                        local hpx = hueBar.AbsoluteSize.Y
                        if hpx <= 0 then return end
                        hue = math.clamp((inp.Position.Y - hueBar.AbsolutePosition.Y) / hpx, 0, 1)
                        syncColor(true)
                    end
                    upd(input)
                    Window._activeDrag = upd
                end
            end)

            alphaHit.InputBegan:Connect(function(input)
                if base._locked then return end
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    local function upd(inp)
                        local w = alphaBg.AbsoluteSize.X
                        if w <= 0 then return end
                        alpha = 1 - math.clamp((inp.Position.X - alphaBg.AbsolutePosition.X) / w, 0, 1)
                        syncColor(true)
                    end
                    upd(input)
                    Window._activeDrag = upd
                end
            end)

            hexBox.FocusLost:Connect(function()
                local parsed = hexToColor(hexBox.Text)
                if parsed then
                    hue, sat, val = parsed:ToHSV()
                    syncColor(true)
                else
                    hexBox.Text = colorToHex(currentColor)
                end
            end)

            headerBtn.MouseButton1Click:Connect(function()
                if base._locked then return end
                isOpen = not isOpen
                tween(card, 0.18, { Size = UDim2.new(1, 0, 0, isOpen and OPEN_H or CLOSED_H) })
            end)

            local h = regEntry(base)
            h.SetValue = function(c, a)
                if typeof(c) == "Color3" then hue, sat, val = c:ToHSV() end
                if type(a) == "number" then alpha = math.clamp(a, 0, 1) end
                syncColor(false)
            end
            h.GetValue = function() return currentColor end
            h.GetTransparency = function() return alpha end
            return h
        end
        function target:CreateColorPicker(o)
            if type(o) == "table" then
                return self:AddColorPicker(o.Name or o.Title, o.Default, o.Callback, o.Flag, o)
            end
            return self:AddColorPicker(o)
        end

        -- Discord Invite Card
        function target:AddDiscord(discordTitle, invite, description, buttonText)
            local inviteStr = tostring(invite or "")
            local hasDesc = type(description) == "string" and description ~= ""
            local card = new("Frame", {
                Size = UDim2.new(1, 0, 0, hasDesc and 78 or 60),
                BackgroundColor3 = Theme.Card,
                BorderSizePixel = 0,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            themeReg:Bind(card, "BackgroundColor3", "Card")
            addCorner(card, 9)
            addStroke(card, Color3.fromRGB(88, 101, 242), 1, 0.5)

            local badge = new("Frame", {
                Position = UDim2.new(0, 10, 0, 10),
                Size = UDim2.new(0, 28, 0, 28),
                BackgroundColor3 = Color3.fromRGB(88, 101, 242),
                BorderSizePixel = 0,
                Parent = card,
            })
            addCorner(badge, 7)
            local ic = createIcon(badge, "discord", 15, Color3.new(1, 1, 1))
            ic.AnchorPoint = Vector2.new(0.5, 0.5)
            ic.Position = UDim2.new(0.5, 0, 0.5, 0)

            local tLbl = new("TextLabel", {
                Position = UDim2.new(0, 46, 0, 10),
                Size = UDim2.new(1, -56, 0, 16),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = tostring(discordTitle or "Discord"),
                TextColor3 = Theme.TextPrimary,
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = card,
            })
            themeReg:Bind(tLbl, "TextColor3", "TextPrimary")

            local sLbl = new("TextLabel", {
                Position = UDim2.new(0, 46, 0, 26),
                Size = UDim2.new(1, -56, 0, 14),
                BackgroundTransparency = 1,
                Font = Enum.Font.Gotham,
                Text = hasDesc and description or inviteStr,
                TextColor3 = Theme.TextMuted,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Parent = card,
            })
            themeReg:Bind(sLbl, "TextColor3", "TextMuted")

            local btn = new("TextButton", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.new(0, 10, 1, -10),
                Size = UDim2.new(1, -20, 0, 24),
                BackgroundColor3 = Color3.fromRGB(88, 101, 242),
                BorderSizePixel = 0,
                Font = Enum.Font.GothamSemibold,
                Text = tostring(buttonText or "Copy Invite"),
                TextColor3 = Color3.new(1, 1, 1),
                TextSize = 11,
                AutoButtonColor = false,
                Parent = card,
            })
            addCorner(btn, 6)
            btn.MouseButton1Click:Connect(function()
                if copyToClipboard(inviteStr) then
                    Window:Notify({ Title = "Copied", Message = "Discord invite copied.", Type = "success", Duration = 3 })
                else
                    Window:Notify({ Title = "Clipboard Unavailable", Message = inviteStr, Type = "warning", Duration = 5 })
                end
            end)
            return regEntry(attachElementBase(Window, card, tostring(discordTitle)))
        end
        function target:CreateDiscord(o)
            return (type(o) == "table") and self:AddDiscord(o.Name or o.Title, o.Invite, o.Description, o.ButtonText) or self:AddDiscord(o)
        end

        -- Horizontal Group / HStack (places 2+ controls side-by-side cleanly)
        function target:AddGroup()
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            local GAP = 6
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, GAP),
                Parent = row,
            })
            local function reflow()
                local items = {}
                for _, c in ipairs(row:GetChildren()) do
                    if c:IsA("GuiObject") and c.Visible then table.insert(items, c) end
                end
                local n = #items
                if n == 0 then return end
                local totalGap = (n - 1) * GAP
                for _, c in ipairs(items) do
                    c.Size = UDim2.new(1 / n, -math.floor(totalGap / n), c.Size.Y.Scale, c.Size.Y.Offset)
                end
            end
            row.ChildAdded:Connect(function() task.defer(reflow) end)
            row.ChildRemoved:Connect(function() task.defer(reflow) end)

            local group = {}
            local gOrder = 0
            attachControls(group, tabName, row, entriesList, function() gOrder += 1 return gOrder end)
            return group
        end
        function target:CreateGroup() return self:AddGroup() end

        -- Dependency Box (LinoriaLib pattern — auto show/hide based on control value)
        function target:AddDependencyBox(controller, conditionFn)
            local box = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = orderCounterFn(),
                Parent = parentContainer,
            })
            new("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
                Parent = box,
            })
            local function evaluate()
                local ok = false
                if controller and controller.GetValue then
                    local v = controller.GetValue()
                    ok = (type(conditionFn) == "function") and (conditionFn(v) == true) or (v == true)
                end
                box.Visible = ok
            end
            evaluate()
            if controller and controller.OnChanged then
                controller.OnChanged(evaluate)
            end
            local dep = {}
            local dOrder = 0
            attachControls(dep, tabName, box, entriesList, function() dOrder += 1 return dOrder end)
            dep.Refresh = evaluate
            return dep
        end
        function target:CreateDependencyBox(o)
            return (type(o) == "table") and self:AddDependencyBox(o.Control, o.Condition) or self:AddDependencyBox(o)
        end
    end

    -- ========================================================================
    -- Tab Creation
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
            LayoutOrder = #sidebar:GetChildren(),
            Parent = sidebar,
        })
        addCorner(tabBtn, 7)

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

        local iconHolder, xOff = nil, 10
        if hasIcon then
            iconHolder = createIcon(tabBtn, tabIcon, 14, Theme.TextMuted)
            iconHolder.AnchorPoint = Vector2.new(0, 0.5)
            iconHolder.Position = UDim2.new(0, 10, 0.5, 0)
            xOff = 30
        end

        local tabLabel = new("TextLabel", {
            Position = UDim2.new(0, xOff, 0, 0),
            Size = UDim2.new(1, -(xOff + 6), 1, 0),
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
        themeReg:Bind(page, "ScrollBarImageColor3", "BorderLight")
        addPadding(page, 6, 10, 12, 10)
        new("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = page,
        })

        local entries = {}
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

        function Tab:_applySearch(query)
            for _, entry in ipairs(entries) do
                if entry._setSearchMatch then
                    local ok = (query == "") or (string.find(entry._search, query, 1, true) ~= nil)
                    entry._setSearchMatch(ok)
                end
            end
        end

        -- Section (flat header by default; Boxed / Collapsible container when requested)
        function Tab:AddSection(sectionName, sectionIcon, opts)
            opts = (type(opts) == "table") and opts or {}
            local secText = tostring(sectionName or "")
            local boxed = (opts.Boxed == true)
            local collapsible = (opts.Collapsible == true)
            local collapsed = (opts.Collapsed == true)

            if not boxed and not collapsible then
                local row = new("Frame", {
                    Size = UDim2.new(1, 0, 0, 22),
                    BackgroundTransparency = 1,
                    LayoutOrder = nextOrder(),
                    Parent = page,
                })
                local lx = 2
                if type(sectionIcon) == "string" and normalizeIconName(sectionIcon) ~= "" then
                    local ic = createIcon(row, sectionIcon, 12, Theme.AccentHover)
                    ic.AnchorPoint = Vector2.new(0, 0.5)
                    ic.Position = UDim2.new(0, 2, 0.5, 1)
                    themeReg:OnChange(function(t) setIconColor(ic, t.AccentHover, 0) end)
                    lx = 20
                end
                local lbl = new("TextLabel", {
                    Position = UDim2.new(0, lx, 0, 0),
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
                themeReg:Bind(lbl, "TextColor3", "TextSecondary")
                return { SetText = function(v) lbl.Text = string.upper(tostring(v or "")) end }
            end

            local box = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = Theme.Surface,
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
                Parent = page,
            })
            themeReg:Bind(box, "BackgroundColor3", "Surface")
            addCorner(box, 10)
            local bSt = addStroke(box, Theme.Border, 1, 0.25)
            themeReg:Bind(bSt, "Color", "Border")
            addPadding(box, 8, 8, 8, 8)
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = box })

            local hdr = new("TextButton", {
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = 0,
                Parent = box,
            })
            local lx = 2
            if type(sectionIcon) == "string" and normalizeIconName(sectionIcon) ~= "" then
                local ic = createIcon(hdr, sectionIcon, 12, Theme.AccentHover)
                ic.AnchorPoint = Vector2.new(0, 0.5)
                ic.Position = UDim2.new(0, 2, 0.5, 0)
                lx = 20
            end
            local tLbl = new("TextLabel", {
                Position = UDim2.new(0, lx, 0, 0),
                Size = UDim2.new(1, -(lx + 22), 1, 0),
                BackgroundTransparency = 1,
                Font = Enum.Font.GothamBold,
                Text = string.upper(secText),
                TextColor3 = Theme.TextSecondary,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = hdr,
            })
            themeReg:Bind(tLbl, "TextColor3", "TextSecondary")

            local inner = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = not collapsed,
                LayoutOrder = 1,
                Parent = box,
            })
            new("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = inner })

            if collapsible then
                local chev = createIcon(hdr, "chevron-down", 12, Theme.TextMuted)
                chev.AnchorPoint = Vector2.new(1, 0.5)
                chev.Position = UDim2.new(1, -2, 0.5, 0)
                chev.Rotation = collapsed and -90 or 0
                hdr.MouseButton1Click:Connect(function()
                    collapsed = not collapsed
                    inner.Visible = not collapsed
                    tween(chev, 0.16, { Rotation = collapsed and -90 or 0 })
                end)
            end

            local secHandle = { SetText = function(v) tLbl.Text = string.upper(tostring(v or "")) end }
            local sOrder = 0
            attachControls(secHandle, tabName .. "/" .. secText, inner, entries, function() sOrder += 1 return sOrder end)
            return secHandle
        end

        function Tab:CreateSection(arg1, arg2)
            if type(arg1) == "table" then
                return self:AddSection(arg1.Name or arg1.Title, arg1.Icon, arg1)
            end
            return self:AddSection(arg1, arg2)
        end

        attachControls(Tab, tabName, page, entries, nextOrder)

        tabBtn.MouseEnter:Connect(function()
            if Window._activeTab ~= Tab then
                tween(tabBtn, 0.14, { BackgroundColor3 = Theme.Card, BackgroundTransparency = 0.5 })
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
        return Tab
    end

    -- One-line ready-made Settings tab (Theme, Transparency, Keybind, Config Manager)
    function Window:AddSettingsTab(tabName)
        local t = self:CreateTab(tabName or "Settings", "settings")

        t:AddSection("Appearance", "palette")
        t:AddDropdown("Theme", Library:GetThemes(), self._themeName, function(name)
            self:SetTheme(name)
        end, "__theme")
        t:AddSlider("Glass Transparency", 0, 45, math.floor(self._winTransparency * 100 + 0.5), function(v)
            self:SetTransparency(v / 100)
        end, 1, "%", "__transparency")
        t:AddKeybind("Toggle UI Key", self._toggleKeybind, nil, "__toggle_key", {
            ChangedCallback = function(kc) self:SetToggleKeybind(kc) end,
        })

        t:AddSection("Configuration", "folder")
        local g = t:AddGroup()
        g:AddButton("Save", function()
            local ok = self:SaveConfig()
            self:Notify({
                Title = ok and "Saved" or "Unavailable",
                Message = ok and "Config saved." or "Filesystem APIs unavailable.",
                Type = ok and "success" or "warning",
                Duration = 3,
            })
        end, nil, { Variant = "primary", Icon = "save" })
        g:AddButton("Load", function()
            local ok = self:LoadConfig()
            self:Notify({
                Title = ok and "Loaded" or "Failed",
                Message = ok and "Config table reloaded." or "No config file found.",
                Type = ok and "info" or "warning",
                Duration = 3,
            })
        end, nil, { Icon = "refresh" })
        g:AddButton("Reset", function()
            self:Dialog({
                Title = "Reset Configuration?",
                Content = "This clears saved values inside the current config table.",
                Icon = "alert-triangle",
                Buttons = {
                    { Title = "Cancel", Variant = "secondary" },
                    { Title = "Reset", Variant = "danger", Callback = function() self:ResetConfig() end },
                },
            })
        end, nil, { Variant = "danger", Icon = "trash" })

        t:AddSection("Window", "shield")
        t:AddButton("Destroy UI", function()
            self:Destroy()
        end, "Removes the window and disconnects all events.", { Variant = "danger", DoubleClick = true, Icon = "x" })

        return t
    end

    if name ~= "" then
        self.Windows[name] = Window
    end
    return Window
end

return Library
