local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer and (LocalPlayer:FindFirstChildOfClass("PlayerGui") or LocalPlayer:WaitForChild("PlayerGui", 15))
local gEnv = (type(getgenv) == "function" and getgenv()) or nil

local GUI_NAME = "RAMHubFishItUI"
local ICON_ASSET_ID = 82229065321568

local function warnf(...)
        warn("[RAMHub]", ...)
end

-- Pembersih sisa versi/eksekusi sebelumnya secara menyeluruh
local function cleanupPreviousVersions()
        local targets = { gEnv, _G }
        for _, tbl in ipairs(targets) do
                if type(tbl) == "table" then
                        for _, fnName in ipairs({ "RAMHubShutdown", "RAMHubTestShutdown" }) do
                                if type(tbl[fnName]) == "function" then
                                        pcall(tbl[fnName])
                                end
                                tbl[fnName] = nil
                        end
                end
        end

        local nextRunId = 1
        for _, tbl in ipairs(targets) do
                if type(tbl) == "table" and type(tbl.__RAMHubRunId) == "number" then
                        nextRunId = math.max(nextRunId, tbl.__RAMHubRunId + 1)
                end
        end
        for _, tbl in ipairs(targets) do
                if type(tbl) == "table" then
                        tbl.__RAMHubRunId = nextRunId
                end
        end

        if PlayerGui then
                pcall(function()
                        for _, child in ipairs(PlayerGui:GetChildren()) do
                                if child.Name == GUI_NAME
                                        or child.Name == "RAMHubPingFpsBadge"
                                        or child.Name == "RAMHubCustomCatchNotif"
                                        or string.find(child.Name, "^RAMHub")
                                then
                                        child:Destroy()
                                end
                        end
                end)
        end

        return nextRunId
end

local RUN_ID = cleanupPreviousVersions()

local H = {
        alive = true,
        conns = {},
        cards = {},
        onShutdown = {},
        ctrl = {},
        sessionId = 0,
        needsSessionReset = false,
        recentCatch = false,
}

local function isCurrentRun()
        if not H.alive then return false end
        for _, tbl in ipairs({ gEnv, _G }) do
                if type(tbl) == "table" and type(tbl.__RAMHubRunId) == "number" and tbl.__RAMHubRunId ~= RUN_ID then
                        return false
                end
        end
        return true
end

function H.trackConn(c)
        if c then table.insert(H.conns, c) end
        return c
end

function H.trim(s)
        return string.gsub(tostring(s or ""), "^%s*(.-)%s*$", "%1")
end

function H.fmt(num)
        local n = tonumber(num) or 0
        local function f(v, suf)
                local s = string.format("%.2f", v)
                s = string.gsub(s, "%.?0+$", "")
                return s .. suf
        end
        if n >= 1000000 then return f(n / 1000000, "M") end
        if n >= 1000 then return f(n / 1000, "K") end
        return tostring(math.floor(n))
end

H.C = {
        BG_WINDOW = Color3.fromRGB(13, 18, 28),
        BG_SIDEBAR = Color3.fromRGB(17, 24, 38),
        BG_CARD = Color3.fromRGB(24, 33, 51),
        BG_INPUT = Color3.fromRGB(14, 20, 32),
        ACCENT = Color3.fromRGB(59, 130, 246),
        ACCENT_BTN = Color3.fromRGB(37, 99, 235),
        TEXT = Color3.fromRGB(241, 245, 249),
        MUTED = Color3.fromRGB(148, 163, 184),
        BORDER = Color3.fromRGB(43, 58, 86),
}

H.ShopRods = {
        { id = 1, name = "Starter Rod", buyArg = 1, price = 50 },
        { id = 2, name = "Luck Rod", buyArg = 2, price = 225 },
        { id = 3, name = "Carbon Rod", buyArg = 3, price = 750 },
        { id = 4, name = "Grass Rod", buyArg = 4, price = 1500 },
        { id = 5, name = "Demascus Rod", buyArg = 5, price = 3000 },
        { id = 6, name = "Ice Rod", buyArg = 6, price = 5000 },
        { id = 7, name = "Lucky Rod", buyArg = 7, price = 15000 },
        { id = 8, name = "Midnight Rod", buyArg = 8, price = 50000 },
        { id = 9, name = "Seabreeze Rod", buyArg = 9, price = 95000 },
        { id = 10, name = "Eclipse Rod", buyArg = 10, price = 150000 },
        { id = 11, name = "Steampunk Rod", buyArg = 11, price = 215000 },
        { id = 12, name = "Chrome Rod", buyArg = 12, price = 437000 },
        { id = 13, name = "Fluorescent Rod", buyArg = 13, price = 715000 },
        { id = 14, name = "Astral Rod", buyArg = 14, price = 1000000 },
        { id = 15, name = "Magma Rod", buyArg = 15, price = 1000000 },
        { id = 16, name = "Ares Rod", buyArg = 16, price = 3000000 },
        { id = 17, name = "Angler Rod", buyArg = 17, price = 8000000 },
        { id = 18, name = "Bamboo Rod", buyArg = 18, price = 12000000 },
}

H.ShopBaits = {
        { name = "Topwater Bait", buyArg = 10, price = 100 },
        { name = "Luck Bait", buyArg = 2, price = 1000 },
        { name = "Midnight Bait", buyArg = 3, price = 3000 },
        { name = "Nature Bait", buyArg = 17, price = 83500 },
        { name = "Chroma Bait", buyArg = 6, price = 290000 },
        { name = "Dark Matter Bait", buyArg = 8, price = 630000 },
        { name = "Corrupt Bait", buyArg = 15, price = 1148484 },
        { name = "Aether Bait", buyArg = 16, price = 3700000 },
        { name = "Floral Bait", buyArg = 20, price = 4000000 },
        { name = "Eldritch Spirit", buyArg = 49, price = 5000000 },
}

H.ShopCharms = {
        { name = "Clockwork Charm", buyArg = 30, label = "Clockwork Charm - 100 Stones" },
        { name = "Clover Charm", buyArg = 4, label = "Clover Charm - 5K Coins" },
        { name = "Star Charm", buyArg = 21, label = "Star Charm - 5K Coins" },
        { name = "Chocolate Charm", buyArg = 18, label = "Chocolate Charm - 6K Coins" },
        { name = "Pastel Egg Charm", buyArg = 17, label = "Pastel Egg Charm - 10K Coins" },
        { name = "Coffin Charm", buyArg = 28, label = "Coffin Charm - 12K Coins" },
        { name = "Game Buddy", buyArg = 22, label = "Game Buddy - 15K Coins" },
        { name = "Magma Charm", buyArg = 3, label = "Magma Charm - 20K Coins" },
        { name = "Radioactive Charm", buyArg = 16, label = "Radioactive Charm - 20K Coins" },
        { name = "Meteor Charm", buyArg = 15, label = "Meteor Charm - 35K Coins" },
        { name = "Algae Charm", buyArg = 2, label = "Algae Charm - 40K Coins" },
        { name = "Squid Charm", buyArg = 27, label = "Squid Charm - 40K Coins" },
        { name = "Whale Charm", buyArg = 24, label = "Whale Charm - 60K Coins" },
        { name = "Bone Charm", buyArg = 1, label = "Bone Charm - 70K Coins" },
        { name = "Jelly Charm", buyArg = 23, label = "Jelly Charm - 70K Coins" },
        { name = "Lochness Charm", buyArg = 25, label = "Lochness Charm - 100K Coins" },
}

H.RarityOptions = {
        { tier = nil, label = "All Rarity" },
        { tier = 1, label = "T1: Common" },
        { tier = 2, label = "T2: Uncommon" },
        { tier = 3, label = "T3: Rare" },
        { tier = 4, label = "T4: Epic" },
        { tier = 5, label = "T5: Legendary" },
        { tier = 6, label = "T6: Mythic" },
        { tier = 7, label = "T7: SECRET" },
}

H.CleanMutations = {
        "Shiny",
        "1x1x1x1",
        "1x1x1x1 Rage",
        "8-Bit",
        "Abyssal",
        "Albino",
        "Arctic Frost",
        "Aurora",
        "Bewitched",
        "Binary",
        "Birthday",
        "Bloodmoon",
        "Blueprint",
        "Carrot",
        "Cave Crystal",
        "Color Burn",
        "Corrupt",
        "Cosmic",
        "Crystalized",
        "Cupid",
        "Disco",
        "Duskbreaker",
        "Elemental",
        "Equinox",
        "Fairy Dust",
        "Festive",
        "Fire",
        "Frozen",
        "Galaxy",
        "Gemstone",
        "Ghost",
        "Glitch",
        "Gold",
        "Haunted",
        "Heartbreaker",
        "Holographic",
        "Invasion",
        "Lava",
        "Leviathan Rage",
        "Lightning",
        "Midnight",
        "Moon Fragment",
        "Noob",
        "Pastel",
        "Purple Bloodmoon",
        "Radioactive",
        "Sandy",
        "Shark",
        "Snow",
        "Solar",
        "Sparkletime",
        "Stone",
        "Strawberry",
        "Water Impact",
}

H.MerchantCatalogMap = {
        ["fluorescent rod"] = { id = 1, price = 685000 },
        ["hazmat rod"] = { id = 2, price = 1380000 },
        ["singularity bait"] = { id = 3, price = 8200000 },
        ["royal bait"] = { id = 4, price = 425000 },
        ["luck totem"] = { id = 5, price = 650000 },
        ["mystery crate"] = { id = 6, price = 0 },
        ["shiny totem"] = { id = 7, price = 400000 },
        ["mutation totem"] = { id = 8, price = 800000 },
}

H.MerchantFallback = {
        { name = "Fluorescent Rod", buyArg = 1, label = "Fluorescent Rod - 685K" },
        { name = "Hazmat Rod", buyArg = 2, label = "Hazmat Rod - 1.38M" },
        { name = "Singularity Bait", buyArg = 3, label = "Singularity Bait - 8.2M" },
        { name = "Royal Bait", buyArg = 4, label = "Royal Bait - 425K" },
        { name = "Luck Totem", buyArg = 5, label = "Luck Totem - 650K" },
        { name = "Shiny Totem", buyArg = 7, label = "Shiny Totem - 400K" },
        { name = "Mutation Totem", buyArg = 8, label = "Mutation Totem - 800K" },
}

H.TeleportLocations = {
        { name = "Acient Ruin", cf = CFrame.new(6075.52, -585.92, 4626.29) },
        { name = "Ancient Jungle", cf = CFrame.new(1473.96, 7.62, -340.60) },
        { name = "Cloudstone Depths", cf = CFrame.new(1202.45, 662.50, -5906.48) },
        { name = "Cloudstone Temple", cf = CFrame.new(131.99, 681.13, -5600.20) },
        { name = "Copper Canyon - LOKASI 1", cf = CFrame.new(-4227.46, 10.23, 606.43) },
        { name = "Copper Canyon - LOKASI 2", cf = CFrame.new(-4208.90, 60.48, 441.25) },
        { name = "Copper Canyon Mines", cf = CFrame.new(-4054.90, -546.87, 579.35) },
        { name = "Corral Reefs", cf = CFrame.new(-2921.27, 3.25, 2084.17) },
        { name = "Creater", cf = CFrame.new(945.22, 3.09, 5052.74) },
        { name = "Elemental Island", cf = CFrame.new(-859.99, 56.06, 5311.90) },
        { name = "Elemental Island - BLIZZARD", cf = CFrame.new(-1089.14, 142.09, 5577.94) },
        { name = "Elemental Island - Blizzard", cf = CFrame.new(-834.38, 18.97, 5054.68) },
        { name = "Elemental Island - STROM", cf = CFrame.new(-859.99, 56.06, 5311.90) },
        { name = "Elemental Island - Strom", cf = CFrame.new(-914.24, 30.06, 5114.68) },
        { name = "Elemental Island - VOLCANO", cf = CFrame.new(-820.79, 59.37, 5289.58) },
        { name = "Elemental Island - Volcano", cf = CFrame.new(-749.51, 7.29, 5195.48) },
        { name = "Esoteric Depths", cf = CFrame.new(3251.44, -1301.53, 1374.68) },
        { name = "Esoteric Grove", cf = CFrame.new(2407.23, -1150.31, 1388.17) },
        { name = "Fisherman Island", cf = CFrame.new(40.70, 9.88, 2810.95) },
        { name = "Gloomcap Grotto", cf = CFrame.new(5940.17, -850.19, 12468.71) },
        { name = "Highwind Isles", cf = CFrame.new(398.15, 1893.70, -5596.69) },
        { name = "Kohana", cf = CFrame.new(-653.01, 16.45, 442.31) },
        { name = "Kohana Lab", cf = CFrame.new(-201.61, 63.56, 475.35) },
        { name = "Kohana Volcano", cf = CFrame.new(-599.92, 47.40, 191.21) },
        { name = "Lava Basin", cf = CFrame.new(955.67, 85.86, -10185.14) },
        { name = "Leviathan Room", cf = CFrame.new(3472.98, -287.84, 3471.07) },
        { name = "Lost Isle - Sysimpus", cf = CFrame.new(-3763.43, -135.07, -995.88) },
        { name = "Mariana Trench - _Mariana Trench", cf = CFrame.new(-9255.90, -255.59, -1.05) },
        { name = "Mariana Trench - Titan Pressure", cf = CFrame.new(-9867.53, -84.10, -1188.16) },
        { name = "Pirate's Cove", cf = CFrame.new(3395.99, 4.19, 3471.16) },
        { name = "Planetary Observatory", cf = CFrame.new(439.24, 9.18, 2148.78) },
        { name = "Scared Tample", cf = CFrame.new(1464.72, -21.88, -638.94) },
        { name = "Secret Paseseg", cf = CFrame.new(3445.74, -287.84, 3398.81) },
        { name = "Sewers", cf = CFrame.new(-1484.27, -1041.59, -10418.39) },
        { name = "Stingray Shores", cf = CFrame.new(-2133.88, 16.68, -849.76) },
        { name = "Throne Room - Blizzard", cf = CFrame.new(-1248.29, -855.70, 5639.27) },
        { name = "Throne Room - Strom", cf = CFrame.new(-1305.17, -855.69, 5654.64) },
        { name = "Throne Room - Volcano", cf = CFrame.new(-1334.50, -855.69, 5555.16) },
        { name = "Treasure Pirate", cf = CFrame.new(3349.35, -297.94, 3086.00) },
        { name = "Tresure Room", cf = CFrame.new(-3601.85, -282.70, -1631.80) },
        { name = "Tropical Grove", cf = CFrame.new(-2125.25, 53.49, 3638.28) },
        { name = "Underground Cellar", cf = CFrame.new(2161.39, -91.20, -729.23) },
        { name = "Underwater City", cf = CFrame.new(-3140.19, -643.48, -10408.90) },
        { name = "Volcanic Cavern", cf = CFrame.new(1258.37, 82.95, -10262.13) },
}

table.sort(H.TeleportLocations, function(a, b)
        return string.lower(a.name) < string.lower(b.name)
end)

H.TeleportEvents = {
        {
                name = "Dark Megalodon",
                keywordMatch = function(low)
                        return string.find(low, "megalodon", 1, true) and string.find(low, "dark", 1, true)
                end,
                fallbackCf = CFrame.new(-2115.86, -0.34, -176.03),
        },
        {
                name = "Megalodon",
                keywordMatch = function(low)
                        return string.find(low, "megalodon", 1, true) and not string.find(low, "dark", 1, true)
                end,
                fallbackCf = CFrame.new(-1191.80, -0.34, 3597.50),
        },
}

local MIN_FAST_DELAY = 0.000001
local FIXED_STEP_WAIT = 0.01
local FIXED_CATCH_ANIM_SPEED = 10
local HIDDEN_FAST_CAST_DELAY = 0.001
local HIDDEN_LOOP_DELAY = 0.001

H.State = {
        AutoFish = false,
        FastReel = false,
        StablePerfection = true,
        FpsBooster = false,
        FullBright = false,
        AnimStyle = "Catch Only",
        FastCastDelay = HIDDEN_FAST_CAST_DELAY,
        FastCatchDelay = MIN_FAST_DELAY,
        LoopDelay = HIDDEN_LOOP_DELAY,
        AutoSell = false,
        AutoSellByCount = false,
        SellCountTarget = 50,
        SelectedRarityIndex = 1,
        FavRarityIndex = 1,
        FavMutationIndex = 1,
        AutoRarityFav = false,
        AutoRarityUnfav = false,
        AutoMutFav = false,
        AutoMutUnfav = false,
        CastDelay = 0.25,
        CatchDelay = 2.6,
        SellInterval = 25,
        Angle = -1.233184814453125,
        GoodPower = 0.72,
        PerfectPower = 1,
        Status = "Idle",
        CaughtCount = 0,
        IsOpen = false,
        ActiveTab = "main",
        SearchQuery = "",
        RemoveObtainedNotif = false,
        SkipCutscene = false,
        HideFishingAnim = false,
        ShowPingFps = false,
        AntiAfk = false,
        AntiAfkInterval = 45,
        SelectedRodIndex = 1,
        ShopRod = H.ShopRods[1].name,
        SelectedBaitIndex = 1,
        ShopBait = H.ShopBaits[1].name,
        SelectedMerchantIndex = 1,
        ShopMerchant = "",
        SelectedCharmIndex = 1,
        ShopCharm = H.ShopCharms[1].name,
        SelectedTeleportIndex = 1,
        TeleportSpot = H.TeleportLocations[1].name,
        SelectedEventIndex = 1,
        EventSpot = H.TeleportEvents[1].name,
}

local UI = { Pages = {}, tabOrder = {}, navItems = {}, tabHooks = {}, iconDragging = false }
H.UI = UI

local function clampToScreen(obj, w, h)
        if not obj then return end
        pcall(function()
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
                local p = obj.Position
                local x = math.clamp(p.X.Offset, 0, math.max(0, vp.X - w))
                local y = math.clamp(p.Y.Offset, 0, math.max(0, vp.Y - h))
                obj.Position = UDim2.fromOffset(x, y)
        end)
end

local sg = Instance.new("ScreenGui")
sg.Name = GUI_NAME
sg.DisplayOrder = 999999
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.Enabled = true
if PlayerGui then
        pcall(function() sg.Parent = PlayerGui end)
end
UI.ScreenGui = sg

local icon = Instance.new("ImageButton")
icon.Name = "RAMHUBIconToggle"
icon.Size = UDim2.fromOffset(44, 44)
icon.Position = UDim2.fromOffset(16, 162)
icon.BackgroundColor3 = H.C.BG_SIDEBAR
icon.BackgroundTransparency = 0
icon.BorderSizePixel = 0
icon.Image = (ICON_ASSET_ID > 0) and ("rbxassetid://" .. tostring(ICON_ASSET_ID)) or ""
icon.ScaleType = Enum.ScaleType.Crop
icon.Active = true
icon.Visible = true
icon.AutoButtonColor = false
icon.ZIndex = 9999
icon.Parent = sg
Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 9)
local iconStroke = Instance.new("UIStroke")
iconStroke.Color = H.C.ACCENT
iconStroke.Thickness = 1.5
iconStroke.Parent = icon
UI.IconBtn = icon

local fb = Instance.new("TextLabel")
fb.Size = UDim2.fromScale(1, 1)
fb.BackgroundTransparency = 1
fb.Text = "RAM\nHUB"
fb.TextColor3 = H.C.TEXT
fb.Font = Enum.Font.GothamBold
fb.TextSize = 9
fb.Visible = true
fb.ZIndex = 10000
fb.Parent = icon

task.spawn(function()
        for _ = 1, 24 do
                if not isCurrentRun() then return end
                task.wait(0.25)
                local okL, loaded = pcall(function() return icon.IsLoaded end)
                if okL and loaded and icon.Image ~= "" then
                        fb.Visible = false
                        return
                end
        end
end)

clampToScreen(icon, 44, 44)

pcall(function()
        local C = H.C

        local badge = Instance.new("TextLabel")
        badge.Name = "RAMHubPingFpsBadge"
        badge.Size = UDim2.fromOffset(124, 22)
        badge.Position = UDim2.fromOffset(66, 173)
        badge.BackgroundColor3 = C.BG_SIDEBAR
        badge.Text = "Ping: --ms • FPS: --"
        badge.TextColor3 = C.TEXT
        badge.Font = Enum.Font.Code
        badge.TextSize = 9
        badge.Active = true
        badge.Visible = false
        badge.ZIndex = 480
        badge.Parent = sg
        Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke")
        bs.Color = C.ACCENT
        bs.Thickness = 1
        bs.Parent = badge
        UI.PingBadge = badge

        local main = Instance.new("Frame")
        main.Name = "MainFrame"
        main.Size = UDim2.fromOffset(440, 268)
        main.Position = UDim2.fromScale(0.14, 0.14)
        main.BackgroundColor3 = C.BG_WINDOW
        main.BorderSizePixel = 0
        main.Active = true
        main.ClipsDescendants = true
        main.Visible = false
        main.ZIndex = 100
        main.Parent = sg
        Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)
        local ms = Instance.new("UIStroke")
        ms.Color = C.BORDER
        ms.Thickness = 1.2
        ms.Parent = main
        UI.MainFrame = main

        local top = Instance.new("Frame")
        top.Size = UDim2.new(1, 0, 0, 34)
        top.BackgroundColor3 = C.BG_SIDEBAR
        top.BorderSizePixel = 0
        top.Active = true
        top.ZIndex = 101
        top.Parent = main
        Instance.new("UICorner", top).CornerRadius = UDim.new(0, 10)
        UI.TopBar = top

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -135, 1, 0)
        title.Position = UDim2.fromOffset(12, 0)
        title.BackgroundTransparency = 1
        title.Active = true
        title.Text = "RAM Hub   •   Fish It"
        title.TextColor3 = C.TEXT
        title.Font = Enum.Font.GothamBold
        title.TextSize = 11
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.ZIndex = 102
        title.Parent = top
        UI.TitleBar = title

        local status = Instance.new("TextLabel")
        status.Size = UDim2.new(0, 102, 0, 20)
        status.Position = UDim2.new(1, -132, 0.5, -10)
        status.BackgroundColor3 = C.BG_INPUT
        status.Text = "Idle • 0"
        status.TextColor3 = C.ACCENT
        status.Font = Enum.Font.Code
        status.TextSize = 9
        status.TextTruncate = Enum.TextTruncate.AtEnd
        status.ZIndex = 102
        status.Parent = top
        Instance.new("UICorner", status).CornerRadius = UDim.new(0, 6)
        UI.StatusBadge = status

        local hide = Instance.new("TextButton")
        hide.Name = "HideToIconBtn"
        hide.Size = UDim2.fromOffset(22, 20)
        hide.Position = UDim2.new(1, -26, 0.5, -10)
        hide.BackgroundColor3 = C.BG_CARD
        hide.Text = "-"
        hide.TextColor3 = C.ACCENT
        hide.Font = Enum.Font.GothamBold
        hide.TextSize = 11
        hide.ZIndex = 103
        hide.Parent = top
        Instance.new("UICorner", hide).CornerRadius = UDim.new(0, 6)
        UI.HideBtn = hide

        local topDiv = Instance.new("Frame")
        topDiv.Size = UDim2.new(1, 0, 0, 1)
        topDiv.Position = UDim2.fromOffset(0, 34)
        topDiv.BackgroundColor3 = C.BORDER
        topDiv.BorderSizePixel = 0
        topDiv.ZIndex = 102
        topDiv.Parent = main

        local SIDEBAR_W = 122
        local side = Instance.new("Frame")
        side.Size = UDim2.new(0, SIDEBAR_W, 1, -35)
        side.Position = UDim2.fromOffset(0, 35)
        side.BackgroundColor3 = C.BG_SIDEBAR
        side.BorderSizePixel = 0
        side.ZIndex = 101
        side.Parent = main

        local search = Instance.new("TextBox")
        search.Size = UDim2.new(1, -14, 0, 22)
        search.Position = UDim2.fromOffset(7, 7)
        search.BackgroundColor3 = C.BG_INPUT
        search.PlaceholderText = "Search feature..."
        search.PlaceholderColor3 = C.MUTED
        search.Text = ""
        search.TextColor3 = C.TEXT
        search.Font = Enum.Font.GothamMedium
        search.TextSize = 9
        search.ClearTextOnFocus = false
        search.ZIndex = 103
        search.Parent = side
        Instance.new("UICorner", search).CornerRadius = UDim.new(0, 6)
        local ss = Instance.new("UIStroke")
        ss.Color = C.BORDER
        ss.Thickness = 1
        ss.Parent = search
        UI.SearchBox = search

        local navScroll = Instance.new("ScrollingFrame")
        navScroll.Size = UDim2.new(1, 0, 1, -34)
        navScroll.Position = UDim2.fromOffset(0, 34)
        navScroll.BackgroundTransparency = 1
        navScroll.BorderSizePixel = 0
        navScroll.ScrollBarThickness = 2
        navScroll.ZIndex = 102
        navScroll.Parent = side
        UI.NavScroll = navScroll

        local sideDiv = Instance.new("Frame")
        sideDiv.Size = UDim2.new(0, 1, 1, -35)
        sideDiv.Position = UDim2.fromOffset(SIDEBAR_W, 35)
        sideDiv.BackgroundColor3 = C.BORDER
        sideDiv.BorderSizePixel = 0
        sideDiv.ZIndex = 102
        sideDiv.Parent = main

        local content = Instance.new("Frame")
        content.Size = UDim2.new(1, -(SIDEBAR_W + 1), 1, -35)
        content.Position = UDim2.fromOffset(SIDEBAR_W + 1, 35)
        content.BackgroundColor3 = C.BG_WINDOW
        content.BorderSizePixel = 0
        content.ZIndex = 101
        content.Parent = main

        local headRow = Instance.new("Frame")
        headRow.Size = UDim2.new(1, -16, 0, 24)
        headRow.Position = UDim2.fromOffset(8, 6)
        headRow.BackgroundTransparency = 1
        headRow.ZIndex = 102
        headRow.Parent = content

        local accent = Instance.new("Frame")
        accent.Size = UDim2.fromOffset(3, 14)
        accent.Position = UDim2.fromOffset(0, 5)
        accent.BackgroundColor3 = C.ACCENT
        accent.BorderSizePixel = 0
        accent.ZIndex = 103
        accent.Parent = headRow
        Instance.new("UICorner", accent).CornerRadius = UDim.new(1, 0)

        local pageTitle = Instance.new("TextLabel")
        pageTitle.Size = UDim2.new(1, -12, 1, 0)
        pageTitle.Position = UDim2.fromOffset(10, 0)
        pageTitle.BackgroundTransparency = 1
        pageTitle.Text = "Main"
        pageTitle.TextColor3 = C.TEXT
        pageTitle.Font = Enum.Font.GothamBold
        pageTitle.TextSize = 11
        pageTitle.TextXAlignment = Enum.TextXAlignment.Left
        pageTitle.ZIndex = 103
        pageTitle.Parent = headRow
        UI.PageTitle = pageTitle

        local rs = Instance.new("ScrollingFrame")
        rs.Size = UDim2.new(1, -14, 1, -34)
        rs.Position = UDim2.fromOffset(7, 32)
        rs.BackgroundTransparency = 1
        rs.BorderSizePixel = 0
        rs.ScrollBarThickness = 2
        rs.CanvasSize = UDim2.fromOffset(0, 260)
        rs.ZIndex = 102
        rs.Parent = content
        UI.RightScroll = rs
end)

function UI.refresh()
        pcall(function()
                local q = string.lower(H.trim(H.State.SearchQuery))
                for _, card in ipairs(H.cards) do
                        card.MatchesSearch = (q == "") or (string.find(card.Keywords, q, 1, true) ~= nil)
                        card.Body.Visible = card.Expanded
                        card.Body.Size = UDim2.new(1, -16, 0, card.BodyHeight)
                        if card.UpdateInner then
                                pcall(card.UpdateInner)
                        end
                end
                for key, page in pairs(UI.Pages) do
                        local y = 0
                        for _, card in ipairs(H.cards) do
                                if card.Parent == page then
                                        if card.MatchesSearch then
                                                card.Root.Visible = true
                                                card.Root.Position = UDim2.fromOffset(0, y)
                                                local h = card.Expanded and (34 + card.BodyHeight) or 28
                                                card.Root.Size = UDim2.new(1, 0, 0, h)
                                                y = y + h + 6
                                        else
                                                card.Root.Visible = false
                                        end
                                end
                        end
                        page.Size = UDim2.new(1, -4, 0, math.max(40, y))
                        if key == H.State.ActiveTab and UI.RightScroll then
                                UI.RightScroll.CanvasSize = UDim2.fromOffset(0, math.max(120, y + 8))
                        end
                end
        end)
end

function UI.selectTab(tabKey)
        if not UI.Pages[tabKey] then return end
        pcall(function()
                local C = H.C
                H.State.ActiveTab = tabKey
                for key, page in pairs(UI.Pages) do
                        page.Visible = (key == tabKey)
                end
                for key, item in pairs(UI.navItems) do
                        local active = (key == tabKey)
                        item.Btn.BackgroundTransparency = active and 0 or 1
                        item.Btn.TextColor3 = active and C.TEXT or C.MUTED
                        item.Bar.Visible = active
                        if active and UI.PageTitle then UI.PageTitle.Text = item.Label end
                end
                if UI.tabHooks[tabKey] then
                        pcall(UI.tabHooks[tabKey])
                end
                UI.refresh()
        end)
end

function UI.addTab(key, label)
        if UI.Pages[key] then return UI.Pages[key] end
        if not UI.RightScroll or not UI.NavScroll then return nil end
        local C = H.C

        local page = Instance.new("Frame")
        page.Size = UDim2.new(1, -4, 0, 240)
        page.Position = UDim2.fromOffset(0, 0)
        page.BackgroundTransparency = 1
        page.Visible = false
        page.ZIndex = 103
        page.Parent = UI.RightScroll
        UI.Pages[key] = page

        table.insert(UI.tabOrder, key)
        local idx = #UI.tabOrder

        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, -8, 0, 26)
        row.Position = UDim2.fromOffset(4, 2 + (idx - 1) * 30)
        row.BackgroundTransparency = 1
        row.ZIndex = 103
        row.Parent = UI.NavScroll

        local bar = Instance.new("Frame")
        bar.Size = UDim2.fromOffset(3, 14)
        bar.Position = UDim2.fromOffset(2, 6)
        bar.BackgroundColor3 = C.ACCENT
        bar.BorderSizePixel = 0
        bar.Visible = false
        bar.ZIndex = 106
        bar.Parent = row
        Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 1, 0)
        btn.BackgroundColor3 = C.BG_CARD
        btn.BackgroundTransparency = 1
        btn.BorderSizePixel = 0
        btn.Text = "      " .. label
        btn.TextColor3 = C.MUTED
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 9
        btn.TextXAlignment = Enum.TextXAlignment.Left
        btn.Active = true
        btn.AutoButtonColor = false
        btn.ZIndex = 104
        btn.Parent = row
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        H.trackConn(btn.MouseButton1Click:Connect(function()
                UI.selectTab(key)
        end))

        UI.navItems[key] = { Btn = btn, Bar = bar, Label = label }
        UI.NavScroll.CanvasSize = UDim2.fromOffset(0, idx * 30 + 6)
        return page
end

function UI.createCard(parent, titleText, keywords, expanded, buildBodyFn, onCreatedFn)
        if not parent then return nil end
        local C = H.C
        local card = {
                Parent = parent,
                Title = titleText,
                Keywords = string.lower(titleText .. " " .. (keywords or "")),
                Expanded = expanded or false,
                MatchesSearch = true,
                Root = Instance.new("Frame"),
                HeaderBtn = Instance.new("TextButton"),
                ArrowLbl = Instance.new("TextLabel"),
                Body = Instance.new("Frame"),
                BodyHeight = 0,
        }

        card.Root.BackgroundColor3 = C.BG_CARD
        card.Root.BorderSizePixel = 0
        card.Root.Active = true
        card.Root.ZIndex = 110
        card.Root.Parent = parent
        Instance.new("UICorner", card.Root).CornerRadius = UDim.new(0, 7)
        local cs = Instance.new("UIStroke")
        cs.Color = C.BORDER
        cs.Thickness = 1
        cs.Parent = card.Root

        card.HeaderBtn.Size = UDim2.new(1, 0, 0, 28)
        card.HeaderBtn.BackgroundTransparency = 1
        card.HeaderBtn.Text = "   " .. titleText
        card.HeaderBtn.TextColor3 = C.TEXT
        card.HeaderBtn.Font = Enum.Font.GothamMedium
        card.HeaderBtn.TextSize = 10
        card.HeaderBtn.TextXAlignment = Enum.TextXAlignment.Left
        card.HeaderBtn.Active = true
        card.HeaderBtn.AutoButtonColor = false
        card.HeaderBtn.ZIndex = 111
        card.HeaderBtn.Parent = card.Root

        card.ArrowLbl.Size = UDim2.fromOffset(22, 28)
        card.ArrowLbl.Position = UDim2.new(1, -24, 0, 0)
        card.ArrowLbl.BackgroundTransparency = 1
        card.ArrowLbl.Text = card.Expanded and "▾" or "▸"
        card.ArrowLbl.TextColor3 = card.Expanded and C.ACCENT or C.MUTED
        card.ArrowLbl.Font = Enum.Font.GothamBold
        card.ArrowLbl.TextSize = 10
        card.ArrowLbl.ZIndex = 111
        card.ArrowLbl.Parent = card.Root

        card.Body.Size = UDim2.new(1, -16, 0, 20)
        card.Body.Position = UDim2.fromOffset(8, 30)
        card.Body.BackgroundTransparency = 1
        card.Body.Visible = card.Expanded
        card.Body.ZIndex = 112
        card.Body.Parent = card.Root

        if buildBodyFn then
                local okB, h = pcall(buildBodyFn, card.Body, card)
                if okB then
                        card.BodyHeight = tonumber(h) or 0
                else
                        warnf("card '" .. titleText .. "' error ->", tostring(h))
                        card.BodyHeight = 0
                end
        end
        card.Body.Size = UDim2.new(1, -16, 0, card.BodyHeight)

        card.SetExpanded = function(exp)
                card.Expanded = exp
                card.Body.Visible = exp
                card.ArrowLbl.Text = exp and "▾" or "▸"
                card.ArrowLbl.TextColor3 = exp and C.ACCENT or C.MUTED
                UI.refresh()
        end

        H.trackConn(card.HeaderBtn.MouseButton1Click:Connect(function()
                card.SetExpanded(not card.Expanded)
        end))

        if onCreatedFn then
                local okC, e = pcall(onCreatedFn, card)
                if not okC then warnf("card onCreated '" .. titleText .. "' ->", tostring(e)) end
        end

        table.insert(H.cards, card)
        return card
end

function H.addCard(tabKey, titleText, keywords, expanded, buildBodyFn, onCreatedFn)
        local page = UI.Pages[tabKey]
        if not page then
                warnf("tab tidak ada:", tostring(tabKey))
                return nil
        end
        local card
        local ok, err = pcall(function()
                card = UI.createCard(page, titleText, keywords, expanded, buildBodyFn, onCreatedFn)
        end)
        if not ok then warnf("addCard '" .. tostring(titleText) .. "' ->", tostring(err)) end
        return card
end

function UI.toggle(parent, labelText, posY, initialActive, onToggle)
        local C = H.C
        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 22)
        btn.Position = UDim2.fromOffset(0, posY)
        btn.BackgroundColor3 = initialActive and C.ACCENT_BTN or C.BG_INPUT
        btn.Text = labelText .. (initialActive and "  •  ON" or "  •  OFF")
        btn.TextColor3 = initialActive and Color3.new(1, 1, 1) or C.TEXT
        btn.Font = Enum.Font.GothamBold
        btn.TextSize = 9
        btn.Active = true
        btn.AutoButtonColor = false
        btn.ZIndex = 113
        btn.Parent = parent
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)
        local bs = Instance.new("UIStroke")
        bs.Color = initialActive and C.ACCENT or C.BORDER
        bs.Thickness = 1
        bs.Parent = btn

        local active = initialActive
        local function setVisual(v)
                active = v
                btn.Text = labelText .. (active and "  •  ON" or "  •  OFF")
                btn.BackgroundColor3 = active and C.ACCENT_BTN or C.BG_INPUT
                btn.TextColor3 = active and Color3.new(1, 1, 1) or C.TEXT
                bs.Color = active and C.ACCENT or C.BORDER
        end

        H.trackConn(btn.MouseButton1Click:Connect(function()
                setVisual(not active)
                local ok, err = pcall(onToggle, active)
                if not ok then warnf("toggle '" .. labelText .. "' ->", tostring(err)) end
        end))

        return { Button = btn, SetState = setVisual }
end

function UI.input(parent, labelText, initialVal, posY, minVal, maxVal, isInteger, onChange, decimals)
        local C = H.C
        local row = Instance.new("Frame")
        row.Size = UDim2.new(1, 0, 0, 20)
        row.Position = UDim2.fromOffset(0, posY)
        row.BackgroundTransparency = 1
        row.ZIndex = 112
        row.Parent = parent

        local lbl = Instance.new("TextLabel")
        lbl.Size = UDim2.new(0.60, 0, 1, 0)
        lbl.BackgroundTransparency = 1
        lbl.Text = labelText
        lbl.TextColor3 = C.MUTED
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 9
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.ZIndex = 112
        lbl.Parent = row

        local dec = decimals or 2
        local function fmtVal(n)
                if isInteger then return tostring(math.floor(n + 0.5)) end
                return string.format("%." .. tostring(dec) .. "f", n)
        end

        local box = Instance.new("TextBox")
        box.Size = UDim2.new(0.38, 0, 1, 0)
        box.Position = UDim2.new(0.62, 0, 0, 0)
        box.BackgroundColor3 = C.BG_INPUT
        box.Text = fmtVal(initialVal)
        box.TextColor3 = C.TEXT
        box.Font = Enum.Font.Code
        box.TextSize = 9
        box.ClearTextOnFocus = false
        box.ZIndex = 113
        box.Parent = row
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)
        local st = Instance.new("UIStroke")
        st.Color = C.BORDER
        st.Thickness = 1
        st.Parent = box

        H.trackConn(box.FocusLost:Connect(function()
                local n = tonumber(box.Text)
                local v
                if not n then
                        v = initialVal
                else
                        local scale = 10 ^ dec
                        v = math.clamp(math.floor(n * scale + 0.5) / scale, minVal, maxVal)
                end
                if isInteger then v = math.floor(v + 0.5) end
                box.Text = fmtVal(v)
                local ok, err = pcall(onChange, v)
                if not ok then warnf("input '" .. labelText .. "' ->", tostring(err)) end
        end))

        return row
end

function UI.selector(parent, itemsList, indexKey, onSelect, formatFn)
        local C = H.C
        local State = H.State

        local cur = Instance.new("TextButton")
        cur.Size = UDim2.new(1, 0, 0, 21)
        cur.BackgroundColor3 = C.BG_INPUT
        cur.TextColor3 = C.TEXT
        cur.Font = Enum.Font.Code
        cur.TextSize = 8
        cur.TextXAlignment = Enum.TextXAlignment.Left
        cur.TextTruncate = Enum.TextTruncate.AtEnd
        cur.Active = true
        cur.AutoButtonColor = false
        cur.ZIndex = 113
        cur.Parent = parent
        Instance.new("UICorner", cur).CornerRadius = UDim.new(0, 5)

        local listOpen = false
        local box = Instance.new("ScrollingFrame")
        box.Size = UDim2.new(1, 0, 0, 74)
        box.Position = UDim2.fromOffset(0, 24)
        box.BackgroundColor3 = C.BG_INPUT
        box.BorderSizePixel = 0
        box.ScrollBarThickness = 2
        box.Visible = false
        box.ZIndex = 120
        box.Parent = parent
        Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

        local optBtns, optConns = {}, {}

        local function refreshText()
                local entry = itemsList[State[indexKey]] or itemsList[1]
                cur.Text = string.format(" %s %s", listOpen and "▲" or "▼", entry and formatFn(entry) or "-")
        end

        local function rebuild(newList)
                itemsList = newList
                if State[indexKey] > #itemsList then State[indexKey] = 1 end
                for _, c in ipairs(optConns) do pcall(function() c:Disconnect() end) end
                table.clear(optConns)
                for _, b in ipairs(optBtns) do b:Destroy() end
                table.clear(optBtns)

                for idx, entry in ipairs(itemsList) do
                        local b = Instance.new("TextButton")
                        b.Size = UDim2.new(1, -4, 0, 18)
                        b.Position = UDim2.fromOffset(2, 2 + (idx - 1) * 20)
                        b.BackgroundColor3 = (idx == State[indexKey]) and C.ACCENT_BTN or C.BG_CARD
                        b.Text = " " .. formatFn(entry)
                        b.TextColor3 = C.TEXT
                        b.Font = Enum.Font.Code
                        b.TextSize = 8
                        b.TextXAlignment = Enum.TextXAlignment.Left
                        b.TextTruncate = Enum.TextTruncate.AtEnd
                        b.Active = true
                        b.AutoButtonColor = false
                        b.ZIndex = 121
                        b.Parent = box
                        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
                        table.insert(optBtns, b)

                        local conn = b.MouseButton1Click:Connect(function()
                                State[indexKey] = idx
                                listOpen = false
                                box.Visible = false
                                for i, ob in ipairs(optBtns) do
                                        ob.BackgroundColor3 = (i == idx) and C.ACCENT_BTN or C.BG_CARD
                                end
                                refreshText()
                                if onSelect then pcall(onSelect, entry, idx) end
                                UI.refresh()
                        end)
                        table.insert(optConns, conn)
                        H.trackConn(conn)
                end

                box.CanvasSize = UDim2.fromOffset(0, 4 + (#itemsList * 20))
                refreshText()
        end

        rebuild(itemsList)

        H.trackConn(cur.MouseButton1Click:Connect(function()
                listOpen = not listOpen
                box.Visible = listOpen
                refreshText()
                UI.refresh()
        end))

        return {
                CurrentBtn = cur,
                ListBox = box,
                IsOpen = function() return listOpen end,
                SetOpen = function(v) listOpen = v; box.Visible = v; refreshText() end,
                Rebuild = rebuild,
                GetSelected = function() return itemsList[State[indexKey]] or itemsList[1] end,
        }
end

function UI.actionCard(page, titleText, actionText, itemsList, indexKey, formatFn, onSelect, onAction, keywords, expanded)
        if not page then return nil end
        local C = H.C
        local selector, actBtn
        local card = UI.createCard(page, titleText, (keywords or (actionText .. " " .. titleText)), expanded or false, function(body)
                selector = UI.selector(body, itemsList, indexKey, onSelect, formatFn)

                actBtn = Instance.new("TextButton")
                actBtn.Size = UDim2.new(1, 0, 0, 22)
                actBtn.BackgroundColor3 = C.ACCENT_BTN
                actBtn.Text = actionText
                actBtn.TextColor3 = Color3.new(1, 1, 1)
                actBtn.Font = Enum.Font.GothamBold
                actBtn.TextSize = 9
                actBtn.Active = true
                actBtn.AutoButtonColor = false
                actBtn.ZIndex = 113
                actBtn.Parent = body
                Instance.new("UICorner", actBtn).CornerRadius = UDim.new(0, 5)

                H.trackConn(actBtn.MouseButton1Click:Connect(function()
                        local chosen = selector.GetSelected()
                        if not chosen then return end
                        actBtn.Text = "..."
                        local ok, res = pcall(onAction, chosen, actBtn)
                        if not ok then warnf(titleText, "->", tostring(res)) end
                        task.wait(0.35)
                        actBtn.Text = actionText
                end))
                return 47
        end, function(c)
                c.UpdateInner = function()
                        if not (selector and actBtn) then return end
                        if selector.IsOpen() then
                                selector.ListBox.Visible = true
                                actBtn.Position = UDim2.fromOffset(0, 102)
                                c.Body.Size = UDim2.new(1, -16, 0, 126)
                                c.BodyHeight = 126
                        else
                                selector.ListBox.Visible = false
                                actBtn.Position = UDim2.fromOffset(0, 25)
                                c.Body.Size = UDim2.new(1, -16, 0, 48)
                                c.BodyHeight = 48
                        end
                end
                c.UpdateInner()
        end)
        card.Selector = selector
        card.ActionBtn = actBtn
        return card
end

pcall(function()
        UI.addTab("main", "Main")
        UI.addTab("favorite", "Favorite")
        UI.addTab("shop", "Shop")
        UI.addTab("automation", "Automation")
        UI.addTab("teleport", "Teleport")
        UI.addTab("support", "Support")
end)

pcall(function()
        local State, main, badge = H.State, UI.MainFrame, UI.PingBadge

        local iconMoved, iconStart, iconPos = false, nil, nil
        local iconPressClock = 0
        local badgeDrag, badgeStart, badgePos = false, nil, nil
        local winDrag, winMoved, winStart, winPos = false, false, nil, nil
        local openFromClickLock = false

        local function forceIconVisible()
                pcall(function()
                        if PlayerGui and sg.Parent ~= PlayerGui then sg.Parent = PlayerGui end
                        sg.Enabled = true
                        icon.Parent = sg
                        icon.Visible = true
                        icon.Active = true
                        clampToScreen(icon, 44, 44)
                end)
        end

        function UI.setOpen(open)
                State.IsOpen = (open == true)
                pcall(function()
                        if sg then sg.Enabled = true end
                        if main then main.Visible = State.IsOpen end
                end)
                if State.IsOpen then
                        pcall(function() icon.Visible = false end)
                else
                        forceIconVisible()
                end
        end

        UI.setOpen(false)
        forceIconVisible()

        local function openHubFromIcon()
                if openFromClickLock then return end
                openFromClickLock = true
                pcall(function()
                        UI.selectTab(State.ActiveTab or "main")
                        UI.setOpen(true)
                end)
                task.delay(0.15, function()
                        openFromClickLock = false
                end)
        end

        if UI.HideBtn then
                H.trackConn(UI.HideBtn.MouseButton1Click:Connect(function()
                        UI.setOpen(false)
                end))
        end

        H.trackConn(icon.MouseButton1Click:Connect(function()
                if iconMoved then return end
                openHubFromIcon()
        end))
        if icon.Activated then
                H.trackConn(icon.Activated:Connect(function()
                        if iconMoved then return end
                        openHubFromIcon()
                end))
        end

        local function isPointer(i)
                return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
        end
        local function isMove(i)
                return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType.MouseMovement
        end

        H.trackConn(icon.InputBegan:Connect(function(i)
                if isPointer(i) then
                        UI.iconDragging = true
                        iconMoved = false
                        iconStart = i.Position
                        iconPos = icon.Position
                        iconPressClock = os.clock()
                end
        end))
        if badge then
                H.trackConn(badge.InputBegan:Connect(function(i)
                        if isPointer(i) then
                                badgeDrag = true
                                badgeStart = i.Position
                                badgePos = badge.Position
                        end
                end))
        end
        local function beginWin(i)
                if isPointer(i) and main then
                        winDrag = true
                        winMoved = false
                        winStart = i.Position
                        winPos = main.Position
                end
        end
        if UI.TopBar then H.trackConn(UI.TopBar.InputBegan:Connect(beginWin)) end
        if UI.TitleBar then H.trackConn(UI.TitleBar.InputBegan:Connect(beginWin)) end

        H.trackConn(UserInputService.InputChanged:Connect(function(i)
                if not isMove(i) then return end
                if UI.iconDragging and iconStart and iconPos then
                        local d = i.Position - iconStart
                        if d.Magnitude >= 6 then iconMoved = true end
                        if iconMoved then
                                icon.Position = UDim2.fromOffset(iconPos.X.Offset + d.X, iconPos.Y.Offset + d.Y)
                        end
                elseif badgeDrag and badgeStart and badgePos and badge then
                        local d = i.Position - badgeStart
                        badge.Position = UDim2.fromOffset(badgePos.X.Offset + d.X, badgePos.Y.Offset + d.Y)
                elseif winDrag and winStart and winPos and main then
                        local d = i.Position - winStart
                        if d.Magnitude >= 4 then winMoved = true end
                        if winMoved then
                                main.Position = UDim2.new(winPos.X.Scale, winPos.X.Offset + d.X, winPos.Y.Scale, winPos.Y.Offset + d.Y)
                        end
                end
        end))

        H.trackConn(UserInputService.InputEnded:Connect(function(i)
                if not isPointer(i) then return end
                if UI.iconDragging then
                        local moved = iconMoved
                        UI.iconDragging = false
                        iconStart, iconPos = nil, nil
                        if moved then
                                clampToScreen(icon, 44, 44)
                                if not State.IsOpen then forceIconVisible() end
                        else
                                openHubFromIcon()
                        end
                end
                if badgeDrag then
                        badgeDrag, badgeStart, badgePos = false, nil, nil
                end
                if winDrag then
                        winDrag, winStart, winPos = false, nil, nil
                end
        end))

        task.spawn(function()
                while isCurrentRun() do
                        task.wait(0.35)
                        pcall(function()
                                if PlayerGui and sg.Parent ~= PlayerGui then sg.Parent = PlayerGui end
                                sg.Enabled = true
                                if main and main.Visible ~= State.IsOpen then
                                        main.Visible = State.IsOpen
                                end
                                if UI.iconDragging and iconPressClock > 0 and (os.clock() - iconPressClock) > 1.2 then
                                        UI.iconDragging = false
                                        iconStart, iconPos = nil, nil
                                end
                                if not State.IsOpen then
                                        forceIconVisible()
                                end
                        end)
                end
        end)
end)

pcall(function() UI.selectTab("main") end)

if UI.SearchBox then
        H.trackConn(UI.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                H.State.SearchQuery = UI.SearchBox.Text
                UI.refresh()
        end))
end

H.Remotes = {}
pcall(function()
        local pkgs = ReplicatedStorage:FindFirstChild("Packages")
        local idx = pkgs and pkgs:FindFirstChild("_Index")
        local snet = idx and idx:FindFirstChild("sleitnick_net@0.2.0")
        local netFolder = snet and snet:FindFirstChild("net")

        local function getNetRemote(staticName)
                if not netFolder then return nil end
                local children = netFolder:GetChildren()
                for i = 1, #children do
                        local obj = children[i]
                        if obj.Name == staticName then
                                for j = i + 1, math.min(i + 4, #children) do
                                        local cand = children[j]
                                        if cand and (cand:IsA("RemoteEvent") or cand:IsA("RemoteFunction")) then
                                                return cand
                                        end
                                end
                                if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
                                        return obj
                                end
                        end
                end
                return nil
        end

        H.Remotes = {
                Cancel = getNetRemote("RF/CancelFishingInputs"),
                Charge = getNetRemote("RF/ChargeFishingRod"),
                Minigame = getNetRemote("RF/RequestFishingMinigameStarted"),
                Catch = getNetRemote("RE/CatchFishCompleted"),
                SellAll = getNetRemote("RF/SellAllItems"),
                SellItem = getNetRemote("RF/SellItem"),
                FishCaught = getNetRemote("RE/FishCaught"),
                ObtainedNotif = getNetRemote("RE/ObtainedNewFishNotification"),
                CastPulseRE = netFolder and netFolder:FindFirstChild("RE/14d2402e6630084cf917b80b55835f7e72806fd0bc7785ddef0781d2003a2e2e"),
                BuyRod = getNetRemote("RF/PurchaseFishingRod"),
                BuyBait = getNetRemote("RF/PurchaseBait"),
                BuyCharm = getNetRemote("RF/PurchaseCharm"),
                BuyMerchant = getNetRemote("RF/PurchaseMarketItem"),
                FavoriteItem = getNetRemote("RE/FavoriteItem"),
                FavoriteStateChanged = getNetRemote("RE/FavoriteStateChanged"),
        }

        local function markCaught() H.recentCatch = true end
        local R = H.Remotes
        if R.FishCaught and R.FishCaught:IsA("RemoteEvent") then
                H.trackConn(R.FishCaught.OnClientEvent:Connect(markCaught))
        end
        if R.ObtainedNotif and R.ObtainedNotif:IsA("RemoteEvent") then
                H.trackConn(R.ObtainedNotif.OnClientEvent:Connect(markCaught))
        end
end)

-- =========================================================
-- [1 & 3] INSTANT FAST REEL + BACKGROUND CATCH ANIM (10x) & ROD HOLD
-- =========================================================
pcall(function()
        local State, R = H.State, H.Remotes

        local cachedCatchAnim = nil
        local cachedCatchTrack = nil
        local cachedTrackChar = nil
        local trackedRodJoints = {}

        local function findCatchAnimation()
                if cachedCatchAnim and cachedCatchAnim.Parent then return cachedCatchAnim end
                local fallback = nil
                for _, inst in ipairs(ReplicatedStorage:GetDescendants()) do
                        if inst:IsA("Animation") then
                                local low = string.lower(inst.Name)
                                if string.find(low, "fishcaught", 1, true) or string.find(low, "catch", 1, true) then
                                        cachedCatchAnim = inst
                                        return inst
                                elseif not fallback and (string.find(low, "reelstart", 1, true) or string.find(low, "reel", 1, true)) then
                                        fallback = inst
                                end
                        end
                end
                cachedCatchAnim = fallback
                return fallback
        end

        local function isToolHoldTrackName(rawName)
                local low = string.lower(tostring(rawName or ""))
                return string.find(low, "toolnone", 1, true) ~= nil
                        or string.find(low, "rodidle", 1, true) ~= nil
                        or string.find(low, "hold", 1, true) ~= nil
                        or string.find(low, "equip", 1, true) ~= nil
        end

        local function setCharacterAnimateEnabled(enabled)
                pcall(function()
                        local char = LocalPlayer and LocalPlayer.Character
                        if not char then return end
                        local animateScript = char:FindFirstChild("Animate")
                        if animateScript and animateScript:IsA("LocalScript") then
                                animateScript.Disabled = not enabled
                        end
                end)
        end

        local function refreshRodJointCache()
                table.clear(trackedRodJoints)
                local char = LocalPlayer and LocalPlayer.Character
                if not char then return end
                for _, obj in ipairs(char:GetDescendants()) do
                        if obj:IsA("Motor6D") then
                                local pName = string.lower(obj.Name)
                                local part1Name = obj.Part1 and string.lower(obj.Part1.Name) or ""
                                if string.find(pName, "rod", 1, true)
                                        or string.find(pName, "handle", 1, true)
                                        or string.find(pName, "reel", 1, true)
                                        or string.find(pName, "bobber", 1, true)
                                        or string.find(part1Name, "rod", 1, true)
                                        or string.find(part1Name, "handle", 1, true) then
                                        table.insert(trackedRodJoints, obj)
                                end
                        end
                end
        end

        local function lockEquippedRodPose()
                if not (isCurrentRun() and State.FastReel) then return end
                if State.AnimStyle == "Normal" then return end
                if #trackedRodJoints == 0 then
                        refreshRodJointCache()
                end
                for i = #trackedRodJoints, 1, -1 do
                        local joint = trackedRodJoints[i]
                        if joint and joint.Parent then
                                pcall(function() joint.Transform = CFrame.new() end)
                        else
                                table.remove(trackedRodJoints, i)
                        end
                end
        end

        local function getOrCreateCatchTrack(animator, char)
                if not animator then return nil end
                if cachedCatchTrack and cachedTrackChar == char and cachedCatchTrack.Parent then
                        return cachedCatchTrack
                end
                local anim = findCatchAnimation()
                if not anim then return nil end
                local ok, tr = pcall(function()
                        return animator:LoadAnimation(anim)
                end)
                if ok and tr then
                        tr.Priority = Enum.AnimationPriority.Action4
                        cachedCatchTrack = tr
                        cachedTrackChar = char
                        return tr
                end
                return nil
        end

        local function filterTrackByStyle(track)
                if not (isCurrentRun() and track and State.FastReel) then return end
                if track == cachedCatchTrack then return end

                local okN, rawName = pcall(function() return tostring(track.Name) end)
                if not okN then return end
                local isHold = isToolHoldTrackName(rawName)

                if State.AnimStyle == "No Anim" then
                        if isHold then
                                pcall(function()
                                        track:AdjustSpeed(0)
                                        track.TimePosition = 0
                                        track:AdjustWeight(1, 0)
                                end)
                        else
                                pcall(function() track:Stop(0.05) end)
                        end
                elseif State.AnimStyle == "Catch Only" then
                        if isHold then
                                pcall(function()
                                        track:AdjustSpeed(0)
                                        track.TimePosition = 0
                                        track:AdjustWeight(1, 0)
                                end)
                        else
                                pcall(function() track:Stop(0.05) end)
                        end
                elseif State.AnimStyle == "Normal" then
                        pcall(function()
                                track:AdjustSpeed(1.0)
                                track:AdjustWeight(1, 0)
                        end)
                end
        end

        local function syncCharacterAnimationState()
                local char = LocalPlayer and LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local animator = hum and hum:FindFirstChildOfClass("Animator")

                if not State.FastReel or State.AnimStyle == "Normal" then
                        setCharacterAnimateEnabled(true)
                        if animator then
                                pcall(function()
                                        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                                if isToolHoldTrackName(tr.Name) then
                                                        tr:AdjustSpeed(1.0)
                                                end
                                        end
                                end)
                        end
                        return
                end

                setCharacterAnimateEnabled(false)
                refreshRodJointCache()

                if animator then
                        pcall(function()
                                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                        filterTrackByStyle(tr)
                                end
                        end)
                end
                lockEquippedRodPose()
        end

        local function triggerBackgroundCatchAnim()
                if not State.FastReel or State.AnimStyle == "No Anim" then return end
                pcall(function()
                        local char = LocalPlayer and LocalPlayer.Character
                        local hum = char and char:FindFirstChildOfClass("Humanoid")
                        local animator = hum and hum:FindFirstChildOfClass("Animator")
                        if not animator then return end

                        local track = getOrCreateCatchTrack(animator, char)
                        if track then
                                if track.IsPlaying then
                                        track:AdjustSpeed(FIXED_CATCH_ANIM_SPEED)
                                        track.TimePosition = 0
                                else
                                        track:Play(0.08, 1, FIXED_CATCH_ANIM_SPEED)
                                end
                        end
                        lockEquippedRodPose()
                end)
        end

        local function bindAnimator(animator)
                if not animator then return end
                H.trackConn(animator.AnimationPlayed:Connect(function(track)
                        filterTrackByStyle(track)
                end))
        end

        local function hookCharAnim(char)
                cachedCatchTrack = nil
                cachedTrackChar = char
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if hum then
                        local anim = hum:FindFirstChildOfClass("Animator")
                        if anim then bindAnimator(anim) end
                        H.trackConn(hum.ChildAdded:Connect(function(ch)
                                if ch:IsA("Animator") then bindAnimator(ch) end
                        end))
                end
                if char then
                        H.trackConn(char.ChildAdded:Connect(function(ch)
                                if ch:IsA("Tool") or ch:IsA("Motor6D") then
                                        refreshRodJointCache()
                                        lockEquippedRodPose()
                                end
                        end))
                end
                task.defer(function()
                        refreshRodJointCache()
                        syncCharacterAnimationState()
                end)
        end

        if LocalPlayer and LocalPlayer.Character then hookCharAnim(LocalPlayer.Character) end
        if LocalPlayer then
                H.trackConn(LocalPlayer.CharacterAdded:Connect(function(c)
                        task.defer(function() hookCharAnim(c) end)
                end))
        end

        table.insert(H.onShutdown, function()
                cachedCatchTrack = nil
                cachedTrackChar = nil
                table.clear(trackedRodJoints)
                setCharacterAnimateEnabled(true)
        end)

        local function hasCharacterReady()
                local char = LocalPlayer and LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                return char ~= nil and hum ~= nil and hum.Health > 0 and hrp ~= nil
        end

        function H.resetServerFishingState()
                local rem = R.Cancel
                if not rem then return end
                pcall(function()
                        if rem:IsA("RemoteFunction") then rem:InvokeServer(false)
                        elseif rem:IsA("RemoteEvent") then rem:FireServer(false) end
                end)
        end

        local function waitSession(duration, flagKey, sid)
                local d = math.max(MIN_FAST_DELAY, tonumber(duration) or MIN_FAST_DELAY)
                local deadline = os.clock() + d
                while isCurrentRun() and State[flagKey] and (H.sessionId == sid) and os.clock() < deadline do
                        RunService.Heartbeat:Wait()
                end
                return isCurrentRun() and State[flagKey] and (H.sessionId == sid)
        end

        local function getCastParams()
                return State.Angle, (State.StablePerfection and State.PerfectPower or State.GoodPower)
        end

        local function requestValidCharge()
                if R.CastPulseRE and R.CastPulseRE:IsA("RemoteEvent") then
                        pcall(function() R.CastPulseRE:FireServer(1) end)
                end
                if not (R.Charge and R.Charge:IsA("RemoteFunction")) then
                        return false, nil
                end
                local ok, chargeSuccess, srvTime = pcall(function()
                        return R.Charge:InvokeServer()
                end)
                if ok and chargeSuccess == true and type(srvTime) == "number" then
                        return true, srvTime
                end
                return false, nil
        end

        local function doCast(castAngle, castPower, srvTs)
                if not R.Minigame then return false end
                local okCast, res = false, nil
                local ts = srvTs or workspace:GetServerTimeNow()
                if R.Minigame:IsA("RemoteFunction") then
                        okCast, res = pcall(function()
                                return R.Minigame:InvokeServer(castAngle, castPower, ts)
                        end)
                elseif R.Minigame:IsA("RemoteEvent") then
                        okCast = pcall(function()
                                R.Minigame:FireServer(castAngle, castPower, ts)
                        end)
                        res = true
                end
                return okCast and res == true
        end

        local function preCast()
                if R.CastPulseRE and R.CastPulseRE:IsA("RemoteEvent") then
                        pcall(function() R.CastPulseRE:FireServer(1) end)
                end
                if R.Charge and R.Charge:IsA("RemoteFunction") then
                        pcall(function() R.Charge:InvokeServer() end)
                end
        end

        local function triggerFastReelPulse(sid)
                if not (R.Minigame and R.Catch) then State.Status = "Remote missing!" return end
                if not hasCharacterReady() then State.Status = "Waiting char..." return end

                local isPerfect = State.StablePerfection
                local fCast = HIDDEN_FAST_CAST_DELAY
                local fCatch = math.max(MIN_FAST_DELAY, tonumber(State.FastCatchDelay) or MIN_FAST_DELAY)
                local lDelay = HIDDEN_LOOP_DELAY
                local a, p = getCastParams()

                local okCharge, srvTs = requestValidCharge()
                if not okCharge and isCurrentRun() and State.FastReel and (H.sessionId == sid) then
                        task.wait(FIXED_STEP_WAIT)
                        okCharge, srvTs = requestValidCharge()
                end

                if not (isCurrentRun() and State.FastReel and (H.sessionId == sid)) then return end
                if not okCharge or not srvTs then
                        State.Status = "Charge busy..."
                        task.wait(FIXED_STEP_WAIT)
                        return
                end

                if not waitSession(fCast, "FastReel", sid) then return end

                lockEquippedRodPose()
                if not doCast(a, p, srvTs) then
                        State.Status = "Cast skipped"
                        H.resetServerFishingState()
                        task.wait(FIXED_STEP_WAIT)
                        return
                end

                if not waitSession(fCatch, "FastReel", sid) then return end

                triggerBackgroundCatchAnim()
                H.recentCatch = false
                pcall(function() R.Catch:FireServer() end)

                local deadline = os.clock() + 0.15
                while isCurrentRun() and State.FastReel and (H.sessionId == sid) and not H.recentCatch and os.clock() < deadline do
                        RunService.Heartbeat:Wait()
                end

                if H.recentCatch then
                        State.CaughtCount = State.CaughtCount + 1
                        State.Status = isPerfect and "Perfect ✓" or "Good ✓"
                else
                        State.Status = isPerfect and "Perfect ~" or "Good ~"
                end

                if not waitSession(lDelay, "FastReel", sid) then return end
                task.wait(FIXED_STEP_WAIT)
        end

        local function doSingleFishCycle(sid)
                if not (R.Minigame and R.Catch) then State.Status = "Remote missing!" return end
                if not hasCharacterReady() then State.Status = "Waiting character..." return end

                local isPerfect = State.StablePerfection
                local cDelay = math.max(isPerfect and 0.06 or 0.04, tonumber(State.CastDelay) or 0.25)
                local kDelay = math.max(isPerfect and 0.20 or 0.10, tonumber(State.CatchDelay) or 2.60)
                local a, p = getCastParams()

                State.Status = string.format("Casting (%.2fs)...", cDelay)
                preCast()
                if not waitSession(cDelay, "AutoFish", sid) then return end

                if not doCast(a, p, workspace:GetServerTimeNow()) then
                        State.Status = "Cast failed / skipped"
                        if isPerfect then H.resetServerFishingState() end
                        return
                end

                State.Status = string.format("Waiting bite (%.2fs)...", kDelay)
                if not waitSession(kDelay, "AutoFish", sid) then return end

                State.Status = "Catching..."
                H.recentCatch = false
                pcall(function()
                        if R.Catch:IsA("RemoteEvent") then R.Catch:FireServer()
                        elseif R.Catch:IsA("RemoteFunction") then R.Catch:InvokeServer() end
                end)

                local maxCheck = isPerfect and 0.40 or 0.25
                local elapsed = 0
                while isCurrentRun() and State.AutoFish and (H.sessionId == sid) and not H.recentCatch and elapsed < maxCheck do
                        elapsed = elapsed + task.wait(0.05)
                end

                if H.recentCatch then
                        State.CaughtCount = State.CaughtCount + 1
                        State.Status = isPerfect and "Perfect Caught!" or "Good Caught!"
                else
                        State.Status = isPerfect and string.format("Perfect Fish (%.2fs)", kDelay) or string.format("Good Fish (%.2fs)", kDelay)
                end
        end

        function H.setFishingMode(modeName, enabled)
                H.sessionId = H.sessionId + 1
                H.needsSessionReset = true
                if modeName == "AutoFish" then
                        State.AutoFish = enabled
                        if enabled and State.FastReel then
                                State.FastReel = false
                                syncCharacterAnimationState()
                                if H.ctrl.fastReel then H.ctrl.fastReel.SetState(false) end
                        end
                elseif modeName == "FastReel" then
                        State.FastReel = enabled
                        syncCharacterAnimationState()
                        if enabled and State.AutoFish then
                                State.AutoFish = false
                                if H.ctrl.autoFish then H.ctrl.autoFish.SetState(false) end
                        end
                end
        end

        local wasActive = false
        task.spawn(function()
                while isCurrentRun() do
                        local ok, err = pcall(function()
                                if State.AutoFish then
                                        wasActive = true
                                        local sid = H.sessionId
                                        if H.needsSessionReset then
                                                H.needsSessionReset = false
                                                H.resetServerFishingState()
                                                task.wait(0.03)
                                        end
                                        if State.AutoFish and sid == H.sessionId then
                                                doSingleFishCycle(sid)
                                                local minW = State.StablePerfection and 0.03 or 0.02
                                                local w = math.max(minW, tonumber(State.LoopDelay) or 0.03)
                                                waitSession(w, "AutoFish", sid)
                                        end
                                elseif State.FastReel then
                                        wasActive = true
                                        local sid = H.sessionId
                                        if H.needsSessionReset then
                                                H.needsSessionReset = false
                                                H.resetServerFishingState()
                                                task.wait(FIXED_STEP_WAIT)
                                        end
                                        if State.FastReel and sid == H.sessionId then
                                                triggerFastReelPulse(sid)
                                        end
                                else
                                        if wasActive then
                                                wasActive = false
                                                syncCharacterAnimationState()
                                                H.resetServerFishingState()
                                        end
                                        State.Status = "Idle"
                                        task.wait(0.05)
                                end
                        end)
                        if not ok then
                                warnf("fishing loop ->", tostring(err))
                                task.wait(0.5)
                        end
                end
        end)
end)

-- =========================================================
-- [2 & 4] FPS BOOSTER & FULL BRIGHT (SUPPORT TAB)
-- =========================================================
pcall(function()
        local State = H.State
        local savedPartData = {}
        local savedEffects = {}
        local savedLightingProps = nil

        local function isOwnGui(inst)
                if not PlayerGui or not inst then return false end
                return inst:IsDescendantOf(PlayerGui)
        end

        local function simplifySingleForFps(inst)
                if not isCurrentRun() or not State.FpsBooster or not inst or isOwnGui(inst) then return end

                if inst:IsA("BasePart") then
                        if savedPartData[inst] == nil then
                                savedPartData[inst] = {
                                        Material = inst.Material,
                                        MaterialVariant = inst.MaterialVariant,
                                        CastShadow = inst.CastShadow,
                                }
                        end
                        pcall(function()
                                if inst.Material ~= Enum.Material.Neon and inst.Material ~= Enum.Material.ForceField then
                                        inst.Material = Enum.Material.SmoothPlastic
                                end
                                pcall(function() inst.MaterialVariant = "" end)
                                inst.CastShadow = false
                        end)
                elseif inst:IsA("Decal") or inst:IsA("Texture") then
                        if savedEffects[inst] == nil then
                                savedEffects[inst] = inst.Transparency
                        end
                        pcall(function() inst.Transparency = 1 end)
                elseif inst:IsA("ParticleEmitter") or inst:IsA("Trail") or inst:IsA("Beam") or inst:IsA("Fire") or inst:IsA("Smoke") or inst:IsA("Sparkles") then
                        if savedEffects[inst] == nil then
                                savedEffects[inst] = inst.Enabled
                        end
                        pcall(function() inst.Enabled = false end)
                end
        end

        function H.syncFpsBooster(enabled)
                State.FpsBooster = (enabled == true)
                if State.FpsBooster then
                        pcall(function()
                                local gs = UserSettings():GetService("UserGameSettings")
                                if gs then
                                        pcall(function() gs.SavedQualityLevel = Enum.SavedQualitySetting.QualityLevel1 end)
                                end
                        end)
                        pcall(function()
                                Lighting.GlobalShadows = false
                                for _, eff in ipairs(Lighting:GetChildren()) do
                                        if eff:IsA("PostEffect") or eff:IsA("Atmosphere") then
                                                if savedEffects[eff] == nil then
                                                        savedEffects[eff] = eff.Enabled
                                                end
                                                pcall(function() eff.Enabled = false end)
                                        end
                                end
                        end)
                        for _, inst in ipairs(workspace:GetDescendants()) do
                                simplifySingleForFps(inst)
                        end
                else
                        for part, prev in pairs(savedPartData) do
                                if part and part.Parent and prev then
                                        pcall(function()
                                                part.Material = prev.Material
                                                pcall(function() part.MaterialVariant = prev.MaterialVariant end)
                                                part.CastShadow = prev.CastShadow
                                        end)
                                end
                        end
                        table.clear(savedPartData)

                        for eff, prev in pairs(savedEffects) do
                                if eff and eff.Parent then
                                        pcall(function()
                                                if typeof(prev) == "boolean" then
                                                        eff.Enabled = prev
                                                elseif type(prev) == "number" then
                                                        eff.Transparency = prev
                                                end
                                        end)
                                end
                        end
                        table.clear(savedEffects)

                        pcall(function()
                                if not State.FullBright then
                                        Lighting.GlobalShadows = true
                                end
                                local gs = UserSettings():GetService("UserGameSettings")
                                if gs then
                                        pcall(function() gs.SavedQualityLevel = Enum.SavedQualitySetting.Automatic end)
                                end
                        end)
                end
        end

        H.trackConn(workspace.DescendantAdded:Connect(function(inst)
                if not isCurrentRun() or not State.FpsBooster then return end
                task.defer(function()
                        simplifySingleForFps(inst)
                end)
        end))

        local function captureLightingProps()
                if savedLightingProps then return end
                local ok = pcall(function()
                        savedLightingProps = {
                                Brightness = Lighting.Brightness,
                                Ambient = Lighting.Ambient,
                                OutdoorAmbient = Lighting.OutdoorAmbient,
                                ColorShift_Top = Lighting.ColorShift_Top,
                                ColorShift_Bottom = Lighting.ColorShift_Bottom,
                                FogStart = Lighting.FogStart,
                                FogEnd = Lighting.FogEnd,
                                ClockTime = Lighting.ClockTime,
                                GlobalShadows = Lighting.GlobalShadows,
                        }
                end)
                if not ok then savedLightingProps = nil end
        end

        local function restoreLightingProps()
                if not savedLightingProps then return end
                local props = savedLightingProps
                savedLightingProps = nil
                pcall(function()
                        Lighting.Brightness = props.Brightness
                        Lighting.Ambient = props.Ambient
                        Lighting.OutdoorAmbient = props.OutdoorAmbient
                        Lighting.ColorShift_Top = props.ColorShift_Top
                        Lighting.ColorShift_Bottom = props.ColorShift_Bottom
                        Lighting.FogStart = props.FogStart
                        Lighting.FogEnd = props.FogEnd
                        Lighting.ClockTime = props.ClockTime
                        if not State.FpsBooster then
                                Lighting.GlobalShadows = props.GlobalShadows
                        end
                end)
        end

        function H.syncFullBright(enabled)
                State.FullBright = (enabled == true)
                if State.FullBright then
                        captureLightingProps()
                        pcall(function()
                                Lighting.Brightness = 3
                                Lighting.Ambient = Color3.fromRGB(220, 220, 220)
                                Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
                                Lighting.ColorShift_Top = Color3.fromRGB(255, 255, 255)
                                Lighting.ColorShift_Bottom = Color3.fromRGB(255, 255, 255)
                                Lighting.FogStart = 0
                                Lighting.FogEnd = 1e6
                                Lighting.ClockTime = 14
                                Lighting.GlobalShadows = false
                        end)
                else
                        restoreLightingProps()
                end
        end

        H.trackConn(Lighting.Changed:Connect(function(prop)
                if not isCurrentRun() or not State.FullBright then return end
                if prop == "Brightness" or prop == "Ambient" or prop == "OutdoorAmbient" or prop == "FogStart" or prop == "FogEnd" or prop == "ClockTime" then
                        task.defer(function()
                                if isCurrentRun() and State.FullBright then
                                        pcall(function()
                                                Lighting.Brightness = 3
                                                Lighting.Ambient = Color3.fromRGB(220, 220, 220)
                                                Lighting.OutdoorAmbient = Color3.fromRGB(220, 220, 220)
                                                Lighting.FogStart = 0
                                                Lighting.FogEnd = 1e6
                                                Lighting.ClockTime = 14
                                        end)
                                end
                        end)
                end
        end))

        table.insert(H.onShutdown, function()
                if State.FullBright then H.syncFullBright(false) end
                if State.FpsBooster then H.syncFpsBooster(false) end
        end)
end)

pcall(function()
        local State, R = H.State, H.Remotes
        local busy = false

        function H.sellNow()
                if busy then return false, 0 end
                busy = true
                local ok, res = pcall(function()
                        if not R.SellAll or not R.SellAll:IsA("RemoteFunction") then
                                State.Status = "SellAll missing!"
                                return false
                        end
                        local okCall = pcall(function() return R.SellAll:InvokeServer() end)
                        State.Status = okCall and "Sold All!" or "Sell Error"
                        return okCall
                end)
                busy = false
                if not ok then return false, 0 end
                return res == true, 0
        end

        task.spawn(function()
                while isCurrentRun() do
                        local target = math.max(1, tonumber(State.SellInterval) or 25)
                        local elapsed = 0
                        while isCurrentRun() and elapsed < target do
                                target = math.max(1, tonumber(State.SellInterval) or 25)
                                elapsed = elapsed + task.wait(0.25)
                        end
                        if isCurrentRun() and State.AutoSell then
                                State.Status = "Auto Selling..."
                                pcall(H.sellNow)
                        end
                end
        end)

        task.spawn(function()
                while isCurrentRun() do
                        task.wait(0.8)
                        if isCurrentRun() and State.AutoSellByCount and not busy then
                                pcall(function()
                                        local need = math.max(1, math.floor(tonumber(State.SellCountTarget) or 50))
                                        if (tonumber(State.CaughtCount) or 0) >= need then
                                                State.Status = string.format("Count %d/%d -> Selling...", tonumber(State.CaughtCount) or 0, need)
                                                H.sellNow()
                                                task.wait(1.0)
                                        end
                                end)
                        end
                end
        end)
end)

-- Tambahan: Auto Fav / Unfav by Rarity & by Mutated
pcall(function()
        local State, R = H.State, H.Remotes
        local FAV_ITEM_DELAY = 0.3
        local FAV_LOOP_DELAY = 4.0

        local itemMetaById, metaBuilt = {}, false
        local favAttempted, unfavAttempted = {}, {}
        local favBusy = false

        local function ensureFavMeta()
                if metaBuilt then return end
                metaBuilt = true
                pcall(function()
                        local folder = ReplicatedStorage:FindFirstChild("Items")
                        if not folder then return end
                        for _, m in ipairs(folder:GetDescendants()) do
                                if m:IsA("ModuleScript") then
                                        local ok, d = pcall(require, m)
                                        if ok and type(d) == "table" and type(d.Data) == "table" then
                                                local id = tonumber(d.Data.Id)
                                                if id then
                                                        itemMetaById[id] = {
                                                                name = H.trim(d.Data.Name or m.Name),
                                                                tier = tonumber(d.Data.Tier),
                                                                id = id,
                                                        }
                                                end
                                        end
                                end
                        end
                end)
        end

        function H.getInventoryItems()
                local ctrl = ReplicatedStorage:FindFirstChild("Controllers")
                local mod = ctrl and ctrl:FindFirstChild("InventoryController")
                if mod and mod:IsA("ModuleScript") and type(debug) == "table" and type(debug.getupvalues) == "function" then
                        local ok, ic = pcall(require, mod)
                        if ok and type(ic) == "table" then
                                for _, fnName in ipairs({ "Start", "Init" }) do
                                        local fn = ic[fnName]
                                        if type(fn) == "function" then
                                                local okU, upvs = pcall(debug.getupvalues, fn)
                                                if okU and type(upvs) == "table" then
                                                        for _, upv in pairs(upvs) do
                                                                if type(upv) == "table" and type(upv.Data) == "table" and type(upv.Data.Inventory) == "table" then
                                                                        return upv.Data.Inventory.Items
                                                                end
                                                        end
                                                end
                                        end
                                end
                        end
                end
                return nil
        end

        function H.buildMutationOptions()
                local list = { { kind = "all", value = nil, label = "All Mutated" } }
                local seen = { ["all"] = true }

                local function pushMut(raw)
                        local clean = H.trim(raw)
                        if clean == "" then return end
                        local low = string.lower(clean)
                        if low == "none" or low == "normal" or low == "default" or seen[low] then return end
                        seen[low] = true
                        if low == "shiny" then
                                table.insert(list, { kind = "shiny", value = "Shiny", label = "Shiny" })
                        else
                                table.insert(list, { kind = "variant", value = clean, label = clean })
                        end
                end

                for _, name in ipairs(H.CleanMutations or {}) do
                        pushMut(name)
                end

                local items = H.getInventoryItems()
                if type(items) == "table" then
                        for _, entry in pairs(items) do
                                if type(entry) == "table" and type(entry.Metadata) == "table" then
                                        if entry.Metadata.Shiny == true then
                                                pushMut("Shiny")
                                        end
                                        if type(entry.Metadata.VariantId) == "string" then
                                                pushMut(entry.Metadata.VariantId)
                                        end
                                end
                        end
                end

                return list
        end

        H.MutationOptions = H.buildMutationOptions()

        local function matchMutation(entry, mutOpt)
                if type(entry) ~= "table" or type(entry.Metadata) ~= "table" or not mutOpt then
                        return false
                end
                local md = entry.Metadata
                local isShiny = (md.Shiny == true)
                local varId = type(md.VariantId) == "string" and H.trim(md.VariantId) or ""
                local hasVariant = (varId ~= "" and string.lower(varId) ~= "none" and string.lower(varId) ~= "normal")

                if mutOpt.kind == "all" then
                        return isShiny or hasVariant
                elseif mutOpt.kind == "shiny" then
                        return isShiny
                elseif mutOpt.kind == "variant" then
                        return hasVariant and (string.lower(varId) == string.lower(tostring(mutOpt.value or "")))
                end
                return false
        end

        local function waitFavSmooth(sec, checkFn)
                local target = math.max(0.05, tonumber(sec) or FAV_ITEM_DELAY)
                local elapsed = 0
                while isCurrentRun() and elapsed < target do
                        if checkFn and not checkFn() then
                                return false
                        end
                        elapsed = elapsed + task.wait(math.min(0.05, target - elapsed))
                end
                return isCurrentRun() and (not checkFn or checkFn())
        end

        local function sendFavToggle(uuid, mode, checkFn)
                local rem = R.FavoriteItem
                if not rem or uuid == "" then return true end
                if mode == "fav" then
                        favAttempted[uuid] = true
                        unfavAttempted[uuid] = nil
                else
                        unfavAttempted[uuid] = true
                        favAttempted[uuid] = nil
                end

                local ok = pcall(function()
                        if rem:IsA("RemoteEvent") then
                                rem:FireServer(uuid)
                        elseif rem:IsA("RemoteFunction") then
                                rem:InvokeServer(uuid)
                        end
                end)
                if ok then
                        return waitFavSmooth(FAV_ITEM_DELAY, checkFn)
                end
                return true
        end

        local function runRarityPass(rarityOpt)
                if not (State.AutoRarityFav or State.AutoRarityUnfav) or not R.FavoriteItem then return end
                local items = H.getInventoryItems()
                if type(items) ~= "table" then return end
                ensureFavMeta()

                local targetTier = rarityOpt and rarityOpt.tier or nil
                for _, entry in pairs(items) do
                        if not isCurrentRun() then break end
                        if type(entry) == "table" then
                                local uuid = tostring(entry.UUID or "")
                                local id = tonumber(entry.Id)
                                local isFav = (entry.Favorited == true)
                                local meta = id and itemMetaById[id] or nil

                                if uuid ~= "" and meta and (targetTier == nil or meta.tier == targetTier) then
                                        if State.AutoRarityFav and not isFav and not favAttempted[uuid] then
                                                if not sendFavToggle(uuid, "fav", function() return State.AutoRarityFav end) then
                                                        break
                                                end
                                        elseif State.AutoRarityUnfav and isFav and not unfavAttempted[uuid] then
                                                if not sendFavToggle(uuid, "unfav", function() return State.AutoRarityUnfav end) then
                                                        break
                                                end
                                        end
                                end
                        end
                end
        end

        local function runMutationPass(mutOpt)
                if not (State.AutoMutFav or State.AutoMutUnfav) or not R.FavoriteItem then return end
                local items = H.getInventoryItems()
                if type(items) ~= "table" then return end

                for _, entry in pairs(items) do
                        if not isCurrentRun() then break end
                        if type(entry) == "table" then
                                local uuid = tostring(entry.UUID or "")
                                local isFav = (entry.Favorited == true)

                                if uuid ~= "" and matchMutation(entry, mutOpt) then
                                        if State.AutoMutFav and not isFav and not favAttempted[uuid] then
                                                if not sendFavToggle(uuid, "fav", function() return State.AutoMutFav end) then
                                                        break
                                                end
                                        elseif State.AutoMutUnfav and isFav and not unfavAttempted[uuid] then
                                                if not sendFavToggle(uuid, "unfav", function() return State.AutoMutUnfav end) then
                                                        break
                                                end
                                        end
                                end
                        end
                end
        end

        if R.FavoriteStateChanged and R.FavoriteStateChanged:IsA("RemoteEvent") then
                H.trackConn(R.FavoriteStateChanged.OnClientEvent:Connect(function(uuid, favState)
                        if not isCurrentRun() or not uuid then return end
                        local cleanUuid = tostring(uuid)
                        if favState == true then
                                unfavAttempted[cleanUuid] = nil
                        elseif favState == false then
                                favAttempted[cleanUuid] = nil
                        end
                end))
        end

        task.spawn(function()
                while isCurrentRun() do
                        waitFavSmooth(FAV_LOOP_DELAY)
                        if not isCurrentRun() then break end
                        if not favBusy and (State.AutoRarityFav or State.AutoRarityUnfav or State.AutoMutFav or State.AutoMutUnfav) then
                                favBusy = true
                                pcall(function()
                                        local rarOpt = H.RarityOptions[State.FavRarityIndex] or H.RarityOptions[1]
                                        local mutOpt = H.MutationOptions[State.FavMutationIndex] or H.MutationOptions[1]
                                        runRarityPass(rarOpt)
                                        runMutationPass(mutOpt)
                                end)
                                favBusy = false
                        end
                end
        end)
end)

pcall(function()
        local State, R = H.State, H.Remotes

        function H.loadMerchantStock()
                local entries = {}
                pcall(function()
                        if not PlayerGui then return end
                        local seen = {}
                        local root = PlayerGui:FindFirstChild("Merchant")
                        local holder = root and root:FindFirstChild("Items", true)
                        local sf = holder and holder:FindFirstChildOfClass("ScrollingFrame")
                        if not sf then return end
                        for _, card in ipairs(sf:GetChildren()) do
                                if card:IsA("GuiObject") and card.Visible and card.Name ~= "Mysterious Crate" then
                                        local nameLbl = card:FindFirstChild("ItemName", true)
                                        local priceLbl = card:FindFirstChild("Price", true)
                                        local ownedObj = card:FindFirstChild("Owned", true)
                                        local itemName = nameLbl and H.trim(nameLbl.Text) or ""
                                        local priceText = priceLbl and H.trim(priceLbl.Text) or ""
                                        local owned = (ownedObj and ownedObj:IsA("GuiObject") and ownedObj.Visible) or false

                                        if itemName ~= "" and itemName ~= "Item Name" and itemName ~= "Mystery" then
                                                local key = string.lower(itemName)
                                                if not seen[key] then
                                                        seen[key] = true
                                                        local meta = H.MerchantCatalogMap[key]
                                                        if priceText == "" and meta and meta.price > 0 then priceText = H.fmt(meta.price) end
                                                        if priceText == "" then priceText = "?" end
                                                        table.insert(entries, {
                                                                name = itemName,
                                                                buyArg = (meta and meta.id) or itemName,
                                                                label = string.format("%s - %s%s", itemName, priceText, owned and " [Owned]" or ""),
                                                        })
                                                end
                                        end
                                end
                        end
                end)
                if #entries == 0 then return H.MerchantFallback end
                return entries
        end

        H.ShopMerchant = H.loadMerchantStock()
        State.ShopMerchant = H.ShopMerchant[1].name

        function H.buyRodById(rodId, hint)
                local remote = R.BuyRod
                if not remote then State.Status = "Buy Rod remote missing!" return false end
                local numId = tonumber(rodId)
                if not numId then State.Status = "Buy Rod: ID tidak valid!" return false end
                local show = H.trim(hint)
                if show == "" then show = tostring(numId) end

                local ok, result = pcall(function()
                        if remote:IsA("RemoteFunction") then return remote:InvokeServer(numId)
                        elseif remote:IsA("RemoteEvent") then remote:FireServer(numId) return true end
                        return false
                end)
                if ok and result == true then
                        State.Status = string.format("Buy Rod: %s (#%d) -> true", show, numId)
                        return true
                elseif ok then
                        State.Status = string.format("Buy Rod: %s (#%d) -> %s", show, numId, tostring(result))
                        return false
                end
                State.Status = string.format("Buy Rod: %s (#%d) err", show, numId)
                return false
        end

        function H.tryPurchase(remote, label, rawValue, hint, extraSlot)
                if not remote then State.Status = label .. " remote missing!" return false end
                local val = H.trim(rawValue)
                if val == "" then State.Status = label .. ": pilih item dulu!" return false end
                local show = H.trim(hint)
                if show == "" then show = val end

                local asNum = tonumber(val)
                local candidates = {
                        { val }, { { Item = val } }, { { Name = val } }, { { Id = val } }, { { Identifier = val } },
                }
                if show ~= val then table.insert(candidates, { show }) end
                if extraSlot and tonumber(extraSlot) then table.insert(candidates, { tonumber(extraSlot) }) end
                if asNum then
                        table.insert(candidates, 1, { asNum })
                        table.insert(candidates, 2, { { Id = asNum } })
                        table.insert(candidates, 3, { { ItemId = asNum } })
                end

                for _, args in ipairs(candidates) do
                        local ok, result = pcall(function()
                                if remote:IsA("RemoteFunction") then return remote:InvokeServer(table.unpack(args))
                                elseif remote:IsA("RemoteEvent") then remote:FireServer(table.unpack(args)) return true end
                                return false
                        end)
                        if ok and result ~= false then
                                State.Status = string.format("%s: %s OK", label, show)
                                return true
                        end
                end
                State.Status = string.format("%s: %s (check arg)", label, show)
                return false
        end
end)

-- Modul Teleport Island & Teleport Event
pcall(function()
        local State = H.State
        local tpBusy = false

        local function applyCFrameToCharacter(targetCf)
                local char = LocalPlayer and LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not (char and hrp) then
                        State.Status = "TP: Character missing!"
                        return false
                end

                local safeCf = targetCf * CFrame.new(0, 3, 0)
                if hum then
                        hum.Sit = false
                end
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero
                hrp.Anchored = true
                char:PivotTo(safeCf)
                task.wait(0.08)
                hrp.Anchored = false
                return true
        end

        function H.teleportToLocation(entry)
                if tpBusy or not entry or not entry.cf then return false end
                tpBusy = true

                local ok, res = pcall(function()
                        if not applyCFrameToCharacter(entry.cf) then return false end
                        State.Status = "TP: " .. tostring(entry.name)
                        return true
                end)

                task.wait(0.12)
                tpBusy = false

                if not ok then
                        warnf("teleport ->", tostring(res))
                        State.Status = "TP Error!"
                        return false
                end
                return res == true
        end

        local function getInstCFrame(inst)
                if inst:IsA("BasePart") then
                        return inst.CFrame
                elseif inst:IsA("Model") then
                        local ok, pivot = pcall(function() return inst:GetPivot() end)
                        if ok then return pivot end
                elseif inst:IsA("Attachment") then
                        return inst.WorldCFrame
                end
                return nil
        end

        function H.findActiveEventCFrame(eventCfg)
                if not eventCfg then return nil, true end
                local char = LocalPlayer and LocalPlayer.Character
                local hrp = char and char:FindFirstChild("HumanoidRootPart")
                local anchorPos = hrp and hrp.Position or Vector3.zero

                local bestPartCf, bestPartDist = nil, math.huge
                local bestOtherCf, bestOtherDist = nil, math.huge

                for _, inst in ipairs(workspace:GetDescendants()) do
                        local low = string.lower(tostring(inst.Name or ""))
                        if type(eventCfg.keywordMatch) == "function" and eventCfg.keywordMatch(low) then
                                local cf = getInstCFrame(inst)
                                if cf then
                                        local dist = (cf.Position - anchorPos).Magnitude
                                        if inst:IsA("BasePart") then
                                                if dist < bestPartDist then
                                                        bestPartDist = dist
                                                        bestPartCf = cf
                                                end
                                        else
                                                if dist < bestOtherDist then
                                                        bestOtherDist = dist
                                                        bestOtherCf = cf
                                                end
                                        end
                                end
                        end
                end

                if bestPartCf then
                        return bestPartCf, false
                elseif bestOtherCf then
                        return bestOtherCf, false
                end
                return eventCfg.fallbackCf, true
        end

        function H.teleportToEvent(eventCfg)
                if tpBusy or not eventCfg then return false, true end
                tpBusy = true

                local ok, moved, isFallback = pcall(function()
                        local targetCf, fallbackUsed = H.findActiveEventCFrame(eventCfg)
                        if not targetCf then
                                State.Status = "Event not found!"
                                return false, fallbackUsed
                        end
                        if not applyCFrameToCharacter(targetCf) then
                                return false, fallbackUsed
                        end
                        State.Status = string.format(
                                "TP %s (%s)",
                                tostring(eventCfg.name),
                                fallbackUsed and "Fallback" or "Live"
                        )
                        return true, fallbackUsed
                end)

                task.wait(0.12)
                tpBusy = false

                if not ok then
                        warnf("teleport event ->", tostring(moved))
                        State.Status = "Event TP Error!"
                        return false, true
                end
                return moved == true, isFallback == true
        end
end)

pcall(function()
        if not PlayerGui then return end
        local State, R = H.State, H.Remotes
        local savedNotif, savedSkipped, hooked, savedTracks = {}, {}, {}, {}

        local PROTECTED = {
                RAMHubFishItUI = true, RAMHubPingFpsBadge = true, RAMHubCustomCatchNotif = true,
                HUD = true, Backpack = true, Inventory = true,
                TouchGui = true, MirrorTouchGui = true, TopbarStandard = true, TopbarCentered = true,
                TopbarStandardClipped = true, TopbarCenteredClipped = true,
        }

        -- =========================================================
        -- CUSTOM COMPACT CATCH BANNER (INSTAN HILANG & LEBIH KE ATAS)
        -- =========================================================
        local CATCH_RARITY_RANK = {
                common = 1,
                uncommon = 2,
                rare = 3,
                epic = 4,
                legend = 5,
                legendary = 5,
                mitos = 6,
                mythic = 6,
                secret = 7,
                forgotten = 8,
        }

        local CATCH_RARITY_COLORS = {
                common = Color3.fromRGB(210, 215, 225),
                uncommon = Color3.fromRGB(110, 235, 130),
                rare = Color3.fromRGB(90, 190, 255),
                epic = Color3.fromRGB(195, 115, 255),
                legend = Color3.fromRGB(255, 210, 65),
                legendary = Color3.fromRGB(255, 210, 65),
                mitos = Color3.fromRGB(255, 80, 90),
                mythic = Color3.fromRGB(255, 80, 90),
                secret = Color3.fromRGB(65, 255, 230),
                forgotten = Color3.fromRGB(255, 140, 230),
        }

        local CATCH_MUTATION_COLORS = {
                gold = Color3.fromRGB(255, 215, 60),
                golden = Color3.fromRGB(255, 215, 60),
                shiny = Color3.fromRGB(255, 250, 175),
                albino = Color3.fromRGB(245, 248, 255),
                frozen = Color3.fromRGB(125, 225, 255),
                ice = Color3.fromRGB(125, 225, 255),
                fire = Color3.fromRGB(255, 120, 55),
                magma = Color3.fromRGB(255, 95, 45),
                lava = Color3.fromRGB(255, 95, 45),
                dark = Color3.fromRGB(155, 120, 255),
                shadow = Color3.fromRGB(130, 110, 210),
                void = Color3.fromRGB(170, 75, 255),
                galaxy = Color3.fromRGB(130, 150, 255),
                cosmic = Color3.fromRGB(150, 130, 255),
                radioactive = Color3.fromRGB(120, 255, 95),
                toxic = Color3.fromRGB(120, 255, 95),
                corrupt = Color3.fromRGB(255, 75, 145),
                corrupted = Color3.fromRGB(255, 75, 145),
                bloodmoon = Color3.fromRGB(255, 65, 75),
                blood = Color3.fromRGB(255, 65, 75),
                crystalized = Color3.fromRGB(130, 255, 235),
                crystal = Color3.fromRGB(130, 255, 235),
                diamond = Color3.fromRGB(115, 235, 255),
                aurora = Color3.fromRGB(95, 255, 205),
                abyssal = Color3.fromRGB(85, 115, 235),
                glitch = Color3.fromRGB(255, 85, 220),
                holographic = Color3.fromRGB(145, 235, 255),
                lightning = Color3.fromRGB(255, 240, 95),
                midnight = Color3.fromRGB(115, 100, 225),
                solar = Color3.fromRGB(255, 175, 55),
        }

        local function parseCatchRarityRank(rarityStr)
                if not rarityStr then return 2 end
                local lower = string.lower(tostring(rarityStr))
                for key, rank in pairs(CATCH_RARITY_RANK) do
                        if string.find(lower, key, 1, true) then
                                return rank
                        end
                end
                local numStr = string.match(lower, "1%s+in%s+([%d%.]+)")
                if numStr then
                        local n = tonumber(numStr) or 0
                        if string.find(lower, "m", 1, true) or n >= 100000 then
                                return 6
                        elseif string.find(lower, "k", 1, true) or n >= 10000 then
                                return 5
                        elseif n >= 500 then
                                return 3
                        end
                end
                return 2
        end

        local function getCatchRarityColor(rarityStr)
                if not rarityStr or tostring(rarityStr) == "" then
                        return CATCH_RARITY_COLORS.uncommon
                end
                local lower = string.lower(tostring(rarityStr))
                for key, color in pairs(CATCH_RARITY_COLORS) do
                        if string.find(lower, key, 1, true) then
                                return color
                        end
                end
                local rank = parseCatchRarityRank(rarityStr)
                if rank >= 7 then return CATCH_RARITY_COLORS.secret end
                if rank >= 6 then return CATCH_RARITY_COLORS.mitos end
                if rank >= 5 then return CATCH_RARITY_COLORS.legend end
                if rank >= 3 then return CATCH_RARITY_COLORS.rare end
                return CATCH_RARITY_COLORS.uncommon
        end

        local function detectCatchMutation(rawText, explicitMutation)
                if explicitMutation and tostring(explicitMutation) ~= "" then
                        local mLower = string.lower(tostring(explicitMutation))
                        for key, col in pairs(CATCH_MUTATION_COLORS) do
                                if string.find(mLower, key, 1, true) then
                                        return tostring(explicitMutation), col
                                end
                        end
                        return tostring(explicitMutation), Color3.fromRGB(255, 190, 95)
                end

                if rawText and tostring(rawText) ~= "" then
                        local tLower = string.lower(tostring(rawText))
                        for key, col in pairs(CATCH_MUTATION_COLORS) do
                                if string.find(tLower, "%f[%a]" .. key .. "%f[%A]") then
                                        return key, col
                                end
                        end
                end

                return nil, nil
        end

        local function getMapFishIconData()
                local smallNotif = PlayerGui:FindFirstChild("Small Notification")
                local display = smallNotif and smallNotif:FindFirstChild("Display")
                local vectorFrame = display and display:FindFirstChild("VectorFrame")
                local vectorImg = vectorFrame and vectorFrame:FindFirstChild("Vector")
                if vectorImg and vectorImg:IsA("ImageLabel") and vectorImg.Image ~= "" then
                        return {
                                Image = vectorImg.Image,
                                ImageColor3 = vectorImg.ImageColor3,
                                ImageRectOffset = vectorImg.ImageRectOffset,
                                ImageRectSize = vectorImg.ImageRectSize,
                                ScaleType = vectorImg.ScaleType,
                        }
                end
                return nil
        end

        local customCatchGui = Instance.new("ScreenGui")
        customCatchGui.Name = "RAMHubCustomCatchNotif"
        customCatchGui.ResetOnSpawn = false
        customCatchGui.IgnoreGuiInset = true
        customCatchGui.DisplayOrder = 999
        customCatchGui.Enabled = State.RemoveObtainedNotif
        customCatchGui.Parent = PlayerGui

        local CATCH_MAX_SLOTS = 2
        local CATCH_SLOT_HEIGHT = 24
        local CATCH_SLOT_GAP = 4
        local CATCH_ICON_SIZE = 17
        local CATCH_FONT_SIZE = 11

        local catchStackHolder = Instance.new("Frame")
        catchStackHolder.Name = "StackHolder"
        catchStackHolder.AnchorPoint = Vector2.new(0.5, 0)
        catchStackHolder.Position = UDim2.new(0.5, 0, 0.11, 0)
        catchStackHolder.Size = UDim2.new(0, 290, 0, (CATCH_SLOT_HEIGHT + CATCH_SLOT_GAP) * CATCH_MAX_SLOTS + 12)
        catchStackHolder.BackgroundTransparency = 1
        catchStackHolder.Parent = customCatchGui

        local activeCatchBanners = {}

        local function clearCatchBanners()
                for i = #activeCatchBanners, 1, -1 do
                        local entry = activeCatchBanners[i]
                        table.remove(activeCatchBanners, i)
                        if entry and entry.frame then
                                pcall(function() entry.frame:Destroy() end)
                        end
                end
        end

        local function updateCatchBannerPositions()
                for index, item in ipairs(activeCatchBanners) do
                        local targetY = (index - 1) * (CATCH_SLOT_HEIGHT + CATCH_SLOT_GAP)
                        if item and item.frame and item.frame.Parent then
                                item.frame.Position = UDim2.new(0.5, 0, 0, targetY)
                        end
                end
        end

        local function removeCatchBanner(targetEntry)
                for i, entry in ipairs(activeCatchBanners) do
                        if entry == targetEntry then
                                table.remove(activeCatchBanners, i)
                                break
                        end
                end
                if targetEntry and targetEntry.frame and targetEntry.frame.Parent then
                        pcall(function() targetEntry.frame:Destroy() end)
                end
                updateCatchBannerPositions()
        end

        local function pushCatchBanner(fishName, rarityText, mutationText, customIconData)
                if not isCurrentRun() or not State.RemoveObtainedNotif then return end
                if not fishName or fishName == "" then return end

                while #activeCatchBanners >= CATCH_MAX_SLOTS do
                        removeCatchBanner(activeCatchBanners[#activeCatchBanners])
                end

                local borderColor = getCatchRarityColor(rarityText)
                local _, mutColor = detectCatchMutation(fishName, mutationText)
                local textColor = mutColor or borderColor
                local hexColor = textColor:ToHex()

                local cleanName = H.trim(string.gsub(tostring(fishName), "%s*%b()", ""))
                if cleanName == "" then return end

                local iconData = customIconData or getMapFishIconData()

                local pill = Instance.new("Frame")
                pill.Name = "CatchPill"
                pill.AnchorPoint = Vector2.new(0.5, 0)
                pill.Position = UDim2.new(0.5, 0, 0, 0)
                pill.Size = UDim2.new(0, 190, 0, CATCH_SLOT_HEIGHT)
                pill.BackgroundColor3 = Color3.fromRGB(16, 18, 22)
                pill.BackgroundTransparency = 0.25
                pill.BorderSizePixel = 0
                pill.Parent = catchStackHolder

                local corner = Instance.new("UICorner")
                corner.CornerRadius = UDim.new(0, 6)
                corner.Parent = pill

                local stroke = Instance.new("UIStroke")
                stroke.Color = borderColor
                stroke.Thickness = 1.15
                stroke.Transparency = 0.1
                stroke.Parent = pill

                local inner = Instance.new("Frame")
                inner.Name = "Inner"
                inner.BackgroundTransparency = 1
                inner.Size = UDim2.new(1, -12, 1, 0)
                inner.Position = UDim2.new(0, 6, 0, 0)
                inner.Parent = pill

                local listLayout = Instance.new("UIListLayout")
                listLayout.FillDirection = Enum.FillDirection.Horizontal
                listLayout.SortOrder = Enum.SortOrder.LayoutOrder
                listLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                listLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                listLayout.Padding = UDim.new(0, 4)
                listLayout.Parent = inner

                local label = Instance.new("TextLabel")
                label.Name = "Title"
                label.BackgroundTransparency = 1
                label.AutomaticSize = Enum.AutomaticSize.X
                label.Size = UDim2.new(0, 0, 1, 0)
                label.Font = Enum.Font.GothamBold
                label.TextSize = CATCH_FONT_SIZE
                label.RichText = true
                label.TextColor3 = Color3.fromRGB(245, 245, 245)
                label.TextStrokeTransparency = 0.45
                label.Text = string.format('You got: <font color="#%s">%s</font>', hexColor, cleanName)
                label.LayoutOrder = 1
                label.Parent = inner

                local iconImg = Instance.new("ImageLabel")
                iconImg.Name = "FishIcon"
                iconImg.BackgroundTransparency = 1
                iconImg.Size = UDim2.new(0, CATCH_ICON_SIZE, 0, CATCH_ICON_SIZE)
                iconImg.ScaleType = Enum.ScaleType.Fit
                iconImg.LayoutOrder = 2
                iconImg.Parent = inner

                if iconData then
                        iconImg.Image = iconData.Image
                        iconImg.ImageColor3 = iconData.ImageColor3 or Color3.new(1, 1, 1)
                        iconImg.ImageRectOffset = iconData.ImageRectOffset or Vector2.zero
                        iconImg.ImageRectSize = iconData.ImageRectSize or Vector2.zero
                else
                        iconImg.Visible = false
                end

                task.spawn(function()
                        for _ = 1, 3 do
                                if not isCurrentRun() then return end
                                RunService.Heartbeat:Wait()
                        end
                        if not (pill and pill.Parent) then return end

                        local latestIcon = customIconData or getMapFishIconData()
                        if latestIcon and iconImg and iconImg.Parent then
                                iconImg.Image = latestIcon.Image
                                iconImg.ImageColor3 = latestIcon.ImageColor3 or Color3.new(1, 1, 1)
                                iconImg.ImageRectOffset = latestIcon.ImageRectOffset or Vector2.zero
                                iconImg.ImageRectSize = latestIcon.ImageRectSize or Vector2.zero
                                iconImg.Visible = true
                        end

                        local contentWidth = listLayout.AbsoluteContentSize.X
                        if contentWidth > 0 then
                                pill.Size = UDim2.new(0, math.clamp(contentWidth + 16, 130, 280), 0, CATCH_SLOT_HEIGHT)
                        end
                end)

                local entry = {
                        frame = pill,
                        stroke = stroke,
                        label = label,
                        iconImg = iconImg,
                }

                table.insert(activeCatchBanners, 1, entry)
                updateCatchBannerPositions()

                task.delay(3.5, function()
                        if isCurrentRun() then
                                removeCatchBanner(entry)
                        end
                end)
        end

        local hookedItemLabels = {}
        local lastBannerKey, lastBannerClock = "", 0

        local function triggerBannerDedup(rawName, rarityStr, mutStr)
                local now = os.clock()
                local key = tostring(rawName)
                if key == lastBannerKey and (now - lastBannerClock) < 0.25 then
                        return
                end
                lastBannerKey = key
                lastBannerClock = now
                task.defer(function()
                        pushCatchBanner(rawName, rarityStr, mutStr, getMapFishIconData())
                end)
        end

        local function hideSmallNotif()
                local sn = PlayerGui:FindFirstChild("Small Notification")
                if not sn then return end
                if sn:IsA("ScreenGui") and not sn.Enabled then
                        sn.Enabled = true
                end
                local disp = sn:FindFirstChild("Display")
                if disp and disp:IsA("GuiObject") then
                        if savedNotif[disp] == nil then savedNotif[disp] = disp.Visible end
                        if disp.Visible then disp.Visible = false end
                end
        end

        local function restoreSmallNotif()
                for inst, prev in pairs(savedNotif) do
                        if inst and inst.Parent then
                                pcall(function()
                                        if inst:IsA("ScreenGui") then inst.Enabled = prev
                                        elseif inst:IsA("GuiObject") then inst.Visible = prev end
                                end)
                        end
                end
                table.clear(savedNotif)
        end

        function H.syncRemoveNotif(enabled)
                State.RemoveObtainedNotif = (enabled == true)
                if customCatchGui then
                        customCatchGui.Enabled = State.RemoveObtainedNotif
                end
                if State.RemoveObtainedNotif then
                        hideSmallNotif()
                else
                        clearCatchBanners()
                        restoreSmallNotif()
                end
        end

        local function hookSmallNotif()
                local sn = PlayerGui:FindFirstChild("Small Notification")
                if not sn then return end
                if State.RemoveObtainedNotif then hideSmallNotif() end

                local disp = sn:FindFirstChild("Display")
                if disp and disp:IsA("GuiObject") and not hooked[disp] then
                        hooked[disp] = true
                        H.trackConn(disp:GetPropertyChangedSignal("Visible"):Connect(function()
                                if State.RemoveObtainedNotif and disp.Visible then
                                        disp.Visible = false
                                end
                        end))
                end

                local container = disp and disp:FindFirstChild("Container")
                local itemNameLbl = container and container:FindFirstChild("ItemName")
                local rarityLbl = container and container:FindFirstChild("Rarity")

                if itemNameLbl and itemNameLbl:IsA("TextLabel") and not hookedItemLabels[itemNameLbl] then
                        hookedItemLabels[itemNameLbl] = true
                        H.trackConn(itemNameLbl:GetPropertyChangedSignal("Text"):Connect(function()
                                if not isCurrentRun() or not State.RemoveObtainedNotif then return end
                                local rawName = itemNameLbl.Text
                                if rawName ~= "" then
                                        local rarityStr = (rarityLbl and rarityLbl:IsA("TextLabel")) and rarityLbl.Text or nil
                                        triggerBannerDedup(rawName, rarityStr, nil)
                                end
                        end))
                end
        end

        local function hookCatchRemoteEvent(rem)
                if not (rem and rem:IsA("RemoteEvent")) then return end
                H.trackConn(rem.OnClientEvent:Connect(function(...)
                        if not isCurrentRun() or not State.RemoveObtainedNotif then return end
                        local args = { ... }
                        local foundName, foundRarity, foundMut
                        for _, v in ipairs(args) do
                                if typeof(v) == "table" then
                                        for k, val in pairs(v) do
                                                local lk = string.lower(tostring(k))
                                                if not foundName and (string.find(lk, "name", 1, true) or string.find(lk, "fish", 1, true) or string.find(lk, "item", 1, true)) and typeof(val) == "string" then
                                                        foundName = val
                                                elseif not foundRarity and (string.find(lk, "rar", 1, true) or string.find(lk, "tier", 1, true) or string.find(lk, "chance", 1, true) or string.find(lk, "odd", 1, true)) then
                                                        foundRarity = tostring(val)
                                                elseif not foundMut and (string.find(lk, "mut", 1, true) or string.find(lk, "var", 1, true)) and val ~= nil then
                                                        foundMut = tostring(val)
                                                end
                                        end
                                elseif typeof(v) == "string" and not foundName and #v > 1 and not string.find(v, "^1%s+in%s+") then
                                        foundName = v
                                elseif typeof(v) == "string" and string.find(v, "^1%s+in%s+") then
                                        foundRarity = v
                                end
                        end
                        if foundName then
                                triggerBannerDedup(foundName, foundRarity, foundMut)
                        end
                end))
        end

        hookCatchRemoteEvent(R.ObtainedNotif)
        hookCatchRemoteEvent(R.FishCaught)

        -- =========================================================
        -- SKIP CUTSCENE, HIDE FISHING ANIM, PING/FPS, ANTI-AFK
        -- =========================================================
        local function isCutsceneGui(gui)
                if not gui or not gui:IsA("ScreenGui") or PROTECTED[gui.Name] then return false end
                local l = string.lower(gui.Name)
                return l == "petcaught"
                        or string.find(l, "cutscene", 1, true) ~= nil
                        or string.find(l, "fishcaught", 1, true) ~= nil
                        or string.find(l, "rarefish", 1, true) ~= nil
        end

        local function skipGui(gui)
                if not State.SkipCutscene or not isCutsceneGui(gui) then return end
                if gui.Enabled then
                        if savedSkipped[gui] == nil then savedSkipped[gui] = true end
                        gui.Enabled = false
                end
        end

        local function bindCutscene(gui)
                if not isCutsceneGui(gui) or hooked[gui] then return end
                hooked[gui] = true
                H.trackConn(gui:GetPropertyChangedSignal("Enabled"):Connect(function()
                        if gui.Enabled then skipGui(gui) end
                end))
        end

        function H.syncSkipCutscene(enabled)
                State.SkipCutscene = enabled
                if enabled then
                        for _, g in ipairs(PlayerGui:GetChildren()) do bindCutscene(g) end
                else
                        for g, prev in pairs(savedSkipped) do
                                if g and g.Parent and g:IsA("ScreenGui") and not PROTECTED[g.Name] then g.Enabled = prev end
                        end
                        table.clear(savedSkipped)
                end
        end

        pcall(hookSmallNotif)
        for _, child in ipairs(PlayerGui:GetChildren()) do bindCutscene(child) end
        H.trackConn(PlayerGui.ChildAdded:Connect(function(child)
                if not isCurrentRun() then return end
                if child.Name == "Small Notification" then
                        task.defer(hookSmallNotif)
                end
                bindCutscene(child)
                if child:IsA("ScreenGui") and child.Enabled then skipGui(child) end
        end))

        local function stopTracks()
                if not State.HideFishingAnim then return end
                pcall(function()
                        local hum = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                        local animator = hum and hum:FindFirstChildOfClass("Animator")
                        if animator then
                                for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                        if tr and tr.IsPlaying then
                                                if savedTracks[tr] == nil then savedTracks[tr] = tr.TimePosition end
                                                pcall(function() tr:Stop(0) end)
                                        end
                                end
                        end
                end)
        end

        local function restoreTracks()
                for tr in pairs(savedTracks) do
                        pcall(function()
                                if tr and tr.Animation then tr:Play(0.05) end
                        end)
                end
                table.clear(savedTracks)
        end

        function H.syncHideAnim(enabled)
                State.HideFishingAnim = (enabled == true)
                if State.HideFishingAnim then stopTracks() else restoreTracks() end
        end

        H.trackConn(LocalPlayer.CharacterAdded:Connect(function()
                table.clear(savedTracks)
                if State.HideFishingAnim then task.defer(stopTracks) end
        end))

        function H.syncPingFps(enabled)
                State.ShowPingFps = (enabled == true)
                if UI.PingBadge then UI.PingBadge.Visible = State.ShowPingFps end
        end

        local function pulseAntiAfk()
                pcall(function()
                        local cam = workspace.CurrentCamera
                        if not cam or cam.CameraType == Enum.CameraType.Scriptable then return end
                        local pos = cam.CFrame.Position
                        local look = cam.CFrame.LookVector
                        local base = CFrame.lookAt(pos, pos + look)
                        local swing = math.rad(1.5)
                        cam.CFrame = base * CFrame.Angles(0, -swing, 0)
                        task.wait(0.09)
                        cam.CFrame = base * CFrame.Angles(0, swing, 0)
                        task.wait(0.09)
                        local rp = cam.CFrame.Position
                        cam.CFrame = base * CFrame.Angles(0, swing, 0)
                        cam.CFrame = CFrame.lookAt(rp, rp + look)
                end)
        end

        task.spawn(function()
                while isCurrentRun() do
                        local interval = math.max(10, tonumber(State.AntiAfkInterval) or 45)
                        local elapsed = 0
                        while isCurrentRun() and elapsed < interval do
                                interval = math.max(10, tonumber(State.AntiAfkInterval) or 45)
                                elapsed = elapsed + task.wait(0.5)
                        end
                        if isCurrentRun() and State.AntiAfk then pulseAntiAfk() end
                end
        end)

        local lastBadge, lastPf, frames, acc = "", "", 0, 0
        H.trackConn(RunService.RenderStepped:Connect(function(dt)
                if not isCurrentRun() or not sg or not sg.Parent then return end
                if State.HideFishingAnim then stopTracks() end

                local t = string.format("%s • %d", State.Status, State.CaughtCount)
                if t ~= lastBadge and UI.StatusBadge then
                        lastBadge = t
                        UI.StatusBadge.Text = t
                end

                if State.ShowPingFps and UI.PingBadge then
                        frames = frames + 1
                        acc = acc + (dt or 0)
                        if acc >= 0.25 then
                                local fps = math.max(1, math.floor((frames / acc) + 0.5))
                                local ping
                                local ok, val = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
                                if ok and type(val) == "number" then ping = math.max(0, math.floor(val + 0.5)) end
                                local pf = string.format("Ping: %s • FPS: %d", ping and (tostring(ping) .. "ms") or "--ms", fps)
                                if pf ~= lastPf then
                                        lastPf = pf
                                        UI.PingBadge.Text = pf
                                end
                                frames, acc = 0, 0
                        end
                end
        end))

        table.insert(H.onShutdown, function()
                H.syncRemoveNotif(false)
                clearCatchBanners()
                pcall(function() if customCatchGui then customCatchGui:Destroy() end end)
                H.syncSkipCutscene(false)
                H.syncHideAnim(false)
                H.syncPingFps(false)
        end)
end)

-- Fungsi latar belakang di luar tab: bgUniversalSkinSpeed
pcall(function()
        local TARGET_SPEED = 6
        local BODY_BLEND_WEIGHT = 0.01
        local TARGET_ACTIONS = {
                "rodthrow",
                "reelintermission",
                "reelstart",
                "fishcaught",
        }

        local bgConns = {}

        local function isTargetTrack(track)
                if not track then return false end
                local okP, prio = pcall(function() return track.Priority end)
                if okP and prio == Enum.AnimationPriority.Core then
                        return false
                end
                local okN, rawName = pcall(function() return tostring(track.Name) end)
                if not okN or not rawName or rawName == "" then return false end
                local low = string.lower(rawName)
                for _, act in ipairs(TARGET_ACTIONS) do
                        if string.find(low, act, 1, true) then
                                return true
                        end
                end
                return false
        end

        local function applySpeed(track)
                if not isCurrentRun() or not isTargetTrack(track) then return end
                pcall(function()
                        track:AdjustSpeed(TARGET_SPEED)
                        if type(track.AdjustWeight) == "function" then
                                track:AdjustWeight(BODY_BLEND_WEIGHT, 0)
                        end
                end)
        end

        local function hookAnimator(animator)
                if not animator then return end
                pcall(function()
                        for _, tr in ipairs(animator:GetPlayingAnimationTracks()) do
                                applySpeed(tr)
                        end
                end)
                table.insert(bgConns, animator.AnimationPlayed:Connect(function(track)
                        if not isCurrentRun() then return end
                        task.defer(function() applySpeed(track) end)
                        task.delay(0.05, function() applySpeed(track) end)
                end))
        end

        local function hookChar(char)
                if not char then return end
                local hum = char:FindFirstChildOfClass("Humanoid")
                if hum then
                        local animator = hum:FindFirstChildOfClass("Animator")
                        if animator then
                                hookAnimator(animator)
                        end
                        table.insert(bgConns, hum.ChildAdded:Connect(function(ch)
                                if ch:IsA("Animator") then
                                        hookAnimator(ch)
                                end
                        end))
                end
        end

        if LocalPlayer and LocalPlayer.Character then
                hookChar(LocalPlayer.Character)
        end

        table.insert(bgConns, LocalPlayer.CharacterAdded:Connect(function(c)
                if not isCurrentRun() then return end
                task.defer(function() hookChar(c) end)
        end))

        table.insert(H.onShutdown, function()
                for _, c in ipairs(bgConns) do
                        pcall(function() c:Disconnect() end)
                end
                table.clear(bgConns)
        end)
end)

local State = H.State

pcall(function()
        H.addCard("main", "Instant Fishing", "auto fish cast catch delay", true, function(body)
                H.ctrl.autoFish = UI.toggle(body, "Auto Fish", 0, State.AutoFish, function(v)
                        H.setFishingMode("AutoFish", v)
                end)
                UI.input(body, "Cast Delay (s)", State.CastDelay, 26, 0.00, 5, false, function(v) State.CastDelay = v end)
                UI.input(body, "Catch Delay (s)", State.CatchDelay, 49, 0.00, 15, false, function(v) State.CatchDelay = v end)
                return 73
        end)

        H.addCard("main", "Instant Fast Reel", "fast reel catch delay", false, function(body)
                H.ctrl.fastReel = UI.toggle(body, "Fast Reel", 0, State.FastReel, function(v)
                        H.setFishingMode("FastReel", v)
                end)
                UI.input(body, "Fast Catch (s)", State.FastCatchDelay, 26, MIN_FAST_DELAY, 15, false, function(v) State.FastCatchDelay = v end, 6)
                return 49
        end)

        H.addCard("main", "Stable Result Good/Perfection", "mode good perfect", false, function(body)
                UI.toggle(body, "Mode: Good / Perfect", 0, State.StablePerfection, function(v)
                        State.StablePerfection = v
                        H.sessionId = H.sessionId + 1
                        H.needsSessionReset = true
                        State.Status = v and "Mode: PERFECT" or "Mode: GOOD"
                end)
                return 24
        end)
end)

pcall(function()
        local rarFavCtrl, rarUnfavCtrl

        H.addCard("favorite", "Auto Fav / Unfav by Rarity", "favorite unfavorite rarity tier auto fav", true, function(body)
                UI.selector(body, H.RarityOptions, "FavRarityIndex", function(opt)
                        State.Status = "Fav Rarity: " .. tostring(opt.label)
                end, function(opt)
                        return "Rarity: " .. tostring(opt.label)
                end)

                rarFavCtrl = UI.toggle(body, "Auto Favorite Rarity", 25, State.AutoRarityFav, function(v)
                        State.AutoRarityFav = v
                        if v and State.AutoRarityUnfav then
                                State.AutoRarityUnfav = false
                                if rarUnfavCtrl then rarUnfavCtrl.SetState(false) end
                        end
                end)

                rarUnfavCtrl = UI.toggle(body, "Auto Unfavorite Rarity", 50, State.AutoRarityUnfav, function(v)
                        State.AutoRarityUnfav = v
                        if v and State.AutoRarityFav then
                                State.AutoRarityFav = false
                                if rarFavCtrl then rarFavCtrl.SetState(false) end
                        end
                end)

                return 74
        end, function(c)
                c.UpdateInner = function()
                        if not (rarFavCtrl and rarUnfavCtrl) then return end
                        local bodyFrame = c.Body
                        local selBox
                        for _, child in ipairs(bodyFrame:GetChildren()) do
                                if child:IsA("ScrollingFrame") then
                                        selBox = child
                                        break
                                end
                        end
                        if selBox and selBox.Visible then
                                rarFavCtrl.Button.Position = UDim2.fromOffset(0, 102)
                                rarUnfavCtrl.Button.Position = UDim2.fromOffset(0, 127)
                                c.Body.Size = UDim2.new(1, -16, 0, 151)
                                c.BodyHeight = 151
                        else
                                rarFavCtrl.Button.Position = UDim2.fromOffset(0, 25)
                                rarUnfavCtrl.Button.Position = UDim2.fromOffset(0, 50)
                                c.Body.Size = UDim2.new(1, -16, 0, 74)
                                c.BodyHeight = 74
                        end
                end
                c.UpdateInner()
        end)

        local mutFavCtrl, mutUnfavCtrl, mutSelector

        H.addCard("favorite", "Auto Fav / Unfav by Mutated", "favorite unfavorite mutasi mutation shiny variant", true, function(body)
                mutSelector = UI.selector(body, H.MutationOptions, "FavMutationIndex", function(opt)
                        State.Status = "Fav Mutasi: " .. tostring(opt.label)
                end, function(opt)
                        return "Mutasi: " .. tostring(opt.label)
                end)

                mutFavCtrl = UI.toggle(body, "Auto Favorite Mutasi", 25, State.AutoMutFav, function(v)
                        State.AutoMutFav = v
                        if v and State.AutoMutUnfav then
                                State.AutoMutUnfav = false
                                if mutUnfavCtrl then mutUnfavCtrl.SetState(false) end
                        end
                end)

                mutUnfavCtrl = UI.toggle(body, "Auto Unfavorite Mutasi", 50, State.AutoMutUnfav, function(v)
                        State.AutoMutUnfav = v
                        if v and State.AutoMutFav then
                                State.AutoMutFav = false
                                if mutFavCtrl then mutFavCtrl.SetState(false) end
                        end
                end)

                return 74
        end, function(c)
                c.UpdateInner = function()
                        if not (mutFavCtrl and mutUnfavCtrl) then return end
                        if mutSelector and mutSelector.IsOpen() then
                                mutSelector.ListBox.Visible = true
                                mutFavCtrl.Button.Position = UDim2.fromOffset(0, 102)
                                mutUnfavCtrl.Button.Position = UDim2.fromOffset(0, 127)
                                c.Body.Size = UDim2.new(1, -16, 0, 151)
                                c.BodyHeight = 151
                        else
                                if mutSelector then mutSelector.ListBox.Visible = false end
                                mutFavCtrl.Button.Position = UDim2.fromOffset(0, 25)
                                mutUnfavCtrl.Button.Position = UDim2.fromOffset(0, 50)
                                c.Body.Size = UDim2.new(1, -16, 0, 74)
                                c.BodyHeight = 74
                        end
                end
                c.UpdateInner()
        end)

        UI.tabHooks.favorite = function()
                if type(H.buildMutationOptions) == "function" then
                        H.MutationOptions = H.buildMutationOptions()
                        State.FavMutationIndex = math.clamp(State.FavMutationIndex, 1, #H.MutationOptions)
                        if mutSelector and mutSelector.Rebuild then
                                mutSelector.Rebuild(H.MutationOptions)
                        end
                end
        end
end)

pcall(function()
        local R = H.Remotes
        local function priceFmt(e) return string.format("%s (%s)", e.name, H.fmt(e.price)) end
        local function labelFmt(e) return e.label or e.name end

        UI.actionCard(UI.Pages.shop, "Fishing Rods", "Buy Rod", H.ShopRods, "SelectedRodIndex", priceFmt,
                function(e) State.ShopRod = e.name; State.Status = "Buy Rod: " .. e.name end,
                function(chosen) H.buyRodById(chosen.id or chosen.buyArg, chosen.name) end)

        UI.actionCard(UI.Pages.shop, "Baits", "Buy Bait", H.ShopBaits, "SelectedBaitIndex", priceFmt,
                function(e) State.ShopBait = e.name; State.Status = "Buy Bait: " .. e.name end,
                function(chosen)
                        H.tryPurchase(R.BuyBait, "Buy Bait", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
                end)

        local mcCard = UI.actionCard(UI.Pages.shop, "Merchant Stock", "Buy Merchant", H.ShopMerchant, "SelectedMerchantIndex", labelFmt,
                function(e) State.ShopMerchant = e.name; State.Status = "Buy Merchant: " .. e.name end,
                function(chosen)
                        H.tryPurchase(R.BuyMerchant, "Merchant", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
                end)

        UI.actionCard(UI.Pages.shop, "Charms", "Buy Charm", H.ShopCharms, "SelectedCharmIndex", labelFmt,
                function(e) State.ShopCharm = e.name; State.Status = "Buy Charm: " .. e.name end,
                function(chosen)
                        H.tryPurchase(R.BuyCharm, "Buy Charm", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
                end)

        UI.tabHooks.shop = function()
                H.ShopMerchant = H.loadMerchantStock()
                State.SelectedMerchantIndex = math.clamp(State.SelectedMerchantIndex, 1, #H.ShopMerchant)
                State.ShopMerchant = H.ShopMerchant[State.SelectedMerchantIndex].name
                if mcCard and mcCard.Selector then
                        mcCard.Selector.Rebuild(H.ShopMerchant)
                end
        end
end)

pcall(function()
        UI.actionCard(UI.Pages.automation, "Sell All & Rarity Filter", "Sell All Now", H.RarityOptions, "SelectedRarityIndex",
                function(opt) return "Rarity: " .. opt.label end,
                function(opt) State.Status = "Filter: " .. opt.label end,
                function(_, btn)
                        local ok, sold = H.sellNow()
                        if ok and (sold or 0) > 0 then btn.Text = "Sold (" .. tostring(sold) .. ")!"
                        elseif ok then btn.Text = "0 Match"
                        else btn.Text = "Sell Failed" end
                        task.wait(0.8)
                end,
                "sell all rarity", true)

        H.addCard("automation", "Auto Sell (Timer & Count)", "auto sell timer interval count", true, function(body)
                UI.toggle(body, "Auto Sell (Timer)", 0, State.AutoSell, function(v) State.AutoSell = v end)
                UI.input(body, "Interval (s)", State.SellInterval, 25, 1, 3600, false, function(v) State.SellInterval = v end)
                UI.toggle(body, "Auto Sell (Count)", 49, State.AutoSellByCount, function(v)
                        State.AutoSellByCount = v
                        State.Status = v and string.format("Sell Count >= %d: ON", State.SellCountTarget) or "Sell Count: OFF"
                end)
                UI.input(body, "Min Count", State.SellCountTarget, 74, 1, 5000, true, function(v) State.SellCountTarget = v end)
                return 96
        end)
end)

pcall(function()
        UI.actionCard(UI.Pages.teleport, "Teleport Island", "Teleport", H.TeleportLocations, "SelectedTeleportIndex",
                function(loc) return loc.name end,
                function(loc)
                        State.TeleportSpot = loc.name
                        State.Status = "TP Ready: " .. loc.name
                end,
                function(chosen, btn)
                        local ok = H.teleportToLocation(chosen)
                        if ok then
                                btn.Text = "TP OK!"
                        else
                                btn.Text = "TP Fail"
                        end
                        task.wait(0.5)
                end,
                "teleport island spot lokasi cframe", true)

        UI.actionCard(UI.Pages.teleport, "Teleport Event", "Teleport Event", H.TeleportEvents, "SelectedEventIndex",
                function(ev) return ev.name end,
                function(ev)
                        State.EventSpot = ev.name
                        State.Status = "Event Ready: " .. ev.name
                end,
                function(chosen, btn)
                        local ok, isFallback = H.teleportToEvent(chosen)
                        if ok then
                                btn.Text = isFallback and "TP Fallback!" or "TP Live!"
                        else
                                btn.Text = "TP Fail"
                        end
                        task.wait(0.5)
                end,
                "teleport event megalodon dark megalodon hunt lautan", true)
end)

pcall(function()
        H.addCard("support", "Support Features",
                "hide catch notif skip cutscane cutscene legend mitos secret forgotten hide fishing anim show ping fps anti afk fps booster full bright", true,
                function(body)
                        UI.toggle(body, "Hide Catch Notif", 0, State.RemoveObtainedNotif, function(v)
                                H.syncRemoveNotif(v)
                                State.Status = v and "Catch Banner: ON" or "Catch Banner: OFF"
                        end)
                        UI.toggle(body, "Skip Cutscane", 25, State.SkipCutscene, function(v)
                                H.syncSkipCutscene(v)
                                State.Status = v and "Skip Cutscane: ON" or "Skip Cutscane: OFF"
                        end)
                        UI.toggle(body, "Hide Fishing Anim", 50, State.HideFishingAnim, function(v)
                                H.syncHideAnim(v)
                                State.Status = v and "Hide Fishing Anim: ON" or "Hide Fishing Anim: OFF"
                        end)
                        UI.toggle(body, "Show Ping : FPS", 75, State.ShowPingFps, function(v)
                                H.syncPingFps(v)
                                State.Status = v and "Ping/FPS: ON" or "Ping/FPS: OFF"
                        end)
                        UI.toggle(body, "Anti AFK", 100, State.AntiAfk, function(v)
                                State.AntiAfk = v
                                State.Status = v and "Anti AFK: ON" or "Anti AFK: OFF"
                        end)
                        UI.input(body, "AFK Interval (s)", State.AntiAfkInterval, 125, 10, 600, false, function(v) State.AntiAfkInterval = v end)
                        UI.toggle(body, "FPS BOOSTER", 149, State.FpsBooster, function(v)
                                H.syncFpsBooster(v)
                                State.Status = v and "FPS BOOSTER: ON" or "FPS BOOSTER: OFF"
                        end)
                        UI.toggle(body, "Full Bright", 174, State.FullBright, function(v)
                                H.syncFullBright(v)
                                State.Status = v and "Full Bright: ON" or "Full Bright: OFF"
                        end)
                        return 198
                end)
end)

UI.refresh()
UI.selectTab("main")

local function shutdownCurrentRun()
        H.alive = false
        for _, fn in ipairs(H.onShutdown) do pcall(fn) end
        for _, c in ipairs(H.conns) do pcall(function() c:Disconnect() end) end
        table.clear(H.conns)
        pcall(function() if sg then sg:Destroy() end end)
end

for _, tbl in ipairs({ gEnv, _G }) do
        if type(tbl) == "table" then
                tbl.RAMHubShutdown = shutdownCurrentRun
        end
end
