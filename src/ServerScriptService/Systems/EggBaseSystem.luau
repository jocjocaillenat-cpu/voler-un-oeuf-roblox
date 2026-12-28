local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PetsConfig = require(ReplicatedStorage.Config.PetsConfig)
local EggsConfig = require(ReplicatedStorage.Config.EggsConfig)
local RaritiesConfig = require(ReplicatedStorage.Config.RaritiesConfig)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local FormatUtil = require(ReplicatedStorage.Shared.FormatUtil)

local EggBaseSystem = {}
local DataManager, Remotes
local playerBases, carryingEgg, activeDrops = {}, {}, {}

local function createEggLabel(parentPart: BasePart, titleText: string, subText: string, color: Color3)
	local bb = Instance.new("BillboardGui")
	bb.Name = "EggLabel"; bb.Size = UDim2.fromScale(8.2, 2.4)
	bb.StudsOffset = Vector3.new(0, parentPart.Size.Y * 0.55 + 2.2, 0); bb.MaxDistance = 95; bb.Parent = parentPart
	local fr = Instance.new("Frame"); fr.Size = UDim2.fromScale(1, 1); fr.BackgroundColor3 = Color3.fromRGB(16, 21, 38); fr.BackgroundTransparency = 0.14; fr.Parent = bb
	Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 10)
	local st = Instance.new("UIStroke"); st.Color = color; st.Thickness = 2.5; st.Parent = fr
	local t = Instance.new("TextLabel"); t.Name = "Title"; t.Size = UDim2.new(1, -8, 0.54, 0); t.Position = UDim2.fromOffset(4, 2); t.BackgroundTransparency = 1; t.Font = Enum.Font.FredokaOne; t.TextScaled = true; t.TextColor3 = color; t.Text = titleText; t.Parent = fr
	local s = Instance.new("TextLabel"); s.Name = "Sub"; s.Size = UDim2.new(1, -8, 0.40, 0); s.Position = UDim2.new(0, 4, 0.56, 0); s.BackgroundTransparency = 1; s.Font = Enum.Font.GothamBold; s.TextScaled = true; s.TextColor3 = Color3.new(1, 1, 1); s.Text = subText; s.Parent = fr
	return bb
end

function EggBaseSystem.GetPlayerBase(player: Player): Model? return playerBases[player.UserId] end

function EggBaseSystem.AssignBase(player: Player)
	local world = workspace:FindFirstChild("GameWorld")
	local bases = world and world:FindFirstChild("PlayerBases")
	if not bases then return end
	for _, base in ipairs(bases:GetChildren()) do
		if base:GetAttribute("OwnerUserId") == 0 then
			base:SetAttribute("OwnerUserId", player.UserId)
			playerBases[player.UserId] = base
			local sp = base:FindFirstChild("OwnerSignPost")
			local gui = sp and sp:FindFirstChild("SignGui")
			if gui and gui:FindFirstChild("Frame") then
				gui.Frame.Title.Text = "BASE DE " .. string.upper(player.Name)
				gui.Frame.SubTitle.Text = "Zone Sécurisée • 8 Socles"
			end
			EggBaseSystem.RefreshBaseVisuals(player)
			return base
		end
	end
end

function EggBaseSystem.ReleaseBase(player: Player)
	local base = playerBases[player.UserId]
	if base then
		base:SetAttribute("OwnerUserId", 0)
		local sp = base:FindFirstChild("OwnerSignPost")
		local gui = sp and sp:FindFirstChild("SignGui")
		if gui and gui:FindFirstChild("Frame") then
			gui.Frame.Title.Text = "BASE #" .. tostring(base:GetAttribute("BaseIndex"))
			gui.Frame.SubTitle.Text = "Libre"
		end
		local peds = base:FindFirstChild("Pedestals")
		if peds then for _, ped in ipairs(peds:GetChildren()) do local d = ped:FindFirstChild("DisplayModel"); if d then d:Destroy() end end end
		playerBases[player.UserId] = nil
	end
	EggBaseSystem.ClearCarrying(player)
end

function EggBaseSystem.ClearCarrying(player: Player)
	local c = carryingEgg[player.UserId]
	if c then if c.carryModel and c.carryModel.Parent then c.carryModel:Destroy() end; carryingEgg[player.UserId] = nil end
	player:SetAttribute("CarryingEggId", ""); player:SetAttribute("CarryingMutation", "")
end

function EggBaseSystem.AttachEggToPlayer(player: Player, eggId: string, mutationId: string, zoneRewardMult: number)
	EggBaseSystem.ClearCarrying(player)
	local char = player.Character; local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local eggCfg = EggsConfig.Eggs[eggId]
	if not hrp or not eggCfg then return false end
	local carryModel = ModelBuilder.Build("eggs", eggId, { scaleMultiplier = 0.55, anchored = false, rarity = eggCfg.rarity, mutation = mutationId })
	carryModel.Name = "CarriedEgg"
	for _, p in ipairs(carryModel:GetDescendants()) do if p:IsA("BasePart") then p.Massless = true; p.CanCollide = false end end
	local root = carryModel.PrimaryPart
	carryModel:PivotTo(hrp.CFrame * CFrame.new(0, 3.6, 0.8)); carryModel.Parent = char
	local w = Instance.new("WeldConstraint"); w.Part0 = hrp; w.Part1 = root; w.Parent = root
	carryingEgg[player.UserId] = { eggId = eggId, petId = eggCfg.petId, mutation = mutationId, zoneRewardMult = zoneRewardMult or 1, carryModel = carryModel }
	player:SetAttribute("CarryingEggId", eggId); player:SetAttribute("CarryingMutation", mutationId)
	return true
end

function EggBaseSystem.SpawnDroppedEgg(eggId: string, mutationId: string, worldPos: Vector3, zoneId: number?, zoneRewardMult: number?)
	local world = workspace:FindFirstChild("GameWorld")
	local dropFolder = world and world:FindFirstChild("DroppedEggs")
	local eggCfg = EggsConfig.Eggs[eggId]
	if not dropFolder or not eggCfg then return end
	local mutCfg = MutationsConfig.List[mutationId] or MutationsConfig.List.Normal
	local zm = zoneRewardMult or 1
	local petCfg = PetsConfig.Pets[eggCfg.petId]
	local capVal = math.floor((petCfg and petCfg.captureBonus or 20) * zm * mutCfg.multiplier)

	local model = ModelBuilder.Build("eggs", eggId, { anchored = true, rarity = eggCfg.rarity, mutation = mutationId })
	model.Name = "Drop_" .. eggId
	local root = model.PrimaryPart
	model:PivotTo(CFrame.new(worldPos.X, root and (root.Size.Y * 0.5) or 1.6, worldPos.Z))
	model.Parent = dropFolder
	local title = mutationId == "Normal" and eggCfg.name or string.format("[%s x%d] %s", mutCfg.label, mutCfg.multiplier, eggCfg.name)
	createEggLabel(root, title, "Valeur capture : +" .. FormatUtil.Number(capVal) .. " 💰", mutationId == "Normal" and RaritiesConfig.Tiers[eggCfg.rarity].color or mutCfg.color)
	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Ramasser l'œuf"; prompt.ObjectText = title; prompt.HoldDuration = 0.2; prompt.MaxActivationDistance = 12; prompt.Parent = root
	activeDrops[model] = { eggId = eggId, petId = eggCfg.petId, mutation = mutationId, zoneRewardMult = zm, createdAt = os.clock() }

	prompt.Triggered:Connect(function(player)
		if not activeDrops[model] then return end
		if carryingEgg[player.UserId] then
			if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(player, "Tu portes déjà un œuf ! Ramène-le à ta base d'abord.", Color3.fromRGB(255, 184, 48)) end
			return
		end
		local d = activeDrops[model]; activeDrops[model] = nil; model:Destroy()
		EggBaseSystem.AttachEggToPlayer(player, d.eggId, d.mutation, d.zoneRewardMult)
		if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(player, "Œuf ramassé ! Cours le sécuriser dans ton nid de Base !", mutCfg.color) end
	end)
	task.delay(90, function() if activeDrops[model] then activeDrops[model] = nil; if model.Parent then model:Destroy() end end end)
end

function EggBaseSystem.RefreshBaseVisuals(player: Player)
	local base = playerBases[player.UserId]; local profile = DataManager.GetProfile(player)
	local pedestals = base and base:FindFirstChild("Pedestals")
	if not pedestals or not profile then return end
	local now = os.time()
	for _, slot in ipairs(profile.baseSlots) do
		local ped = pedestals:FindFirstChild("Slot_" .. slot.slotIndex)
		if ped then
			local old = ped:FindFirstChild("DisplayModel"); if old then old:Destroy() end
			if slot.state == "egg" and slot.eggId then
				local eggCfg = EggsConfig.Eggs[slot.eggId]; local mutCfg = MutationsConfig.List[slot.mutation or "Normal"]
				local m = ModelBuilder.Build("eggs", slot.eggId, { scaleMultiplier = 0.62, anchored = true, rarity = eggCfg.rarity, mutation = slot.mutation })
				m.Name = "DisplayModel"
				local h = m.PrimaryPart and m.PrimaryPart.Size.Y or 2
				m:PivotTo(ped.CFrame * CFrame.new(0, ped.Size.Y * 0.5 + h * 0.5, 0)); m.Parent = ped
				createEggLabel(m.PrimaryPart, eggCfg.name, "Éclosion : " .. math.max(0, (slot.hatchEndTime or now) - now) .. "s • " .. mutCfg.label, mutCfg.color)
			elseif slot.state == "pet" and slot.petId then
				local petCfg = PetsConfig.Pets[slot.petId]; local mutCfg = MutationsConfig.List[slot.mutation or "Normal"]
				local zm = slot.zoneRewardMult or 1
				local m = ModelBuilder.Build("pets", slot.petId, { scaleMultiplier = 0.62, anchored = true, rarity = petCfg.rarity, mutation = slot.mutation })
				m.Name = "DisplayModel"
				local h = m.PrimaryPart and m.PrimaryPart.Size.Y or 2
				m:PivotTo(ped.CFrame * CFrame.new(0, ped.Size.Y * 0.5 + h * 0.5, 0)); m.Parent = ped
				local inc = math.floor(petCfg.incomePerSec * zm * mutCfg.multiplier)
				local lbl = slot.mutation == "Normal" and petCfg.name or string.format("[%s] %s", mutCfg.label, petCfg.name)
				createEggLabel(m.PrimaryPart, lbl, "+" .. FormatUtil.Number(inc) .. " 💰/s", slot.mutation == "Normal" and RaritiesConfig.Tiers[petCfg.rarity].color or mutCfg.color)
			end
		end
	end
end

function EggBaseSystem.DepositCarriedEgg(player: Player): (boolean, string)
	local carry = carryingEgg[player.UserId]
	if not carry then return false, "Tu ne portes aucun œuf !" end
	local profile = DataManager.GetProfile(player)
	if not profile then return false, "Profil non chargé" end
	local freeSlot = nil
	for _, slot in ipairs(profile.baseSlots) do if slot.state == "empty" then freeSlot = slot; break end end
	if not freeSlot then return false, "Ta base est pleine (8/8) ! Retire un pet depuis l'Inventaire." end

	local finalMut = carry.mutation or "Normal"
	local forcedTag = ""
	if profile.pendingMutation and profile.pendingMutation ~= "" and MutationsConfig.List[profile.pendingMutation] then
		local pm = profile.pendingMutation
		if (profile.mutationPotions[pm] or 0) > 0 then
			profile.mutationPotions[pm] -= 1
			finalMut = pm
			forcedTag = " (Potion Forcée !)"
		end
		profile.pendingMutation = ""
	end

	local eggCfg = EggsConfig.Eggs[carry.eggId]
	local petCfg = PetsConfig.Pets[carry.petId]
	local mutCfg = MutationsConfig.List[finalMut]
	local zm = carry.zoneRewardMult or 1
	local captureCoins = math.floor((petCfg.captureBonus or 20) * zm * mutCfg.multiplier)
	profile.coins += captureCoins

	freeSlot.state = "egg"; freeSlot.eggId = carry.eggId; freeSlot.petId = carry.petId
	freeSlot.mutation = finalMut; freeSlot.zoneRewardMult = zm; freeSlot.hatchEndTime = os.time() + eggCfg.hatchTime
	local isNew = DataManager.UnlockPetInIndex(player, carry.petId)
	EggBaseSystem.ClearCarrying(player); EggBaseSystem.RefreshBaseVisuals(player); DataManager.SyncClient(player)

	if finalMut == "UltraSecret" and Remotes and Remotes:FindFirstChild("GlobalAnnouncement") then
		Remotes.GlobalAnnouncement:FireAllClients({
			title = "🏆 ŒUF ULTRA SECRET SÉCURISÉ (x100) !",
			body = string.format("%s a sécurisé un Œuf %s ULTRA SECRET (+%s 💰) !", player.Name, petCfg.name, FormatUtil.Number(captureCoins)),
			color = mutCfg.color,
		})
	end
	return true, string.format("Œuf %s sécurisé%s : +%s 💰 !%s", petCfg.name, forcedTag, FormatUtil.Number(captureCoins), isNew and " NOUVEAU INDEX !" or "")
end

function EggBaseSystem.ApplyMutationToSlot(player: Player, slotIndex: number, mutationId: string, payWithCoins: boolean?): (boolean, string)
	local profile = DataManager.GetProfile(player); local mutCfg = MutationsConfig.List[mutationId]
	if not profile or not mutCfg or mutationId == "Normal" then return false, "Mutation invalide" end
	local slot = profile.baseSlots[slotIndex]
	if not slot or slot.state == "empty" then return false, "Cet emplacement de base est vide" end
	if slot.uid then
		local item = DataManager.FindInventoryItem(profile, slot.uid)
		if item and item.locked then return false, "Ce pet est verrouillé dans un duel PvP !" end
	end

	if payWithCoins then
		if profile.coins < mutCfg.enchantCost then
			return false, "Coins insuffisants (" .. FormatUtil.Number(mutCfg.enchantCost) .. " requis)"
		end
		profile.coins -= mutCfg.enchantCost
	else
		local count = profile.mutationPotions[mutationId] or 0
		if count <= 0 then return false, "Tu n'as pas de potion " .. mutCfg.label end
		profile.mutationPotions[mutationId] = count - 1
	end

	if slot.uid then
		local item = DataManager.FindInventoryItem(profile, slot.uid)
		if item then item.mutation = mutationId end
	end
	slot.mutation = mutationId
	EggBaseSystem.RefreshBaseVisuals(player); DataManager.SyncClient(player)
	return true, "Mutation " .. mutCfg.label .. " (x" .. mutCfg.multiplier .. ") appliquée sur le socle #" .. slotIndex .. " !"
end

function EggBaseSystem.DirectEnchantInventory(player: Player, uid: string, mutationId: string): (boolean, string)
	local profile = DataManager.GetProfile(player); local mutCfg = MutationsConfig.List[mutationId]
	if not profile or not mutCfg or mutationId == "Normal" then return false, "Mutation invalide" end
	local item = DataManager.FindInventoryItem(profile, uid)
	if not item then return false, "Pet introuvable" end
	if item.locked then return false, "Ce pet est verrouillé en PvP !" end
	if profile.coins < mutCfg.enchantCost then
		return false, "Coins insuffisants (" .. FormatUtil.Number(mutCfg.enchantCost) .. " requis)"
	end
	profile.coins -= mutCfg.enchantCost
	item.mutation = mutationId
	for _, s in ipairs(profile.baseSlots) do
		if s.uid == uid then s.mutation = mutationId end
	end
	EggBaseSystem.RefreshBaseVisuals(player); DataManager.SyncClient(player)
	return true, "Enchantement direct : " .. mutCfg.label .. " (x" .. mutCfg.multiplier .. ") !"
end

function EggBaseSystem.ClearBaseSlot(player: Player, slotIndex: number): (boolean, string)
	local profile = DataManager.GetProfile(player); local slot = profile and profile.baseSlots[slotIndex]
	if not slot or slot.state == "empty" then return false, "Emplacement déjà vide" end
	if slot.state == "egg" then return false, "Attends la fin de l'éclosion !" end
	slot.state = "empty"; slot.eggId = nil; slot.petId = nil; slot.mutation = nil; slot.uid = nil; slot.zoneRewardMult = nil
	EggBaseSystem.RefreshBaseVisuals(player); DataManager.SyncClient(player)
	return true, "Pet retiré du socle (conservé dans ton inventaire)."
end

function EggBaseSystem.EquipPetToBaseSlot(player: Player, uid: string): (boolean, string)
	local profile = DataManager.GetProfile(player); local item = profile and DataManager.FindInventoryItem(profile, uid)
	if not item then return false, "Pet introuvable" end
	if item.locked then return false, "Ce pet est verrouillé en PvP" end
	for _, s in ipairs(profile.baseSlots) do if s.uid == uid then return false, "Déjà placé dans ta base !" end end
	for _, s in ipairs(profile.baseSlots) do
		if s.state == "empty" then
			s.state = "pet"; s.petId = item.petId; s.mutation = item.mutation; s.zoneRewardMult = item.zoneRewardMult or 1; s.uid = item.uid
			EggBaseSystem.RefreshBaseVisuals(player); DataManager.SyncClient(player)
			return true, "Pet placé sur ta base !"
		end
	end
	return false, "Ta base est pleine (8/8) !"
end

function EggBaseSystem.RemovePetByUIDFromBase(player: Player, uid: string)
	local profile = DataManager.GetProfile(player); if not profile then return end
	local changed = false
	for _, s in ipairs(profile.baseSlots) do
		if s.uid == uid then s.state = "empty"; s.eggId = nil; s.petId = nil; s.mutation = nil; s.uid = nil; s.zoneRewardMult = nil; changed = true end
	end
	if changed then EggBaseSystem.RefreshBaseVisuals(player) end
end

function EggBaseSystem.Init(deps)
	DataManager = deps.DataManager; Remotes = deps.Remotes
	local world = workspace:FindFirstChild("GameWorld")
	local bases = world and world:FindFirstChild("PlayerBases")
	if bases then
		for _, base in ipairs(bases:GetChildren()) do
			local depPad = base:FindFirstChild("DepositPad")
			local prompt = depPad and depPad:FindFirstChild("DepositEggPrompt")
			if prompt then
				prompt.Triggered:Connect(function(player)
					if base:GetAttribute("OwnerUserId") ~= player.UserId then
						if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(player, "Ce n'est pas ta base ! Va sur ton nid personnel.", Color3.fromRGB(255, 71, 87)) end
						return
					end
					local ok, msg = EggBaseSystem.DepositCarriedEgg(player)
					if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(player, msg, ok and Color3.fromRGB(46, 229, 125) or Color3.fromRGB(255, 184, 48)) end
				end)
			end
		end
	end
	task.spawn(function()
		while true do
			task.wait(1); local now = os.time()
			for _, player in ipairs(Players:GetPlayers()) do
				local profile = DataManager.GetProfile(player)
				if profile then
					local changed = false; local base = playerBases[player.UserId]; local peds = base and base:FindFirstChild("Pedestals")
					for _, slot in ipairs(profile.baseSlots) do
						if slot.state == "egg" and slot.hatchEndTime then
							local rem = slot.hatchEndTime - now
							if rem <= 0 then
								local item = DataManager.AddPetToInventory(player, slot.petId, slot.mutation or "Normal", slot.zoneRewardMult or 1)
								slot.state = "pet"; slot.uid = item and item.uid or nil; slot.hatchEndTime = nil; changed = true
								if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(player, "🐣 Éclosion : " .. PetsConfig.Pets[slot.petId].name .. " génère des pièces !", Color3.fromRGB(46, 229, 125)) end
							elseif peds then
								local ped = peds:FindFirstChild("Slot_" .. slot.slotIndex)
								local dm = ped and ped:FindFirstChild("DisplayModel")
								local lbl = dm and dm.PrimaryPart and dm.PrimaryPart:FindFirstChild("EggLabel")
								if lbl and lbl:FindFirstChild("Frame") and lbl.Frame:FindFirstChild("Sub") then
									lbl.Frame.Sub.Text = "Éclosion : " .. rem .. "s • " .. MutationsConfig.List[slot.mutation or "Normal"].label
								end
							end
						end
					end
					local inc = DataManager.GetTotalIncomePerSec(profile)
					if inc > 0 then profile.coins += inc end
					if changed then EggBaseSystem.RefreshBaseVisuals(player) end
					DataManager.SyncClient(player)
				end
			end
		end
	end)
end
return EggBaseSystem
