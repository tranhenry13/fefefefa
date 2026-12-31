-- ============================================================================
-- ModernUI Library v2.1.0 | CHUNK 1 OF 4: Core Foundation
-- Paste Chunks 1 -> 2 -> 3 -> 4 sequentially into a single library.lua file.
-- ============================================================================

local Players          = game:GetService("Players")
local TweenService     = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService       = game:GetService("RunService")
local HttpService      = game:GetService("HttpService")
local TextService      = game:GetService("TextService")
local Stats            = game:GetService("Stats")

local LocalPlayer = Players.LocalPlayer

local Library = {
    Version     = "2.1.0",
    _themes     = {},
    _icons      = {},
    _windows    = {},
    _loc        = { Enabled = false, Prefix = "loc:", DefaultLanguage = "en", Translations = {} },
}

local Core = {}
Library._Core = Core

-- ============================================================================
-- 1. Maid (Deterministic Cleanup for Connections, Instances & Callbacks)
-- ============================================================================

local Maid = {}
Maid.__index = Maid

function Maid.new()
    return setmetatable({ _tasks = {} }, Maid)
end

function Maid:Add(task)
    if task == nil then return task end
    table.insert(self._tasks, task)
    return task
end

function Maid:Clean()
    local tasks = self._tasks
    self._tasks = {}
    for i = #tasks, 1, -1 do
        local t = tasks[i]
        local kind = typeof(t)
        if kind == "RBXScriptConnection" then
            if t.Connected then t:Disconnect() end
        elseif kind == "Instance" then
            pcall(function() t:Destroy() end)
        elseif kind == "function" then
            pcall(t)
        elseif kind == "table" then
            if type(t.Clean) == "function" then
                pcall(function() t:Clean() end)
            elseif type(t.Destroy) == "function" then
                pcall(function() t:Destroy() end)
            elseif type(t.Disconnect) == "function" then
                pcall(function() t:Disconnect() end)
            end
        end
    end
end

Core.Maid = Maid

-- ============================================================================
-- 2. Typography (Client-Bundled BuilderSans & BuilderMono via FontFace)
-- ============================================================================

local function safeFont(name, weight, fallbackEnum)
    local ok, f = pcall(function()
        return Font.fromName(name, weight, Enum.FontStyle.Normal)
    end)
    if ok and f then return f end
    return Font.fromEnum(fallbackEnum)
end

Core.Fonts = {
    Regular   = safeFont("BuilderSans", Enum.FontWeight.Regular,   Enum.Font.SourceSans),
    Medium    = safeFont("BuilderSans", Enum.FontWeight.Medium,    Enum.Font.SourceSansSemibold),
    Bold      = safeFont("BuilderSans", Enum.FontWeight.Bold,      Enum.Font.SourceSansBold),
    ExtraBold = safeFont("BuilderSans", Enum.FontWeight.ExtraBold, Enum.Font.SourceSansBold),
    Mono      = safeFont("BuilderMono", Enum.FontWeight.Regular,   Enum.Font.RobotoMono),
}

function Core.ApplyFont(obj, weightKey, size, color)
    obj.FontFace = Core.Fonts[weightKey or "Regular"] or Core.Fonts.Regular
    if size then obj.TextSize = size end
    if color then obj.TextColor3 = color end
    return obj
end

-- ============================================================================
-- 3. Safe Localization (WindUI-style "loc:KEY" Resolver)
-- ============================================================================

function Library:Localization(cfg)
    if type(cfg) ~= "table" then return end
    self._loc.Enabled = cfg.Enabled ~= false
    self._loc.Prefix = type(cfg.Prefix) == "string" and cfg.Prefix or "loc:"
    self._loc.DefaultLanguage = type(cfg.DefaultLanguage) == "string" and cfg.DefaultLanguage or "en"
    self._loc.Translations = type(cfg.Translations) == "table" and cfg.Translations or {}
end

function Library:SetLanguage(langCode)
    if type(langCode) == "string" then
        self._loc.DefaultLanguage = langCode
    end
end

function Core.Loc(text)
    if type(text) ~= "string" then return tostring(text or "") end
    local loc = Library._loc
    if not loc.Enabled or loc.Prefix == "" then return text end
    if text:sub(1, #loc.Prefix) == loc.Prefix then
        local key = text:sub(#loc.Prefix + 1)
        local dict = loc.Translations[loc.DefaultLanguage] or loc.Translations.en
        if type(dict) == "table" and dict[key] ~= nil then
            return tostring(dict[key])
        end
        return key
    end
    return text
end

function Core.GradientText(text, startColor, endColor)
    local s = Core.Loc(text)
    local n = #s
    if n <= 1 then return s end
    local buf = table.create(n)
    for i = 1, n do
        local t = (i - 1) / (n - 1)
        local r = math.floor((startColor.R + (endColor.R - startColor.R) * t) * 255 + 0.5)
        local g = math.floor((startColor.G + (endColor.G - startColor.G) * t) * 255 + 0.5)
        local b = math.floor((startColor.B + (endColor.B - startColor.B) * t) * 255 + 0.5)
        local ch = s:sub(i, i)
        if ch == "<" then ch = "&lt;"
        elseif ch == ">" then ch = "&gt;"
        elseif ch == "&" then ch = "&amp;" end
        buf[i] = ('<font color="rgb(%d,%d,%d)">%s</font>'):format(r, g, b, ch)
    end
    return table.concat(buf)
end

-- ============================================================================
-- 4. Declarative Instance Factory (Parent Applied Last)
-- ============================================================================

function Core.New(className, props, children)
    local inst = Instance.new(className)
    local parent = nil
    if props then
        for k, v in pairs(props) do
            if k == "Parent" then
                parent = v
            else
                inst[k] = v
            end
        end
    end
    if children then
        for _, child in ipairs(children) do
            if typeof(child) == "Instance" then
                child.Parent = inst
            end
        end
    end
    if parent ~= nil then
        inst.Parent = parent
    end
    return inst
end

function Core.Corner(parent, radius)
    return Core.New("UICorner", {
        CornerRadius = UDim.new(0, radius or 8),
        Parent = parent,
    })
end

function Core.Stroke(parent, color, thickness, transparency)
    return Core.New("UIStroke", {
        Color = color or Color3.fromRGB(255, 255, 255),
        Thickness = thickness or 1,
        Transparency = transparency ~= nil and transparency or 0.85,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = parent,
    })
end

function Core.Pad(parent, top, bottom, left, right)
    return Core.New("UIPadding", {
        PaddingTop    = UDim.new(0, top or 0),
        PaddingBottom = UDim.new(0, bottom or top or 0),
        PaddingLeft   = UDim.new(0, left or top or 0),
        PaddingRight  = UDim.new(0, right or left or top or 0),
        Parent = parent,
    })
end

-- ============================================================================
-- 5. Motion: Tween Presets & Auto-Sleeping Damped Spring Engine
-- ============================================================================

Core.TweenPresets = {
    Instant = TweenInfo.new(0.08, Enum.EasingStyle.Quad,  Enum.EasingDirection.Out),
    Fast    = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Smooth  = TweenInfo.new(0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
    Theme   = TweenInfo.new(0.32, Enum.EasingStyle.Cubic, Enum.EasingDirection.Out),
    Pop     = TweenInfo.new(0.30, Enum.EasingStyle.Back,  Enum.EasingDirection.Out),
    Close   = TweenInfo.new(0.18, Enum.EasingStyle.Quad,  Enum.EasingDirection.In),
}

function Core.Tween(inst, presetOrInfo, props)
    local info = typeof(presetOrInfo) == "TweenInfo"
        and presetOrInfo
        or (Core.TweenPresets[presetOrInfo or "Fast"] or Core.TweenPresets.Fast)
    local tw = TweenService:Create(inst, info, props)
    tw:Play()
    return tw
end

local Spring = {}
Spring.__index = Spring

local activeSprings = {}
local springConn = nil

local function ensureSpringLoop()
    if springConn then return end
    springConn = RunService.RenderStepped:Connect(function(dt)
        local step = math.min(dt, 1 / 20)
        for i = #activeSprings, 1, -1 do
            local entry = activeSprings[i]
            local s = entry.spring
            if s._dead then
                table.remove(activeSprings, i)
            else
                local disp = s.value - s.target
                local accel = (-s.stiffness * disp) - (s.damping * s.velocity)
                s.velocity = s.velocity + accel * step
                s.value = s.value + s.velocity * step

                local settled = math.abs(s.value - s.target) < 0.001 and math.abs(s.velocity) < 0.005
                if settled then
                    s.value = s.target
                    s.velocity = 0
                end
                if entry.setter then
                    pcall(entry.setter, s.value)
                end
                if settled then
                    s._active = false
                    table.remove(activeSprings, i)
                end
            end
        end
        if #activeSprings == 0 and springConn then
            springConn:Disconnect()
            springConn = nil
        end
    end)
end

function Spring.new(initial, stiffness, damping, setter)
    local self = setmetatable({
        value     = initial or 0,
        target    = initial or 0,
        velocity  = 0,
        stiffness = stiffness or 260,
        damping   = damping or 24,
        setter    = setter,
        _active   = false,
        _dead     = false,
    }, Spring)
    return self
end

function Spring:SetTarget(target)
    self.target = target
    if self._dead then return end
    if math.abs(self.value - self.target) < 0.001 and math.abs(self.velocity) < 0.005 then
        self.value = self.target
        self.velocity = 0
        if self.setter then pcall(self.setter, self.value) end
        return
    end
    if not self._active then
        self._active = true
        table.insert(activeSprings, { spring = self, setter = self.setter })
        ensureSpringLoop()
    end
end

function Spring:Snap(val)
    self.value = val
    self.target = val
    self.velocity = 0
    if self.setter then pcall(self.setter, val) end
end

function Spring:Destroy()
    self._dead = true
    self._active = false
end

Core.Spring = Spring

-- ============================================================================
-- 6. Curated Themes (10 Palettes: 7 Dark, 3 Light) & Live Cross-Fade Manager
-- ============================================================================

local DEFAULT_THEME = "Flexoki Dark"

local BaseTheme = {
    Background  = Color3.fromRGB(16, 15, 15),    -- #100F0F
    Surface     = Color3.fromRGB(28, 27, 26),    -- #1C1B1A
    Sidebar     = Color3.fromRGB(22, 21, 20),
    Card        = Color3.fromRGB(40, 39, 38),    -- #282726
    CardHover   = Color3.fromRGB(52, 51, 49),    -- #343331
    Elevated    = Color3.fromRGB(34, 33, 32),
    InputBg     = Color3.fromRGB(20, 19, 18),
    Stroke      = Color3.fromRGB(64, 62, 60),    -- #403E3C
    StrokeSoft  = Color3.fromRGB(48, 46, 44),
    Text        = Color3.fromRGB(206, 205, 195), -- #CECDC3
    SubText     = Color3.fromRGB(135, 133, 128), -- #878580
    Muted       = Color3.fromRGB(102, 100, 96),
    Accent      = Color3.fromRGB(218, 112, 44),  -- #DA702C
    AccentHover = Color3.fromRGB(236, 139, 73),  -- #EC8B49
    AccentSoft  = Color3.fromRGB(64, 32, 13),    -- #40200D
    AccentText  = Color3.fromRGB(16, 15, 15),    -- #100F0F
    Success     = Color3.fromRGB(135, 154, 57),  -- #879A39
    Warning     = Color3.fromRGB(208, 162, 21),  -- #D0A215
    Danger      = Color3.fromRGB(209, 77, 65),   -- #D14D41
    Info        = Color3.fromRGB(67, 133, 190),  -- #4385BE
    GlassStart  = Color3.fromRGB(87, 86, 83),    -- #575653
    GlassEnd    = Color3.fromRGB(28, 27, 26),
    BlurColor   = Color3.fromRGB(16, 15, 15),
}

local function makeTheme(overrides)
    local t = table.clone(BaseTheme)
    for k, v in pairs(overrides or {}) do t[k] = v end
    return t
end

Library._themes = {
    -- 1. Strict Monochrome (zero blue/purple tint)
    Graphite = makeTheme({
        Background  = Color3.fromRGB(18, 18, 18),    -- #121212
        Surface     = Color3.fromRGB(23, 23, 23),    -- #171717
        Sidebar     = Color3.fromRGB(14, 14, 14),    -- #0E0E0E
        Card        = Color3.fromRGB(28, 28, 28),    -- #1C1C1C
        CardHover   = Color3.fromRGB(38, 38, 38),    -- #262626
        Elevated    = Color3.fromRGB(33, 33, 33),    -- #212121
        InputBg     = Color3.fromRGB(15, 15, 15),    -- #0F0F0F
        Stroke      = Color3.fromRGB(56, 56, 56),    -- #383838
        StrokeSoft  = Color3.fromRGB(40, 40, 40),    -- #282828
        Text        = Color3.fromRGB(237, 237, 237), -- #EDEDED
        SubText     = Color3.fromRGB(163, 163, 163), -- #A3A3A3
        Muted       = Color3.fromRGB(115, 115, 115), -- #737373
        Accent      = Color3.fromRGB(229, 229, 229), -- #E5E5E5
        AccentHover = Color3.fromRGB(255, 255, 255), -- #FFFFFF
        AccentSoft  = Color3.fromRGB(42, 42, 42),    -- #2A2A2A
        AccentText  = Color3.fromRGB(18, 18, 18),    -- #121212
        Success     = Color3.fromRGB(134, 197, 152),
        Warning     = Color3.fromRGB(229, 184, 105),
        Danger      = Color3.fromRGB(224, 108, 117),
        Info        = Color3.fromRGB(148, 163, 184),
        GlassStart  = Color3.fromRGB(64, 64, 64),
        GlassEnd    = Color3.fromRGB(28, 28, 28),
        BlurColor   = Color3.fromRGB(18, 18, 18),
    }),

    -- 2. Flexoki Dark (warm analog ink)
    ["Flexoki Dark"] = table.clone(BaseTheme),

    -- 3. Flexoki Paper (light editorial ink-on-paper)
    ["Flexoki Paper"] = makeTheme({
        Background  = Color3.fromRGB(242, 240, 229), -- #F2F0E5
        Surface     = Color3.fromRGB(248, 246, 236),
        Sidebar     = Color3.fromRGB(230, 228, 217), -- #E6E4D9
        Card        = Color3.fromRGB(255, 252, 240), -- #FFFCF0
        CardHover   = Color3.fromRGB(230, 228, 217), -- #E6E4D9
        Elevated    = Color3.fromRGB(255, 252, 240),
        InputBg     = Color3.fromRGB(242, 240, 229),
        Stroke      = Color3.fromRGB(206, 205, 195), -- #CECDC3
        StrokeSoft  = Color3.fromRGB(218, 216, 206), -- #DAD8CE
        Text        = Color3.fromRGB(16, 15, 15),    -- #100F0F
        SubText     = Color3.fromRGB(111, 110, 105), -- #6F6E69
        Muted       = Color3.fromRGB(135, 133, 128), -- #878580
        Accent      = Color3.fromRGB(36, 131, 123),  -- #24837B
        AccentHover = Color3.fromRGB(28, 108, 102),  -- #1C6C66
        AccentSoft  = Color3.fromRGB(221, 241, 228), -- #DDF1E4
        AccentText  = Color3.fromRGB(255, 252, 240), -- #FFFCF0
        Success     = Color3.fromRGB(102, 128, 11),  -- #66800B
        Warning     = Color3.fromRGB(173, 131, 1),   -- #AD8301
        Danger      = Color3.fromRGB(175, 48, 41),   -- #AF3029
        Info        = Color3.fromRGB(32, 94, 166),   -- #205EA6
        GlassStart  = Color3.fromRGB(206, 205, 195),
        GlassEnd    = Color3.fromRGB(242, 240, 229),
        BlurColor   = Color3.fromRGB(242, 240, 229),
    }),

    -- 4. Gruvbox Dark (retro warm amber)
    Gruvbox = makeTheme({
        Background  = Color3.fromRGB(40, 40, 40),    -- #282828
        Surface     = Color3.fromRGB(50, 48, 47),    -- #32302F
        Sidebar     = Color3.fromRGB(29, 32, 33),    -- #1D2021
        Card        = Color3.fromRGB(60, 56, 54),    -- #3C3836
        CardHover   = Color3.fromRGB(80, 73, 69),    -- #504945
        Elevated    = Color3.fromRGB(54, 50, 48),
        InputBg     = Color3.fromRGB(29, 32, 33),    -- #1D2021
        Stroke      = Color3.fromRGB(102, 92, 84),   -- #665C54
        StrokeSoft  = Color3.fromRGB(80, 73, 69),    -- #504945
        Text        = Color3.fromRGB(235, 219, 178), -- #EBDBB2
        SubText     = Color3.fromRGB(213, 196, 161), -- #D5C4A1
        Muted       = Color3.fromRGB(146, 131, 116), -- #928374
        Accent      = Color3.fromRGB(254, 128, 25),  -- #FE8019
        AccentHover = Color3.fromRGB(250, 189, 47),  -- #FABD2F
        AccentSoft  = Color3.fromRGB(78, 52, 34),
        AccentText  = Color3.fromRGB(29, 32, 33),    -- #1D2021
        Success     = Color3.fromRGB(142, 192, 124), -- #8EC07C
        Warning     = Color3.fromRGB(250, 189, 47),  -- #FABD2F
        Danger      = Color3.fromRGB(251, 73, 52),   -- #FB4934
        Info        = Color3.fromRGB(131, 165, 152), -- #83A598
        GlassStart  = Color3.fromRGB(102, 92, 84),
        GlassEnd    = Color3.fromRGB(40, 40, 40),
        BlurColor   = Color3.fromRGB(29, 32, 33),
    }),

    -- 5. Gruvbox Light (warm parchment)
    ["Gruvbox Light"] = makeTheme({
        Background  = Color3.fromRGB(251, 241, 199), -- #FBF1C7
        Surface     = Color3.fromRGB(235, 219, 178), -- #EBDBB2
        Sidebar     = Color3.fromRGB(235, 219, 178), -- #EBDBB2
        Card        = Color3.fromRGB(249, 245, 215), -- #F9F5D7
        CardHover   = Color3.fromRGB(213, 196, 161), -- #D5C4A1
        Elevated    = Color3.fromRGB(249, 245, 215),
        InputBg     = Color3.fromRGB(249, 245, 215),
        Stroke      = Color3.fromRGB(189, 174, 147), -- #BDAE93
        StrokeSoft  = Color3.fromRGB(213, 196, 161), -- #D5C4A1
        Text        = Color3.fromRGB(40, 40, 40),    -- #282828
        SubText     = Color3.fromRGB(80, 73, 69),    -- #504945
        Muted       = Color3.fromRGB(124, 111, 100), -- #7C6F64
        Accent      = Color3.fromRGB(175, 58, 3),    -- #AF3A03
        AccentHover = Color3.fromRGB(214, 93, 14),   -- #D65D0E
        AccentSoft  = Color3.fromRGB(230, 210, 170),
        AccentText  = Color3.fromRGB(251, 241, 199), -- #FBF1C7
        Success     = Color3.fromRGB(66, 123, 88),   -- #427B58
        Warning     = Color3.fromRGB(214, 93, 14),   -- #D65D0E
        Danger      = Color3.fromRGB(204, 36, 29),   -- #CC241D
        Info        = Color3.fromRGB(7, 102, 120),   -- #076678
        GlassStart  = Color3.fromRGB(189, 174, 147),
        GlassEnd    = Color3.fromRGB(251, 241, 199),
        BlurColor   = Color3.fromRGB(235, 219, 178),
    }),

    -- 6. Everforest Dark Medium (calm sage & moss)
    Everforest = makeTheme({
        Background  = Color3.fromRGB(45, 53, 59),    -- #2D353B
        Surface     = Color3.fromRGB(52, 63, 68),    -- #343F44
        Sidebar     = Color3.fromRGB(37, 44, 49),
        Card        = Color3.fromRGB(61, 72, 77),    -- #3D484D
        CardHover   = Color3.fromRGB(71, 82, 88),    -- #475258
        Elevated    = Color3.fromRGB(66, 78, 84),
        InputBg     = Color3.fromRGB(37, 44, 49),
        Stroke      = Color3.fromRGB(86, 98, 104),
        StrokeSoft  = Color3.fromRGB(71, 82, 88),    -- #475258
        Text        = Color3.fromRGB(211, 198, 170), -- #D3C6AA
        SubText     = Color3.fromRGB(157, 169, 160), -- #9DA9A0
        Muted       = Color3.fromRGB(133, 146, 137), -- #859289
        Accent      = Color3.fromRGB(167, 192, 128), -- #A7C080
        AccentHover = Color3.fromRGB(131, 192, 146), -- #83C092
        AccentSoft  = Color3.fromRGB(66, 80, 71),    -- #425047
        AccentText  = Color3.fromRGB(45, 53, 59),    -- #2D353B
        Success     = Color3.fromRGB(167, 192, 128), -- #A7C080
        Warning     = Color3.fromRGB(219, 188, 127), -- #DBBC7F
        Danger      = Color3.fromRGB(230, 126, 128), -- #E67E80
        Info        = Color3.fromRGB(127, 187, 179), -- #7FBBB3
        GlassStart  = Color3.fromRGB(79, 88, 94),
        GlassEnd    = Color3.fromRGB(45, 53, 59),
        BlurColor   = Color3.fromRGB(45, 53, 59),
    }),

    -- 7. Rosé Pine (muted dusk plum & rose)
    ["Rosé Pine"] = makeTheme({
        Background  = Color3.fromRGB(25, 23, 36),    -- #191724
        Surface     = Color3.fromRGB(31, 29, 46),    -- #1F1D2E
        Sidebar     = Color3.fromRGB(22, 20, 32),
        Card        = Color3.fromRGB(38, 35, 58),    -- #26233A
        CardHover   = Color3.fromRGB(64, 61, 82),    -- #403D52
        Elevated    = Color3.fromRGB(38, 35, 58),    -- #26233A
        InputBg     = Color3.fromRGB(33, 32, 46),    -- #21202E
        Stroke      = Color3.fromRGB(82, 79, 103),   -- #524F67
        StrokeSoft  = Color3.fromRGB(64, 61, 82),    -- #403D52
        Text        = Color3.fromRGB(224, 222, 244), -- #E0DEF4
        SubText     = Color3.fromRGB(144, 140, 170), -- #908CAA
        Muted       = Color3.fromRGB(110, 106, 134), -- #6E6A86
        Accent      = Color3.fromRGB(235, 188, 186), -- #EBBCBA
        AccentHover = Color3.fromRGB(242, 204, 201),
        AccentSoft  = Color3.fromRGB(64, 61, 82),    -- #403D52
        AccentText  = Color3.fromRGB(25, 23, 36),    -- #191724
        Success     = Color3.fromRGB(156, 207, 216), -- #9CCFD8
        Warning     = Color3.fromRGB(246, 193, 119), -- #F6C177
        Danger      = Color3.fromRGB(235, 111, 146), -- #EB6F92
        Info        = Color3.fromRGB(49, 116, 143),  -- #31748F
        GlassStart  = Color3.fromRGB(82, 79, 103),
        GlassEnd    = Color3.fromRGB(25, 23, 36),
        BlurColor   = Color3.fromRGB(25, 23, 36),
    }),

    -- 8. Rosé Pine Dawn (light warm linen & coastal pine)
    ["Rosé Pine Dawn"] = makeTheme({
        Background  = Color3.fromRGB(250, 244, 237), -- #FAF4ED
        Surface     = Color3.fromRGB(244, 237, 232), -- #F4EDE8
        Sidebar     = Color3.fromRGB(244, 237, 232), -- #F4EDE8
        Card        = Color3.fromRGB(255, 250, 243), -- #FFFAF3
        CardHover   = Color3.fromRGB(242, 233, 225), -- #F2E9E1
        Elevated    = Color3.fromRGB(255, 250, 243), -- #FFFAF3
        InputBg     = Color3.fromRGB(255, 250, 243), -- #FFFAF3
        Stroke      = Color3.fromRGB(206, 202, 205), -- #CECACD
        StrokeSoft  = Color3.fromRGB(223, 218, 217), -- #DFDAD9
        Text        = Color3.fromRGB(70, 66, 97),    -- #464261
        SubText     = Color3.fromRGB(121, 117, 147), -- #797593
        Muted       = Color3.fromRGB(152, 147, 165), -- #9893A5
        Accent      = Color3.fromRGB(40, 105, 131),  -- #286983
        AccentHover = Color3.fromRGB(32, 86, 108),
        AccentSoft  = Color3.fromRGB(228, 236, 238),
        AccentText  = Color3.fromRGB(255, 250, 243), -- #FFFAF3
        Success     = Color3.fromRGB(86, 148, 159),  -- #56949F
        Warning     = Color3.fromRGB(234, 157, 52),  -- #EA9D34
        Danger      = Color3.fromRGB(180, 99, 122),  -- #B4637A
        Info        = Color3.fromRGB(144, 122, 169), -- #907AA9
        GlassStart  = Color3.fromRGB(206, 202, 205),
        GlassEnd    = Color3.fromRGB(250, 244, 237),
        BlurColor   = Color3.fromRGB(250, 244, 237),
    }),

    -- 9. Catppuccin Mocha (Peach accent)
    Catppuccin = makeTheme({
        Background  = Color3.fromRGB(30, 30, 46),    -- #1E1E2E
        Surface     = Color3.fromRGB(24, 24, 37),    -- #181825
        Sidebar     = Color3.fromRGB(24, 24, 37),    -- #181825
        Card        = Color3.fromRGB(49, 50, 68),    -- #313244
        CardHover   = Color3.fromRGB(69, 71, 90),    -- #45475A
        Elevated    = Color3.fromRGB(49, 50, 68),    -- #313244
        InputBg     = Color3.fromRGB(17, 17, 27),    -- #11111B
        Stroke      = Color3.fromRGB(88, 91, 112),   -- #585B70
        StrokeSoft  = Color3.fromRGB(69, 71, 90),    -- #45475A
        Text        = Color3.fromRGB(205, 214, 244), -- #CDD6F4
        SubText     = Color3.fromRGB(166, 173, 200), -- #A6ADC8
        Muted       = Color3.fromRGB(108, 112, 134), -- #6C7086
        Accent      = Color3.fromRGB(250, 179, 135), -- #FAB387
        AccentHover = Color3.fromRGB(249, 226, 175), -- #F9E2AF
        AccentSoft  = Color3.fromRGB(62, 50, 60),
        AccentText  = Color3.fromRGB(17, 17, 27),    -- #11111B
        Success     = Color3.fromRGB(166, 227, 161), -- #A6E3A1
        Warning     = Color3.fromRGB(249, 226, 175), -- #F9E2AF
        Danger      = Color3.fromRGB(243, 139, 168), -- #F38BA8
        Info        = Color3.fromRGB(137, 180, 250), -- #89B4FA
        GlassStart  = Color3.fromRGB(88, 91, 112),
        GlassEnd    = Color3.fromRGB(30, 30, 46),
        BlurColor   = Color3.fromRGB(24, 24, 37),
    }),

    -- 10. Nord (Polar Night & Frost)
    Nord = makeTheme({
        Background  = Color3.fromRGB(46, 52, 64),    -- #2E3440
        Surface     = Color3.fromRGB(59, 66, 82),    -- #3B4252
        Sidebar     = Color3.fromRGB(39, 44, 54),
        Card        = Color3.fromRGB(67, 76, 94),    -- #434C5E
        CardHover   = Color3.fromRGB(76, 86, 106),   -- #4C566A
        Elevated    = Color3.fromRGB(67, 76, 94),    -- #434C5E
        InputBg     = Color3.fromRGB(39, 44, 54),
        Stroke      = Color3.fromRGB(92, 104, 128),
        StrokeSoft  = Color3.fromRGB(76, 86, 106),   -- #4C566A
        Text        = Color3.fromRGB(236, 239, 244), -- #ECEFF4
        SubText     = Color3.fromRGB(216, 222, 233), -- #D8DEE9
        Muted       = Color3.fromRGB(123, 136, 161),
        Accent      = Color3.fromRGB(136, 192, 208), -- #88C0D0
        AccentHover = Color3.fromRGB(143, 188, 187), -- #8FBCBB
        AccentSoft  = Color3.fromRGB(53, 72, 86),
        AccentText  = Color3.fromRGB(46, 52, 64),    -- #2E3440
        Success     = Color3.fromRGB(163, 190, 140), -- #A3BE8C
        Warning     = Color3.fromRGB(235, 203, 139), -- #EBCB8B
        Danger      = Color3.fromRGB(191, 97, 106),  -- #BF616A
        Info        = Color3.fromRGB(129, 161, 193), -- #81A1C1
        GlassStart  = Color3.fromRGB(76, 86, 106),
        GlassEnd    = Color3.fromRGB(46, 52, 64),
        BlurColor   = Color3.fromRGB(46, 52, 64),
    }),
}

function Library:RegisterTheme(name, overrides)
    if type(name) ~= "string" or name == "" then return end
    self._themes[name] = makeTheme(overrides)
end

function Library:GetThemes()
    local names = {}
    for k in pairs(self._themes) do table.insert(names, k) end
    table.sort(names)
    return names
end

-- Creates a reactive theme binder per window (supports smooth cross-fade)
function Core.CreateThemeController(initialName)
    local resolved = Library._themes[initialName] and initialName or DEFAULT_THEME
    local ctrl = {
        Name      = resolved,
        Colors    = Library._themes[resolved],
        _bindings = {}, -- { inst, prop, token }
        _cbs      = {},
    }

function ctrl:Bind(inst, prop, token)
        inst[prop] = self.Colors[token]
        for _, b in ipairs(self._bindings) do
            if b.inst == inst and b.prop == prop then
                b.token = token
                return inst
            end
        end
        table.insert(self._bindings, { inst = inst, prop = prop, token = token })
        return inst
    end

    function ctrl:OnChange(fn)
        if type(fn) == "function" then
            table.insert(self._cbs, fn)
        end
    end

    function ctrl:Apply(name, animate)
        local nextColors = Library._themes[name]
        if not nextColors then return false end
        self.Name = name
        self.Colors = nextColors
        for i = #self._bindings, 1, -1 do
            local b = self._bindings[i]
            if b.inst and b.inst.Parent then
                local goal = nextColors[b.token]
                if goal ~= nil then
                    if animate ~= false and typeof(goal) == "Color3" then
                        Core.Tween(b.inst, "Theme", { [b.prop] = goal })
                    else
                        b.inst[b.prop] = goal
                    end
                end
            else
                table.remove(self._bindings, i)
            end
        end
        for _, fn in ipairs(self._cbs) do
            task.spawn(fn, name, nextColors)
        end
        return true
    end

    return ctrl
end

-- ============================================================================
-- 7. Glass & UIBlur Layer (Safe Studio Beta Wrapper + Specular Border)
-- ============================================================================

function Core.ApplyGlass(frame, themeCtrl, opts)
    opts = opts or {}
    local enabled = opts.Glass ~= false
    local blurStrengthName = opts.BlurStrength or "Medium"
    local strokeObj = frame:FindFirstChild("UH_GlassStroke")
    if not strokeObj then
        strokeObj = Core.New("UIStroke", {
            Name = "UH_GlassStroke",
            Thickness = 1,
            Transparency = enabled and 0.48 or 0.72,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = frame,
        })
        Core.New("UIGradient", {
            Name = "UH_GlassGrad",
            Rotation = 135,
            Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, themeCtrl.Colors.GlassStart),
                ColorSequenceKeypoint.new(1, themeCtrl.Colors.GlassEnd),
            }),
            Parent = strokeObj,
        })
    end

    local blurObj = frame:FindFirstChildOfClass("UIBlur")
    if enabled then
        if not blurObj then
            pcall(function()
                local b = Instance.new("UIBlur")
                b.Name = "UH_BackdropBlur"
                b.Color = themeCtrl.Colors.BlurColor
                b.Transparency = opts.BlurTransparency or 0.18
                local strengthEnum = Enum.UIBlurStrength and Enum.UIBlurStrength[blurStrengthName]
                if strengthEnum then b.Strength = strengthEnum end
                b.Enabled = true
                b.Parent = frame
                blurObj = b
            end)
        else
            pcall(function()
                blurObj.Enabled = true
                blurObj.Color = themeCtrl.Colors.BlurColor
                local strengthEnum = Enum.UIBlurStrength and Enum.UIBlurStrength[blurStrengthName]
                if strengthEnum then blurObj.Strength = strengthEnum end
            end)
        end
    elseif blurObj then
        pcall(function() blurObj.Enabled = false end)
    end

    local function syncGlass(_, colors)
        local grad = strokeObj:FindFirstChild("UH_GlassGrad")
        if grad then
            grad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, colors.GlassStart),
                ColorSequenceKeypoint.new(1, colors.GlassEnd),
            })
        end
        if blurObj then
            pcall(function() blurObj.Color = colors.BlurColor end)
        end
    end
    themeCtrl:OnChange(syncGlass)
    return strokeObj, blurObj
end

-- ============================================================================
-- 8. Icon Registry (Asset Icons + Crisp Procedural Vector Fallbacks)
-- ============================================================================

function Library:RegisterIcon(name, assetId)
    if type(name) == "string" and type(assetId) == "string" then
        self._icons[name:lower()] = assetId
    end
end

function Library:RegisterIcons(map)
    if type(map) == "table" then
        for k, v in pairs(map) do self:RegisterIcon(k, v) end
    end
end

local function bar(parent, x, y, w, h, rot, color, rad)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromScale(x, y)
    f.Size = UDim2.fromScale(w, h)
    f.Rotation = rot or 0
    f.BackgroundColor3 = color
    f.BorderSizePixel = 0
    f.Parent = parent
    if rad then Core.Corner(f, rad) end
    return f
end

local function ring(parent, x, y, w, h, thick, color)
    local f = Instance.new("Frame")
    f.AnchorPoint = Vector2.new(0.5, 0.5)
    f.Position = UDim2.fromScale(x, y)
    f.Size = UDim2.fromScale(w, h)
    f.BackgroundTransparency = 1
    f.Parent = parent
    Core.New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = f })
    Core.New("UIStroke", { Color = color, Thickness = thick or 1.4, Parent = f })
    return f
end

local VectorGlyphs = {
    ["x"] = function(p, c) bar(p, .5, .5, .86, .13, 45, c, 2); bar(p, .5, .5, .86, .13, -45, c, 2) end,
    ["minus"] = function(p, c) bar(p, .5, .5, .78, .13, 0, c, 2) end,
    ["check"] = function(p, c) bar(p, .31, .60, .36, .14, 45, c, 2); bar(p, .62, .48, .66, .14, -45, c, 2) end,
    ["chevron-down"] = function(p, c) bar(p, .35, .53, .44, .13, 40, c, 2); bar(p, .65, .53, .44, .13, -40, c, 2) end,
    ["chevron-right"] = function(p, c) bar(p, .53, .36, .42, .13, 45, c, 2); bar(p, .53, .64, .42, .13, -45, c, 2) end,
    ["search"] = function(p, c) ring(p, .42, .42, .62, .62, 1.5, c); bar(p, .77, .77, .38, .14, 45, c, 2) end,
    ["home"] = function(p, c) bar(p, .33, .30, .48, .13, -38, c, 2); bar(p, .67, .30, .48, .13, 38, c, 2); bar(p, .25, .64, .13, .46, 0, c, 2); bar(p, .75, .64, .13, .46, 0, c, 2); bar(p, .5, .83, .62, .12, 0, c, 2) end,
    ["sliders"] = function(p, c) bar(p, .5, .24, .82, .11, 0, c, 2); bar(p, .32, .24, .22, .22, 0, c, 8); bar(p, .5, .52, .82, .11, 0, c, 2); bar(p, .68, .52, .22, .22, 0, c, 8); bar(p, .5, .80, .82, .11, 0, c, 2); bar(p, .44, .80, .22, .22, 0, c, 8) end,
    ["layers"] = function(p, c) bar(p, .5, .28, .72, .14, 0, c, 2); bar(p, .5, .52, .82, .14, 0, c, 2); bar(p, .5, .76, .72, .14, 0, c, 2) end,
    ["settings"] = function(p, c) ring(p, .5, .5, .56, .56, 1.8, c); bar(p, .5, .14, .16, .18, 0, c, 1); bar(p, .5, .86, .16, .18, 0, c, 1); bar(p, .14, .5, .18, .16, 0, c, 1); bar(p, .86, .5, .18, .16, 0, c, 1) end,
    ["eye"] = function(p, c) ring(p, .5, .5, .88, .54, 1.5, c); bar(p, .5, .5, .28, .28, 0, c, 10) end,
    ["bell"] = function(p, c) ring(p, .5, .44, .60, .62, 1.5, c); bar(p, .5, .72, .80, .12, 0, c, 2); bar(p, .5, .86, .20, .12, 0, c, 4) end,
    ["info"] = function(p, c) ring(p, .5, .5, .84, .84, 1.5, c); bar(p, .5, .30, .14, .14, 0, c, 6); bar(p, .5, .60, .13, .34, 0, c, 2) end,
    ["user"] = function(p, c) ring(p, .5, .32, .38, .38, 1.5, c); ring(p, .5, .82, .68, .44, 1.5, c) end,
    ["shield"] = function(p, c) bar(p, .5, .18, .72, .13, 0, c, 2); bar(p, .20, .42, .13, .46, 0, c, 2); bar(p, .80, .42, .13, .46, 0, c, 2); bar(p, .36, .74, .42, .13, 35, c, 2); bar(p, .64, .74, .42, .13, -35, c, 2) end,
    ["zap"] = function(p, c) bar(p, .44, .34, .48, .15, -55, c, 2); bar(p, .50, .50, .48, .13, 0, c, 2); bar(p, .56, .66, .48, .15, -55, c, 2) end,
    ["lock"] = function(p, c) ring(p, .5, .32, .44, .42, 1.5, c); bar(p, .5, .64, .66, .44, 0, c, 3) end,
    ["palette"] = function(p, c) ring(p, .5, .5, .84, .84, 1.5, c); bar(p, .38, .36, .16, .16, 0, c, 6); bar(p, .62, .38, .16, .16, 0, c, 6); bar(p, .36, .62, .16, .16, 0, c, 6) end,
    ["folder"] = function(p, c) bar(p, .30, .26, .40, .14, 0, c, 2); bar(p, .5, .56, .84, .52, 0, c, 3) end,
    ["copy"] = function(p, c) bar(p, .40, .40, .50, .50, 0, c, 2); bar(p, .62, .62, .50, .50, 0, c, 2) end,
    ["trash"] = function(p, c) bar(p, .5, .24, .72, .12, 0, c, 2); bar(p, .5, .60, .54, .52, 0, c, 2) end,
    ["star"] = function(p, c) bar(p, .5, .5, .62, .62, 45, c, 2); bar(p, .5, .5, .62, .62, 0, c, 2) end,
    ["alert-triangle"] = function(p, c) bar(p, .32, .52, .72, .13, -60, c, 2); bar(p, .68, .52, .72, .13, 60, c, 2); bar(p, .5, .82, .78, .12, 0, c, 2); bar(p, .5, .52, .13, .28, 0, c, 2) end,
    ["refresh"] = function(p, c) ring(p, .5, .5, .74, .74, 1.5, c); bar(p, .78, .28, .24, .12, 35, c, 1) end,
    ["code"] = function(p, c) bar(p, .28, .44, .32, .12, -45, c, 1); bar(p, .28, .58, .32, .12, 45, c, 1); bar(p, .72, .44, .32, .12, 45, c, 1); bar(p, .72, .58, .32, .12, -45, c, 1) end,
}

function Core.CreateIcon(name, size, color, parent)
    local sz = size or 16
    local key = type(name) == "string" and name:lower():gsub("^lucide%-", "") or ""
    local assetId = Library._icons[key]
        or (type(name) == "string" and name:match("^rbxassetid://") and name)
        or nil

    if assetId then
        return Core.New("ImageLabel", {
            Size = UDim2.fromOffset(sz, sz),
            BackgroundTransparency = 1,
            Image = assetId,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
            Parent = parent,
        })
    end

    local holder = Core.New("Frame", {
        Size = UDim2.fromOffset(sz, sz),
        BackgroundTransparency = 1,
        Parent = parent,
    })
    local builder = VectorGlyphs[key]
    if builder then
        builder(holder, color)
    else
        ring(holder, 0.5, 0.5, 0.72, 0.72, 1.5, color)
    end
    return holder
end

function Core.RecolorIcon(iconObj, color)
    if not iconObj then return end
    if iconObj:IsA("ImageLabel") then
        iconObj.ImageColor3 = color
    else
        for _, d in ipairs(iconObj:GetDescendants()) do
            if d:IsA("Frame") and d.BackgroundTransparency < 1 then
                d.BackgroundColor3 = color
            elseif d:IsA("UIStroke") then
                d.Color = color
            end
        end
    end
end

-- ============================================================================
-- 9. Click Feedback (Zero-Child Flash), Text Measure, Clipboard & Config FS
-- ============================================================================

do
    local flashStates = setmetatable({}, { __mode = "k" })
    local hookedTargets = setmetatable({}, { __mode = "k" })
    local IN_INFO = TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local OUT_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function colorDist(a, b)
        return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B)
    end

    local function cancelFlash(target)
        local st = flashStates[target]
        if not st then return end
        st.cancelled = true
        st.gen += 1
        if st.tween then
            pcall(function() st.tween:Cancel() end)
            st.tween = nil
        end
        flashStates[target] = nil
    end

    function Core.Ripple(target, color, _inputPos, restColor)
        if typeof(target) ~= "Instance" or not target:IsA("GuiObject") or not target.Parent then
            return
        end

        if not hookedTargets[target] then
            hookedTargets[target] = true
            target.Destroying:Connect(function()
                cancelFlash(target)
            end)
        end

        local st = flashStates[target]
        local baseColor, baseTrans
        if st and not st.cancelled then
            baseColor = (typeof(restColor) == "Color3") and restColor or st.baseColor
            baseTrans = st.baseTrans
            st.baseColor = baseColor
            if st.tween then
                pcall(function() st.tween:Cancel() end)
                st.tween = nil
            end
            st.gen += 1
        else
            baseColor = (typeof(restColor) == "Color3") and restColor or target.BackgroundColor3
            baseTrans = target.BackgroundTransparency
            st = { baseColor = baseColor, baseTrans = baseTrans, gen = 1, cancelled = false }
            flashStates[target] = st
        end

        local myGen = st.gen
        local tint = (typeof(color) == "Color3") and color or Color3.new(1, 1, 1)
        local isGhost = baseTrans >= 0.95

        local goalIn, goalOut, peakColor, peakTrans
        if isGhost then
            peakColor = tint
            peakTrans = 0.86
            goalIn = { BackgroundColor3 = peakColor, BackgroundTransparency = peakTrans }
            goalOut = { BackgroundColor3 = baseColor, BackgroundTransparency = baseTrans }
        else
            peakColor = baseColor:Lerp(tint, 0.20)
            peakTrans = baseTrans
            goalIn = { BackgroundColor3 = peakColor }
            goalOut = { BackgroundColor3 = baseColor }
        end

        local inTween = TweenService:Create(target, IN_INFO, goalIn)
        st.tween = inTween
        inTween.Completed:Connect(function(playbackState)
            if playbackState ~= Enum.PlaybackState.Completed then return end
            if st.cancelled or st.gen ~= myGen or not target.Parent then return end

            if isGhost and math.abs(target.BackgroundTransparency - peakTrans) > 0.03 then
                flashStates[target] = nil
                return
            end
            if (not isGhost) and colorDist(target.BackgroundColor3, peakColor) > 0.03 then
                flashStates[target] = nil
                return
            end

            local outTween = TweenService:Create(target, OUT_INFO, goalOut)
            st.tween = outTween
            outTween.Completed:Connect(function(outState)
                if outState == Enum.PlaybackState.Completed and st.gen == myGen then
                    flashStates[target] = nil
                end
            end)
            outTween:Play()
        end)
        inTween:Play()
    end
end

function Core.MeasureText(text, fontObj, textSize, maxWidth)
    local params = Instance.new("GetTextBoundsParams")
    params.Text = text
    params.Font = fontObj or Core.Fonts.Regular
    params.Size = textSize or 13
    params.Width = maxWidth or 1000
    local ok, sz = pcall(function() return TextService:GetTextBoundsAsync(params) end)
    return ok and sz or Vector2.new(#text * (textSize or 13) * 0.5, (textSize or 13) + 4)
end

function Core.SafeCopy(text)
    local ok = pcall(function()
        local env = (type(getfenv) == "function" and getfenv(0)) or _G
        local fn = env.setclipboard or env.toclipboard or _G.setclipboard
        if type(fn) == "function" then fn(tostring(text)) else error("unavailable") end
    end)
    return ok
end

function Core.GetGuiParent()
    local parent = nil
    pcall(function()
        local env = (type(getfenv) == "function" and getfenv(0)) or _G
        if type(env.gethui) == "function" then parent = env.gethui() end
    end)
    if not parent then
        local ok, cg = pcall(function() return game:GetService("CoreGui") end)
        if ok and cg then
            local probe = pcall(function() local f = Instance.new("Folder"); f.Parent = cg; f:Destroy() end)
            if probe then parent = cg end
        end
    end
    return parent or LocalPlayer:WaitForChild("PlayerGui")
end

-- Safe optional JSON config filesystem wrapper
Core.FS = {}

local function getFS()
    local env = (type(getfenv) == "function" and getfenv(0)) or _G
    return env.writefile, env.readfile, env.isfile, env.delfile, env.listfiles, env.isfolder, env.makefolder
end

function Core.FS.Sanitize(name)
    local clean = tostring(name or "default"):gsub("[^%w%-%_]", "_")
    return (clean ~= "" and clean) or "default"
end

function Core.FS.EnsureFolder(folder)
    local _, _, _, _, _, isfolder, makefolder = getFS()
    if type(isfolder) ~= "function" or type(makefolder) ~= "function" then return false end
    pcall(function()
        if not isfolder(folder) then makefolder(folder) end
    end)
    return true
end

function Core.FS.Write(folder, name, dataTable)
    local writefile = getFS()
    if type(writefile) ~= "function" then return false end
    Core.FS.EnsureFolder(folder)
    local path = folder .. "/" .. Core.FS.Sanitize(name) .. ".json"
    local ok = pcall(function()
        writefile(path, HttpService:JSONEncode(dataTable))
    end)
    return ok, path
end

function Core.FS.Read(folder, name)
    local _, readfile, isfile = getFS()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
    local path = folder .. "/" .. Core.FS.Sanitize(name) .. ".json"
    local ok, data = pcall(function()
        if not isfile(path) then return nil end
        return HttpService:JSONDecode(readfile(path))
    end)
    return (ok and type(data) == "table") and data or nil
end

function Core.FS.Delete(folder, name)
    local _, _, isfile, delfile = getFS()
    if type(delfile) ~= "function" or type(isfile) ~= "function" then return false end
    local path = folder .. "/" .. Core.FS.Sanitize(name) .. ".json"
    local ok = pcall(function()
        if isfile(path) then delfile(path) end
    end)
    return ok
end

function Core.FS.List(folder)
    local _, _, _, _, listfiles, isfolder = getFS()
    if type(listfiles) ~= "function" or type(isfolder) ~= "function" then return {} end
    local results = {}
    pcall(function()
        if not isfolder(folder) then return end
        for _, fullPath in ipairs(listfiles(folder)) do
            local fname = fullPath:match("([^/\\]+)%.json$")
            if fname then table.insert(results, fname) end
        end
    end)
    table.sort(results)
    return results
end
-- END OF CHUNK 1 / 4
-- ============================================================================
-- ModernUI Library v2.1.0 | CHUNK 2 OF 4: Window, Sidebar, Search & Sections
-- Paste directly after Chunk 1.
-- ============================================================================

-- Helper: safely attach Chunk 3 control builders at runtime
function Core.AttachControls(container, window)
    if type(Library._AttachControls) == "function" then
        Library._AttachControls(container, window)
    end
end

-- Helper: compute cumulative UIScale affecting a GuiObject
local function getEffectiveScale(inst)
    local s = 1
    local cur = inst
    while cur do
        if cur:IsA("GuiBase2d") then
            local uiScale = cur:FindFirstChildOfClass("UIScale")
            if uiScale then
                s *= uiScale.Scale
            end
        end
        if cur:IsA("LayerCollector") then break end
        cur = cur.Parent
    end
    return (s > 0.001) and s or 1
end

-- Helper: strip RichText tags (e.g. <font color="...">) for plain-text labels
local function stripRichText(s)
    return (tostring(s or ""):gsub("<[^>]+>", ""))
end

-- ============================================================================
-- 10. Window Factory
-- ============================================================================

function Library:CreateWindow(cfg)
    cfg = type(cfg) == "table" and cfg or {}

    local winName = tostring(cfg.Name or "ModernUIWindow")
    if cfg.PreventMultiple ~= false and self._windows[winName] then
        local existing = self._windows[winName]
        if existing._screenGui and existing._screenGui.Parent then
            existing:SetVisible(true)
            return nil
        else
            self._windows[winName] = nil
        end
    end

    local maid = Maid.new()
    local themeCtrl = Core.CreateThemeController(cfg.Theme or "Obsidian")
    local minSize = typeof(cfg.MinSize) == "Vector2" and cfg.MinSize or Vector2.new(380, 280)
    local maxSize = typeof(cfg.MaxSize) == "Vector2" and cfg.MaxSize or Vector2.new(980, 760)
    local initSize = typeof(cfg.Size) == "UDim2" and cfg.Size or UDim2.new(0, 560, 0, 420)
    local sideBarWidth = tonumber(cfg.SideBarWidth) or 140
    local initTrans = math.clamp(tonumber(cfg.Transparency) or 0.08, 0, 0.5)
    local glassEnabled = cfg.Glass ~= false
    local blurStrength = type(cfg.BlurStrength) == "string" and cfg.BlurStrength or "Medium"

    local Window = {
        Name            = winName,
        _maid           = maid,
        _theme          = themeCtrl,
        _minSize        = minSize,
        _maxSize        = maxSize,
        _sideBarWidth   = sideBarWidth,
        _transparency   = initTrans,
        _glassEnabled   = glassEnabled,
        _blurStrength   = blurStrength,
        _toggleKey      = cfg.ToggleKeybind or Enum.KeyCode.RightShift,
        _showOpenBtn    = cfg.ShowOpenButton ~= false,
        _hideSearch     = cfg.HideSearchBar == true,
        _configFolder   = type(cfg.FolderName) == "string" and cfg.FolderName or "ModernUIConfigs",
        _autoSave       = cfg.AutoSave == true,
        _config         = {},
        _flagSetters    = {},
        _tabs           = {},
        _tabOrder       = {},
        _activeTab      = nil,
        _visible        = true,
        _visGen         = 0,
        _searchQuery    = "",
        _searchGen      = 0,
        _saveGen        = 0,
        _activePopup    = nil,
        _destroyed      = false,
        _onThemeCbs     = {},
    }

    -- Auto-load default profile before controls register so defaults resolve cleanly
    if cfg.AutoLoad then
        local loaded = Core.FS.Read(Window._configFolder, "default")
        if type(loaded) == "table" then
            Window._config = loaded
        end
    end

    -- Root ScreenGui (no CanvasGroup wrapper around UIBlur window!)
    local guiParent = Core.GetGuiParent()
    local screenGui = Core.New("ScreenGui", {
        Name = "ModernUI_" .. Core.FS.Sanitize(winName),
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        DisplayOrder = 100,
        Parent = guiParent,
    })
    Window._screenGui = screenGui
    maid:Add(screenGui)

    -- High-layer overlays (Popups, Dialogs, Toasts, Tooltips)
    local overlayRoot = Core.New("Frame", {
        Name = "OverlayRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 60,
        Parent = screenGui,
    })
    local modalRoot = Core.New("Frame", {
        Name = "ModalRoot",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        ZIndex = 80,
        Parent = screenGui,
    })
    local toastRoot = Core.New("Frame", {
        Name = "ToastRoot",
        AnchorPoint = Vector2.new(1, 1),
        Position = UDim2.new(1, -18, 1, -18),
        Size = UDim2.new(0, 290, 1, -36),
        BackgroundTransparency = 1,
        ZIndex = 90,
        Parent = screenGui,
    })
    Core.New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        Padding = UDim.new(0, 8),
        Parent = toastRoot,
    })

    Window._overlayRoot = overlayRoot
    Window._modalRoot = modalRoot
    Window._toastRoot = toastRoot

    -- ========================================================================
    -- Popup Management (Click-Outside Dismissal for Dropdowns / ColorPickers)
    -- ========================================================================

    function Window:_ClosePopup()
        if self._activePopup then
            local closer = self._activePopup
            self._activePopup = nil
            pcall(closer)
        end
    end

    function Window:_SetPopup(closeFn)
        if self._activePopup and self._activePopup ~= closeFn then
            self:_ClosePopup()
        end
        self._activePopup = closeFn
    end

    -- ========================================================================
    -- Viewport-Clamped Floating Tooltip Host
    -- ========================================================================

    local tooltipFrame = Core.New("Frame", {
        Name = "TooltipHost",
        Size = UDim2.fromOffset(120, 28),
        BackgroundTransparency = 0.04,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 120,
        Parent = screenGui,
    })
    themeCtrl:Bind(tooltipFrame, "BackgroundColor3", "Elevated")
    Core.Corner(tooltipFrame, 7)
    local ttStroke = Core.Stroke(tooltipFrame, themeCtrl.Colors.Stroke, 1, 0.35)
    themeCtrl:Bind(ttStroke, "Color", "Stroke")
    Core.Pad(tooltipFrame, 5, 5, 9, 9)

    local tooltipLabel = Core.New("TextLabel", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 121,
        Parent = tooltipFrame,
    })
    Core.ApplyFont(tooltipLabel, "Regular", 12, themeCtrl.Colors.Text)
    themeCtrl:Bind(tooltipLabel, "TextColor3", "Text")

    local tooltipScale = Core.New("UIScale", { Scale = 0.94, Parent = tooltipFrame })
    local ttGen = 0

    local function hideTooltip()
        ttGen += 1
        tooltipFrame.Visible = false
    end

    local function showTooltip(text, anchorObj)
        if not text or text == "" or not Window._visible then return end
        local resolved = Core.Loc(text)
        local sz = Core.MeasureText(resolved, Core.Fonts.Regular, 12, 240)
        local w = math.ceil(sz.X) + 18
        local h = math.ceil(sz.Y) + 10
        tooltipFrame.Size = UDim2.fromOffset(w, h)
        tooltipLabel.Text = resolved

        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local mousePos = UserInputService:GetMouseLocation()
        local px = mousePos.X + 14
        local py = mousePos.Y + 18
        if anchorObj and UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
            local ap, as = anchorObj.AbsolutePosition, anchorObj.AbsoluteSize
            px = ap.X + as.X * 0.5 - w * 0.5
            py = ap.Y - h - 8
        end
        px = math.clamp(px, 8, math.max(8, vp.X - w - 8))
        py = math.clamp(py, 8, math.max(8, vp.Y - h - 8))
        tooltipFrame.Position = UDim2.fromOffset(px, py)
        tooltipScale.Scale = 0.94
        tooltipFrame.Visible = true
        Core.Tween(tooltipScale, "Instant", { Scale = 1 })
    end

    function Window:_BindTooltip(targetGui, text)
        if not targetGui or not text or text == "" then return end
        maid:Add(targetGui.MouseEnter:Connect(function()
            ttGen += 1
            local myGen = ttGen
            task.delay(0.36, function()
                if myGen == ttGen and targetGui.Parent then
                    showTooltip(text, targetGui)
                end
            end)
        end))
        maid:Add(targetGui.MouseLeave:Connect(hideTooltip))
        maid:Add(targetGui.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                hideTooltip()
            end
        end))
    end
    Window._HideTooltip = hideTooltip

    -- ========================================================================
    -- Main Window Frame (Direct ScreenGui Child -> UIBlur Compatible!)
    -- ========================================================================

    local startW = math.clamp(initSize.X.Offset, minSize.X, maxSize.X)
    local startH = math.clamp(initSize.Y.Offset, minSize.Y, maxSize.Y)

    local main = Core.New("Frame", {
        Name = "MainFrame",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(startW, startH),
        BackgroundTransparency = initTrans,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 10,
        Parent = screenGui,
    })
    themeCtrl:Bind(main, "BackgroundColor3", "Background")
    Core.Corner(main, 12)
    local mainScale = Core.New("UIScale", { Scale = 0.92, Parent = main })
    local glassStroke, blurObj = Core.ApplyGlass(main, themeCtrl, {
        Glass = glassEnabled,
        BlurStrength = blurStrength,
        BlurTransparency = tonumber(cfg.BlurTransparency) or 0.18,
    })

    Window._main = main
    Window._mainScale = mainScale
    Window._glassStroke = glassStroke
    Window._blurObj = blurObj

    -- ========================================================================
    -- Header Bar (Title, Subtitle, Dynamic Tags, FPS/Ping Pill, Buttons)
    -- ========================================================================

    local header = Core.New("Frame", {
        Name = "Header",
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 0.16,
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = main,
    })
    themeCtrl:Bind(header, "BackgroundColor3", "Surface")
    Core.Corner(header, 12)
    -- Square off bottom corners of header
    local headerSq = Core.New("Frame", {
        Position = UDim2.new(0, 0, 1, -12),
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundTransparency = 0.16,
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = header,
    })
    themeCtrl:Bind(headerSq, "BackgroundColor3", "Surface")

    local headerDiv = Core.New("Frame", {
        Position = UDim2.new(0, 0, 1, -1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 13,
        Parent = header,
    })
    themeCtrl:Bind(headerDiv, "BackgroundColor3", "StrokeSoft")

    local titleStack = Core.New("Frame", {
        Position = UDim2.fromOffset(14, 6),
        Size = UDim2.new(0.55, 0, 1, -12),
        BackgroundTransparency = 1,
        ZIndex = 13,
        Parent = header,
    })
    local titleRow = Core.New("Frame", {
        Size = UDim2.new(1, 0, 0, 19),
        BackgroundTransparency = 1,
        ZIndex = 13,
        Parent = titleStack,
    })
    Core.New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
        Parent = titleRow,
    })

    local titleLabel = Core.New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 19),
        BackgroundTransparency = 1,
        RichText = true,
        Text = Core.Loc(cfg.Title or "Modern UI"),
        TextXAlignment = Enum.TextXAlignment.Left,
        LayoutOrder = 1,
        ZIndex = 13,
        Parent = titleRow,
    })
    Core.ApplyFont(titleLabel, "Bold", 15, themeCtrl.Colors.Text)
    themeCtrl:Bind(titleLabel, "TextColor3", "Text")

    local headerTagsHolder = Core.New("Frame", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 18),
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        ZIndex = 13,
        Parent = titleRow,
    })
    Core.New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 5),
        Parent = headerTagsHolder,
    })

    local subtitleLabel = Core.New("TextLabel", {
        Position = UDim2.fromOffset(0, 19),
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 1,
        Text = Core.Loc(cfg.Subtitle or ""),
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Visible = (cfg.Subtitle ~= nil and cfg.Subtitle ~= ""),
        ZIndex = 13,
        Parent = titleStack,
    })
    Core.ApplyFont(subtitleLabel, "Regular", 11, themeCtrl.Colors.SubText)
    themeCtrl:Bind(subtitleLabel, "TextColor3", "SubText")

    -- Right Header Cluster (FPS/Ping + Minimize/Close)
    local rightHeader = Core.New("Frame", {
        AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, -10, 0.5, 0),
        Size = UDim2.new(0, 220, 0, 28),
        BackgroundTransparency = 1,
        ZIndex = 13,
        Parent = header,
    })
    Core.New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = rightHeader,
    })

    if cfg.ShowFPSandPing ~= false then
        local statsPill = Core.New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 22),
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = rightHeader,
        })
        themeCtrl:Bind(statsPill, "BackgroundColor3", "Card")
        Core.Corner(statsPill, 6)
        local spStroke = Core.Stroke(statsPill, themeCtrl.Colors.StrokeSoft, 1, 0.4)
        themeCtrl:Bind(spStroke, "Color", "StrokeSoft")
        Core.Pad(statsPill, 0, 0, 8, 8)

        local statsLbl = Core.New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1,
            Text = "60 FPS | 0 ms",
            ZIndex = 14,
            Parent = statsPill,
        })
        Core.ApplyFont(statsLbl, "Medium", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(statsLbl, "TextColor3", "SubText")

        local frames, lastTick = 0, os.clock()
        maid:Add(RunService.RenderStepped:Connect(function()
            if Window._destroyed or not Window._visible then return end
            frames += 1
            local now = os.clock()
            if now - lastTick >= 0.75 then
                local fps = math.floor(frames / (now - lastTick) + 0.5)
                frames = 0
                lastTick = now
                local ping = 0
                pcall(function()
                    ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                end)
                statsLbl.Text = ("%d FPS  •  %d ms"):format(fps, ping)
            end
        end))
    end

    local lastHeaderBtnDown = 0
    local cancelMainDrag = function() end

    local function makeHeaderIconBtn(iconName, order, tip, onClick)
        local b = Core.New("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            LayoutOrder = order,
            ZIndex = 14,
            Parent = rightHeader,
        })
        Core.Corner(b, 7)
        themeCtrl:Bind(b, "BackgroundColor3", "CardHover")
        local ic = Core.CreateIcon(iconName, 13, themeCtrl.Colors.SubText, b)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.fromScale(0.5, 0.5)
        ic.ZIndex = 15
        themeCtrl:OnChange(function(_, c) Core.RecolorIcon(ic, c.SubText) end)

        maid:Add(b.MouseEnter:Connect(function()
            Core.Tween(b, "Fast", { BackgroundTransparency = 0.25 })
            Core.RecolorIcon(ic, themeCtrl.Colors.Text)
        end))
        maid:Add(b.MouseLeave:Connect(function()
            Core.Tween(b, "Fast", { BackgroundTransparency = 1 })
            Core.RecolorIcon(ic, themeCtrl.Colors.SubText)
        end))
        maid:Add(b.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                lastHeaderBtnDown = os.clock()
                cancelMainDrag()
            end
        end))
        maid:Add(b.MouseButton1Click:Connect(function()
            Core.Ripple(b, themeCtrl.Colors.Text)
            onClick()
        end))
        Window:_BindTooltip(b, tip)
        return b
    end

    makeHeaderIconBtn("minus", 2, "Hide UI", function() Window:SetVisible(false) end)
    makeHeaderIconBtn("x", 3, "Hide UI (Press " .. tostring(Window._toggleKey.Name) .. " to reopen)", function()
        Window:SetVisible(false)
    end)

    -- ========================================================================
    -- Body Split: Sidebar + Content Pane
    -- ========================================================================

    local body = Core.New("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, 46),
        Size = UDim2.new(1, 0, 1, -46),
        BackgroundTransparency = 1,
        ZIndex = 11,
        Parent = main,
    })

    local sidebar = Core.New("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, sideBarWidth, 1, 0),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = body,
    })
    themeCtrl:Bind(sidebar, "BackgroundColor3", "Sidebar")
    Core.Corner(sidebar, 12)
    -- Square top-left / top-right / bottom-right corners on sidebar
    local sbTopSq = Core.New("Frame", {
        Size = UDim2.new(1, 0, 0, 14),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = sidebar,
    })
    themeCtrl:Bind(sbTopSq, "BackgroundColor3", "Sidebar")
    local sbRightSq = Core.New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 14, 1, 0),
        BackgroundTransparency = 0.2,
        BorderSizePixel = 0,
        ZIndex = 11,
        Parent = sidebar,
    })
    themeCtrl:Bind(sbRightSq, "BackgroundColor3", "Sidebar")

    local sbSep = Core.New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.fromScale(1, 0),
        Size = UDim2.new(0, 1, 1, 0),
        BackgroundTransparency = 0.45,
        BorderSizePixel = 0,
        ZIndex = 12,
        Parent = sidebar,
    })
    themeCtrl:Bind(sbSep, "BackgroundColor3", "StrokeSoft")

    local userFooterH = (cfg.ShowUser ~= false) and 50 or 0

    local tabScroll = Core.New("ScrollingFrame", {
        Name = "TabScroll",
        Position = UDim2.fromOffset(0, 6),
        Size = UDim2.new(1, 0, 1, -(userFooterH + 10)),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 2,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        ZIndex = 12,
        Parent = sidebar,
    })
    themeCtrl:Bind(tabScroll, "ScrollBarImageColor3", "Stroke")

    local tabListHolder = Core.New("Frame", {
        Size = UDim2.new(1, 0, 0, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        ZIndex = 12,
        Parent = tabScroll,
    })
    Core.Pad(tabListHolder, 4, 4, 8, 8)
    Core.New("UIListLayout", {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 3),
        Parent = tabListHolder,
    })

    -- Spring-driven vertical active indicator gliding inside tabScroll
    local tabIndicator = Core.New("Frame", {
        Name = "ActiveTabIndicator",
        Position = UDim2.fromOffset(4, 8),
        Size = UDim2.fromOffset(3, 20),
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 15,
        Parent = tabScroll,
    })
    Core.Corner(tabIndicator, 3)
    themeCtrl:Bind(tabIndicator, "BackgroundColor3", "Accent")

    local indY = Core.Spring.new(8, 320, 28, function(v)
        tabIndicator.Position = UDim2.fromOffset(4, v)
    end)
    local indH = Core.Spring.new(20, 320, 28, function(v)
        tabIndicator.Size = UDim2.fromOffset(3, math.max(6, v))
    end)
    maid:Add(indY)
    maid:Add(indH)

    local function syncIndicatorToTab(tab, instant, retried)
        if not tab or not tab._navBtn then return end
        local btn = tab._navBtn
        task.defer(function()
            if Window._destroyed or not btn.Parent or not tabScroll.Parent then return end
            if btn.AbsoluteSize.Y <= 0 then
                if not retried then
                    local conn
                    conn = RunService.Heartbeat:Connect(function()
                        conn:Disconnect()
                        if not Window._destroyed and Window._activeTab == tab then
                            syncIndicatorToTab(tab, instant, true)
                        end
                    end)
                end
                return
            end
            local scale = getEffectiveScale(tabScroll)
            local relY = ((btn.AbsolutePosition.Y - tabScroll.AbsolutePosition.Y) / scale) + tabScroll.CanvasPosition.Y + 6
            local relH = math.max(14, (btn.AbsoluteSize.Y / scale) - 12)
            tabIndicator.Visible = true
            if instant then
                indY:Snap(relY)
                indH:Snap(relH)
            else
                indY:SetTarget(relY)
                indH:SetTarget(relH)
            end
        end)
    end

    -- Sidebar User Profile Footer
    if cfg.ShowUser ~= false then
        local uCard = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 8, 1, -8),
            Size = UDim2.new(1, -16, 0, 38),
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            ZIndex = 12,
            Parent = sidebar,
        })
        themeCtrl:Bind(uCard, "BackgroundColor3", "Card")
        Core.Corner(uCard, 8)

        local avatar = Core.New("ImageLabel", {
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.fromOffset(26, 26),
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = uCard,
        })
        themeCtrl:Bind(avatar, "BackgroundColor3", "Elevated")
        Core.New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = avatar })

        local isAnon = cfg.Anonymous == true
        local dispName = isAnon and "Anonymous" or (LocalPlayer and LocalPlayer.DisplayName or "User")
        local subHandle = isAnon and "Hidden" or ("@" .. (LocalPlayer and LocalPlayer.Name or "player"))

        local uName = Core.New("TextLabel", {
            Position = UDim2.fromOffset(38, 5),
            Size = UDim2.new(1, -42, 0, 15),
            BackgroundTransparency = 1,
            Text = dispName,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = uCard,
        })
        Core.ApplyFont(uName, "Bold", 11, themeCtrl.Colors.Text)
        themeCtrl:Bind(uName, "TextColor3", "Text")

        local uSub = Core.New("TextLabel", {
            Position = UDim2.fromOffset(38, 19),
            Size = UDim2.new(1, -42, 0, 13),
            BackgroundTransparency = 1,
            Text = subHandle,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = uCard,
        })
        Core.ApplyFont(uSub, "Regular", 10, themeCtrl.Colors.Muted)
        themeCtrl:Bind(uSub, "TextColor3", "Muted")

        if not isAnon and LocalPlayer then
            task.spawn(function()
                local ok, img = pcall(function()
                    return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                end)
                if ok and img and avatar.Parent then
                    avatar.Image = img
                end
            end)
        end
    end

    -- Content Area (Search Bar + Active Tab ScrollingFrames)
    local contentPane = Core.New("Frame", {
        Name = "ContentPane",
        Position = UDim2.fromOffset(sideBarWidth, 0),
        Size = UDim2.new(1, -sideBarWidth, 1, 0),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 11,
        Parent = body,
    })

    local searchAreaH = Window._hideSearch and 0 or 40

    local function applySearchFilter(rawQuery)
        local q = tostring(rawQuery or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
        Window._searchQuery = q
        local active = Window._activeTab
        if not active then return end

        local sectionHits = {}
        for _, item in ipairs(active._items) do
            local matches = (q == "") or (item.searchText:find(q, 1, true) ~= nil)
            local show = item.manualVisible and matches
            if item.frame and item.frame.Parent then
                item.frame.Visible = show
            end
            if item.section and matches and item.manualVisible then
                sectionHits[item.section] = (sectionHits[item.section] or 0) + 1
            end
        end

        for _, sec in ipairs(active._sections) do
            if q == "" then
                if sec.frame and sec.frame.Parent then
                    sec.frame.Visible = sec._manualVisible
                end
                if sec._preSearchCollapsed ~= nil then
                    sec:_SetCollapsedInternal(sec._preSearchCollapsed)
                    sec._preSearchCollapsed = nil
                end
            else
                local headerMatch = sec._searchName:find(q, 1, true) ~= nil
                local hasChildHit = (sectionHits[sec] or 0) > 0
                if sec.frame and sec.frame.Parent then
                    sec.frame.Visible = sec._manualVisible and (headerMatch or hasChildHit)
                end
                if hasChildHit and sec._collapsible then
                    if sec._preSearchCollapsed == nil then
                        sec._preSearchCollapsed = sec._collapsed
                    end
                    if sec._collapsed then sec:_SetCollapsedInternal(false) end
                end
            end
        end
    end

    if not Window._hideSearch then
        local searchBar = Core.New("Frame", {
            Name = "SearchBar",
            Position = UDim2.fromOffset(10, 8),
            Size = UDim2.new(1, -20, 0, 28),
            BackgroundTransparency = 0.14,
            BorderSizePixel = 0,
            ZIndex = 12,
            Parent = contentPane,
        })
        themeCtrl:Bind(searchBar, "BackgroundColor3", "InputBg")
        Core.Corner(searchBar, 8)
        local sStroke = Core.Stroke(searchBar, themeCtrl.Colors.StrokeSoft, 1, 0.35)
        themeCtrl:Bind(sStroke, "Color", "StrokeSoft")

        local sIcon = Core.CreateIcon("search", 13, themeCtrl.Colors.Muted, searchBar)
        sIcon.AnchorPoint = Vector2.new(0, 0.5)
        sIcon.Position = UDim2.new(0, 9, 0.5, 0)
        sIcon.ZIndex = 13
        themeCtrl:OnChange(function(_, c) Core.RecolorIcon(sIcon, c.Muted) end)

        local searchBox = Core.New("TextBox", {
            Position = UDim2.fromOffset(28, 0),
            Size = UDim2.new(1, -54, 1, 0),
            BackgroundTransparency = 1,
            Text = "",
            PlaceholderText = Core.Loc("Search controls in active tab..."),
            ClearTextOnFocus = false,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
            Parent = searchBar,
        })
        Core.ApplyFont(searchBox, "Regular", 12, themeCtrl.Colors.Text)
        searchBox.PlaceholderColor3 = themeCtrl.Colors.Muted
        themeCtrl:Bind(searchBox, "TextColor3", "Text")
        themeCtrl:Bind(searchBox, "PlaceholderColor3", "Muted")

        local clearBtn = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -5, 0.5, 0),
            Size = UDim2.fromOffset(20, 20),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Visible = false,
            ZIndex = 14,
            Parent = searchBar,
        })
        local clearIc = Core.CreateIcon("x", 11, themeCtrl.Colors.Muted, clearBtn)
        clearIc.AnchorPoint = Vector2.new(0.5, 0.5)
        clearIc.Position = UDim2.fromScale(0.5, 0.5)
        themeCtrl:OnChange(function(_, c) Core.RecolorIcon(clearIc, c.Muted) end)

        maid:Add(searchBox.Focused:Connect(function()
            Core.Tween(sStroke, "Fast", { Color = themeCtrl.Colors.Accent, Transparency = 0.05 })
        end))
        maid:Add(searchBox.FocusLost:Connect(function()
            Core.Tween(sStroke, "Fast", { Color = themeCtrl.Colors.StrokeSoft, Transparency = 0.35 })
        end))
        maid:Add(searchBox:GetPropertyChangedSignal("Text"):Connect(function()
            clearBtn.Visible = searchBox.Text ~= ""
            Window._searchGen += 1
            local myGen = Window._searchGen
            local txt = searchBox.Text
            task.delay(0.08, function()
                if myGen == Window._searchGen then
                    applySearchFilter(txt)
                end
            end)
        end))
        maid:Add(clearBtn.MouseButton1Click:Connect(function()
            searchBox.Text = ""
            applySearchFilter("")
        end))
        Window._searchBox = searchBox
    end

    local tabPagesHost = Core.New("Frame", {
        Name = "TabPages",
        Position = UDim2.fromOffset(0, searchAreaH),
        Size = UDim2.new(1, 0, 1, -searchAreaH),
        BackgroundTransparency = 1,
        ZIndex = 11,
        Parent = contentPane,
    })

    -- ========================================================================
    -- Draggable OpenButton Pill (When Window Is Hidden)
    -- ========================================================================

    local openBtnCfg = type(cfg.OpenButton) == "table" and cfg.OpenButton or {}
    local openBtnHasCustomTitle = (openBtnCfg.Title ~= nil and openBtnCfg.Title ~= "")
    local rawOpenTitle = openBtnHasCustomTitle and openBtnCfg.Title or (cfg.Title or "Open UI")

    local openPill = Core.New("TextButton", {
        Name = "OpenButtonPill",
        Position = UDim2.fromOffset(24, 90),
        Size = UDim2.fromOffset(0, 34),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundTransparency = 0.08,
        Text = "",
        AutoButtonColor = false,
        Visible = false,
        ZIndex = 95,
        Parent = screenGui,
    })
    themeCtrl:Bind(openPill, "BackgroundColor3", "Surface")
    Core.Corner(openPill, 17)
    Core.ApplyGlass(openPill, themeCtrl, { Glass = glassEnabled, BlurStrength = "Light" })
    Core.Pad(openPill, 0, 0, 12, 14)
    local pillScale = Core.New("UIScale", { Scale = 0.85, Parent = openPill })

    Core.New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 7),
        Parent = openPill,
    })
    local pIcon = Core.CreateIcon(openBtnCfg.Icon or "layers", 15, themeCtrl.Colors.Accent, openPill)
    themeCtrl:OnChange(function(_, c) Core.RecolorIcon(pIcon, c.Accent) end)
    local pLabel = Core.New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.X,
        Size = UDim2.fromOffset(0, 20),
        BackgroundTransparency = 1,
        RichText = false,
        Text = stripRichText(Core.Loc(rawOpenTitle)),
        ZIndex = 96,
        Parent = openPill,
    })
    Core.ApplyFont(pLabel, "Bold", 12, themeCtrl.Colors.Text)
    themeCtrl:Bind(pLabel, "TextColor3", "Text")

    do
        local dragging, moved, dragInput = false, false, nil
        local dragStart, startAbsPos = Vector2.zero, Vector2.zero

        maid:Add(openPill.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                moved = false
                dragInput = inp
                dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
                startAbsPos = openPill.AbsolutePosition
            end
        end))
        maid:Add(UserInputService.InputChanged:Connect(function(inp)
            if not dragging then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp == dragInput then
                local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
                if delta.Magnitude > 5 then moved = true end
                local pAbs = screenGui.AbsolutePosition
                local pSize = screenGui.AbsoluteSize
                if pSize.X <= 0 or pSize.Y <= 0 then
                    local cam = workspace.CurrentCamera
                    pSize = cam and cam.ViewportSize or Vector2.new(1280, 720)
                end
                local pScale = getEffectiveScale(screenGui)
                local pillSize = openPill.AbsoluteSize
                local nx = math.clamp(startAbsPos.X + delta.X, pAbs.X, math.max(pAbs.X, pAbs.X + pSize.X - pillSize.X))
                local ny = math.clamp(startAbsPos.Y + delta.Y, pAbs.Y, math.max(pAbs.Y, pAbs.Y + pSize.Y - pillSize.Y))
                local anchorOff = pillSize * openPill.AnchorPoint
                openPill.Position = UDim2.fromOffset(
                    (nx + anchorOff.X - pAbs.X) / pScale,
                    (ny + anchorOff.Y - pAbs.Y) / pScale
                )
            end
        end))
        maid:Add(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp == dragInput then
                if dragging and not moved then
                    Window:SetVisible(true)
                end
                dragging = false
                dragInput = nil
            end
        end))
        maid:Add(UserInputService.WindowFocusReleased:Connect(function()
            dragging = false
            dragInput = nil
        end))
    end

    -- ========================================================================
    -- Window Dragging (Header) & Bottom-Right Resize Grip
    -- ========================================================================

    if cfg.UIDraggable ~= false then
        local dragging, dragInput = false, nil
        local dragStart, startAbsPos = Vector2.zero, Vector2.zero

        cancelMainDrag = function()
            dragging = false
            dragInput = nil
        end

        maid:Add(header.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if os.clock() - lastHeaderBtnDown < 0.05 then return end
                dragging = true
                dragInput = inp
                dragStart = Vector2.new(inp.Position.X, inp.Position.Y)
                startAbsPos = main.AbsolutePosition
                Window:_ClosePopup()
            end
        end))
        maid:Add(UserInputService.InputChanged:Connect(function(inp)
            if not dragging then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp == dragInput then
                local delta = Vector2.new(inp.Position.X, inp.Position.Y) - dragStart
                local pAbs = screenGui.AbsolutePosition
                local pSize = screenGui.AbsoluteSize
                if pSize.X <= 0 or pSize.Y <= 0 then
                    local cam = workspace.CurrentCamera
                    pSize = cam and cam.ViewportSize or Vector2.new(1280, 720)
                end
                local pScale = getEffectiveScale(screenGui)
                local winSize = main.AbsoluteSize
                local anchorOff = winSize * main.AnchorPoint

                local nx = math.clamp(startAbsPos.X + delta.X, pAbs.X - winSize.X + 72, pAbs.X + pSize.X - 72)
                local ny = math.clamp(startAbsPos.Y + delta.Y, pAbs.Y, pAbs.Y + pSize.Y - 40)

                main.Position = UDim2.fromOffset(
                    (nx + anchorOff.X - pAbs.X) / pScale,
                    (ny + anchorOff.Y - pAbs.Y) / pScale
                )
            end
        end))
        maid:Add(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp == dragInput then
                dragging = false
                dragInput = nil
            end
        end))
        maid:Add(UserInputService.WindowFocusReleased:Connect(cancelMainDrag))
    end

    if cfg.Resizable ~= false then
        local grip = Core.New("TextButton", {
            Name = "ResizeGrip",
            AnchorPoint = Vector2.new(1, 1),
            Position = UDim2.new(1, -2, 1, -2),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 20,
            Parent = main,
        })
        -- Subtle diagonal grip dots
        for _, pt in ipairs({ { 12, 12 }, { 12, 7 }, { 7, 12 } }) do
            local d = Core.New("Frame", {
                Position = UDim2.fromOffset(pt[1], pt[2]),
                Size = UDim2.fromOffset(3, 3),
                BackgroundTransparency = 0.35,
                BorderSizePixel = 0,
                ZIndex = 21,
                Parent = grip,
            })
            Core.New("UICorner", { CornerRadius = UDim.new(1, 0), Parent = d })
            themeCtrl:Bind(d, "BackgroundColor3", "Muted")
        end

        local resizing, rInput = false, nil
        local rStart, sSize, sTopLeft = Vector2.zero, Vector2.zero, Vector2.zero

        maid:Add(grip.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                resizing = true
                rInput = inp
                rStart = Vector2.new(inp.Position.X, inp.Position.Y)
                local totalScale = getEffectiveScale(main)
                sSize = Vector2.new(main.AbsoluteSize.X / totalScale, main.AbsoluteSize.Y / totalScale)
                sTopLeft = main.AbsolutePosition - screenGui.AbsolutePosition
                Window:_ClosePopup()
            end
        end))
        maid:Add(UserInputService.InputChanged:Connect(function(inp)
            if not resizing then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp == rInput then
                local delta = Vector2.new(inp.Position.X, inp.Position.Y) - rStart
                local pScale = getEffectiveScale(screenGui)
                local curTotalScale = getEffectiveScale(main)
                local nw = math.clamp(sSize.X + (delta.X / curTotalScale), minSize.X, maxSize.X)
                local nh = math.clamp(sSize.Y + (delta.Y / curTotalScale), minSize.Y, maxSize.Y)
                main.Size = UDim2.fromOffset(nw, nh)
                -- Pin top-left corner so AnchorPoint (0.5, 0.5) expands strictly down-right
                main.Position = UDim2.fromOffset(
                    (sTopLeft.X + nw * main.AnchorPoint.X * curTotalScale) / pScale,
                    (sTopLeft.Y + nh * main.AnchorPoint.Y * curTotalScale) / pScale
                )
                syncIndicatorToTab(Window._activeTab, true)
            end
        end))
        maid:Add(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp == rInput then
                resizing = false
                rInput = nil
            end
        end))
        maid:Add(UserInputService.WindowFocusReleased:Connect(function()
            resizing = false
            rInput = nil
        end))
    end

    -- Toggle Keybind Listener
    maid:Add(UserInputService.InputBegan:Connect(function(inp, gpe)
        if gpe or UserInputService:GetFocusedTextBox() ~= nil then return end
        if Window._toggleKey and inp.KeyCode == Window._toggleKey then
            Window:Toggle()
        end
    end))

    -- Subtle open animation
    Core.Tween(mainScale, "Pop", { Scale = 1 })

    -- ========================================================================
    -- Header Tags API
    -- ========================================================================

    function Window:AddTag(tagCfg)
        tagCfg = type(tagCfg) == "table" and tagCfg or { Title = tostring(tagCfg or "TAG") }
        local pill = Core.New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 17),
            BackgroundColor3 = tagCfg.Color or themeCtrl.Colors.Accent,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = headerTagsHolder,
        })
        Core.Corner(pill, tagCfg.Radius or 8)
        Core.Pad(pill, 0, 0, 7, 7)
        local lbl = Core.New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1,
            Text = Core.Loc(tagCfg.Title or "TAG"),
            ZIndex = 15,
            Parent = pill,
        })
        Core.ApplyFont(lbl, "Bold", 10, Color3.new(1, 1, 1))
        return {
            SetTitle = function(t) lbl.Text = Core.Loc(t) end,
            SetColor = function(c) Core.Tween(pill, "Fast", { BackgroundColor3 = c }) end,
            Destroy  = function() if pill.Parent then pill:Destroy() end end,
        }
    end

    if type(cfg.Tags) == "table" then
        for _, tCfg in ipairs(cfg.Tags) do
            Window:AddTag(tCfg)
        end
    end

    -- ========================================================================
    -- Config & Flag Profile API
    -- ========================================================================

    function Window:SetConfigFolder(folder)
        if type(folder) == "string" and folder ~= "" then
            self._configFolder = folder
        end
    end

    function Window:EnableAutoSave(enabled)
        self._autoSave = enabled == true
    end

    function Window:GetConfigPath(name)
        return self._configFolder .. "/" .. Core.FS.Sanitize(name or "default") .. ".json"
    end

    function Window:_ScheduleAutoSave()
        if not self._autoSave then return end
        self._saveGen += 1
        local myGen = self._saveGen
        task.delay(0.6, function()
            if myGen == self._saveGen and not self._destroyed then
                Core.FS.Write(self._configFolder, "default", self._config)
            end
        end)
    end

    function Window:_RegisterFlag(flag, setter)
        if type(flag) == "string" and flag ~= "" then
            self._flagSetters[flag] = setter
        end
    end

    function Window:SetConfigValue(key, val)
        if type(key) ~= "string" then return end
        self._config[key] = val
        self:_ScheduleAutoSave()
    end

    function Window:GetConfigValue(key, default)
        local v = self._config[key]
        if v == nil then return default end
        return v
    end

    function Window:SaveConfig(name)
        local ok = Core.FS.Write(self._configFolder, name or "default", self._config)
        return ok
    end

    function Window:LoadConfig(name)
        local data = Core.FS.Read(self._configFolder, name or "default")
        if type(data) ~= "table" then return false end
        self._config = data
        for flag, val in pairs(data) do
            local setter = self._flagSetters[flag]
            if setter then pcall(setter, val) end
        end
        return true
    end

    function Window:DeleteConfig(name)
        return Core.FS.Delete(self._configFolder, name or "default")
    end

    function Window:ListConfigs()
        return Core.FS.List(self._configFolder)
    end

    function Window:ResetConfig()
        self._config = {}
        self:_ScheduleAutoSave()
    end

    -- ========================================================================
    -- Appearance & Window State Methods
    -- ========================================================================

    function Window:SetTheme(name, animate)
        local ok = themeCtrl:Apply(name, animate)
        if ok then
            for _, cb in ipairs(self._onThemeCbs) do task.spawn(cb, name, themeCtrl.Colors) end
        end
        return ok
    end

    function Window:OnThemeChange(fn)
        if type(fn) == "function" then table.insert(self._onThemeCbs, fn) end
    end

    function Window:SetTransparency(val)
        local t = math.clamp(tonumber(val) or 0, 0, 0.5)
        self._transparency = t
        main.BackgroundTransparency = t
    end

    function Window:SetBlurStrength(strengthName)
        self._blurStrength = strengthName
        if strengthName == "Off" or strengthName == false then
            if self._blurObj then pcall(function() self._blurObj.Enabled = false end) end
        else
            local _, newBlur = Core.ApplyGlass(main, themeCtrl, {
                Glass = self._glassEnabled,
                BlurStrength = tostring(strengthName),
            })
            self._blurObj = newBlur
        end
    end

    function Window:SetSize(udim2)
        if typeof(udim2) ~= "UDim2" then return end
        local nw = math.clamp(udim2.X.Offset, self._minSize.X, self._maxSize.X)
        local nh = math.clamp(udim2.Y.Offset, self._minSize.Y, self._maxSize.Y)
        Core.Tween(main, "Smooth", { Size = UDim2.fromOffset(nw, nh) })
        task.delay(0.28, function() syncIndicatorToTab(self._activeTab, false) end)
    end

    function Window:SetTitle(text)
        local resolved = Core.Loc(text)
        titleLabel.Text = resolved
        if not openBtnHasCustomTitle and pLabel and pLabel.Parent then
            pLabel.Text = stripRichText(resolved)
        end
    end

    function Window:SetSubtitle(text)
        local s = Core.Loc(text)
        subtitleLabel.Text = s
        subtitleLabel.Visible = s ~= ""
    end

    function Window:SetToggleKeybind(keyCode)
        if typeof(keyCode) == "EnumItem" then
            self._toggleKey = keyCode
        end
    end

    function Window:IsVisible()
        return self._visible
    end

    function Window:SetVisible(state)
        state = state == true
        if self._visible == state then return end
        self._visible = state
        self._visGen += 1
        local myGen = self._visGen
        hideTooltip()
        self:_ClosePopup()

        if state then
            openPill.Visible = false
            main.Visible = true
            mainScale.Scale = 0.93
            Core.Tween(mainScale, "Pop", { Scale = 1 })
            syncIndicatorToTab(self._activeTab, true)
            task.delay(0.05, function()
                if myGen == self._visGen and self._visible and not self._destroyed then
                    syncIndicatorToTab(self._activeTab, true)
                end
            end)
        else
            Core.Tween(mainScale, "Close", { Scale = 0.92 })
            task.delay(0.19, function()
                if myGen == self._visGen and not self._visible and not self._destroyed then
                    main.Visible = false
                    if self._showOpenBtn then
                        openPill.Visible = true
                        pillScale.Scale = 0.85
                        Core.Tween(pillScale, "Pop", { Scale = 1 })
                    end
                end
            end)
        end
    end

    function Window:Toggle()
        self:SetVisible(not self._visible)
    end

    function Window:Destroy()
        if self._destroyed then return end
        self._destroyed = true
        self:_ClosePopup()
        hideTooltip()
        if Library._windows[self.Name] == self then
            Library._windows[self.Name] = nil
        end
        maid:Clean()
    end

    -- ========================================================================
    -- Sidebar Divider, Tabs & Sections
    -- ========================================================================

    function Window:AddTabDivider()
        local div = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 10),
            BackgroundTransparency = 1,
            LayoutOrder = #self._tabOrder + 10,
            ZIndex = 12,
            Parent = tabListHolder,
        })
        local line = Core.New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.new(1, -12, 0, 1),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            ZIndex = 12,
            Parent = div,
        })
        themeCtrl:Bind(line, "BackgroundColor3", "StrokeSoft")
        return div
    end

    local function registerSectionBuilder(tabObj, targetObj)
        -- Helper: Flat section heading (v2.0 compatibility: Tab:AddSection("Name", "icon"))
        function targetObj:AddSection(name, iconName)
            local secFrame = Core.New("Frame", {
                Name = "FlatSection_" .. tostring(name),
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
                LayoutOrder = tabObj:_NextOrder(),
                ZIndex = 12,
                Parent = self._frame,
            })
            Core.New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = secFrame,
            })
            Core.Pad(secFrame, 6, 0, 2, 2)

            local ic = nil
            if iconName then
                ic = Core.CreateIcon(iconName, 14, themeCtrl.Colors.Accent, secFrame)
                ic.ZIndex = 13
                themeCtrl:OnChange(function(_, c) Core.RecolorIcon(ic, c.Accent) end)
            end
            local lbl = Core.New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 18),
                BackgroundTransparency = 1,
                Text = Core.Loc(name or "Section"),
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 13,
                Parent = secFrame,
            })
            Core.ApplyFont(lbl, "Bold", 12, themeCtrl.Colors.SubText)
            themeCtrl:Bind(lbl, "TextColor3", "SubText")

            local secRecord = {
                frame = secFrame,
                _searchName = tostring(name or ""):lower(),
                _manualVisible = true,
                _collapsible = false,
                _collapsed = false,
                _SetCollapsedInternal = function() end,
            }
            table.insert(tabObj._sections, secRecord)
            tabObj._lastSection = secRecord

            local handle = {
                _window = Window,
                _tab = tabObj,
                _frame = self._frame,
                _sectionRef = secRecord,
                SetText = function(t)
                    lbl.Text = Core.Loc(t)
                    secRecord._searchName = tostring(t or ""):lower()
                end,
                GetText = function() return lbl.Text end,
                SetVisible = function(v)
                    secRecord._manualVisible = v == true
                    secFrame.Visible = v == true
                end,
                Destroy = function()
                    if secFrame.Parent then secFrame:Destroy() end
                end,
            }
            Core.AttachControls(handle, Window)
            return handle
        end

        -- Helper: Boxed / Collapsible Section Card
        function targetObj:CreateSection(sCfg)
            sCfg = type(sCfg) == "table" and sCfg or { Name = tostring(sCfg or "Section") }
            local isBoxed = sCfg.Boxed ~= false
            local isCollap = sCfg.Collapsible == true
            local isCollapsed = isCollap and (sCfg.Collapsed == true)

            local card = Core.New("Frame", {
                Name = "Section_" .. tostring(sCfg.Name or "Section"),
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = isBoxed and 0.14 or 1,
                BorderSizePixel = 0,
                LayoutOrder = tabObj:_NextOrder(),
                ZIndex = 12,
                Parent = self._frame,
            })
            if isBoxed then
                themeCtrl:Bind(card, "BackgroundColor3", "Surface")
                Core.Corner(card, 10)
                local cs = Core.Stroke(card, themeCtrl.Colors.StrokeSoft, 1, 0.38)
                themeCtrl:Bind(cs, "Color", "StrokeSoft")
            end
            Core.New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 0),
                Parent = card,
            })

            local headBtn = Core.New("TextButton", {
                Size = UDim2.new(1, 0, 0, 34),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                LayoutOrder = 1,
                ZIndex = 13,
                Parent = card,
            })
            Core.Pad(headBtn, 0, 0, isBoxed and 12 or 2, isBoxed and 10 or 2)

            local leftH = Core.New("Frame", {
                Size = UDim2.new(1, -24, 1, 0),
                BackgroundTransparency = 1,
                ZIndex = 13,
                Parent = headBtn,
            })
            Core.New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 7),
                Parent = leftH,
            })
            if sCfg.Icon then
                local ic = Core.CreateIcon(sCfg.Icon, 14, themeCtrl.Colors.Accent, leftH)
                ic.ZIndex = 13
                themeCtrl:OnChange(function(_, c) Core.RecolorIcon(ic, c.Accent) end)
            end
            local titleLbl = Core.New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 18),
                BackgroundTransparency = 1,
                Text = Core.Loc(sCfg.Name or "Section"),
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 13,
                Parent = leftH,
            })
            Core.ApplyFont(titleLbl, "Bold", 12, themeCtrl.Colors.Text)
            themeCtrl:Bind(titleLbl, "TextColor3", "Text")

            local chevron = nil
            if isCollap then
                chevron = Core.CreateIcon("chevron-down", 13, themeCtrl.Colors.Muted, headBtn)
                chevron.AnchorPoint = Vector2.new(1, 0.5)
                chevron.Position = UDim2.new(1, -2, 0.5, 0)
                chevron.Rotation = isCollapsed and -90 or 0
                chevron.ZIndex = 13
                themeCtrl:OnChange(function(_, c) Core.RecolorIcon(chevron, c.Muted) end)
            end

            local bodyHolder = Core.New("Frame", {
                Name = "SectionBody",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Visible = not isCollapsed,
                LayoutOrder = 2,
                ZIndex = 12,
                Parent = card,
            })
            Core.Pad(bodyHolder, isBoxed and 2 or 0, isBoxed and 10 or 4, isBoxed and 10 or 0, isBoxed and 10 or 0)
            Core.New("UIListLayout", {
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 7),
                Parent = bodyHolder,
            })

            local secRecord = {
                frame = card,
                _searchName = tostring(sCfg.Name or ""):lower(),
                _manualVisible = true,
                _collapsible = isCollap,
                _collapsed = isCollapsed,
                _preSearchCollapsed = nil,
            }
            function secRecord:_SetCollapsedInternal(collapsed)
                self._collapsed = collapsed
                bodyHolder.Visible = not collapsed
                if chevron then
                    Core.Tween(chevron, "Fast", { Rotation = collapsed and -90 or 0 })
                end
            end
            table.insert(tabObj._sections, secRecord)

            if isCollap then
                maid:Add(headBtn.MouseButton1Click:Connect(function()
                    secRecord:_SetCollapsedInternal(not secRecord._collapsed)
                end))
            end

            local secObj = {
                _window = Window,
                _tab = tabObj,
                _frame = bodyHolder,
                _card = card,
                _sectionRef = secRecord,
                _itemOrder = 0,
            }
            function secObj:_NextOrder()
                self._itemOrder += 1
                return self._itemOrder
            end
            secObj.SetText = function(t)
                titleLbl.Text = Core.Loc(t)
                secRecord._searchName = tostring(t or ""):lower()
            end
            secObj.GetText = function() return titleLbl.Text end
            secObj.SetCollapsed = function(c)
                if isCollap then secRecord:_SetCollapsedInternal(c == true) end
            end
            secObj.SetVisible = function(v)
                secRecord._manualVisible = v == true
                card.Visible = v == true
            end
            secObj.Destroy = function()
                if card.Parent then card:Destroy() end
            end
            Core.AttachControls(secObj, Window)
            return secObj
        end
    end

    function Window:CreateTab(name, iconName)
        if type(name) == "table" then
            local cfg = name
            name = cfg.Name or cfg.Title or "Tab"
            icon = cfg.Icon
        end
        local tabName = tostring(name or ("Tab " .. (#self._tabOrder + 1)))
        local orderIdx = #self._tabOrder + 1

        local navBtn = Core.New("TextButton", {
            Name = "TabBtn_" .. tabName,
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ClipsDescendants = true,
            LayoutOrder = orderIdx,
            ZIndex = 13,
            Parent = tabListHolder,
        })
        Core.Corner(navBtn, 8)
        themeCtrl:Bind(navBtn, "BackgroundColor3", "AccentSoft")
        Core.Pad(navBtn, 0, 0, 10, 8)

        Core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = navBtn,
        })

        local navIcon = nil
        if iconName then
            navIcon = Core.CreateIcon(iconName, 14, themeCtrl.Colors.SubText, navBtn)
            navIcon.ZIndex = 14
        end

        local navLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, iconName and -22 or 0, 1, 0),
            BackgroundTransparency = 1,
            Text = Core.Loc(tabName),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
            Parent = navBtn,
        })
        Core.ApplyFont(navLbl, "Medium", 12, themeCtrl.Colors.SubText)

        local page = Core.New("ScrollingFrame", {
            Name = "Page_" .. tabName,
            Position = UDim2.fromOffset(0, 0),
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 3,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Visible = false,
            ZIndex = 11,
            Parent = tabPagesHost,
        })
        themeCtrl:Bind(page, "ScrollBarImageColor3", "Stroke")
        Core.Pad(page, 6, 14, 10, 12)
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 7),
            Parent = page,
        })

        local tabObj = {
            Name          = tabName,
            _window       = Window,
            _frame        = page,
            _navBtn       = navBtn,
            _navIcon      = navIcon,
            _navLbl       = navLbl,
            _items        = {},
            _sections     = {},
            _lastSection  = nil,
            _itemOrder    = 0,
        }
        function tabObj:_NextOrder()
            self._itemOrder += 1
            return self._itemOrder
        end
        function tabObj:_TrackItem(frame, searchText, sectionRef)
            local rec = {
                frame = frame,
                searchText = tostring(searchText or ""):lower(),
                section = sectionRef,
                manualVisible = true,
            }
            table.insert(self._items, rec)
            return rec
        end

        local function refreshNavVisual(isActive, hovering)
            local c = themeCtrl.Colors
            if isActive then
                Core.Tween(navBtn, "Fast", { BackgroundTransparency = 0.25 })
                navLbl.TextColor3 = c.Text
                navLbl.FontFace = Core.Fonts.Bold
                if navIcon then Core.RecolorIcon(navIcon, c.Accent) end
            elseif hovering then
                Core.Tween(navBtn, "Fast", { BackgroundTransparency = 0.72 })
                navLbl.TextColor3 = c.Text
                navLbl.FontFace = Core.Fonts.Medium
                if navIcon then Core.RecolorIcon(navIcon, c.Text) end
            else
                Core.Tween(navBtn, "Fast", { BackgroundTransparency = 1 })
                navLbl.TextColor3 = c.SubText
                navLbl.FontFace = Core.Fonts.Medium
                if navIcon then Core.RecolorIcon(navIcon, c.SubText) end
            end
        end
        tabObj._refreshNav = refreshNavVisual

        maid:Add(navBtn.MouseEnter:Connect(function()
            if Window._activeTab ~= tabObj then refreshNavVisual(false, true) end
        end))
        maid:Add(navBtn.MouseLeave:Connect(function()
            if Window._activeTab ~= tabObj then refreshNavVisual(false, false) end
        end))
        maid:Add(navBtn.MouseButton1Click:Connect(function()
            Core.Ripple(navBtn, themeCtrl.Colors.Accent)
            Window:SelectTab(tabObj)
        end))
        themeCtrl:OnChange(function()
            refreshNavVisual(Window._activeTab == tabObj, false)
        end)

        registerSectionBuilder(tabObj, tabObj)
        Core.AttachControls(tabObj, Window)

        self._tabs[tabName] = tabObj
        table.insert(self._tabOrder, tabObj)

        if not self._activeTab then
            self:SelectTab(tabObj, true)
        end
        return tabObj
    end

    function Window:SelectTab(nameOrTab, instant)
        local target = type(nameOrTab) == "string" and self._tabs[nameOrTab] or nameOrTab
        if not target or not target._frame then return end
        self:_ClosePopup()
        hideTooltip()

        local prev = self._activeTab
        if prev == target and not instant then return end
        self._activeTab = target

        for _, t in ipairs(self._tabOrder) do
            t._refreshNav(t == target, false)
            if t ~= target then
                t._frame.Visible = false
            end
        end

        target._frame.Visible = true
        if instant then
            target._frame.Position = UDim2.fromOffset(0, 0)
        else
            target._frame.Position = UDim2.fromOffset(10, 0)
            Core.Tween(target._frame, "Fast", { Position = UDim2.fromOffset(0, 0) })
        end

        syncIndicatorToTab(target, instant)
        if self._searchQuery ~= "" then
            applySearchFilter(self._searchQuery)
        end
    end

    self._windows[winName] = Window
    return Window
end
-- END OF CHUNK 2 / 4
-- ============================================================================
-- ModernUI Library v2.1.0 | CHUNK 3 OF 4: Controls, Groups & Dependency Boxes
-- Paste directly after Chunk 2 (replaces previous Chunk 3).
-- ============================================================================

-- Override Core.Ripple with a zero-child color-flash feedback animation so
-- clicking buttons NEVER inserts growing Frames, stretches AutomaticSize
-- buttons/cards, or expands ScrollingFrame AutomaticCanvasSize.
do
    local TweenService = game:GetService("TweenService")
    local flashStates = setmetatable({}, { __mode = "k" })
    local hookedTargets = setmetatable({}, { __mode = "k" })
    local IN_INFO = TweenInfo.new(0.045, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local OUT_INFO = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

    local function colorDist(a, b)
        return math.abs(a.R - b.R) + math.abs(a.G - b.G) + math.abs(a.B - b.B)
    end

    local function cancelFlash(target)
        local st = flashStates[target]
        if not st then return end
        st.cancelled = true
        st.gen += 1
        if st.tween then
            pcall(function() st.tween:Cancel() end)
            st.tween = nil
        end
        flashStates[target] = nil
    end

    function Core.Ripple(target, color, _inputPos, restColor)
        if typeof(target) ~= "Instance" or not target:IsA("GuiObject") or not target.Parent then
            return
        end

        if not hookedTargets[target] then
            hookedTargets[target] = true
            target.Destroying:Connect(function()
                cancelFlash(target)
            end)
        end

        local st = flashStates[target]
        local baseColor, baseTrans
        if st and not st.cancelled then
            baseColor = (typeof(restColor) == "Color3") and restColor or st.baseColor
            baseTrans = st.baseTrans
            st.baseColor = baseColor
            if st.tween then
                pcall(function() st.tween:Cancel() end)
                st.tween = nil
            end
            st.gen += 1
        else
            baseColor = (typeof(restColor) == "Color3") and restColor or target.BackgroundColor3
            baseTrans = target.BackgroundTransparency
            st = { baseColor = baseColor, baseTrans = baseTrans, gen = 1, cancelled = false }
            flashStates[target] = st
        end

        local myGen = st.gen
        local tint = (typeof(color) == "Color3") and color or Color3.new(1, 1, 1)
        local isGhost = baseTrans >= 0.95

        local goalIn, goalOut, peakColor, peakTrans
        if isGhost then
            peakColor = tint
            peakTrans = 0.86
            goalIn = { BackgroundColor3 = peakColor, BackgroundTransparency = peakTrans }
            goalOut = { BackgroundColor3 = baseColor, BackgroundTransparency = baseTrans }
        else
            peakColor = baseColor:Lerp(tint, 0.20)
            peakTrans = baseTrans
            goalIn = { BackgroundColor3 = peakColor }
            goalOut = { BackgroundColor3 = baseColor }
        end

        local inTween = TweenService:Create(target, IN_INFO, goalIn)
        st.tween = inTween
        inTween.Completed:Connect(function(playbackState)
            if playbackState ~= Enum.PlaybackState.Completed then return end
            if st.cancelled or st.gen ~= myGen or not target.Parent then return end

            -- Abort restoring if hover/leave/tab-switch/theme updated the button mid-flash
            if isGhost and math.abs(target.BackgroundTransparency - peakTrans) > 0.03 then
                flashStates[target] = nil
                return
            end
            if (not isGhost) and colorDist(target.BackgroundColor3, peakColor) > 0.03 then
                flashStates[target] = nil
                return
            end

            local outTween = TweenService:Create(target, OUT_INFO, goalOut)
            st.tween = outTween
            outTween.Completed:Connect(function(outState)
                if outState == Enum.PlaybackState.Completed and st.gen == myGen then
                    flashStates[target] = nil
                end
            end)
            outTween:Play()
        end)
        inTween:Play()
    end
end
-- ============================================================================
-- Extended Procedural Vector Icon Pack (80+ icons, 50+ aliases)
-- Works without external asset IDs; auto-recolors on theme switch.
-- ============================================================================
do
    local origCreateIcon  = Core.CreateIcon
    local origRecolorIcon = Core.RecolorIcon
    local vectorIcons     = setmetatable({}, { __mode = "k" })

    -- Icons confirmed rendered by Chunk 1; set USE_PACK_ONLY = true to draw all uniformly
    local USE_PACK_ONLY = false
    local KEEP_ORIGINAL = {
        ["home"] = true, ["sliders"] = true, ["list"] = true, ["bell"] = true,
        ["settings"] = true, ["search"] = true, ["eye"] = true, ["folder"] = true,
        ["info"] = true, ["trash"] = true, ["code"] = true, ["lock"] = true,
        ["check"] = true, ["chevron-right"] = true, ["chevron-down"] = true,
    }

    local ALIASES = {
        ["cog"] = "settings", ["gear"] = "settings", ["house"] = "home", ["lobby"] = "home",
        ["menu"] = "list", ["bars"] = "list", ["sliders-horizontal"] = "sliders",
        ["alert"] = "alert-triangle", ["warning"] = "alert-triangle", ["warn"] = "alert-triangle",
        ["refresh"] = "refresh-cw", ["reload"] = "refresh-cw", ["sync"] = "refresh-cw",
        ["undo"] = "rotate-ccw", ["reset"] = "rotate-ccw",
        ["close"] = "x", ["cancel"] = "x", ["cross"] = "x",
        ["add"] = "plus", ["remove"] = "minus",
        ["bolt"] = "zap", ["flash"] = "zap", ["lightning"] = "zap", ["speed"] = "zap",
        ["gamepad"] = "gamepad-2", ["game"] = "gamepad-2",
        ["clipboard"] = "copy", ["duplicate"] = "copy",
        ["pin"] = "map-pin", ["location"] = "map-pin", ["waypoint"] = "map-pin",
        ["chip"] = "cpu", ["perf"] = "cpu", ["performance"] = "cpu",
        ["aim"] = "crosshair", ["aimbot"] = "crosshair",
        ["visual"] = "eye", ["visuals"] = "eye", ["esp"] = "eye",
        ["player"] = "user", ["players"] = "users", ["group"] = "users",
        ["misc"] = "wrench", ["tool"] = "wrench", ["tools"] = "wrench", ["utility"] = "wrench",
        ["database"] = "server", ["servers"] = "server",
        ["teleport"] = "navigation", ["tp"] = "navigation", ["send"] = "navigation",
        ["color"] = "palette", ["theme"] = "palette", ["brush"] = "palette",
        ["console"] = "terminal", ["cmd"] = "terminal", ["script"] = "terminal",
        ["floppy"] = "save", ["disk"] = "save",
        ["picture"] = "image", ["photo"] = "image",
        ["grid"] = "layout", ["panel"] = "layout", ["split"] = "columns", ["row"] = "columns",
        ["branch"] = "git-branch", ["pulse"] = "activity", ["stats"] = "activity",
        ["light"] = "sun", ["day"] = "sun", ["dark"] = "moon", ["night"] = "moon",
        ["fire"] = "flame", ["security"] = "shield", ["safe"] = "shield", ["whitelist"] = "shield",
        ["login"] = "log-in", ["join"] = "log-in", ["enter"] = "log-in",
        ["logout"] = "log-out", ["leave"] = "log-out", ["exit"] = "log-out",
        ["random"] = "shuffle", ["hop"] = "shuffle", ["power-off"] = "power",
        ["tag"] = "hash", ["id"] = "hash", ["time"] = "clock", ["timer"] = "clock",
        ["web"] = "globe", ["world"] = "globe", ["ping"] = "wifi", ["signal"] = "wifi",
        ["favorite"] = "star", ["fav"] = "star", ["like"] = "heart",
        ["keybind"] = "key", ["bind"] = "key", ["cube"] = "box", ["part"] = "box",
        ["doc"] = "file", ["note"] = "file", ["toggle"] = "toggle-right", ["dot"] = "circle",
        ["trash2"] = "trash-2", ["trash"] = "trash-2",
    }

    local function recOf(root)
        local r = vectorIcons[root]
        if not r then
            r = { fills = {}, strokes = {} }
            vectorIcons[root] = r
        end
        return r
    end

    local function line(root, col, th, x1, y1, x2, y2)
        local dx, dy = x2 - x1, y2 - y1
        local len = math.sqrt(dx * dx + dy * dy)
        if len < 0.001 then return end
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromScale((x1 + x2) * 0.5, (y1 + y2) * 0.5)
        f.Size = UDim2.new(len, th * 0.45, 0, th)
        f.Rotation = math.deg(math.atan2(dy, dx))
        f.BackgroundColor3 = col
        f.BorderSizePixel = 0
        f.ZIndex = root.ZIndex
        f.Parent = root
        local uc = Instance.new("UICorner")
        uc.CornerRadius = UDim.new(0.5, 0)
        uc.Parent = f
        table.insert(recOf(root).fills, f)
    end

    local function poly(root, col, th, pts)
        for i = 1, #pts - 1 do
            line(root, col, th, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2])
        end
    end

    local function rect(root, col, th, cx, cy, w, h, cr, filled)
        local f = Instance.new("Frame")
        f.AnchorPoint = Vector2.new(0.5, 0.5)
        f.Position = UDim2.fromScale(cx, cy)
        f.Size = UDim2.fromScale(w, h)
        f.BorderSizePixel = 0
        f.ZIndex = root.ZIndex
        f.Parent = root
        local uc = Instance.new("UICorner")
        uc.CornerRadius = UDim.new(cr or 0.18, 0)
        uc.Parent = f
        if filled then
            f.BackgroundColor3 = col
            f.BackgroundTransparency = 0
            table.insert(recOf(root).fills, f)
        else
            f.BackgroundTransparency = 1
            local st = Instance.new("UIStroke")
            st.Thickness = th
            st.Color = col
            st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            st.Parent = f
            table.insert(recOf(root).strokes, st)
        end
    end

    local function circle(root, col, th, cx, cy, d, filled)
        rect(root, col, th, cx, cy, d, d, 0.5, filled)
    end

    local function arc(root, col, th, cx, cy, rad, a0, a1, segs)
        local n = segs or 8
        local px, py
        for i = 0, n do
            local a = math.rad(a0 + (a1 - a0) * (i / n))
            local x, y = cx + math.cos(a) * rad, cy + math.sin(a) * rad
            if px then line(root, col, th, px, py, x, y) end
            px, py = x, y
        end
    end

    local I = {}

    -- General & Navigation
    I["home"] = function(r, c, th)
        poly(r, c, th, { {0.16,0.48}, {0.5,0.18}, {0.84,0.48} })
        poly(r, c, th, { {0.24,0.44}, {0.24,0.82}, {0.76,0.82}, {0.76,0.44} })
        poly(r, c, th, { {0.42,0.82}, {0.42,0.58}, {0.58,0.58}, {0.58,0.82} })
    end
    I["list"] = function(r, c, th)
        line(r, c, th, 0.18,0.28, 0.82,0.28); line(r, c, th, 0.18,0.50, 0.82,0.50); line(r, c, th, 0.18,0.72, 0.82,0.72)
    end
    I["search"] = function(r, c, th)
        circle(r, c, th, 0.44,0.44, 0.50, false); line(r, c, th, 0.62,0.62, 0.84,0.84)
    end
    I["settings"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.50, false); circle(r, c, th, 0.5,0.5, 0.22, false)
        for i = 0, 7 do
            local a = math.rad(i * 45)
            line(r, c, th, 0.5 + math.cos(a)*0.25, 0.5 + math.sin(a)*0.25, 0.5 + math.cos(a)*0.40, 0.5 + math.sin(a)*0.40)
        end
    end
    I["sliders"] = function(r, c, th)
        line(r, c, th, 0.16,0.26, 0.84,0.26); circle(r, c, th, 0.36,0.26, 0.16, true)
        line(r, c, th, 0.16,0.50, 0.84,0.50); circle(r, c, th, 0.66,0.50, 0.16, true)
        line(r, c, th, 0.16,0.74, 0.84,0.74); circle(r, c, th, 0.44,0.74, 0.16, true)
    end
    I["info"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.72, false); circle(r, c, th, 0.5,0.32, 0.10, true); line(r, c, th, 0.5,0.46, 0.5,0.70)
    end
    I["alert-triangle"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.14}, {0.86,0.82}, {0.14,0.82}, {0.5,0.14} })
        line(r, c, th, 0.5,0.40, 0.5,0.60); circle(r, c, th, 0.5,0.71, 0.08, true)
    end
    I["bell"] = function(r, c, th)
        line(r, c, th, 0.22,0.70, 0.78,0.70); line(r, c, th, 0.28,0.70, 0.28,0.44)
        arc(r, c, th, 0.5,0.44, 0.22, 180,360, 8); line(r, c, th, 0.72,0.44, 0.72,0.70)
        arc(r, c, th, 0.5,0.72, 0.09, 0,180, 5)
    end
    I["check"] = function(r, c, th) poly(r, c, th, { {0.20,0.52}, {0.41,0.73}, {0.80,0.28} }) end
    I["x"] = function(r, c, th) line(r, c, th, 0.24,0.24, 0.76,0.76); line(r, c, th, 0.76,0.24, 0.24,0.76) end
    I["plus"] = function(r, c, th) line(r, c, th, 0.5,0.20, 0.5,0.80); line(r, c, th, 0.20,0.5, 0.80,0.5) end
    I["minus"] = function(r, c, th) line(r, c, th, 0.20,0.5, 0.80,0.5) end
    I["circle"] = function(r, c, th) circle(r, c, th, 0.5,0.5, 0.62, false) end

    -- Arrows & Chevrons
    I["chevron-right"] = function(r, c, th) poly(r, c, th, { {0.36,0.24}, {0.64,0.50}, {0.36,0.76} }) end
    I["chevron-left"]  = function(r, c, th) poly(r, c, th, { {0.64,0.24}, {0.36,0.50}, {0.64,0.76} }) end
    I["chevron-down"]  = function(r, c, th) poly(r, c, th, { {0.24,0.36}, {0.50,0.64}, {0.76,0.36} }) end
    I["chevron-up"]    = function(r, c, th) poly(r, c, th, { {0.24,0.64}, {0.50,0.36}, {0.76,0.64} }) end
    I["arrow-up"]      = function(r, c, th) line(r, c, th, 0.5,0.80, 0.5,0.20); poly(r, c, th, { {0.26,0.44}, {0.5,0.20}, {0.74,0.44} }) end
    I["arrow-down"]    = function(r, c, th) line(r, c, th, 0.5,0.20, 0.5,0.80); poly(r, c, th, { {0.26,0.56}, {0.5,0.80}, {0.74,0.56} }) end
    I["arrow-left"]    = function(r, c, th) line(r, c, th, 0.80,0.5, 0.20,0.5); poly(r, c, th, { {0.44,0.26}, {0.20,0.5}, {0.44,0.74} }) end
    I["arrow-right"]   = function(r, c, th) line(r, c, th, 0.20,0.5, 0.80,0.5); poly(r, c, th, { {0.56,0.26}, {0.80,0.5}, {0.56,0.74} }) end

    -- Server, Network & Universal Script Icons
    I["server"] = function(r, c, th)
        rect(r, c, th, 0.5,0.30, 0.72,0.28, 0.24, false); rect(r, c, th, 0.5,0.70, 0.72,0.28, 0.24, false)
        circle(r, c, th, 0.29,0.30, 0.08, true); circle(r, c, th, 0.29,0.70, 0.08, true)
        line(r, c, th, 0.48,0.30, 0.70,0.30); line(r, c, th, 0.48,0.70, 0.70,0.70)
    end
    I["zap"] = function(r, c, th)
        poly(r, c, th, { {0.56,0.12}, {0.20,0.56}, {0.49,0.56}, {0.42,0.88}, {0.80,0.44}, {0.51,0.44}, {0.56,0.12} })
    end
    I["activity"] = function(r, c, th)
        poly(r, c, th, { {0.12,0.50}, {0.28,0.50}, {0.38,0.18}, {0.54,0.82}, {0.66,0.38}, {0.74,0.50}, {0.88,0.50} })
    end
    I["compass"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.72, false)
        poly(r, c, th, { {0.66,0.34}, {0.55,0.55}, {0.34,0.66}, {0.45,0.45}, {0.66,0.34} })
    end
    I["navigation"] = function(r, c, th)
        poly(r, c, th, { {0.84,0.16}, {0.46,0.84}, {0.42,0.54}, {0.16,0.46}, {0.84,0.16} })
    end
    I["map-pin"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.88}, {0.24,0.54}, {0.22,0.36}, {0.34,0.18}, {0.5,0.14}, {0.66,0.18}, {0.78,0.36}, {0.76,0.54}, {0.5,0.88} })
        circle(r, c, th, 0.5,0.40, 0.20, false)
    end
    I["crosshair"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.58, false)
        line(r, c, th, 0.5,0.08, 0.5,0.26); line(r, c, th, 0.5,0.74, 0.5,0.92)
        line(r, c, th, 0.08,0.5, 0.26,0.5); line(r, c, th, 0.74,0.5, 0.92,0.5)
    end
    I["target"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.72, false); circle(r, c, th, 0.5,0.5, 0.40, false); circle(r, c, th, 0.5,0.5, 0.12, true)
    end
    I["wrench"] = function(r, c, th)
        line(r, c, th, 0.20,0.80, 0.50,0.50)
        poly(r, c, th, { {0.46,0.46}, {0.46,0.26}, {0.62,0.14}, {0.76,0.18}, {0.62,0.32}, {0.68,0.38}, {0.82,0.24}, {0.86,0.38}, {0.74,0.54}, {0.54,0.54} })
    end
    I["cpu"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.46,0.46, 0.14, false); rect(r, c, th, 0.5,0.5, 0.18,0.18, 0.1, false)
        for _, p in ipairs({ 0.37, 0.63 }) do
            line(r, c, th, p,0.14, p,0.27); line(r, c, th, p,0.73, p,0.86)
            line(r, c, th, 0.14,p, 0.27,p); line(r, c, th, 0.73,p, 0.86,p)
        end
    end
    I["shield"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.12}, {0.80,0.24}, {0.78,0.54}, {0.5,0.88}, {0.22,0.54}, {0.20,0.24}, {0.5,0.12} })
    end
    I["power"] = function(r, c, th)
        line(r, c, th, 0.5,0.15, 0.5,0.48); arc(r, c, th, 0.5,0.53, 0.30, -52,232, 12)
    end
    I["globe"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.72, false); line(r, c, th, 0.14,0.5, 0.86,0.5); rect(r, c, th, 0.5,0.5, 0.34,0.72, 0.5, false)
    end
    I["wifi"] = function(r, c, th)
        arc(r, c, th, 0.5,0.74, 0.52, -132,-48, 8); arc(r, c, th, 0.5,0.74, 0.34, -132,-48, 7)
        arc(r, c, th, 0.5,0.74, 0.16, -132,-48, 5); circle(r, c, th, 0.5,0.76, 0.11, true)
    end
    I["clock"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.72, false); poly(r, c, th, { {0.5,0.28}, {0.5,0.50}, {0.66,0.60} })
    end

    -- Players, Vision & Theme
    I["eye"] = function(r, c, th)
        poly(r, c, th, { {0.12,0.50}, {0.32,0.28}, {0.68,0.28}, {0.88,0.50} })
        poly(r, c, th, { {0.12,0.50}, {0.32,0.72}, {0.68,0.72}, {0.88,0.50} })
        circle(r, c, th, 0.5,0.5, 0.24, false)
    end
    I["eye-off"] = function(r, c, th)
        I["eye"](r, c, th); line(r, c, th, 0.16,0.16, 0.84,0.84)
    end
    I["user"] = function(r, c, th)
        circle(r, c, th, 0.5,0.32, 0.28, false); arc(r, c, th, 0.5,0.86, 0.28, 185,355, 8)
    end
    I["users"] = function(r, c, th)
        circle(r, c, th, 0.38,0.33, 0.25, false); arc(r, c, th, 0.38,0.85, 0.24, 185,355, 8)
        circle(r, c, th, 0.69,0.38, 0.19, false); arc(r, c, th, 0.69,0.85, 0.18, 240,355, 6)
    end
    I["user-check"] = function(r, c, th)
        circle(r, c, th, 0.38,0.32, 0.26, false); arc(r, c, th, 0.38,0.86, 0.24, 185,355, 8)
        poly(r, c, th, { {0.64,0.54}, {0.73,0.64}, {0.89,0.44} })
    end
    I["user-plus"] = function(r, c, th)
        circle(r, c, th, 0.38,0.32, 0.26, false); arc(r, c, th, 0.38,0.86, 0.24, 185,355, 8)
        line(r, c, th, 0.76,0.42, 0.76,0.66); line(r, c, th, 0.64,0.54, 0.88,0.54)
    end
    I["sun"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.34, false)
        for i = 0, 7 do
            local a = math.rad(i * 45)
            line(r, c, th, 0.5 + math.cos(a)*0.28, 0.5 + math.sin(a)*0.28, 0.5 + math.cos(a)*0.40, 0.5 + math.sin(a)*0.40)
        end
    end
    I["moon"] = function(r, c, th)
        poly(r, c, th, { {0.60,0.16}, {0.35,0.26}, {0.24,0.50}, {0.35,0.74}, {0.60,0.84}, {0.78,0.72}, {0.56,0.68}, {0.44,0.50}, {0.56,0.32}, {0.78,0.28}, {0.60,0.16} })
    end
    I["palette"] = function(r, c, th)
        circle(r, c, th, 0.5,0.5, 0.74, false)
        circle(r, c, th, 0.36,0.36, 0.10, true); circle(r, c, th, 0.60,0.34, 0.10, true)
        circle(r, c, th, 0.68,0.56, 0.10, true); circle(r, c, th, 0.40,0.64, 0.10, true)
    end

    -- Actions, Files & Controls
    I["copy"] = function(r, c, th)
        rect(r, c, th, 0.59,0.59, 0.46,0.48, 0.16, false)
        poly(r, c, th, { {0.62,0.26}, {0.62,0.20}, {0.20,0.20}, {0.20,0.64}, {0.28,0.64} })
    end
    I["hash"] = function(r, c, th)
        line(r, c, th, 0.38,0.18, 0.32,0.82); line(r, c, th, 0.68,0.18, 0.62,0.82)
        line(r, c, th, 0.18,0.38, 0.84,0.38); line(r, c, th, 0.16,0.62, 0.82,0.62)
    end
    I["refresh-cw"] = function(r, c, th)
        arc(r, c, th, 0.5,0.5, 0.30, 20,310, 12); poly(r, c, th, { {0.69,0.13}, {0.71,0.29}, {0.55,0.29} })
    end
    I["rotate-ccw"] = function(r, c, th)
        arc(r, c, th, 0.5,0.5, 0.30, -130,160, 12); poly(r, c, th, { {0.31,0.13}, {0.29,0.29}, {0.45,0.29} })
    end
    I["shuffle"] = function(r, c, th)
        poly(r, c, th, { {0.16,0.30}, {0.38,0.30}, {0.62,0.70}, {0.84,0.70} })
        poly(r, c, th, { {0.16,0.70}, {0.38,0.70}, {0.62,0.30}, {0.84,0.30} })
        poly(r, c, th, { {0.72,0.20}, {0.84,0.30}, {0.72,0.40} })
        poly(r, c, th, { {0.72,0.60}, {0.84,0.70}, {0.72,0.80} })
    end
    I["log-in"] = function(r, c, th)
        poly(r, c, th, { {0.56,0.18}, {0.80,0.18}, {0.80,0.82}, {0.56,0.82} })
        line(r, c, th, 0.16,0.50, 0.62,0.50); poly(r, c, th, { {0.46,0.34}, {0.62,0.50}, {0.46,0.66} })
    end
    I["log-out"] = function(r, c, th)
        poly(r, c, th, { {0.44,0.18}, {0.20,0.18}, {0.20,0.82}, {0.44,0.82} })
        line(r, c, th, 0.40,0.50, 0.84,0.50); poly(r, c, th, { {0.68,0.34}, {0.84,0.50}, {0.68,0.66} })
    end
    I["save"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.72,0.72, 0.14, false)
        rect(r, c, th, 0.44,0.26, 0.36,0.20, 0.06, false); rect(r, c, th, 0.5,0.70, 0.44,0.24, 0.06, false)
    end
    I["trash-2"] = function(r, c, th)
        line(r, c, th, 0.18,0.28, 0.82,0.28); poly(r, c, th, { {0.38,0.28}, {0.38,0.18}, {0.62,0.18}, {0.62,0.28} })
        poly(r, c, th, { {0.26,0.28}, {0.30,0.84}, {0.70,0.84}, {0.74,0.28} })
        line(r, c, th, 0.43,0.42, 0.43,0.70); line(r, c, th, 0.57,0.42, 0.57,0.70)
    end
    I["download"] = function(r, c, th)
        line(r, c, th, 0.5,0.18, 0.5,0.62); poly(r, c, th, { {0.30,0.44}, {0.5,0.62}, {0.70,0.44} })
        poly(r, c, th, { {0.18,0.68}, {0.18,0.82}, {0.82,0.82}, {0.82,0.68} })
    end
    I["upload"] = function(r, c, th)
        line(r, c, th, 0.5,0.62, 0.5,0.18); poly(r, c, th, { {0.30,0.36}, {0.5,0.18}, {0.70,0.36} })
        poly(r, c, th, { {0.18,0.68}, {0.18,0.82}, {0.82,0.82}, {0.82,0.68} })
    end
    I["link"] = function(r, c, th)
        rect(r, c, th, 0.34,0.5, 0.38,0.30, 0.5, false); rect(r, c, th, 0.66,0.5, 0.38,0.30, 0.5, false)
        line(r, c, th, 0.40,0.5, 0.60,0.5)
    end
    I["external-link"] = function(r, c, th)
        poly(r, c, th, { {0.48,0.22}, {0.20,0.22}, {0.20,0.80}, {0.78,0.80}, {0.78,0.52} })
        line(r, c, th, 0.46,0.54, 0.82,0.18); poly(r, c, th, { {0.58,0.18}, {0.82,0.18}, {0.82,0.42} })
    end
    I["terminal"] = function(r, c, th)
        poly(r, c, th, { {0.20,0.32}, {0.42,0.50}, {0.20,0.68} }); line(r, c, th, 0.48,0.68, 0.80,0.68)
    end
    I["code"] = function(r, c, th)
        poly(r, c, th, { {0.34,0.28}, {0.16,0.50}, {0.34,0.72} })
        poly(r, c, th, { {0.66,0.28}, {0.84,0.50}, {0.66,0.72} }); line(r, c, th, 0.55,0.22, 0.45,0.78)
    end
    I["folder"] = function(r, c, th)
        poly(r, c, th, { {0.16,0.26}, {0.42,0.26}, {0.50,0.36}, {0.84,0.36}, {0.84,0.78}, {0.16,0.78}, {0.16,0.26} })
    end
    I["file"] = function(r, c, th)
        poly(r, c, th, { {0.24,0.14}, {0.58,0.14}, {0.76,0.32}, {0.76,0.86}, {0.24,0.86}, {0.24,0.14} })
        poly(r, c, th, { {0.58,0.14}, {0.58,0.32}, {0.76,0.32} })
    end
    I["image"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.72,0.72, 0.14, false); circle(r, c, th, 0.36,0.36, 0.14, true)
        poly(r, c, th, { {0.18,0.72}, {0.42,0.50}, {0.56,0.62}, {0.70,0.46}, {0.82,0.72} })
    end
    I["lock"] = function(r, c, th)
        rect(r, c, th, 0.5,0.64, 0.58,0.42, 0.16, false)
        arc(r, c, th, 0.5,0.41, 0.18, 180,360, 8); line(r, c, th, 0.32,0.41, 0.32,0.46); line(r, c, th, 0.68,0.41, 0.68,0.46)
    end
    I["unlock"] = function(r, c, th)
        rect(r, c, th, 0.5,0.64, 0.58,0.42, 0.16, false)
        arc(r, c, th, 0.5,0.36, 0.18, 180,330, 8); line(r, c, th, 0.32,0.36, 0.32,0.46)
    end
    I["key"] = function(r, c, th)
        circle(r, c, th, 0.32,0.68, 0.32, false); line(r, c, th, 0.44,0.56, 0.82,0.18)
        line(r, c, th, 0.74,0.26, 0.86,0.38); line(r, c, th, 0.64,0.36, 0.74,0.46)
    end
    I["toggle-right"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.80,0.48, 0.5, false); circle(r, c, th, 0.66,0.5, 0.28, true)
    end
    I["toggle-left"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.80,0.48, 0.5, false); circle(r, c, th, 0.34,0.5, 0.28, true)
    end
    I["layout"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.72,0.72, 0.14, false); line(r, c, th, 0.16,0.38, 0.84,0.38); line(r, c, th, 0.42,0.38, 0.42,0.84)
    end
    I["columns"] = function(r, c, th)
        rect(r, c, th, 0.5,0.5, 0.72,0.72, 0.14, false); line(r, c, th, 0.5,0.16, 0.5,0.84)
    end
    I["layers"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.18}, {0.82,0.34}, {0.5,0.50}, {0.18,0.34}, {0.5,0.18} })
        poly(r, c, th, { {0.18,0.50}, {0.5,0.66}, {0.82,0.50} }); poly(r, c, th, { {0.18,0.66}, {0.5,0.82}, {0.82,0.66} })
    end
    I["git-branch"] = function(r, c, th)
        line(r, c, th, 0.30,0.28, 0.30,0.72); circle(r, c, th, 0.30,0.22, 0.18, false)
        circle(r, c, th, 0.30,0.78, 0.18, false); circle(r, c, th, 0.72,0.30, 0.18, false)
        poly(r, c, th, { {0.72,0.39}, {0.64,0.56}, {0.30,0.62} })
    end
    I["box"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.14}, {0.82,0.32}, {0.82,0.68}, {0.5,0.86}, {0.18,0.68}, {0.18,0.32}, {0.5,0.14} })
        poly(r, c, th, { {0.18,0.32}, {0.5,0.50}, {0.82,0.32} }); line(r, c, th, 0.5,0.50, 0.5,0.86)
    end

    -- Gaming & Misc
    I["gamepad-2"] = function(r, c, th)
        rect(r, c, th, 0.5,0.52, 0.78,0.48, 0.32, false)
        line(r, c, th, 0.25,0.52, 0.41,0.52); line(r, c, th, 0.33,0.44, 0.33,0.60)
        circle(r, c, th, 0.64,0.47, 0.09, true); circle(r, c, th, 0.72,0.57, 0.09, true)
    end
    I["sword"] = function(r, c, th)
        line(r, c, th, 0.22,0.78, 0.78,0.22); line(r, c, th, 0.24,0.52, 0.48,0.76)
        poly(r, c, th, { {0.66,0.18}, {0.82,0.18}, {0.82,0.34} })
    end
    I["crown"] = function(r, c, th)
        poly(r, c, th, { {0.16,0.74}, {0.16,0.32}, {0.36,0.50}, {0.50,0.24}, {0.64,0.50}, {0.84,0.32}, {0.84,0.74}, {0.16,0.74} })
    end
    I["flame"] = function(r, c, th)
        poly(r, c, th, { {0.50,0.12}, {0.74,0.42}, {0.78,0.64}, {0.66,0.82}, {0.50,0.88}, {0.34,0.82}, {0.22,0.64}, {0.28,0.44}, {0.40,0.34}, {0.40,0.48}, {0.50,0.12} })
    end
    I["star"] = function(r, c, th)
        local pts = {}
        for i = 0, 10 do
            local a = math.rad(-90 + i * 36)
            local rad = (i % 2 == 0) and 0.39 or 0.17
            pts[#pts + 1] = { 0.5 + math.cos(a) * rad, 0.5 + math.sin(a) * rad }
        end
        poly(r, c, th, pts)
    end
    I["heart"] = function(r, c, th)
        poly(r, c, th, { {0.5,0.82}, {0.18,0.50}, {0.18,0.32}, {0.30,0.22}, {0.42,0.24}, {0.5,0.34}, {0.58,0.24}, {0.70,0.22}, {0.82,0.32}, {0.82,0.50}, {0.5,0.82} })
    end
    I["flag"] = function(r, c, th)
        line(r, c, th, 0.24,0.86, 0.24,0.16); poly(r, c, th, { {0.24,0.18}, {0.80,0.22}, {0.70,0.40}, {0.80,0.56}, {0.24,0.56} })
    end
    I["bookmark"] = function(r, c, th)
        poly(r, c, th, { {0.26,0.16}, {0.74,0.16}, {0.74,0.84}, {0.50,0.66}, {0.26,0.84}, {0.26,0.16} })
    end
    I["play"] = function(r, c, th)
        poly(r, c, th, { {0.30,0.20}, {0.80,0.50}, {0.30,0.80}, {0.30,0.20} })
    end
    I["pause"] = function(r, c, th)
        line(r, c, th, 0.36,0.22, 0.36,0.78); line(r, c, th, 0.64,0.22, 0.64,0.78)
    end

    function Core.CreateIcon(name, size, color, parent)
        local key = tostring(name or "circle"):lower():gsub("[_%s]+", "-")
        local resolved = ALIASES[key] or key

        if not USE_PACK_ONLY and type(origCreateIcon) == "function" then
            if KEEP_ORIGINAL[resolved] or (type(Core.Icons) == "table" and Core.Icons[resolved]) then
                return origCreateIcon(resolved, size, color, parent)
            end
        end

        local px = tonumber(size) or 14
        local col = (typeof(color) == "Color3") and color or Color3.new(1, 1, 1)
        local th = math.max(1.2, px * 0.11)

        local root = Instance.new("Frame")
        root.Name = "Icon_" .. resolved
        root.Size = UDim2.fromOffset(px, px)
        root.BackgroundTransparency = 1
        root.BorderSizePixel = 0
        root.ZIndex = (typeof(parent) == "Instance" and parent:IsA("GuiObject")) and (parent.ZIndex + 1) or 1
        root.Parent = parent

        local draw = I[resolved] or I["circle"]
        draw(root, col, th)

        root:GetPropertyChangedSignal("ZIndex"):Connect(function()
            local r = vectorIcons[root]
            if not r then return end
            local z = root.ZIndex
            for _, f in ipairs(r.fills) do
                if f.Parent then f.ZIndex = z end
            end
        end)
        root.Destroying:Connect(function()
            vectorIcons[root] = nil
        end)

        return root
    end

    function Core.RecolorIcon(icon, color)
        if typeof(icon) ~= "Instance" or typeof(color) ~= "Color3" then return end
        local r = vectorIcons[icon]
        if r then
            for _, f in ipairs(r.fills) do
                if f.Parent then f.BackgroundColor3 = color end
            end
            for _, st in ipairs(r.strokes) do
                if st.Parent then st.Color = color end
            end
            return
        end
        if type(origRecolorIcon) == "function" then
            origRecolorIcon(icon, color)
        end
    end
end

local function notifyFallback(window, payload)
    if type(window.Notify) == "function" then
        window:Notify(payload)
    end
end

local function makeEmitter()
    local cbs = {}
    return {
        Connect = function(fn)
            if type(fn) == "function" then table.insert(cbs, fn) end
        end,
        Fire = function(...)
            for _, fn in ipairs(cbs) do
                task.spawn(fn, ...)
            end
        end,
    }
end

local function notifyDependents(list)
    if not list then return end
    for _, fn in ipairs(list) do
        pcall(fn)
    end
end

local function safeInvoke(fn, ...)
    if type(fn) == "function" then
        local ok, err = pcall(fn, ...)
        if not ok then
            warn("[ModernUI] Callback error:", err)
        end
    end
end

local function colorToHex(c)
    return ("#%02X%02X%02X"):format(
        math.clamp(math.floor(c.R * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.G * 255 + 0.5), 0, 255),
        math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
    )
end

local function hexToColor(str)
    if type(str) ~= "string" then return nil end
    local h = str:gsub("#", ""):gsub("%s+", "")
    if #h == 3 then
        h = h:sub(1, 1):rep(2) .. h:sub(2, 2):rep(2) .. h:sub(3, 3):rep(2)
    end
    if #h ~= 6 or h:match("[^%x]") then return nil end
    local r = tonumber(h:sub(1, 2), 16)
    local g = tonumber(h:sub(3, 4), 16)
    local b = tonumber(h:sub(5, 6), 16)
    return Color3.fromRGB(r, g, b)
end

local function roundStep(val, minV, maxV, step)
    local s = (step and step > 0) and step or 1
    local snapped = math.floor((val - minV) / s + 0.5) * s + minV
    local clamped = math.clamp(snapped, minV, maxV)
    return math.floor(clamped * 10000 + 0.5) / 10000
end

local function fmtNumber(val, step)
    if step and step < 1 then
        local decimals = 1
        local sStr = tostring(step)
        local dot = sStr:find("%.")
        if dot then decimals = math.min(4, #sStr - dot) end
        return string.format("%." .. decimals .. "f", val)
    end
    return tostring(math.floor(val + 0.5))
end

local function makePopupShell(window, anchor, popW, popH, onDismiss)
    local themeCtrl = window._theme
    local overlay = window._overlayRoot
    local closed = false

    local catcher = Core.New("TextButton", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 61,
        Parent = overlay,
    })

    local ap, as = anchor.AbsolutePosition, anchor.AbsoluteSize
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    local px = math.clamp(ap.X + as.X - popW, 6, math.max(6, vp.X - popW - 6))
    if popW >= as.X then
        px = math.clamp(ap.X, 6, math.max(6, vp.X - popW - 6))
    end
    local py = ap.Y + as.Y + 4
    if py + popH > vp.Y - 8 then
        py = math.max(8, ap.Y - popH - 4)
    end

    local popup = Core.New("Frame", {
        Position = UDim2.fromOffset(px, py),
        Size = UDim2.fromOffset(popW, popH),
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 65,
        Parent = overlay,
    })
    themeCtrl:Bind(popup, "BackgroundColor3", "Elevated")
    Core.Corner(popup, 9)
    local ps = Core.Stroke(popup, themeCtrl.Colors.Stroke, 1, 0.3)
    themeCtrl:Bind(ps, "Color", "Stroke")

    local pScale = Core.New("UIScale", { Scale = 0.94, Parent = popup })
    Core.Tween(pScale, "Instant", { Scale = 1 })

    local function close()
        if closed then return end
        closed = true
        if window._activePopup == close then window._activePopup = nil end
        if catcher.Parent then catcher:Destroy() end
        if popup.Parent then popup:Destroy() end
        if onDismiss then pcall(onDismiss) end
    end

    catcher.MouseButton1Click:Connect(close)
    window:_SetPopup(close)
    return popup, close
end

-- ============================================================================
-- 11. Control Builder Injection (Attached to Tabs, Sections, Groups & DepBoxes)
-- ============================================================================

function Library._AttachControls(container, window)
    local themeCtrl = window._theme
    local maid = window._maid
    local tabRef = container._tab or container
    local parentFrame = container._frame
    local sectionRef = container._sectionRef

    local function nextOrder()
        if container._NextOrder then return container:_NextOrder() end
        if tabRef._NextOrder then return tabRef:_NextOrder() end
        return 0
    end

    local function track(frame, searchText)
        if tabRef and tabRef._TrackItem then
            return tabRef:_TrackItem(frame, searchText, sectionRef)
        end
        return { frame = frame, searchText = tostring(searchText or ""):lower(), manualVisible = true }
    end

    local function makeBase(frame, trackRec, onDestroy)
        local locked = false
        local lockOverlay = nil
        local handle = { _dependents = {} }

        function handle._IsLocked() return locked end

        function handle.Lock(reason)
            locked = true
            if not lockOverlay and frame.Parent then
                lockOverlay = Core.New("TextButton", {
                    Name = "LockOverlay",
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Color3.new(0, 0, 0),
                    BackgroundTransparency = 0.42,
                    Text = "",
                    AutoButtonColor = false,
                    ZIndex = (frame.ZIndex or 12) + 8,
                    Parent = frame,
                })
                Core.Corner(lockOverlay, 8)
                local row = Core.New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromOffset(0, 18),
                    BackgroundTransparency = 1,
                    ZIndex = lockOverlay.ZIndex + 1,
                    Parent = lockOverlay,
                })
                Core.New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 5),
                    Parent = row,
                })
                Core.CreateIcon("lock", 12, Color3.fromRGB(235, 238, 246), row).ZIndex = lockOverlay.ZIndex + 1
                local lTxt = Core.New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.X,
                    Size = UDim2.fromScale(0, 1),
                    BackgroundTransparency = 1,
                    Text = Core.Loc(reason or "Locked"),
                    ZIndex = lockOverlay.ZIndex + 1,
                    Parent = row,
                })
                Core.ApplyFont(lTxt, "Bold", 11, Color3.fromRGB(235, 238, 246))
            elseif lockOverlay then
                lockOverlay.Visible = true
                local lTxt = lockOverlay:FindFirstChildWhichIsA("TextLabel", true)
                if lTxt and reason then lTxt.Text = Core.Loc(reason) end
            end
        end

        function handle.Unlock()
            locked = false
            if lockOverlay then lockOverlay.Visible = false end
        end

        function handle.SetVisible(v)
            local vis = v == true
            if trackRec then trackRec.manualVisible = vis end
            if frame and frame.Parent then
                local q = window._searchQuery or ""
                if q == "" then
                    frame.Visible = vis
                else
                    local hit = trackRec and (trackRec.searchText:find(q, 1, true) ~= nil)
                    frame.Visible = vis and (hit ~= false)
                end
            end
        end

        function handle.Destroy()
            if onDestroy then pcall(onDestroy) end
            if frame and frame.Parent then frame:Destroy() end
        end

        return handle
    end

    local function makeCard(height, searchText, tooltip, isButton, bgToken)
        local className = isButton and "TextButton" or "Frame"
        local card = Core.New(className, {
            Size = UDim2.new(1, 0, 0, height),
            AutomaticSize = (height == 0) and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundTransparency = 0.12,
            BorderSizePixel = 0,
            LayoutOrder = nextOrder(),
            ZIndex = 12,
            Parent = parentFrame,
        })
        if isButton then
            card.Text = ""
            card.AutoButtonColor = false
            card.ClipsDescendants = true
        end
        themeCtrl:Bind(card, "BackgroundColor3", bgToken or "Card")
        Core.Corner(card, 8)
        local st = Core.Stroke(card, themeCtrl.Colors.StrokeSoft, 1, 0.45)
        themeCtrl:Bind(st, "Color", "StrokeSoft")
        local rec = track(card, searchText)
        if tooltip then window:_BindTooltip(card, tooltip) end
        return card, st, rec
    end

    -- ========================================================================
    -- Display Controls: Label, Paragraph, Tag, Divider, ProgressBar, Code, Discord
    -- ========================================================================

    function container:CreateLabel(cfg)
        cfg = type(cfg) == "table" and cfg or { Text = tostring(cfg or "") }
        local lbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            RichText = true,
            TextWrapped = true,
            Text = Core.Loc(cfg.Text or ""),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = nextOrder(),
            ZIndex = 13,
            Parent = parentFrame,
        })
        Core.ApplyFont(lbl, cfg.Bold and "Bold" or "Regular", cfg.Size or 12, themeCtrl.Colors.SubText)
        themeCtrl:Bind(lbl, "TextColor3", cfg.Bold and "Text" or "SubText")
        local rec = track(lbl, cfg.Text or "")
        local h = makeBase(lbl, rec)
        h.SetText = function(t)
            lbl.Text = Core.Loc(t)
            rec.searchText = tostring(t or ""):lower()
        end
        h.GetText = function() return lbl.Text end
        return h
    end
    function container:AddLabel(text) return self:CreateLabel({ Text = text }) end

    function container:CreateParagraph(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local tText = tostring(cfg.Title or "")
        local cText = tostring(cfg.Content or "")
        local card, _, rec = makeCard(0, tText .. " " .. cText, cfg.Tooltip, false)
        Core.Pad(card, 9, 9, 11, 11)
        Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 3), Parent = card })

        local titleLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            RichText = true,
            TextWrapped = true,
            Text = Core.Loc(tText),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(titleLbl, "Bold", 13, themeCtrl.Colors.Text)
        themeCtrl:Bind(titleLbl, "TextColor3", "Text")

        local bodyLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            RichText = true,
            TextWrapped = true,
            Text = Core.Loc(cText),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(bodyLbl, "Regular", 12, themeCtrl.Colors.SubText)
        themeCtrl:Bind(bodyLbl, "TextColor3", "SubText")

        local h = makeBase(card, rec)
        h.SetTitle = function(t)
            titleLbl.Text = Core.Loc(t)
            rec.searchText = (tostring(t or "") .. " " .. bodyLbl.Text):lower()
        end
        h.SetContent = function(c)
            bodyLbl.Text = Core.Loc(c)
            rec.searchText = (titleLbl.Text .. " " .. tostring(c or "")):lower()
        end
        h.GetTitle = function() return titleLbl.Text end
        h.GetContent = function() return bodyLbl.Text end
        return h
    end
    function container:AddParagraph(title, content)
        return self:CreateParagraph({ Title = title, Content = content })
    end

    function container:CreateTag(cfg)
        cfg = type(cfg) == "table" and cfg or { Text = tostring(cfg or "Tag") }
        local hasCustomColor = typeof(cfg.Color) == "Color3"
        local row = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 22),
            BackgroundTransparency = 1,
            LayoutOrder = nextOrder(),
            ZIndex = 12,
            Parent = parentFrame,
        })
        local pill = Core.New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromOffset(0, 22),
            BackgroundColor3 = hasCustomColor and cfg.Color or themeCtrl.Colors.Accent,
            BackgroundTransparency = 0.14,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = row,
        })
        Core.Corner(pill, 11)
        Core.Pad(pill, 0, 0, 10, 10)
        local lbl = Core.New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            Size = UDim2.fromScale(0, 1),
            BackgroundTransparency = 1,
            Text = Core.Loc(cfg.Text or "Tag"),
            ZIndex = 14,
            Parent = pill,
        })
        if hasCustomColor then
            local lum = 0.299 * cfg.Color.R + 0.587 * cfg.Color.G + 0.114 * cfg.Color.B
            Core.ApplyFont(lbl, "Bold", 11, lum > 0.6 and Color3.fromRGB(16, 15, 15) or Color3.new(1, 1, 1))
        else
            themeCtrl:Bind(pill, "BackgroundColor3", "Accent")
            Core.ApplyFont(lbl, "Bold", 11, themeCtrl.Colors.AccentText)
            themeCtrl:Bind(lbl, "TextColor3", "AccentText")
        end
        local rec = track(row, cfg.Text or "")
        local h = makeBase(row, rec)
        h.SetText = function(t) lbl.Text = Core.Loc(t); rec.searchText = tostring(t or ""):lower() end
        h.SetColor = function(c)
            if type(themeCtrl.Unbind) == "function" then
                themeCtrl:Unbind(pill, "BackgroundColor3")
                themeCtrl:Unbind(lbl, "TextColor3")
            end
            Core.Tween(pill, "Fast", { BackgroundColor3 = c })
            local lum = 0.299 * c.R + 0.587 * c.G + 0.114 * c.B
            lbl.TextColor3 = lum > 0.6 and Color3.fromRGB(16, 15, 15) or Color3.new(1, 1, 1)
        end
        return h
    end
    function container:AddTag(text, color) return self:CreateTag({ Text = text, Color = color }) end

    function container:AddDivider()
        local wrap = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 8),
            BackgroundTransparency = 1,
            LayoutOrder = nextOrder(),
            ZIndex = 12,
            Parent = parentFrame,
        })
        local line = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 0.4,
            BorderSizePixel = 0,
            ZIndex = 12,
            Parent = wrap,
        })
        themeCtrl:Bind(line, "BackgroundColor3", "StrokeSoft")
        return makeBase(wrap, track(wrap, ""))
    end

    function container:CreateProgressBar(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local labelTxt = tostring(cfg.Name or "Progress")
        local suffix = cfg.Suffix or "%"
        local value = math.clamp(tonumber(cfg.Default) or 0, 0, 100)
        local card, _, rec = makeCard(46, labelTxt, cfg.Tooltip, false)
        Core.Pad(card, 7, 8, 11, 11)

        local topLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, -46, 0, 16),
            BackgroundTransparency = 1,
            Text = Core.Loc(labelTxt),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(topLbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(topLbl, "TextColor3", "Text")

        local pctLbl = Core.New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(44, 16),
            BackgroundTransparency = 1,
            Text = ("%d%s"):format(math.floor(value + 0.5), suffix),
            TextXAlignment = Enum.TextXAlignment.Right,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(pctLbl, "Bold", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(pctLbl, "TextColor3", "SubText")

        local barBg = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 7),
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(barBg, "BackgroundColor3", "InputBg")
        Core.Corner(barBg, 4)

        local fill = Core.New("Frame", {
            Size = UDim2.new(value / 100, 0, 1, 0),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = barBg,
        })
        themeCtrl:Bind(fill, "BackgroundColor3", "Accent")
        Core.Corner(fill, 4)

        local sp = Core.Spring.new(value, 240, 26, function(v)
            fill.Size = UDim2.new(math.clamp(v, 0, 100) / 100, 0, 1, 0)
        end)

        local h = makeBase(card, rec, function() sp:Destroy() end)
        h.SetValue = function(v)
            value = math.clamp(tonumber(v) or 0, 0, 100)
            pctLbl.Text = ("%d%s"):format(math.floor(value + 0.5), suffix)
            sp:SetTarget(value)
        end
        h.GetValue = function() return value end
        h.SetLabel = function(t) topLbl.Text = Core.Loc(t); rec.searchText = tostring(t or ""):lower() end
        return h
    end
    function container:AddProgressBar(label, value, suffix)
        return self:CreateProgressBar({ Name = label, Default = value, Suffix = suffix })
    end

    function container:CreateCode(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local title = tostring(cfg.Title or "Code")
        local codeStr = tostring(cfg.Code or "")
        local card, _, rec = makeCard(0, title .. " " .. codeStr, cfg.Tooltip, false)
        Core.Pad(card, 8, 9, 10, 10)
        Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 6), Parent = card })

        local head = Core.New("Frame", { Size = UDim2.new(1, 0, 0, 20), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 13, Parent = card })
        local tLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, -60, 1, 0),
            BackgroundTransparency = 1,
            Text = Core.Loc(title),
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 13,
            Parent = head,
        })
        Core.ApplyFont(tLbl, "Bold", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(tLbl, "TextColor3", "SubText")

        local copyBtn = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(52, 20),
            BackgroundTransparency = 0.25,
            Text = "Copy",
            AutoButtonColor = false,
            ClipsDescendants = true,
            ZIndex = 14,
            Parent = head,
        })
        themeCtrl:Bind(copyBtn, "BackgroundColor3", "Elevated")
        Core.ApplyFont(copyBtn, "Bold", 10, themeCtrl.Colors.Text)
        themeCtrl:Bind(copyBtn, "TextColor3", "Text")
        Core.Corner(copyBtn, 5)

        local codeBox = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(codeBox, "BackgroundColor3", "InputBg")
        Core.Corner(codeBox, 6)
        Core.Pad(codeBox, 7, 7, 9, 9)

        local codeLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextWrapped = true,
            Text = codeStr,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 14,
            Parent = codeBox,
        })
        Core.ApplyFont(codeLbl, "Mono", 11, themeCtrl.Colors.Text)
        themeCtrl:Bind(codeLbl, "TextColor3", "Text")

        maid:Add(copyBtn.MouseButton1Click:Connect(function()
            Core.Ripple(copyBtn, themeCtrl.Colors.Text, nil, themeCtrl.Colors.Elevated)
            local ok = Core.SafeCopy(codeStr)
            copyBtn.Text = ok and "Copied!" or "N/A"
            task.delay(1.4, function() if copyBtn.Parent then copyBtn.Text = "Copy" end end)
            notifyFallback(window, {
                Title = ok and "Copied Code" or "Clipboard N/A",
                Message = ok and "Snippet copied to clipboard." or "setclipboard unavailable.",
                Type = ok and "success" or "warning",
                Duration = 2,
            })
        end))

        local h = makeBase(card, rec)
        h.SetCode = function(s) codeStr = tostring(s or ""); codeLbl.Text = codeStr end
        h.GetCode = function() return codeStr end
        return h
    end

    function container:CreateDiscord(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Community")
        local invite = tostring(cfg.Invite or "")
        local desc = tostring(cfg.Description or invite)
        local discordColor = Color3.fromRGB(88, 101, 242)
        local card, _, rec = makeCard(0, name .. " " .. desc, cfg.Tooltip, false)
        Core.Pad(card, 9, 9, 11, 11)

        local left = Core.New("Frame", { Size = UDim2.new(1, -108, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 13, Parent = card })
        Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = left })
        local nLbl = Core.New("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = Core.Loc(name), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 1, ZIndex = 13, Parent = left })
        Core.ApplyFont(nLbl, "Bold", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(nLbl, "TextColor3", "Text")
        local dLbl = Core.New("TextLabel", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, TextWrapped = true, Text = Core.Loc(desc), TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = 2, ZIndex = 13, Parent = left })
        Core.ApplyFont(dLbl, "Regular", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(dLbl, "TextColor3", "SubText")

        local joinBtn = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(96, 28),
            BackgroundColor3 = discordColor,
            Text = Core.Loc(cfg.ButtonText or "Copy Invite"),
            AutoButtonColor = false,
            ClipsDescendants = true,
            ZIndex = 14,
            Parent = card,
        })
        Core.ApplyFont(joinBtn, "Bold", 11, Color3.new(1, 1, 1))
        Core.Corner(joinBtn, 7)

        maid:Add(joinBtn.MouseButton1Click:Connect(function()
            Core.Ripple(joinBtn, Color3.new(1, 1, 1), nil, discordColor)
            local ok = Core.SafeCopy(invite)
            notifyFallback(window, {
                Title = ok and "Invite Copied" or "Invite Link",
                Message = ok and invite or ("Copy manually: " .. invite),
                Type = ok and "success" or "info",
                Duration = 3,
            })
        end))

        return makeBase(card, rec)
    end

    -- ========================================================================
    -- Image & Current Game Card (rbxthumb:// + MarketplaceService)
    -- ========================================================================

    function container:CreateImage(cfg)
        cfg = type(cfg) == "table" and cfg or { Image = tostring(cfg or "") }
        local imgUrl = tostring(cfg.Image or "")
        local imgH = tonumber(cfg.Height) or 140
        local caption = (cfg.Caption and cfg.Caption ~= "") and tostring(cfg.Caption) or nil

        local card, _, rec = makeCard(0, caption or "Image", cfg.Tooltip, false)
        Core.Pad(card, 8, 8, 9, 9)
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            Parent = card,
        })

        local img = Core.New("ImageLabel", {
            Size = UDim2.new(1, 0, 0, imgH),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            Image = imgUrl,
            ScaleType = cfg.ScaleType or Enum.ScaleType.Crop,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(img, "BackgroundColor3", "InputBg")
        Core.Corner(img, tonumber(cfg.CornerRadius) or 6)

        local capLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextWrapped = true,
            Text = caption and Core.Loc(caption) or "",
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = caption ~= nil,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(capLbl, "Regular", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(capLbl, "TextColor3", "SubText")

        local h = makeBase(card, rec)
        h.SetImage = function(url) img.Image = tostring(url or "") end
        h.GetImage = function() return img.Image end
        h.SetCaption = function(t)
            local txt = (t and t ~= "") and tostring(t) or nil
            capLbl.Visible = txt ~= nil
            capLbl.Text = txt and Core.Loc(txt) or ""
            rec.searchText = tostring(txt or "Image"):lower()
        end
        h.SetHeight = function(px)
            img.Size = UDim2.new(1, 0, 0, tonumber(px) or imgH)
        end
        return h
    end
    function container:AddImage(image, height, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateImage({
            Image = image,
            Height = height,
            Caption = opts.Caption,
            ScaleType = opts.ScaleType,
            CornerRadius = opts.CornerRadius,
            Tooltip = opts.Tooltip,
        })
    end

function container:CreateGameCard(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local MarketplaceService = game:GetService("MarketplaceService")
        local TeleportService = game:GetService("TeleportService")
        local HttpService = game:GetService("HttpService")
        local RunService = game:GetService("RunService")
        local StatsService = game:GetService("Stats")
        local Players = game:GetService("Players")
        local localPlayer = Players.LocalPlayer

        local isCurrentGame = (cfg.PlaceId == nil and cfg.GameId == nil)
        local placeId = tonumber(cfg.PlaceId) or (isCurrentGame and game.PlaceId or 0)
        local gameId = tonumber(cfg.GameId) or (isCurrentGame and game.GameId or 0)
        local showBanner = cfg.ShowBanner ~= false
        local bannerH = tonumber(cfg.BannerHeight) or 112
        local iconSize = tonumber(cfg.IconSize) or 60
        local iconPad = 3
        local iconTotal = iconSize + iconPad * 2
        local iconOverlap = showBanner and math.floor(iconTotal * 0.56) or 0
        local showMeta = cfg.ShowMeta ~= false
        local showPills = cfg.ShowPills ~= false
        local showActions = cfg.ShowActions ~= false
        local labels = type(cfg.Labels) == "table" and cfg.Labels or {}

        local function getLabel(key, fallback)
            return Core.Loc(labels[key] or fallback)
        end

        local card, _, rec = makeCard(0, "game server place jobid ping fps", cfg.Tooltip, false)

        -- Vertical stack holds banner + body so AutomaticSize.Y wraps cleanly
        local stack = Core.New("Frame", {
            Name = "CardStack",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 12,
            Parent = card,
        })
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 0),
            Parent = stack,
        })

        -- 1. Full-bleed banner with rounded top corners & flat bottom edge (no seam)
        local banner = nil
        if showBanner then
            local bannerClip = Core.New("Frame", {
                Name = "BannerClip",
                Size = UDim2.new(1, 0, 0, bannerH),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                LayoutOrder = 1,
                ZIndex = 13,
                Parent = stack,
            })
            banner = Core.New("ImageLabel", {
                Size = UDim2.new(1, 0, 0, bannerH + 10),
                BackgroundTransparency = 0.15,
                BorderSizePixel = 0,
                Image = "",
                ScaleType = Enum.ScaleType.Crop,
                ZIndex = 13,
                Parent = bannerClip,
            })
            themeCtrl:Bind(banner, "BackgroundColor3", "InputBg")
            Core.Corner(banner, 8)

            local bannerFade = Core.New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0.55, 0),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ZIndex = 14,
                Parent = bannerClip,
            })
            themeCtrl:Bind(bannerFade, "BackgroundColor3", "Card")
            Core.New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(1, 0.18),
                }),
                Parent = bannerFade,
            })
        end

        -- 2. Overlapping rounded-square game icon (sibling of stack so UIListLayout ignores it)
        local iconY = showBanner and (bannerH - iconOverlap) or 10
        local iconWrap = Core.New("Frame", {
            Name = "GameIconWrap",
            Position = UDim2.fromOffset(12, iconY),
            Size = UDim2.fromOffset(iconTotal, iconTotal),
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = card,
        })
        themeCtrl:Bind(iconWrap, "BackgroundColor3", "Card")
        Core.Corner(iconWrap, 14)
        local iconStroke = Core.Stroke(iconWrap, themeCtrl.Colors.Stroke, 1.5, 0.28)
        themeCtrl:Bind(iconStroke, "Color", "Stroke")

        local iconImg = Core.New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(iconSize, iconSize),
            BackgroundTransparency = 0.1,
            BorderSizePixel = 0,
            Image = "",
            ScaleType = Enum.ScaleType.Crop,
            ZIndex = 16,
            Parent = iconWrap,
        })
        themeCtrl:Bind(iconImg, "BackgroundColor3", "InputBg")
        Core.Corner(iconImg, 11)

        -- 3. Card body (header info, live pills, quick-action buttons)
        local bodyTopPad = showBanner and 8 or 10
        local body = Core.New("Frame", {
            Name = "Body",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = stack,
        })
        Core.Pad(body, bodyTopPad, 12, 12, 12)
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            Parent = body,
        })

        -- 3a. Title + Server Type / PlaceId / JobId aligned beside overlapping icon
        local infoMinH = showBanner
            and math.max(0, (iconTotal - iconOverlap) - bodyTopPad)
            or iconTotal

        local infoRow = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = body,
        })
        if infoMinH > 0 then
            Core.New("UISizeConstraint", {
                MinSize = Vector2.new(0, infoMinH),
                Parent = infoRow,
            })
        end

        local textCol = Core.New("Frame", {
            Position = UDim2.fromOffset(iconTotal + 10, 0),
            Size = UDim2.new(1, -(iconTotal + 10), 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = infoRow,
        })
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 2),
            Parent = textCol,
        })

        local titleLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            TextWrapped = true,
            Text = "",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 14,
            Parent = textCol,
        })
        Core.ApplyFont(titleLbl, "Bold", 14, themeCtrl.Colors.Text)
        themeCtrl:Bind(titleLbl, "TextColor3", "Text")

        local subLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 14),
            BackgroundTransparency = 1,
            Text = "",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Visible = showMeta,
            LayoutOrder = 2,
            ZIndex = 14,
            Parent = textCol,
        })
        Core.ApplyFont(subLbl, "Regular", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(subLbl, "TextColor3", "SubText")

        local jobLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 13),
            BackgroundTransparency = 1,
            Text = "",
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Visible = showMeta,
            LayoutOrder = 3,
            ZIndex = 14,
            Parent = textCol,
        })
        Core.ApplyFont(jobLbl, "Regular", 10, themeCtrl.Colors.Muted)
        themeCtrl:Bind(jobLbl, "TextColor3", "Muted")

        -- 3b. Live status pills row (Players | Ping | FPS + Uptime)
        local playersLbl, pingLbl, pingDot, fpsLbl, fpsDot
        local COLOR_GOOD = Color3.fromRGB(52, 211, 153)
        local COLOR_WARN = Color3.fromRGB(251, 191, 36)
        local COLOR_BAD  = Color3.fromRGB(248, 113, 113)

        local function makePill(parent, dotColor, initialText, order)
            local pill = Core.New("Frame", {
                Size = UDim2.new(1 / 3, -4, 0, 28),
                BackgroundTransparency = 0.08,
                BorderSizePixel = 0,
                LayoutOrder = order,
                ZIndex = 13,
                Parent = parent,
            })
            themeCtrl:Bind(pill, "BackgroundColor3", "Elevated")
            Core.Corner(pill, 9)
            local ps = Core.Stroke(pill, themeCtrl.Colors.StrokeSoft, 1, 0.42)
            themeCtrl:Bind(ps, "Color", "StrokeSoft")
            Core.Pad(pill, 0, 0, 9, 7)

            local dot = Core.New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(7, 7),
                BackgroundColor3 = dotColor,
                BorderSizePixel = 0,
                ZIndex = 14,
                Parent = pill,
            })
            Core.Corner(dot, 4)

            local lbl = Core.New("TextLabel", {
                Position = UDim2.fromOffset(13, 0),
                Size = UDim2.new(1, -13, 1, 0),
                BackgroundTransparency = 1,
                Text = initialText,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                ZIndex = 14,
                Parent = pill,
            })
            Core.ApplyFont(lbl, "Bold", 10, themeCtrl.Colors.Text)
            themeCtrl:Bind(lbl, "TextColor3", "Text")
            return lbl, dot
        end

        if showPills then
            local pillsRow = Core.New("Frame", {
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                ZIndex = 13,
                Parent = body,
            })
            Core.New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 6),
                Parent = pillsRow,
            })
            playersLbl = makePill(pillsRow, COLOR_GOOD, "0/0 " .. getLabel("Players", "Players"), 1)
            pingLbl, pingDot = makePill(pillsRow, COLOR_GOOD, getLabel("Ping", "Ping") .. ": --ms", 2)
            fpsLbl, fpsDot = makePill(pillsRow, themeCtrl.Colors.Muted, getLabel("FPS", "FPS") .. ": -- | 00:00", 3)
        end

        -- Helper functions for built-in server actions
        local hopping = false

        local function safeHttpGet(url)
            local ok, res = pcall(function()
                return game:HttpGet(url)
            end)
            if ok and type(res) == "string" and res ~= "" then
                return res
            end
            return nil
        end

        local function fetchServers(sortOrder)
            local url = ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=%s&excludeFullGames=true&limit=100")
                :format(placeId, sortOrder or "Desc")
            local raw = safeHttpGet(url)
            if not raw then return nil end
            local ok, decoded = pcall(function()
                return HttpService:JSONDecode(raw)
            end)
            if ok and type(decoded) == "table" and type(decoded.data) == "table" then
                return decoded.data
            end
            return nil
        end

        local function teleportInstance(targetPlaceId, serverId)
            local ok, err = pcall(function()
                if serverId and serverId ~= "" then
                    TeleportService:TeleportToPlaceInstance(targetPlaceId, serverId, localPlayer)
                else
                    TeleportService:Teleport(targetPlaceId, localPlayer)
                end
            end)
            if not ok then
                notifyFallback(window, {
                    Title = "Teleport Failed",
                    Message = tostring(err),
                    Type = "warning",
                    Duration = 3,
                })
            end
        end

        local function handleRejoin()
            if type(cfg.OnRejoin) == "function" then
                safeInvoke(cfg.OnRejoin, placeId, game.JobId)
                return
            end
            if placeId <= 0 then
                notifyFallback(window, { Title = "Rejoin", Message = "Unpublished place.", Type = "warning", Duration = 2.5 })
                return
            end
            notifyFallback(window, { Title = getLabel("Rejoin", "Rejoin"), Message = "Rejoining server...", Type = "info", Duration = 2.5 })
            if isCurrentGame and game.JobId ~= "" then
                teleportInstance(placeId, game.JobId)
            else
                teleportInstance(placeId, nil)
            end
        end

        local function handleLobby()
            if type(cfg.OnLobby) == "function" then
                safeInvoke(cfg.OnLobby, placeId, gameId)
                return
            end
            local lobbyId = tonumber(cfg.LobbyPlaceId)
            if not lobbyId and gameId > 0 then
                local raw = safeHttpGet(("https://games.roblox.com/v1/games?universeIds=%d"):format(gameId))
                if raw then
                    local ok, decoded = pcall(function() return HttpService:JSONDecode(raw) end)
                    local entry = ok and type(decoded) == "table" and type(decoded.data) == "table" and decoded.data[1]
                    if entry and tonumber(entry.rootPlaceId) then
                        lobbyId = tonumber(entry.rootPlaceId)
                    end
                end
            end
            if lobbyId and lobbyId > 0 then
                if lobbyId == game.PlaceId then
                    notifyFallback(window, { Title = getLabel("Lobby", "Lobby"), Message = "Already in the lobby place.", Type = "info", Duration = 2.5 })
                    return
                end
                notifyFallback(window, { Title = getLabel("Lobby", "Lobby"), Message = "Teleporting to lobby...", Type = "info", Duration = 2.5 })
                teleportInstance(lobbyId, nil)
            else
                notifyFallback(window, {
                    Title = getLabel("Lobby", "Lobby"),
                    Message = "Set LobbyPlaceId or OnLobby callback.",
                    Type = "warning",
                    Duration = 3,
                })
            end
        end

        local function handleHop(lowPop)
            if lowPop and type(cfg.OnLowServer) == "function" then
                safeInvoke(cfg.OnLowServer, placeId)
                return
            elseif (not lowPop) and type(cfg.OnHop) == "function" then
                safeInvoke(cfg.OnHop, placeId)
                return
            end
            if hopping then return end
            if placeId <= 0 then
                notifyFallback(window, { Title = "Server Hop", Message = "Unpublished place.", Type = "warning", Duration = 2.5 })
                return
            end
            hopping = true
            local title = lowPop and getLabel("LowServer", "Low SV") or getLabel("Hop", "Hop SV")
            notifyFallback(window, { Title = title, Message = "Searching public servers...", Type = "info", Duration = 2.5 })

            task.spawn(function()
                local list = fetchServers(lowPop and "Asc" or "Desc")
                hopping = false
                if not list then
                    notifyFallback(window, {
                        Title = title,
                        Message = "Could not query servers (HttpGet unavailable or rate-limited).",
                        Type = "warning",
                        Duration = 3,
                    })
                    return
                end
                local candidates = {}
                for _, srv in ipairs(list) do
                    local id = srv.id
                    local playing = tonumber(srv.playing) or 0
                    local maxP = tonumber(srv.maxPlayers) or 0
                    if id and id ~= game.JobId and playing > 0 and maxP > playing then
                        table.insert(candidates, srv)
                    end
                end
                if #candidates == 0 then
                    notifyFallback(window, { Title = title, Message = "No other open servers found.", Type = "warning", Duration = 3 })
                    return
                end
                local chosen
                if lowPop then
                    table.sort(candidates, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
                    chosen = candidates[1]
                else
                    chosen = candidates[math.random(1, #candidates)]
                end
                teleportInstance(placeId, chosen.id)
            end)
        end

        local function handleCopyJobId()
            if type(cfg.OnCopyJobId) == "function" then
                safeInvoke(cfg.OnCopyJobId, game.JobId)
                return
            end
            local jid = game.JobId
            if jid == "" then
                notifyFallback(window, { Title = "JobId", Message = "Unavailable in local Studio session.", Type = "warning", Duration = 2.5 })
                return
            end
            local ok = Core.SafeCopy(jid)
            notifyFallback(window, {
                Title = ok and "JobId Copied" or "Clipboard N/A",
                Message = ok and jid or "setclipboard unavailable.",
                Type = ok and "success" or "warning",
                Duration = 2.5,
            })
        end

        -- 3c. Quick-action icon tiles row (5 tiles matching screenshot)
        local actionIcons = {}
        local defaultActions = {
            { Name = getLabel("Rejoin", "Rejoin"),       Icon = "refresh-cw", Callback = handleRejoin },
            { Name = getLabel("Lobby", "Lobby"),         Icon = "home",       Callback = handleLobby },
            { Name = getLabel("Hop", "Hop SV"),          Icon = "shuffle",    Callback = function() handleHop(false) end },
            { Name = getLabel("LowServer", "Low SV"),    Icon = "users",      Callback = function() handleHop(true) end },
            { Name = getLabel("JobId", "Job ID"),        Icon = "copy",       Callback = handleCopyJobId },
        }
        local actions = (type(cfg.Actions) == "table") and cfg.Actions or defaultActions

        local alive = true
        local conns = {}

        if showActions and #actions > 0 then
            local gap = 6
            local n = #actions
            local offsetLoss = math.floor(((n - 1) * gap) / n + 0.5)

            local actionsRow = Core.New("Frame", {
                Size = UDim2.new(1, 0, 0, 56),
                BackgroundTransparency = 1,
                LayoutOrder = 3,
                ZIndex = 13,
                Parent = body,
            })
            Core.New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, gap),
                Parent = actionsRow,
            })

            for idx, act in ipairs(actions) do
                local btn = Core.New("TextButton", {
                    Size = UDim2.new(1 / n, -offsetLoss, 1, 0),
                    BackgroundTransparency = 0.08,
                    BorderSizePixel = 0,
                    Text = "",
                    AutoButtonColor = false,
                    ClipsDescendants = true,
                    LayoutOrder = idx,
                    ZIndex = 13,
                    Parent = actionsRow,
                })
                themeCtrl:Bind(btn, "BackgroundColor3", "Elevated")
                Core.Corner(btn, 9)
                local bs = Core.Stroke(btn, themeCtrl.Colors.StrokeSoft, 1, 0.42)
                themeCtrl:Bind(bs, "Color", "StrokeSoft")

                local inner = Core.New("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    ZIndex = 14,
                    Parent = btn,
                })
                Core.New("UIListLayout", {
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 5),
                    Parent = inner,
                })

                local ic = Core.CreateIcon(act.Icon or "circle", 16, themeCtrl.Colors.Text, inner)
                ic.LayoutOrder = 1
                ic.ZIndex = 15
                table.insert(actionIcons, ic)

                local lbl = Core.New("TextLabel", {
                    Size = UDim2.new(1, -6, 0, 14),
                    BackgroundTransparency = 1,
                    Text = Core.Loc(tostring(act.Name or "")),
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    LayoutOrder = 2,
                    ZIndex = 15,
                    Parent = inner,
                })
                Core.ApplyFont(lbl, "Medium", 10, themeCtrl.Colors.SubText)
                themeCtrl:Bind(lbl, "TextColor3", "SubText")

                local isHovered = false
                table.insert(conns, btn.MouseEnter:Connect(function()
                    isHovered = true
                    Core.Tween(btn, "Fast", { BackgroundColor3 = themeCtrl.Colors.CardHover })
                end))
                table.insert(conns, btn.MouseLeave:Connect(function()
                    isHovered = false
                    Core.Tween(btn, "Fast", { BackgroundColor3 = themeCtrl.Colors.Elevated })
                end))
                table.insert(conns, btn.InputBegan:Connect(function(inp)
                    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                        local c = themeCtrl.Colors
                        Core.Ripple(btn, c.Text, inp.Position, isHovered and c.CardHover or c.Elevated)
                    end
                end))
                table.insert(conns, btn.MouseButton1Click:Connect(function()
                    safeInvoke(act.Callback)
                end))
            end
        end

        -- Keep action icons and neutral FPS dot synced with theme changes
        themeCtrl:OnChange(function(_, c)
            if not alive then return end
            for _, ic in ipairs(actionIcons) do
                if ic and ic.Parent then Core.RecolorIcon(ic, c.Text) end
            end
            if fpsDot and fpsDot.Parent then
                fpsDot.BackgroundColor3 = c.Muted
            end
        end)

        -- Metadata & live stats updaters
        local reqGen = 0
        local startClock = os.clock()
        local frameCount = 0
        local elapsed = 0

        local function getServerType()
            if not isCurrentGame then return "Remote Experience" end
            if game.PrivateServerId ~= "" then
                return (game.PrivateServerOwnerId ~= 0) and "Private Server" or "Reserved Server"
            end
            if RunService:IsStudio() and game.JobId == "" then
                return "Studio Server"
            end
            return "Public Server"
        end

        local function readPingMs()
            local ok, val = pcall(function()
                return StatsService.Network.ServerStatsItem["Data Ping"]:GetValue()
            end)
            if ok and type(val) == "number" then
                return math.max(0, math.floor(val + 0.5))
            end
            if localPlayer then
                local ok2, netPing = pcall(function() return localPlayer:GetNetworkPing() end)
                if ok2 and type(netPing) == "number" then
                    return math.max(0, math.floor(netPing * 1000 + 0.5))
                end
            end
            return 0
        end

        local function updatePlayers(leaving)
            if not playersLbl or not alive or not playersLbl.Parent then return end
            local count = math.max(0, #Players:GetPlayers() - (leaving and 1 or 0))
            playersLbl.Text = ("%d/%d %s"):format(count, Players.MaxPlayers, getLabel("Players", "Players"))
        end

        local function updatePing(ms)
            if not pingLbl or not alive or not pingLbl.Parent then return end
            pingLbl.Text = ("%s: %dms"):format(getLabel("Ping", "Ping"), ms)
            if pingDot and pingDot.Parent then
                pingDot.BackgroundColor3 = (ms < 100 and COLOR_GOOD) or (ms < 200 and COLOR_WARN) or COLOR_BAD
            end
        end

        local function updateMetaText()
            if not showMeta or not alive then return end
            local sType = getServerType()
            if placeId > 0 then
                subLbl.Text = ("%s  •  PlaceId: %d"):format(sType, placeId)
            else
                subLbl.Text = sType
            end
            local jid = isCurrentGame and ((game.JobId ~= "") and game.JobId or "Local / Studio") or "N/A"
            jobLbl.Text = "JobId: " .. jid
            subLbl.Visible = true
            jobLbl.Visible = isCurrentGame or (cfg.ShowJobId == true)
        end

        local function loadGameInfo()
            reqGen += 1
            local myGen = reqGen

            iconImg.Image = (gameId > 0)
                and ("rbxthumb://type=GameIcon&id=%d&w=150&h=150"):format(gameId)
                or ""

            if banner then
                banner.Image = (placeId > 0)
                    and ("rbxthumb://type=GameThumbnail&id=%d&w=768&h=432"):format(placeId)
                    or ""
            end

            updateMetaText()
            updatePlayers(false)
            if showPills then updatePing(readPingMs()) end

            if placeId <= 0 then
                titleLbl.Text = Core.Loc(cfg.Title or "Unpublished Place")
                return
            end

            titleLbl.Text = Core.Loc(cfg.Title or "Loading game...")

            task.spawn(function()
                local ok, info = pcall(function()
                    return MarketplaceService:GetProductInfo(placeId)
                end)
                if not alive or myGen ~= reqGen or not card.Parent then return end

                if ok and type(info) == "table" then
                    local gName = cfg.Title or tostring(info.Name or "Unknown Game")
                    titleLbl.Text = gName
                    rec.searchText = (gName .. " " .. tostring(placeId) .. " " .. tostring(game.JobId)):lower()

                    if gameId <= 0 then
                        local iconAssetId = tonumber(info.IconImageAssetId)
                        if iconAssetId and iconAssetId > 0 then
                            iconImg.Image = "rbxassetid://" .. tostring(iconAssetId)
                        end
                    end
                else
                    titleLbl.Text = Core.Loc(cfg.Title or ("Place " .. tostring(placeId)))
                end
            end)
        end

        if showPills then
            table.insert(conns, Players.PlayerAdded:Connect(function() updatePlayers(false) end))
            table.insert(conns, Players.PlayerRemoving:Connect(function() updatePlayers(true) end))
            table.insert(conns, RunService.RenderStepped:Connect(function(dt)
                if not alive then return end
                frameCount += 1
                elapsed += dt
                if elapsed >= 0.5 then
                    local fps = math.floor(frameCount / elapsed + 0.5)
                    frameCount = 0
                    elapsed = 0

                    local up = math.max(0, math.floor(os.clock() - startClock))
                    local h = math.floor(up / 3600)
                    local m = math.floor((up % 3600) / 60)
                    local s = up % 60
                    local upStr = (h > 0)
                        and ("%d:%02d:%02d"):format(h, m, s)
                        or ("%02d:%02d"):format(m, s)

                    if fpsLbl and fpsLbl.Parent then
                        fpsLbl.Text = ("%s: %d | %s"):format(getLabel("FPS", "FPS"), fps, upStr)
                    end
                    updatePing(readPingMs())
                end
            end))
        end

        local function cleanup()
            if not alive then return end
            alive = false
            for _, c in ipairs(conns) do
                pcall(function() c:Disconnect() end)
            end
            table.clear(conns)
        end
        table.insert(conns, card.Destroying:Connect(cleanup))

        loadGameInfo()

        local h = makeBase(card, rec, cleanup)
        h.Refresh = loadGameInfo
        h.SetGame = function(newPlaceId, newGameId)
            isCurrentGame = (newPlaceId == nil and newGameId == nil)
            placeId = tonumber(newPlaceId) or (isCurrentGame and game.PlaceId or 0)
            gameId = tonumber(newGameId) or (isCurrentGame and game.GameId or 0)
            loadGameInfo()
        end
        return h
    end
    function container:AddGameCard(cfg) return self:CreateGameCard(cfg) end
    -- ========================================================================
    -- Button (Variants, Icon, Description, DoubleClick Guard, .Fire())
    -- ========================================================================

    function container:CreateButton(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Button")
        local desc = cfg.Description and tostring(cfg.Description) or nil
        local variant = (cfg.Variant or "default"):lower()
        local isDouble = cfg.DoubleClick == true

        local bgToken = (variant == "primary" and "Accent") or (variant == "danger" and "Danger") or "Card"
        local textToken = (variant == "default") and "Text" or "AccentText"
        local descToken = (variant == "default") and "SubText" or "AccentText"
        local function getHoverColor(c)
            if variant == "primary" then
                return c.AccentHover
            elseif variant == "danger" then
                local lum = 0.299 * c.Danger.R + 0.587 * c.Danger.G + 0.114 * c.Danger.B
                return c.Danger:Lerp(lum > 0.55 and Color3.new(0, 0, 0) or Color3.new(1, 1, 1), 0.12)
            end
            return c.CardHover
        end

        -- Pass bgToken into makeCard so BackgroundColor3 is bound EXACTLY ONCE
        local btn, stroke, rec = makeCard(desc and 48 or 34, name .. " " .. (desc or ""), cfg.Tooltip, true, bgToken)
        btn.BackgroundTransparency = (variant == "default") and 0.12 or 0.06
        if variant ~= "default" then stroke.Transparency = 1 end

        local content = Core.New("Frame", {
            Size = UDim2.new(1, -24, 1, 0),
            Position = UDim2.fromOffset(11, 0),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = btn,
        })
        Core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = content,
        })

        local ic = nil
        if cfg.Icon then
            ic = Core.CreateIcon(cfg.Icon, 14, themeCtrl.Colors[textToken], content)
            ic.ZIndex = 14
            themeCtrl:OnChange(function(_, c)
                if ic.Parent then Core.RecolorIcon(ic, c[textToken]) end
            end)
        end

        local textCol = Core.New("Frame", {
            Size = UDim2.new(1, cfg.Icon and -22 or 0, 0, desc and 32 or 18),
            BackgroundTransparency = 1,
            ZIndex = 13,
            Parent = content,
        })
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 1),
            Parent = textCol,
        })
        local nameLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 1,
            ZIndex = 14,
            Parent = textCol,
        })
        Core.ApplyFont(nameLbl, "Bold", 12, themeCtrl.Colors[textToken])
        themeCtrl:Bind(nameLbl, "TextColor3", textToken)

        if desc then
            local descLbl = Core.New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 13),
                BackgroundTransparency = 1,
                Text = Core.Loc(desc),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextTransparency = (variant == "default") and 0 or 0.16,
                LayoutOrder = 2,
                ZIndex = 14,
                Parent = textCol,
            })
            Core.ApplyFont(descLbl, "Regular", 10, themeCtrl.Colors[descToken])
            themeCtrl:Bind(descLbl, "TextColor3", descToken)
        end

        local chev = Core.CreateIcon("chevron-right", 12, themeCtrl.Colors[textToken], btn)
        chev.AnchorPoint = Vector2.new(1, 0.5)
        chev.Position = UDim2.new(1, -10, 0.5, 0)
        chev.ZIndex = 13
        themeCtrl:OnChange(function(_, c)
            if chev.Parent then Core.RecolorIcon(chev, c[textToken]) end
        end)

        local h = makeBase(btn, rec)
        local armed, armGen = false, 0
        local origText = Core.Loc(name)
        local isHovered = false

        local function trigger(bypassGuard)
            if h._IsLocked() then return end
            if isDouble and not bypassGuard then
                if not armed then
                    armed = true
                    armGen += 1
                    local g = armGen
                    nameLbl.Text = Core.Loc("Click again to confirm")
                    task.delay(2.5, function()
                        if g == armGen and armed then
                            armed = false
                            if nameLbl.Parent then nameLbl.Text = origText end
                        end
                    end)
                    return
                end
                armed = false
                armGen += 1
                nameLbl.Text = origText
            end
            safeInvoke(cfg.Callback)
        end

        maid:Add(btn.MouseEnter:Connect(function()
            isHovered = true
            if h._IsLocked() then return end
            Core.Tween(btn, "Fast", {
                BackgroundColor3 = getHoverColor(themeCtrl.Colors),
                BackgroundTransparency = (variant == "default") and 0.04 or 0,
            })
        end))
        maid:Add(btn.MouseLeave:Connect(function()
            isHovered = false
            Core.Tween(btn, "Fast", {
                BackgroundColor3 = themeCtrl.Colors[bgToken],
                BackgroundTransparency = (variant == "default") and 0.12 or 0.06,
            })
        end))
        maid:Add(btn.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if not h._IsLocked() then
                    local c = themeCtrl.Colors
                    Core.Ripple(btn, c[textToken], inp.Position, isHovered and getHoverColor(c) or c[bgToken])
                end
            end
        end))
        maid:Add(btn.MouseButton1Click:Connect(function() trigger(false) end))

        h.SetText = function(t) origText = Core.Loc(t); nameLbl.Text = origText; rec.searchText = (tostring(t or "") .. " " .. (desc or "")):lower() end
        h.GetText = function() return origText end
        h.Fire = function() trigger(true) end
        return h
    end
    function container:AddButton(name, callback, desc, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateButton({
            Name = name, Callback = callback, Description = desc,
            Variant = opts.Variant, Icon = opts.Icon, Tooltip = opts.Tooltip, DoubleClick = opts.DoubleClick,
        })
    end

    -- ========================================================================
    -- Toggle (Spring Pill) & Checkbox (Crisp Checkmark)
    -- ========================================================================

    function container:CreateToggle(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Toggle")
        local desc = cfg.Description and tostring(cfg.Description) or nil
        local flag = cfg.Flag
        local value = cfg.Default == true
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if type(saved) == "boolean" then value = saved end
        end

        local card, _, rec = makeCard(desc and 46 or 34, name .. " " .. (desc or ""), cfg.Tooltip, true)
        local lblBox = Core.New("Frame", { Position = UDim2.fromOffset(11, 0), Size = UDim2.new(1, -66, 1, 0), BackgroundTransparency = 1, ZIndex = 13, Parent = card })
        Core.New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1), Parent = lblBox })
        local nameLbl = Core.New("TextLabel", { Size = UDim2.new(1, 0, 0, 16), BackgroundTransparency = 1, Text = Core.Loc(name), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13, Parent = lblBox })
        Core.ApplyFont(nameLbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(nameLbl, "TextColor3", "Text")
        if desc then
            local dLbl = Core.New("TextLabel", { Size = UDim2.new(1, 0, 0, 13), BackgroundTransparency = 1, Text = Core.Loc(desc), TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 13, Parent = lblBox })
            Core.ApplyFont(dLbl, "Regular", 10, themeCtrl.Colors.SubText)
            themeCtrl:Bind(dLbl, "TextColor3", "SubText")
        end

        local trackFrame = Core.New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -11, 0.5, 0),
            Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = value and themeCtrl.Colors.Accent or themeCtrl.Colors.InputBg,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = card,
        })
        Core.Corner(trackFrame, 10)
        local trStroke = Core.Stroke(trackFrame, value and themeCtrl.Colors.Accent or themeCtrl.Colors.Stroke, 1, value and 0.4 or 0.3)

        local knob = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, value and 20 or 3, 0.5, 0),
            Size = UDim2.fromOffset(14, 14),
            BackgroundColor3 = value and themeCtrl.Colors.AccentText or themeCtrl.Colors.SubText,
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = trackFrame,
        })
        Core.Corner(knob, 7)

        local knobSpring = Core.Spring.new(value and 20 or 3, 380, 28, function(x)
            knob.Position = UDim2.new(0, x, 0.5, 0)
        end)

        local function paint(v, instant)
            local c = themeCtrl.Colors
            local bg = v and c.Accent or c.InputBg
            local sc = v and c.Accent or c.Stroke
            local kc = v and c.AccentText or c.SubText
            if instant then
                trackFrame.BackgroundColor3 = bg
                trStroke.Color = sc
                knob.BackgroundColor3 = kc
                knobSpring:Snap(v and 20 or 3)
            else
                Core.Tween(trackFrame, "Fast", { BackgroundColor3 = bg })
                Core.Tween(trStroke, "Fast", { Color = sc })
                Core.Tween(knob, "Fast", { BackgroundColor3 = kc })
                knobSpring:SetTarget(v and 20 or 3)
            end
        end

        themeCtrl:OnChange(function() paint(value, false) end)

        local emitter = makeEmitter()
        local h = makeBase(card, rec, function() knobSpring:Destroy() end)

        local function applyValue(v, fireCb)
            value = v == true
            paint(value, false)
            if flag then window:SetConfigValue(flag, value) end
            notifyDependents(h._dependents)
            if fireCb then
                safeInvoke(cfg.Callback, value)
                emitter.Fire(value)
            end
        end

        if flag then window:_RegisterFlag(flag, function(v) applyValue(v == true, false) end) end

        maid:Add(card.MouseButton1Click:Connect(function()
            if h._IsLocked() then return end
            Core.Ripple(card, themeCtrl.Colors.Accent, nil, themeCtrl.Colors.Card)
            applyValue(not value, true)
        end))

        h.GetValue = function() return value end
        h.SetValue = function(v) applyValue(v == true, false) end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddToggle(name, default, callback, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateToggle({
            Name = name, Default = default, Callback = callback, Flag = flag,
            Description = opts.Description, Tooltip = opts.Tooltip,
        })
    end

    function container:CreateCheckbox(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Checkbox")
        local flag = cfg.Flag
        local value = cfg.Default == true
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if type(saved) == "boolean" then value = saved end
        end

        local card, _, rec = makeCard(32, name, cfg.Tooltip, true)
        local box = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 10, 0.5, 0),
            Size = UDim2.fromOffset(17, 17),
            BackgroundColor3 = value and themeCtrl.Colors.Accent or themeCtrl.Colors.InputBg,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = card,
        })
        Core.Corner(box, 5)
        local bs = Core.Stroke(box, value and themeCtrl.Colors.Accent or themeCtrl.Colors.Stroke, 1, 0.25)
        local chk = Core.CreateIcon("check", 11, themeCtrl.Colors.AccentText, box)
        chk.AnchorPoint = Vector2.new(0.5, 0.5)
        chk.Position = UDim2.fromScale(0.5, 0.5)
        chk.Visible = value
        chk.ZIndex = 14

        local lbl = Core.New("TextLabel", {
            Position = UDim2.fromOffset(35, 0),
            Size = UDim2.new(1, -44, 1, 0),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local function paint(v)
            local c = themeCtrl.Colors
            Core.Tween(box, "Fast", { BackgroundColor3 = v and c.Accent or c.InputBg })
            Core.Tween(bs, "Fast", { Color = v and c.Accent or c.Stroke })
            if chk.Parent then Core.RecolorIcon(chk, c.AccentText) end
            chk.Visible = v
        end
        themeCtrl:OnChange(function() paint(value) end)

        local emitter = makeEmitter()
        local h = makeBase(card, rec)

        local function applyValue(v, fireCb)
            value = v == true
            paint(value)
            if flag then window:SetConfigValue(flag, value) end
            notifyDependents(h._dependents)
            if fireCb then
                safeInvoke(cfg.Callback, value)
                emitter.Fire(value)
            end
        end

        if flag then window:_RegisterFlag(flag, function(v) applyValue(v == true, false) end) end
        maid:Add(card.MouseButton1Click:Connect(function()
            if h._IsLocked() then return end
            applyValue(not value, true)
        end))

        h.GetValue = function() return value end
        h.SetValue = function(v) applyValue(v == true, false) end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddCheckbox(name, default, callback, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateCheckbox({ Name = name, Default = default, Callback = callback, Flag = flag, Tooltip = opts.Tooltip })
    end

    -- ========================================================================
    -- Input (FocusLost / Live / MaxLength / Numeric / MultiLine)
    -- ========================================================================

    function container:CreateInput(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Input")
        local flag = cfg.Flag
        local isLive = cfg.Live == true
        local isNum = cfg.Numeric == true
        local isMulti = cfg.MultiLine == true
        local maxLen = tonumber(cfg.MaxLength)

        local rawVal = tostring(cfg.Default or "")
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if saved ~= nil then rawVal = tostring(saved) end
        end

        local card, _, rec = makeCard(0, name, cfg.Tooltip, false)
        Core.Pad(card, 7, 8, 11, 11)
        Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = card })

        local lbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local boxWrap = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, isMulti and 64 or 28),
            BackgroundTransparency = 0.08,
            BorderSizePixel = 0,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(boxWrap, "BackgroundColor3", "InputBg")
        Core.Corner(boxWrap, 6)
        local bStroke = Core.Stroke(boxWrap, themeCtrl.Colors.StrokeSoft, 1, 0.3)
        themeCtrl:Bind(bStroke, "Color", "StrokeSoft")
        Core.Pad(boxWrap, isMulti and 5 or 0, isMulti and 5 or 0, 8, 8)

        local tb = Core.New("TextBox", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = rawVal,
            PlaceholderText = Core.Loc(cfg.Placeholder or ""),
            ClearTextOnFocus = false,
            MultiLine = isMulti,
            TextWrapped = isMulti,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = isMulti and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center,
            ZIndex = 14,
            Parent = boxWrap,
        })
        Core.ApplyFont(tb, "Regular", 12, themeCtrl.Colors.Text)
        tb.PlaceholderColor3 = themeCtrl.Colors.Muted
        themeCtrl:Bind(tb, "TextColor3", "Text")
        themeCtrl:Bind(tb, "PlaceholderColor3", "Muted")

        local emitter = makeEmitter()
        local h = makeBase(card, rec)
        local updating = false

        local function sanitize(s)
            s = tostring(s or "")
            if isNum then
                s = s:gsub("[^%d%.%-]", "")
            end
            if maxLen and #s > maxLen then
                s = s:sub(1, maxLen)
            end
            return s
        end

        local function outVal()
            if isNum then return tonumber(rawVal) or rawVal end
            return rawVal
        end

        local function commit(newStr, fireCb)
            rawVal = sanitize(newStr)
            if tb.Text ~= rawVal then
                updating = true
                tb.Text = rawVal
                updating = false
            end
            if flag then window:SetConfigValue(flag, rawVal) end
            notifyDependents(h._dependents)
            if fireCb then
                local v = outVal()
                safeInvoke(cfg.Callback, v)
                emitter.Fire(v)
            end
        end

        if flag then window:_RegisterFlag(flag, function(v) commit(v, false) end) end

        maid:Add(tb.Focused:Connect(function()
            Core.Tween(bStroke, "Fast", { Color = themeCtrl.Colors.Accent, Transparency = 0.05 })
        end))
        maid:Add(tb:GetPropertyChangedSignal("Text"):Connect(function()
            if updating then return end
            local cleaned = sanitize(tb.Text)
            if cleaned ~= tb.Text then
                updating = true
                tb.Text = cleaned
                updating = false
            end
            if isLive then commit(cleaned, true) end
        end))
        maid:Add(tb.FocusLost:Connect(function()
            Core.Tween(bStroke, "Fast", { Color = themeCtrl.Colors.StrokeSoft, Transparency = 0.3 })
            if not h._IsLocked() then commit(tb.Text, true) end
        end))

        h.GetValue = outVal
        h.SetValue = function(v) commit(v, false) end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddInput(name, placeholder, callback, default, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateInput({
            Name = name, Placeholder = placeholder, Callback = callback, Default = default, Flag = flag,
            Live = opts.Live, MaxLength = opts.MaxLength, Numeric = opts.Numeric, MultiLine = opts.MultiLine, Tooltip = opts.Tooltip,
        })
    end

    -- ========================================================================
    -- Dropdown (Single / Multi / Auto-Searchable Popup + .Refresh)
    -- ========================================================================

    function container:CreateDropdown(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Dropdown")
        local options = type(cfg.Options) == "table" and table.clone(cfg.Options) or {}
        local isMulti = cfg.Multi == true
        local flag = cfg.Flag

        local value
        if isMulti then
            value = type(cfg.Default) == "table" and table.clone(cfg.Default) or {}
        else
            value = (cfg.Default ~= nil) and cfg.Default or options[1] or ""
        end
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if saved ~= nil then
                if isMulti and type(saved) == "table" then value = table.clone(saved)
                elseif not isMulti then value = saved end
            end
        end

        local card, _, rec = makeCard(0, name, cfg.Tooltip, false)
        Core.Pad(card, 7, 8, 11, 11)
        Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4), Parent = card })

        local lbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local selBtn = Core.New("TextButton", {
            Size = UDim2.new(1, 0, 0, 28),
            BackgroundTransparency = 0.08,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = 2,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(selBtn, "BackgroundColor3", "InputBg")
        Core.Corner(selBtn, 6)
        local sStroke = Core.Stroke(selBtn, themeCtrl.Colors.StrokeSoft, 1, 0.3)
        themeCtrl:Bind(sStroke, "Color", "StrokeSoft")

        local valLbl = Core.New("TextLabel", {
            Position = UDim2.fromOffset(9, 0),
            Size = UDim2.new(1, -30, 1, 0),
            BackgroundTransparency = 1,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 14,
            Parent = selBtn,
        })
        Core.ApplyFont(valLbl, "Regular", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(valLbl, "TextColor3", "Text")

        local chev = Core.CreateIcon("chevron-down", 12, themeCtrl.Colors.Muted, selBtn)
        chev.AnchorPoint = Vector2.new(1, 0.5)
        chev.Position = UDim2.new(1, -8, 0.5, 0)
        chev.ZIndex = 14
        themeCtrl:OnChange(function(_, c) if chev.Parent then Core.RecolorIcon(chev, c.Muted) end end)

        local function isSelected(opt)
            if not isMulti then return value == opt end
            for _, v in ipairs(value) do if v == opt then return true end end
            return false
        end

        local function displayStr()
            if isMulti then
                if #value == 0 then return Core.Loc("None selected") end
                return table.concat(value, ", ")
            end
            return tostring(value ~= nil and value or "")
        end
        valLbl.Text = displayStr()

        local emitter = makeEmitter()
        local closePopupFn = nil
        local h = makeBase(card, rec, function() if closePopupFn then closePopupFn() end end)

        local function applyValue(newVal, fireCb)
            if isMulti then
                value = type(newVal) == "table" and table.clone(newVal) or {}
            else
                value = newVal
            end
            valLbl.Text = displayStr()
            if flag then window:SetConfigValue(flag, isMulti and table.clone(value) or value) end
            notifyDependents(h._dependents)
            if fireCb then
                local emitVal = isMulti and table.clone(value) or value
                safeInvoke(cfg.Callback, emitVal)
                emitter.Fire(emitVal)
            end
        end

        if flag then window:_RegisterFlag(flag, function(v) applyValue(v, false) end) end

        local function openMenu()
            if h._IsLocked() then return end
            if closePopupFn then closePopupFn(); return end

            local showSearch = (cfg.Searchable == true) or (#options > 5 and cfg.Searchable ~= false)
            local searchH = showSearch and 30 or 0
            local rowH = 26
            local popW = math.max(selBtn.AbsoluteSize.X, 160)
            local maxListH = math.min(180, math.max(rowH, #options * (rowH + 2) + 8))
            local popH = searchH + maxListH + 10

            Core.Tween(chev, "Fast", { Rotation = 180 })
            Core.Tween(sStroke, "Fast", { Color = themeCtrl.Colors.Accent })

            local popup, closer = makePopupShell(window, selBtn, popW, popH, function()
                closePopupFn = nil
                Core.Tween(chev, "Fast", { Rotation = 0 })
                Core.Tween(sStroke, "Fast", { Color = themeCtrl.Colors.StrokeSoft })
            end)
            closePopupFn = closer

            local sBox = nil
            if showSearch then
                local sf = Core.New("Frame", {
                    Position = UDim2.fromOffset(6, 6),
                    Size = UDim2.new(1, -12, 0, 24),
                    BackgroundTransparency = 0.08,
                    ZIndex = 66,
                    Parent = popup,
                })
                themeCtrl:Bind(sf, "BackgroundColor3", "InputBg")
                Core.Corner(sf, 5)
                sBox = Core.New("TextBox", {
                    Position = UDim2.fromOffset(7, 0),
                    Size = UDim2.new(1, -14, 1, 0),
                    BackgroundTransparency = 1,
                    Text = "",
                    PlaceholderText = Core.Loc("Filter..."),
                    ClearTextOnFocus = false,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ZIndex = 67,
                    Parent = sf,
                })
                Core.ApplyFont(sBox, "Regular", 11, themeCtrl.Colors.Text)
                sBox.PlaceholderColor3 = themeCtrl.Colors.Muted
            end

            local scroll = Core.New("ScrollingFrame", {
                Position = UDim2.fromOffset(4, searchH + 6),
                Size = UDim2.new(1, -8, 1, -(searchH + 10)),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 2,
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ZIndex = 66,
                Parent = popup,
            })
            themeCtrl:Bind(scroll, "ScrollBarImageColor3", "Stroke")
            Core.New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2), Parent = scroll })

            local function renderRows(filter)
                for _, ch in ipairs(scroll:GetChildren()) do
                    if ch:IsA("TextButton") then ch:Destroy() end
                end
                local q = tostring(filter or ""):lower()
                for idx, opt in ipairs(options) do
                    local optStr = tostring(opt)
                    if q == "" or optStr:lower():find(q, 1, true) then
                        local active = isSelected(opt)
                        local row = Core.New("TextButton", {
                            Size = UDim2.new(1, -2, 0, rowH),
                            BackgroundColor3 = active and themeCtrl.Colors.AccentSoft or themeCtrl.Colors.Card,
                            BackgroundTransparency = active and 0.15 or 1,
                            Text = "",
                            AutoButtonColor = false,
                            LayoutOrder = idx,
                            ZIndex = 67,
                            Parent = scroll,
                        })
                        Core.Corner(row, 5)
                        local rl = Core.New("TextLabel", {
                            Position = UDim2.fromOffset(9, 0),
                            Size = UDim2.new(1, -28, 1, 0),
                            BackgroundTransparency = 1,
                            Text = optStr,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            TextTruncate = Enum.TextTruncate.AtEnd,
                            ZIndex = 68,
                            Parent = row,
                        })
                        Core.ApplyFont(rl, active and "Bold" or "Regular", 12, active and themeCtrl.Colors.Text or themeCtrl.Colors.SubText)
                        if active then
                            local ck = Core.CreateIcon("check", 11, themeCtrl.Colors.Accent, row)
                            ck.AnchorPoint = Vector2.new(1, 0.5)
                            ck.Position = UDim2.new(1, -8, 0.5, 0)
                            ck.ZIndex = 68
                        end
                        row.MouseEnter:Connect(function()
                            if not isSelected(opt) then row.BackgroundTransparency = 0.55 end
                        end)
                        row.MouseLeave:Connect(function()
                            if not isSelected(opt) then row.BackgroundTransparency = 1 end
                        end)
                        row.MouseButton1Click:Connect(function()
                            if isMulti then
                                local foundIdx = nil
                                for i, v in ipairs(value) do if v == opt then foundIdx = i; break end end
                                if foundIdx then table.remove(value, foundIdx) else table.insert(value, opt) end
                                applyValue(value, true)
                                renderRows(sBox and sBox.Text or "")
                            else
                                applyValue(opt, true)
                                closer()
                            end
                        end)
                    end
                end
            end

            renderRows("")
            if sBox then
                sBox:GetPropertyChangedSignal("Text"):Connect(function()
                    renderRows(sBox.Text)
                end)
            end
        end

        maid:Add(selBtn.MouseButton1Click:Connect(openMenu))

        h.GetValue = function() return isMulti and table.clone(value) or value end
        h.SetValue = function(v) applyValue(v, false) end
        h.Refresh = function(newOpts, newDefault)
            options = type(newOpts) == "table" and table.clone(newOpts) or {}
            if closePopupFn then closePopupFn() end
            if newDefault ~= nil then
                applyValue(newDefault, false)
            elseif not isMulti then
                local found = false
                for _, o in ipairs(options) do if o == value then found = true; break end end
                if not found then applyValue(options[1] or "", false) end
            else
                local kept = {}
                for _, v in ipairs(value) do
                    for _, o in ipairs(options) do if o == v then table.insert(kept, v); break end end
                end
                applyValue(kept, false)
            end
        end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddDropdown(name, options, default, callback, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateDropdown({
            Name = name, Options = options, Default = default, Callback = callback, Flag = flag,
            Multi = opts.Multi, Searchable = opts.Searchable, Tooltip = opts.Tooltip,
        })
    end

    -- ========================================================================
    -- Slider (Spring Bar, Drag + Touch, Inline Editable Numeric Box)
    -- ========================================================================

    function container:CreateSlider(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Slider")
        local minV = tonumber(cfg.Min) or 0
        local maxV = tonumber(cfg.Max) or 100
        if maxV <= minV then maxV = minV + 1 end
        local step = tonumber(cfg.Step) or 1
        local suffix = tostring(cfg.Suffix or "")
        local flag = cfg.Flag

        local value = roundStep(tonumber(cfg.Default) or minV, minV, maxV, step)
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if type(saved) == "number" then value = roundStep(saved, minV, maxV, step) end
        end

        local card, _, rec = makeCard(46, name, cfg.Tooltip, false)
        Core.Pad(card, 7, 8, 11, 11)

        local lbl = Core.New("TextLabel", {
            Size = UDim2.new(1, -68, 0, 16),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local valPill = Core.New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(62, 18),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = card,
        })
        themeCtrl:Bind(valPill, "BackgroundColor3", "InputBg")
        Core.Corner(valPill, 5)
        local valBox = Core.New("TextBox", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Text = fmtNumber(value, step) .. suffix,
            ClearTextOnFocus = false,
            ZIndex = 14,
            Parent = valPill,
        })
        Core.ApplyFont(valBox, "Bold", 11, themeCtrl.Colors.Text)
        themeCtrl:Bind(valBox, "TextColor3", "Text")

        local trackHit = Core.New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 2),
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Active = true,
            ZIndex = 13,
            Parent = card,
        })
        local trackBg = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0, 0.5),
            Size = UDim2.new(1, 0, 0, 6),
            BackgroundTransparency = 0.2,
            BorderSizePixel = 0,
            ZIndex = 13,
            Parent = trackHit,
        })
        themeCtrl:Bind(trackBg, "BackgroundColor3", "InputBg")
        Core.Corner(trackBg, 3)

        local fill = Core.New("Frame", {
            Size = UDim2.new((value - minV) / (maxV - minV), 0, 1, 0),
            BorderSizePixel = 0,
            ZIndex = 14,
            Parent = trackBg,
        })
        themeCtrl:Bind(fill, "BackgroundColor3", "Accent")
        Core.Corner(fill, 3)

        local knob = Core.New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new((value - minV) / (maxV - minV), 0, 0.5, 0),
            Size = UDim2.fromOffset(13, 13),
            BackgroundColor3 = Color3.new(1, 1, 1),
            BorderSizePixel = 0,
            ZIndex = 15,
            Parent = trackBg,
        })
        Core.Corner(knob, 7)
        local knobStroke = Core.Stroke(knob, themeCtrl.Colors.Stroke, 1, 0.35)
        themeCtrl:Bind(knobStroke, "Color", "Stroke")

        local pctSpring = Core.Spring.new((value - minV) / (maxV - minV), 380, 30, function(a)
            local c = math.clamp(a, 0, 1)
            fill.Size = UDim2.new(c, 0, 1, 0)
            knob.Position = UDim2.new(c, 0, 0.5, 0)
        end)

        local emitter = makeEmitter()
        local h = makeBase(card, rec, function() pctSpring:Destroy() end)

        local function applyValue(v, fireCb, instant)
            value = roundStep(tonumber(v) or minV, minV, maxV, step)
            valBox.Text = fmtNumber(value, step) .. suffix
            local frac = (value - minV) / (maxV - minV)
            if instant then pctSpring:Snap(frac) else pctSpring:SetTarget(frac) end
            if flag then window:SetConfigValue(flag, value) end
            notifyDependents(h._dependents)
            if fireCb then
                safeInvoke(cfg.Callback, value)
                emitter.Fire(value)
            end
        end

        if flag then window:_RegisterFlag(flag, function(v) applyValue(v, false, false) end) end

        local dragging = false
        local function updateFromX(x)
            local ap, as = trackBg.AbsolutePosition.X, math.max(1, trackBg.AbsoluteSize.X)
            local frac = math.clamp((x - ap) / as, 0, 1)
            local nv = roundStep(minV + frac * (maxV - minV), minV, maxV, step)
            if nv ~= value then applyValue(nv, true, false) end
        end

        maid:Add(trackHit.InputBegan:Connect(function(inp)
            if h._IsLocked() then return end
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateFromX(inp.Position.X)
            end
        end))
        maid:Add(UserInputService.InputChanged:Connect(function(inp)
            if not dragging then return end
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                updateFromX(inp.Position.X)
            end
        end))
        maid:Add(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end))
        maid:Add(valBox.Focused:Connect(function()
            valBox.Text = fmtNumber(value, step)
        end))
        maid:Add(valBox.FocusLost:Connect(function()
            local num = tonumber(valBox.Text:gsub("[^%d%.%-]", ""))
            if num and not h._IsLocked() then
                applyValue(num, true, false)
            else
                valBox.Text = fmtNumber(value, step) .. suffix
            end
        end))

        h.GetValue = function() return value end
        h.SetValue = function(v) applyValue(v, false, false) end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddSlider(name, minV, maxV, default, callback, step, suffix, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateSlider({
            Name = name, Min = minV, Max = maxV, Default = default, Callback = callback,
            Step = step, Suffix = suffix, Flag = flag, Tooltip = opts.Tooltip,
        })
    end

    -- ========================================================================
    -- Keybind (Trigger / Toggle / Hold / Always + Rebind + ChangedCallback)
    -- ========================================================================

    function container:CreateKeybind(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Keybind")
        local mode = cfg.Mode or "Trigger"
        local flag = cfg.Flag
        local key = typeof(cfg.Default) == "EnumItem" and cfg.Default or Enum.KeyCode.Unknown
        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if type(saved) == "string" and Enum.KeyCode[saved] then
                key = Enum.KeyCode[saved]
            end
        end

        local state = (mode == "Always")
        local listening = false
        local card, _, rec = makeCard(34, name, cfg.Tooltip, false)

        local lbl = Core.New("TextLabel", {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -108, 1, 0),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local bindBtn = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(82, 22),
            BackgroundTransparency = 0.14,
            Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name,
            AutoButtonColor = false,
            ZIndex = 14,
            Parent = card,
        })
        themeCtrl:Bind(bindBtn, "BackgroundColor3", "InputBg")
        Core.ApplyFont(bindBtn, "Bold", 11, themeCtrl.Colors.SubText)
        themeCtrl:Bind(bindBtn, "TextColor3", "SubText")
        Core.Corner(bindBtn, 6)
        local kStroke = Core.Stroke(bindBtn, themeCtrl.Colors.StrokeSoft, 1, 0.3)
        themeCtrl:Bind(kStroke, "Color", "StrokeSoft")

        local emitter = makeEmitter()
        local h = makeBase(card, rec)

        local function setKey(newKey, fireChanged)
            key = typeof(newKey) == "EnumItem" and newKey or Enum.KeyCode.Unknown
            bindBtn.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
            if flag then window:SetConfigValue(flag, key.Name) end
            notifyDependents(h._dependents)
            if fireChanged then
                safeInvoke(cfg.ChangedCallback, key)
                emitter.Fire(key)
            end
        end

        if flag then
            window:_RegisterFlag(flag, function(v)
                if type(v) == "string" and Enum.KeyCode[v] then setKey(Enum.KeyCode[v], false) end
            end)
        end

        maid:Add(bindBtn.MouseButton1Click:Connect(function()
            if h._IsLocked() then return end
            listening = true
            bindBtn.Text = "..."
            Core.Tween(kStroke, "Fast", { Color = themeCtrl.Colors.Accent })
        end))

        maid:Add(UserInputService.InputBegan:Connect(function(inp, gpe)
            if listening and inp.UserInputType == Enum.UserInputType.Keyboard then
                listening = false
                Core.Tween(kStroke, "Fast", { Color = themeCtrl.Colors.StrokeSoft })
                if inp.KeyCode == Enum.KeyCode.Escape then
                    bindBtn.Text = (key == Enum.KeyCode.Unknown) and "None" or key.Name
                else
                    setKey(inp.KeyCode, true)
                end
                return
            end
            if gpe or UserInputService:GetFocusedTextBox() ~= nil or h._IsLocked() then return end
            if key ~= Enum.KeyCode.Unknown and inp.KeyCode == key then
                if mode == "Trigger" then
                    safeInvoke(cfg.Callback, key)
                elseif mode == "Toggle" then
                    state = not state
                    safeInvoke(cfg.Callback, state, key)
                elseif mode == "Hold" then
                    state = true
                    safeInvoke(cfg.Callback, true, key)
                end
            end
        end))

        maid:Add(UserInputService.InputEnded:Connect(function(inp)
            if mode == "Hold" and state and key ~= Enum.KeyCode.Unknown and inp.KeyCode == key then
                state = false
                safeInvoke(cfg.Callback, false, key)
            end
        end))

        h.GetValue = function() return key end
        h.SetValue = function(k) setKey(k, false) end
        h.GetState = function() return state end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddKeybind(name, default, callback, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateKeybind({
            Name = name, Default = default, Callback = callback, Flag = flag,
            Mode = opts.Mode, ChangedCallback = opts.ChangedCallback, Tooltip = opts.Tooltip,
        })
    end

    -- ========================================================================
    -- ColorPicker (2D HSV Square, Hue Bar, Hex Box & Transparency Slider)
    -- ========================================================================

    function container:CreateColorPicker(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local name = tostring(cfg.Name or "Color")
        local flag = cfg.Flag
        local color = typeof(cfg.Default) == "Color3" and cfg.Default or Color3.fromRGB(99, 102, 241)
        local alpha = math.clamp(tonumber(cfg.Transparency) or 0, 0, 1)

        if flag then
            local saved = window:GetConfigValue(flag, nil)
            if type(saved) == "table" and saved.r and saved.g and saved.b then
                color = Color3.new(saved.r, saved.g, saved.b)
                if type(saved.a) == "number" then alpha = math.clamp(saved.a, 0, 1) end
            end
        end

        local hh, ss, vv = color:ToHSV()
        local card, _, rec = makeCard(34, name, cfg.Tooltip, false)

        local lbl = Core.New("TextLabel", {
            Position = UDim2.fromOffset(11, 0),
            Size = UDim2.new(1, -64, 1, 0),
            BackgroundTransparency = 1,
            Text = Core.Loc(name),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 13,
            Parent = card,
        })
        Core.ApplyFont(lbl, "Medium", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(lbl, "TextColor3", "Text")

        local swatch = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -10, 0.5, 0),
            Size = UDim2.fromOffset(38, 20),
            BackgroundColor3 = color,
            BackgroundTransparency = alpha * 0.65,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 14,
            Parent = card,
        })
        Core.Corner(swatch, 6)
        local swStroke = Core.Stroke(swatch, themeCtrl.Colors.Stroke, 1, 0.35)
        themeCtrl:Bind(swStroke, "Color", "Stroke")

        local emitter = makeEmitter()
        local closePopupFn = nil
        local h = makeBase(card, rec, function() if closePopupFn then closePopupFn() end end)

        local function commitColor(c, a, fireCb)
            color = c
            alpha = math.clamp(tonumber(a) or alpha, 0, 1)
            hh, ss, vv = color:ToHSV()
            swatch.BackgroundColor3 = color
            swatch.BackgroundTransparency = alpha * 0.65
            if flag then
                window:SetConfigValue(flag, { r = color.R, g = color.G, b = color.B, a = alpha })
            end
            notifyDependents(h._dependents)
            if fireCb then
                safeInvoke(cfg.Callback, color, alpha)
                emitter.Fire(color, alpha)
            end
        end

        if flag then
            window:_RegisterFlag(flag, function(v)
                if type(v) == "table" and v.r then
                    commitColor(Color3.new(v.r, v.g, v.b), v.a or 0, false)
                end
            end)
        end

        local function openPicker()
            if h._IsLocked() then return end
            if closePopupFn then closePopupFn(); return end

            local popup, closer = makePopupShell(window, swatch, 224, 186, function()
                closePopupFn = nil
            end)
            closePopupFn = closer
            Core.Pad(popup, 10, 10, 10, 10)

            local svBox = Core.New("TextButton", {
                Size = UDim2.fromOffset(172, 118),
                BackgroundColor3 = Color3.fromHSV(hh, 1, 1),
                Text = "",
                AutoButtonColor = false,
                ClipsDescendants = true,
                ZIndex = 66,
                Parent = popup,
            })
            Core.Corner(svBox, 6)
            Core.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0, ZIndex = 66, Parent = svBox }, {
                Core.New("UIGradient", { Transparency = NumberSequence.new(0, 1) }),
            })
            Core.New("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 67, Parent = svBox }, {
                Core.New("UIGradient", { Rotation = 90, Transparency = NumberSequence.new(1, 0) }),
            })
            local svDot = Core.New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(ss, 1 - vv),
                Size = UDim2.fromOffset(10, 10),
                BackgroundTransparency = 1,
                ZIndex = 68,
                Parent = svBox,
            })
            Core.Corner(svDot, 5)
            Core.Stroke(svDot, Color3.new(1, 1, 1), 1.5, 0)

            local hueBar = Core.New("TextButton", {
                Position = UDim2.fromOffset(182, 0),
                Size = UDim2.fromOffset(20, 118),
                BackgroundColor3 = Color3.new(1, 1, 1),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 66,
                Parent = popup,
            })
            Core.Corner(hueBar, 6)
            Core.New("UIGradient", {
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
            local hueLine = Core.New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, hh),
                Size = UDim2.new(1, 4, 0, 3),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                ZIndex = 67,
                Parent = hueBar,
            })
            Core.Corner(hueLine, 2)

            -- Alpha Bar
            local alphaBar = Core.New("TextButton", {
                Position = UDim2.fromOffset(0, 126),
                Size = UDim2.new(1, 0, 0, 12),
                BackgroundColor3 = color,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 66,
                Parent = popup,
            })
            Core.Corner(alphaBar, 5)
            local aGrad = Core.New("UIGradient", {
                Transparency = NumberSequence.new(0, 1),
                Parent = alphaBar,
            })
            local alphaKnob = Core.New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(1 - alpha, 0.5),
                Size = UDim2.fromOffset(6, 14),
                BackgroundColor3 = Color3.new(1, 1, 1),
                BorderSizePixel = 0,
                ZIndex = 67,
                Parent = alphaBar,
            })
            Core.Corner(alphaKnob, 3)

            -- Hex Input + Done
            local hexBox = Core.New("TextBox", {
                Position = UDim2.fromOffset(0, 146),
                Size = UDim2.fromOffset(124, 22),
                BackgroundColor3 = themeCtrl.Colors.InputBg,
                Text = colorToHex(color),
                ClearTextOnFocus = false,
                ZIndex = 66,
                Parent = popup,
            })
            Core.ApplyFont(hexBox, "Mono", 11, themeCtrl.Colors.Text)
            Core.Corner(hexBox, 5)

            local doneBtn = Core.New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                Position = UDim2.new(1, 0, 0, 146),
                Size = UDim2.fromOffset(68, 22),
                BackgroundColor3 = themeCtrl.Colors.Accent,
                Text = "Done",
                AutoButtonColor = false,
                ZIndex = 66,
                Parent = popup,
            })
            Core.ApplyFont(doneBtn, "Bold", 11, themeCtrl.Colors.AccentText)
            Core.Corner(doneBtn, 5)
            doneBtn.MouseButton1Click:Connect(closer)

            local function syncVisuals()
                svBox.BackgroundColor3 = Color3.fromHSV(hh, 1, 1)
                svDot.Position = UDim2.fromScale(ss, 1 - vv)
                hueLine.Position = UDim2.fromScale(0.5, hh)
                alphaBar.BackgroundColor3 = color
                alphaKnob.Position = UDim2.fromScale(1 - alpha, 0.5)
                hexBox.Text = colorToHex(color)
                local _ = aGrad
            end

            local dragMode = nil
            local function handleDrag(pos)
                if dragMode == "sv" then
                    ss = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
                    vv = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
                    commitColor(Color3.fromHSV(hh, ss, vv), alpha, true)
                    syncVisuals()
                elseif dragMode == "hue" then
                    hh = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 1)
                    commitColor(Color3.fromHSV(hh, ss, vv), alpha, true)
                    syncVisuals()
                elseif dragMode == "alpha" then
                    local frac = math.clamp((pos.X - alphaBar.AbsolutePosition.X) / math.max(1, alphaBar.AbsoluteSize.X), 0, 1)
                    commitColor(color, 1 - frac, true)
                    syncVisuals()
                end
            end

            local moveConn, endConn
            svBox.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragMode = "sv"; handleDrag(i.Position)
                end
            end)
            hueBar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragMode = "hue"; handleDrag(i.Position)
                end
            end)
            alphaBar.InputBegan:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragMode = "alpha"; handleDrag(i.Position)
                end
            end)
            moveConn = UserInputService.InputChanged:Connect(function(i)
                if dragMode and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
                    handleDrag(i.Position)
                end
            end)
            endConn = UserInputService.InputEnded:Connect(function(i)
                if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
                    dragMode = nil
                end
            end)
            popup.Destroying:Connect(function()
                if moveConn then moveConn:Disconnect() end
                if endConn then endConn:Disconnect() end
            end)
            hexBox.FocusLost:Connect(function()
                local parsed = hexToColor(hexBox.Text)
                if parsed then
                    commitColor(parsed, alpha, true)
                    syncVisuals()
                else
                    hexBox.Text = colorToHex(color)
                end
            end)
        end

        maid:Add(swatch.MouseButton1Click:Connect(openPicker))

        h.GetValue = function() return color end
        h.GetTransparency = function() return alpha end
        h.SetValue = function(c, a) commitColor(typeof(c) == "Color3" and c or color, a, false) end
        h.OnChanged = function(fn) emitter.Connect(fn) end
        return h
    end
    function container:AddColorPicker(name, default, callback, flag, opts)
        opts = type(opts) == "table" and opts or {}
        return self:CreateColorPicker({
            Name = name, Default = default, Callback = callback, Flag = flag,
            Transparency = opts.Transparency, Tooltip = opts.Tooltip,
        })
    end

    -- ========================================================================
    -- Layout Containers: Horizontal Group (HStack) & DependencyBox
    -- ========================================================================

    function container:CreateGroup()
        local row = Core.New("Frame", {
            Name = "HGroup",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = nextOrder(),
            ZIndex = 12,
            Parent = parentFrame,
        })
        local gap = 6
        Core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, gap),
            Parent = row,
        })

        local function reflow()
            local kids = {}
            for _, ch in ipairs(row:GetChildren()) do
                if ch:IsA("GuiObject") then table.insert(kids, ch) end
            end
            local n = #kids
            if n == 0 then return end
            local offsetLoss = math.floor(((n - 1) * gap) / n + 0.5)
            for _, k in ipairs(kids) do
                k.Size = UDim2.new(1 / n, -offsetLoss, k.Size.Y.Scale, k.Size.Y.Offset)
            end
        end
        maid:Add(row.ChildAdded:Connect(function() task.defer(reflow) end))
        maid:Add(row.ChildRemoved:Connect(function() task.defer(reflow) end))

        local groupObj = {
            _window = window,
            _tab = tabRef,
            _frame = row,
            _sectionRef = sectionRef,
            _itemOrder = 0,
        }
        function groupObj:_NextOrder()
            self._itemOrder += 1
            return self._itemOrder
        end
        Library._AttachControls(groupObj, window)
        return groupObj
    end
    function container:AddGroup() return self:CreateGroup() end

    function container:CreateDependencyBox(cfg)
        cfg = type(cfg) == "table" and cfg or {}
        local ctrl = cfg.Control
        local cond = cfg.Condition or function(v) return v == true end

        local box = Core.New("Frame", {
            Name = "DependencyBox",
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Visible = false,
            LayoutOrder = nextOrder(),
            ZIndex = 12,
            Parent = parentFrame,
        })
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 7),
            Parent = box,
        })

        local function evaluate()
            if not ctrl or type(ctrl.GetValue) ~= "function" then
                box.Visible = false
                return
            end
            local ok, show = pcall(cond, ctrl.GetValue())
            box.Visible = ok and (show == true) or false
        end

        if ctrl and type(ctrl._dependents) == "table" then
            table.insert(ctrl._dependents, evaluate)
        end

        local depObj = {
            _window = window,
            _tab = tabRef,
            _frame = box,
            _sectionRef = sectionRef,
            _itemOrder = 0,
            Refresh = evaluate,
            SetVisible = function(v) box.Visible = v == true end,
            Destroy = function() if box.Parent then box:Destroy() end end,
        }
        function depObj:_NextOrder()
            self._itemOrder += 1
            return self._itemOrder
        end
        Library._AttachControls(depObj, window)
        task.defer(evaluate)
        return depObj
    end
    function container:AddDependencyBox(control, conditionFn)
        return self:CreateDependencyBox({ Control = control, Condition = conditionFn })
    end
end
-- END OF CHUNK 3 / 4
-- ============================================================================
-- ModernUI Library v2.1.0 | CHUNK 4 OF 4: Toasts, Dialogs, Settings & Export
-- Paste directly after Chunk 3. No edits to Chunks 1-3 required.
-- ============================================================================

local MAX_VISIBLE_TOASTS = 6

local NOTIF_STYLES = {
    info    = { Token = "Info",    Icon = "info" },
    success = { Token = "Success", Icon = "check" },
    warning = { Token = "Warning", Icon = "alert-triangle" },
    error   = { Token = "Danger",  Icon = "x" },
}

local function attachWindowModals(Window)
    local themeCtrl = Window._theme
    local toastRoot = Window._toastRoot
    local modalRoot = Window._modalRoot

    if toastRoot then
        toastRoot.ClipsDescendants = false
    end

    local toastSeq = 0
    local activeToasts = {}
    local dialogDepth = 0

    -- ========================================================================
    -- 12. Stacked Spring Notifications (Live Countdown Bar + Hover Pause)
    -- ========================================================================

    function Window:Notify(cfg)
        if self._destroyed or not toastRoot or not toastRoot.Parent then
            return { Close = function() end }
        end

        cfg = type(cfg) == "table" and cfg or { Message = tostring(cfg or "") }
        local kind = tostring(cfg.Type or "info"):lower()
        local style = NOTIF_STYLES[kind] or NOTIF_STYLES.info
        local accentToken = style.Token
        local iconName = cfg.Icon or style.Icon

        local titleText = Core.Loc(tostring(cfg.Title or (kind:sub(1, 1):upper() .. kind:sub(2))))
        local msgText = Core.Loc(tostring(cfg.Message or cfg.Content or ""))
        local isSticky = (cfg.Duration == false) or (cfg.Duration == 0)
        local duration = isSticky and 0 or math.max(0.5, tonumber(cfg.Duration) or 4)
        local clickToClose = cfg.ClickToClose ~= false

        -- Evict oldest toast when stack hits cap
        while #activeToasts >= MAX_VISIBLE_TOASTS do
            local oldest = activeToasts[1]
            if oldest and oldest.Close then
                oldest.Close()
            else
                table.remove(activeToasts, 1)
            end
        end

        toastSeq += 1
        local toastW = 286
        local textMaxW = toastW - 60
        local msgBounds = (msgText ~= "")
            and Core.MeasureText(msgText, Core.Fonts.Regular, 11, textMaxW)
            or Vector2.new(0, 0)
        local bodyH = (msgText ~= "") and (math.ceil(msgBounds.Y) + 3) or 0
        local barReserve = isSticky and 0 or 6
        local cardH = math.max(isSticky and 48 or 54, 10 + 16 + bodyH + 10 + barReserve)

        -- Outer slot managed by UIListLayout (collapses smoothly on close)
        local holder = Core.New("Frame", {
            Name = "ToastSlot_" .. toastSeq,
            Size = UDim2.new(1, 0, 0, cardH),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            LayoutOrder = toastSeq,
            ZIndex = 91,
            Parent = toastRoot,
        })

        -- Animated inner toast card (slides independently of UIListLayout)
        local card = Core.New("TextButton", {
            Name = "ToastCard",
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 320, 0.5, 0),
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 0.04,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 92,
            Parent = holder,
        })
        themeCtrl:Bind(card, "BackgroundColor3", "Elevated")
        Core.Corner(card, 10)
        local cStroke = Core.Stroke(card, themeCtrl.Colors.Stroke, 1, 0.34)
        themeCtrl:Bind(cStroke, "Color", "Stroke")

        local cardScale = Core.New("UIScale", { Scale = 0.92, Parent = card })

        -- Subtle left accent stripe
        local stripe = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 6, 0.5, isSticky and 0 or -2),
            Size = UDim2.new(0, 3, 1, isSticky and -18 or -22),
            BorderSizePixel = 0,
            ZIndex = 93,
            Parent = card,
        })
        Core.Corner(stripe, 2)
        themeCtrl:Bind(stripe, "BackgroundColor3", accentToken)

        -- Tinted circular icon badge
        local iconBadge = Core.New("Frame", {
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, 16, 0.5, isSticky and 0 or -2),
            Size = UDim2.fromOffset(22, 22),
            BackgroundTransparency = 0.82,
            BorderSizePixel = 0,
            ZIndex = 93,
            Parent = card,
        })
        Core.Corner(iconBadge, 11)
        themeCtrl:Bind(iconBadge, "BackgroundColor3", accentToken)

        local ic = Core.CreateIcon(iconName, 12, themeCtrl.Colors[accentToken], iconBadge)
        ic.AnchorPoint = Vector2.new(0.5, 0.5)
        ic.Position = UDim2.fromScale(0.5, 0.5)
        ic.ZIndex = 94

        -- Text stack
        local textBox = Core.New("Frame", {
            Position = UDim2.fromOffset(46, 8),
            Size = UDim2.new(1, -68, 1, isSticky and -16 or -21),
            BackgroundTransparency = 1,
            ZIndex = 93,
            Parent = card,
        })
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 2),
            Parent = textBox,
        })

        local tLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 16),
            BackgroundTransparency = 1,
            RichText = true,
            Text = titleText,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 1,
            ZIndex = 94,
            Parent = textBox,
        })
        Core.ApplyFont(tLbl, "Bold", 12, themeCtrl.Colors.Text)
        themeCtrl:Bind(tLbl, "TextColor3", "Text")

        if msgText ~= "" then
            local mLbl = Core.New("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                RichText = true,
                TextWrapped = true,
                Text = msgText,
                TextXAlignment = Enum.TextXAlignment.Left,
                LayoutOrder = 2,
                ZIndex = 94,
                Parent = textBox,
            })
            Core.ApplyFont(mLbl, "Regular", 11, themeCtrl.Colors.SubText)
            themeCtrl:Bind(mLbl, "TextColor3", "SubText")
        end

        -- Small dismiss button
        local closeBtn = Core.New("TextButton", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, -7, 0, 7),
            Size = UDim2.fromOffset(18, 18),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 94,
            Parent = card,
        })
        local closeIc = Core.CreateIcon("x", 10, themeCtrl.Colors.Muted, closeBtn)
        closeIc.AnchorPoint = Vector2.new(0.5, 0.5)
        closeIc.Position = UDim2.fromScale(0.5, 0.5)
        closeIc.ZIndex = 95

        -- Inset live progress countdown bar
        local progFill = nil
        if not isSticky then
            local progTrack = Core.New("Frame", {
                AnchorPoint = Vector2.new(0.5, 1),
                Position = UDim2.new(0.5, 0, 1, -6),
                Size = UDim2.new(1, -20, 0, 3),
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                ZIndex = 93,
                Parent = card,
            })
            themeCtrl:Bind(progTrack, "BackgroundColor3", "InputBg")
            Core.Corner(progTrack, 2)

            progFill = Core.New("Frame", {
                Size = UDim2.fromScale(1, 1),
                BorderSizePixel = 0,
                ZIndex = 94,
                Parent = progTrack,
            })
            themeCtrl:Bind(progFill, "BackgroundColor3", accentToken)
            Core.Corner(progFill, 2)
        end

        -- Spring physics for slide, pop, and slot height collapse
        local slideSpring = Core.Spring.new(320, 310, 26, function(x)
            if card.Parent then card.Position = UDim2.new(0, x, 0.5, 0) end
        end)
        local scaleSpring = Core.Spring.new(0.92, 340, 26, function(s)
            if cardScale.Parent then cardScale.Scale = s end
        end)
        local heightSpring = Core.Spring.new(cardH, 270, 28, function(h)
            if holder.Parent then holder.Size = UDim2.new(1, 0, 0, math.max(0, h)) end
        end)

        slideSpring:SetTarget(0)
        scaleSpring:SetTarget(1)

        local closed = false
        local paused = false
        local remaining = duration
        local conns = {}

        local function disconnectAll()
            for _, c in ipairs(conns) do
                if c and c.Connected then c:Disconnect() end
            end
            table.clear(conns)
        end

        local handle = {}
        local function closeToast()
            if closed then return end
            closed = true
            disconnectAll()

            for i = #activeToasts, 1, -1 do
                if activeToasts[i] == handle then
                    table.remove(activeToasts, i)
                    break
                end
            end

            if holder.Parent then
                slideSpring:SetTarget(340)
                scaleSpring:SetTarget(0.90)
                heightSpring:SetTarget(0)
                task.delay(0.28, function()
                    slideSpring:Destroy()
                    scaleSpring:Destroy()
                    heightSpring:Destroy()
                    if holder.Parent then holder:Destroy() end
                end)
            else
                slideSpring:Destroy()
                scaleSpring:Destroy()
                heightSpring:Destroy()
            end
        end

        handle.Close = closeToast
        handle.SetTitle = function(t) if tLbl.Parent then tLbl.Text = Core.Loc(t) end end
        table.insert(activeToasts, handle)

        table.insert(conns, holder.Destroying:Connect(function()
            if not closed then
                closed = true
                disconnectAll()
                slideSpring:Destroy()
                scaleSpring:Destroy()
                heightSpring:Destroy()
            end
        end))

        table.insert(conns, closeBtn.MouseButton1Click:Connect(closeToast))
        table.insert(conns, card.MouseEnter:Connect(function()
            paused = true
            if not closed then scaleSpring:SetTarget(1.015) end
        end))
        table.insert(conns, card.MouseLeave:Connect(function()
            paused = false
            if not closed then scaleSpring:SetTarget(1) end
        end))
        if clickToClose then
            table.insert(conns, card.MouseButton1Click:Connect(closeToast))
        end

        if not isSticky then
            table.insert(conns, RunService.Heartbeat:Connect(function(dt)
                if closed or self._destroyed then
                    closeToast()
                    return
                end
                if paused then return end
                remaining -= dt
                if progFill and progFill.Parent then
                    progFill.Size = UDim2.new(math.clamp(remaining / duration, 0, 1), 0, 1, 0)
                end
                if remaining <= 0 then
                    closeToast()
                end
            end))
        end

        return handle
    end

    -- ========================================================================
    -- 13. Modal Dialog (Dimmed Backdrop, Spring Card, Button Variants & Esc)
    -- ========================================================================

    function Window:Dialog(cfg)
        if self._destroyed or not modalRoot or not modalRoot.Parent then
            return { Close = function() end, IsOpen = function() return false end }
        end

        self:_ClosePopup()
        self:_HideTooltip()

        cfg = type(cfg) == "table" and cfg or {}
        dialogDepth += 1
        local baseZ = 80 + dialogDepth * 6
        local dismissible = cfg.Dismissible ~= false
        local closeOnBackdrop = cfg.CloseOnBackdrop == true

        -- Full-screen modal backdrop blocks underlying clicks
        local backdrop = Core.New("TextButton", {
            Name = "DialogBackdrop_" .. dialogDepth,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Active = true,
            ZIndex = baseZ,
            Parent = modalRoot,
        })
        Core.Tween(backdrop, "Fast", { BackgroundTransparency = 0.48 })

        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local modalW = math.clamp(tonumber(cfg.Width) or 350, 260, math.max(260, vp.X - 32))

        local card = Core.New("Frame", {
            Name = "DialogCard",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(modalW, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 0.03,
            BorderSizePixel = 0,
            Active = true,
            ZIndex = baseZ + 2,
            Parent = backdrop,
        })
        themeCtrl:Bind(card, "BackgroundColor3", "Surface")
        Core.Corner(card, 12)
        Core.ApplyGlass(card, themeCtrl, { Glass = self._glassEnabled, BlurStrength = "Light" })


        local dScale = Core.New("UIScale", { Scale = 0.88, Parent = card })
        local scaleSpring = Core.Spring.new(0.88, 340, 25, function(s)
            if dScale.Parent then dScale.Scale = s end
        end)
        scaleSpring:SetTarget(1)

        local inner = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            ZIndex = baseZ + 3,
            Parent = card,
        })
        Core.Pad(inner, 16, 14, 18, 18)
        Core.New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 10),
            Parent = inner,
        })

        -- Header row (optional icon + title)
        local headRow = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 24),
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            ZIndex = baseZ + 3,
            Parent = inner,
        })
        Core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 9),
            Parent = headRow,
        })

        if cfg.Icon then
            local icWrap = Core.New("Frame", {
                Size = UDim2.fromOffset(24, 24),
                BackgroundTransparency = 0.82,
                BorderSizePixel = 0,
                LayoutOrder = 1,
                ZIndex = baseZ + 3,
                Parent = headRow,
            })
            Core.Corner(icWrap, 7)
            themeCtrl:Bind(icWrap, "BackgroundColor3", "Accent")
            local ic = Core.CreateIcon(cfg.Icon, 13, themeCtrl.Colors.Accent, icWrap)
            ic.AnchorPoint = Vector2.new(0.5, 0.5)
            ic.Position = UDim2.fromScale(0.5, 0.5)
            ic.ZIndex = baseZ + 4
        end

        local titleLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, cfg.Icon and -34 or 0, 1, 0),
            BackgroundTransparency = 1,
            RichText = true,
            Text = Core.Loc(cfg.Title or "Confirm"),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = 2,
            ZIndex = baseZ + 3,
            Parent = headRow,
        })
        Core.ApplyFont(titleLbl, "Bold", 15, themeCtrl.Colors.Text)
        themeCtrl:Bind(titleLbl, "TextColor3", "Text")

        -- Content body
        local bodyLbl = Core.New("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            RichText = true,
            TextWrapped = true,
            Text = Core.Loc(cfg.Content or cfg.Message or ""),
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = baseZ + 3,
            Parent = inner,
        })
        Core.ApplyFont(bodyLbl, "Regular", 12, themeCtrl.Colors.SubText)
        themeCtrl:Bind(bodyLbl, "TextColor3", "SubText")

        -- Subtle divider above footer buttons
        local sep = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 1),
            BackgroundTransparency = 0.5,
            BorderSizePixel = 0,
            LayoutOrder = 3,
            ZIndex = baseZ + 3,
            Parent = inner,
        })
        themeCtrl:Bind(sep, "BackgroundColor3", "StrokeSoft")

        -- Buttons row
        local btnRow = Core.New("Frame", {
            Size = UDim2.new(1, 0, 0, 32),
            BackgroundTransparency = 1,
            LayoutOrder = 4,
            ZIndex = baseZ + 3,
            Parent = inner,
        })
        Core.New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 8),
            Parent = btnRow,
        })

        local closed = false
        local escConn = nil

        local function cleanupConnections()
            if escConn and escConn.Connected then escConn:Disconnect() end
            escConn = nil
        end

        local function closeDialog()
            if closed then return end
            closed = true
            dialogDepth = math.max(0, dialogDepth - 1)
            cleanupConnections()

            if backdrop.Parent then
                scaleSpring:SetTarget(0.90)
                Core.Tween(backdrop, "Close", { BackgroundTransparency = 1 })
                task.delay(0.20, function()
                    scaleSpring:Destroy()
                    if backdrop.Parent then backdrop:Destroy() end
                end)
            else
                scaleSpring:Destroy()
            end
        end

        backdrop.Destroying:Connect(function()
            cleanupConnections()
            scaleSpring:Destroy()
            if not closed then
                closed = true
                dialogDepth = math.max(0, dialogDepth - 1)
            end
        end)

        if closeOnBackdrop then
            backdrop.MouseButton1Click:Connect(closeDialog)
        end

        if dismissible then
            escConn = UserInputService.InputBegan:Connect(function(inp)
                if not closed and inp.KeyCode == Enum.KeyCode.Escape then
                    closeDialog()
                end
            end)
        end

        local variantMap = {
            primary   = { Bg = "Accent",   Hover = "AccentHover", Text = "AccentText", Border = false },
            danger    = { Bg = "Danger",   Hover = "Danger",      Text = "AccentText", Border = false },
            success   = { Bg = "Success",  Hover = "Success",     Text = "AccentText", Border = false },
            warning   = { Bg = "Warning",  Hover = "Warning",     Text = "AccentText", Border = false },
            secondary = { Bg = "Card",     Hover = "CardHover",   Text = "Text",       Border = true },
            default   = { Bg = "Card",     Hover = "CardHover",   Text = "Text",       Border = true },
        }

        local btnList = (type(cfg.Buttons) == "table" and #cfg.Buttons > 0)
            and cfg.Buttons
            or { { Title = "OK", Variant = "primary" } }

        for idx, bCfg in ipairs(btnList) do
            local vKey = tostring(bCfg.Variant or "secondary"):lower()
            local vStyle = variantMap[vKey] or variantMap.secondary
            local btn = Core.New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                Size = UDim2.fromOffset(0, 30),
                BackgroundTransparency = vStyle.Border and 0.1 or 0.04,
                Text = Core.Loc(bCfg.Title or "OK"),
                AutoButtonColor = false,
                LayoutOrder = idx,
                ZIndex = baseZ + 4,
                Parent = btnRow,
            })
            themeCtrl:Bind(btn, "BackgroundColor3", vStyle.Bg)
            Core.ApplyFont(btn, "Bold", 12, themeCtrl.Colors[vStyle.Text])
            themeCtrl:Bind(btn, "TextColor3", vStyle.Text)
            Core.Corner(btn, 7)
            Core.Pad(btn, 0, 0, 14, 14)
            if vStyle.Border then
                local bs = Core.Stroke(btn, themeCtrl.Colors.Stroke, 1, 0.35)
                themeCtrl:Bind(bs, "Color", "Stroke")
            end

            btn.MouseEnter:Connect(function()
                Core.Tween(btn, "Fast", {
                    BackgroundColor3 = themeCtrl.Colors[vStyle.Hover],
                    BackgroundTransparency = 0,
                })
            end)
            btn.MouseLeave:Connect(function()
                Core.Tween(btn, "Fast", {
                    BackgroundColor3 = themeCtrl.Colors[vStyle.Bg],
                    BackgroundTransparency = vStyle.Border and 0.1 or 0.04,
                })
            end)
            btn.MouseButton1Click:Connect(function()
                Core.Ripple(btn, Color3.new(1, 1, 1))
                local shouldClose = (bCfg.CloseOnClick ~= false)
                if shouldClose then closeDialog() end
                if type(bCfg.Callback) == "function" then
                    local ok, err = pcall(bCfg.Callback)
                    if not ok then warn("[ModernUI] Dialog callback error:", err) end
                end
            end)
        end

        return {
            Close = closeDialog,
            IsOpen = function() return not closed end,
            SetTitle = function(t) if titleLbl.Parent then titleLbl.Text = Core.Loc(t) end end,
            SetContent = function(c) if bodyLbl.Parent then bodyLbl.Text = Core.Loc(c) end end,
        }
    end

    -- ========================================================================
    -- 14. Turnkey Settings Tab (Returns Tab so Users Can Extend It)
    -- ========================================================================

    function Window:AddSettingsTab(tabName)
        local settingsTab = self:CreateTab(tabName or "Settings", "settings")

        -- Restore persisted UI preferences if previously saved
        local savedTheme = self:GetConfigValue("_ui_theme", nil)
        if type(savedTheme) == "string" and Library._themes[savedTheme] then
            self:SetTheme(savedTheme, false)
        end
        local savedBlur = self:GetConfigValue("_ui_blur", nil)
        if type(savedBlur) == "string" then
            self:SetBlurStrength(savedBlur)
        end
        local savedTrans = self:GetConfigValue("_ui_transparency", nil)
        if type(savedTrans) == "number" then
            self:SetTransparency(savedTrans)
        end
        local savedKey = self:GetConfigValue("_ui_togglekey", nil)
        if type(savedKey) == "string" and Enum.KeyCode[savedKey] then
            self:SetToggleKeybind(Enum.KeyCode[savedKey])
        end

        -- Section 1: Appearance
        local appSec = settingsTab:CreateSection({
            Name = "Appearance",
            Icon = "palette",
            Boxed = true,
            Collapsible = true,
        })

        local themeDrop = appSec:CreateDropdown({
            Name = "Theme",
            Options = Library:GetThemes(),
            Default = self._theme.Name,
            Searchable = false,
            Tooltip = "Cross-fades all UI colors live",
            Callback = function(name)
                self:SetTheme(name, true)
                self:SetConfigValue("_ui_theme", name)
            end,
        })

        self:OnThemeChange(function(newName)
            if themeDrop.GetValue() ~= newName then
                themeDrop.SetValue(newName)
            end
        end)

        appSec:CreateDropdown({
            Name = "Glass Blur Strength",
            Options = { "Off", "Light", "Medium", "Heavy" },
            Default = tostring(self._blurStrength or "Medium"),
            Searchable = false,
            Tooltip = "Uses native UIBlur when enabled (Studio Beta)",
            Callback = function(strength)
                self:SetBlurStrength(strength)
                self:SetConfigValue("_ui_blur", strength)
            end,
        })

        appSec:CreateSlider({
            Name = "Window Transparency",
            Min = 0,
            Max = 50,
            Default = math.floor((self._transparency or 0.08) * 100 + 0.5),
            Step = 1,
            Suffix = "%",
            Tooltip = "0% is opaque, 50% is translucent",
            Callback = function(pct)
                local t = pct / 100
                self:SetTransparency(t)
                self:SetConfigValue("_ui_transparency", t)
            end,
        })

        -- Section 2: Interface & Keybind
        local uiSec = settingsTab:CreateSection({
            Name = "Interface",
            Icon = "sliders",
            Boxed = true,
            Collapsible = true,
        })

        uiSec:CreateKeybind({
            Name = "Toggle UI Keybind",
            Default = self._toggleKey or Enum.KeyCode.RightShift,
            Mode = "Trigger",
            Tooltip = "Click and press any key to rebind (Esc cancels)",
            ChangedCallback = function(newKey)
                if newKey and newKey ~= Enum.KeyCode.Unknown then
                    self:SetToggleKeybind(newKey)
                    self:SetConfigValue("_ui_togglekey", newKey.Name)
                    self:Notify({
                        Title = "Keybind Updated",
                        Message = "Toggle UI bound to " .. newKey.Name .. ".",
                        Type = "info",
                        Duration = 2.5,
                    })
                end
            end,
        })

        uiSec:CreateToggle({
            Name = "Auto-Save Default Config",
            Default = self._autoSave == true,
            Tooltip = "Automatically saves default.json after changes",
            Callback = function(enabled)
                self:EnableAutoSave(enabled)
            end,
        })

        uiSec:CreateButton({
            Name = "Hide Window",
            Icon = "eye",
            Tooltip = "Hides the UI (reopen with keybind or floating pill)",
            Callback = function()
                self:SetVisible(false)
            end,
        })

        -- Section 3: Configuration Save / Load / Reset
        local cfgSec = settingsTab:CreateSection({
            Name = "Config Manager",
            Icon = "folder",
            Boxed = true,
            Collapsible = true,
        })

        cfgSec:CreateLabel({
            Text = "Path: " .. self:GetConfigPath("default"),
            Size = 11,
        })

        local cfgRow = cfgSec:CreateGroup()
        cfgRow:CreateButton({
            Name = "Save",
            Variant = "primary",
            Tooltip = "Writes current config to default.json",
            Callback = function()
                local ok = self:SaveConfig("default")
                self:Notify({
                    Title = ok and "Config Saved" or "Save Unavailable",
                    Message = ok and self:GetConfigPath("default") or "Optional filesystem API unavailable here.",
                    Type = ok and "success" or "warning",
                    Duration = 3,
                })
            end,
        })
        cfgRow:CreateButton({
            Name = "Load",
            Tooltip = "Loads default.json and syncs flagged controls",
            Callback = function()
                local ok = self:LoadConfig("default")
                if ok then
                    local t = self:GetConfigValue("_ui_theme", nil)
                    if type(t) == "string" and Library._themes[t] then self:SetTheme(t, true) end
                    local b = self:GetConfigValue("_ui_blur", nil)
                    if type(b) == "string" then self:SetBlurStrength(b) end
                    local tr = self:GetConfigValue("_ui_transparency", nil)
                    if type(tr) == "number" then self:SetTransparency(tr) end
                    local k = self:GetConfigValue("_ui_togglekey", nil)
                    if type(k) == "string" and Enum.KeyCode[k] then self:SetToggleKeybind(Enum.KeyCode[k]) end
                end
                self:Notify({
                    Title = ok and "Config Loaded" or "Load Failed",
                    Message = ok and "Applied default.json values." or "No saved default.json found.",
                    Type = ok and "info" or "warning",
                    Duration = 3,
                })
            end,
        })
        cfgRow:CreateButton({
            Name = "Reset",
            Variant = "danger",
            DoubleClick = true,
            Tooltip = "Double-click to wipe in-memory config table",
            Callback = function()
                self:ResetConfig()
                self:Notify({
                    Title = "Config Cleared",
                    Message = "In-memory config dictionary has been reset.",
                    Type = "warning",
                    Duration = 2.5,
                })
            end,
        })

        -- Section 4: Library Meta & Destroy UI
        local infoSec = settingsTab:CreateSection({
            Name = "Library",
            Icon = "info",
            Boxed = true,
            Collapsible = true,
        })

        infoSec:CreateLabel({
            Text = ("ModernUI Library v%s  •  BuilderSans + Spring Engine"):format(tostring(Library.Version)),
            Size = 11,
        })

        infoSec:CreateButton({
            Name = "Destroy UI",
            Description = "Double-click to unload the window and clean up all listeners.",
            Variant = "danger",
            Icon = "trash",
            DoubleClick = true,
            Callback = function()
                self:Destroy()
            end,
        })

        return settingsTab
    end
end

-- Wrap Chunk 2's CreateWindow so all extensions attach automatically
local _baseCreateWindow = Library.CreateWindow
function Library:CreateWindow(cfg)
    local window = _baseCreateWindow(self, cfg)
    if not window then return nil end
    attachWindowModals(window)
    return window
end

-- ============================================================================
-- Export
-- ============================================================================

return Library
-- END OF CHUNK 4 / 4
