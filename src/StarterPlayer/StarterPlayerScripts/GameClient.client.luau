-- StarterPlayerScripts/GameClient.client.luau
-- Planet9 v2 Complete Vibrant Arcade-Cartoon UI + Crit Sword Combat + Dual Mutation Shop + Index 72 + PvP Bet Arena

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CollectionService = game:GetService("CollectionService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local Config = ReplicatedStorage:WaitForChild("Config")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = ReplicatedStorage:WaitForChild("Remotes")

local PetsConfig = require(Config:WaitForChild("PetsConfig"))
local EggsConfig = require(Config:WaitForChild("EggsConfig"))
local RaritiesConfig = require(Config:WaitForChild("RaritiesConfig"))
local MutationsConfig = require(Config:WaitForChild("MutationsConfig"))
local SwordsConfig = require(Config:WaitForChild("SwordsConfig"))
local HalosConfig = require(Config:WaitForChild("HalosConfig"))
local UITheme = require(Config:WaitForChild("UITheme"))
local FormatUtil = require(Shared:WaitForChild("FormatUtil"))

local StateSync = Remotes:WaitForChild("StateSync")
local MutationShopSync = Remotes:WaitForChild("MutationShopSync")
local PvPSync = Remotes:WaitForChild("PvPSync")
local SwordSwing = Remotes:WaitForChild("SwordSwing")
local CombatFX = Remotes:WaitForChild("CombatFX")
local GlobalAnnouncement = Remotes:WaitForChild("GlobalAnnouncement")
local ToastEvent = Remotes:WaitForChild("Toast")
local OpenUIEvent = Remotes:WaitForChild("OpenUI")
local ActionRequest = Remotes:WaitForChild("ActionRequest")

local state = {
	coins = 0,
	incomePerSec = 0,
	swordTier = 1,
	swordUpgrades = { damage = 0, speed = 0, range = 0, crit = 0 },
	haloTier = 0,
	equippedHalo = 0,
	discovered = {},
	claimedRarities = {},
	claimedMilestones = {},
	inventory = {},
	baseSlots = {},
	mutationPotions = {},
	pendingMutation = "",
	pvpWins = 0,
}
local mutationShop = { remainingSeconds = 300, stock = {} }
local pvpSession = nil
local activePanelName = nil
local selectedIndexRarity = "ALL"
local selectedDirectMut = "Gold"

local function addCorner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 12)
	c.Parent = obj
	return c
end

local function addStroke(obj, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or UITheme.Surface.strokeDark
	s.Thickness = thickness or 2.5
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

local function makeButton(parent, text, bgColor, size, pos)
	local btn = Instance.new("TextButton")
	btn.Size = size or UDim2.fromOffset(120, 38)
	if pos then btn.Position = pos end
	btn.BackgroundColor3 = bgColor or UITheme.Accent.primary
	btn.Font = UITheme.FontHeading
	btn.TextColor3 = UITheme.Text.primary
	btn.TextScaled = true
	btn.Text = text
	btn.AutoButtonColor = true
	btn.Parent = parent
	addCorner(btn, 10)
	addStroke(btn, UITheme.Surface.strokeDark, 2)
	local pad = Instance.new("UIPadding")
	pad.PaddingLeft = UDim.new(0, 8)
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingTop = UDim.new(0, 4)
	pad.PaddingBottom = UDim.new(0, 4)
	pad.Parent = btn
	return btn
end

local oldGui = playerGui:FindFirstChild("VolerUnOeufHUD")
if oldGui then oldGui:Destroy() end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "VolerUnOeufHUD"
screenGui.ResetOnSpawn = false
screenGui.IgnoreGuiInset = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = playerGui

local toastLabel = Instance.new("TextLabel")
toastLabel.Size = UDim2.new(0, 540, 0, 44)
toastLabel.Position = UDim2.new(0.5, -270, 1, -64)
toastLabel.BackgroundColor3 = UITheme.Surface.panelHeader
toastLabel.TextColor3 = UITheme.Text.primary
toastLabel.Font = UITheme.FontBody
toastLabel.TextSize = 16
toastLabel.TextWrapped = true
toastLabel.Visible = false
toastLabel.ZIndex = 20
toastLabel.Parent = screenGui
addCorner(toastLabel, 12)
local toastStroke = addStroke(toastLabel, UITheme.Accent.primary, 2.5)

local toastId = 0
local function showToast(msg: string, color: Color3?)
	toastId += 1
	local myId = toastId
	toastLabel.Text = msg
	toastStroke.Color = color or UITheme.Accent.primary
	toastLabel.Visible = true
	task.delay(3.5, function()
		if toastId == myId then
			toastLabel.Visible = false
		end
	end)
end

local function invokeAction(action: string, payload: any)
	local ok, msg = ActionRequest:InvokeServer(action, payload)
	if type(msg) == "string" and #msg > 0 then
		showToast(msg, ok and UITheme.Accent.success or UITheme.Accent.warning)
	end
	return ok, msg
end

local annFrame = Instance.new("Frame")
annFrame.Size = UDim2.new(0, 600, 0, 68)
annFrame.Position = UDim2.new(0.5, -300, 0, 74)
annFrame.BackgroundColor3 = UITheme.Surface.panelHeader
annFrame.Visible = false
annFrame.ZIndex = 25
annFrame.Parent = screenGui
addCorner(annFrame, 14)
local annStroke = addStroke(annFrame, UITheme.Mutation.UltraSecret, 3)

local annTitle = Instance.new("TextLabel")
annTitle.Size = UDim2.new(1, -16, 0, 28)
annTitle.Position = UDim2.fromOffset(8, 4)
annTitle.BackgroundTransparency = 1
annTitle.Font = UITheme.FontHeading
annTitle.TextSize = 20
annTitle.TextColor3 = UITheme.Text.gold
annTitle.Parent = annFrame

local annBody = Instance.new("TextLabel")
annBody.Size = UDim2.new(1, -16, 0, 28)
annBody.Position = UDim2.fromOffset(8, 34)
annBody.BackgroundTransparency = 1
annBody.Font = UITheme.FontBody
annBody.TextSize = 15
annBody.TextColor3 = UITheme.Text.primary
annBody.TextWrapped = true
annBody.Parent = annFrame

local annSeq = 0
GlobalAnnouncement.OnClientEvent:Connect(function(data)
	if type(data) ~= "table" then return end
	annSeq += 1
	local mySeq = annSeq
	annTitle.Text = data.title or "ANNONCE SERVEUR"
	annBody.Text = data.body or ""
	annStroke.Color = data.color or UITheme.Text.gold
	annTitle.TextColor3 = data.color or UITheme.Text.gold
	annFrame.Visible = true
	task.delay(6.0, function()
		if annSeq == mySeq then
			annFrame.Visible = false
		end
	end)
end)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(0, 540, 0, 54)
topBar.Position = UDim2.new(0.5, -270, 0, 10)
topBar.BackgroundColor3 = UITheme.Surface.panelBg
topBar.Parent = screenGui
addCorner(topBar, 16)
addStroke(topBar, UITheme.Surface.strokeLight, 2.5)

local topLayout = Instance.new("UIListLayout")
topLayout.FillDirection = Enum.FillDirection.Horizontal
topLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
topLayout.VerticalAlignment = Enum.VerticalAlignment.Center
topLayout.Padding = UDim.new(0, 12)
topLayout.Parent = topBar

local function makeStatPill(initialText, color)
	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromOffset(162, 38)
	lbl.BackgroundColor3 = UITheme.Surface.panelCard
	lbl.Font = UITheme.FontHeading
	lbl.TextSize = 18
	lbl.TextColor3 = color
	lbl.Text = initialText
	lbl.Parent = topBar
	addCorner(lbl, 10)
	return lbl
end

local coinsLabel = makeStatPill("💰 0", UITheme.Text.gold)
local incomeLabel = makeStatPill("⚡ +0/s", UITheme.Accent.success)
local indexStatLabel = makeStatPill("📖 0 / 72", UITheme.Accent.cyan)

local carryBanner = Instance.new("TextLabel")
carryBanner.Size = UDim2.new(0, 420, 0, 40)
carryBanner.Position = UDim2.new(0.5, -210, 1, -116)
carryBanner.BackgroundColor3 = UITheme.Surface.panelHeader
carryBanner.Font = UITheme.FontHeading
carryBanner.TextSize = 18
carryBanner.TextColor3 = UITheme.Text.gold
carryBanner.Text = "🥚 Tu portes un œuf ! Ramène-le à ta Base !"
carryBanner.Visible = false
carryBanner.Parent = screenGui
addCorner(carryBanner, 12)
addStroke(carryBanner, UITheme.Text.gold, 2.5)

local pendingBanner = Instance.new("TextLabel")
pendingBanner.Size = UDim2.new(0, 390, 0, 28)
pendingBanner.Position = UDim2.new(0.5, -195, 0, 68)
pendingBanner.BackgroundColor3 = UITheme.Surface.panelHeader
pendingBanner.Font = UITheme.FontHeading
pendingBanner.TextSize = 14
pendingBanner.TextColor3 = UITheme.Accent.purple
pendingBanner.Visible = false
pendingBanner.Parent = screenGui
addCorner(pendingBanner, 10)
local pendingStroke = addStroke(pendingBanner, UITheme.Accent.purple, 2)

local navFrame = Instance.new("Frame")
navFrame.Size = UDim2.new(0, 160, 0, 360)
navFrame.Position = UDim2.new(0, 14, 0.5, -180)
navFrame.BackgroundTransparency = 1
navFrame.Parent = screenGui

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 8)
navLayout.Parent = navFrame

local btnIndex = makeButton(navFrame, "📖 Index (72)", UITheme.Accent.primary, UDim2.new(1, 0, 0, 42))
local btnShop = makeButton(navFrame, "⚔️ Armurerie (7)", UITheme.Accent.orangeAwning or UITheme.Accent.warning, UDim2.new(1, 0, 0, 42))
local btnMutations = makeButton(navFrame, "🧪 Mutations 05:00", UITheme.Accent.purple, UDim2.new(1, 0, 0, 42))
local btnHalos = makeButton(navFrame, "😇 Auréoles", UITheme.Accent.cyan, UDim2.new(1, 0, 0, 42))
local btnInv = makeButton(navFrame, "🎒 Inventaire", UITheme.Accent.success, UDim2.new(1, 0, 0, 42))
local btnPvP = makeButton(navFrame, "🥊 Arène PvP", UITheme.Accent.magenta or UITheme.Accent.danger, UDim2.new(1, 0, 0, 42))
local btnBaseTP = makeButton(navFrame, "🏠 Ma Base", UITheme.Surface.panelCardHover, UDim2.new(1, 0, 0, 42))

local modal = Instance.new("Frame")
modal.Size = UDim2.new(0, 770, 0, 490)
modal.Position = UDim2.new(0.5, -385, 0.5, -245)
modal.BackgroundColor3 = UITheme.Surface.panelBg
modal.Visible = false
modal.ZIndex = 10
modal.Parent = screenGui
addCorner(modal, 18)
addStroke(modal, UITheme.Surface.strokeLight, 3)

local modalHeader = Instance.new("Frame")
modalHeader.Size = UDim2.new(1, 0, 0, 52)
modalHeader.BackgroundColor3 = UITheme.Surface.panelHeader
modalHeader.Parent = modal
addCorner(modalHeader, 18)

local modalTitle = Instance.new("TextLabel")
modalTitle.Size = UDim2.new(1, -70, 1, 0)
modalTitle.Position = UDim2.fromOffset(18, 0)
modalTitle.BackgroundTransparency = 1
modalTitle.Font = UITheme.FontHeading
modalTitle.TextSize = 23
modalTitle.TextXAlignment = Enum.TextXAlignment.Left
modalTitle.TextColor3 = UITheme.Text.primary
modalTitle.Parent = modalHeader

local closeBtn = makeButton(modalHeader, "✕", UITheme.Accent.danger, UDim2.fromOffset(38, 36), UDim2.new(1, -46, 0, 8))

local modalBody = Instance.new("ScrollingFrame")
modalBody.Size = UDim2.new(1, -24, 1, -68)
modalBody.Position = UDim2.fromOffset(12, 60)
modalBody.BackgroundTransparency = 1
modalBody.BorderSizePixel = 0
modalBody.ScrollBarThickness = 6
modalBody.AutomaticCanvasSize = Enum.AutomaticSize.Y
modalBody.CanvasSize = UDim2.new(0, 0, 0, 0)
modalBody.Parent = modal

local function clearModalBody()
	for _, ch in ipairs(modalBody:GetChildren()) do
		ch:Destroy()
	end
end

local duelHud = Instance.new("Frame")
duelHud.Size = UDim2.new(0, 480, 0, 62)
duelHud.Position = UDim2.new(0.5, -240, 0, 72)
duelHud.BackgroundColor3 = UITheme.Surface.panelHeader
duelHud.Visible = false
duelHud.Parent = screenGui
addCorner(duelHud, 14)
addStroke(duelHud, UITheme.Accent.magenta or UITheme.Accent.danger, 3)

local duelLabel = Instance.new("TextLabel")
duelLabel.Size = UDim2.fromScale(1, 1)
duelLabel.BackgroundTransparency = 1
duelLabel.Font = UITheme.FontHeading
duelLabel.TextSize = 20
duelLabel.TextColor3 = UITheme.Text.primary
duelLabel.Parent = duelHud

local renderActivePanel

local function renderIndexPanel()
	clearModalBody()
	modalTitle.Text = "📖 INDEX DES 72 PETS & ŒUFS FÉROCES UNIQUES"

	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 10)
	vList.Parent = modalBody

	local tabBar = Instance.new("Frame")
	tabBar.Size = UDim2.new(1, -8, 0, 38)
	tabBar.BackgroundTransparency = 1
	tabBar.Parent = modalBody
	local tLay = Instance.new("UIListLayout")
	tLay.FillDirection = Enum.FillDirection.Horizontal
	tLay.Padding = UDim.new(0, 5)
	tLay.Parent = tabBar

	local function addTab(id, label, color)
		local b = makeButton(tabBar, label, selectedIndexRarity == id and color or UITheme.Surface.panelCard, UDim2.fromOffset(77, 34))
		b.MouseButton1Click:Connect(function()
			selectedIndexRarity = id
			renderIndexPanel()
		end)
	end
	addTab("ALL", "Tous (72)", UITheme.Accent.primary)
	for _, rId in ipairs(RaritiesConfig.Order) do
		local rInfo = RaritiesConfig.Tiers[rId]
		local found = 0
		for _, pid in ipairs(PetsConfig.Order) do
			if PetsConfig.Pets[pid].rarity == rId and state.discovered[pid] then
				found += 1
			end
		end
		addTab(rId, string.sub(rInfo.label, 1, 5) .. " " .. found .. "/" .. rInfo.count, rInfo.color)
	end

	local rewFrame = Instance.new("Frame")
	rewFrame.Size = UDim2.new(1, -8, 0, 44)
	rewFrame.BackgroundColor3 = UITheme.Surface.panelCard
	rewFrame.Parent = modalBody
	addCorner(rewFrame, 10)
	local rLay = Instance.new("UIListLayout")
	rLay.FillDirection = Enum.FillDirection.Horizontal
	rLay.VerticalAlignment = Enum.VerticalAlignment.Center
	rLay.Padding = UDim.new(0, 6)
	rLay.Parent = rewFrame

	local totalDisc = 0
	for _ in pairs(state.discovered or {}) do totalDisc += 1 end

	for _, m in ipairs(RaritiesConfig.IndexMilestones) do
		local claimed = state.claimedMilestones[tostring(m.count)]
		local canClaim = (totalDisc >= m.count) and not claimed
		local col = claimed and UITheme.Surface.slotLocked or (canClaim and UITheme.Accent.success or UITheme.Surface.panelHeader)
		local txt = claimed and ("✓ " .. m.count) or (m.count .. " → +" .. FormatUtil.Number(m.reward))
		local b = makeButton(rewFrame, txt, col, UDim2.fromOffset(138, 34))
		if canClaim then
			b.MouseButton1Click:Connect(function()
				invokeAction("ClaimMilestoneReward", m.count)
			end)
		end
	end

	if selectedIndexRarity ~= "ALL" then
		local rInfo = RaritiesConfig.Tiers[selectedIndexRarity]
		local found = 0
		for _, pid in ipairs(PetsConfig.Order) do
			if PetsConfig.Pets[pid].rarity == selectedIndexRarity and state.discovered[pid] then
				found += 1
			end
		end
		local claimed = state.claimedRarities[selectedIndexRarity]
		local complete = found >= rInfo.count
		local b = makeButton(
			modalBody,
			claimed and ("✓ Rareté " .. rInfo.label .. " complétée !")
				or string.format("Compléter %s (%d/%d) → Récompense +%s 💰", rInfo.label, found, rInfo.count, FormatUtil.Number(rInfo.completionReward)),
			complete and not claimed and UITheme.Accent.success or UITheme.Surface.panelCard,
			UDim2.new(1, -8, 0, 36)
		)
		if complete and not claimed then
			b.MouseButton1Click:Connect(function()
				invokeAction("ClaimRarityReward", selectedIndexRarity)
			end)
		end
	end

	local gridHost = Instance.new("Frame")
	gridHost.Size = UDim2.new(1, -8, 0, 0)
	gridHost.AutomaticSize = Enum.AutomaticSize.Y
	gridHost.BackgroundTransparency = 1
	gridHost.Parent = modalBody

	local grid = Instance.new("UIGridLayout")
	grid.CellSize = UDim2.fromOffset(140, 120)
	grid.CellPadding = UDim2.fromOffset(8, 8)
	grid.Parent = gridHost

	for _, petId in ipairs(PetsConfig.Order) do
		local pet = PetsConfig.Pets[petId]
		if selectedIndexRarity == "ALL" or pet.rarity == selectedIndexRarity then
			local rInfo = RaritiesConfig.Tiers[pet.rarity]
			local unlocked = state.discovered[petId] == true

			local card = Instance.new("Frame")
			card.BackgroundColor3 = unlocked and UITheme.Surface.panelCard or UITheme.Surface.slotLocked
			card.Parent = gridHost
			addCorner(card, 12)
			addStroke(card, unlocked and rInfo.color or UITheme.Surface.strokeDark, unlocked and 2.5 or 1.5)

			local badge = Instance.new("Frame")
			badge.Size = UDim2.fromOffset(44, 44)
			badge.Position = UDim2.new(0.5, -22, 0, 8)
			badge.BackgroundColor3 = unlocked and pet.color or Color3.fromRGB(14, 16, 26)
			badge.Parent = card
			addCorner(badge, 22)
			local badgeTxt = Instance.new("TextLabel")
			badgeTxt.Size = UDim2.fromScale(1, 1)
			badgeTxt.BackgroundTransparency = 1
			badgeTxt.Font = UITheme.FontHeading
			badgeTxt.TextSize = 18
			badgeTxt.TextColor3 = unlocked and Color3.new(1, 1, 1) or Color3.fromRGB(90, 100, 130)
			badgeTxt.Text = unlocked and ("#" .. pet.index) or "???"
			badgeTxt.Parent = badge

			local nameL = Instance.new("TextLabel")
			nameL.Size = UDim2.new(1, -8, 0, 22)
			nameL.Position = UDim2.fromOffset(4, 56)
			nameL.BackgroundTransparency = 1
			nameL.Font = UITheme.FontHeading
			nameL.TextScaled = true
			nameL.TextColor3 = unlocked and UITheme.Text.primary or UITheme.Text.muted
			nameL.Text = unlocked and pet.name or "???"
			nameL.Parent = card

			local statL = Instance.new("TextLabel")
			statL.Size = UDim2.new(1, -8, 0, 36)
			statL.Position = UDim2.fromOffset(4, 78)
			statL.BackgroundTransparency = 1
			statL.Font = UITheme.FontBody
			statL.TextSize = 11
			statL.TextWrapped = true
			statL.TextColor3 = unlocked and rInfo.color or UITheme.Text.muted
			statL.Text = unlocked
				and string.format("%s (%.2fx)\nHP:%s • +%s/s", rInfo.label, pet.scale, FormatUtil.Number(pet.hp), FormatUtil.Number(pet.incomePerSec))
				or (rInfo.label .. "\nNon découvert")
			statL.Parent = card
		end
	end
end

local function renderSwordShopPanel()
	clearModalBody()
	modalTitle.Text = "⚔️ ARMURERIE & FORGE — 7 PALIERS D'ÉPÉES"
	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 10)
	vList.Parent = modalBody

	local upgTbl = state.swordUpgrades or {}
	local cur = SwordsConfig.GetStats(state.swordTier, upgTbl.damage or 0, upgTbl.speed or 0, upgTbl.range or 0, upgTbl.crit or 0)
	local totalTiers = #SwordsConfig.Tiers

	local summary = Instance.new("Frame")
	summary.Size = UDim2.new(1, -8, 0, 92)
	summary.BackgroundColor3 = UITheme.Surface.panelCard
	summary.Parent = modalBody
	addCorner(summary, 14)
	addStroke(summary, UITheme.Accent.warning, 2.5)

	local sLbl = Instance.new("TextLabel")
	sLbl.Size = UDim2.new(0.62, 0, 1, -12)
	sLbl.Position = UDim2.fromOffset(14, 6)
	sLbl.BackgroundTransparency = 1
	sLbl.Font = UITheme.FontHeading
	sLbl.TextSize = 18
	sLbl.TextWrapped = true
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.TextColor3 = UITheme.Text.primary
	sLbl.Text = string.format(
		"Épée équipée : %s (Palier %d/%d)\n💥 Dégâts : %s  •  ⚡ Cadence : %.2fs\n📏 Portée : %.1f studs  •  🎯 Critique : %d%% (x2.2)",
		cur.name, cur.tier, totalTiers, FormatUtil.Number(cur.damage), cur.cooldown, cur.range, cur.crit or 5
	)
	sLbl.Parent = summary

	local nextSw = SwordsConfig.Tiers[state.swordTier + 1]
	if nextSw then
		local buyNext = makeButton(summary, string.format("Forger : %s\n💰 %s", nextSw.name, FormatUtil.Number(nextSw.cost)), UITheme.Accent.success, UDim2.new(0.34, 0, 0, 64), UDim2.new(0.64, 0, 0, 14))
		buyNext.MouseButton1Click:Connect(function()
			invokeAction("BuyNextSword")
		end)
	else
		local maxL = makeButton(summary, "★ ÉPÉE ULTIME DU NÉANT ★", UITheme.Accent.purple, UDim2.new(0.34, 0, 0, 58), UDim2.new(0.64, 0, 0, 17))
		maxL.Active = false
	end

	local tierStrip = Instance.new("Frame")
	tierStrip.Size = UDim2.new(1, -8, 0, 58)
	tierStrip.BackgroundColor3 = UITheme.Surface.panelHeader
	tierStrip.Parent = modalBody
	addCorner(tierStrip, 12)
	local tsLay = Instance.new("UIListLayout")
	tsLay.FillDirection = Enum.FillDirection.Horizontal
	tsLay.HorizontalAlignment = Enum.HorizontalAlignment.Center
	tsLay.VerticalAlignment = Enum.VerticalAlignment.Center
	tsLay.Padding = UDim.new(0, 6)
	tsLay.Parent = tierStrip

	for _, sw in ipairs(SwordsConfig.Tiers) do
		local isCur = (state.swordTier == sw.tier)
		local unlocked = (state.swordTier >= sw.tier)
		local pill = Instance.new("Frame")
		pill.Size = UDim2.fromOffset(96, 44)
		pill.BackgroundColor3 = isCur and sw.bladeColor or (unlocked and UITheme.Surface.panelCardHover or UITheme.Surface.slotLocked)
		pill.Parent = tierStrip
		addCorner(pill, 8)
		addStroke(pill, isCur and Color3.new(1, 1, 1) or sw.bladeColor, isCur and 2.5 or 1.5)
		local parts = string.split(sw.name, " ")
		local pl = Instance.new("TextLabel")
		pl.Size = UDim2.new(1, -6, 1, -4)
		pl.Position = UDim2.fromOffset(3, 2)
		pl.BackgroundTransparency = 1
		pl.Font = UITheme.FontHeading
		pl.TextScaled = true
		pl.TextColor3 = isCur and UITheme.Surface.strokeDark or (unlocked and UITheme.Text.primary or UITheme.Text.muted)
		pl.Text = string.format("T%d %s\n%s DMG", sw.tier, parts[#parts], FormatUtil.Number(sw.damage))
		pl.Parent = pill
	end

	for _, key in ipairs({ "damage", "speed", "range", "crit" }) do
		local upg = SwordsConfig.Upgrades[key]
		if upg then
			local lvl = upgTbl[key] or 0
			local cost = math.floor(upg.baseCost * (upg.growth ^ lvl))
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 58)
			row.BackgroundColor3 = UITheme.Surface.panelCard
			row.Parent = modalBody
			addCorner(row, 12)
			if key == "crit" then
				addStroke(row, UITheme.Text.crit or UITheme.Accent.danger, 1.8)
			end

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.65, 0, 1, 0)
			lbl.Position = UDim2.fromOffset(14, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = UITheme.FontBody
			lbl.TextSize = 17
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextColor3 = UITheme.Text.primary
			lbl.Text = string.format("%s — Niveau %d / %d", upg.label, lvl, upg.maxLevel)
			lbl.Parent = row

			local btn = makeButton(row, lvl >= upg.maxLevel and "MAX" or ("Améliorer 💰 " .. FormatUtil.Number(cost)), lvl >= upg.maxLevel and UITheme.Surface.slotLocked or UITheme.Accent.primary, UDim2.fromOffset(210, 40), UDim2.new(1, -222, 0, 9))
			if lvl < upg.maxLevel then
				btn.MouseButton1Click:Connect(function()
					invokeAction("UpgradeSword", key)
				end)
			end
		end
	end
end

local function renderMutationShopPanel()
	clearModalBody()
	modalTitle.Text = "🧪 SHOP DE MUTATIONS 3D — Rotation : " .. FormatUtil.Timer(mutationShop.remainingSeconds)
	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 10)
	vList.Parent = modalBody

	if state.pendingMutation and state.pendingMutation ~= "" then
		local pm = MutationsConfig.List[state.pendingMutation]
		local pBox = Instance.new("TextLabel")
		pBox.Size = UDim2.new(1, -8, 0, 38)
		pBox.BackgroundColor3 = UITheme.Surface.panelHeader
		pBox.Font = UITheme.FontHeading
		pBox.TextSize = 16
		pBox.TextColor3 = pm and pm.color or UITheme.Text.gold
		pBox.Text = string.format("✨ POTION ACTIVE : Ton prochain œuf sécurisé sera muté en %s (x%d) !", pm and pm.label or state.pendingMutation, pm and pm.multiplier or 1)
		pBox.Parent = modalBody
		addCorner(pBox, 10)
		addStroke(pBox, pm and pm.color or UITheme.Text.gold, 2)
	end

	local sec1 = Instance.new("TextLabel")
	sec1.Size = UDim2.new(1, -8, 0, 26)
	sec1.BackgroundTransparency = 1
	sec1.Font = UITheme.FontHeading
	sec1.TextSize = 17
	sec1.TextXAlignment = Enum.TextXAlignment.Left
	sec1.TextColor3 = UITheme.Accent.cyan
	sec1.Text = "⏱️ 1. Potions en Rotation (renouvelées toutes les 5:00) :"
	sec1.Parent = modalBody

	for _, offer in ipairs(mutationShop.stock or {}) do
		local m = MutationsConfig.List[offer.id]
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 56)
		row.BackgroundColor3 = UITheme.Surface.panelCard
		row.Parent = modalBody
		addCorner(row, 12)
		addStroke(row, m and m.color or UITheme.Accent.purple, 2)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.62, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = UITheme.FontHeading
		lbl.TextSize = 17
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = m and m.color or UITheme.Text.primary
		lbl.Text = string.format("%s (x%d Revenus)  •  Stock : %d", offer.label, offer.multiplier, offer.remaining)
		lbl.Parent = row

		local buyBtn = makeButton(row, offer.remaining > 0 and ("Acheter 💰 " .. FormatUtil.Number(offer.cost)) or "ÉPUISÉ", offer.remaining > 0 and UITheme.Accent.success or UITheme.Surface.slotLocked, UDim2.fromOffset(210, 38), UDim2.new(1, -222, 0, 9))
		if offer.remaining > 0 then
			buyBtn.MouseButton1Click:Connect(function()
				invokeAction("BuyMutationPotion", offer.id)
			end)
		end
	end

	local sec2 = Instance.new("TextLabel")
	sec2.Size = UDim2.new(1, -8, 0, 28)
	sec2.BackgroundTransparency = 1
	sec2.Font = UITheme.FontHeading
	sec2.TextSize = 17
	sec2.TextXAlignment = Enum.TextXAlignment.Left
	sec2.TextColor3 = UITheme.Text.gold
	sec2.Text = "🧪 2. Utiliser tes Potions (Forcer Prochain Œuf OU Appliquer sur Base) :"
	sec2.Parent = modalBody

	local hasAnyPotion = false
	for mutId, cnt in pairs(state.mutationPotions or {}) do
		if cnt > 0 then
			hasAnyPotion = true
			local m = MutationsConfig.List[mutId]
			local box = Instance.new("Frame")
			box.Size = UDim2.new(1, -8, 0, 56)
			box.BackgroundColor3 = UITheme.Surface.panelHeader
			box.Parent = modalBody
			addCorner(box, 10)
			addStroke(box, m and m.color or UITheme.Accent.purple, 1.5)
			local hl = Instance.new("UIListLayout")
			hl.FillDirection = Enum.FillDirection.Horizontal
			hl.VerticalAlignment = Enum.VerticalAlignment.Center
			hl.Padding = UDim.new(0, 6)
			hl.Parent = box

			local info = Instance.new("TextLabel")
			info.Size = UDim2.fromOffset(145, 44)
			info.BackgroundTransparency = 1
			info.Font = UITheme.FontHeading
			info.TextSize = 14
			info.TextWrapped = true
			info.TextColor3 = m and m.color or UITheme.Text.primary
			info.Text = string.format("%s\n(x%d possédé)", m and m.label or mutId, cnt)
			info.Parent = box

			local forceBtn = makeButton(box, "🥚 Prochain Œuf", UITheme.Accent.cyan, UDim2.fromOffset(122, 36))
			forceBtn.MouseButton1Click:Connect(function()
				invokeAction("SetPendingMutation", mutId)
			end)

			for _, slot in ipairs(state.baseSlots or {}) do
				if slot.state ~= "empty" then
					local b = makeButton(box, "Socle #" .. slot.slotIndex, UITheme.Accent.purple, UDim2.fromOffset(74, 36))
					b.MouseButton1Click:Connect(function()
						invokeAction("ApplyMutation", { slotIndex = slot.slotIndex, mutationId = mutId })
					end)
				end
			end
		end
	end
	if not hasAnyPotion then
		local emptyL = Instance.new("TextLabel")
		emptyL.Size = UDim2.new(1, -8, 0, 24)
		emptyL.BackgroundTransparency = 1
		emptyL.Font = UITheme.FontBody
		emptyL.TextSize = 13
		emptyL.TextColor3 = UITheme.Text.muted
		emptyL.Text = "Achète une potion en rotation ci-dessus pour forcer la mutation du prochain œuf ou muter un socle."
		emptyL.Parent = modalBody
	end

	local sec3 = Instance.new("TextLabel")
	sec3.Size = UDim2.new(1, -8, 0, 28)
	sec3.BackgroundTransparency = 1
	sec3.Font = UITheme.FontHeading
	sec3.TextSize = 17
	sec3.TextXAlignment = Enum.TextXAlignment.Left
	sec3.TextColor3 = UITheme.Accent.magenta or UITheme.Accent.warning
	sec3.Text = "⚡ 3. Stand d'Enchantement Direct (Muter un Pet/Œuf en Coins) :"
	sec3.Parent = modalBody

	local mutPicker = Instance.new("Frame")
	mutPicker.Size = UDim2.new(1, -8, 0, 42)
	mutPicker.BackgroundTransparency = 1
	mutPicker.Parent = modalBody
	local mpLay = Instance.new("UIListLayout")
	mpLay.FillDirection = Enum.FillDirection.Horizontal
	mpLay.Padding = UDim.new(0, 5)
	mpLay.Parent = mutPicker

	for _, mutId in ipairs(MutationsConfig.Order) do
		if mutId ~= "Normal" then
			local m = MutationsConfig.List[mutId]
			local isSel = (selectedDirectMut == mutId)
			local mb = makeButton(mutPicker, string.format("%s\nx%d", mutId, m.multiplier), isSel and m.color or UITheme.Surface.panelCard, UDim2.fromOffset(97, 38))
			if isSel then mb.TextColor3 = UITheme.Surface.strokeDark end
			mb.MouseButton1Click:Connect(function()
				selectedDirectMut = mutId
				renderMutationShopPanel()
			end)
		end
	end

	local selM = MutationsConfig.List[selectedDirectMut] or MutationsConfig.List.Gold
	local directCost = selM.enchantCost or selM.shopCost or 900

	local costHint = Instance.new("TextLabel")
	costHint.Size = UDim2.new(1, -8, 0, 24)
	costHint.BackgroundTransparency = 1
	costHint.Font = UITheme.FontBody
	costHint.TextSize = 14
	costHint.TextXAlignment = Enum.TextXAlignment.Left
	costHint.TextColor3 = selM.color
	costHint.Text = string.format("Enchantement sélectionné : %s (x%d Revenus) — Coût direct : 💰 %s", selM.label, selM.multiplier, FormatUtil.Number(directCost))
	costHint.Parent = modalBody

	local anyTarget = false
	for _, slot in ipairs(state.baseSlots or {}) do
		if slot.state ~= "empty" then
			anyTarget = true
			local pet = PetsConfig.Pets[slot.petId]
			local curM = MutationsConfig.List[slot.mutation or "Normal"]
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 46)
			row.BackgroundColor3 = UITheme.Surface.panelCard
			row.Parent = modalBody
			addCorner(row, 10)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.62, 0, 1, 0)
			lbl.Position = UDim2.fromOffset(12, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = UITheme.FontBody
			lbl.TextSize = 14
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextColor3 = curM.color
			lbl.Text = string.format("🏠 Socle #%d : %s [%s]", slot.slotIndex, pet and pet.name or "?", curM.label)
			lbl.Parent = row

			local eb = makeButton(row, string.format("Enchanter %s 💰 %s", selectedDirectMut, FormatUtil.Number(directCost)), UITheme.Accent.purple, UDim2.fromOffset(230, 34), UDim2.new(1, -240, 0, 6))
			eb.MouseButton1Click:Connect(function()
				invokeAction("DirectEnchantSlot", { slotIndex = slot.slotIndex, mutationId = selectedDirectMut })
			end)
		end
	end

	for _, item in ipairs(state.inventory or {}) do
		if not item.locked then
			anyTarget = true
			local pet = PetsConfig.Pets[item.petId]
			local curM = MutationsConfig.List[item.mutation or "Normal"]
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 46)
			row.BackgroundColor3 = UITheme.Surface.panelCard
			row.Parent = modalBody
			addCorner(row, 10)
			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.62, 0, 1, 0)
			lbl.Position = UDim2.fromOffset(12, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = UITheme.FontBody
			lbl.TextSize = 14
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextColor3 = curM.color
			lbl.Text = string.format("🎒 Inv : %s [%s]", pet and pet.name or item.petId, curM.label)
			lbl.Parent = row

			local eb = makeButton(row, string.format("Enchanter %s 💰 %s", selectedDirectMut, FormatUtil.Number(directCost)), UITheme.Accent.magenta or UITheme.Accent.purple, UDim2.fromOffset(230, 34), UDim2.new(1, -240, 0, 6))
			eb.MouseButton1Click:Connect(function()
				invokeAction("DirectEnchantInventory", { uid = item.uid, mutationId = selectedDirectMut })
			end)
		end
	end

	if not anyTarget then
		local noT = Instance.new("TextLabel")
		noT.Size = UDim2.new(1, -8, 0, 24)
		noT.BackgroundTransparency = 1
		noT.Font = UITheme.FontBody
		noT.TextSize = 13
		noT.TextColor3 = UITheme.Text.muted
		noT.Text = "Capture un œuf dans une zone et ramène-le à ta Base pour pouvoir l'enchanter ici !"
		noT.Parent = modalBody
	end
end

local function renderHalosPanel()
	clearModalBody()
	modalTitle.Text = "😇 AUTEL DES AURÉOLES DE VITESSE (HALO)"
	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 10)
	vList.Parent = modalBody

	for _, hl in ipairs(HalosConfig.Tiers) do
		local owned = (state.haloTier or 0) >= hl.tier
		local equipped = (state.equippedHalo or 0) == hl.tier
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 62)
		row.BackgroundColor3 = UITheme.Surface.panelCard
		row.Parent = modalBody
		addCorner(row, 12)
		addStroke(row, hl.color, equipped and 3 or 1.5)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.64, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(14, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = UITheme.FontHeading
		lbl.TextSize = 18
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = hl.color
		lbl.Text = string.format("Palier %d • %s  (+%d WalkSpeed)", hl.tier, hl.name, hl.walkSpeedBonus)
		lbl.Parent = row

		local btnText = equipped and "✓ ÉQUIPÉE (Retirer)" or (owned and "Équiper" or ("Acheter 💰 " .. FormatUtil.Number(hl.cost)))
		local btnCol = equipped and UITheme.Accent.purple or (owned and UITheme.Accent.primary or UITheme.Accent.success)
		local btn = makeButton(row, btnText, btnCol, UDim2.fromOffset(210, 42), UDim2.new(1, -222, 0, 10))
		btn.MouseButton1Click:Connect(function()
			invokeAction("BuyOrEquipHalo", hl.tier)
		end)
	end
end

local function renderInventoryPanel()
	clearModalBody()
	modalTitle.Text = "🎒 INVENTAIRE & SOCLES DE BASE (" .. #(state.inventory or {}) .. " Pets)"
	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 8)
	vList.Parent = modalBody

	local bHdr = Instance.new("TextLabel")
	bHdr.Size = UDim2.new(1, -8, 0, 26)
	bHdr.BackgroundTransparency = 1
	bHdr.Font = UITheme.FontHeading
	bHdr.TextSize = 17
	bHdr.TextXAlignment = Enum.TextXAlignment.Left
	bHdr.TextColor3 = UITheme.Text.gold
	bHdr.Text = "🏠 Tes 8 Emplacements de Base :"
	bHdr.Parent = modalBody

	for _, slot in ipairs(state.baseSlots or {}) do
		if slot.state ~= "empty" then
			local pet = PetsConfig.Pets[slot.petId]
			local mut = MutationsConfig.List[slot.mutation or "Normal"]
			local row = Instance.new("Frame")
			row.Size = UDim2.new(1, -8, 0, 46)
			row.BackgroundColor3 = UITheme.Surface.panelCard
			row.Parent = modalBody
			addCorner(row, 10)

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.7, 0, 1, 0)
			lbl.Position = UDim2.fromOffset(12, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = UITheme.FontBody
			lbl.TextSize = 15
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextColor3 = mut.color
			lbl.Text = string.format("Socle #%d : %s [%s x%d] (%s)", slot.slotIndex, pet and pet.name or "?", mut.label, mut.multiplier, slot.state == "egg" and "Éclosion..." or "Actif")
			lbl.Parent = row

			if slot.state == "pet" then
				local remBtn = makeButton(row, "Retirer", UITheme.Accent.danger, UDim2.fromOffset(110, 32), UDim2.new(1, -120, 0, 7))
				remBtn.MouseButton1Click:Connect(function()
					invokeAction("ClearBaseSlot", slot.slotIndex)
				end)
			end
		end
	end

	local iHdr = Instance.new("TextLabel")
	iHdr.Size = UDim2.new(1, -8, 0, 26)
	iHdr.BackgroundTransparency = 1
	iHdr.Font = UITheme.FontHeading
	iHdr.TextSize = 17
	iHdr.TextXAlignment = Enum.TextXAlignment.Left
	iHdr.TextColor3 = UITheme.Accent.cyan
	iHdr.Text = "🐾 Pets dans ton Inventaire :"
	iHdr.Parent = modalBody

	for _, item in ipairs(state.inventory or {}) do
		local pet = PetsConfig.Pets[item.petId]
		local mut = MutationsConfig.List[item.mutation or "Normal"]
		local row = Instance.new("Frame")
		row.Size = UDim2.new(1, -8, 0, 50)
		row.BackgroundColor3 = UITheme.Surface.panelCard
		row.Parent = modalBody
		addCorner(row, 10)

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(0.68, 0, 1, 0)
		lbl.Position = UDim2.fromOffset(12, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = UITheme.FontHeading
		lbl.TextSize = 16
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.TextColor3 = mut.color
		lbl.Text = string.format("%s [%s x%d] • +%s/s%s", pet and pet.name or item.petId, mut.label, mut.multiplier, FormatUtil.Number((pet and pet.incomePerSec or 1) * mut.multiplier), item.locked and " 🔒 PvP" or "")
		lbl.Parent = row

		if not item.locked then
			local eqBtn = makeButton(row, "Placer en Base", UITheme.Accent.success, UDim2.fromOffset(145, 34), UDim2.new(1, -155, 0, 8))
			eqBtn.MouseButton1Click:Connect(function()
				invokeAction("EquipPetToBase", item.uid)
			end)
		end
	end
end

local function renderPvPPanel()
	clearModalBody()
	modalTitle.Text = "🥊 ARÈNE PvP — BET YOUR PET! (ANTI-SCAM)"
	local vList = Instance.new("UIListLayout")
	vList.Padding = UDim.new(0, 10)
	vList.Parent = modalBody

	local tpBtn = makeButton(modalBody, "📍 Se téléporter au Ring de Boxe PvP", UITheme.Accent.magenta or UITheme.Accent.danger, UDim2.new(1, -8, 0, 38))
	tpBtn.MouseButton1Click:Connect(function()
		invokeAction("TeleportToPvP")
	end)

	if pvpSession and pvpSession.state == "negotiating" then
		local info = Instance.new("TextLabel")
		info.Size = UDim2.new(1, -8, 0, 74)
		info.BackgroundColor3 = UITheme.Surface.panelCard
		info.Font = UITheme.FontHeading
		info.TextSize = 17
		info.TextWrapped = true
		info.TextColor3 = UITheme.Text.primary
		local b1 = pvpSession.bet1 and (pvpSession.bet1.petName .. " [" .. pvpSession.bet1.mutLabel .. "]") or "Aucun"
		local b2 = pvpSession.bet2 and (pvpSession.bet2.petName .. " [" .. pvpSession.bet2.mutLabel .. "]") or "Aucun"
		info.Text = string.format(
			"%s mise : %s (%s)\nVS\n%s mise : %s (%s)",
			pvpSession.p1Name, b1, pvpSession.ready1 and "PRÊT ✓" or "En attente",
			pvpSession.p2Name, b2, pvpSession.ready2 and "PRÊT ✓" or "En attente"
		)
		info.Parent = modalBody
		addCorner(info, 12)

		local actRow = Instance.new("Frame")
		actRow.Size = UDim2.new(1, -8, 0, 42)
		actRow.BackgroundTransparency = 1
		actRow.Parent = modalBody
		local rBtn = makeButton(actRow, "✓ Confirmer / Prêt", UITheme.Accent.success, UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0, 0))
		rBtn.MouseButton1Click:Connect(function() invokeAction("PvPToggleReady") end)
		local cBtn = makeButton(actRow, "✕ Annuler le Duel", UITheme.Accent.danger, UDim2.new(0.48, 0, 1, 0), UDim2.fromScale(0.52, 0))
		cBtn.MouseButton1Click:Connect(function() invokeAction("PvPCancel") end)

		local pickHdr = Instance.new("TextLabel")
		pickHdr.Size = UDim2.new(1, -8, 0, 26)
		pickHdr.BackgroundTransparency = 1
		pickHdr.Font = UITheme.FontBody
		pickHdr.TextSize = 15
		pickHdr.TextColor3 = UITheme.Text.gold
		pickHdr.Text = "Choisis 1 pet de ton inventaire à miser :"
		pickHdr.Parent = modalBody

		for _, item in ipairs(state.inventory or {}) do
			if not item.locked then
				local pet = PetsConfig.Pets[item.petId]
				local mut = MutationsConfig.List[item.mutation or "Normal"]
				local pb = makeButton(modalBody, string.format("Miser : %s [%s x%d]", pet and pet.name or item.petId, mut.label, mut.multiplier), UITheme.Surface.panelCardHover, UDim2.new(1, -8, 0, 40))
				pb.MouseButton1Click:Connect(function()
					invokeAction("PvPSelectBet", item.uid)
				end)
			end
		end
	else
		local ok, list = ActionRequest:InvokeServer("GetOnlinePlayers")
		if ok and type(list) == "table" and #list > 0 then
			for _, op in ipairs(list) do
				local row = Instance.new("Frame")
				row.Size = UDim2.new(1, -8, 0, 52)
				row.BackgroundColor3 = UITheme.Surface.panelCard
				row.Parent = modalBody
				addCorner(row, 10)
				local l = Instance.new("TextLabel")
				l.Size = UDim2.new(0.65, 0, 1, 0)
				l.Position = UDim2.fromOffset(12, 0)
				l.BackgroundTransparency = 1
				l.Font = UITheme.FontHeading
				l.TextSize = 17
				l.TextXAlignment = Enum.TextXAlignment.Left
				l.TextColor3 = UITheme.Text.primary
				l.Text = string.format("%s (%d pets)", op.name, op.petCount)
				l.Parent = row
				local chBtn = makeButton(row, "Défier (1v1)", UITheme.Accent.danger, UDim2.fromOffset(150, 36), UDim2.new(1, -162, 0, 8))
				chBtn.MouseButton1Click:Connect(function()
					invokeAction("PvPChallenge", op.userId)
				end)
			end
		else
			local empty = Instance.new("TextLabel")
			empty.Size = UDim2.new(1, -8, 0, 60)
			empty.BackgroundTransparency = 1
			empty.Font = UITheme.FontBody
			empty.TextSize = 15
			empty.TextWrapped = true
			empty.TextColor3 = UITheme.Text.secondary
			empty.Text = "Aucun autre joueur connecté dans ce serveur pour un duel 1v1.\n(Teste avec 2 joueurs en Serveur Local dans Roblox Studio pour parier vos pets sur le ring !)"
			empty.Parent = modalBody
		end
	end
end

renderActivePanel = function()
	if not activePanelName then
		modal.Visible = false
		return
	end
	modal.Visible = true
	if activePanelName == "Index" then
		renderIndexPanel()
	elseif activePanelName == "Shop" then
		renderSwordShopPanel()
	elseif activePanelName == "Mutations" then
		renderMutationShopPanel()
	elseif activePanelName == "Halos" then
		renderHalosPanel()
	elseif activePanelName == "Inventory" then
		renderInventoryPanel()
	elseif activePanelName == "PvP" then
		renderPvPPanel()
	end
end

local function togglePanel(name: string)
	if activePanelName == name then
		activePanelName = nil
	else
		activePanelName = name
	end
	renderActivePanel()
end

btnIndex.MouseButton1Click:Connect(function() togglePanel("Index") end)
btnShop.MouseButton1Click:Connect(function() togglePanel("Shop") end)
btnMutations.MouseButton1Click:Connect(function() togglePanel("Mutations") end)
btnHalos.MouseButton1Click:Connect(function() togglePanel("Halos") end)
btnInv.MouseButton1Click:Connect(function() togglePanel("Inventory") end)
btnPvP.MouseButton1Click:Connect(function() togglePanel("PvP") end)
btnBaseTP.MouseButton1Click:Connect(function() invokeAction("TeleportToBase") end)
closeBtn.MouseButton1Click:Connect(function()
	activePanelName = nil
	modal.Visible = false
end)

OpenUIEvent.OnClientEvent:Connect(function(panelName)
	activePanelName = panelName
	renderActivePanel()
end)

ToastEvent.OnClientEvent:Connect(function(msg, col)
	showToast(msg, col)
end)

StateSync.OnClientEvent:Connect(function(newState)
	state = newState
	coinsLabel.Text = "💰 " .. FormatUtil.Number(state.coins)
	incomeLabel.Text = "⚡ +" .. FormatUtil.Number(state.incomePerSec) .. "/s"
	local n = 0
	for _ in pairs(state.discovered or {}) do n += 1 end
	indexStatLabel.Text = string.format("📖 %d / 72", n)

	if state.pendingMutation and state.pendingMutation ~= "" then
		local pm = MutationsConfig.List[state.pendingMutation]
		pendingBanner.Text = string.format("🧪 Prochain Œuf : %s (x%d) Garanti !", pm and pm.label or state.pendingMutation, pm and pm.multiplier or 1)
		pendingBanner.TextColor3 = pm and pm.color or UITheme.Text.gold
		pendingStroke.Color = pm and pm.color or UITheme.Accent.purple
		pendingBanner.Visible = true
	else
		pendingBanner.Visible = false
	end

	if activePanelName then
		renderActivePanel()
	end
end)

MutationShopSync.OnClientEvent:Connect(function(snap)
	mutationShop = snap
	btnMutations.Text = "🧪 Mutations " .. FormatUtil.Timer(snap.remainingSeconds)
	if activePanelName == "Mutations" then
		renderMutationShopPanel()
	end
end)

PvPSync.OnClientEvent:Connect(function(sess)
	pvpSession = sess
	if sess and sess.state == "negotiating" then
		duelHud.Visible = false
		activePanelName = "PvP"
		renderPvPPanel()
	elseif sess and sess.state == "fighting" then
		activePanelName = nil
		modal.Visible = false
		duelHud.Visible = true
		duelLabel.Text = string.format("🥊 %s (%d HP)  VS  %s (%d HP)", sess.p1Name, sess.hp1, sess.p2Name, sess.hp2)
	else
		duelHud.Visible = false
		if activePanelName == "PvP" then
			renderPvPPanel()
		end
	end
end)

player:GetAttributeChangedSignal("CarryingEggId"):Connect(function()
	local eggId = player:GetAttribute("CarryingEggId")
	local mutId = player:GetAttribute("CarryingMutation")
	if eggId and eggId ~= "" then
		local egg = EggsConfig.Eggs[eggId]
		local mut = MutationsConfig.List[mutId or "Normal"]
		carryBanner.Text = string.format("🥚 %s [%s] — Ramène-le à ta Base !", egg and egg.name or eggId, mut and mut.label or "Normal")
		carryBanner.Visible = true
	else
		carryBanner.Visible = false
	end
end)

local function bindSwordTool(tool: Tool)
	if not tool:GetAttribute("SwordTier") then return end
	if tool:GetAttribute("_BoundClient") then return end
	tool:SetAttribute("_BoundClient", true)

	tool.Activated:Connect(function()
		SwordSwing:FireServer()
		local handle = tool:FindFirstChild("Handle")
		local trail = handle and handle:FindFirstChild("SwingTrail")
		if trail then
			trail.Enabled = true
			task.delay(0.22, function()
				if trail then trail.Enabled = false end
			end)
		end
		local orig = tool.Grip
		tool.Grip = orig * CFrame.Angles(math.rad(-75), 0, 0)
		task.delay(0.14, function()
			if tool.Parent then
				tool.Grip = orig
			end
		end)
	end)
end

local function watchCharacter(char: Model)
	for _, ch in ipairs(char:GetChildren()) do
		if ch:IsA("Tool") then bindSwordTool(ch) end
	end
	char.ChildAdded:Connect(function(ch)
		if ch:IsA("Tool") then bindSwordTool(ch) end
	end)
end
if player.Character then watchCharacter(player.Character) end
player.CharacterAdded:Connect(watchCharacter)

CombatFX.OnClientEvent:Connect(function(kind, data)
	if kind == "DamagePopup" and data and data.pos then
		local isCrit = data.isCrit == true
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.Size = Vector3.new(0.2, 0.2, 0.2)
		part.CFrame = CFrame.new(data.pos + Vector3.new(math.random(-1, 1), isCrit and 1.2 or 0.5, math.random(-1, 1)))
		part.Parent = workspace

		local bb = Instance.new("BillboardGui")
		bb.Size = isCrit and UDim2.fromOffset(150, 48) or UDim2.fromOffset(92, 34)
		bb.AlwaysOnTop = true
		bb.Parent = part

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.fromScale(1, 1)
		lbl.BackgroundTransparency = 1
		lbl.Font = UITheme.FontHeading
		lbl.TextScaled = true
		lbl.TextColor3 = isCrit and (UITheme.Text.crit or Color3.fromRGB(255, 70, 70)) or UITheme.Text.gold
		lbl.TextStrokeTransparency = 0
		lbl.TextStrokeColor3 = isCrit and UITheme.Text.gold or Color3.new(0, 0, 0)
		lbl.Text = isCrit and ("💥 CRIT! -" .. FormatUtil.Number(data.amount)) or ("-" .. FormatUtil.Number(data.amount))
		lbl.Parent = bb

		TweenService:Create(part, TweenInfo.new(isCrit and 0.95 or 0.75, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			CFrame = part.CFrame + Vector3.new(0, isCrit and 4.6 or 3.2, 0),
		}):Play()
		task.delay(isCrit and 1.0 or 0.8, function() part:Destroy() end)
	elseif kind == "PetDefeated" and data and data.pos then
		local rInfo = RaritiesConfig.Tiers[data.rarity]
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.Transparency = 1
		part.CFrame = CFrame.new(data.pos)
		part.Parent = workspace
		local pe = Instance.new("ParticleEmitter")
		pe.Color = ColorSequence.new(rInfo and rInfo.color or Color3.new(1, 1, 1), Color3.new(1, 1, 1))
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.9), NumberSequenceKeypoint.new(1, 0) })
		pe.Speed = NumberRange.new(8, 20)
		pe.SpreadAngle = Vector2.new(180, 180)
		pe.Lifetime = NumberRange.new(0.45, 0.85)
		pe.LightEmission = 1
		pe.Parent = part
		pe:Emit(38)
		task.delay(1.15, function() part:Destroy() end)
	end
end)

RunService.RenderStepped:Connect(function()
	local t = os.clock()
	local rainbowCol = Color3.fromHSV((t * 0.28) % 1, 0.9, 1)
	for _, p in ipairs(CollectionService:GetTagged("RainbowAnimated")) do
		if p:IsA("BasePart") then
			p.Color = rainbowCol
		end
	end
	for _, p in ipairs(CollectionService:GetTagged("GlitchAnimated")) do
		if p:IsA("BasePart") and math.random() < 0.12 then
			p.Color = (math.random() > 0.5) and Color3.fromRGB(255, 0, 95) or Color3.fromRGB(0, 255, 235)
		end
	end
	local ultraCol = Color3.fromHSV((0.12 + math.sin(t * 4) * 0.04) % 1, 0.75, 1)
	for _, p in ipairs(CollectionService:GetTagged("UltraSecretAnimated")) do
		if p:IsA("BasePart") then
			p.Color = ultraCol
		end
	end
end)
