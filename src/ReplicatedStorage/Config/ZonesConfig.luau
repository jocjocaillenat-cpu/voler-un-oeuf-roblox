-- Mixed-Rarity Progression Zones (Planet9 Radial Biomes + Exponential Economy)
local ZonesConfig = {}

ZonesConfig.Zones = {
	[1] = { id = 1, name = "Prairie d'Émeraude", biome = "meadow", hpMult = 1.0, rewardMult = 1.0, color = Color3.fromRGB(106,206,98), accent = Color3.fromRGB(255,214,72), center = Vector3.new(0,0,-108), halfSize = Vector3.new(46,0,34), gatePos = Vector3.new(0,0,-64), gateRot = 0, rarityWeights = { { rarity = "Commun", weight = 68.0 }, { rarity = "Inhabituel", weight = 22.0 }, { rarity = "Rare", weight = 7.0 }, { rarity = "Epique", weight = 2.5 }, { rarity = "Legendaire", weight = 0.5 } } },
	[2] = { id = 2, name = "Canyon du Désert", biome = "desert", hpMult = 2.6, rewardMult = 3.5, color = Color3.fromRGB(236,198,118), accent = Color3.fromRGB(218,126,62), center = Vector3.new(-124,0,-24), halfSize = Vector3.new(38,0,44), gatePos = Vector3.new(-76,0,-24), gateRot = 90, rarityWeights = { { rarity = "Commun", weight = 25.0 }, { rarity = "Inhabituel", weight = 42.0 }, { rarity = "Rare", weight = 22.0 }, { rarity = "Epique", weight = 8.0 }, { rarity = "Legendaire", weight = 2.5 }, { rarity = "Mythique", weight = 0.5 } } },
	[3] = { id = 3, name = "Forêt des Ténèbres", biome = "forest", hpMult = 7.5, rewardMult = 14.0, color = Color3.fromRGB(64,152,86), accent = Color3.fromRGB(98,224,134), center = Vector3.new(-118,0,-124), halfSize = Vector3.new(38,0,36), gatePos = Vector3.new(-72,0,-108), gateRot = 90, rarityWeights = { { rarity = "Inhabituel", weight = 30.0 }, { rarity = "Rare", weight = 38.0 }, { rarity = "Epique", weight = 20.0 }, { rarity = "Legendaire", weight = 9.0 }, { rarity = "Mythique", weight = 2.7 }, { rarity = "Celeste", weight = 0.3 } } },
	[4] = { id = 4, name = "Caverne Cristalline", biome = "crystal", hpMult = 22.0, rewardMult = 55.0, color = Color3.fromRGB(108,120,146), accent = Color3.fromRGB(0,232,255), center = Vector3.new(0,0,-194), halfSize = Vector3.new(46,0,36), gatePos = Vector3.new(0,0,-150), gateRot = 0, rarityWeights = { { rarity = "Inhabituel", weight = 12.0 }, { rarity = "Rare", weight = 32.0 }, { rarity = "Epique", weight = 32.0 }, { rarity = "Legendaire", weight = 16.0 }, { rarity = "Mythique", weight = 6.5 }, { rarity = "Celeste", weight = 1.4 }, { rarity = "Secret", weight = 0.1 } } },
	[5] = { id = 5, name = "Volcan de Magma", biome = "volcano", hpMult = 68.0, rewardMult = 220.0, color = Color3.fromRGB(64,54,62), accent = Color3.fromRGB(255,108,28), center = Vector3.new(124,0,-24), halfSize = Vector3.new(38,0,44), gatePos = Vector3.new(76,0,-24), gateRot = -90, rarityWeights = { { rarity = "Rare", weight = 18.0 }, { rarity = "Epique", weight = 34.0 }, { rarity = "Legendaire", weight = 26.0 }, { rarity = "Mythique", weight = 15.0 }, { rarity = "Celeste", weight = 6.0 }, { rarity = "Secret", weight = 1.0 } } },
	[6] = { id = 6, name = "Glacier Polaire", biome = "glacier", hpMult = 200.0, rewardMult = 950.0, color = Color3.fromRGB(156,222,252), accent = Color3.fromRGB(72,180,255), center = Vector3.new(118,0,-124), halfSize = Vector3.new(38,0,36), gatePos = Vector3.new(72,0,-108), gateRot = -90, rarityWeights = { { rarity = "Epique", weight = 22.0 }, { rarity = "Legendaire", weight = 34.0 }, { rarity = "Mythique", weight = 26.0 }, { rarity = "Celeste", weight = 14.0 }, { rarity = "Secret", weight = 4.0 } } },
	[7] = { id = 7, name = "Sanctuaire Céleste", biome = "celestial", hpMult = 600.0, rewardMult = 4200.0, color = Color3.fromRGB(72,212,206), accent = Color3.fromRGB(255,224,96), center = Vector3.new(-62,0,-280), halfSize = Vector3.new(42,0,36), gatePos = Vector3.new(-34,0,-236), gateRot = 0, rarityWeights = { { rarity = "Legendaire", weight = 22.0 }, { rarity = "Mythique", weight = 36.0 }, { rarity = "Celeste", weight = 30.0 }, { rarity = "Secret", weight = 12.0 } } },
	[8] = { id = 8, name = "Citadelle du Néant", biome = "void", hpMult = 1600.0, rewardMult = 18000.0, color = Color3.fromRGB(34,18,56), accent = Color3.fromRGB(255,16,174), center = Vector3.new(62,0,-280), halfSize = Vector3.new(42,0,36), gatePos = Vector3.new(34,0,-236), gateRot = 0, rarityWeights = { { rarity = "Mythique", weight = 28.0 }, { rarity = "Celeste", weight = 44.0 }, { rarity = "Secret", weight = 28.0 } } },
}

function ZonesConfig.RollRarityForZone(zoneId: number): string
	local z = ZonesConfig.Zones[zoneId] or ZonesConfig.Zones[1]
	local roll = math.random() * 100
	local acc = 0
	for _, entry in ipairs(z.rarityWeights) do
		acc += entry.weight
		if roll <= acc then return entry.rarity end
	end
	return z.rarityWeights[1].rarity
end

return ZonesConfig
