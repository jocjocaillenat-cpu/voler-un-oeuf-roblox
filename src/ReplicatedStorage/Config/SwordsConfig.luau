-- Planet9 v2 SwordsConfig (7 progressive tiers: Bois -> Void + Crit Chance)
local SwordsConfig = {}
SwordsConfig.Tiers = {
	{ id = "sword_01", tier = 1, name = "Épée en Bois", damage = 14, cooldown = 0.54, range = 9, crit = 5, cost = 0, bladeColor = Color3.fromRGB(173, 112, 56), guardColor = Color3.fromRGB(115, 71, 36), gemColor = Color3.fromRGB(235, 194, 92) },
	{ id = "sword_02", tier = 2, name = "Lame de Fer", damage = 42, cooldown = 0.48, range = 10, crit = 8, cost = 220, bladeColor = Color3.fromRGB(194, 204, 219), guardColor = Color3.fromRGB(92, 102, 122), gemColor = Color3.fromRGB(71, 224, 122) },
	{ id = "sword_03", tier = 3, name = "Sabre d'Acier", damage = 135, cooldown = 0.43, range = 11, crit = 12, cost = 1400, bladeColor = Color3.fromRGB(122, 158, 214), guardColor = Color3.fromRGB(61, 71, 97), gemColor = Color3.fromRGB(56, 209, 255) },
	{ id = "sword_04", tier = 4, name = "Espadon Cristal", damage = 460, cooldown = 0.38, range = 13, crit = 16, cost = 9500, bladeColor = Color3.fromRGB(71, 230, 255), guardColor = Color3.fromRGB(148, 56, 240), gemColor = Color3.fromRGB(240, 87, 255) },
	{ id = "sword_05", tier = 5, name = "Faucheuse Magma", damage = 1750, cooldown = 0.32, range = 15, crit = 22, cost = 68000, bladeColor = Color3.fromRGB(255, 87, 20), guardColor = Color3.fromRGB(56, 36, 36), gemColor = Color3.fromRGB(255, 209, 46) },
	{ id = "sword_06", tier = 6, name = "Lame Céleste", damage = 7200, cooldown = 0.27, range = 17, crit = 28, cost = 480000, bladeColor = Color3.fromRGB(0, 250, 224), guardColor = Color3.fromRGB(255, 219, 66), gemColor = Color3.fromRGB(245, 255, 255) },
	{ id = "sword_07", tier = 7, name = "Cataclysme du Néant", damage = 32000, cooldown = 0.22, range = 20, crit = 35, cost = 3500000, bladeColor = Color3.fromRGB(143, 15, 245), guardColor = Color3.fromRGB(31, 15, 46), gemColor = Color3.fromRGB(255, 10, 173) },
}
SwordsConfig.Upgrades = {
	damage = { label = 'Dégâts (+28%)', baseCost = 90, growth = 1.62, maxLevel = 15, bonusPerLevel = 0.28 },
	speed  = { label = 'Vitesse (+8%)', baseCost = 130, growth = 1.68, maxLevel = 10, bonusPerLevel = 0.08 },
	range  = { label = 'Portée (+1.2 stud)', baseCost = 160, growth = 1.72, maxLevel = 8, bonusPerLevel = 1.2 },
	crit   = { label = 'Critique (+4%)', baseCost = 150, growth = 1.66, maxLevel = 12, bonusPerLevel = 4 },
}
function SwordsConfig.GetStats(tier: number, upgDmg: number, upgSpd: number, upgRng: number, upgCrit: number?)
	local base = SwordsConfig.Tiers[math.clamp(tier, 1, #SwordsConfig.Tiers)]
	local dmg = math.floor(base.damage * (1 + (upgDmg or 0) * SwordsConfig.Upgrades.damage.bonusPerLevel))
	local cd = math.max(0.13, base.cooldown * (1 - (upgSpd or 0) * 0.05))
	local rng = base.range + (upgRng or 0) * SwordsConfig.Upgrades.range.bonusPerLevel
	local crit = math.min(85, base.crit + (upgCrit or 0) * SwordsConfig.Upgrades.crit.bonusPerLevel)
	return { id = base.id, tier = base.tier, name = base.name, damage = dmg, cooldown = cd, range = rng, crit = crit }
end
return SwordsConfig
