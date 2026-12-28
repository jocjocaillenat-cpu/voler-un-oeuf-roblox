local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local remotes = ReplicatedStorage:FindFirstChild("Remotes")
if not remotes then remotes = Instance.new("Folder"); remotes.Name = "Remotes"; remotes.Parent = ReplicatedStorage end
local function ensureRemote(cls, name)
	local r = remotes:FindFirstChild(name)
	if not r then r = Instance.new(cls); r.Name = name; r.Parent = remotes end
	return r
end

local StateSync = ensureRemote("RemoteEvent", "StateSync")
local MutationShopSync = ensureRemote("RemoteEvent", "MutationShopSync")
local PvPSync = ensureRemote("RemoteEvent", "PvPSync")
local SwordSwing = ensureRemote("RemoteEvent", "SwordSwing")
local CombatFX = ensureRemote("RemoteEvent", "CombatFX")
local GlobalAnnouncement = ensureRemote("RemoteEvent", "GlobalAnnouncement")
local Toast = ensureRemote("RemoteEvent", "Toast")
local OpenUI = ensureRemote("RemoteEvent", "OpenUI")
local ActionRequest = ensureRemote("RemoteFunction", "ActionRequest")

local Systems = ServerScriptService.Systems
local WorldBuilder = require(Systems.WorldBuilder)
local DataManager = require(Systems.DataManager)
local EggBaseSystem = require(Systems.EggBaseSystem)
local ShopAndHaloSystem = require(Systems.ShopAndHaloSystem)
local PvPArenaSystem = require(Systems.PvPArenaSystem)
local ZoneCombatSystem = require(Systems.ZoneCombatSystem)

if not workspace:FindFirstChild("GameWorld") then WorldBuilder.BuildAll() end

local deps = { DataManager = DataManager, EggBaseSystem = EggBaseSystem, ShopAndHaloSystem = ShopAndHaloSystem, PvPArenaSystem = PvPArenaSystem, Remotes = remotes }
EggBaseSystem.Init(deps); ShopAndHaloSystem.Init(deps); PvPArenaSystem.Init(deps); ZoneCombatSystem.Init(deps)

local world = workspace:FindFirstChild("GameWorld")
local hub = world and world:FindFirstChild("SafeHub")
local arena = world and world:FindFirstChild("PvPArena")
if hub then
	local swBooth = hub:FindFirstChild("SwordArmory3D") and hub.SwordArmory3D:FindFirstChild("SwordShopBooth")
	if swBooth and swBooth:FindFirstChild("OpenSwordShop") then swBooth.OpenSwordShop.Triggered:Connect(function(p) OpenUI:FireClient(p, "Shop") end) end
	local mutBooth = hub:FindFirstChild("MutationShop3D") and hub.MutationShop3D:FindFirstChild("MutationShopBooth")
	if mutBooth and mutBooth:FindFirstChild("OpenMutationShop") then mutBooth.OpenMutationShop.Triggered:Connect(function(p) OpenUI:FireClient(p, "Mutations") end) end
	local hlBooth = hub:FindFirstChild("HaloAltar3D") and hub.HaloAltar3D:FindFirstChild("HaloShopBooth")
	if hlBooth and hlBooth:FindFirstChild("OpenHaloShop") then hlBooth.OpenHaloShop.Triggered:Connect(function(p) OpenUI:FireClient(p, "Halos") end) end
end
if arena then
	local w = arena:FindFirstChild("WagerTerminal")
	if w and w:FindFirstChild("OpenPvPWager") then w.OpenPvPWager.Triggered:Connect(function(p) OpenUI:FireClient(p, "PvP") end) end
end

SwordSwing.OnServerEvent:Connect(function(player) ZoneCombatSystem.HandleSwordSwing(player) end)

ActionRequest.OnServerInvoke = function(player, action, payload)
	if action == "BuyNextSword" then return ShopAndHaloSystem.BuyNextSwordTier(player)
	elseif action == "UpgradeSword" then return ShopAndHaloSystem.BuySwordUpgrade(player, tostring(payload))
	elseif action == "BuyOrEquipHalo" then return ShopAndHaloSystem.BuyOrEquipHalo(player, tonumber(payload) or 0)
	elseif action == "BuyMutationPotion" then return ShopAndHaloSystem.BuyMutationPotion(player, tostring(payload))
	elseif action == "SetPendingMutation" then return ShopAndHaloSystem.SetPendingMutation(player, tostring(payload))
	elseif action == "ApplyMutation" and type(payload) == "table" then return EggBaseSystem.ApplyMutationToSlot(player, tonumber(payload.slotIndex) or 0, tostring(payload.mutationId), false)
	elseif action == "DirectEnchantSlot" and type(payload) == "table" then return EggBaseSystem.ApplyMutationToSlot(player, tonumber(payload.slotIndex) or 0, tostring(payload.mutationId), true)
	elseif action == "DirectEnchantInventory" and type(payload) == "table" then return EggBaseSystem.DirectEnchantInventory(player, tostring(payload.uid), tostring(payload.mutationId))
	elseif action == "ClearBaseSlot" then return EggBaseSystem.ClearBaseSlot(player, tonumber(payload) or 0)
	elseif action == "EquipPetToBase" then return EggBaseSystem.EquipPetToBaseSlot(player, tostring(payload))
	elseif action == "ClaimRarityReward" then return DataManager.ClaimRarityReward(player, tostring(payload))
	elseif action == "ClaimMilestoneReward" then return DataManager.ClaimMilestoneReward(player, tonumber(payload) or 0)
	elseif action == "TeleportToBase" then
		if PvPArenaSystem.IsInDuel(player) then return false, "Impossible pendant un duel PvP !" end
		local base = EggBaseSystem.GetPlayerBase(player)
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if base and base.PrimaryPart and hrp then hrp.CFrame = base.PrimaryPart.CFrame * CFrame.new(0, 5, 11); return true, "Téléporté à ta Base !" end
		return false, "Base introuvable"
	elseif action == "TeleportToPvP" then
		local hrp = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if hrp then hrp.CFrame = CFrame.new(0, 4, 82); return true, "Téléporté à l'Arène PvP !" end
		return false, "Personnage introuvable"
	elseif action == "PvPChallenge" then return PvPArenaSystem.ChallengePlayer(player, tonumber(payload) or 0)
	elseif action == "PvPSelectBet" then return PvPArenaSystem.SelectBet(player, tostring(payload))
	elseif action == "PvPToggleReady" then return PvPArenaSystem.ToggleReady(player)
	elseif action == "PvPCancel" then PvPArenaSystem.CancelSession(player.Name .. " a annulé"); return true, "Duel annulé"
	elseif action == "GetOnlinePlayers" then
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player then
				local prof = DataManager.GetProfile(p)
				table.insert(list, { userId = p.UserId, name = p.Name, petCount = prof and #prof.inventory or 0 })
			end
		end
		return true, list
	end
	return false, "Action inconnue"
end

local function setupPlayer(player)
	DataManager.LoadPlayer(player); EggBaseSystem.AssignBase(player)
	player.CharacterAdded:Connect(function() task.wait(0.35); ShopAndHaloSystem.EquipSword(player); ShopAndHaloSystem.ApplyHalo(player) end)
	if player.Character then task.defer(function() ShopAndHaloSystem.EquipSword(player); ShopAndHaloSystem.ApplyHalo(player) end) end
	DataManager.SyncClient(player); MutationShopSync:FireClient(player, ShopAndHaloSystem.GetMutationShopSnapshot())
end

Players.PlayerAdded:Connect(setupPlayer)
for _, p in ipairs(Players:GetPlayers()) do task.spawn(setupPlayer, p) end
Players.PlayerRemoving:Connect(function(player) DataManager.SavePlayer(player); EggBaseSystem.ReleaseBase(player); DataManager.Profiles[player.UserId] = nil end)
print("[VolerUnOeuf Planet9 v2] MainServer initialized! Mixed-rarity zones + 3D Shops + Crit Combat ready.")
