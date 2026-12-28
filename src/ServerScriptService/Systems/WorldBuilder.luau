-- ServerScriptService/Systems/WorldBuilder.luau
-- Planet9 Reference-Accurate Physical 3D World:
-- Central Hub Village + Giant Egg Statue + 6 Colored Fenced Bases (Straw Nests & Flags)
-- Physical 3D Mutations Shop (+ Giant Holographic Sky Stopwatch), 3D Sword Armory (+ Anvil & 7-Sword Rack),
-- 3D Halo Altar of Light, Bet-A-Pet PvP Boxing Ring Arena (+ Live VS Boards), & 8 Radial Biomes!

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local ZonesConfig = require(ReplicatedStorage.Config.ZonesConfig)
local SwordsConfig = require(ReplicatedStorage.Config.SwordsConfig)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)

local WorldBuilder = {}

local function part(parent, name, size, cf, color, mat, collide)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cf; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.Anchored = true
	p.CanCollide = if collide ~= nil then collide else true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.Parent = parent
	return p
end

local function addSign(parent, text, subText, accent, offset, studSize)
	local bb = Instance.new("BillboardGui")
	bb.Name = "SignGui"; bb.Size = studSize or UDim2.fromScale(11.5, 3.2)
	bb.StudsOffset = offset or Vector3.new(0, 5.5, 0); bb.MaxDistance = 135; bb.Parent = parent
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(22, 18, 42); bg.BackgroundTransparency = 0.08; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 12)
	local st = Instance.new("UIStroke"); st.Color = accent or Color3.fromRGB(255, 208, 48); st.Thickness = 3; st.Parent = bg
	local t = Instance.new("TextLabel"); t.Name = "Title"; t.Size = UDim2.new(1, -10, 0.56, 0); t.Position = UDim2.fromOffset(5, 3)
	t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne; t.TextScaled = true; t.TextColor3 = accent or Color3.new(1, 1, 1); t.Text = text; t.Parent = bg
	local s = Instance.new("TextLabel"); s.Name = "SubTitle"; s.Size = UDim2.new(1, -10, 0.36, 0); s.Position = UDim2.new(0, 5, 0.58, 0)
	s.BackgroundTransparency = 1; s.Font = Enum.Font.GothamBold; s.TextScaled = true; s.TextColor3 = Color3.fromRGB(240, 244, 255); s.Text = subText or ""; s.Parent = bg
	return bb
end

local function makeStoneArch(parent, name, cf, width, height, title, sub, accent)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local hw = width * 0.5
	part(m, "PillarL", Vector3.new(2.8, height, 2.8), cf * CFrame.new(-hw, height * 0.5, 0), Color3.fromRGB(168, 152, 134), Enum.Material.Cobblestone)
	part(m, "PillarR", Vector3.new(2.8, height, 2.8), cf * CFrame.new(hw, height * 0.5, 0), Color3.fromRGB(168, 152, 134), Enum.Material.Cobblestone)
	local beam = part(m, "ArchTop", Vector3.new(width + 3.6, 2.6, 3.0), cf * CFrame.new(0, height + 1.1, 0), Color3.fromRGB(186, 168, 146), Enum.Material.Cobblestone)
	part(m, "Trim", Vector3.new(width + 3.8, 0.7, 3.2), cf * CFrame.new(0, height + 2.4, 0), accent, Enum.Material.Neon, false)
	addSign(beam, title, sub, accent, Vector3.new(0, 4.4, 0), UDim2.fromScale(17, 4.4))
	return m
end

local function makeFenceLine(parent, p1: Vector3, p2: Vector3, color: Color3)
	local delta = p2 - p1; local len = delta.Magnitude
	local mid = (p1 + p2) * 0.5
	local cf = CFrame.lookAt(mid, p2)
	part(parent, "RailTop", Vector3.new(0.4, 0.4, len), cf * CFrame.new(0, 2.4, 0), color, Enum.Material.WoodPlanks)
	part(parent, "RailLow", Vector3.new(0.4, 0.4, len), cf * CFrame.new(0, 1.2, 0), color, Enum.Material.WoodPlanks)
	local posts = math.max(2, math.floor(len / 5))
	for i = 0, posts do
		local pos = p1:Lerp(p2, i / posts)
		part(parent, "Post", Vector3.new(0.7, 3.2, 0.7), CFrame.new(pos + Vector3.new(0, 1.6, 0)), color, Enum.Material.WoodPlanks)
	end
end

local function makeLowPolyTree(parent, pos, leafCol)
	part(parent, "Trunk", Vector3.new(1.8, 6.0, 1.8), CFrame.new(pos + Vector3.new(0, 3, 0)), Color3.fromRGB(128, 80, 44), Enum.Material.Wood)
	local c1 = part(parent, "Leaf1", Vector3.new(7.0, 5.5, 7.0), CFrame.new(pos + Vector3.new(0, 7.2, 0)), leafCol); c1.Shape = Enum.PartType.Ball
	local c2 = part(parent, "Leaf2", Vector3.new(5.0, 4.2, 5.0), CFrame.new(pos + Vector3.new(1.8, 9.2, -1.0)), leafCol:Lerp(Color3.new(1, 1, 1), 0.12)); c2.Shape = Enum.PartType.Ball
end

local function makeCrystalCluster(parent, pos, col)
	part(parent, "Crys1", Vector3.new(2.8, 12.0, 2.8), CFrame.new(pos + Vector3.new(0, 5.5, 0)) * CFrame.Angles(0.12, 0.4, 0.15), col, Enum.Material.Neon)
	part(parent, "Crys2", Vector3.new(2.0, 7.5, 2.0), CFrame.new(pos + Vector3.new(2.2, 3.5, 1.0)) * CFrame.Angles(-0.25, 0.9, -0.25), col:Lerp(Color3.new(1, 1, 1), 0.2), Enum.Material.Neon)
	part(parent, "Crys3", Vector3.new(1.8, 6.5, 1.8), CFrame.new(pos + Vector3.new(-2.0, 3.0, -1.2)) * CFrame.Angles(0.28, -0.6, 0.22), col, Enum.Material.Neon)
end

local function makeCactus(parent, pos)
	part(parent, "CacMain", Vector3.new(1.6, 7.0, 1.6), CFrame.new(pos + Vector3.new(0, 3.5, 0)), Color3.fromRGB(56, 174, 72))
	part(parent, "CacArmL", Vector3.new(1.2, 3.0, 1.2), CFrame.new(pos + Vector3.new(-1.8, 4.6, 0)), Color3.fromRGB(56, 174, 72))
	part(parent, "CacArmR", Vector3.new(1.2, 2.6, 1.2), CFrame.new(pos + Vector3.new(1.8, 3.8, 0)), Color3.fromRGB(56, 174, 72))
end

local function makeStrawNest(parent, cf, radius)
	local ring = part(parent, "StrawNest", Vector3.new(1.4, radius * 2, radius * 2), cf * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(224, 182, 78), Enum.Material.Grass)
	ring.Shape = Enum.PartType.Cylinder
	local inner = part(parent, "NestHollow", Vector3.new(1.5, radius * 1.35, radius * 1.35), cf * CFrame.new(0, 0.85, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(168, 128, 46), Enum.Material.Grass)
	inner.Shape = Enum.PartType.Cylinder
end

local function buildMutationShop3D(parent, cf)
	local m = Instance.new("Model"); m.Name = "MutationShop3D"; m.Parent = parent
	part(m, "ShopFloor", Vector3.new(26, 1.2, 16), cf * CFrame.new(0, 0.6, 0), Color3.fromRGB(76, 82, 108))
	part(m, "MainBuilding", Vector3.new(22, 11, 10), cf * CFrame.new(0, 6.2, -2.2), Color3.fromRGB(78, 56, 112), Enum.Material.WoodPlanks)
	part(m, "ShopCounter", Vector3.new(18, 3.6, 3.2), cf * CFrame.new(0, 2.6, 3.6), Color3.fromRGB(118, 72, 44), Enum.Material.WoodPlanks)
	for row = 0, 1 do
		part(m, "Shelf_" .. row, Vector3.new(15, 0.5, 1.4), cf * CFrame.new(0, 5.2 + row * 2.4, 2.2), Color3.fromRGB(92, 58, 36), Enum.Material.Wood)
		local pCols = { Color3.fromRGB(255, 215, 0), Color3.fromRGB(72, 219, 251), Color3.fromRGB(0, 255, 136), Color3.fromRGB(168, 85, 247), Color3.fromRGB(255, 71, 87) }
		for fi = 1, 5 do
			local flask = part(m, "Flask", Vector3.new(1.1, 1.4, 1.1), cf * CFrame.new(-6 + (fi - 1) * 3, 6.1 + row * 2.4, 2.2), pCols[fi], Enum.Material.Neon, false)
			flask.Shape = Enum.PartType.Ball
		end
	end
	for i = 0, 9 do
		local col = (i % 2 == 0) and Color3.fromRGB(255, 148, 38) or Color3.fromRGB(248, 248, 252)
		part(m, "Awning_" .. i, Vector3.new(2.15, 0.6, 5.2), cf * CFrame.new(-9.9 + i * 2.2, 9.6, 4.4) * CFrame.Angles(math.rad(-22), 0, 0), col)
	end
	local cauldron = part(m, "Cauldron", Vector3.new(3.6, 3.2, 3.6), cf * CFrame.new(-12.2, 2.2, 4.8), Color3.fromRGB(36, 38, 48), Enum.Material.Metal)
	cauldron.Shape = Enum.PartType.Ball
	local brew = part(m, "CauldronBrew", Vector3.new(2.8, 0.5, 2.8), cf * CFrame.new(-12.2, 3.5, 4.8), Color3.fromRGB(0, 255, 148), Enum.Material.Neon, false)
	local pe = Instance.new("ParticleEmitter"); pe.Color = ColorSequence.new(Color3.fromRGB(0, 255, 148), Color3.fromRGB(168, 85, 247)); pe.Size = NumberSequence.new(0.4, 0); pe.Rate = 18; pe.Speed = NumberRange.new(2, 5); pe.Lifetime = NumberRange.new(0.6, 1.2); pe.Parent = brew

	local showcases = {
		{ name = "GOLD",    col = Color3.fromRGB(255, 215, 0),   x = -9.5 },
		{ name = "DIAMOND", col = Color3.fromRGB(72, 219, 251),  x = -5.0 },
		{ name = "RAINBOW", col = Color3.fromRGB(255, 107, 157), x = 5.0 },
		{ name = "VOID",    col = Color3.fromRGB(148, 52, 238),  x = 9.5 },
	}
	for _, sc in ipairs(showcases) do
		part(m, "Ped_" .. sc.name, Vector3.new(3.2, 2.6, 3.2), cf * CFrame.new(sc.x, 2.0, 7.6), Color3.fromRGB(48, 56, 82))
		part(m, "Trim_" .. sc.name, Vector3.new(3.4, 0.35, 3.4), cf * CFrame.new(sc.x, 3.4, 7.6), sc.col, Enum.Material.Neon, false)
		local orb = part(m, "Potion_" .. sc.name, Vector3.new(2.1, 2.4, 2.1), cf * CFrame.new(sc.x, 5.0, 7.6), sc.col, Enum.Material.Neon, false)
		orb.Shape = Enum.PartType.Ball
		addSign(orb, sc.name, "", sc.col, Vector3.new(0, 2.6, 0), UDim2.fromScale(4.8, 1.5))
	end

	local roofEgg = part(m, "RoofEgg", Vector3.new(4.2, 5.6, 4.2), cf * CFrame.new(0, 14.5, 2.5), Color3.fromRGB(255, 236, 118), Enum.Material.Neon, false)
	roofEgg.Shape = Enum.PartType.Ball
	addSign(roofEgg, "MUTATIONS SHOP", "Potions & Enchantement Direct", Color3.fromRGB(255, 214, 56), Vector3.new(0, 4.2, 0), UDim2.fromScale(15, 3.8))

	local watchCore = part(m, "SkyStopwatchCore", Vector3.new(12, 12, 0.8), cf * CFrame.new(0, 28, -4), Color3.fromRGB(0, 224, 255), Enum.Material.ForceField, false)
	watchCore.Shape = Enum.PartType.Cylinder; watchCore.CFrame = cf * CFrame.new(0, 28, -4) * CFrame.Angles(0, math.rad(90), 0)
	part(m, "WatchTopBtn", Vector3.new(3.2, 1.8, 1.6), cf * CFrame.new(0, 35.0, -4), Color3.fromRGB(0, 236, 255), Enum.Material.Neon, false)
	part(m, "WatchSideBtn", Vector3.new(1.6, 1.8, 1.6), cf * CFrame.new(5.2, 33.2, -4) * CFrame.Angles(0, 0, math.rad(-42)), Color3.fromRGB(0, 236, 255), Enum.Material.Neon, false)
	local timerSign = addSign(watchCore, "ROTATION :", "05:00", Color3.fromRGB(82, 244, 255), Vector3.new(0, 0, 0), UDim2.fromScale(13, 5.2))
	timerSign.Name = "MutationTimerSign"

	local pad = part(m, "MutationShopBooth", Vector3.new(7.5, 0.4, 5.5), cf * CFrame.new(0, 1.3, 8.2), Color3.fromRGB(255, 208, 48), Enum.Material.Neon, false)
	local pr = Instance.new("ProximityPrompt"); pr.Name = "OpenMutationShop"; pr.ActionText = "Ouvrir Shop Mutations"; pr.ObjectText = "Potions & Enchantement (5:00)"; pr.MaxActivationDistance = 15; pr.Parent = pad
	return m, pad
end

local function buildSwordArmory3D(parent, cf)
	local m = Instance.new("Model"); m.Name = "SwordArmory3D"; m.Parent = parent
	part(m, "Floor", Vector3.new(24, 1.2, 15), cf * CFrame.new(0, 0.6, 0), Color3.fromRGB(64, 68, 86))
	part(m, "ForgeWall", Vector3.new(20, 10.5, 9), cf * CFrame.new(0, 6.0, -2.5), Color3.fromRGB(52, 56, 74), Enum.Material.Cobblestone)
	part(m, "FurnaceFrame", Vector3.new(6.2, 6.5, 4.5), cf * CFrame.new(-6.5, 4.0, 2.5), Color3.fromRGB(36, 38, 48), Enum.Material.Slate)
	local magma = part(m, "FurnaceFire", Vector3.new(4.2, 3.6, 1.2), cf * CFrame.new(-6.5, 3.2, 4.4), Color3.fromRGB(255, 96, 22), Enum.Material.Neon, false)
	local pe = Instance.new("ParticleEmitter"); pe.Color = ColorSequence.new(Color3.fromRGB(255, 196, 46), Color3.fromRGB(255, 58, 16)); pe.Size = NumberSequence.new(0.5, 0); pe.Rate = 22; pe.Speed = NumberRange.new(2, 6); pe.Lifetime = NumberRange.new(0.4, 0.9); pe.Parent = magma
	part(m, "AnvilBase", Vector3.new(4.2, 2.0, 2.6), cf * CFrame.new(6.8, 2.2, 5.2), Color3.fromRGB(34, 38, 48), Enum.Material.Metal)
	part(m, "AnvilTop", Vector3.new(6.0, 1.4, 3.2), cf * CFrame.new(6.8, 3.8, 5.2), Color3.fromRGB(48, 54, 68), Enum.Material.Metal)
	part(m, "RackBar", Vector3.new(15.5, 0.8, 0.8), cf * CFrame.new(1.5, 5.8, 2.6), Color3.fromRGB(118, 74, 42), Enum.Material.Wood)
	for i, sw in ipairs(SwordsConfig.Tiers) do
		local tool = ModelBuilder.BuildSwordTool(sw.tier, 0)
		local swModel = Instance.new("Model"); swModel.Name = "Display_" .. sw.id; swModel.Parent = m
		local h = tool:FindFirstChild("Handle")
		local targetCF = cf * CFrame.new(-4.8 + (i - 1) * 2.1, 4.5, 3.4) * CFrame.Angles(0, 0, math.rad(15))
		if h then
			local delta = targetCF * h.CFrame:Inverse()
			for _, d in ipairs(tool:GetChildren()) do
				if d:IsA("BasePart") then
					d.Anchored = true; d.CanCollide = false; d.CFrame = delta * d.CFrame; d.Parent = swModel
				end
			end
		end
		tool:Destroy()
	end
	local roofSign = part(m, "ArmorySignPost", Vector3.new(14, 1.2, 1.2), cf * CFrame.new(0, 12.2, 2.0), Color3.fromRGB(255, 138, 38), Enum.Material.Neon, false)
	addSign(roofSign, "ARMURERIE & FORGE", "7 Épées • Dégâts • Vitesse • Critique", Color3.fromRGB(255, 168, 48), Vector3.new(0, 3.4, 0), UDim2.fromScale(15, 3.8))

	local pad = part(m, "SwordShopBooth", Vector3.new(7.5, 0.4, 5.5), cf * CFrame.new(0, 1.3, 8.2), Color3.fromRGB(56, 182, 255), Enum.Material.Neon, false)
	local pr = Instance.new("ProximityPrompt"); pr.Name = "OpenSwordShop"; pr.ActionText = "Ouvrir Armurerie"; pr.ObjectText = "Épées & Améliorations"; pr.MaxActivationDistance = 15; pr.Parent = pad
	return m, pad
end

local function buildHaloAltar3D(parent, cf)
	local m = Instance.new("Model"); m.Name = "HaloAltar3D"; m.Parent = parent
	local dais = part(m, "AltarDais", Vector3.new(1.4, 14, 14), cf * CFrame.new(0, 0.7, 0) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(238, 244, 255), Enum.Material.Marble)
	dais.Shape = Enum.PartType.Cylinder
	for k = 0, 3 do
		local a = k * math.pi * 0.5 + math.pi * 0.25
		part(m, "LightPillar_" .. k, Vector3.new(1.4, 9.5, 1.4), cf * CFrame.new(math.cos(a) * 5.2, 5.2, math.sin(a) * 5.2), Color3.fromRGB(242, 248, 255), Enum.Material.Marble)
		part(m, "PillarOrb_" .. k, Vector3.new(1.8, 1.8, 1.8), cf * CFrame.new(math.cos(a) * 5.2, 10.6, math.sin(a) * 5.2), Color3.fromRGB(0, 245, 224), Enum.Material.Neon, false).Shape = Enum.PartType.Ball
	end
	local showcaseHalo = ModelBuilder.BuildHaloModel(6)
	for _, p in ipairs(showcaseHalo:GetDescendants()) do if p:IsA("BasePart") then p.Anchored = true end end
	showcaseHalo:PivotTo(cf * CFrame.new(0, 8.2, 0))
	showcaseHalo.Parent = m
	addSign(showcaseHalo.PrimaryPart, "AUTEL DES AURÉOLES", "Bonus WalkSpeed & Aura Divine", Color3.fromRGB(0, 245, 224), Vector3.new(0, 4.8, 0), UDim2.fromScale(13, 3.4))

	local pad = part(m, "HaloShopBooth", Vector3.new(6.5, 0.4, 5.5), cf * CFrame.new(0, 1.5, 6.2), Color3.fromRGB(0, 245, 224), Enum.Material.Neon, false)
	local pr = Instance.new("ProximityPrompt"); pr.Name = "OpenHaloShop"; pr.ActionText = "Ouvrir Autel des Auréoles"; pr.ObjectText = "Auréoles de Vitesse"; pr.MaxActivationDistance = 15; pr.Parent = pad
	return m, pad
end

local function makeVSBoard(parent, name, cf)
	local board = part(parent, name, Vector3.new(12, 7.5, 0.8), cf, Color3.fromRGB(24, 30, 52), Enum.Material.SmoothPlastic)
	part(parent, name .. "_Trim", Vector3.new(12.6, 8.1, 0.5), cf * CFrame.new(0, 0, -0.2), Color3.fromRGB(255, 71, 87), Enum.Material.Neon, false)
	local sg = Instance.new("SurfaceGui"); sg.Name = "VSGui"; sg.Face = Enum.NormalId.Front; sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud; sg.PixelsPerStud = 40; sg.Parent = board
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(18, 24, 44); bg.Parent = sg
	local hdr = Instance.new("TextLabel"); hdr.Name = "Header"; hdr.Size = UDim2.new(1, -16, 0.30, 0); hdr.Position = UDim2.fromOffset(8, 8); hdr.BackgroundTransparency = 1; hdr.Font = Enum.Font.FredokaOne; hdr.TextScaled = true; hdr.TextColor3 = Color3.fromRGB(255, 214, 72); hdr.Text = "DUEL PvP — EN ATTENTE"; hdr.Parent = bg
	local body = Instance.new("TextLabel"); body.Name = "Matchup"; body.Size = UDim2.new(1, -16, 0.62, 0); body.Position = UDim2.new(0, 8, 0.34, 0); body.BackgroundTransparency = 1; body.Font = Enum.Font.GothamBold; body.TextScaled = true; body.TextWrapped = true; body.TextColor3 = Color3.new(1, 1, 1); body.Text = "Joueur A  VS  Joueur B\nMise : 1 Pet chacun !"; body.Parent = bg
	return board
end

local function buildPvPArena3D(parent, centerPos)
	local arena = Instance.new("Folder"); arena.Name = "PvPArena"; arena.Parent = parent
	part(arena, "ArenaGround", Vector3.new(88, 2, 82), CFrame.new(centerPos + Vector3.new(0, -1, 0)), Color3.fromRGB(98, 194, 92))
	part(arena, "ArenaPlaza", Vector3.new(66, 0.5, 62), CFrame.new(centerPos + Vector3.new(0, 0.25, 0)), Color3.fromRGB(218, 194, 152))

	local gateCF = CFrame.new(centerPos + Vector3.new(0, 0, -34))
	part(arena, "GatePillarL", Vector3.new(2.2, 13, 2.2), gateCF * CFrame.new(-10, 6.5, 0), Color3.fromRGB(48, 36, 68))
	part(arena, "GatePillarR", Vector3.new(2.2, 13, 2.2), gateCF * CFrame.new(10, 6.5, 0), Color3.fromRGB(48, 36, 68))
	local gateTop = part(arena, "GateBeam", Vector3.new(23, 2.6, 2.6), gateCF * CFrame.new(0, 13.5, 0), Color3.fromRGB(255, 42, 168), Enum.Material.Neon)
	addSign(gateTop, "PVP DUEL — BET YOUR PET!", "⚔️ Arène 1v1 • Pari Sécurisé Anti-Scam", Color3.fromRGB(255, 214, 56), Vector3.new(0, 4.4, 0), UDim2.fromScale(18, 4.6))

	part(arena, "RingBase", Vector3.new(44, 3.0, 44), CFrame.new(centerPos + Vector3.new(0, 1.5, 4)), Color3.fromRGB(72, 78, 98))
	part(arena, "RingMat", Vector3.new(41, 0.4, 41), CFrame.new(centerPos + Vector3.new(0, 3.2, 4)), Color3.fromRGB(236, 224, 202))
	part(arena, "RingCircle", Vector3.new(0.45, 24, 24), CFrame.new(centerPos + Vector3.new(0, 3.3, 4)) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(255, 71, 87), Enum.Material.Neon, false).Shape = Enum.PartType.Cylinder

	local rOff = 20.5
	for _, cx in ipairs({ -rOff, rOff }) do
		for _, cz in ipairs({ -rOff, rOff }) do
			part(arena, "RingPost", Vector3.new(1.6, 8.5, 1.6), CFrame.new(centerPos + Vector3.new(cx, 6.5, 4 + cz)), Color3.fromRGB(220, 48, 62), Enum.Material.Metal)
		end
	end
	for _, ry in ipairs({ 5.2, 7.0, 8.8 }) do
		part(arena, "RopeN", Vector3.new(rOff * 2, 0.35, 0.35), CFrame.new(centerPos + Vector3.new(0, ry, 4 - rOff)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon, false)
		part(arena, "RopeS", Vector3.new(rOff * 2, 0.35, 0.35), CFrame.new(centerPos + Vector3.new(0, ry, 4 + rOff)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon, false)
		part(arena, "RopeW", Vector3.new(0.35, 0.35, rOff * 2), CFrame.new(centerPos + Vector3.new(-rOff, ry, 4)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon, false)
		part(arena, "RopeE", Vector3.new(0.35, 0.35, rOff * 2), CFrame.new(centerPos + Vector3.new(rOff, ry, 4)), Color3.fromRGB(255, 62, 72), Enum.Material.Neon, false)
	end

	local stands = {
		{ pos = Vector3.new(-32, 0, 4), rot = 90,  col = Color3.fromRGB(255, 204, 38) },
		{ pos = Vector3.new(32, 0, 4),  rot = -90, col = Color3.fromRGB(255, 68, 76) },
		{ pos = Vector3.new(0, 0, 34),  rot = 180, col = Color3.fromRGB(56, 174, 255) },
	}
	for si, st in ipairs(stands) do
		local scf = CFrame.new(centerPos + st.pos) * CFrame.Angles(0, math.rad(st.rot), 0)
		for step = 0, 2 do
			part(arena, "Bench_" .. si .. "_" .. step, Vector3.new(20, 1.2, 2.2), scf * CFrame.new(0, 1.0 + step * 1.4, -step * 2.2), Color3.fromRGB(134, 88, 52), Enum.Material.WoodPlanks)
		end
		part(arena, "Canopy_" .. si, Vector3.new(21, 0.6, 7.5), scf * CFrame.new(0, 9.2, -2.0) * CFrame.Angles(math.rad(-14), 0, 0), st.col)
	end

	makeVSBoard(arena, "VSBoard1", CFrame.new(centerPos + Vector3.new(-16, 12.5, -18)) * CFrame.Angles(0, math.rad(195), 0))
	makeVSBoard(arena, "VSBoard2", CFrame.new(centerPos + Vector3.new(16, 12.5, -18)) * CFrame.Angles(0, math.rad(165), 0))

	part(arena, "DuelSpawn1", Vector3.new(5, 0.4, 5), CFrame.new(centerPos + Vector3.new(-13, 3.6, 4)), Color3.fromRGB(56, 182, 255), Enum.Material.Neon, false)
	part(arena, "DuelSpawn2", Vector3.new(5, 0.4, 5), CFrame.new(centerPos + Vector3.new(13, 3.6, 4)), Color3.fromRGB(255, 71, 87), Enum.Material.Neon, false)

	local wagerPad = part(arena, "WagerTerminal", Vector3.new(10, 0.8, 6), CFrame.new(centerPos + Vector3.new(0, 0.9, -24)), Color3.fromRGB(255, 184, 48), Enum.Material.Neon)
	addSign(wagerPad, "PARIER UN PET (1v1)", "Clique ici pour défier un joueur !", Color3.fromRGB(255, 208, 48), Vector3.new(0, 5.2, 0), UDim2.fromScale(11, 2.8))
	local wP = Instance.new("ProximityPrompt"); wP.Name = "OpenPvPWager"; wP.ActionText = "Lancer un Duel à Pari"; wP.ObjectText = "Arène PvP"; wP.MaxActivationDistance = 15; wP.Parent = wagerPad

	local exitPad = part(arena, "ReturnHubPad", Vector3.new(9, 0.8, 6), CFrame.new(centerPos + Vector3.new(-22, 0.9, -24)), Color3.fromRGB(46, 229, 125), Enum.Material.Neon)
	addSign(exitPad, "RETOUR AU HUB", "Zone Safe", Color3.fromRGB(46, 229, 125), Vector3.new(0, 4.8, 0), UDim2.fromScale(9.5, 2.4))
	local eP = Instance.new("ProximityPrompt"); eP.Name = "ReturnToHub"; eP.ActionText = "Retourner au Hub"; eP.ObjectText = "Zone Safe"; eP.MaxActivationDistance = 14; eP.Parent = exitPad
	return arena
end

function WorldBuilder.BuildAll()
	Lighting.ClockTime = 13.8; Lighting.Brightness = 2.8
	Lighting.Ambient = Color3.fromRGB(122, 138, 162); Lighting.OutdoorAmbient = Color3.fromRGB(165, 182, 208)

	for _, oldName in ipairs({ "GameWorld", "Baseplate", "SpawnLocation" }) do
		local o = workspace:FindFirstChild(oldName); if o then o:Destroy() end
	end
	local world = Instance.new("Folder"); world.Name = "GameWorld"; world.Parent = workspace

	local hub = Instance.new("Folder"); hub.Name = "SafeHub"; hub.Parent = world
	part(hub, "HubGrass", Vector3.new(160, 2, 140), CFrame.new(0, -1, 0), Color3.fromRGB(108, 208, 96))
	part(hub, "PathNS", Vector3.new(14, 0.35, 140), CFrame.new(0, 0.18, 0), Color3.fromRGB(238, 208, 146), Enum.Material.Sand, false)
	part(hub, "PathEW", Vector3.new(160, 0.35, 14), CFrame.new(0, 0.18, -24), Color3.fromRGB(238, 208, 146), Enum.Material.Sand, false)

	local statueBase = part(hub, "EggStatueBase", Vector3.new(1.2, 14, 14), CFrame.new(0, 0.6, -6) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(142, 224, 118))
	statueBase.Shape = Enum.PartType.Cylinder
	local giantEgg = part(hub, "GiantHubEgg", Vector3.new(6.8, 9.2, 6.8), CFrame.new(0, 5.4, -6), Color3.fromRGB(250, 250, 255), Enum.Material.SmoothPlastic)
	giantEgg.Shape = Enum.PartType.Ball
	addSign(giantEgg, "VOLER UN ŒUF", "Combats • Capture • 72 Bêtes Féroces", Color3.fromRGB(255, 214, 56), Vector3.new(0, 6.5, 0), UDim2.fromScale(15, 3.8))

	local spawnLoc = Instance.new("SpawnLocation")
	spawnLoc.Name = "SpawnLocation"; spawnLoc.Size = Vector3.new(12, 0.6, 12); spawnLoc.CFrame = CFrame.new(0, 0.5, 12)
	spawnLoc.Anchored = true; spawnLoc.Color = Color3.fromRGB(56, 182, 255); spawnLoc.Material = Enum.Material.Neon; spawnLoc.Neutral = true; spawnLoc.Parent = hub

	buildMutationShop3D(hub, CFrame.new(-32, 0, 26) * CFrame.Angles(0, math.rad(155), 0))
	buildSwordArmory3D(hub, CFrame.new(32, 0, 26) * CFrame.Angles(0, math.rad(-155), 0))
	buildHaloAltar3D(hub, CFrame.new(0, 0, 44) * CFrame.Angles(0, math.rad(180), 0))

	local pvpPortal = part(hub, "PvPPortal", Vector3.new(12, 0.8, 8), CFrame.new(48, 0.4, 48), Color3.fromRGB(255, 42, 142), Enum.Material.Neon)
	addSign(pvpPortal, "ARÈNE PvP (PARI DE PET)", "Téléportation rapide", Color3.fromRGB(255, 71, 87), Vector3.new(0, 5.0, 0), UDim2.fromScale(11, 2.8))
	local pvpP = Instance.new("ProximityPrompt"); pvpP.Name = "TeleportToPvP"; pvpP.ActionText = "Entrer dans l'Arène PvP"; pvpP.ObjectText = "Arène Bet-A-Pet"; pvpP.MaxActivationDistance = 15; pvpP.Parent = pvpPortal

	for _, tp in ipairs({ Vector3.new(-68, 0, 52), Vector3.new(68, 0, 52), Vector3.new(-68, 0, -56), Vector3.new(68, 0, -56) }) do
		makeLowPolyTree(hub, tp, Color3.fromRGB(82, 198, 72))
	end

	local basesFolder = Instance.new("Folder"); basesFolder.Name = "PlayerBases"; basesFolder.Parent = world
	local baseDefs = {
		{ pos = Vector3.new(-42, 0, -34), rot = 0,   col = Color3.fromRGB(255, 208, 42) },
		{ pos = Vector3.new(-42, 0, 0),   rot = 0,   col = Color3.fromRGB(235, 62, 68) },
		{ pos = Vector3.new(42, 0, -34),  rot = 180, col = Color3.fromRGB(48, 148, 255) },
		{ pos = Vector3.new(42, 0, 0),    rot = 180, col = Color3.fromRGB(168, 82, 245) },
		{ pos = Vector3.new(-66, 0, 26),  rot = 90,  col = Color3.fromRGB(46, 214, 118) },
		{ pos = Vector3.new(66, 0, 26),   rot = -90, col = Color3.fromRGB(255, 138, 38) },
	}
	for bIdx, bd in ipairs(baseDefs) do
		local bm = Instance.new("Model"); bm.Name = "Base_" .. bIdx; bm:SetAttribute("BaseIndex", bIdx); bm:SetAttribute("OwnerUserId", 0); bm.Parent = basesFolder
		local cf = CFrame.new(bd.pos) * CFrame.Angles(0, math.rad(bd.rot), 0)
		local floor = part(bm, "BaseFloor", Vector3.new(28, 1.0, 28), cf * CFrame.new(0, -0.3, 0), Color3.fromRGB(92, 194, 88))
		bm.PrimaryPart = floor

		local hw = 14
		makeFenceLine(bm, (cf * CFrame.new(-hw, 0, -hw)).Position, (cf * CFrame.new(hw, 0, -hw)).Position, bd.col)
		makeFenceLine(bm, (cf * CFrame.new(-hw, 0, -hw)).Position, (cf * CFrame.new(-hw, 0, hw)).Position, bd.col)
		makeFenceLine(bm, (cf * CFrame.new(hw, 0, -hw)).Position, (cf * CFrame.new(hw, 0, hw)).Position, bd.col)

		local pole = part(bm, "OwnerSignPost", Vector3.new(0.7, 11, 0.7), cf * CFrame.new(-hw + 1, 5.5, -hw + 1), Color3.fromRGB(220, 224, 232), Enum.Material.Metal)
		part(bm, "FlagCloth", Vector3.new(4.2, 2.6, 0.25), cf * CFrame.new(-hw + 3.2, 9.4, -hw + 1), bd.col, Enum.Material.Neon, false)
		addSign(pole, "BASE #" .. bIdx, "Libre", bd.col, Vector3.new(0, 7.5, 0), UDim2.fromScale(10, 2.8))

		makeStrawNest(bm, cf * CFrame.new(0, 0.1, 10), 4.2)
		local depPad = part(bm, "DepositPad", Vector3.new(9, 0.45, 5), cf * CFrame.new(0, 0.35, 11.5), Color3.fromRGB(255, 214, 56), Enum.Material.Neon, false)
		addSign(depPad, "DÉPOSER L'ŒUF", "Sécuriser & Gagner des Coins !", Color3.fromRGB(255, 214, 56), Vector3.new(0, 4.2, 0), UDim2.fromScale(9.5, 2.5))
		local depP = Instance.new("ProximityPrompt"); depP.Name = "DepositEggPrompt"; depP.ActionText = "Sécuriser l'œuf"; depP.ObjectText = "Nid de ma Base"; depP.MaxActivationDistance = 13; depP.Parent = depPad

		local peds = Instance.new("Folder"); peds.Name = "Pedestals"; peds.Parent = bm
		for s = 1, 8 do
			local col = (s - 1) % 4; local row = math.floor((s - 1) / 4)
			local px = -9.0 + col * 6.0; local pz = -8.5 + row * 8.5
			local ped = part(peds, "Slot_" .. s, Vector3.new(4.2, 1.0, 4.2), cf * CFrame.new(px, 0.6, pz), Color3.fromRGB(48, 58, 92))
			ped:SetAttribute("SlotIndex", s)
			part(ped, "Ring", Vector3.new(4.5, 0.25, 4.5), cf * CFrame.new(px, 1.15, pz), bd.col, Enum.Material.Neon, false)
		end
	end

	local zonesFolder = Instance.new("Folder"); zonesFolder.Name = "CombatZones"; zonesFolder.Parent = world
	for zIdx = 1, 8 do
		local z = ZonesConfig.Zones[zIdx]
		local zf = Instance.new("Folder"); zf.Name = "Zone_" .. zIdx
		zf:SetAttribute("ZoneIndex", zIdx); zf:SetAttribute("Center", z.center); zf:SetAttribute("HalfSize", z.halfSize)
		zf.Parent = zonesFolder

		local w, l = z.halfSize.X * 2.2, z.halfSize.Z * 2.2
		part(zf, "Floor", Vector3.new(w, 2, l), CFrame.new(z.center + Vector3.new(0, -1, 0)), z.color)
		local gateCF = CFrame.new(z.gatePos) * CFrame.Angles(0, math.rad(z.gateRot), 0)
		makeStoneArch(zf, "ZoneGate", gateCF, 18, 12, string.format("ZONE %d • %s", zIdx, string.upper(z.name)), string.format("Raretés Mixtes • Bonus x%g Coins", z.rewardMult), z.accent)

		if z.biome == "meadow" then
			for _, off in ipairs({ Vector3.new(-38, 0, -24), Vector3.new(38, 0, -24), Vector3.new(-40, 0, 18), Vector3.new(40, 0, 18) }) do
				makeLowPolyTree(zf, z.center + off, Color3.fromRGB(78, 198, 68))
			end
			makeStrawNest(zf, CFrame.new(z.center + Vector3.new(-22, 0.1, 12)), 3.2)
			makeStrawNest(zf, CFrame.new(z.center + Vector3.new(24, 0.1, -10)), 3.2)
		elseif z.biome == "desert" then
			part(zf, "CliffW", Vector3.new(12, 22, l), CFrame.new(z.center + Vector3.new(-w * 0.52, 10, 0)), Color3.fromRGB(214, 134, 72))
			for _, off in ipairs({ Vector3.new(-24, 0, -26), Vector3.new(18, 0, -22), Vector3.new(-18, 0, 22), Vector3.new(22, 0, 26) }) do
				makeCactus(zf, z.center + off)
			end
		elseif z.biome == "forest" then
			for _, off in ipairs({ Vector3.new(-32, 0, -24), Vector3.new(32, 0, -24), Vector3.new(-30, 0, 24), Vector3.new(30, 0, 24) }) do
				makeLowPolyTree(zf, z.center + off, Color3.fromRGB(46, 134, 62))
			end
			part(zf, "CaveRock", Vector3.new(22, 16, 10), CFrame.new(z.center + Vector3.new(0, 7, -34)), Color3.fromRGB(82, 88, 96), Enum.Material.Slate)
			part(zf, "CaveOpening", Vector3.new(10, 9, 10.4), CFrame.new(z.center + Vector3.new(0, 4.5, -34)), Color3.fromRGB(16, 18, 24), Enum.Material.SmoothPlastic, false)
		elseif z.biome == "crystal" then
			part(zf, "CavernCliffL", Vector3.new(14, 28, 30), CFrame.new(z.center + Vector3.new(-42, 13, -18)), Color3.fromRGB(98, 108, 126), Enum.Material.Slate)
			part(zf, "CavernCliffR", Vector3.new(14, 28, 30), CFrame.new(z.center + Vector3.new(42, 13, -18)), Color3.fromRGB(98, 108, 126), Enum.Material.Slate)
			makeCrystalCluster(zf, z.center + Vector3.new(-28, 0, -18), Color3.fromRGB(224, 58, 255))
			makeCrystalCluster(zf, z.center + Vector3.new(28, 0, -18), Color3.fromRGB(0, 232, 255))
			makeCrystalCluster(zf, z.center + Vector3.new(-24, 0, 20), Color3.fromRGB(0, 232, 255))
			makeCrystalCluster(zf, z.center + Vector3.new(24, 0, 20), Color3.fromRGB(224, 58, 255))
		elseif z.biome == "volcano" then
			part(zf, "LavaRiver1", Vector3.new(10, 0.3, l * 0.85), CFrame.new(z.center + Vector3.new(14, 0.15, 0)), Color3.fromRGB(255, 112, 24), Enum.Material.Neon, false)
			part(zf, "LavaRiver2", Vector3.new(w * 0.65, 0.3, 8), CFrame.new(z.center + Vector3.new(0, 0.15, -14)), Color3.fromRGB(255, 92, 18), Enum.Material.Neon, false)
			part(zf, "VolcanoPeak", Vector3.new(28, 26, 28), CFrame.new(z.center + Vector3.new(34, 12, -16)), Color3.fromRGB(48, 44, 54), Enum.Material.Basalt)
			part(zf, "VolcanoLavaTop", Vector3.new(12, 1.5, 12), CFrame.new(z.center + Vector3.new(34, 25.2, -16)), Color3.fromRGB(255, 132, 26), Enum.Material.Neon, false)
		elseif z.biome == "glacier" then
			for _, off in ipairs({ Vector3.new(-28, 0, -22), Vector3.new(28, 0, -22), Vector3.new(-26, 0, 22), Vector3.new(26, 0, 22) }) do
				makeCrystalCluster(zf, z.center + off, Color3.fromRGB(96, 216, 255))
			end
		elseif z.biome == "celestial" then
			for _, off in ipairs({ Vector3.new(-32, 0, -24), Vector3.new(32, 0, -24), Vector3.new(-32, 0, 24), Vector3.new(32, 0, 24) }) do
				part(zf, "SkyPillar", Vector3.new(3.2, 18, 3.2), CFrame.new(z.center + off + Vector3.new(0, 9, 0)), Color3.fromRGB(246, 248, 255), Enum.Material.Marble)
				part(zf, "SkyCap", Vector3.new(4.2, 1.2, 4.2), CFrame.new(z.center + off + Vector3.new(0, 18.6, 0)), Color3.fromRGB(255, 220, 72), Enum.Material.Neon, false)
			end
		else
			for _, off in ipairs({ Vector3.new(-32, 0, -24), Vector3.new(32, 0, -24), Vector3.new(-32, 0, 24), Vector3.new(32, 0, 24) }) do
				makeCrystalCluster(zf, z.center + off, Color3.fromRGB(255, 16, 174))
			end
		end
	end

	buildPvPArena3D(world, Vector3.new(0, 0, 118))

	local wp = Instance.new("Folder"); wp.Name = "WildPets"; wp.Parent = world
	local de = Instance.new("Folder"); de.Name = "DroppedEggs"; de.Parent = world
	return world
end

return WorldBuilder
