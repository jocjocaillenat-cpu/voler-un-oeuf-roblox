-- Planet9 v2 RaritiesConfig
local RaritiesConfig = {}
RaritiesConfig.Order = { 'Commun', 'Inhabituel', 'Rare', 'Epique', 'Legendaire', 'Mythique', 'Celeste', 'Secret' }
RaritiesConfig.Tiers = {
	["Commun"] = { id = "Commun", order = 1, label = "Commun", count = 14, scale = 1.0, color = Color3.fromRGB(148, 166, 166), accent = Color3.fromRGB(224, 235, 240), completionReward = 1500 },
	["Inhabituel"] = { id = "Inhabituel", order = 2, label = "Inhabituel", count = 12, scale = 1.15, color = Color3.fromRGB(46, 204, 112), accent = Color3.fromRGB(140, 250, 173), completionReward = 6000 },
	["Rare"] = { id = "Rare", order = 3, label = "Rare", count = 10, scale = 1.3, color = Color3.fromRGB(51, 158, 235), accent = Color3.fromRGB(122, 224, 255), completionReward = 25000 },
	["Epique"] = { id = "Epique", order = 4, label = "Épique", count = 10, scale = 1.48, color = Color3.fromRGB(163, 76, 230), accent = Color3.fromRGB(224, 143, 255), completionReward = 95000 },
	["Legendaire"] = { id = "Legendaire", order = 5, label = "Légendaire", count = 8, scale = 1.7, color = Color3.fromRGB(250, 153, 20), accent = Color3.fromRGB(255, 224, 71), completionReward = 400000 },
	["Mythique"] = { id = "Mythique", order = 6, label = "Mythique", count = 8, scale = 1.95, color = Color3.fromRGB(255, 56, 92), accent = Color3.fromRGB(255, 148, 51), completionReward = 1800000 },
	["Celeste"] = { id = "Celeste", order = 7, label = "Céleste / Divin", count = 6, scale = 2.25, color = Color3.fromRGB(0, 245, 217), accent = Color3.fromRGB(204, 255, 250), completionReward = 8500000 },
	["Secret"] = { id = "Secret", order = 8, label = "Secret", count = 4, scale = 2.6, color = Color3.fromRGB(255, 0, 173), accent = Color3.fromRGB(255, 230, 56), completionReward = 50000000 },
}
RaritiesConfig.IndexMilestones = {
	{ count = 10, reward = 2500, title = 'Chasseur Novice' },
	{ count = 25, reward = 18000, title = 'Collectionneur' },
	{ count = 45, reward = 150000, title = 'Maître des Œufs' },
	{ count = 60, reward = 1500000, title = 'Légende Vivante' },
	{ count = 72, reward = 50000000, title = 'Dieu de l\'Index (72/72)' },
}
return RaritiesConfig
