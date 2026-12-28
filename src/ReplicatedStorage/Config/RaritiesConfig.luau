-- Auto-generated & synchronized with assets/manifest.json
local RaritiesConfig = {}

RaritiesConfig.Order = { 'Commun', 'Inhabituel', 'Rare', 'Epique', 'Legendaire', 'Mythique', 'Celeste', 'Secret' }

RaritiesConfig.Tiers = {
	["Commun"] = { id = "Commun", order = 1, label = "Commun", count = 14, scale = 1.0, zone = 1, color = Color3.fromRGB(148, 166, 166), accent = Color3.fromRGB(217, 230, 235), completionReward = 1500 },
	["Inhabituel"] = { id = "Inhabituel", order = 2, label = "Inhabituel", count = 12, scale = 1.12, zone = 2, color = Color3.fromRGB(46, 204, 112), accent = Color3.fromRGB(140, 245, 173), completionReward = 6000 },
	["Rare"] = { id = "Rare", order = 3, label = "Rare", count = 10, scale = 1.25, zone = 3, color = Color3.fromRGB(51, 153, 219), accent = Color3.fromRGB(115, 217, 255), completionReward = 25000 },
	["Epique"] = { id = "Epique", order = 4, label = "Épique", count = 10, scale = 1.4, zone = 4, color = Color3.fromRGB(156, 89, 181), accent = Color3.fromRGB(217, 140, 255), completionReward = 95000 },
	["Legendaire"] = { id = "Legendaire", order = 5, label = "Légendaire", count = 8, scale = 1.6, zone = 5, color = Color3.fromRGB(242, 156, 18), accent = Color3.fromRGB(255, 219, 64), completionReward = 400000 },
	["Mythique"] = { id = "Mythique", order = 6, label = "Mythique", count = 8, scale = 1.85, zone = 6, color = Color3.fromRGB(255, 56, 99), accent = Color3.fromRGB(255, 140, 166), completionReward = 1800000 },
	["Celeste"] = { id = "Celeste", order = 7, label = "Céleste / Divin", count = 6, scale = 2.15, zone = 7, color = Color3.fromRGB(0, 245, 212), accent = Color3.fromRGB(191, 255, 250), completionReward = 8500000 },
	["Secret"] = { id = "Secret", order = 8, label = "Secret", count = 4, scale = 2.5, zone = 8, color = Color3.fromRGB(255, 0, 171), accent = Color3.fromRGB(255, 235, 89), completionReward = 50000000 },
}

RaritiesConfig.IndexMilestones = {
	{ count = 10, reward = 2500, title = 'Chasseur Novice' },
	{ count = 25, reward = 15000, title = 'Collectionneur' },
	{ count = 45, reward = 120000, title = 'Maître des Œufs' },
	{ count = 60, reward = 1000000, title = 'Légende Vivante' },
	{ count = 72, reward = 25000000, title = 'Dieu de l\'Index (72/72)' },
}

return RaritiesConfig
