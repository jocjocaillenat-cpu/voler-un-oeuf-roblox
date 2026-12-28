-- Mixed-Rarity Zone Spawning + Exponential HP/Rewards + Sword Critical Hits!
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PetsConfig = require(ReplicatedStorage.Config.PetsConfig)
local RaritiesConfig = require(ReplicatedStorage.Config.RaritiesConfig)
local ZonesConfig = require(ReplicatedStorage.Config.ZonesConfig)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)
local SwordsConfig = require(ReplicatedStorage.Config.SwordsConfig)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local FormatUtil = require(ReplicatedStorage.Shared.FormatUtil)

local ZoneCombatSystem = {}
local DataManager, EggBaseSystem, PvPArenaSystem, Remotes
local activeWildPets, lastSwingTime = {}, {}

local petsByRarity = {}
for _, rId in ipairs(RaritiesConfig.Order) do petsByRarity[rId] = {} end
for _, petId in ipairs(PetsConfig.Order) do
	local p = PetsConfig.Pets[petId]
	table.insert(petsByRarity[p.rarity], petId)
end

local function createPetOverhead(model: Model, petCfg, maxHp: number, rewardMult: number)
	local root = model.PrimaryPart
	if not root then return nil end
	local rInfo = RaritiesConfig.Tiers[petCfg.rarity]
	local bb = Instance.new("BillboardGui")
	bb.Name = "PetOverhead"; bb.Size = UDim2.fromScale(7.5, 2.5)
	bb.StudsOffset = Vector3.new(0, root.Size.Y * 0.55 + 2.4, 0); bb.MaxDistance = 95; bb.Parent = root
	local card = Instance.new("Frame"); card.Size = UDim2.fromScale(1, 1); card.BackgroundColor3 = Color3.fromRGB(16, 21, 38); card.BackgroundTransparency = 0.14; card.Parent = bb
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke"); st.Color = rInfo.color; st.Thickness = 2.5; st.Parent = card
	local nL = Instance.new("TextLabel"); nL.Size = UDim2.new(1, -8, 0.40, 0); nL.Position = UDim2.fromOffset(4, 2); nL.BackgroundTransparency = 1; nL.Font = Enum.Font.FredokaOne; nL.TextScaled = true; nL.TextColor3 = Color3.new(1, 1, 1); nL.Text = petCfg.name; nL.Parent = card
	local rL = Instance.new("TextLabel"); rL.Size = UDim2.new(1, -8, 0.25, 0); rL.Position = UDim2.new(0, 4, 0.40, 0); rL.BackgroundTransparency = 1; rL.Font = Enum.Font.GothamBold; rL.TextScaled = true; rL.TextColor3 = rInfo.color
	rL.Text = string.format("%s • 💰%s", rInfo.label, FormatUtil.Number(math.floor(petCfg.captureBonus * rewardMult))); rL.Parent = card
	local barBg = Instance.new("Frame"); barBg.Name = "BarBg"; barBg.Size = UDim2.new(1, -12, 0.25, 0); barBg.Position = UDim2.new(0, 6, 0.70, 0); barBg.BackgroundColor3 = Color3.fromRGB(35, 22, 32); barBg.Parent = card; Instance.new("UICorner", barBg).CornerRadius = UDim.new(0, 6)
	local fill = Instance.new("Frame"); fill.Name = "Fill"; fill.Size = UDim2.fromScale(1, 1); fill.BackgroundColor3 = Color3.fromRGB(46, 229, 125); fill.Parent = barBg; Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)
	local hpT = Instance.new("TextLabel"); hpT.Name = "HpText"; hpT.Size = UDim2.fromScale(1, 1); hpT.BackgroundTransparency = 1; hpT.Font = Enum.Font.GothamBold; hpT.TextScaled = true; hpT.TextColor3 = Color3.new(1, 1, 1); hpT.Text = FormatUtil.Number(maxHp) .. " / " .. FormatUtil.Number(maxHp); hpT.Parent = barBg
	return bb
end

local function updatePetOverhead(model: Model, hp: number, maxHp: number)
	local root = model.PrimaryPart
	local bb = root and root:FindFirstChild("PetOverhead")
	local barBg = bb and bb:FindFirstChild("Frame") and bb.Frame:FindFirstChild("BarBg")
	if not barBg then return end
	local ratio = math.clamp(hp / math.max(1, maxHp), 0, 1)
	local fill = barBg:FindFirstChild("Fill")
	if fill then
		fill.Size = UDim2.fromScale(ratio, 1)
		fill.BackgroundColor3 = ratio > 0.5 and Color3.fromRGB(46, 229, 125) or (ratio > 0.25 and Color3.fromRGB(255, 184, 48) or Color3.fromRGB(255, 71, 87))
	end
	local txt = barBg:FindFirstChild("HpText")
	if txt then txt.Text = FormatUtil.Number(math.max(0, hp)) .. " / " .. FormatUtil.Number(maxHp) end
end

local function randomPosInZone(center: Vector3, halfSize: Vector3): Vector3
	return Vector3.new(center.X + (math.random() * 2 - 1) * (halfSize.X * 0.85), 0, center.Z + (math.random() * 2 - 1) * (halfSize.Z * 0.85))
end

function ZoneCombatSystem.SpawnWildPet(zoneFolder: Folder, forcedRarity: string?)
	local world = workspace:FindFirstChild("GameWorld")
	local wildFolder = world and world:FindFirstChild("WildPets")
	if not wildFolder then return end
	local zIdx = zoneFolder:GetAttribute("ZoneIndex")
	local zCfg = ZonesConfig.Zones[zIdx]
	if not zCfg then return end

	local rarityId = forcedRarity or ZonesConfig.RollRarityForZone(zIdx)
	local pool = petsByRarity[rarityId]
	if not pool or #pool == 0 then return end
	local petId = pool[math.random(1, #pool)]
	local petCfg = PetsConfig.Pets[petId]

	local scaledHp = math.floor(petCfg.hp * zCfg.hpMult)
	local model = ModelBuilder.Build("pets", petId, { anchored = true, rarity = petCfg.rarity })
	model.Name = "Wild_" .. petId; model:SetAttribute("PetId", petId); model:SetAttribute("ZoneIndex", zIdx)

	local spawnPos = randomPosInZone(zCfg.center, zCfg.halfSize)
	local yOff = model.PrimaryPart and (model.PrimaryPart.Size.Y * 0.5) or 2
	model:PivotTo(CFrame.new(spawnPos.X, yOff, spawnPos.Z) * CFrame.Angles(0, math.rad(math.random(0, 360)), 0))
	model.Parent = wildFolder
	createPetOverhead(model, petCfg, scaledHp, zCfg.rewardMult)

	activeWildPets[model] = {
		petId = petId, hp = scaledHp, maxHp = scaledHp, zoneFolder = zoneFolder,
		zoneId = zIdx, rewardMult = zCfg.rewardMult, center = zCfg.center, halfSize = zCfg.halfSize,
		yOff = yOff, targetPos = randomPosInZone(zCfg.center, zCfg.halfSize), waitUntil = os.clock() + math.random(1, 3),
	}
end

local function handlePetDefeated(killer: Player, model: Model, info)
	local petCfg = PetsConfig.Pets[info.petId]
	local dropPos = model.PrimaryPart and model.PrimaryPart.Position or info.center
	local zoneFolder = info.zoneFolder
	activeWildPets[model] = nil
	if Remotes and Remotes:FindFirstChild("CombatFX") then
		Remotes.CombatFX:FireAllClients("PetDefeated", { pos = dropPos, rarity = petCfg.rarity, petName = petCfg.name })
	end
	model:Destroy()

	local mutationId = MutationsConfig.RollDropMutation(0)
	local mutCfg = MutationsConfig.List[mutationId]
	EggBaseSystem.SpawnDroppedEgg(petCfg.eggId, mutationId, Vector3.new(dropPos.X, 0, dropPos.Z), info.zoneId, info.rewardMult)

	if mutCfg and mutCfg.globalAnnounce and Remotes and Remotes:FindFirstChild("GlobalAnnouncement") then
		Remotes.GlobalAnnouncement:FireAllClients({
			title = mutationId == "UltraSecret" and "⚡ CHUTE ULTRA SECRET (0.05%) !" or "✨ CHUTE GLITCHED / COSMIQUE !",
			body = string.format("%s vient de faire tomber un Œuf %s [%s x%d] !", killer.Name, petCfg.name, mutCfg.label, mutCfg.multiplier),
			color = mutCfg.color,
		})
	end
	task.delay(4.0, function() if zoneFolder and zoneFolder.Parent then ZoneCombatSystem.SpawnWildPet(zoneFolder) end end)
end

function ZoneCombatSystem.HandleSwordSwing(player: Player)
	local profile = DataManager.GetProfile(player)
	if not profile then return end
	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp or not hum or hum.Health <= 0 then return end

	local stats = SwordsConfig.GetStats(
		profile.swordTier,
		profile.swordUpgrades.damage,
		profile.swordUpgrades.speed,
		profile.swordUpgrades.range,
		profile.swordUpgrades.crit
	)
	local now = os.clock()
	if lastSwingTime[player.UserId] and (now - lastSwingTime[player.UserId]) < (stats.cooldown * 0.85) then return end
	lastSwingTime[player.UserId] = now

	local isCrit = math.random(1, 100) <= stats.crit
	local finalDmg = isCrit and math.floor(stats.damage * 2.2) or stats.damage

	if PvPArenaSystem and PvPArenaSystem.IsInDuel(player) then
		PvPArenaSystem.TryPvPHit(player, hrp.Position, stats, isCrit)
		return
	end

	for model, info in pairs(activeWildPets) do
		if model.Parent and model.PrimaryPart then
			if (model.PrimaryPart.Position - hrp.Position).Magnitude <= stats.range + (model.PrimaryPart.Size.X * 0.5) then
				info.hp -= finalDmg
				updatePetOverhead(model, info.hp, info.maxHp)
				if Remotes and Remotes:FindFirstChild("CombatFX") then
					Remotes.CombatFX:FireAllClients("DamagePopup", {
						pos = model.PrimaryPart.Position + Vector3.new(0, model.PrimaryPart.Size.Y * 0.5, 0),
						amount = finalDmg,
						isCrit = isCrit,
					})
				end
				if info.hp <= 0 then handlePetDefeated(player, model, info) end
				break
			end
		end
	end
end

function ZoneCombatSystem.Init(deps)
	DataManager = deps.DataManager; EggBaseSystem = deps.EggBaseSystem; PvPArenaSystem = deps.PvPArenaSystem; Remotes = deps.Remotes
	local world = workspace:FindFirstChild("GameWorld")
	local zonesFolder = world and world:FindFirstChild("CombatZones")
	if not zonesFolder then return end

	for _, zFolder in ipairs(zonesFolder:GetChildren()) do
		local zIdx = zFolder:GetAttribute("ZoneIndex")
		local zCfg = ZonesConfig.Zones[zIdx]
		if zCfg then
			for i = 1, 6 do
				local forced = (i <= #zCfg.rarityWeights and i <= 3) and zCfg.rarityWeights[i].rarity or nil
				ZoneCombatSystem.SpawnWildPet(zFolder, forced)
			end
		end
	end

	task.spawn(function()
		while true do
			local dt = task.wait(0.12); local now = os.clock()
			for model, info in pairs(activeWildPets) do
				if model.Parent and model.PrimaryPart and now >= info.waitUntil then
					local cur = model.PrimaryPart.Position
					local goal = Vector3.new(info.targetPos.X, info.yOff, info.targetPos.Z)
					local delta = goal - cur; local dist = delta.Magnitude
					if dist < 2.0 then
						info.targetPos = randomPosInZone(info.center, info.halfSize); info.waitUntil = now + math.random(1, 3)
					else
						local nextPos = cur + delta.Unit * math.min(dist, 8.0 * dt)
						local bob = math.sin(now * 5 + info.yOff) * 0.25
						model:PivotTo(CFrame.lookAt(nextPos + Vector3.new(0, bob, 0), Vector3.new(goal.X, nextPos.Y + bob, goal.Z)))
					end
				end
			end
		end
	end)
	Players.PlayerRemoving:Connect(function(plr) lastSwingTime[plr.UserId] = nil end)
end

return ZoneCombatSystem
