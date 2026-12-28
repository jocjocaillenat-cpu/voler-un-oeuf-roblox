local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SwordsConfig = require(ReplicatedStorage.Config.SwordsConfig)
local HalosConfig = require(ReplicatedStorage.Config.HalosConfig)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)
local ModelBuilder = require(ReplicatedStorage.Shared.ModelBuilder)
local FormatUtil = require(ReplicatedStorage.Shared.FormatUtil)

local ShopAndHaloSystem = {}
local DataManager, Remotes
local shopState = { nextResetTime = os.time() + MutationsConfig.ShopRotationSeconds, stock = {} }

local function rollShopStock()
	local newStock = {}
	local offerChances = { Gold = 1.00, Diamond = 0.90, Emerald = 0.72, Void = 0.50, Rainbow = 0.35, Glitched = 0.18, UltraSecret = 0.08 }
	for _, mutId in ipairs(MutationsConfig.Order) do
		if mutId ~= "Normal" then
			local m = MutationsConfig.List[mutId]
			if math.random() <= (offerChances[mutId] or 0.5) then
				table.insert(newStock, { id = mutId, label = m.label, multiplier = m.multiplier, cost = m.shopCost, enchantCost = m.enchantCost, remaining = math.random(1, math.max(1, m.maxShopStock)) })
			end
		end
	end
	shopState.stock = newStock
	shopState.nextResetTime = os.time() + MutationsConfig.ShopRotationSeconds
end

function ShopAndHaloSystem.GetMutationShopSnapshot()
	return { remainingSeconds = math.max(0, shopState.nextResetTime - os.time()), stock = shopState.stock }
end

function ShopAndHaloSystem.BroadcastMutationShop()
	local snap = ShopAndHaloSystem.GetMutationShopSnapshot()
	if Remotes and Remotes:FindFirstChild("MutationShopSync") then Remotes.MutationShopSync:FireAllClients(snap) end
	local world = workspace:FindFirstChild("GameWorld")
	local mShop = world and world:FindFirstChild("SafeHub") and world.SafeHub:FindFirstChild("MutationShop3D")
	local watch = mShop and mShop:FindFirstChild("SkyStopwatchCore")
	local sign = watch and watch:FindFirstChild("MutationTimerSign")
	if sign and sign:FindFirstChild("Frame") and sign.Frame:FindFirstChild("SubTitle") then
		sign.Frame.SubTitle.Text = FormatUtil.Timer(snap.remainingSeconds)
	end
end

function ShopAndHaloSystem.EquipSword(player: Player)
	local profile = DataManager.GetProfile(player)
	local bp = player:FindFirstChildOfClass("Backpack")
	if not profile or not bp then return end
	local char = player.Character
	for _, container in ipairs({ bp, char }) do
		if container then
			for _, ch in ipairs(container:GetChildren()) do
				if ch:IsA("Tool") and ch:GetAttribute("SwordTier") then ch:Destroy() end
			end
		end
	end
	local upgPower = (profile.swordUpgrades.damage or 0) + (profile.swordUpgrades.speed or 0) + (profile.swordUpgrades.crit or 0)
	local tool = ModelBuilder.BuildSwordTool(profile.swordTier, upgPower)
	tool.Parent = bp
	if char then
		local hum = char:FindFirstChildOfClass("Humanoid")
		if hum then hum:EquipTool(tool) end
	end
end

function ShopAndHaloSystem.ApplyHalo(player: Player)
	local profile = DataManager.GetProfile(player)
	local char = player.Character
	if not profile or not char then return end
	local head = char:FindFirstChild("Head")
	local hum = char:FindFirstChildOfClass("Humanoid")
	local old = char:FindFirstChild("EquippedHalo"); if old then old:Destroy() end
	local tier = profile.equippedHalo or 0
	if hum then hum.WalkSpeed = HalosConfig.GetWalkSpeed(tier) end
	if tier > 0 and head then
		local hm = ModelBuilder.BuildHaloModel(tier)
		local root = hm.PrimaryPart
		hm:PivotTo(head.CFrame * CFrame.new(0, 1.55, 0)); hm.Parent = char
		local w = Instance.new("WeldConstraint"); w.Part0 = head; w.Part1 = root; w.Parent = root
	end
end

function ShopAndHaloSystem.BuyNextSwordTier(player: Player): (boolean, string)
	local profile = DataManager.GetProfile(player)
	if not profile then return false, "Profil introuvable" end
	local nextTier = profile.swordTier + 1
	local sw = SwordsConfig.Tiers[nextTier]
	if not sw then return false, "Tu possèdes déjà l'épée ultime (7/7) !" end
	if profile.coins < sw.cost then return false, "Il te manque " .. FormatUtil.Number(sw.cost - profile.coins) .. " pièces !" end
	profile.coins -= sw.cost; profile.swordTier = nextTier
	ShopAndHaloSystem.EquipSword(player); DataManager.SyncClient(player)
	return true, "Nouvelle épée forgée : " .. sw.name .. " !"
end

function ShopAndHaloSystem.BuySwordUpgrade(player: Player, statKey: string): (boolean, string)
	local profile = DataManager.GetProfile(player)
	local upg = SwordsConfig.Upgrades[statKey]
	if not profile or not upg then return false, "Amélioration invalide" end
	local curLvl = profile.swordUpgrades[statKey] or 0
	if curLvl >= upg.maxLevel then return false, "Niveau max atteint !" end
	local cost = math.floor(upg.baseCost * (upg.growth ^ curLvl))
	if profile.coins < cost then return false, "Pièces insuffisantes (" .. FormatUtil.Number(cost) .. " requis)" end
	profile.coins -= cost; profile.swordUpgrades[statKey] = curLvl + 1
	ShopAndHaloSystem.EquipSword(player)
	DataManager.SyncClient(player)
	return true, upg.label .. " → Niv. " .. tostring(curLvl + 1) .. " !"
end

function ShopAndHaloSystem.BuyOrEquipHalo(player: Player, tier: number): (boolean, string)
	local profile = DataManager.GetProfile(player)
	local hl = HalosConfig.Tiers[tier]
	if not profile or not hl then return false, "Auréole invalide" end
	if tier <= (profile.haloTier or 0) then
		profile.equippedHalo = (profile.equippedHalo == tier) and 0 or tier
		ShopAndHaloSystem.ApplyHalo(player); DataManager.SyncClient(player)
		return true, profile.equippedHalo > 0 and (hl.name .. " équipée (+Vitesse) !") or "Auréole retirée."
	end
	if tier ~= (profile.haloTier or 0) + 1 then return false, "Débloque d'abord le palier d'auréole précédent !" end
	if profile.coins < hl.cost then return false, "Pièces insuffisantes (" .. FormatUtil.Number(hl.cost) .. " requis)" end
	profile.coins -= hl.cost; profile.haloTier = tier; profile.equippedHalo = tier
	ShopAndHaloSystem.ApplyHalo(player); DataManager.SyncClient(player)
	return true, hl.name .. " achetée et équipée (WalkSpeed +" .. hl.walkSpeedBonus .. ") !"
end

function ShopAndHaloSystem.BuyMutationPotion(player: Player, mutationId: string): (boolean, string)
	local profile = DataManager.GetProfile(player)
	if not profile then return false, "Profil introuvable" end
	local entry = nil
	for _, item in ipairs(shopState.stock) do if item.id == mutationId then entry = item; break end end
	if not entry or entry.remaining <= 0 then return false, "Rupture de stock ! Attends la prochaine rotation." end
	if profile.coins < entry.cost then return false, "Pièces insuffisantes (" .. FormatUtil.Number(entry.cost) .. " requis)" end
	profile.coins -= entry.cost; entry.remaining -= 1
	profile.mutationPotions[mutationId] = (profile.mutationPotions[mutationId] or 0) + 1
	DataManager.SyncClient(player); ShopAndHaloSystem.BroadcastMutationShop()
	return true, "Potion " .. entry.label .. " achetée ! Active-la pour le prochain œuf ou applique-la en base."
end

function ShopAndHaloSystem.SetPendingMutation(player: Player, mutationId: string): (boolean, string)
	local profile = DataManager.GetProfile(player)
	if not profile then return false, "Profil introuvable" end
	if mutationId == "" then
		profile.pendingMutation = ""; DataManager.SyncClient(player); return true, "Potion forcée désactivée."
	end
	local mut = MutationsConfig.List[mutationId]
	if not mut or (profile.mutationPotions[mutationId] or 0) <= 0 then return false, "Tu ne possèdes pas cette potion !" end
	profile.pendingMutation = mutationId
	DataManager.SyncClient(player)
	return true, "Prochain œuf sécurisé garanti en " .. mut.label .. " (x" .. mut.multiplier .. ") !"
end

function ShopAndHaloSystem.Init(deps)
	DataManager = deps.DataManager; Remotes = deps.Remotes
	rollShopStock(); ShopAndHaloSystem.BroadcastMutationShop()
	task.spawn(function()
		while true do
			task.wait(1)
			if os.time() >= shopState.nextResetTime then
				rollShopStock()
				if Remotes and Remotes:FindFirstChild("GlobalAnnouncement") then
					Remotes.GlobalAnnouncement:FireAllClients({
						title = "🔄 SHOP DE MUTATIONS RENOUVELÉ !",
						body = "Nouveau stock de potions & enchantements au Hub (5:00) !",
						color = Color3.fromRGB(82, 244, 255),
					})
				end
			end
			ShopAndHaloSystem.BroadcastMutationShop()
		end
	end)
end
return ShopAndHaloSystem
