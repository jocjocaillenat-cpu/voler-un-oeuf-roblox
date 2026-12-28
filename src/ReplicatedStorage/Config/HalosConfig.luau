-- Planet9 v2 HalosConfig (6 speed halos)
local HalosConfig = {}
HalosConfig.BaseWalkSpeed = 18
HalosConfig.Tiers = {
	{ id = "halo_01", tier = 1, name = "Auréole Solaire", walkSpeedBonus = 5, cost = 300, color = Color3.fromRGB(255, 214, 51), accent = Color3.fromRGB(255, 245, 184), rings = 1, spikes = 4 },
	{ id = "halo_02", tier = 2, name = "Auréole Émeraude", walkSpeedBonus = 10, cost = 2000, color = Color3.fromRGB(46, 240, 128), accent = Color3.fromRGB(184, 255, 209), rings = 1, spikes = 6 },
	{ id = "halo_03", tier = 3, name = "Auréole Azur", walkSpeedBonus = 15, cost = 14000, color = Color3.fromRGB(51, 194, 255), accent = Color3.fromRGB(199, 245, 255), rings = 2, spikes = 8 },
	{ id = "halo_04", tier = 4, name = "Auréole Magma", walkSpeedBonus = 22, cost = 85000, color = Color3.fromRGB(255, 87, 26), accent = Color3.fromRGB(255, 214, 51), rings = 2, spikes = 10 },
	{ id = "halo_05", tier = 5, name = "Auréole Céleste", walkSpeedBonus = 30, cost = 450000, color = Color3.fromRGB(0, 250, 224), accent = Color3.fromRGB(255, 245, 133), rings = 3, spikes = 12 },
	{ id = "halo_06", tier = 6, name = "Auréole du Néant", walkSpeedBonus = 42, cost = 2400000, color = Color3.fromRGB(255, 10, 173), accent = Color3.fromRGB(0, 255, 240), rings = 3, spikes = 16 },
}
function HalosConfig.GetWalkSpeed(haloTier: number): number
	if not haloTier or haloTier <= 0 then return HalosConfig.BaseWalkSpeed end
	return HalosConfig.BaseWalkSpeed + HalosConfig.Tiers[math.clamp(haloTier, 1, #HalosConfig.Tiers)].walkSpeedBonus
end
return HalosConfig
