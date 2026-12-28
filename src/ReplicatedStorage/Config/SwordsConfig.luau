-- Auto-generated SwordsConfig (6 progressive sword tiers + stat upgrades)
local SwordsConfig = {}

SwordsConfig.Tiers = {
	{ id = "sword_01", tier = 1, name = "Épée en Bois", damage = 12, cooldown = 0.55, range = 9, cost = 0, bladeColor = Color3.fromRGB(173, 117, 61), guardColor = Color3.fromRGB(122, 82, 41), gemColor = Color3.fromRGB(224, 184, 112) },
	{ id = "sword_02", tier = 2, name = "Lame de Fer", damage = 35, cooldown = 0.48, range = 10, cost = 250, bladeColor = Color3.fromRGB(199, 209, 224), guardColor = Color3.fromRGB(97, 107, 128), gemColor = Color3.fromRGB(71, 209, 117) },
	{ id = "sword_03", tier = 3, name = "Sabre Saphir", damage = 110, cooldown = 0.42, range = 11, cost = 1800, bladeColor = Color3.fromRGB(51, 173, 255), guardColor = Color3.fromRGB(240, 199, 61), gemColor = Color3.fromRGB(128, 240, 255) },
	{ id = "sword_04", tier = 4, name = "Espadon Améthyste", damage = 380, cooldown = 0.36, range = 13, cost = 12000, bladeColor = Color3.fromRGB(184, 61, 255), guardColor = Color3.fromRGB(51, 36, 76), gemColor = Color3.fromRGB(255, 87, 219) },
	{ id = "sword_05", tier = 5, name = "Lame Solaire", damage = 1400, cooldown = 0.3, range = 15, cost = 85000, bladeColor = Color3.fromRGB(255, 158, 26), guardColor = Color3.fromRGB(255, 224, 71), gemColor = Color3.fromRGB(255, 66, 41) },
	{ id = "sword_06", tier = 6, name = "Excalibur Cosmique", damage = 6500, cooldown = 0.24, range = 18, cost = 650000, bladeColor = Color3.fromRGB(0, 250, 230), guardColor = Color3.fromRGB(255, 20, 173), gemColor = Color3.fromRGB(255, 240, 92) },
}

SwordsConfig.Upgrades = {
	damage = { label = 'Dégâts (+25%)', baseCost = 100, growth = 1.65, maxLevel = 15, bonusPerLevel = 0.25 },
	speed  = { label = 'Vitesse (+8%)', baseCost = 140, growth = 1.70, maxLevel = 10, bonusPerLevel = 0.08 },
	range  = { label = 'Portée (+1 stud)', baseCost = 180, growth = 1.75, maxLevel = 8, bonusPerLevel = 1.0 },
}

function SwordsConfig.GetStats(tier: number, upgDmg: number, upgSpd: number, upgRng: number)
	local base = SwordsConfig.Tiers[math.clamp(tier, 1, #SwordsConfig.Tiers)]
	local dmg = math.floor(base.damage * (1 + (upgDmg or 0) * SwordsConfig.Upgrades.damage.bonusPerLevel))
	local cd = math.max(0.14, base.cooldown * (1 - (upgSpd or 0) * 0.05))
	local rng = base.range + (upgRng or 0) * SwordsConfig.Upgrades.range.bonusPerLevel
	return { id = base.id, tier = base.tier, name = base.name, damage = dmg, cooldown = cd, range = rng }
end

return SwordsConfig
