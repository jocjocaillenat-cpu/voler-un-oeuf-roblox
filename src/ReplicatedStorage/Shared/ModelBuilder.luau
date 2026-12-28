-- Planet9 v2 Fierce Low-Poly Battle Beast & Armored Cracked Egg ModelBuilder
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CollectionService = game:GetService("CollectionService")

local Blueprints = require(ReplicatedStorage.Shared.ModelBlueprints)
local MutationsConfig = require(ReplicatedStorage.Config.MutationsConfig)
local RaritiesConfig = require(ReplicatedStorage.Config.RaritiesConfig)
local SwordsConfig = require(ReplicatedStorage.Config.SwordsConfig)
local HalosConfig = require(ReplicatedStorage.Config.HalosConfig)

local ModelBuilder = {}
local STUD_UNIT = 2.35
local BONE_COL = Color3.fromRGB(238, 224, 184)

local function strHash(s: string): number
	local h = 5381
	for i = 1, #s do h = (h * 33 + string.byte(s, i)) % 65536 end
	return h
end
local function hasAny(s: string, words: { string }): boolean
	for _, w in ipairs(words) do if string.find(s, w, 1, true) then return true end end
	return false
end
local function darken(c: Color3, f: number): Color3
	return Color3.new(math.max(0.06, c.R * f), math.max(0.06, c.G * f), math.max(0.06, c.B * f))
end

local function makePrimitive(shape: string, size: Vector3): BasePart
	local p: BasePart
	if shape == "wedge" then
		p = Instance.new("WedgePart")
	else
		local part = Instance.new("Part")
		if shape == "ball" then part.Shape = Enum.PartType.Ball
		elseif shape == "cyl" or shape == "torus" then part.Shape = Enum.PartType.Cylinder
		elseif shape == "spike" then
			part.Shape = Enum.PartType.Block
			local sm = Instance.new("SpecialMesh")
			sm.MeshType = Enum.MeshType.FileMesh
			sm.MeshId = "rbxassetid://1033714"
			sm.Scale = Vector3.new(size.X * 0.56, size.Y * 1.18, size.Z * 0.56)
			sm.Parent = part
		else
			part.Shape = Enum.PartType.Block
		end
		p = part
	end
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	p.CastShadow = true; p.CanCollide = false; p.CanQuery = false; p.CanTouch = false; p.Size = size
	return p
end

local function addSpec(list, shape, pos, size, rotDeg, color, mat)
	table.insert(list, { shape = shape, pos = pos, size = size, rot = rotDeg or Vector3.zero, color = color, mat = mat or Enum.Material.SmoothPlastic })
end

local function buildFiercePetSpecs(bp)
	local parts = {}
	local c1, c2, c3, tier = bp.c1, bp.c2, bp.c3, bp.z
	local armor = tier >= 3 and darken(c1, 0.45) or c1
	local glow = tier >= 2 and c3 or c2
	local h = strHash(bp.body)
	local bw = 0.92 + (h % 4) * 0.08
	local bd = 1.12 + (math.floor(h / 4) % 4) * 0.12
	local bh = 0.82 + (math.floor(h / 16) % 4) * 0.08

	addSpec(parts, "ball", Vector3.new(0, bh * 0.60 + 0.24, 0), Vector3.new(bw * 0.88, bh * 0.86, bd * 0.88), Vector3.zero, glow, Enum.Material.Neon)
	addSpec(parts, "block", Vector3.new(0, bh * 0.66 + 0.24, -0.06), Vector3.new(bw, bh * 0.78, bd * 0.96), Vector3.new(6, 0, 0), armor, Enum.Material.Slate)

	for _, s in ipairs({ -1, 1 }) do
		addSpec(parts, "block", Vector3.new(s * bw * 0.56, bh * 0.62 + 0.22, -bd * 0.22), Vector3.new(0.38, 0.44, 0.46), Vector3.new(0, 0, -s * 16), c1, Enum.Material.SmoothPlastic)
		addSpec(parts, "spike", Vector3.new(s * bw * 0.68, bh * 0.86 + 0.24, -bd * 0.22), Vector3.new(0.18, 0.42, 0.18), Vector3.new(10, 0, -s * 36), glow, tier >= 4 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	end

	local spCnt = 3 + math.min(4, math.floor(tier / 2))
	for si = 0, spCnt - 1 do
		local sz = -bd * (0.34 - si * (0.72 / math.max(1, spCnt - 1)))
		addSpec(parts, "spike", Vector3.new(0, bh + 0.34, sz), Vector3.new(0.16, 0.34 + (si % 2) * 0.12, 0.22), Vector3.new(-24, 0, 0), si % 2 == 0 and glow or c2, tier >= 3 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	end

	for _, sx in ipairs({ -1, 1 }) do
		for idxZ, sz in ipairs({ -bd * 0.34, bd * 0.34 }) do
			addSpec(parts, "block", Vector3.new(sx * bw * 0.44, 0.26, sz), Vector3.new(0.30, 0.46, 0.34), Vector3.new(idxZ == 1 and 12 or -12, 0, 0), armor, Enum.Material.Slate)
			addSpec(parts, "block", Vector3.new(sx * bw * 0.44, 0.08, sz - 0.08), Vector3.new(0.34, 0.16, 0.38), Vector3.zero, c1)
			for _, cl in ipairs({ -1, 0, 1 }) do
				addSpec(parts, "spike", Vector3.new(sx * bw * 0.44 + cl * 0.10, 0.07, sz - 0.28), Vector3.new(0.07, 0.20, 0.07), Vector3.new(-80, 0, 0), BONE_COL)
			end
		end
	end

	local hz, hy = -bd * 0.56, bh + 0.42
	local hs = 0.72 + (bp.i % 4) * 0.05
	addSpec(parts, "block", Vector3.new(0, hy, hz), Vector3.new(hs, hs * 0.78, hs * 1.08), Vector3.new(8, 0, 0), armor, Enum.Material.Slate)
	addSpec(parts, "block", Vector3.new(0, hy - 0.04, hz - hs * 0.52), Vector3.new(hs * 0.68, hs * 0.36, hs * 0.58), Vector3.new(4, 0, 0), c1)
	addSpec(parts, "block", Vector3.new(0, hy - 0.26, hz - hs * 0.48), Vector3.new(hs * 0.58, hs * 0.20, hs * 0.52), Vector3.new(-22, 0, 0), armor, Enum.Material.Slate)
	addSpec(parts, "ball", Vector3.new(0, hy - 0.14, hz - hs * 0.44), Vector3.new(hs * 0.42, 0.18, hs * 0.36), Vector3.zero, glow, Enum.Material.Neon)
	for _, fs in ipairs({ -1, 1 }) do
		addSpec(parts, "spike", Vector3.new(fs * hs * 0.22, hy - 0.16, hz - hs * 0.70), Vector3.new(0.07, 0.18, 0.07), Vector3.new(180, 0, 0), BONE_COL)
		addSpec(parts, "spike", Vector3.new(fs * hs * 0.16, hy - 0.24, hz - hs * 0.64), Vector3.new(0.06, 0.15, 0.06), Vector3.zero, BONE_COL)
		addSpec(parts, "block", Vector3.new(fs * hs * 0.32, hy + 0.16, hz - hs * 0.38), Vector3.new(0.24, 0.10, 0.22), Vector3.new(-14, 0, -fs * 22), c1)
		addSpec(parts, "ball", Vector3.new(fs * hs * 0.28, hy + 0.07, hz - hs * 0.44), Vector3.new(0.16, 0.10, 0.10), Vector3.zero, glow, Enum.Material.Neon)
	end

	local eh = strHash(bp.ears) % 4
	for _, s in ipairs({ -1, 1 }) do
		addSpec(parts, "spike", Vector3.new(s * hs * 0.34, hy + hs * 0.56, hz + 0.08), Vector3.new(0.18, 0.55 + eh * 0.12, 0.20), Vector3.new(32, 0, -s * 22), tier < 5 and c2 or glow, tier >= 6 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		if tier >= 3 or hasAny(bp.ears, { "horn", "antler", "crown", "oni" }) then
			addSpec(parts, "spike", Vector3.new(s * hs * 0.48, hy + hs * 0.36, hz + 0.22), Vector3.new(0.13, 0.38, 0.13), Vector3.new(48, 0, -s * 38), glow, tier >= 5 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
		end
	end

	if bp.wings ~= "none" or tier >= 4 then
		local wSpan = 0.90 + tier * 0.14
		for _, s in ipairs({ -1, 1 }) do
			addSpec(parts, "block", Vector3.new(s * bw * 0.62, bh + 0.45, 0.05), Vector3.new(0.12, 0.16, wSpan * 0.85), Vector3.new(18, s * 18, -s * 32), armor, Enum.Material.Slate)
			addSpec(parts, "wedge", Vector3.new(s * bw * 0.72, bh + 0.36, 0.18), Vector3.new(0.08, 0.68, wSpan), Vector3.new(12, s * 22, -s * 40), tier >= 4 and glow or c2, tier >= 5 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
			addSpec(parts, "spike", Vector3.new(s * bw * 0.95, bh + 0.72, 0.10), Vector3.new(0.12, 0.38, 0.12), Vector3.new(-18, 0, -s * 42), BONE_COL)
		end
	end

	for seg = 0, 2 do
		local tz = bd * 0.56 + seg * 0.32
		local ty = bh * 0.42 + 0.18 + seg * 0.14
		local ts = 0.30 - seg * 0.06
		addSpec(parts, "block", Vector3.new(0, ty, tz), Vector3.new(ts, ts, 0.34), Vector3.new(18 + seg * 10, 0, 0), seg % 2 == 0 and armor or c1, Enum.Material.Slate)
		addSpec(parts, "spike", Vector3.new(0, ty + ts * 0.7, tz), Vector3.new(0.10, 0.24, 0.12), Vector3.new(25, 0, 0), glow, tier >= 4 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	end
	addSpec(parts, "spike", Vector3.new(0, bh * 0.42 + 0.66, bd * 0.56 + 0.98), Vector3.new(0.24, 0.46, 0.24), Vector3.new(55, 0, 0), glow, Enum.Material.Neon)

	if tier >= 5 then
		for ri = 0, math.min(2, tier - 5) do
			addSpec(parts, "torus", Vector3.new(0, bh * 0.7 + 0.3, 0), Vector3.new(bw * (1.7 + ri * 0.25), 0.08, bw * (1.7 + ri * 0.25)), Vector3.new(35 * ri, 0, 25 * ri), glow, Enum.Material.Neon)
		end
	end
	return parts
end

local function buildFierceEggSpecs(bp)
	local parts = {}
	local c1, c2, c3, tier = bp.c1, bp.c2, bp.c3, bp.z
	local armor = tier >= 2 and darken(c1, 0.42) or c1
	local glow = tier >= 2 and c3 or c2
	local sh = strHash(bp.shell)
	local ew = 1.00 + (sh % 4) * 0.06
	local eh = 1.32 + (math.floor(sh / 4) % 4) * 0.08

	addSpec(parts, "ball", Vector3.new(0, eh * 0.50, 0), Vector3.new(ew * 0.94, eh * 0.94, ew * 0.94), Vector3.zero, glow, Enum.Material.Neon)
	addSpec(parts, "ball", Vector3.new(0, eh * 0.48, 0), Vector3.new(ew, eh, ew), Vector3.new(10, 14, 0), armor, Enum.Material.Slate)
	for k = 0, 5 do
		local a = 2 * math.pi * k / 6 + (bp.i % 3) * 0.2
		addSpec(parts, "block", Vector3.new(math.cos(a) * ew * 0.46, eh * (0.36 + (k % 2) * 0.22), math.sin(a) * ew * 0.46), Vector3.new(0.38, 0.46, 0.22), Vector3.new(12, -math.deg(a) + 90, 0), c1)
	end

	addSpec(parts, "block", Vector3.new(0, eh * 0.56, -ew * 0.50), Vector3.new(0.62, 0.56, 0.20), Vector3.new(-8, 0, 0), c1)
	addSpec(parts, "ball", Vector3.new(0, eh * 0.56, -ew * 0.56), Vector3.new(0.34, 0.20, 0.14), Vector3.zero, glow, Enum.Material.Neon)
	for _, fs in ipairs({ -1, 1 }) do
		addSpec(parts, "spike", Vector3.new(fs * 0.26, eh * 0.70, -ew * 0.54), Vector3.new(0.10, 0.28, 0.10), Vector3.new(-18, 0, -fs * 28), BONE_COL)
		addSpec(parts, "spike", Vector3.new(fs * 0.22, eh * 0.40, -ew * 0.56), Vector3.new(0.09, 0.24, 0.09), Vector3.new(165, 0, -fs * 20), BONE_COL)
	end

	for _, s in ipairs({ -1, 1 }) do
		addSpec(parts, "spike", Vector3.new(s * ew * 0.44, eh * 0.94, 0), Vector3.new(0.22, 0.54, 0.22), Vector3.new(8, 0, -s * 22), armor, Enum.Material.Slate)
		addSpec(parts, "spike", Vector3.new(s * ew * 0.56, eh * 0.66, 0), Vector3.new(0.18, 0.42, 0.18), Vector3.new(0, 0, -s * 58), c1)
		addSpec(parts, "spike", Vector3.new(s * ew * 0.52, eh * 0.34, 0), Vector3.new(0.15, 0.32, 0.15), Vector3.new(0, 0, -s * 72), tier >= 4 and glow or c2, tier >= 5 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	end
	if tier >= 5 then
		addSpec(parts, "torus", Vector3.new(0, eh * 1.05, 0), Vector3.new(ew * 1.05, 0.08, ew * 1.05), Vector3.new(12, 0, 0), glow, Enum.Material.Neon)
	end
	addSpec(parts, "spike", Vector3.new(0, eh * 1.08, 0), Vector3.new(0.22, 0.38 + (strHash(bp.topper) % 3) * 0.12, 0.22), Vector3.zero, glow, tier >= 4 and Enum.Material.Neon or Enum.Material.SmoothPlastic)
	return parts
end

function ModelBuilder.ApplyMutation(model: Model, mutationId: string)
	local mut = MutationsConfig.List[mutationId]
	if not mut or mutationId == "Normal" then return end
	model:SetAttribute("Mutation", mutationId)
	local root = model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
	for _, desc in ipairs(model:GetDescendants()) do
		if desc:IsA("BasePart") and desc.Name ~= "Root" then
			if mutationId == "Gold" then desc.Material = Enum.Material.Metal; desc.Color = desc.Color:Lerp(Color3.fromRGB(255, 212, 48), 0.80); desc.Reflectance = 0.4
			elseif mutationId == "Diamond" then desc.Material = Enum.Material.Glass; desc.Color = desc.Color:Lerp(Color3.fromRGB(72, 225, 255), 0.78); desc.Reflectance = 0.5
			elseif mutationId == "Emerald" then desc.Material = Enum.Material.Neon; desc.Color = desc.Color:Lerp(Color3.fromRGB(0, 255, 136), 0.74)
			elseif mutationId == "Void" then desc.Material = Enum.Material.ForceField; desc.Color = Color3.fromRGB(148, 52, 238)
			elseif mutationId == "Rainbow" then desc.Material = Enum.Material.Neon; CollectionService:AddTag(desc, "RainbowAnimated")
			elseif mutationId == "Glitched" then desc.Material = Enum.Material.Neon; desc.Color = (math.random() > 0.5) and Color3.fromRGB(255, 0, 95) or Color3.fromRGB(0, 255, 230); CollectionService:AddTag(desc, "GlitchAnimated")
			elseif mutationId == "UltraSecret" then desc.Material = Enum.Material.Neon; desc.Color = Color3.fromRGB(255, 240, 110); CollectionService:AddTag(desc, "UltraSecretAnimated") end
		end
	end
	local oldHl = model:FindFirstChild("MutationHighlight"); if oldHl then oldHl:Destroy() end
	local hl = Instance.new("Highlight"); hl.Name = "MutationHighlight"; hl.FillColor = mut.color; hl.OutlineColor = Color3.new(1, 1, 1)
	hl.FillTransparency = (mutationId == "UltraSecret" or mutationId == "Rainbow") and 0.62 or 0.80; hl.OutlineTransparency = 0.12; hl.Parent = model
	if root then
		local oldPe = root:FindFirstChild("MutationAura"); if oldPe then oldPe:Destroy() end
		local pe = Instance.new("ParticleEmitter"); pe.Name = "MutationAura"; pe.Color = ColorSequence.new(mut.color, Color3.new(1, 1, 1))
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.3), NumberSequenceKeypoint.new(0.5, mutationId == "UltraSecret" and 1.0 or 0.5), NumberSequenceKeypoint.new(1, 0) })
		pe.Lifetime = NumberRange.new(0.6, 1.3); pe.Rate = mutationId == "UltraSecret" and 48 or (mutationId == "Glitched" and 30 or 16)
		pe.Speed = NumberRange.new(1.5, 4.8); pe.SpreadAngle = Vector2.new(180, 180); pe.LightEmission = 1; pe.Parent = root
		if mutationId == "UltraSecret" or mutationId == "Glitched" or mutationId == "Rainbow" or mutationId == "Void" then
			local light = Instance.new("PointLight"); light.Color = mut.color; light.Brightness = mutationId == "UltraSecret" and 4.5 or 2.2; light.Range = mutationId == "UltraSecret" and 24 or 15; light.Parent = root
		end
	end
end

function ModelBuilder.Build(category: string, id: string, opts): Model
	local bp = Blueprints[category] and Blueprints[category][id]
	assert(bp, "Unknown blueprint: " .. tostring(category) .. "/" .. tostring(id))
	local specs = (category == "pets") and buildFiercePetSpecs(bp) or buildFierceEggSpecs(bp)
	local mult = ((opts and opts.scaleMultiplier) or 1.0) * bp.s * STUD_UNIT
	local anchored = if opts and opts.anchored ~= nil then opts.anchored else true

	local model = Instance.new("Model"); model.Name = id
	local root = Instance.new("Part"); root.Name = "Root"; root.Size = Vector3.new(2, 2, 2) * bp.s; root.Transparency = 1
	root.Anchored = anchored; root.CanCollide = false; root.CanQuery = true; root.CFrame = CFrame.new(0, 0, 0); root.Parent = model
	model.PrimaryPart = root

	local minY, maxY = math.huge, -math.huge
	local builtParts = {}
	for idx, sp in ipairs(specs) do
		local pPos = sp.pos * mult
		local pSize = Vector3.new(math.max(0.12, sp.size.X * mult), math.max(0.12, sp.size.Y * mult), math.max(0.12, sp.size.Z * mult))
		local cfOff = CFrame.new(pPos) * CFrame.Angles(math.rad(sp.rot.X), math.rad(sp.rot.Y), math.rad(sp.rot.Z))
		if sp.shape == "cyl" or sp.shape == "torus" then
			pSize = Vector3.new(pSize.Y, pSize.X, pSize.Z); cfOff = cfOff * CFrame.Angles(0, 0, math.rad(90))
		end
		local part = makePrimitive(sp.shape, pSize)
		part.Name = "P" .. idx; part.Color = sp.color; part.Material = sp.mat; part.Anchored = anchored
		part.CFrame = root.CFrame * cfOff; part.Parent = model
		if not anchored then local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = part; w.Parent = part end
		minY = math.min(minY, pPos.Y - sp.size.Y * mult * 0.5); maxY = math.max(maxY, pPos.Y + sp.size.Y * mult * 0.5)
		table.insert(builtParts, part)
	end
	if minY < math.huge and maxY > minY then
		local h = math.max(1.6, maxY - minY)
		root.Size = Vector3.new(math.max(2.0, 2.4 * bp.s), h, math.max(2.0, 2.4 * bp.s))
		root.CFrame = CFrame.new(0, h * 0.5, 0)
		for _, p in ipairs(builtParts) do p.CFrame = p.CFrame + Vector3.new(0, -minY, 0) end
	end
	if opts and opts.rarity then
		local rInfo = RaritiesConfig.Tiers[opts.rarity]
		if rInfo and rInfo.order >= 5 then
			local pe = Instance.new("ParticleEmitter"); pe.Name = "RarityAura"
			pe.Color = ColorSequence.new(rInfo.color, rInfo.accent)
			pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25 * rInfo.scale), NumberSequenceKeypoint.new(1, 0) })
			pe.Rate = rInfo.order == 8 and 42 or (rInfo.order == 7 and 26 or 12)
			pe.Lifetime = NumberRange.new(0.8, 1.6); pe.Speed = NumberRange.new(1.2, 4.0); pe.SpreadAngle = Vector2.new(180, 180); pe.LightEmission = 1; pe.Parent = root
		end
	end
	if opts and opts.mutation and opts.mutation ~= "Normal" then ModelBuilder.ApplyMutation(model, opts.mutation) end
	return model
end

function ModelBuilder.BuildSwordTool(tier: number, upgradePower: number?): Tool
	local sw = SwordsConfig.Tiers[math.clamp(tier, 1, #SwordsConfig.Tiers)]
	local power = upgradePower or 0
	local tool = Instance.new("Tool"); tool.Name = sw.name; tool.RequiresHandle = true; tool.CanBeDropped = false; tool:SetAttribute("SwordTier", tier)
	local handle = Instance.new("Part"); handle.Name = "Handle"; handle.Size = Vector3.new(0.28, 1.15, 0.28); handle.Color = Color3.fromRGB(52, 36, 28); handle.Material = Enum.Material.SmoothPlastic; handle.CanCollide = false; handle.Massless = true; handle.Parent = tool

	local function weldPart(name, shape, size, offsetCF, col, mat)
		local p = makePrimitive(shape, size); p.Name = name; p.Color = col; p.Material = mat; p.Massless = true; p.CFrame = handle.CFrame * offsetCF; p.Parent = tool
		local w = Instance.new("WeldConstraint"); w.Part0 = handle; w.Part1 = p; w.Parent = p; return p
	end

	local bLen = 2.6 + tier * 0.42
	local bW = 0.26 + tier * 0.04
	local bMat = tier >= 4 and Enum.Material.Neon or (tier >= 2 and Enum.Material.Metal or Enum.Material.SmoothPlastic)
	weldPart("Pommel", "ball", Vector3.new(0.40, 0.40, 0.40), CFrame.new(0, -0.65, 0), sw.guardColor, Enum.Material.Metal)
	weldPart("Guard", "block", Vector3.new(1.05 + tier * 0.14, 0.26, 0.36), CFrame.new(0, 0.60, 0), sw.guardColor, Enum.Material.Metal)
	weldPart("Gem", "ball", Vector3.new(0.32, 0.32, 0.42), CFrame.new(0, 0.60, 0), sw.gemColor, Enum.Material.Neon)
	local blade = weldPart("Blade", "block", Vector3.new(bW, bLen, 0.13), CFrame.new(0, 0.72 + bLen * 0.5, 0), sw.bladeColor, bMat)
	weldPart("Tip", "spike", Vector3.new(bW * 1.1, 0.72, 0.15), CFrame.new(0, 0.72 + bLen + 0.34, 0), sw.bladeColor, bMat)
	if tier >= 3 then
		for _, s in ipairs({ -1, 1 }) do
			weldPart("Wing" .. s, "spike", Vector3.new(0.22, 0.52, 0.18), CFrame.new(s * (0.58 + tier * 0.06), 0.80, 0) * CFrame.Angles(0, 0, math.rad(-s * 34)), sw.gemColor, Enum.Material.Neon)
		end
	end
	if tier >= 4 or power >= 3 then
		local pe = Instance.new("ParticleEmitter"); pe.Name = "BladeAura"
		pe.Color = ColorSequence.new(sw.bladeColor, sw.gemColor)
		pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.14 + tier * 0.04), NumberSequenceKeypoint.new(1, 0) })
		pe.Rate = 6 + tier * 5 + power * 2; pe.Lifetime = NumberRange.new(0.25, 0.65); pe.Speed = NumberRange.new(0.5, 2.5); pe.LightEmission = 1; pe.Parent = blade
	end
	local a0 = Instance.new("Attachment"); a0.Position = Vector3.new(0, 0.8, 0); a0.Parent = handle
	local a1 = Instance.new("Attachment"); a1.Position = Vector3.new(0, 0.8 + bLen + 0.55, 0); a1.Parent = handle
	local trail = Instance.new("Trail"); trail.Name = "SwingTrail"; trail.Attachment0 = a0; trail.Attachment1 = a1
	trail.Color = ColorSequence.new(sw.bladeColor, sw.gemColor); trail.Lifetime = 0.20 + tier * 0.03; trail.LightEmission = 1; trail.Enabled = false; trail.Parent = handle
	tool.GripPos = Vector3.new(0, -0.40, 0)
	return tool
end

function ModelBuilder.BuildHaloModel(tier: number): Model
	local hl = HalosConfig.Tiers[math.clamp(tier, 1, #HalosConfig.Tiers)]
	local m = Instance.new("Model"); m.Name = "EquippedHalo"; m:SetAttribute("HaloTier", tier)
	local root = Instance.new("Part"); root.Name = "Root"; root.Size = Vector3.new(0.4, 0.4, 0.4); root.Transparency = 1; root.CanCollide = false; root.Massless = true; root.CFrame = CFrame.new(0, 0, 0); root.Parent = m; m.PrimaryPart = root
	local function addRing(radius, thickness, col, rotDeg)
		local segs = 12
		for i = 0, segs - 1 do
			local a = 2 * math.pi * i / segs
			local p = Instance.new("Part"); p.Name = "RingSeg"; p.Size = Vector3.new(thickness, thickness, (2 * math.pi * radius / segs) * 1.08); p.Color = col; p.Material = Enum.Material.Neon; p.CanCollide = false; p.Massless = true
			p.CFrame = root.CFrame * CFrame.Angles(math.rad(rotDeg.X), math.rad(rotDeg.Y), math.rad(rotDeg.Z)) * CFrame.new(math.cos(a) * radius, 0, math.sin(a) * radius) * CFrame.Angles(0, -a, 0); p.Parent = m
			local w = Instance.new("WeldConstraint"); w.Part0 = root; w.Part1 = p; w.Parent = p
		end
	end
	addRing(1.05, 0.14, hl.color, Vector3.zero)
	if hl.rings >= 2 then addRing(1.38, 0.10, hl.accent, Vector3.new(16, 0, 0)) end
	if hl.rings >= 3 then addRing(1.66, 0.09, hl.color, Vector3.new(-16, 0, 18)) end
	local pe = Instance.new("ParticleEmitter"); pe.Color = ColorSequence.new(hl.color, hl.accent); pe.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.25 + tier * 0.04), NumberSequenceKeypoint.new(1, 0) }); pe.Rate = 10 + tier * 5; pe.Lifetime = NumberRange.new(0.4, 0.9); pe.Speed = NumberRange.new(0.5, 2.2); pe.LightEmission = 1; pe.Parent = root
	local light = Instance.new("PointLight"); light.Color = hl.color; light.Brightness = 1.8 + tier * 0.55; light.Range = 9 + tier * 2.5; light.Parent = root
	return m
end
return ModelBuilder
