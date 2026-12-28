local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PetsConfig = require(ReplicatedStorage.Config.PetsConfig)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)

local PvPArenaSystem = {}
local DataManager, EggBaseSystem, Remotes
local currentSession = nil

local function getArenaCFrames()
	local world = workspace:FindFirstChild("GameWorld")
	local arena = world and world:FindFirstChild("PvPArena")
	local hub = world and world:FindFirstChild("SafeHub")
	local s1 = arena and arena:FindFirstChild("DuelSpawn1")
	local s2 = arena and arena:FindFirstChild("DuelSpawn2")
	local hs = hub and hub:FindFirstChild("SpawnLocation")
	return (s1 and s1.CFrame + Vector3.new(0, 3.5, 0) or CFrame.new(-13, 6, 122)),
		(s2 and s2.CFrame + Vector3.new(0, 3.5, 0) or CFrame.new(13, 6, 122)),
		(hs and hs.CFrame + Vector3.new(0, 4, 0) or CFrame.new(0, 5, 12))
end

local function update3DVSBoards(headerText: string, bodyText: string)
	local world = workspace:FindFirstChild("GameWorld")
	local arena = world and world:FindFirstChild("PvPArena")
	if not arena then return end
	for _, bName in ipairs({ "VSBoard1", "VSBoard2" }) do
		local b = arena:FindFirstChild(bName)
		local sg = b and b:FindFirstChild("VSGui")
		local fr = sg and sg:FindFirstChild("Frame")
		if fr then
			if fr:FindFirstChild("Header") then fr.Header.Text = headerText end
			if fr:FindFirstChild("Matchup") then fr.Matchup.Text = bodyText end
		end
	end
end

local function describeBet(player, uid)
	if not player or not uid then return nil end
	local profile = DataManager.GetProfile(player)
	local item = profile and DataManager.FindInventoryItem(profile, uid)
	if not item then return nil end
	local pet = PetsConfig.Pets[item.petId]
	local mut = MutationsConfig.List[item.mutation or "Normal"]
	return { uid = item.uid, petId = item.petId, petName = pet and pet.name or item.petId, rarity = pet and pet.rarity or "Commun", mutation = item.mutation or "Normal", mutLabel = mut and mut.label or "Normal", multiplier = mut and mut.multiplier or 1 }
end

local function broadcastSession()
	if not Remotes or not Remotes:FindFirstChild("PvPSync") then return end
	if not currentSession then
		Remotes.PvPSync:FireAllClients(nil)
		update3DVSBoards("DUEL PvP — EN ATTENTE", "Joueur A  VS  Joueur B\nMise : 1 Pet chacun !")
		return
	end
	local b1, b2 = describeBet(currentSession.p1, currentSession.bet1), describeBet(currentSession.p2, currentSession.bet2)
	local payload = {
		state = currentSession.state, p1UserId = currentSession.p1.UserId, p1Name = currentSession.p1.Name,
		p2UserId = currentSession.p2.UserId, p2Name = currentSession.p2.Name,
		bet1 = b1, bet2 = b2, ready1 = currentSession.ready1, ready2 = currentSession.ready2,
		hp1 = currentSession.hp1, hp2 = currentSession.hp2,
	}
	update3DVSBoards(
		currentSession.state == "fighting" and "⚔️ DUEL EN COURS !" or "🤝 PARI EN NÉGOCIATION",
		string.format("%s (%s)\nVS\n%s (%s)",
			currentSession.p1.Name, b1 and b1.petName or "?",
			currentSession.p2.Name, b2 and b2.petName or "?")
	)
	Remotes.PvPSync:FireClient(currentSession.p1, payload); Remotes.PvPSync:FireClient(currentSession.p2, payload)
end

local function unlockSessionBets(sess)
	if not sess then return end
	for _, pair in ipairs({ { sess.p1, sess.bet1 }, { sess.p2, sess.bet2 } }) do
		local plr, uid = pair[1], pair[2]
		if plr and uid then
			local prof = DataManager.GetProfile(plr)
			if prof then
				local item = DataManager.FindInventoryItem(prof, uid); if item then item.locked = false end
				DataManager.SyncClient(plr)
			end
		end
	end
end

local function teleportPlayer(player, cf)
	local hrp = player and player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if hrp then hrp.CFrame = cf end
end

function PvPArenaSystem.CancelSession(reason: string)
	if not currentSession then return end
	local sess = currentSession; currentSession = nil
	unlockSessionBets(sess)
	local _, _, hubCF = getArenaCFrames()
	if sess.state == "fighting" then teleportPlayer(sess.p1, hubCF); teleportPlayer(sess.p2, hubCF) end
	update3DVSBoards("DUEL PvP — EN ATTENTE", "Joueur A  VS  Joueur B\nMise : 1 Pet chacun !")
	for _, p in ipairs({ sess.p1, sess.p2 }) do
		if p and p.Parent then
			if Remotes and Remotes:FindFirstChild("PvPSync") then Remotes.PvPSync:FireClient(p, nil) end
			if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(p, "Duel PvP annulé (" .. reason .. ") : pets remboursés.", Color3.fromRGB(255, 184, 48)) end
		end
	end
end

function PvPArenaSystem.IsInDuel(player: Player): boolean
	return currentSession ~= nil and currentSession.state == "fighting" and (currentSession.p1 == player or currentSession.p2 == player)
end

function PvPArenaSystem.ChallengePlayer(challenger: Player, targetUserId: number): (boolean, string)
	if currentSession then return false, "Un duel PvP est déjà en cours !" end
	local target = Players:GetPlayerByUserId(targetUserId)
	if not target or target == challenger then return false, "Adversaire invalide." end
	local p1P, p2P = DataManager.GetProfile(challenger), DataManager.GetProfile(target)
	if not p1P or #p1P.inventory == 0 then return false, "Tu dois posséder au moins 1 pet pour parier !" end
	if not p2P or #p2P.inventory == 0 then return false, target.Name .. " n'a aucun pet à parier !" end
	currentSession = { state = "negotiating", p1 = challenger, p2 = target, bet1 = nil, bet2 = nil, ready1 = false, ready2 = false, hp1 = 100, hp2 = 100 }
	broadcastSession()
	return true, "Session de pari PvP ouverte avec " .. target.Name .. " !"
end

function PvPArenaSystem.SelectBet(player: Player, uid: string): (boolean, string)
	if not currentSession or currentSession.state ~= "negotiating" then return false, "Aucune négociation PvP active" end
	if player ~= currentSession.p1 and player ~= currentSession.p2 then return false, "Non participant" end
	local profile = DataManager.GetProfile(player)
	local item = profile and DataManager.FindInventoryItem(profile, uid)
	if not item or item.locked then return false, "Pet invalide ou verrouillé" end
	if player == currentSession.p1 then currentSession.bet1 = uid else currentSession.bet2 = uid end
	currentSession.ready1 = false; currentSession.ready2 = false
	broadcastSession()
	return true, "Mise sélectionnée ! Les deux joueurs doivent confirmer."
end

function PvPArenaSystem.ToggleReady(player: Player): (boolean, string)
	if not currentSession or currentSession.state ~= "negotiating" then return false, "Aucune négociation active" end
	if not currentSession.bet1 or not currentSession.bet2 then return false, "Les deux joueurs doivent miser 1 pet !" end
	if player == currentSession.p1 then currentSession.ready1 = not currentSession.ready1
	elseif player == currentSession.p2 then currentSession.ready2 = not currentSession.ready2
	else return false, "Non participant" end
	if currentSession.ready1 and currentSession.ready2 then
		local prof1, prof2 = DataManager.GetProfile(currentSession.p1), DataManager.GetProfile(currentSession.p2)
		local i1 = prof1 and DataManager.FindInventoryItem(prof1, currentSession.bet1)
		local i2 = prof2 and DataManager.FindInventoryItem(prof2, currentSession.bet2)
		if not i1 or not i2 or i1.locked or i2.locked then PvPArenaSystem.CancelSession("anti-duplication"); return false, "Mise invalide" end
		i1.locked = true; i2.locked = true; currentSession.state = "fighting"; currentSession.hp1 = 100; currentSession.hp2 = 100
		DataManager.SyncClient(currentSession.p1); DataManager.SyncClient(currentSession.p2)
		local cf1, cf2 = getArenaCFrames()
		teleportPlayer(currentSession.p1, cf1); teleportPlayer(currentSession.p2, cf2)
		broadcastSession()
		return true, "DUEL COMMENCÉ ! Le vainqueur remporte les deux pets !"
	end
	broadcastSession()
	return true, "Confirmation mise à jour."
end

local function finishDuel(winner: Player, loser: Player)
	if not currentSession then return end
	local sess = currentSession; currentSession = nil
	local wProf, lProf = DataManager.GetProfile(winner), DataManager.GetProfile(loser)
	local wUid = (winner == sess.p1) and sess.bet1 or sess.bet2
	local lUid = (loser == sess.p1) and sess.bet1 or sess.bet2
	local transferred = "Pet"
	if wProf and lProf then
		local own = DataManager.FindInventoryItem(wProf, wUid); if own then own.locked = false end
		local lItem, lIdx = DataManager.FindInventoryItem(lProf, lUid)
		if lItem and lIdx then
			table.remove(lProf.inventory, lIdx); EggBaseSystem.RemovePetByUIDFromBase(loser, lUid)
			lItem.locked = false; table.insert(wProf.inventory, lItem); DataManager.UnlockPetInIndex(winner, lItem.petId)
			transferred = PetsConfig.Pets[lItem.petId] and PetsConfig.Pets[lItem.petId].name or lItem.petId
		end
		wProf.pvpWins += 1; lProf.pvpLosses += 1
		DataManager.SyncClient(winner); DataManager.SyncClient(loser)
	end
	local _, _, hubCF = getArenaCFrames()
	teleportPlayer(winner, hubCF); teleportPlayer(loser, hubCF)
	update3DVSBoards("🏆 VAINQUEUR : " .. string.upper(winner.Name), "A remporté : " .. transferred)
	if Remotes and Remotes:FindFirstChild("PvPSync") then Remotes.PvPSync:FireClient(winner, nil); Remotes.PvPSync:FireClient(loser, nil) end
	if Remotes and Remotes:FindFirstChild("GlobalAnnouncement") then
		Remotes.GlobalAnnouncement:FireAllClients({
			title = "⚔️ VICTOIRE EN ARÈNE PvP !",
			body = string.format("%s a battu %s et remporte le pet %s !", winner.Name, loser.Name, transferred),
			color = Color3.fromRGB(255, 71, 87),
		})
	end
end

function PvPArenaSystem.TryPvPHit(attacker: Player, attackerPos: Vector3, swordStats, isCrit: boolean?)
	if not currentSession or currentSession.state ~= "fighting" then return end
	local defender = (attacker == currentSession.p1) and currentSession.p2 or currentSession.p1
	local dHrp = defender and defender.Character and defender.Character:FindFirstChild("HumanoidRootPart")
	if not dHrp then return end
	if (dHrp.Position - attackerPos).Magnitude <= (swordStats.range + 2) then
		local dmg = (10 + swordStats.tier * 2) * (isCrit and 1.6 or 1)
		dmg = math.floor(dmg)
		if defender == currentSession.p1 then currentSession.hp1 = math.max(0, currentSession.hp1 - dmg)
		else currentSession.hp2 = math.max(0, currentSession.hp2 - dmg) end
		if Remotes and Remotes:FindFirstChild("CombatFX") then
			Remotes.CombatFX:FireAllClients("DamagePopup", { pos = dHrp.Position + Vector3.new(0, 3, 0), amount = dmg, isCrit = isCrit })
		end
		broadcastSession()
		if currentSession.hp1 <= 0 then finishDuel(currentSession.p2, currentSession.p1)
		elseif currentSession.hp2 <= 0 then finishDuel(currentSession.p1, currentSession.p2) end
	end
end

function PvPArenaSystem.Init(deps)
	DataManager = deps.DataManager; EggBaseSystem = deps.EggBaseSystem; Remotes = deps.Remotes
	local world = workspace:FindFirstChild("GameWorld")
	local hub = world and world:FindFirstChild("SafeHub")
	local arena = world and world:FindFirstChild("PvPArena")
	local tpP = hub and hub:FindFirstChild("PvPPortal") and hub.PvPPortal:FindFirstChild("TeleportToPvP")
	if tpP then tpP.Triggered:Connect(function(plr) teleportPlayer(plr, CFrame.new(0, 4, 82)) end) end
	local exP = arena and arena:FindFirstChild("ReturnHubPad") and arena.ReturnHubPad:FindFirstChild("ReturnToHub")
	if exP then
		exP.Triggered:Connect(function(plr)
			if PvPArenaSystem.IsInDuel(plr) then
				if Remotes and Remotes:FindFirstChild("Toast") then Remotes.Toast:FireClient(plr, "Impossible de fuir pendant un duel actif !", Color3.fromRGB(255, 71, 87)) end
				return
			end
			local _, _, hubCF = getArenaCFrames(); teleportPlayer(plr, hubCF)
		end)
	end
	Players.PlayerRemoving:Connect(function(plr)
		if currentSession and (currentSession.p1 == plr or currentSession.p2 == plr) then
			PvPArenaSystem.CancelSession(plr.Name .. " a quitté la partie")
		end
	end)
end
return PvPArenaSystem
