local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("RAMHubFishItUI") then
	pcall(function()
		PlayerGui.RAMHubFishItUI:Destroy()
	end)
end

local function trimText(s)
	return string.gsub(tostring(s or ""), "^%s*(.-)%s*$", "%1")
end

local function formatCoins(num)
	local n = tonumber(num) or 0
	if n >= 1000000 then
		local v = n / 1000000
		return (v % 1 == 0) and string.format("%dM", v) or string.format("%.2fM", v):gsub("%.?0+M$", "M")
	elseif n >= 1000 then
		local v = n / 1000
		return (v % 1 == 0) and string.format("%dK", v) or string.format("%.2fK", v):gsub("%.?0+K$", "K")
	end
	return tostring(math.floor(n))
end

local ShopRods = {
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

local ShopBaits = {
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

local ShopCharms = {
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

local RarityOptions = {
	{ tier = nil, label = "All Rarity" },
	{ tier = 1, label = "T1: Common" },
	{ tier = 2, label = "T2: Uncommon" },
	{ tier = 3, label = "T3: Rare" },
	{ tier = 4, label = "T4: Epic" },
	{ tier = 5, label = "T5: Legendary" },
	{ tier = 6, label = "T6: Mythic" },
	{ tier = 7, label = "T7: SECRET" },
}

local MerchantCatalogMap = {
	["fluorescent rod"] = { id = 1, price = 685000 },
	["hazmat rod"] = { id = 2, price = 1380000 },
	["singularity bait"] = { id = 3, price = 8200000 },
	["royal bait"] = { id = 4, price = 425000 },
	["luck totem"] = { id = 5, price = 650000 },
	["mystery crate"] = { id = 6, price = 0 },
	["shiny totem"] = { id = 7, price = 400000 },
	["mutation totem"] = { id = 8, price = 800000 },
}

local MerchantFallbackCatalog = {
	{ name = "Fluorescent Rod", buyArg = 1, label = "Fluorescent Rod - 685K" },
	{ name = "Hazmat Rod", buyArg = 2, label = "Hazmat Rod - 1.38M" },
	{ name = "Singularity Bait", buyArg = 3, label = "Singularity Bait - 8.2M" },
	{ name = "Royal Bait", buyArg = 4, label = "Royal Bait - 425K" },
	{ name = "Luck Totem", buyArg = 5, label = "Luck Totem - 650K" },
	{ name = "Shiny Totem", buyArg = 7, label = "Shiny Totem - 400K" },
	{ name = "Mutation Totem", buyArg = 8, label = "Mutation Totem - 800K" },
}

local function loadMerchantStock()
	local entries = {}
	pcall(function()
		local seen = {}
		local mcRoot = PlayerGui:FindFirstChild("Merchant")
		if mcRoot then
			local itemsHolder = mcRoot:FindFirstChild("Items", true)
			local scrollFrame = itemsHolder and itemsHolder:FindFirstChildOfClass("ScrollingFrame")
			if scrollFrame then
				for _, card in ipairs(scrollFrame:GetChildren()) do
					if card:IsA("GuiObject") and card.Visible and card.Name ~= "Mysterious Crate" then
						local nameLbl = card:FindFirstChild("ItemName", true)
						local priceLbl = card:FindFirstChild("Price", true)
						local ownedObj = card:FindFirstChild("Owned", true)
						local itemName = nameLbl and trimText(nameLbl.Text) or ""
						local priceText = priceLbl and trimText(priceLbl.Text) or ""
						local isOwned = (ownedObj and ownedObj:IsA("GuiObject") and ownedObj.Visible) or false

						if itemName ~= "" and itemName ~= "Item Name" and itemName ~= "Mystery" then
							local key = string.lower(itemName)
							if not seen[key] then
								seen[key] = true
								local meta = MerchantCatalogMap[key]
								if priceText == "" and meta and meta.price > 0 then
									priceText = formatCoins(meta.price)
								end
								if priceText == "" then
									priceText = "?"
								end
								local suffix = isOwned and " [Owned]" or ""
								table.insert(entries, {
									name = itemName,
									buyArg = (meta and meta.id) or itemName,
									label = string.format("%s - %s%s", itemName, priceText, suffix),
								})
							end
						end
					end
				end
			end
		end
	end)

	if #entries == 0 then
		return MerchantFallbackCatalog
	end

	return entries
end

local ShopMerchant = loadMerchantStock()

local ItemMetaById = {}
local itemMetaByIdBuilt = false

local function ensureItemMetaById()
	if itemMetaByIdBuilt then return end
	itemMetaByIdBuilt = true
	pcall(function()
		local itemsFolder = ReplicatedStorage:FindFirstChild("Items")
		if not itemsFolder then return end
		for _, m in ipairs(itemsFolder:GetDescendants()) do
			if m:IsA("ModuleScript") then
				local ok, modData = pcall(require, m)
				if ok and type(modData) == "table" and type(modData.Data) == "table" then
					local itemId = tonumber(modData.Data.Id)
					if itemId then
						ItemMetaById[itemId] = {
							name = trimText(modData.Data.Name or m.Name),
							tier = tonumber(modData.Data.Tier),
							id = itemId,
							tradeLocked = modData.TradeLocked == true,
						}
					end
				end
			end
		end
	end)
end

local function getPlayerProfileData()
	local ctrlFolder = ReplicatedStorage:FindFirstChild("Controllers")
	local invCtrlMod = ctrlFolder and ctrlFolder:FindFirstChild("InventoryController")
	if invCtrlMod and invCtrlMod:IsA("ModuleScript") and type(debug) == "table" and type(debug.getupvalues) == "function" then
		local ok, ic = pcall(require, invCtrlMod)
		if ok and type(ic) == "table" then
			for _, fnName in ipairs({ "Start", "Init" }) do
				local fn = ic[fnName]
				if type(fn) == "function" then
					local okUpv, upvs = pcall(debug.getupvalues, fn)
					if okUpv and type(upvs) == "table" then
						for _, upv in pairs(upvs) do
							if type(upv) == "table" and type(upv.Data) == "table" and type(upv.Data.Inventory) == "table" then
								return upv.Data
							end
						end
					end
				end
			end
		end
	end
	return nil
end

local State = {
	AutoFish = false,
	FastReel = false,
	StablePerfection = false,
	FastCastDelay = 0.05,
	FastCatchDelay = 0.12,
	AutoSell = false,
	AutoSellByCount = false,
	SellCountTarget = 50,
	SelectedRarityIndex = 1,
	CastDelay = 0.25,
	CatchDelay = 2.6,
	LoopDelay = 0.03,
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
	AntiAfk = false,
	AntiAfkInterval = 45,
	SelectedRodIndex = 1,
	ShopRod = ShopRods[1].name,
	SelectedBaitIndex = 1,
	ShopBait = ShopBaits[1].name,
	SelectedMerchantIndex = 1,
	ShopMerchant = ShopMerchant[1].name,
	SelectedCharmIndex = 1,
	ShopCharm = ShopCharms[1].name,
}

-- =========================================================
-- PALET BIRU GELAP (Lynx Card Style)
-- =========================================================
local BG_WINDOW     = Color3.fromRGB(13, 18, 28)
local BG_SIDEBAR    = Color3.fromRGB(17, 24, 38)
local BG_CARD       = Color3.fromRGB(24, 33, 51)
local BG_INPUT      = Color3.fromRGB(14, 20, 32)
local ACCENT_BLUE   = Color3.fromRGB(59, 130, 246)
local ACCENT_BTN    = Color3.fromRGB(37, 99, 235)
local TEXT_PRIMARY  = Color3.fromRGB(241, 245, 249)
local TEXT_MUTED    = Color3.fromRGB(148, 163, 184)
local BORDER_SUBTLE = Color3.fromRGB(43, 58, 86)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "RAMHubFishItUI"
ScreenGui.DisplayOrder = 1000
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Global
ScreenGui.Parent = PlayerGui

local ICON_ASSET_ID = 82229065321568
local ICON_IMAGE = ICON_ASSET_ID > 0 and ("rbxassetid://" .. tostring(ICON_ASSET_ID)) or ""

local IconBtn = Instance.new("ImageButton")
IconBtn.Name = "RAMHUBIconToggle"
IconBtn.Size = UDim2.fromOffset(38, 38)
IconBtn.Position = UDim2.fromOffset(16, 220)
IconBtn.BackgroundColor3 = BG_SIDEBAR
IconBtn.BorderSizePixel = 0
IconBtn.Image = ICON_IMAGE
IconBtn.ScaleType = Enum.ScaleType.Crop
IconBtn.Active = true
IconBtn.Visible = true
IconBtn.ZIndex = 10000
IconBtn.Parent = ScreenGui
Instance.new("UICorner", IconBtn).CornerRadius = UDim.new(0, 9)

local iconStroke = Instance.new("UIStroke")
iconStroke.Color = ACCENT_BLUE
iconStroke.Thickness = 1.5
iconStroke.Parent = IconBtn

local iconFallbackLbl = Instance.new("TextLabel")
iconFallbackLbl.Size = UDim2.fromScale(1, 1)
iconFallbackLbl.BackgroundTransparency = 1
iconFallbackLbl.Text = "RAM\nHUB"
iconFallbackLbl.TextColor3 = TEXT_PRIMARY
iconFallbackLbl.Font = Enum.Font.GothamBold
iconFallbackLbl.TextSize = 8
iconFallbackLbl.Visible = (ICON_IMAGE == "")
iconFallbackLbl.ZIndex = 10001
iconFallbackLbl.Parent = IconBtn

local activeConnections = {}
local function trackConn(conn)
	if conn then
		table.insert(activeConnections, conn)
	end
	return conn
end

local Remotes = {}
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
					local candidate = children[j]
					if candidate and (candidate:IsA("RemoteEvent") or candidate:IsA("RemoteFunction")) then
						return candidate
					end
				end
				if obj:IsA("RemoteEvent") or obj:IsA("RemoteFunction") then
					return obj
				end
			end
		end
		return nil
	end

	Remotes = {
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
	}
end)

local recentServerCatchSignal = false
local fishingSessionId = 0
local needsSessionReset = false

pcall(function()
	local function markCaught()
		recentServerCatchSignal = true
	end
	if Remotes.FishCaught and Remotes.FishCaught:IsA("RemoteEvent") then
		trackConn(Remotes.FishCaught.OnClientEvent:Connect(markCaught))
	end
	if Remotes.ObtainedNotif and Remotes.ObtainedNotif:IsA("RemoteEvent") then
		trackConn(Remotes.ObtainedNotif.OnClientEvent:Connect(markCaught))
	end
end)

local function pulseAntiAfk()
	pcall(function()
		local cam = workspace.CurrentCamera
		if not cam or cam.CameraType == Enum.CameraType.Scriptable then
			return
		end

		local startPos = cam.CFrame.Position
		local startLook = cam.CFrame.LookVector
		local baseCFrame = CFrame.lookAt(startPos, startPos + startLook)
		local swingAngle = math.rad(1.5)

		cam.CFrame = baseCFrame * CFrame.Angles(0, -swingAngle, 0)
		task.wait(0.09)

		cam.CFrame = baseCFrame * CFrame.Angles(0, swingAngle, 0)
		task.wait(0.09)

		local restorePos = cam.CFrame.Position
		cam.CFrame = CFrame.lookAt(restorePos, restorePos + startLook)
	end)
end

local function getCastParams()
	local castPower = State.StablePerfection and State.PerfectPower or State.GoodPower
	return State.Angle, castPower
end

local function clampNum(val, minVal, maxVal, fallback, decimals)
	local n = tonumber(val)
	if not n then return fallback end
	local scale = 10 ^ (decimals or 2)
	return math.clamp(math.floor(n * scale + 0.5) / scale, minVal, maxVal)
end

local function waitSession(duration, flagKey, sessionId)
	if duration <= 0 then
		return State[flagKey] and (fishingSessionId == sessionId)
	end
	local deadline = os.clock() + duration
	while State[flagKey] and (fishingSessionId == sessionId) and os.clock() < deadline do
		task.wait()
	end
	return State[flagKey] and (fishingSessionId == sessionId)
end

local function hasCharacterReady()
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	return char ~= nil and hum ~= nil and hum.Health > 0 and hrp ~= nil
end

local function resetServerFishingState()
	if not Remotes.Cancel then return end
	pcall(function()
		if Remotes.Cancel:IsA("RemoteFunction") then
			Remotes.Cancel:InvokeServer()
		elseif Remotes.Cancel:IsA("RemoteEvent") then
			Remotes.Cancel:FireServer()
		end
	end)
end

local scriptAlive = true
local isSellingBusy = false

local function collectSellableUuids(targetTier)
	local profileData = getPlayerProfileData()
	local itemsList = profileData and profileData.Inventory and profileData.Inventory.Items
	if type(itemsList) ~= "table" then
		return nil
	end

	ensureItemMetaById()

	local equippedSet = {}
	for _, fieldKey in ipairs({ "EquippedId", "EquippedSkinUUID", "EquippedBaitUUID", "EquippedPetUUID" }) do
		local val = profileData[fieldKey]
		if type(val) == "string" and val ~= "" then
			equippedSet[val] = true
		end
	end

	local targets = {}
	for _, entry in pairs(itemsList) do
		if type(entry) == "table" then
			local uuid = tostring(entry.UUID or "")
			local itemId = tonumber(entry.Id)
			local isFav = entry.Favorited == true
			if uuid ~= "" and itemId and (not isFav) and (not equippedSet[uuid]) then
				local meta = ItemMetaById[itemId]
				if meta and (not meta.tradeLocked) then
					if targetTier == nil or meta.tier == targetTier then
						table.insert(targets, uuid)
					end
				end
			end
		end
	end

	return targets
end

local function sellBySelectedRarity(targetTier, rarityLabel)
	if not Remotes.SellItem or not Remotes.SellItem:IsA("RemoteFunction") then
		State.Status = "SellItem missing!"
		return false, 0
	end

	local targets = collectSellableUuids(targetTier)
	if not targets then
		State.Status = "Inventory.Items missing!"
		return false, 0
	end

	local totalTargets = #targets
	if totalTargets == 0 then
		State.Status = string.format("0 match (%s)", rarityLabel)
		return true, 0
	end

	local soldCount = 0
	local completedCount = 0

	for _, uuid in ipairs(targets) do
		if not scriptAlive then break end
		task.spawn(function()
			local okCall, retVal = pcall(function()
				return Remotes.SellItem:InvokeServer(uuid)
			end)
			if okCall and retVal ~= false then
				soldCount = soldCount + 1
			end
			completedCount = completedCount + 1
		end)
	end

	local deadline = os.clock() + 0.45
	while scriptAlive and completedCount < totalTargets and os.clock() < deadline do
		task.wait(0.02)
	end

	local finalCount = (soldCount > 0) and soldCount or completedCount
	State.Status = string.format("Sold %d (%s)", finalCount, rarityLabel)
	return true, finalCount
end

local function sellInstantNow()
	if isSellingBusy then
		return false, 0
	end
	isSellingBusy = true

	local ok, sold = pcall(function()
		local opt = RarityOptions[State.SelectedRarityIndex] or RarityOptions[1]
		if opt and opt.tier ~= nil then
			return sellBySelectedRarity(opt.tier, opt.label)
		end

		if not Remotes.SellAll or not Remotes.SellAll:IsA("RemoteFunction") then
			State.Status = "SellAll missing!"
			return false, 0
		end
		local okCall = pcall(function()
			return Remotes.SellAll:InvokeServer()
		end)
		if okCall then
			State.Status = "Sold All!"
		else
			State.Status = "Sell Error"
		end
		return okCall, 0
	end)

	isSellingBusy = false
	if not ok then
		return false, 0
	end
	return true, sold or 0
end

local function buyRodById(rodId, displayNameHint)
	local remote = Remotes.BuyRod
	if not remote then
		State.Status = "Buy Rod remote missing!"
		return false
	end
	local numId = tonumber(rodId)
	if not numId then
		State.Status = "Buy Rod: ID tidak valid!"
		return false
	end
	local showName = trimText(displayNameHint)
	if showName == "" then showName = tostring(numId) end

	local ok, result = pcall(function()
		if remote:IsA("RemoteFunction") then
			return remote:InvokeServer(numId)
		elseif remote:IsA("RemoteEvent") then
			remote:FireServer(numId)
			return true
		end
		return false
	end)

	if ok and result == true then
		State.Status = string.format("Buy Rod: %s (#%d) -> true", showName, numId)
		return true
	elseif ok then
		State.Status = string.format("Buy Rod: %s (#%d) -> %s", showName, numId, tostring(result))
		return false
	end

	State.Status = string.format("Buy Rod: %s (#%d) err", showName, numId)
	return false
end

local function tryPurchaseRemote(remote, label, rawValue, displayNameHint, extraSlot)
	if not remote then
		State.Status = label .. " remote missing!"
		return false
	end
	local val = trimText(rawValue)
	if val == "" then
		State.Status = label .. ": pilih item dulu!"
		return false
	end

	local showName = trimText(displayNameHint)
	if showName == "" then showName = val end

	local asNum = tonumber(val)
	local candidates = {
		{ val },
		{ { Item = val } },
		{ { Name = val } },
		{ { Id = val } },
		{ { Identifier = val } },
	}
	if showName ~= val then
		table.insert(candidates, { showName })
	end
	if extraSlot and tonumber(extraSlot) then
		table.insert(candidates, { tonumber(extraSlot) })
	end
	if asNum then
		table.insert(candidates, 1, { asNum })
		table.insert(candidates, 2, { { Id = asNum } })
		table.insert(candidates, 3, { { ItemId = asNum } })
	end

	for _, args in ipairs(candidates) do
		local ok, result = pcall(function()
			if remote:IsA("RemoteFunction") then
				return remote:InvokeServer(table.unpack(args))
			elseif remote:IsA("RemoteEvent") then
				remote:FireServer(table.unpack(args))
				return true
			end
			return false
		end)
		if ok and result ~= false then
			State.Status = string.format("%s: %s OK", label, showName)
			return true
		end
	end

	State.Status = string.format("%s: %s (check arg)", label, showName)
	return false
end

local rebuildLiveShopDropdowns

local function scanShopGuiDefaults()
	ShopMerchant = loadMerchantStock()
	State.SelectedMerchantIndex = math.clamp(State.SelectedMerchantIndex, 1, #ShopMerchant)
	State.ShopMerchant = (ShopMerchant[State.SelectedMerchantIndex] and ShopMerchant[State.SelectedMerchantIndex].name) or State.ShopMerchant
end

local function triggerFastReelPulse(sessionId)
	if not (Remotes.Minigame and Remotes.Catch) then
		State.Status = "Remote missing!"
		return
	end
	if not hasCharacterReady() then
		State.Status = "Waiting character..."
		return
	end

	local isPerfect = State.StablePerfection
	local fCast = math.max(0.001, tonumber(State.FastCastDelay) or 0.05)
	local fCatch = math.max(0.001, tonumber(State.FastCatchDelay) or 0.12)
	local castAngle, castPower = getCastParams()

	if Remotes.CastPulseRE and Remotes.CastPulseRE:IsA("RemoteEvent") then
		pcall(function() Remotes.CastPulseRE:FireServer(1) end)
	end
	if Remotes.Charge and Remotes.Charge:IsA("RemoteFunction") then
		pcall(function() Remotes.Charge:InvokeServer() end)
	end

	if not waitSession(fCast, "FastReel", sessionId) then return end

	local okCast, castResult = false, nil
	if Remotes.Minigame:IsA("RemoteFunction") then
		okCast, castResult = pcall(function()
			return Remotes.Minigame:InvokeServer(castAngle, castPower, workspace:GetServerTimeNow())
		end)
	elseif Remotes.Minigame:IsA("RemoteEvent") then
		okCast = pcall(function()
			Remotes.Minigame:FireServer(castAngle, castPower, workspace:GetServerTimeNow())
		end)
	end

	if not okCast or castResult == false then
		State.Status = "Cast skipped"
		if isPerfect then resetServerFishingState() end
		return
	end

	if not waitSession(fCatch, "FastReel", sessionId) then return end

	recentServerCatchSignal = false
	pcall(function() Remotes.Catch:FireServer() end)

	local confirmWindow = isPerfect and 0.18 or 0.08
	local confirmDeadline = os.clock() + confirmWindow
	while State.FastReel and (fishingSessionId == sessionId) and not recentServerCatchSignal and os.clock() < confirmDeadline do
		task.wait()
	end

	if recentServerCatchSignal then
		State.CaughtCount = State.CaughtCount + 1
		State.Status = isPerfect and string.format("Perfect Caught! (%.3fs)", fCatch) or string.format("Good Caught! (%.3fs)", fCatch)
	else
		State.Status = isPerfect and string.format("Perfect Reel (%.3fs)", fCatch) or string.format("Good Reel (%.3fs)", fCatch)
	end
end

local function doSingleFishCycle(sessionId)
	if not (Remotes.Minigame and Remotes.Catch) then
		State.Status = "Remote missing!"
		return
	end
	if not hasCharacterReady() then
		State.Status = "Waiting character..."
		return
	end

	local isPerfect = State.StablePerfection
	local cDelay = math.max(isPerfect and 0.06 or 0.04, tonumber(State.CastDelay) or 0.25)
	local kDelay = math.max(isPerfect and 0.20 or 0.10, tonumber(State.CatchDelay) or 2.60)
	local castAngle, castPower = getCastParams()

	State.Status = string.format("Casting (%.2fs)...", cDelay)
	if Remotes.CastPulseRE and Remotes.CastPulseRE:IsA("RemoteEvent") then
		pcall(function() Remotes.CastPulseRE:FireServer(1) end)
	end
	if Remotes.Charge and Remotes.Charge:IsA("RemoteFunction") then
		pcall(function() Remotes.Charge:InvokeServer() end)
	end

	if cDelay > 0 then
		if not waitSession(cDelay, "AutoFish", sessionId) then return end
	end

	local castResult = nil
	local okCast = false
	if Remotes.Minigame:IsA("RemoteFunction") then
		okCast, castResult = pcall(function()
			return Remotes.Minigame:InvokeServer(castAngle, castPower, workspace:GetServerTimeNow())
		end)
	elseif Remotes.Minigame:IsA("RemoteEvent") then
		okCast = pcall(function()
			Remotes.Minigame:FireServer(castAngle, castPower, workspace:GetServerTimeNow())
		end)
	end

	if not okCast or castResult == false then
		State.Status = "Cast failed / skipped"
		if isPerfect then resetServerFishingState() end
		return
	end

	State.Status = string.format("Waiting bite (%.2fs)...", kDelay)
	if kDelay > 0 then
		if not waitSession(kDelay, "AutoFish", sessionId) then return end
	end

	State.Status = "Catching..."
	recentServerCatchSignal = false

	pcall(function()
		if Remotes.Catch:IsA("RemoteEvent") then
			Remotes.Catch:FireServer()
		elseif Remotes.Catch:IsA("RemoteFunction") then
			Remotes.Catch:InvokeServer()
		end
	end)

	local maxCheck = isPerfect and 0.40 or 0.25
	local checkElapsed = 0
	while State.AutoFish and (fishingSessionId == sessionId) and not recentServerCatchSignal and checkElapsed < maxCheck do
		checkElapsed = checkElapsed + task.wait(0.05)
	end

	if recentServerCatchSignal then
		State.CaughtCount = State.CaughtCount + 1
		State.Status = isPerfect and "Perfect Caught!" or "Good Caught!"
	else
		State.Status = isPerfect and string.format("Perfect Fish (%.2fs)", kDelay) or string.format("Good Fish (%.2fs)", kDelay)
	end
end

local wasAnyFishingActive = false

task.spawn(function()
	while scriptAlive do
		if State.AutoFish then
			wasAnyFishingActive = true
			local sid = fishingSessionId
			if needsSessionReset then
				needsSessionReset = false
				resetServerFishingState()
				task.wait(0.03)
			end
			if State.AutoFish and sid == fishingSessionId then
				doSingleFishCycle(sid)
				local minTalon = State.StablePerfection and 0.03 or 0.02
				local talonWait = math.max(minTalon, tonumber(State.LoopDelay) or 0.00)
				if talonWait > 0 then
					waitSession(talonWait, "AutoFish", sid)
				else
					task.wait()
				end
			end
		elseif State.FastReel then
			wasAnyFishingActive = true
			local sid = fishingSessionId
			if needsSessionReset then
				needsSessionReset = false
				resetServerFishingState()
				task.wait(0.03)
			end
			if State.FastReel and sid == fishingSessionId then
				triggerFastReelPulse(sid)
				local talonWait = math.max(0.001, tonumber(State.LoopDelay) or 0.03)
				waitSession(talonWait, "FastReel", sid)
			end
		else
			if wasAnyFishingActive then
				wasAnyFishingActive = false
				resetServerFishingState()
			end
			State.Status = "Idle"
			task.wait(0.05)
		end
	end
end)

task.spawn(function()
	while scriptAlive do
		local targetInterval = math.max(1, tonumber(State.SellInterval) or 25)
		local elapsed = 0
		while scriptAlive and elapsed < targetInterval do
			targetInterval = math.max(1, tonumber(State.SellInterval) or 25)
			elapsed = elapsed + task.wait(0.25)
		end
		if scriptAlive and State.AutoSell then
			State.Status = "Auto Selling..."
			sellInstantNow()
		end
	end
end)

task.spawn(function()
	while scriptAlive do
		task.wait(0.8)
		if scriptAlive and State.AutoSellByCount and not isSellingBusy then
			local targetCount = math.max(1, math.floor(tonumber(State.SellCountTarget) or 50))
			local opt = RarityOptions[State.SelectedRarityIndex] or RarityOptions[1]
			local targets = collectSellableUuids(opt and opt.tier or nil)
			if targets and #targets >= targetCount then
				State.Status = string.format("Count %d/%d -> Selling...", #targets, targetCount)
				sellInstantNow()
				task.wait(1.0)
			end
		end
	end
end)

task.spawn(function()
	while scriptAlive do
		local interval = math.max(10, tonumber(State.AntiAfkInterval) or 45)
		local elapsed = 0
		while scriptAlive and elapsed < interval do
			interval = math.max(10, tonumber(State.AntiAfkInterval) or 45)
			elapsed = elapsed + task.wait(0.5)
		end
		if scriptAlive and State.AntiAfk then
			pulseAntiAfk()
		end
	end
end)

-- =========================================================
-- WINDOW UTAMA (Biru Gelap + Accordion Card)
-- =========================================================
local NORMAL_SIZE = UDim2.fromOffset(440, 268)

local MainFrame = Instance.new("Frame")
MainFrame.Size = NORMAL_SIZE
MainFrame.Position = UDim2.fromScale(0.14, 0.14)
MainFrame.BackgroundColor3 = BG_WINDOW
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ClipsDescendants = true
MainFrame.Visible = State.IsOpen
MainFrame.ZIndex = 10002
MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = BORDER_SUBTLE
mainStroke.Thickness = 1.2
mainStroke.Parent = MainFrame

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 34)
TopBar.Position = UDim2.fromOffset(0, 0)
TopBar.BackgroundColor3 = BG_SIDEBAR
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 10003
TopBar.Parent = MainFrame
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 10)

local TitleBar = Instance.new("TextLabel")
TitleBar.Size = UDim2.new(1, -135, 1, 0)
TitleBar.Position = UDim2.fromOffset(12, 0)
TitleBar.BackgroundTransparency = 1
TitleBar.Active = true
TitleBar.Text = "RAM Hub   •   Fish It"
TitleBar.TextColor3 = TEXT_PRIMARY
TitleBar.Font = Enum.Font.GothamBold
TitleBar.TextSize = 11
TitleBar.TextXAlignment = Enum.TextXAlignment.Left
TitleBar.ZIndex = 10004
TitleBar.Parent = TopBar

local StatusBadge = Instance.new("TextLabel")
StatusBadge.Size = UDim2.new(0, 102, 0, 20)
StatusBadge.Position = UDim2.new(1, -132, 0.5, -10)
StatusBadge.BackgroundColor3 = BG_INPUT
StatusBadge.Text = "Idle • 0"
StatusBadge.TextColor3 = ACCENT_BLUE
StatusBadge.Font = Enum.Font.Code
StatusBadge.TextSize = 8.5
StatusBadge.TextTruncate = Enum.TextTruncate.AtEnd
StatusBadge.ZIndex = 10004
StatusBadge.Parent = TopBar
Instance.new("UICorner", StatusBadge).CornerRadius = UDim.new(0, 6)

local HideBtn = Instance.new("TextButton")
HideBtn.Name = "HideToIconBtn"
HideBtn.Size = UDim2.fromOffset(22, 20)
HideBtn.Position = UDim2.new(1, -26, 0.5, -10)
HideBtn.BackgroundColor3 = BG_CARD
HideBtn.Text = "-"
HideBtn.TextColor3 = ACCENT_BLUE
HideBtn.Font = Enum.Font.GothamBold
HideBtn.TextSize = 11
HideBtn.ZIndex = 10005
HideBtn.Parent = TopBar
Instance.new("UICorner", HideBtn).CornerRadius = UDim.new(0, 6)

local TopDivider = Instance.new("Frame")
TopDivider.Size = UDim2.new(1, 0, 0, 1)
TopDivider.Position = UDim2.fromOffset(0, 34)
TopDivider.BackgroundColor3 = BORDER_SUBTLE
TopDivider.BorderSizePixel = 0
TopDivider.ZIndex = 10004
TopDivider.Parent = MainFrame

local SIDEBAR_W = 122
local SidebarArea = Instance.new("Frame")
SidebarArea.Size = UDim2.new(0, SIDEBAR_W, 1, -35)
SidebarArea.Position = UDim2.fromOffset(0, 35)
SidebarArea.BackgroundColor3 = BG_SIDEBAR
SidebarArea.BorderSizePixel = 0
SidebarArea.ZIndex = 10003
SidebarArea.Parent = MainFrame

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -14, 0, 22)
SearchBox.Position = UDim2.fromOffset(7, 7)
SearchBox.BackgroundColor3 = BG_INPUT
SearchBox.PlaceholderText = "Search feature..."
SearchBox.PlaceholderColor3 = TEXT_MUTED
SearchBox.Text = ""
SearchBox.TextColor3 = TEXT_PRIMARY
SearchBox.Font = Enum.Font.GothamMedium
SearchBox.TextSize = 8.5
SearchBox.ClearTextOnFocus = false
SearchBox.ZIndex = 10005
SearchBox.Parent = SidebarArea
Instance.new("UICorner", SearchBox).CornerRadius = UDim.new(0, 6)

local searchStroke = Instance.new("UIStroke")
searchStroke.Color = BORDER_SUBTLE
searchStroke.Thickness = 1
searchStroke.Parent = SearchBox

local SidebarNavScroll = Instance.new("ScrollingFrame")
SidebarNavScroll.Size = UDim2.new(1, 0, 1, -34)
SidebarNavScroll.Position = UDim2.fromOffset(0, 34)
SidebarNavScroll.BackgroundTransparency = 1
SidebarNavScroll.BorderSizePixel = 0
SidebarNavScroll.ScrollBarThickness = 2
SidebarNavScroll.ZIndex = 10004
SidebarNavScroll.Parent = SidebarArea

local SideDivider = Instance.new("Frame")
SideDivider.Size = UDim2.new(0, 1, 1, -35)
SideDivider.Position = UDim2.fromOffset(SIDEBAR_W, 35)
SideDivider.BackgroundColor3 = BORDER_SUBTLE
SideDivider.BorderSizePixel = 0
SideDivider.ZIndex = 10004
SideDivider.Parent = MainFrame

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -(SIDEBAR_W + 1), 1, -35)
ContentArea.Position = UDim2.fromOffset(SIDEBAR_W + 1, 35)
ContentArea.BackgroundColor3 = BG_WINDOW
ContentArea.BorderSizePixel = 0
ContentArea.ZIndex = 10003
ContentArea.Parent = MainFrame

local PageHeaderRow = Instance.new("Frame")
PageHeaderRow.Size = UDim2.new(1, -16, 0, 24)
PageHeaderRow.Position = UDim2.fromOffset(8, 6)
PageHeaderRow.BackgroundTransparency = 1
PageHeaderRow.ZIndex = 10004
PageHeaderRow.Parent = ContentArea

local PageAccentBar = Instance.new("Frame")
PageAccentBar.Size = UDim2.fromOffset(3, 14)
PageAccentBar.Position = UDim2.fromOffset(0, 5)
PageAccentBar.BackgroundColor3 = ACCENT_BLUE
PageAccentBar.BorderSizePixel = 0
PageAccentBar.ZIndex = 10005
PageAccentBar.Parent = PageHeaderRow
Instance.new("UICorner", PageAccentBar).CornerRadius = UDim.new(1, 0)

local PageTitleLbl = Instance.new("TextLabel")
PageTitleLbl.Size = UDim2.new(1, -12, 1, 0)
PageTitleLbl.Position = UDim2.fromOffset(10, 0)
PageTitleLbl.BackgroundTransparency = 1
PageTitleLbl.Text = "Main"
PageTitleLbl.TextColor3 = TEXT_PRIMARY
PageTitleLbl.Font = Enum.Font.GothamBold
PageTitleLbl.TextSize = 11
PageTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
PageTitleLbl.ZIndex = 10005
PageTitleLbl.Parent = PageHeaderRow

local RightScroll = Instance.new("ScrollingFrame")
RightScroll.Size = UDim2.new(1, -14, 1, -34)
RightScroll.Position = UDim2.fromOffset(7, 32)
RightScroll.BackgroundTransparency = 1
RightScroll.BorderSizePixel = 0
RightScroll.ScrollBarThickness = 2
RightScroll.CanvasSize = UDim2.fromOffset(0, 260)
RightScroll.ZIndex = 10004
RightScroll.Parent = ContentArea

local Pages = {
	main = Instance.new("Frame"),
	favorite = Instance.new("Frame"),
	shop = Instance.new("Frame"),
	automation = Instance.new("Frame"),
	support = Instance.new("Frame"),
}

for _, p in pairs(Pages) do
	p.Size = UDim2.new(1, -4, 0, 240)
	p.Position = UDim2.fromOffset(0, 0)
	p.BackgroundTransparency = 1
	p.Visible = false
	p.ZIndex = 10005
	p.Parent = RightScroll
end
Pages.main.Visible = true

-- =========================================================
-- ACCORDION CARD & CONTROLS
-- =========================================================
local allCards = {}
local refreshAllPagesLayout

local function createAccordionCard(parent, titleText, searchKeywords, defaultExpanded, buildBodyFn, onCreatedFn)
	local card = {
		Parent = parent,
		Title = titleText,
		Keywords = string.lower(titleText .. " " .. (searchKeywords or "")),
		Expanded = defaultExpanded or false,
		MatchesSearch = true,
		Root = Instance.new("Frame"),
		HeaderBtn = Instance.new("TextButton"),
		ArrowLbl = Instance.new("TextLabel"),
		Body = Instance.new("Frame"),
		UpdateInner = nil,
	}

	card.Root.BackgroundColor3 = BG_CARD
	card.Root.BorderSizePixel = 0
	card.Root.ClipsDescendants = false
	card.Root.Active = true
	card.Root.ZIndex = 10006
	card.Root.Parent = parent
	Instance.new("UICorner", card.Root).CornerRadius = UDim.new(0, 7)

	local cStroke = Instance.new("UIStroke")
	cStroke.Color = BORDER_SUBTLE
	cStroke.Thickness = 1
	cStroke.Parent = card.Root

	card.HeaderBtn.Size = UDim2.new(1, 0, 0, 28)
	card.HeaderBtn.Position = UDim2.fromOffset(0, 0)
	card.HeaderBtn.BackgroundTransparency = 1
	card.HeaderBtn.Text = "   " .. titleText
	card.HeaderBtn.TextColor3 = TEXT_PRIMARY
	card.HeaderBtn.Font = Enum.Font.GothamMedium
	card.HeaderBtn.TextSize = 9.5
	card.HeaderBtn.TextXAlignment = Enum.TextXAlignment.Left
	card.HeaderBtn.Active = true
	card.HeaderBtn.AutoButtonColor = false
	card.HeaderBtn.ZIndex = 10008
	card.HeaderBtn.Parent = card.Root

	card.ArrowLbl.Size = UDim2.fromOffset(22, 28)
	card.ArrowLbl.Position = UDim2.new(1, -24, 0, 0)
	card.ArrowLbl.BackgroundTransparency = 1
	card.ArrowLbl.Text = card.Expanded and "▾" or "▸"
	card.ArrowLbl.TextColor3 = card.Expanded and ACCENT_BLUE or TEXT_MUTED
	card.ArrowLbl.Font = Enum.Font.GothamBold
	card.ArrowLbl.TextSize = 10
	card.ArrowLbl.ZIndex = 10009
	card.ArrowLbl.Parent = card.Root

	card.Body.Size = UDim2.new(1, -16, 0, 20)
	card.Body.Position = UDim2.fromOffset(8, 30)
	card.Body.BackgroundTransparency = 1
	card.Body.Visible = card.Expanded
	card.Body.Active = false
	card.Body.ZIndex = 10008
	card.Body.Parent = card.Root

	local bodyHeight = 0
	if buildBodyFn then
		bodyHeight = buildBodyFn(card.Body, card) or 0
	end
	card.Body.Size = UDim2.new(1, -16, 0, bodyHeight)
	card.BodyHeight = bodyHeight

	card.SetExpanded = function(exp)
		card.Expanded = exp
		card.Body.Visible = exp
		card.ArrowLbl.Text = exp and "▾" or "▸"
		card.ArrowLbl.TextColor3 = exp and ACCENT_BLUE or TEXT_MUTED
		if refreshAllPagesLayout then
			refreshAllPagesLayout()
		end
	end

	trackConn(card.HeaderBtn.MouseButton1Click:Connect(function()
		card.SetExpanded(not card.Expanded)
	end))

	if onCreatedFn then
		onCreatedFn(card)
	end

	table.insert(allCards, card)
	return card
end

local function makeCardToggle(parent, labelText, posY, initialActive, onToggle)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 22)
	btn.Position = UDim2.fromOffset(0, posY)
	btn.BackgroundColor3 = initialActive and ACCENT_BTN or BG_INPUT
	btn.Text = labelText .. (initialActive and "  •  ON" or "  •  OFF")
	btn.TextColor3 = initialActive and Color3.new(1, 1, 1) or TEXT_PRIMARY
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 8.5
	btn.Active = true
	btn.AutoButtonColor = false
	btn.ZIndex = 10020
	btn.Parent = parent
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	local bStroke = Instance.new("UIStroke")
	bStroke.Color = initialActive and ACCENT_BLUE or BORDER_SUBTLE
	bStroke.Thickness = 1
	bStroke.Parent = btn

	local active = initialActive
	local function setVisual(newState)
		active = newState
		btn.Text = labelText .. (active and "  •  ON" or "  •  OFF")
		btn.BackgroundColor3 = active and ACCENT_BTN or BG_INPUT
		btn.TextColor3 = active and Color3.new(1, 1, 1) or TEXT_PRIMARY
		bStroke.Color = active and ACCENT_BLUE or BORDER_SUBTLE
	end

	trackConn(btn.MouseButton1Click:Connect(function()
		setVisual(not active)
		onToggle(active)
	end))

	return { Button = btn, SetState = setVisual }
end

local function makeCardInput(parent, labelText, initialVal, posY, minVal, maxVal, isInteger, onChange, decimals)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 20)
	row.Position = UDim2.fromOffset(0, posY)
	row.BackgroundTransparency = 1
	row.ZIndex = 10010
	row.Parent = parent

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(0.60, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = labelText
	lbl.TextColor3 = TEXT_MUTED
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 8.5
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 10010
	lbl.Parent = row

	local decCount = decimals or 2
	local function fmtVal(n)
		if isInteger then
			return tostring(math.floor(n + 0.5))
		end
		return string.format("%." .. tostring(decCount) .. "f", n)
	end

	local box = Instance.new("TextBox")
	box.Size = UDim2.new(0.38, 0, 1, 0)
	box.Position = UDim2.new(0.62, 0, 0, 0)
	box.BackgroundColor3 = BG_INPUT
	box.Text = fmtVal(initialVal)
	box.TextColor3 = TEXT_PRIMARY
	box.Font = Enum.Font.Code
	box.TextSize = 8.5
	box.ClearTextOnFocus = false
	box.ZIndex = 10012
	box.Parent = row
	Instance.new("UICorner", box).CornerRadius = UDim.new(0, 5)

	local iStroke = Instance.new("UIStroke")
	iStroke.Color = BORDER_SUBTLE
	iStroke.Thickness = 1
	iStroke.Parent = box

	trackConn(box.FocusLost:Connect(function()
		local v = clampNum(box.Text, minVal, maxVal, initialVal, decCount)
		if isInteger then v = math.floor(v + 0.5) end
		box.Text = fmtVal(v)
		onChange(v)
	end))

	return row
end

-- =========================================================
-- KONTEN HALAMAN (Main, Favorite, Shop, Automation, Support)
-- =========================================================
local autoFishCtrl
local fastReelCtrl

local function setFishingMode(modeName, enabled)
	fishingSessionId = fishingSessionId + 1
	needsSessionReset = true
	if modeName == "AutoFish" then
		State.AutoFish = enabled
		if enabled and State.FastReel then
			State.FastReel = false
			if fastReelCtrl then fastReelCtrl.SetState(false) end
		end
	elseif modeName == "FastReel" then
		State.FastReel = enabled
		if enabled and State.AutoFish then
			State.AutoFish = false
			if autoFishCtrl then autoFishCtrl.SetState(false) end
		end
	end
end

createAccordionCard(Pages.main, "Instant Fishing", "auto fish cast catch delay", true, function(body)
	autoFishCtrl = makeCardToggle(body, "Auto Fish", 0, State.AutoFish, function(v)
		setFishingMode("AutoFish", v)
	end)
	makeCardInput(body, "Cast Delay (s)", State.CastDelay, 26, 0.00, 5, false, function(v)
		State.CastDelay = v
	end)
	makeCardInput(body, "Catch Delay (s)", State.CatchDelay, 49, 0.00, 15, false, function(v)
		State.CatchDelay = v
	end)
	return 73
end)

createAccordionCard(Pages.main, "Instant Fast Reel", "fast reel cast catch talon delay", false, function(body)
	fastReelCtrl = makeCardToggle(body, "Fast Reel", 0, State.FastReel, function(v)
		setFishingMode("FastReel", v)
	end)
	makeCardInput(body, "Fast Cast (s)", State.FastCastDelay, 26, 0.001, 5, false, function(v)
		State.FastCastDelay = v
	end, 3)
	makeCardInput(body, "Fast Catch (s)", State.FastCatchDelay, 49, 0.001, 15, false, function(v)
		State.FastCatchDelay = v
	end, 3)
	makeCardInput(body, "Talon Delay (s)", State.LoopDelay, 72, 0.001, 10, false, function(v)
		State.LoopDelay = v
	end, 3)
	return 96
end)

createAccordionCard(Pages.main, "Stable Result Good/Perfection", "mode good perfect", false, function(body)
	makeCardToggle(body, "Mode: Good / Perfect", 0, State.StablePerfection, function(v)
		State.StablePerfection = v
		fishingSessionId = fishingSessionId + 1
		needsSessionReset = true
		State.Status = v and "Mode: PERFECT" or "Mode: GOOD"
	end)
	return 24
end)

createAccordionCard(Pages.favorite, "Favorite Spots & Items", "favorit spot item", true, function(body)
	local note = Instance.new("TextLabel")
	note.Size = UDim2.new(1, 0, 0, 28)
	note.Position = UDim2.fromOffset(0, 0)
	note.BackgroundTransparency = 1
	note.Text = "Siap untuk daftar spot mancing & item favorit berikutnya."
	note.TextColor3 = TEXT_MUTED
	note.Font = Enum.Font.GothamMedium
	note.TextSize = 8.5
	note.TextWrapped = true
	note.TextXAlignment = Enum.TextXAlignment.Left
	note.ZIndex = 10010
	note.Parent = body
	return 30
end)

local function makeSelectorRow(parent, itemsList, indexKey, onSelectCallback, formatFn)
	local currentBtn = Instance.new("TextButton")
	currentBtn.Size = UDim2.new(1, 0, 0, 21)
	currentBtn.Position = UDim2.fromOffset(0, 0)
	currentBtn.BackgroundColor3 = BG_INPUT
	currentBtn.TextColor3 = TEXT_PRIMARY
	currentBtn.Font = Enum.Font.Code
	currentBtn.TextSize = 8
	currentBtn.TextXAlignment = Enum.TextXAlignment.Left
	currentBtn.TextTruncate = Enum.TextTruncate.AtEnd
	currentBtn.Active = true
	currentBtn.AutoButtonColor = false
	currentBtn.ZIndex = 10012
	currentBtn.Parent = parent
	Instance.new("UICorner", currentBtn).CornerRadius = UDim.new(0, 5)

	local listOpen = false
	local listBox = Instance.new("ScrollingFrame")
	listBox.Size = UDim2.new(1, 0, 0, 74)
	listBox.Position = UDim2.fromOffset(0, 24)
	listBox.BackgroundColor3 = BG_INPUT
	listBox.BorderSizePixel = 0
	listBox.ScrollBarThickness = 2
	listBox.Visible = false
	listBox.ZIndex = 10014
	listBox.Parent = parent
	Instance.new("UICorner", listBox).CornerRadius = UDim.new(0, 5)

	local optBtns = {}
	local optConns = {}

	local function refreshText()
		local entry = itemsList[State[indexKey]] or itemsList[1]
		local arrow = listOpen and "▲" or "▼"
		currentBtn.Text = string.format(" %s %s", arrow, entry and formatFn(entry) or "-")
	end

	local function rebuild(newList)
		itemsList = newList
		for _, c in ipairs(optConns) do pcall(function() c:Disconnect() end) end
		table.clear(optConns)
		for _, b in ipairs(optBtns) do b:Destroy() end
		table.clear(optBtns)

		for idx, entry in ipairs(itemsList) do
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, -4, 0, 18)
			b.Position = UDim2.fromOffset(2, 2 + (idx - 1) * 20)
			b.BackgroundColor3 = (idx == State[indexKey]) and ACCENT_BTN or BG_CARD
			b.Text = " " .. formatFn(entry)
			b.TextColor3 = TEXT_PRIMARY
			b.Font = Enum.Font.Code
			b.TextSize = 8
			b.TextXAlignment = Enum.TextXAlignment.Left
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.Active = true
			b.AutoButtonColor = false
			b.ZIndex = 10015
			b.Parent = listBox
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
			table.insert(optBtns, b)

			local conn = b.MouseButton1Click:Connect(function()
				State[indexKey] = idx
				listOpen = false
				listBox.Visible = false
				refreshText()
				if onSelectCallback then onSelectCallback(entry, idx) end
				if refreshAllPagesLayout then refreshAllPagesLayout() end
			end)
			table.insert(optConns, conn)
			trackConn(conn)
		end

		listBox.CanvasSize = UDim2.fromOffset(0, 4 + (#itemsList * 20))
		refreshText()
	end

	rebuild(itemsList)

	trackConn(currentBtn.MouseButton1Click:Connect(function()
		listOpen = not listOpen
		listBox.Visible = listOpen
		refreshText()
		if refreshAllPagesLayout then refreshAllPagesLayout() end
	end))

	return {
		CurrentBtn = currentBtn,
		ListBox = listBox,
		IsOpen = function() return listOpen end,
		SetOpen = function(v) listOpen = v; listBox.Visible = v; refreshText() end,
		Rebuild = rebuild,
		GetSelected = function() return itemsList[State[indexKey]] or itemsList[1] end,
	}
end

local function makeShopActionCard(parent, titleText, actionBtnText, itemsList, indexKey, nameKey, formatFn, onBuyFn)
	local selectorRef
	local buyBtnRef
	local cardRef

	cardRef = createAccordionCard(parent, titleText, actionBtnText .. " " .. titleText, false, function(body, c)
		cardRef = c
		selectorRef = makeSelectorRow(body, itemsList, indexKey, function(entry)
			State[nameKey] = entry.name
			State.Status = string.format("%s: %s", actionBtnText, entry.name)
		end, formatFn)

		local buyBtn = Instance.new("TextButton")
		buyBtn.Size = UDim2.new(1, 0, 0, 21)
		buyBtn.BackgroundColor3 = ACCENT_BTN
		buyBtn.Text = actionBtnText
		buyBtn.TextColor3 = Color3.new(1, 1, 1)
		buyBtn.Font = Enum.Font.GothamBold
		buyBtn.TextSize = 8.5
		buyBtn.Active = true
		buyBtn.AutoButtonColor = false
		buyBtn.ZIndex = 10012
		buyBtn.Parent = body
		Instance.new("UICorner", buyBtn).CornerRadius = UDim.new(0, 5)
		buyBtnRef = buyBtn

		trackConn(buyBtn.MouseButton1Click:Connect(function()
			local chosen = selectorRef.GetSelected()
			if not chosen then return end
			buyBtn.Text = "..."
			onBuyFn(chosen)
			task.wait(0.35)
			buyBtn.Text = actionBtnText
		end))

		return selectorRef.IsOpen() and 124 or 47
	end, function(c)
		c.UpdateInner = function()
			if not (selectorRef and buyBtnRef) then return end
			if selectorRef.IsOpen() then
				selectorRef.ListBox.Visible = true
				buyBtnRef.Position = UDim2.fromOffset(0, 102)
				c.Body.Size = UDim2.new(1, -16, 0, 124)
				c.BodyHeight = 124
			else
				selectorRef.ListBox.Visible = false
				buyBtnRef.Position = UDim2.fromOffset(0, 25)
				c.Body.Size = UDim2.new(1, -16, 0, 47)
				c.BodyHeight = 47
			end
		end
		c.UpdateInner()
	end)

	cardRef.Selector = selectorRef
	return cardRef
end

local rodCard = makeShopActionCard(Pages.shop, "Fishing Rods", "Buy Rod", ShopRods, "SelectedRodIndex", "ShopRod", function(e)
	return string.format("%s (%s)", e.name, formatCoins(e.price))
end, function(chosen)
	buyRodById(chosen.id or chosen.buyArg, chosen.name)
end)

local baitCard = makeShopActionCard(Pages.shop, "Baits", "Buy Bait", ShopBaits, "SelectedBaitIndex", "ShopBait", function(e)
	return string.format("%s (%s)", e.name, formatCoins(e.price))
end, function(chosen)
	tryPurchaseRemote(Remotes.BuyBait, "Buy Bait", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
end)

local mcCard = makeShopActionCard(Pages.shop, "Merchant Stock", "Buy Merchant", ShopMerchant, "SelectedMerchantIndex", "ShopMerchant", function(e)
	return e.label or e.name
end, function(chosen)
	tryPurchaseRemote(Remotes.BuyMerchant, "Merchant", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
end)

local charmCard = makeShopActionCard(Pages.shop, "Charms", "Buy Charm", ShopCharms, "SelectedCharmIndex", "ShopCharm", function(e)
	return e.label or e.name
end, function(chosen)
	tryPurchaseRemote(Remotes.BuyCharm, "Buy Charm", (chosen.buyArg ~= nil) and chosen.buyArg or chosen.name, chosen.name)
end)

rebuildLiveShopDropdowns = function()
	mcCard.Selector.Rebuild(ShopMerchant)
	charmCard.Selector.Rebuild(ShopCharms)
end

createAccordionCard(Pages.automation, "Sell All & Rarity Filter", "sell all rarity", true, function(body, sellCard)
	local rarSel = makeSelectorRow(body, RarityOptions, "SelectedRarityIndex", function(opt)
		State.Status = "Filter: " .. opt.label
	end, function(opt)
		return "Rarity: " .. opt.label
	end)

	local sellNowBtn = Instance.new("TextButton")
	sellNowBtn.Size = UDim2.new(1, 0, 0, 22)
	sellNowBtn.BackgroundColor3 = ACCENT_BTN
	sellNowBtn.Text = "Sell All Now"
	sellNowBtn.TextColor3 = Color3.new(1, 1, 1)
	sellNowBtn.Font = Enum.Font.GothamBold
	sellNowBtn.TextSize = 8.5
	sellNowBtn.Active = true
	sellNowBtn.AutoButtonColor = false
	sellNowBtn.ZIndex = 10012
	sellNowBtn.Parent = body
	Instance.new("UICorner", sellNowBtn).CornerRadius = UDim.new(0, 6)

	trackConn(sellNowBtn.MouseButton1Click:Connect(function()
		local ok, sold = sellInstantNow()
		if ok and (sold or 0) > 0 then
			sellNowBtn.Text = "Sold (" .. tostring(sold) .. ")!"
		elseif ok then
			sellNowBtn.Text = "0 Match"
		else
			sellNowBtn.Text = "Sell Failed"
		end
		task.wait(0.8)
		sellNowBtn.Text = "Sell All Now"
	end))

	if sellCard then
		sellCard.UpdateInner = function()
			if rarSel.IsOpen() then
				rarSel.ListBox.Visible = true
				sellNowBtn.Position = UDim2.fromOffset(0, 102)
				sellCard.Body.Size = UDim2.new(1, -16, 0, 125)
				sellCard.BodyHeight = 125
			else
				rarSel.ListBox.Visible = false
				sellNowBtn.Position = UDim2.fromOffset(0, 25)
				sellCard.Body.Size = UDim2.new(1, -16, 0, 48)
				sellCard.BodyHeight = 48
			end
		end
		sellCard.UpdateInner()
	end

	return 48
end)

createAccordionCard(Pages.automation, "Auto Sell (Timer & Count)", "auto sell timer interval count", true, function(body)
	makeCardToggle(body, "Auto Sell (Timer)", 0, State.AutoSell, function(v)
		State.AutoSell = v
	end)
	makeCardInput(body, "Interval (s)", State.SellInterval, 25, 1, 3600, false, function(v)
		State.SellInterval = v
	end)
	makeCardToggle(body, "Auto Sell (Count)", 49, State.AutoSellByCount, function(v)
		State.AutoSellByCount = v
		State.Status = v and string.format("Sell Count >= %d: ON", State.SellCountTarget) or "Sell Count: OFF"
	end)
	makeCardInput(body, "Min Count", State.SellCountTarget, 74, 1, 5000, true, function(v)
		State.SellCountTarget = v
	end)
	return 96
end)

-- =========================================================
-- SUPPORT: HIDE CATCH NOTIF & SKIP CUTSCENE (AMAN)
-- =========================================================
local savedNotifStates = {}
local savedSkippedGuis = {}
local hookedCutsceneGuis = {}

local function isProtectedGui(inst)
	if not inst then return true end
	if inst.Name == "RAMHubFishItUI"
		or inst.Name == "HUD"
		or inst.Name == "Backpack"
		or inst.Name == "Inventory"
		or inst.Name == "TouchGui"
		or inst.Name == "MirrorTouchGui"
		or inst.Name == "TopbarStandard"
		or inst.Name == "TopbarCentered"
		or inst.Name == "TopbarStandardClipped"
		or inst.Name == "TopbarCenteredClipped"
	then
		return true
	end
	return false
end

local function isRareCatchCutsceneGui(gui)
	if not gui or not gui:IsA("ScreenGui") or isProtectedGui(gui) then
		return false
	end
	local lower = string.lower(gui.Name)
	return lower == "petcaught"
		or string.find(lower, "cutscene", 1, true) ~= nil
		or string.find(lower, "fishcaught", 1, true) ~= nil
		or string.find(lower, "rarefish", 1, true) ~= nil
end

local function skipNewlyOpenedGui(gui)
	if not State.SkipCutscene or not isRareCatchCutsceneGui(gui) then return end
	if gui.Enabled then
		if savedSkippedGuis[gui] == nil then
			savedSkippedGuis[gui] = true
		end
		gui.Enabled = false
	end
end

local function bindRareCutsceneGui(gui)
	if not isRareCatchCutsceneGui(gui) or hookedCutsceneGuis[gui] then return end
	hookedCutsceneGuis[gui] = true
	trackConn(gui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if gui.Enabled then
			skipNewlyOpenedGui(gui)
		end
	end))
end

local function syncSkipCutscene(enabled)
	State.SkipCutscene = enabled
	if enabled then
		for _, g in ipairs(PlayerGui:GetChildren()) do
			bindRareCutsceneGui(g)
		end
	else
		for g, prevVal in pairs(savedSkippedGuis) do
			if g and g.Parent and g:IsA("ScreenGui") and not isProtectedGui(g) then
				g.Enabled = prevVal
			end
		end
		table.clear(savedSkippedGuis)
	end
end

local function hideSmallNotifCompletely()
	local sn = PlayerGui:FindFirstChild("Small Notification")
	if not sn then return end
	if sn:IsA("ScreenGui") then
		if savedNotifStates[sn] == nil then savedNotifStates[sn] = sn.Enabled end
		if sn.Enabled then sn.Enabled = false end
	end
	local displayFrame = sn:FindFirstChild("Display", true)
	if displayFrame and displayFrame:IsA("GuiObject") then
		if savedNotifStates[displayFrame] == nil then savedNotifStates[displayFrame] = displayFrame.Visible end
		if displayFrame.Visible then displayFrame.Visible = false end
	end
end

local function restoreSmallNotifCompletely()
	for inst, prevVal in pairs(savedNotifStates) do
		if inst and inst.Parent then
			pcall(function()
				if inst:IsA("ScreenGui") then inst.Enabled = prevVal
				elseif inst:IsA("GuiObject") then inst.Visible = prevVal end
			end)
		end
	end
	table.clear(savedNotifStates)
end

local function syncRemoveObtainedNotif(enabled)
	State.RemoveObtainedNotif = enabled
	if enabled then hideSmallNotifCompletely() else restoreSmallNotifCompletely() end
end

local function hookSmallNotif()
	local sn = PlayerGui:FindFirstChild("Small Notification")
	if not sn then return end
	if State.RemoveObtainedNotif then hideSmallNotifCompletely() end
	if sn:IsA("ScreenGui") then
		trackConn(sn:GetPropertyChangedSignal("Enabled"):Connect(function()
			if State.RemoveObtainedNotif and sn.Enabled then hideSmallNotifCompletely() end
		end))
	end
end

pcall(hookSmallNotif)
for _, child in ipairs(PlayerGui:GetChildren()) do
	bindRareCutsceneGui(child)
end

trackConn(PlayerGui.ChildAdded:Connect(function(child)
	if child.Name == "Small Notification" then
		hookSmallNotif()
		if State.RemoveObtainedNotif then hideSmallNotifCompletely() end
	end
	bindRareCutsceneGui(child)
	if child:IsA("ScreenGui") and child.Enabled then
		skipNewlyOpenedGui(child)
	end
end))

createAccordionCard(Pages.support, "Support Features", "hide catch notif skip cutscane cutscene legend mitos secret forgotten anti afk", true, function(body)
	makeCardToggle(body, "Hide Catch Notif", 0, State.RemoveObtainedNotif, function(v)
		syncRemoveObtainedNotif(v)
		State.Status = v and "Catch Notif Hidden" or "Catch Notif Restored"
	end)
	makeCardToggle(body, "Skip Cutscane", 25, State.SkipCutscene, function(v)
		syncSkipCutscene(v)
		State.Status = v and "Skip Cutscane: ON" or "Skip Cutscane: OFF"
	end)
	makeCardToggle(body, "Anti AFK", 50, State.AntiAfk, function(v)
		State.AntiAfk = v
		State.Status = v and "Anti AFK: ON" or "Anti AFK: OFF"
	end)
	makeCardInput(body, "AFK Interval (s)", State.AntiAfkInterval, 75, 10, 600, false, function(v)
		State.AntiAfkInterval = v
	end)
	return 98
end)

-- =========================================================
-- LAYOUT & NAVIGATION
-- =========================================================
local navDefs = {
	{ key = "main", label = "Main" },
	{ key = "favorite", label = "Favorite" },
	{ key = "shop", label = "Shop" },
	{ key = "automation", label = "Automation" },
	{ key = "support", label = "Support" },
}

SidebarNavScroll.CanvasSize = UDim2.fromOffset(0, #navDefs * 30 + 6)
local navItems = {}

refreshAllPagesLayout = function()
	local q = string.lower(trimText(State.SearchQuery))
	for _, card in ipairs(allCards) do
		card.MatchesSearch = (q == "") or (string.find(card.Keywords, q, 1, true) ~= nil)
		card.Body.Visible = card.Expanded
		card.Body.Size = UDim2.new(1, -16, 0, card.BodyHeight)
		if card.UpdateInner then
			card.UpdateInner()
		end
	end

	for key, page in pairs(Pages) do
		local y = 0
		for _, card in ipairs(allCards) do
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
		if key == State.ActiveTab then
			RightScroll.CanvasSize = UDim2.fromOffset(0, math.max(120, y + 8))
		end
	end
end

local function selectTab(tabKey)
	State.ActiveTab = tabKey
	for key, page in pairs(Pages) do
		page.Visible = (key == tabKey)
	end
	for key, item in pairs(navItems) do
		local active = (key == tabKey)
		item.Btn.BackgroundColor3 = active and BG_CARD or Color3.fromRGB(0, 0, 0)
		item.Btn.BackgroundTransparency = active and 0 or 1
		item.Btn.TextColor3 = active and TEXT_PRIMARY or TEXT_MUTED
		item.Bar.Visible = active
		if active then
			PageTitleLbl.Text = item.Label
		end
	end
	if tabKey == "shop" then
		scanShopGuiDefaults()
		if rebuildLiveShopDropdowns then rebuildLiveShopDropdowns() end
	end
	refreshAllPagesLayout()
end

for idx, info in ipairs(navDefs) do
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, -8, 0, 26)
	row.Position = UDim2.fromOffset(4, 2 + (idx - 1) * 30)
	row.BackgroundTransparency = 1
	row.ZIndex = 10005
	row.Parent = SidebarNavScroll

	local bar = Instance.new("Frame")
	bar.Size = UDim2.fromOffset(2.5, 14)
	bar.Position = UDim2.fromOffset(2, 6)
	bar.BackgroundColor3 = ACCENT_BLUE
	bar.BorderSizePixel = 0
	bar.Visible = false
	bar.ZIndex = 10007
	bar.Parent = row
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 1, 0)
	btn.Position = UDim2.fromOffset(0, 0)
	btn.BackgroundColor3 = BG_CARD
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Text = "      " .. info.label
	btn.TextColor3 = TEXT_MUTED
	btn.Font = Enum.Font.GothamMedium
	btn.TextSize = 9
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.Active = true
	btn.AutoButtonColor = false
	btn.ZIndex = 10006
	btn.Parent = row
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

	trackConn(btn.MouseButton1Click:Connect(function()
		selectTab(info.key)
	end))

	navItems[info.key] = { Btn = btn, Bar = bar, Label = info.label }
end

trackConn(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	State.SearchQuery = SearchBox.Text
	refreshAllPagesLayout()
end))

selectTab("main")

local function setUIOpen(open)
	State.IsOpen = open
	ScreenGui.Enabled = true
	MainFrame.Visible = open
	IconBtn.Visible = not open
end

trackConn(HideBtn.MouseButton1Click:Connect(function()
	setUIOpen(false)
end))

-- =========================================================
-- DRAG SMOOTH & RINGAN (IconBtn & MainFrame)
-- =========================================================
local iconDragging, iconMoved, iconDragStart, iconStartPos
local dragging, dragMoved, dragStart, startPos

local function isPointerInput(input)
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1
end

local function isMoveInput(input)
	return input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.MouseMovement
end

local function beginIconDrag(input)
	if isPointerInput(input) then
		iconDragging = true
		iconMoved = false
		iconDragStart = input.Position
		iconStartPos = IconBtn.Position
	end
end

local function beginMainDrag(input)
	if isPointerInput(input) then
		dragging = true
		dragMoved = false
		dragStart = input.Position
		startPos = MainFrame.Position
	end
end

trackConn(IconBtn.InputBegan:Connect(beginIconDrag))
trackConn(TopBar.InputBegan:Connect(beginMainDrag))
trackConn(TitleBar.InputBegan:Connect(beginMainDrag))

trackConn(UserInputService.InputChanged:Connect(function(input)
	if not isMoveInput(input) then return end

	if iconDragging and iconDragStart and iconStartPos then
		local delta = input.Position - iconDragStart
		if delta.Magnitude >= 6 then
			iconMoved = true
		end
		if iconMoved then
			IconBtn.Position = UDim2.new(
				iconStartPos.X.Scale,
				iconStartPos.X.Offset + delta.X,
				iconStartPos.Y.Scale,
				iconStartPos.Y.Offset + delta.Y
			)
		end
	elseif dragging and dragStart and startPos then
		local delta = input.Position - dragStart
		if delta.Magnitude >= 4 then
			dragMoved = true
		end
		if dragMoved then
			MainFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end
end))

trackConn(UserInputService.InputEnded:Connect(function(input)
	if not isPointerInput(input) then return end

	if iconDragging then
		local wasMoved = iconMoved
		iconDragging = false
		iconDragStart = nil
		iconStartPos = nil
		if not wasMoved then
			selectTab(State.ActiveTab or "main")
			setUIOpen(true)
		end
	end

	if dragging then
		dragging = false
		dragStart = nil
		startPos = nil
	end
end))

local lastBadgeText = ""
trackConn(RunService.RenderStepped:Connect(function()
	if not ScreenGui.Parent then return end
	local badgeText = string.format("%s • %d", State.Status, State.CaughtCount)
	if badgeText ~= lastBadgeText then
		lastBadgeText = badgeText
		StatusBadge.Text = badgeText
	end
end))

trackConn(ScreenGui.Destroying:Connect(function()
	scriptAlive = false
	syncRemoveObtainedNotif(false)
	syncSkipCutscene(false)
	for _, conn in ipairs(activeConnections) do
		pcall(function() conn:Disconnect() end)
	end
	table.clear(activeConnections)
end))
