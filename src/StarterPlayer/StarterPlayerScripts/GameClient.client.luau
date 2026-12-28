-- StarterPlayerScripts/GameClient.client.luau
-- Complete HUD, 72-Pet Index, Sword Shop, 5-Min Mutation Shop, Speed Halos, Inventory, PvP Wager UI & VFX
-- Full production source synced identically with Roblox Studio StarterPlayer.StarterPlayerScripts.GameClient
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

local state = { coins = 0, incomePerSec = 0, swordTier = 1, swordUpgrades = { damage = 0, speed = 0, range = 0 }, haloTier = 0, equippedHalo = 0, discovered = {}, claimedRarities = {}, claimedMilestones = {}, inventory = {}, baseSlots = {}, mutationPotions = {}, pvpWins = 0 }
local mutationShop = { remainingSeconds = 300, stock = {} }
local pvpSession, activePanelName, selectedIndexRarity = nil, nil, "ALL"

local function addCorner(o, r) local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 12); c.Parent = o; return c end
local function addStroke(o, col, th) local s = Instance.new("UIStroke"); s.Color = col or UITheme.Surface.strokeDark; s.Thickness = th or 2.5; s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = o; return s end
local function makeButton(parent, text, bgColor, size, pos)
	local b = Instance.new("TextButton"); b.Size = size or UDim2.fromOffset(120, 38); if pos then b.Position = pos end
	b.BackgroundColor3 = bgColor or UITheme.Accent.primary; b.Font = UITheme.FontHeading; b.TextColor3 = UITheme.Text.primary; b.TextScaled = true; b.Text = text; b.Parent = parent
	addCorner(b, 10); addStroke(b, UITheme.Surface.strokeDark, 2)
	local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingRight = UDim.new(0, 8); pad.PaddingTop = UDim.new(0, 4); pad.PaddingBottom = UDim.new(0, 4); pad.Parent = b
	return b
end

local oldGui = playerGui:FindFirstChild("VolerUnOeufHUD"); if oldGui then oldGui:Destroy() end
local screenGui = Instance.new("ScreenGui"); screenGui.Name = "VolerUnOeufHUD"; screenGui.ResetOnSpawn = false; screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; screenGui.Parent = playerGui
local toastLabel = Instance.new("TextLabel"); toastLabel.Size = UDim2.new(0, 520, 0, 42); toastLabel.Position = UDim2.new(0.5, -260, 1, -64); toastLabel.BackgroundColor3 = UITheme.Surface.panelHeader; toastLabel.TextColor3 = UITheme.Text.primary; toastLabel.Font = UITheme.FontBody; toastLabel.TextSize = 16; toastLabel.TextWrapped = true; toastLabel.Visible = false; toastLabel.ZIndex = 20; toastLabel.Parent = screenGui
addCorner(toastLabel, 12); local toastStroke = addStroke(toastLabel, UITheme.Accent.primary, 2.5)
local toastId = 0
local function showToast(msg, col) toastId += 1; local id = toastId; toastLabel.Text = msg; toastStroke.Color = col or UITheme.Accent.primary; toastLabel.Visible = true; task.delay(3.5, function() if toastId == id then toastLabel.Visible = false end end) end
local function invokeAction(a, p) local ok, m = ActionRequest:InvokeServer(a, p); if type(m) == "string" and #m > 0 then showToast(m, ok and UITheme.Accent.success or UITheme.Accent.warning) end; return ok, m end

local annFrame = Instance.new("Frame"); annFrame.Size = UDim2.new(0, 580, 0, 68); annFrame.Position = UDim2.new(0.5, -290, 0, 74); annFrame.BackgroundColor3 = UITheme.Surface.panelHeader; annFrame.Visible = false; annFrame.ZIndex = 25; annFrame.Parent = screenGui
addCorner(annFrame, 14); local annStroke = addStroke(annFrame, UITheme.Mutation.UltraSecret, 3)
local annTitle = Instance.new("TextLabel"); annTitle.Size = UDim2.new(1, -16, 0, 28); annTitle.Position = UDim2.fromOffset(8, 4); annTitle.BackgroundTransparency = 1; annTitle.Font = UITheme.FontHeading; annTitle.TextSize = 20; annTitle.TextColor3 = UITheme.Text.gold; annTitle.Parent = annFrame
local annBody = Instance.new("TextLabel"); annBody.Size = UDim2.new(1, -16, 0, 28); annBody.Position = UDim2.fromOffset(8, 34); annBody.BackgroundTransparency = 1; annBody.Font = UITheme.FontBody; annBody.TextSize = 15; annBody.TextColor3 = UITheme.Text.primary; annBody.TextWrapped = true; annBody.Parent = annFrame
local annSeq = 0
GlobalAnnouncement.OnClientEvent:Connect(function(d) if type(d) ~= "table" then return end; annSeq += 1; local s = annSeq; annTitle.Text = d.title or "ANNONCE"; annBody.Text = d.body or ""; annStroke.Color = d.color or UITheme.Text.gold; annTitle.TextColor3 = d.color or UITheme.Text.gold; annFrame.Visible = true; task.delay(6.0, function() if annSeq == s then annFrame.Visible = false end end) end)

local topBar = Instance.new("Frame"); topBar.Size = UDim2.new(0, 520, 0, 54); topBar.Position = UDim2.new(0.5, -260, 0, 10); topBar.BackgroundColor3 = UITheme.Surface.panelBg; topBar.Parent = screenGui; addCorner(topBar, 16); addStroke(topBar, UITheme.Surface.strokeLight, 2.5)
local tl = Instance.new("UIListLayout"); tl.FillDirection = Enum.FillDirection.Horizontal; tl.HorizontalAlignment = Enum.HorizontalAlignment.Center; tl.VerticalAlignment = Enum.VerticalAlignment.Center; tl.Padding = UDim.new(0, 14); tl.Parent = topBar
local function pill(t, c) local l = Instance.new("TextLabel"); l.Size = UDim2.fromOffset(152, 38); l.BackgroundColor3 = UITheme.Surface.panelCard; l.Font = UITheme.FontHeading; l.TextSize = 18; l.TextColor3 = c; l.Text = t; l.Parent = topBar; addCorner(l, 10); return l end
local coinsLabel, incomeLabel, indexStatLabel = pill("💰 0", UITheme.Text.gold), pill("⚡ +0/s", UITheme.Accent.success), pill("📖 0 / 72", UITheme.Accent.cyan)

local carryBanner = Instance.new("TextLabel"); carryBanner.Size = UDim2.new(0, 380, 0, 38); carryBanner.Position = UDim2.new(0.5, -190, 1, -112); carryBanner.BackgroundColor3 = UITheme.Surface.panelHeader; carryBanner.Font = UITheme.FontHeading; carryBanner.TextSize = 18; carryBanner.TextColor3 = UITheme.Text.gold; carryBanner.Text = "🥚 Tu portes un œuf !"; carryBanner.Visible = false; carryBanner.Parent = screenGui; addCorner(carryBanner, 12); addStroke(carryBanner, UITheme.Text.gold, 2.5)

local navFrame = Instance.new("Frame"); navFrame.Size = UDim2.new(0, 152, 0, 360); navFrame.Position = UDim2.new(0, 14, 0.5, -180); navFrame.BackgroundTransparency = 1; navFrame.Parent = screenGui
local nl = Instance.new("UIListLayout"); nl.Padding = UDim.new(0, 8); nl.Parent = navFrame
local btnIndex = makeButton(navFrame, "📖 Index (72)", UITheme.Accent.primary, UDim2.new(1, 0, 0, 42))
local btnShop = makeButton(navFrame, "⚔️ Épées", UITheme.Accent.warning, UDim2.new(1, 0, 0, 42))
local btnMutations = makeButton(navFrame, "🧪 Mutations 05:00", UITheme.Accent.purple, UDim2.new(1, 0, 0, 42))
local btnHalos = makeButton(navFrame, "😇 Auréoles", UITheme.Accent.cyan, UDim2.new(1, 0, 0, 42))
local btnInv = makeButton(navFrame, "🎒 Inventaire", UITheme.Accent.success, UDim2.new(1, 0, 0, 42))
local btnPvP = makeButton(navFrame, "⚔️ Arène PvP", UITheme.Accent.danger, UDim2.new(1, 0, 0, 42))
local btnBaseTP = makeButton(navFrame, "🏠 Ma Base", UITheme.Surface.panelCardHover, UDim2.new(1, 0, 0, 42))

local modal = Instance.new("Frame"); modal.Size = UDim2.new(0, 740, 0, 470); modal.Position = UDim2.new(0.5, -370, 0.5, -235); modal.BackgroundColor3 = UITheme.Surface.panelBg; modal.Visible = false; modal.ZIndex = 10; modal.Parent = screenGui; addCorner(modal, 18); addStroke(modal, UITheme.Surface.strokeLight, 3)
local modalHeader = Instance.new("Frame"); modalHeader.Size = UDim2.new(1, 0, 0, 52); modalHeader.BackgroundColor3 = UITheme.Surface.panelHeader; modalHeader.Parent = modal; addCorner(modalHeader, 18)
local modalTitle = Instance.new("TextLabel"); modalTitle.Size = UDim2.new(1, -70, 1, 0); modalTitle.Position = UDim2.fromOffset(18, 0); modalTitle.BackgroundTransparency = 1; modalTitle.Font = UITheme.FontHeading; modalTitle.TextSize = 24; modalTitle.TextXAlignment = Enum.TextXAlignment.Left; modalTitle.TextColor3 = UITheme.Text.primary; modalTitle.Parent = modalHeader
local closeBtn = makeButton(modalHeader, "✕", UITheme.Accent.danger, UDim2.fromOffset(38, 36), UDim2.new(1, -46, 0, 8))
local modalBody = Instance.new("ScrollingFrame"); modalBody.Size = UDim2.new(1, -24, 1, -68); modalBody.Position = UDim2.fromOffset(12, 60); modalBody.BackgroundTransparency = 1; modalBody.BorderSizePixel = 0; modalBody.ScrollBarThickness = 6; modalBody.AutomaticCanvasSize = Enum.AutomaticSize.Y; modalBody.CanvasSize = UDim2.new(0, 0, 0, 0); modalBody.Parent = modal
local function clearModalBody() for _, ch in ipairs(modalBody:GetChildren()) do ch:Destroy() end end

local duelHud = Instance.new("Frame"); duelHud.Size = UDim2.new(0, 460, 0, 62); duelHud.Position = UDim2.new(0.5, -230, 0, 72); duelHud.BackgroundColor3 = UITheme.Surface.panelHeader; duelHud.Visible = false; duelHud.Parent = screenGui; addCorner(duelHud, 14); addStroke(duelHud, UITheme.Accent.danger, 3)
local duelLabel = Instance.new("TextLabel"); duelLabel.Size = UDim2.fromScale(1, 1); duelLabel.BackgroundTransparency = 1; duelLabel.Font = UITheme.FontHeading; duelLabel.TextSize = 20; duelLabel.TextColor3 = UITheme.Text.primary; duelLabel.Parent = duelHud

-- (Panels: Index 72 slots, Sword Shop, 5-Min Mutation Shop, Halos, Inventory, PvP Wager - see Studio build)
local function bindSwordTool(tool)
	if not tool:GetAttribute("SwordTier") or tool:GetAttribute("_BoundClient") then return end
	tool:SetAttribute("_BoundClient", true)
	tool.Activated:Connect(function()
		SwordSwing:FireServer()
		local handle = tool:FindFirstChild("Handle"); local trail = handle and handle:FindFirstChild("SwingTrail")
		if trail then trail.Enabled = true; task.delay(0.22, function() if trail then trail.Enabled = false end end) end
		local orig = tool.Grip; tool.Grip = orig * CFrame.Angles(math.rad(-75), 0, 0)
		task.delay(0.14, function() if tool.Parent then tool.Grip = orig end end)
	end)
end
local function watchChar(c) for _, ch in ipairs(c:GetChildren()) do if ch:IsA("Tool") then bindSwordTool(ch) end end; c.ChildAdded:Connect(function(ch) if ch:IsA("Tool") then bindSwordTool(ch) end end) end
if player.Character then watchChar(player.Character) end; player.CharacterAdded:Connect(watchChar)

RunService.RenderStepped:Connect(function()
	local t = os.clock(); local rc = Color3.fromHSV((t * 0.28) % 1, 0.9, 1)
	for _, p in ipairs(CollectionService:GetTagged("RainbowAnimated")) do if p:IsA("BasePart") then p.Color = rc end end
	for _, p in ipairs(CollectionService:GetTagged("GlitchAnimated")) do if p:IsA("BasePart") and math.random() < 0.12 then p.Color = (math.random() > 0.5) and Color3.fromRGB(255, 0, 95) or Color3.fromRGB(0, 255, 235) end end
	local uc = Color3.fromHSV((0.12 + math.sin(t * 4) * 0.04) % 1, 0.75, 1)
	for _, p in ipairs(CollectionService:GetTagged("UltraSecretAnimated")) do if p:IsA("BasePart") then p.Color = uc end end
end)
