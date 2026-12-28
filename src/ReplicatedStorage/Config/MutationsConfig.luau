-- Auto-generated MutationsConfig (sum of drop chances = 100.00%)
local MutationsConfig = {}

MutationsConfig.ShopRotationSeconds = 300 -- 5 minutes exact
MutationsConfig.Order = { 'Normal', 'Gold', 'Diamond', 'Emerald', 'Void', 'Rainbow', 'Glitched', 'UltraSecret' }

MutationsConfig.List = {
	["Normal"] = { id = "Normal", label = "Normal", chance = 83.5, multiplier = 1, color = Color3.fromRGB(226, 232, 240), material = Enum.Material.SmoothPlastic, shopCost = 0, maxShopStock = 0, globalAnnounce = false },
	["Gold"] = { id = "Gold", label = "Gold (Or)", chance = 8.0, multiplier = 2, color = Color3.fromRGB(255, 215, 0), material = Enum.Material.Metal, shopCost = 750, maxShopStock = 6, globalAnnounce = false },
	["Diamond"] = { id = "Diamond", label = "Diamond (Diamant)", chance = 4.0, multiplier = 4, color = Color3.fromRGB(72, 219, 251), material = Enum.Material.Glass, shopCost = 3500, maxShopStock = 4, globalAnnounce = false },
	["Emerald"] = { id = "Emerald", label = "Emerald / Néon", chance = 2.2, multiplier = 6, color = Color3.fromRGB(0, 255, 136), material = Enum.Material.Neon, shopCost = 12000, maxShopStock = 3, globalAnnounce = false },
	["Void"] = { id = "Void", label = "Void (Vide)", chance = 1.2, multiplier = 10, color = Color3.fromRGB(123, 44, 191), material = Enum.Material.ForceField, shopCost = 45000, maxShopStock = 2, globalAnnounce = false },
	["Rainbow"] = { id = "Rainbow", label = "Rainbow (Arc-en-ciel)", chance = 0.8, multiplier = 18, color = Color3.fromRGB(255, 107, 157), material = Enum.Material.Neon, shopCost = 180000, maxShopStock = 2, globalAnnounce = false },
	["Glitched"] = { id = "Glitched", label = "Glitched / Cosmique", chance = 0.25, multiplier = 35, color = Color3.fromRGB(255, 0, 85), material = Enum.Material.Neon, shopCost = 850000, maxShopStock = 1, globalAnnounce = true },
	["UltraSecret"] = { id = "UltraSecret", label = "Ultra Secret", chance = 0.05, multiplier = 100, color = Color3.fromRGB(255, 241, 118), material = Enum.Material.Neon, shopCost = 5000000, maxShopStock = 1, globalAnnounce = true },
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
