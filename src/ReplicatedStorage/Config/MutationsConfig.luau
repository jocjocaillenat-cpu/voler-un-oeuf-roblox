-- Planet9 v2 MutationsConfig (drop sum = 100.00% + 5-min rotating Shop + Direct Enchant Stand)
local MutationsConfig = {}
MutationsConfig.ShopRotationSeconds = 300
MutationsConfig.Order = { 'Normal', 'Gold', 'Diamond', 'Emerald', 'Void', 'Rainbow', 'Glitched', 'UltraSecret' }
MutationsConfig.List = {
	["Normal"]      = { id = "Normal",      label = "Normal",               chance = 83.5, multiplier = 1,   color = Color3.fromRGB(226, 232, 240), material = Enum.Material.SmoothPlastic, shopCost = 0,       enchantCost = 0,       maxShopStock = 0, globalAnnounce = false },
	["Gold"]        = { id = "Gold",        label = "Gold (Or)",            chance = 8.0,  multiplier = 2,   color = Color3.fromRGB(255, 215, 0),   material = Enum.Material.Metal,         shopCost = 600,     enchantCost = 900,     maxShopStock = 6, globalAnnounce = false },
	["Diamond"]     = { id = "Diamond",     label = "Diamond (Diamant)",    chance = 4.0,  multiplier = 4,   color = Color3.fromRGB(72, 219, 251),  material = Enum.Material.Glass,         shopCost = 2800,    enchantCost = 4200,    maxShopStock = 4, globalAnnounce = false },
	["Emerald"]     = { id = "Emerald",     label = "Emerald / Néon",       chance = 2.2,  multiplier = 6,   color = Color3.fromRGB(0, 255, 136),   material = Enum.Material.Neon,          shopCost = 10000,   enchantCost = 15000,   maxShopStock = 3, globalAnnounce = false },
	["Void"]        = { id = "Void",        label = "Void (Vide)",          chance = 1.2,  multiplier = 10,  color = Color3.fromRGB(148, 52, 238),  material = Enum.Material.ForceField,    shopCost = 38000,   enchantCost = 55000,   maxShopStock = 2, globalAnnounce = false },
	["Rainbow"]     = { id = "Rainbow",     label = "Rainbow (Arc-en-ciel)",chance = 0.8,  multiplier = 18,  color = Color3.fromRGB(255, 107, 157), material = Enum.Material.Neon,          shopCost = 150000,  enchantCost = 220000,  maxShopStock = 2, globalAnnounce = false },
	["Glitched"]    = { id = "Glitched",    label = "Glitched / Cosmique",  chance = 0.25, multiplier = 35,  color = Color3.fromRGB(255, 0, 85),    material = Enum.Material.Neon,          shopCost = 750000,  enchantCost = 1100000, maxShopStock = 1, globalAnnounce = true },
	["UltraSecret"] = { id = "UltraSecret", label = "Ultra Secret",         chance = 0.05, multiplier = 100, color = Color3.fromRGB(255, 241, 118), material = Enum.Material.Neon,          shopCost = 4500000, enchantCost = 6500000, maxShopStock = 1, globalAnnounce = true },
}
function MutationsConfig.RollDropMutation(luckBonus: number?): string
	local roll = math.random() * 100
	if luckBonus and luckBonus > 0 then roll = math.clamp(roll + luckBonus, 0, 100) end
	local acc = 0
	for _, id in ipairs(MutationsConfig.Order) do
		acc += MutationsConfig.List[id].chance
		if roll <= acc then return id end
	end
	return 'Normal'
end
return MutationsConfig
