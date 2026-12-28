local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PetsConfig = require(ReplicatedStorage.Config.PetsConfig)
local RaritiesConfig = require(ReplicatedStorage.Config.RaritiesConfig)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)

local DataManager = {}
DataManager.Profiles = {}
local STORE_NAME = "VolerUnOeuf_Planet9_v2"
local storeOk, playerStore = pcall(function() return DataStoreService:GetDataStore(STORE_NAME) end)
local BASE_SLOT_COUNT = 8

local function createDefaultProfile()
	local slots = {}
	for i = 1, BASE_SLOT_COUNT do slots[i] = { slotIndex = i, state = "empty" } end
	return {
		coins = 150, swordTier = 1, swordUpgrades = { damage = 0, speed = 0, range = 0, crit = 0 },
		haloTier = 0, equippedHalo = 0, discovered = {}, claimedRarities = {}, claimedMilestones = {},
		inventory = {}, baseSlots = slots, mutationPotions = {}, pendingMutation = "", pvpWins = 0, pvpLosses = 0,
	}
end

local function reconcile(data)
	local def = createDefaultProfile()
	if type(data) ~= "table" then return def end
	for k, v in pairs(def) do if data[k] == nil then data[k] = v end end
	if type(data.swordUpgrades) ~= "table" then data.swordUpgrades = def.swordUpgrades end
	if data.swordUpgrades.crit == nil then data.swordUpgrades.crit = 0 end
	if type(data.baseSlots) ~= "table" or #data.baseSlots < BASE_SLOT_COUNT then
		data.baseSlots = data.baseSlots or {}
		for i = 1, BASE_SLOT_COUNT do if not data.baseSlots[i] then data.baseSlots[i] = { slotIndex = i, state = "empty" } end end
	end
	for _, item in ipairs(data.inventory) do item.locked = false end
	return data
end

function DataManager.GenerateUID(): string return HttpService:GenerateGUID(false) end
function DataManager.GetProfile(player: Player) return DataManager.Profiles[player.UserId] end
function DataManager.CountDiscovered(profile): number local n = 0; for _ in pairs(profile.discovered) do n += 1 end; return n end

function DataManager.GetTotalIncomePerSec(profile): number
	local total = 0
	for _, slot in ipairs(profile.baseSlots) do
		if slot.state == "pet" and slot.petId then
			local pet = PetsConfig.Pets[slot.petId]
			local mut = MutationsConfig.List[slot.mutation or "Normal"]
			local zm = slot.zoneRewardMult or 1
			if pet and mut then total += math.floor(pet.incomePerSec * zm * mut.multiplier) end
		end
	end
	return total
end

function DataManager.UpdateLeaderstats(player: Player)
	local profile = DataManager.Profiles[player.UserId]
	if not profile then return end
	local ls = player:FindFirstChild("leaderstats")
	if not ls then ls = Instance.new("Folder"); ls.Name = "leaderstats"; ls.Parent = player end
	local function setInt(name, val)
		local obj = ls:FindFirstChild(name)
		if not obj then obj = Instance.new("IntValue"); obj.Name = name; obj.Parent = ls end
		obj.Value = math.floor(val)
	end
	setInt("Pièces", profile.coins); setInt("Index", DataManager.CountDiscovered(profile)); setInt("PvP", profile.pvpWins)
end

function DataManager.SyncClient(player: Player)
	local profile = DataManager.Profiles[player.UserId]
	if not profile then return end
	DataManager.UpdateLeaderstats(player)
	local remotes = ReplicatedStorage:FindFirstChild("Remotes")
	local syncEvt = remotes and remotes:FindFirstChild("StateSync")
	if syncEvt then
		syncEvt:FireClient(player, {
			coins = profile.coins, incomePerSec = DataManager.GetTotalIncomePerSec(profile),
			swordTier = profile.swordTier, swordUpgrades = profile.swordUpgrades,
			haloTier = profile.haloTier, equippedHalo = profile.equippedHalo,
			discovered = profile.discovered, claimedRarities = profile.claimedRarities,
			claimedMilestones = profile.claimedMilestones, inventory = profile.inventory,
			baseSlots = profile.baseSlots, mutationPotions = profile.mutationPotions,
			pendingMutation = profile.pendingMutation or "", pvpWins = profile.pvpWins,
		})
	end
end

function DataManager.LoadPlayer(player: Player)
	local key = "User_" .. tostring(player.UserId)
	local loaded = nil
	if storeOk and playerStore then
		local ok, res = pcall(function() return playerStore:GetAsync(key) end)
		if ok then loaded = res end
	end
	local profile = reconcile(loaded)
	DataManager.Profiles[player.UserId] = profile
	DataManager.UpdateLeaderstats(player)
	return profile
end

function DataManager.SavePlayer(player: Player)
	local profile = DataManager.Profiles[player.UserId]
	if not profile or not (storeOk and playerStore) then return end
	local key = "User_" .. tostring(player.UserId)
	local copy = HttpService:JSONDecode(HttpService:JSONEncode(profile))
	for _, item in ipairs(copy.inventory) do item.locked = false end
	pcall(function() playerStore:SetAsync(key, copy, { player.UserId }) end)
end

function DataManager.UnlockPetInIndex(player: Player, petId: string): boolean
	local profile = DataManager.GetProfile(player)
	if not profile or not PetsConfig.Pets[petId] then return false end
	if not profile.discovered[petId] then profile.discovered[petId] = true; return true end
	return false
end

function DataManager.AddPetToInventory(player: Player, petId: string, mutationId: string, zoneRewardMult: number?)
	local profile = DataManager.GetProfile(player)
	if not profile then return nil end
	local item = { uid = DataManager.GenerateUID(), petId = petId, mutation = mutationId or "Normal", zoneRewardMult = zoneRewardMult or 1, locked = false }
	table.insert(profile.inventory, item)
	DataManager.UnlockPetInIndex(player, petId)
	return item
end

function DataManager.FindInventoryItem(profile, uid: string)
	for idx, item in ipairs(profile.inventory) do if item.uid == uid then return item, idx end end
	return nil, nil
end

function DataManager.ClaimRarityReward(player: Player, rarityId: string): (boolean, string)
	local profile = DataManager.GetProfile(player)
	local tier = RaritiesConfig.Tiers[rarityId]
	if not profile or not tier then return false, "Rareté invalide" end
	if profile.claimedRarities[rarityId] then return false, "Déjà réclamée" end
	for petId, pet in pairs(PetsConfig.Pets) do
		if pet.rarity == rarityId and not profile.discovered[petId] then return false, "Il manque encore des pets de cette rareté" end
	end
	profile.claimedRarities[rarityId] = true; profile.coins += tier.completionReward; DataManager.SyncClient(player)
	return true, "Récompense de rareté +" .. tostring(tier.completionReward) .. " pièces !"
end

function DataManager.ClaimMilestoneReward(player: Player, milestoneCount: number): (boolean, string)
	local profile = DataManager.GetProfile(player)
	if not profile then return false, "Profil introuvable" end
	local target = nil
	for _, m in ipairs(RaritiesConfig.IndexMilestones) do if m.count == milestoneCount then target = m; break end end
	if not target then return false, "Palier invalide" end
	local k = tostring(milestoneCount)
	if profile.claimedMilestones[k] then return false, "Déjà réclamé" end
	if DataManager.CountDiscovered(profile) < milestoneCount then return false, "Pas assez de pets découverts" end
	profile.claimedMilestones[k] = true; profile.coins += target.reward; DataManager.SyncClient(player)
	return true, "Palier Index débloqué : +" .. tostring(target.reward) .. " pièces !"
end

task.spawn(function() while true do task.wait(90); for _, p in ipairs(Players:GetPlayers()) do DataManager.SavePlayer(p) end end end)
game:BindToClose(function() for _, p in ipairs(Players:GetPlayers()) do DataManager.SavePlayer(p) end end)
return DataManager
