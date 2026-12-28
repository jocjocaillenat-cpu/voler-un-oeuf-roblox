-- ServerScriptService/Systems/WorldBuilder.luau (Safe Hub, 6 Bases, 8 Rarity Zones, PvP Wager Arena)
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local RaritiesConfig = require(ReplicatedStorage.Config.RaritiesConfig)

local WorldBuilder = {}

local function makePart(parent, name, size, cframe, color, mat, canCollide)
	local p = Instance.new("Part")
	p.Name = name; p.Size = size; p.CFrame = cframe; p.Color = color
	p.Material = mat or Enum.Material.SmoothPlastic; p.Anchored = true
	p.CanCollide = if canCollide ~= nil then canCollide else true
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth; p.Parent = parent
	return p
end

local function addSign(parent, text, subText, accentColor, studsOffset, size)
	local bb = Instance.new("BillboardGui")
	bb.Name = "SignGui"; bb.Size = size or UDim2.fromScale(11, 3.0)
	bb.StudsOffset = studsOffset or Vector3.new(0, 5.5, 0); bb.MaxDistance = 115; bb.Parent = parent
	local bg = Instance.new("Frame"); bg.Size = UDim2.fromScale(1, 1); bg.BackgroundColor3 = Color3.fromRGB(16, 21, 38); bg.BackgroundTransparency = 0.1; bg.Parent = bb
	Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 12)
	local stroke = Instance.new("UIStroke"); stroke.Color = accentColor or Color3.fromRGB(56, 182, 255); stroke.Thickness = 3; stroke.Parent = bg
	local title = Instance.new("TextLabel"); title.Name = "Title"; title.Size = UDim2.new(1, -12, 0.56, 0); title.Position = UDim2.fromOffset(6, 4); title.BackgroundTransparency = 1; title.Font = Enum.Font.FredokaOne; title.TextScaled = true; title.TextColor3 = accentColor or Color3.new(1, 1, 1); title.Text = text; title.Parent = bg
	local sub = Instance.new("TextLabel"); sub.Name = "SubTitle"; sub.Size = UDim2.new(1, -12, 0.36, 0); sub.Position = UDim2.new(0, 6, 0.58, 0); sub.BackgroundTransparency = 1; sub.Font = Enum.Font.GothamBold; sub.TextScaled = true; sub.TextColor3 = Color3.fromRGB(220, 232, 255); sub.Text = subText or ""; sub.Parent = bg
	return bb
end

local function makeArch(parent, name, cframe, width, height, color, titleText, subText)
	local m = Instance.new("Model"); m.Name = name; m.Parent = parent
	local halfW = width * 0.5
	makePart(m, "LeftPillar", Vector3.new(2.4, height, 2.4), cframe * CFrame.new(-halfW, height * 0.5, 0), Color3.fromRGB(28, 35, 58))
	makePart(m, "RightPillar", Vector3.new(2.4, height, 2.4), cframe * CFrame.new(halfW, height * 0.5, 0), Color3.fromRGB(28, 35, 58))
	local beam = makePart(m, "TopBeam", Vector3.new(width + 3, 2.6, 2.8), cframe * CFrame.new(0, height + 1.2, 0), color, Enum.Material.Neon)
	addSign(beam, titleText, subText, color, Vector3.new(0, 4.2, 0), UDim2.fromScale(18, 4.6))
	return m
end

local function makeDecorProp(parent, pos, color, style)
	if style == "tree" then
		makePart(parent, "Trunk", Vector3.new(1.8, 6.5, 1.8), CFrame.new(pos + Vector3.new(0, 3.25, 0)), Color3.fromRGB(130, 82, 46))
		local canopy = makePart(parent, "Canopy", Vector3.new(6.5, 6.5, 6.5), CFrame.new(pos + Vector3.new(0, 7.6, 0)), color)
		canopy.Shape = Enum.PartType.Ball
	else
		makePart(parent, "Crystal", Vector3.new(2.4, 7.5, 2.4), CFrame.new(pos + Vector3.new(0, 3.5, 0)) * CFrame.Angles(0, math.rad(25), math.rad(12)), color, Enum.Material.Neon)
		makePart(parent, "CrystalBase", Vector3.new(4.2, 1.5, 4.2), CFrame.new(pos + Vector3.new(0, 0.75, 0)), Color3.fromRGB(36, 42, 66))
	end
end

function WorldBuilder.BuildAll()
	Lighting.ClockTime = 13.5; Lighting.Brightness = 2.6
	Lighting.Ambient = Color3.fromRGB(110, 125, 155); Lighting.OutdoorAmbient = Color3.fromRGB(150, 170, 200)
	for _, oldName in ipairs({ "GameWorld", "Baseplate", "SpawnLocation" }) do local o = workspace:FindFirstChild(oldName); if o then o:Destroy() end end
	local world = Instance.new("Folder"); world.Name = "GameWorld"; world.Parent = workspace

	local hub = Instance.new("Folder"); hub.Name = "SafeHub"; hub.Parent = world
	makePart(hub, "HubFloor", Vector3.new(140, 2, 110), CFrame.new(0, -1, 0), Color3.fromRGB(108, 204, 116))
	makePart(hub, "HubPlaza", Vector3.new(64, 0.4, 52), CFrame.new(0, 0.2, 0), Color3.fromRGB(235, 240, 250))
	makePart(hub, "PlazaTrim", Vector3.new(66, 0.25, 54), CFrame.new(0, 0.1, 0), Color3.fromRGB(56, 182, 255), Enum.Material.Neon, false)
	local spawnLoc = Instance.new("SpawnLocation"); spawnLoc.Name = "SpawnLocation"; spawnLoc.Size = Vector3.new(12, 0.6, 12); spawnLoc.CFrame = CFrame.new(0, 0.6, 8); spawnLoc.Anchored = true; spawnLoc.Color = Color3.fromRGB(56, 182, 255); spawnLoc.Material = Enum.Material.Neon; spawnLoc.Neutral = true; spawnLoc.Parent = hub
	makeArch(hub, "WelcomeArch", CFrame.new(0, 0.4, -22), 20, 12, Color3.fromRGB(255, 208, 48), "VOLER UN ŒUF", "Combats • Capture • 72 Pets Uniques")

	local swordBooth = makePart(hub, "SwordShopBooth", Vector3.new(14, 1.2, 10), CFrame.new(-26, 0.8, 0), Color3.fromRGB(56, 182, 255))
	addSign(swordBooth, "FORGE & AURÉOLES", "Épées + Auréoles de Vitesse", Color3.fromRGB(56, 182, 255), Vector3.new(0, 6.5, 0))
	local swP = Instance.new("ProximityPrompt"); swP.Name = "OpenSwordShop"; swP.ActionText = "Ouvrir Boutique"; swP.ObjectText = "Épées & Auréoles"; swP.MaxActivationDistance = 14; swP.Parent = swordBooth

	local mutBooth = makePart(hub, "MutationShopBooth", Vector3.new(14, 1.2, 10), CFrame.new(26, 0.8, 0), Color3.fromRGB(168, 85, 247))
	local mutSign = addSign(mutBooth, "SHOP MUTATIONS", "Rotation : 05:00", Color3.fromRGB(255, 107, 157), Vector3.new(0, 6.5, 0)); mutSign.Name = "MutationTimerSign"
	local mutP = Instance.new("ProximityPrompt"); mutP.Name = "OpenMutationShop"; mutP.ActionText = "Ouvrir Shop Mutations"; mutP.ObjectText = "Rotation toutes les 5 min"; mutP.MaxActivationDistance = 14; mutP.Parent = mutBooth

	local pvpPortal = makePart(hub, "PvPPortal", Vector3.new(14, 1.2, 10), CFrame.new(0, 0.8, 34), Color3.fromRGB(255, 71, 87), Enum.Material.Neon)
	addSign(pvpPortal, "ARÈNE PvP (PARI DE PET)", "Duel Sécurisé 1v1 • Anti-Scam", Color3.fromRGB(255, 71, 87), Vector3.new(0, 6.5, 0))
	local pvpP = Instance.new("ProximityPrompt"); pvpP.Name = "TeleportToPvP"; pvpP.ActionText = "Entrer dans l'Arène PvP"; pvpP.ObjectText = "Zone PvP - Pari de Pet"; pvpP.MaxActivationDistance = 14; pvpP.Parent = pvpPortal

	local basesFolder = Instance.new("Folder"); basesFolder.Name = "PlayerBases"; basesFolder.Parent = world
	for bIdx, bInfo in ipairs({
		{ pos = Vector3.new(-92, 0, -28), rot = 90 }, { pos = Vector3.new(-92, 0, 12), rot = 90 }, { pos = Vector3.new(-92, 0, 52), rot = 90 },
		{ pos = Vector3.new(92, 0, -28), rot = -90 }, { pos = Vector3.new(92, 0, 12), rot = -90 }, { pos = Vector3.new(92, 0, 52), rot = -90 },
	}) do
		local baseModel = Instance.new("Model"); baseModel.Name = "Base_" .. bIdx; baseModel:SetAttribute("BaseIndex", bIdx); baseModel:SetAttribute("OwnerUserId", 0); baseModel.Parent = basesFolder
		local cf = CFrame.new(bInfo.pos) * CFrame.Angles(0, math.rad(bInfo.rot), 0)
		local floor = makePart(baseModel, "BaseFloor", Vector3.new(34, 2, 34), cf * CFrame.new(0, -1, 0), Color3.fromRGB(36, 46, 76))
		makePart(baseModel, "BaseBorder", Vector3.new(35, 0.5, 35), cf * CFrame.new(0, 0.1, 0), Color3.fromRGB(46, 229, 125), Enum.Material.Neon, false); baseModel.PrimaryPart = floor
		local signPost = makePart(baseModel, "OwnerSignPost", Vector3.new(10, 1.5, 1.5), cf * CFrame.new(0, 8, -16), Color3.fromRGB(46, 229, 125), Enum.Material.Neon)
		addSign(signPost, "BASE #" .. bIdx, "Libre", Color3.fromRGB(46, 229, 125), Vector3.new(0, 2.5, 0), UDim2.fromScale(11, 3.0))
		local depositPad = makePart(baseModel, "DepositPad", Vector3.new(12, 0.5, 6), cf * CFrame.new(0, 0.35, 13), Color3.fromRGB(255, 213, 74), Enum.Material.Neon, false)
		addSign(depositPad, "DÉPOSER L'ŒUF", "Ramène ton œuf ici !", Color3.fromRGB(255, 213, 74), Vector3.new(0, 4.5, 0), UDim2.fromScale(9.5, 2.5))
		local depP = Instance.new("ProximityPrompt"); depP.Name = "DepositEggPrompt"; depP.ActionText = "Sécuriser l'œuf"; depP.ObjectText = "Ma Base"; depP.MaxActivationDistance = 12; depP.Parent = depositPad
		local pedestals = Instance.new("Folder"); pedestals.Name = "Pedestals"; pedestals.Parent = baseModel
		for s = 1, 8 do
			local px = -10.5 + ((s - 1) % 4) * 7.0; local pz = -8.0 + math.floor((s - 1) / 4) * 10.5
			local ped = makePart(pedestals, "Slot_" .. s, Vector3.new(4.8, 1.2, 4.8), cf * CFrame.new(px, 0.6, pz), Color3.fromRGB(54, 68, 108)); ped:SetAttribute("SlotIndex", s)
			makePart(ped, "Ring", Vector3.new(5.1, 0.2, 5.1), cf * CFrame.new(px, 1.25, pz), Color3.fromRGB(56, 182, 255), Enum.Material.Neon, false)
		end
	end

	local zonesFolder = Instance.new("Folder"); zonesFolder.Name = "CombatZones"; zonesFolder.Parent = world
	local zoneFloorColors = { Color3.fromRGB(118, 212, 108), Color3.fromRGB(76, 190, 128), Color3.fromRGB(92, 178, 232), Color3.fromRGB(132, 92, 198), Color3.fromRGB(238, 168, 68), Color3.fromRGB(178, 52, 72), Color3.fromRGB(48, 206, 200), Color3.fromRGB(32, 18, 54) }
	local zoneLen, zoneWidth = 78, 96
	for zIdx, rarityId in ipairs(RaritiesConfig.Order) do
		local rInfo = RaritiesConfig.Tiers[rarityId]
		local centerZ = -55 - (zIdx - 1) * zoneLen - zoneLen * 0.5
		local zFolder = Instance.new("Folder"); zFolder.Name = "Zone_" .. zIdx; zFolder:SetAttribute("ZoneIndex", zIdx); zFolder:SetAttribute("Rarity", rarityId)
		zFolder:SetAttribute("Center", Vector3.new(0, 0, centerZ)); zFolder:SetAttribute("HalfSize", Vector3.new(zoneWidth * 0.42, 0, zoneLen * 0.38)); zFolder.Parent = zonesFolder
		makePart(zFolder, "Floor", Vector3.new(zoneWidth, 2, zoneLen), CFrame.new(0, -1, centerZ), zoneFloorColors[zIdx])
		makePart(zFolder, "WallL", Vector3.new(2, 4, zoneLen), CFrame.new(-zoneWidth * 0.5, 2, centerZ), rInfo.color, Enum.Material.Neon)
		makePart(zFolder, "WallR", Vector3.new(2, 4, zoneLen), CFrame.new(zoneWidth * 0.5, 2, centerZ), rInfo.color, Enum.Material.Neon)
		makeArch(zFolder, "ZoneArch", CFrame.new(0, 0, centerZ + zoneLen * 0.5 - 2), 24, 13, rInfo.color, string.format("ZONE %d • %s", zIdx, string.upper(rInfo.label)), string.format("Échelle %.2fx • %d Pets Uniques", rInfo.scale, rInfo.count))
		local propStyle = zIdx <= 2 and "tree" or "crystal"
		for _, sx in ipairs({ -zoneWidth * 0.42, zoneWidth * 0.42 }) do makeDecorProp(zFolder, Vector3.new(sx, 0, centerZ - 20), rInfo.color, propStyle); makeDecorProp(zFolder, Vector3.new(sx, 0, centerZ + 18), rInfo.accent, propStyle) end
	end

	local arena = Instance.new("Folder"); arena.Name = "PvPArena"; arena.Parent = world
	local ac = Vector3.new(0, 0, 185)
	makePart(arena, "ArenaFloor", Vector3.new(90, 2, 90), CFrame.new(ac + Vector3.new(0, -1, 0)), Color3.fromRGB(30, 26, 46))
	makePart(arena, "BattleRing", Vector3.new(58, 0.3, 58), CFrame.new(ac + Vector3.new(0, 0.15, 0)), Color3.fromRGB(255, 71, 87), Enum.Material.Neon, false)
	makePart(arena, "InnerRing", Vector3.new(52, 0.35, 52), CFrame.new(ac + Vector3.new(0, 0.2, 0)), Color3.fromRGB(45, 38, 68))
	for _, wd in ipairs({ { Vector3.new(90, 14, 2), Vector3.new(0, 7, -45) }, { Vector3.new(90, 14, 2), Vector3.new(0, 7, 45) }, { Vector3.new(2, 14, 90), Vector3.new(-45, 7, 0) }, { Vector3.new(2, 14, 90), Vector3.new(45, 7, 0) } }) do
		local w = makePart(arena, "ArenaWall", wd[1], CFrame.new(ac + wd[2]), Color3.fromRGB(255, 71, 87), Enum.Material.ForceField); w.Transparency = 0.55
	end
	makePart(arena, "DuelSpawn1", Vector3.new(6, 0.4, 6), CFrame.new(ac + Vector3.new(-18, 0.4, 0)), Color3.fromRGB(56, 182, 255), Enum.Material.Neon, false)
	makePart(arena, "DuelSpawn2", Vector3.new(6, 0.4, 6), CFrame.new(ac + Vector3.new(18, 0.4, 0)), Color3.fromRGB(255, 71, 87), Enum.Material.Neon, false)
	local wagerPad = makePart(arena, "WagerTerminal", Vector3.new(12, 1, 8), CFrame.new(ac + Vector3.new(0, 0.5, -34)), Color3.fromRGB(255, 184, 48), Enum.Material.Neon)
	addSign(wagerPad, "PARIER UN PET (1v1)", "Sélectionne un adversaire & mise 1 pet", Color3.fromRGB(255, 184, 48), Vector3.new(0, 6, 0))
	local wP = Instance.new("ProximityPrompt"); wP.Name = "OpenPvPWager"; wP.ActionText = "Lancer un Duel à Pari"; wP.ObjectText = "Arène PvP"; wP.MaxActivationDistance = 14; wP.Parent = wagerPad
	local exitPad = makePart(arena, "ReturnHubPad", Vector3.new(10, 0.8, 8), CFrame.new(ac + Vector3.new(-30, 0.4, -34)), Color3.fromRGB(46, 229, 125), Enum.Material.Neon)
	addSign(exitPad, "RETOUR AU HUB", "Zone Safe", Color3.fromRGB(46, 229, 125), Vector3.new(0, 5.5, 0), UDim2.fromScale(9.5, 2.5))
	local eP = Instance.new("ProximityPrompt"); eP.Name = "ReturnToHub"; eP.ActionText = "Retourner au Hub"; eP.ObjectText = "Zone Safe"; eP.MaxActivationDistance = 12; eP.Parent = exitPad

	local wp = Instance.new("Folder"); wp.Name = "WildPets"; wp.Parent = world
	local de = Instance.new("Folder"); de.Name = "DroppedEggs"; de.Parent = world
	return world
end
return WorldBuilder
