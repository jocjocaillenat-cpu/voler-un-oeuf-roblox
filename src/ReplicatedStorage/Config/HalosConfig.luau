-- Auto-generated HalosConfig (6 progressive speed halos)
local HalosConfig = {}

HalosConfig.BaseWalkSpeed = 18
HalosConfig.Tiers = {
	{ id = "halo_01", tier = 1, name = "Auréole Solaire", walkSpeedBonus = 4, cost = 350, color = Color3.fromRGB(255, 214, 51), accent = Color3.fromRGB(255, 245, 184), rings = 1, spikes = 0 },
	{ id = "halo_02", tier = 2, name = "Auréole Émeraude", walkSpeedBonus = 8, cost = 2200, color = Color3.fromRGB(46, 240, 128), accent = Color3.fromRGB(184, 255, 209), rings = 1, spikes = 4 },
	{ id = "halo_03", tier = 3, name = "Auréole Azur", walkSpeedBonus = 13, cost = 12000, color = Color3.fromRGB(51, 194, 255), accent = Color3.fromRGB(199, 245, 255), rings = 2, spikes = 6 },
	{ id = "halo_04", tier = 4, name = "Auréole Plasma", walkSpeedBonus = 19, cost = 65000, color = Color3.fromRGB(199, 71, 255), accent = Color3.fromRGB(255, 143, 235), rings = 2, spikes = 8 },
	{ id = "halo_05", tier = 5, name = "Auréole Céleste", walkSpeedBonus = 26, cost = 320000, color = Color3.fromRGB(0, 250, 224), accent = Color3.fromRGB(255, 245, 133), rings = 3, spikes = 10 },
	{ id = "halo_06", tier = 6, name = "Auréole Omniverselle", walkSpeedBonus = 36, cost = 1500000, color = Color3.fromRGB(255, 10, 173), accent = Color3.fromRGB(0, 255, 240), rings = 3, spikes = 12 },
}

function HalosConfig.GetWalkSpeed(haloTier: number): number
	if not haloTier or haloTier <= 0 then return HalosConfig.BaseWalkSpeed end
	local h = HalosConfig.Tiers[math.clamp(haloTier, 1, #HalosConfig.Tiers)]
	return HalosConfig.BaseWalkSpeed + h.walkSpeedBonus
end

return HalosConfig
