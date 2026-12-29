local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared:WaitForChild("ItemsConfig"))
local ShopsConfig = require(Shared:WaitForChild("ShopsConfig"))
local ThemeConfig = require(Shared:WaitForChild("ThemeConfig"))
local Utils = require(Shared:WaitForChild("Utils"))
local WB = { _root = nil, _cages = {}, _fish = {}, _showcase = {}, _boat = nil, _onPrompt = nil, _boatId = "" }
local function mkPart(parent, name, size, cf, color, mat, trans, shape)
	local p = Instance.new("Part"); p.Name = name; p.Size = size; p.CFrame = cf; p.Anchored = true
	p.Color = color; p.Material = mat or Enum.Material.WoodPlanks; p.Transparency = trans or 0
	p.TopSurface = Enum.SurfaceType.Smooth; p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end; p.Parent = parent; return p
end
local function mkSign(parent, text, offset, w, h, bg, tc)
	local bb = Instance.new("BillboardGui"); bb.Size = UDim2.fromOffset(w or 150, h or 42)
	bb.StudsOffset = offset or Vector3.new(0, 4, 0); bb.MaxDistance = 95; bb.AlwaysOnTop = false; bb.Parent = parent
	local f = Instance.new("Frame"); f.Size = UDim2.fromScale(1, 1); f.BackgroundColor3 = bg or ThemeConfig.Colors.TimberDark; f.BackgroundTransparency = 0.12; f.Parent = bb; Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
	local l = Instance.new("TextLabel"); l.Name = "Txt"; l.Size = UDim2.fromScale(0.92, 0.86); l.Position = UDim2.fromScale(0.04, 0.07); l.BackgroundTransparency = 1; l.Font = Enum.Font.GothamBold; l.TextScaled = true; l.TextColor3 = tc or ThemeConfig.Colors.TextLight; l.Text = text; l.Parent = f
	return l
end
local function mkLantern(parent, pos)
	mkPart(parent, "LanternPost", Vector3.new(0.45, 7, 0.45), CFrame.new(pos + Vector3.new(0, 3.5, 0)), Color3.fromRGB(62, 42, 28), Enum.Material.Wood)
	mkPart(parent, "LanternArm", Vector3.new(0.35, 0.35, 2.0), CFrame.new(pos + Vector3.new(0, 6.8, 0.8)), Color3.fromRGB(52, 42, 36), Enum.Material.Metal)
	local g = mkPart(parent, "LanternGlow", Vector3.new(1.0, 1.2, 1.0), CFrame.new(pos + Vector3.new(0, 5.9, 1.5)), Color3.fromRGB(255, 212, 118), Enum.Material.Neon, 0.1, Enum.PartType.Ball); g.CanCollide = false
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromRGB(255, 194, 96); pl.Brightness = 2.1; pl.Range = 22; pl.Parent = g
end
local function mkPalm(parent, pos, rotY)
	local base = CFrame.new(pos) * CFrame.Angles(0, rotY, 0)
	local cur = base
	for i = 1, 5 do
		cur = cur * CFrame.new(0, 2.6, 0.45) * CFrame.Angles(math.rad(6), 0, 0)
		mkPart(parent, "PalmTrunk", Vector3.new(1.3 - i * 0.1, 3.0, 1.3 - i * 0.1), cur, Color3.fromRGB(122, 84, 52), Enum.Material.Wood)
	end
	for a = 1, 7 do
		local fcf = cur * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, math.rad(a * 51), math.rad(34)) * CFrame.new(0, -0.4, 3.2)
		local leaf = mkPart(parent, "PalmLeaf", Vector3.new(1.8, 0.25, 6.8), fcf, Color3.fromRGB(52, 134, 68), Enum.Material.Grass); leaf.CanCollide = false
	end
	for c = 1, 3 do mkPart(parent, "Coconut", Vector3.new(0.85, 0.85, 0.85), cur * CFrame.new(math.cos(c * 2.1) * 0.9, 0.6, math.sin(c * 2.1) * 0.9), Color3.fromRGB(98, 62, 34), Enum.Material.Wood, 0, Enum.PartType.Ball) end
end
local function mkStall(parent, name, pos, accent, label, tabKey, propFn)
	local base = CFrame.new(pos)
	local counter = mkPart(parent, name .. "_Counter", Vector3.new(10, 2.8, 4.2), base * CFrame.new(0, 1.4, 0), Color3.fromRGB(108, 74, 48), Enum.Material.WoodPlanks)
	mkPart(parent, name .. "_Top", Vector3.new(10.8, 0.45, 5.0), base * CFrame.new(0, 3.0, 0), Color3.fromRGB(238, 222, 195), Enum.Material.Wood)
	for _, sx in ipairs({ -4.5, 4.5 }) do mkPart(parent, name .. "_Pole", Vector3.new(0.5, 7.6, 0.5), base * CFrame.new(sx, 3.8, 1.8), Color3.fromRGB(72, 48, 32), Enum.Material.Wood); mkPart(parent, name .. "_PoleB", Vector3.new(0.5, 8.6, 0.5), base * CFrame.new(sx, 4.3, -1.8), Color3.fromRGB(72, 48, 32), Enum.Material.Wood) end
	for s = 0, 5 do
		local col = if s % 2 == 0 then accent else Color3.fromRGB(250, 240, 220)
		mkPart(parent, name .. "_Awning", Vector3.new(1.85, 0.35, 6.2), base * CFrame.new(-4.6 + s * 1.84, 7.9, 0.1) * CFrame.Angles(math.rad(14), 0, 0), col, Enum.Material.Fabric)
	end
	mkSign(counter, label, Vector3.new(0, 8.6, 0), 175, 40, accent, ThemeConfig.Colors.TextDark)
	local pr = Instance.new("ProximityPrompt"); pr.ObjectText = label; pr.ActionText = "Buka"; pr.KeyboardKeyCode = Enum.KeyCode.E; pr.HoldDuration = 0; pr.MaxActivationDistance = 13; pr.RequiresLineOfSight = false; pr.Parent = counter
	pr.Triggered:Connect(function(plr) if WB._onPrompt then WB._onPrompt(plr, tabKey) end end)
	if propFn then propFn(base) end
end
local function buildCreature(parent, name, info, sizeKey, mutKey, shiny, center, radius)
	local sz = ItemsConfig.Sizes[sizeKey or "Normal"] or ItemsConfig.Sizes.Normal
	local mut = ItemsConfig.Mutations[mutKey or "None"] or ItemsConfig.Mutations.None
	local sc = (info.BaseScale or 1) * sz.Scale * 0.72
	local mat = if mutKey ~= "None" and mutKey ~= nil then Enum.Material.Neon else Enum.Material.SmoothPlastic
	local bCol = if mutKey ~= "None" and mutKey ~= nil then info.BodyColor:Lerp(mut.Color, 0.55) else info.BodyColor
	local model = Instance.new("Model"); model.Name = name
	local function wp(pname, size, offsetCF, col, shape, m)
		local pt = Instance.new("Part"); pt.Name = pname; pt.Size = size * sc; pt.Color = col; pt.Material = m or mat
		pt.TopSurface = Enum.SurfaceType.Smooth; pt.BottomSurface = Enum.SurfaceType.Smooth
		if shape then pt.Shape = shape end
		pt.CanCollide = false; pt.Anchored = false; pt.Massless = true
		pt.CFrame = CFrame.new(center) * offsetCF; pt.Parent = model; return pt
	end
	local body
	if info.Shape == "Shell" then
		body = wp("Body", Vector3.new(1.8, 0.9, 1.8), CFrame.new(), bCol, Enum.PartType.Ball)
		wp("ShellTop", Vector3.new(1.9, 0.65, 1.9), CFrame.new(0, 0.35 * sc, -0.25 * sc) * CFrame.Angles(math.rad(-28), 0, 0), info.AccentColor, Enum.PartType.Ball)
		wp("Pearl", Vector3.new(0.65, 0.65, 0.65), CFrame.new(0, 0.3 * sc, 0.25 * sc), Color3.fromRGB(255, 250, 232), Enum.PartType.Ball, Enum.Material.Neon)
	elseif info.Shape == "Crab" then
		body = wp("Body", Vector3.new(1.9, 0.75, 1.4), CFrame.new(), bCol, Enum.PartType.Ball)
		wp("ClawL", Vector3.new(0.7, 0.5, 0.95), CFrame.new(-1.05 * sc, 0.1 * sc, 0.85 * sc), info.AccentColor, Enum.PartType.Ball)
		wp("ClawR", Vector3.new(0.7, 0.5, 0.95), CFrame.new(1.05 * sc, 0.1 * sc, 0.85 * sc), info.AccentColor, Enum.PartType.Ball)
		wp("EyeL", Vector3.new(0.24, 0.24, 0.24), CFrame.new(-0.4 * sc, 0.48 * sc, 0.6 * sc), Color3.new(0.08, 0.08, 0.08), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
		wp("EyeR", Vector3.new(0.24, 0.24, 0.24), CFrame.new(0.4 * sc, 0.48 * sc, 0.6 * sc), Color3.new(0.08, 0.08, 0.08), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
	elseif info.Shape == "Ray" then
		body = wp("Body", Vector3.new(2.8, 0.38, 1.9), CFrame.new(), bCol, Enum.PartType.Block)
		wp("WingL", Vector3.new(1.5, 0.22, 1.1), CFrame.new(-1.8 * sc, 0, -0.1 * sc) * CFrame.Angles(0, math.rad(25), 0), info.FinColor, Enum.PartType.Wedge)
		wp("WingR", Vector3.new(1.5, 0.22, 1.1), CFrame.new(1.8 * sc, 0, -0.1 * sc) * CFrame.Angles(0, math.rad(-25), 0), info.FinColor, Enum.PartType.Wedge)
		wp("Tail", Vector3.new(0.24, 0.22, 2.2), CFrame.new(0, 0, -1.8 * sc), info.AccentColor, Enum.PartType.Block)
	else
		body = wp("Body", Vector3.new(1.1, 1.15, 2.4), CFrame.new(), bCol, Enum.PartType.Ball)
		wp("Tail", Vector3.new(0.28, 1.25, 1.15), CFrame.new(0, 0, -1.45 * sc), info.FinColor, Enum.PartType.Wedge)
		wp("Dorsal", Vector3.new(0.22, 0.75, 1.1), CFrame.new(0, 0.72 * sc, -0.15 * sc), info.AccentColor, Enum.PartType.Wedge)
		wp("EyeL", Vector3.new(0.24, 0.24, 0.24), CFrame.new(-0.42 * sc, 0.22 * sc, 0.85 * sc), Color3.new(0.06, 0.06, 0.06), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
		wp("EyeR", Vector3.new(0.24, 0.24, 0.24), CFrame.new(0.42 * sc, 0.22 * sc, 0.85 * sc), Color3.new(0.06, 0.06, 0.06), Enum.PartType.Ball, Enum.Material.SmoothPlastic)
	end
	body.Anchored = true; model.PrimaryPart = body
	for _, pt in ipairs(model:GetChildren()) do
		if pt:IsA("BasePart") and pt ~= body then local w = Instance.new("WeldConstraint"); w.Part0 = body; w.Part1 = pt; w.Parent = body end
	end
	if mut.Sparkle or shiny then
		local sp = Instance.new("Sparkles"); sp.SparkleColor = if shiny then Color3.fromRGB(255, 245, 165) else mut.Color; sp.Parent = body
		local pl = Instance.new("PointLight"); pl.Color = mut.Color; pl.Brightness = 1.6; pl.Range = 9; pl.Parent = body
	end
	model:SetAttribute("CX", center.X); model:SetAttribute("CY", center.Y); model:SetAttribute("CZ", center.Z)
	model:SetAttribute("Radius", radius); model:SetAttribute("Speed", 0.9 + (math.random() * 0.5)); model:SetAttribute("Phase", math.random() * 6.28)
	model.Parent = parent; return model
end
function WB.SetupLighting()
	local atmo = Lighting:FindFirstChild("KSAtmosphere") or Instance.new("Atmosphere"); atmo.Name = "KSAtmosphere"; atmo.Parent = Lighting
	local bloom = Lighting:FindFirstChild("KSBloom") or Instance.new("BloomEffect"); bloom.Name = "KSBloom"; bloom.Intensity = 0.55; bloom.Size = 22; bloom.Threshold = 1.1; bloom.Parent = Lighting
	local cc = Lighting:FindFirstChild("KSColor") or Instance.new("ColorCorrectionEffect"); cc.Name = "KSColor"; cc.Saturation = 0.16; cc.Contrast = 0.08; cc.Parent = Lighting
	local sr = Lighting:FindFirstChild("KSSunRays") or Instance.new("SunRaysEffect"); sr.Name = "KSSunRays"; sr.Intensity = 0.18; sr.Spread = 0.6; sr.Parent = Lighting
	local p = ThemeConfig.TimePhases.Sunset
	Lighting.ClockTime = p.ClockTime; Lighting.Brightness = p.Brightness; Lighting.Ambient = p.Ambient; Lighting.OutdoorAmbient = p.Outdoor
	atmo.Color = p.Atmo; atmo.Decay = p.Decay; atmo.Density = p.Density; atmo.Haze = 1.4; atmo.Glare = 0.25
	local cl = workspace.Terrain:FindFirstChild("KSClouds") or Instance.new("Clouds"); cl.Name = "KSClouds"; cl.Cover = 0.45; cl.Density = 0.55; cl.Color = p.Cloud; cl.Parent = workspace.Terrain
end
function WB.UpdateBoat(boatId: string)
	if WB._boatId == boatId and WB._boat then return end
	WB._boatId = boatId
	if WB._boat then WB._boat:Destroy(); WB._boat = nil end
	if not WB._root then return end
	local info = ShopsConfig.GearAndBoatShop.Boats[1]
	for _, b in ipairs(ShopsConfig.GearAndBoatShop.Boats) do if b.Id == boatId then info = b end end
	local m = Instance.new("Model"); m.Name = "ActiveBoat"
	local base = CFrame.new(40, 0.7, 10) * CFrame.Angles(0, math.rad(180), 0)
	local len = if info.Rank == 3 then 16 elseif info.Rank == 2 then 12 else 9
	local wid = if info.Rank == 3 then 7 elseif info.Rank == 2 then 5.2 else 4.2
	mkPart(m, "Hull", Vector3.new(wid, 1.8, len), base, info.Color, Enum.Material.WoodPlanks)
	mkPart(m, "Bow", Vector3.new(wid * 0.9, 1.8, 3.6), base * CFrame.new(0, 0, len / 2 + 1.8) * CFrame.Angles(0, math.rad(180), 0), info.Color, Enum.Material.WoodPlanks, 0, Enum.PartType.Wedge)
	mkPart(m, "Bench", Vector3.new(wid - 0.8, 0.4, 1.4), base * CFrame.new(0, 0.9, 0), Color3.fromRGB(220, 198, 165), Enum.Material.Wood)
	if info.Rank >= 2 then mkPart(m, "Motor", Vector3.new(1.5, 2.2, 1.5), base * CFrame.new(0, 0.6, -len / 2 - 0.6), Color3.fromRGB(58, 62, 70), Enum.Material.Metal) end
	if info.Rank >= 3 then mkPart(m, "Cabin", Vector3.new(wid - 1.2, 4.2, 4.8), base * CFrame.new(0, 2.6, -1.2), Color3.fromRGB(246, 236, 218), Enum.Material.Wood); mkPart(m, "Roof", Vector3.new(wid - 0.6, 0.5, 5.4), base * CFrame.new(0, 4.9, -1.2), Color3.fromRGB(192, 76, 54), Enum.Material.Wood) end
	local lnt = mkPart(m, "BoatLantern", Vector3.new(0.8, 0.9, 0.8), base * CFrame.new(0, 2.2, len / 2 - 0.5), Color3.fromRGB(255, 214, 118), Enum.Material.Neon, 0.1, Enum.PartType.Ball); lnt.CanCollide = false
	local pl = Instance.new("PointLight"); pl.Color = Color3.fromRGB(255, 200, 105); pl.Range = 16; pl.Brightness = 1.6; pl.Parent = lnt
	mkSign(lnt, info.Name, Vector3.new(0, 2.5, 0), 140, 32, ThemeConfig.Colors.TimberDark, ThemeConfig.Colors.GoldCoin)
	m.Parent = WB._root; WB._boat = m
end
function WB.Init(onPromptFn)
	WB._onPrompt = onPromptFn
	local oldBase = workspace:FindFirstChild("Baseplate"); if oldBase then oldBase:Destroy() end
	local oldW = workspace:FindFirstChild("KerambaSenjaWorld"); if oldW then oldW:Destroy() end
	pcall(function() workspace.Terrain:Clear() end)
	workspace.Terrain:FillBlock(CFrame.new(0, -14, 60), Vector3.new(540, 12, 540), Enum.Material.Sand)
	workspace.Terrain:FillBlock(CFrame.new(0, -4.5, 60), Vector3.new(540, 9, 540), Enum.Material.Water)
	workspace.Terrain.WaterColor = ThemeConfig.TimePhases.Sunset.Water; workspace.Terrain.WaterTransparency = 0.28; workspace.Terrain.WaterReflectance = 0.9; workspace.Terrain.WaterWaveSize = 0.16; workspace.Terrain.WaterWaveSpeed = 11
	WB.SetupLighting()
	local root = Instance.new("Folder"); root.Name = "KerambaSenjaWorld"; root.Parent = workspace; WB._root = root
	local fishF = Instance.new("Folder"); fishF.Name = "FishVisuals"; fishF.Parent = root; WB._fishFolder = fishF
	local decoF = Instance.new("Folder"); decoF.Name = "Decor"; decoF.Parent = root
	mkPart(decoF, "IslandSand", Vector3.new(6, 78, 78), CFrame.new(0, -0.5, -42) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(228, 198, 146), Enum.Material.Sand, 0, Enum.PartType.Cylinder)
	mkPart(decoF, "IslandGrass", Vector3.new(3.2, 56, 56), CFrame.new(0, 2.2, -46) * CFrame.Angles(0, 0, math.rad(90)), Color3.fromRGB(76, 148, 68), Enum.Material.Grass, 0, Enum.PartType.Cylinder)
	mkPalm(decoF, Vector3.new(-20, 3.2, -44), 0.4); mkPalm(decoF, Vector3.new(20, 3.2, -42), 2.1); mkPalm(decoF, Vector3.new(-10, 3.2, -56), 4.0); mkPalm(decoF, Vector3.new(12, 3.2, -55), 5.2)
	local fireLog = mkPart(decoF, "CampfireLog", Vector3.new(2.2, 0.8, 2.2), CFrame.new(0, 4.1, -36), Color3.fromRGB(82, 52, 32), Enum.Material.Wood)
	local fr = Instance.new("Fire"); fr.Size = 5; fr.Heat = 6; fr.Parent = fireLog
	local fp = Instance.new("PointLight"); fp.Color = Color3.fromRGB(255, 160, 72); fp.Range = 24; fp.Brightness = 2.4; fp.Parent = fireLog
	mkPart(root, "MainDock", Vector3.new(64, 1.5, 24), CFrame.new(0, 2.0, -2), Color3.fromRGB(116, 78, 48), Enum.Material.WoodPlanks)
	mkPart(root, "BoatJetty", Vector3.new(16, 1.2, 10), CFrame.new(36, 1.6, 2), Color3.fromRGB(108, 72, 44), Enum.Material.WoodPlanks)
	for _, px in ipairs({ -28, -14, 0, 14, 28 }) do for _, pz in ipairs({ -12, 8 }) do mkPart(decoF, "Piling", Vector3.new(1.2, 13, 1.2), CFrame.new(px, -4, pz), Color3.fromRGB(68, 48, 32), Enum.Material.Wood) end end
	local sp = Instance.new("SpawnLocation"); sp.Name = "DockSpawn"; sp.Size = Vector3.new(7, 0.3, 7); sp.CFrame = CFrame.new(0, 2.85, -1); sp.Anchored = true; sp.Transparency = 1; sp.Neutral = true; sp.Parent = root
	mkLantern(decoF, Vector3.new(-28, 2.75, 8)); mkLantern(decoF, Vector3.new(0, 2.75, 8)); mkLantern(decoF, Vector3.new(28, 2.75, 8)); mkLantern(decoF, Vector3.new(-10, 2.75, -11)); mkLantern(decoF, Vector3.new(10, 2.75, -11))
	mkStall(decoF, "ShopSeed", Vector3.new(-18, 2.75, -9), Color3.fromRGB(68, 178, 108), "TOKO BIBIT", "Seed", function(b) mkPart(decoF, "SeedSack", Vector3.new(1.6, 1.6, 1.6), b * CFrame.new(-3, 3.6, 0), Color3.fromRGB(205, 178, 128), Enum.Material.Fabric, 0, Enum.PartType.Ball); mkPart(decoF, "SeedSack2", Vector3.new(1.4, 1.4, 1.4), b * CFrame.new(-1.3, 3.5, 0.4), Color3.fromRGB(185, 152, 102), Enum.Material.Fabric, 0, Enum.PartType.Ball) end)
	mkStall(decoF, "ShopGear", Vector3.new(0, 2.75, -9), Color3.fromRGB(52, 148, 198), "ALAT & KAPAL", "Gear", function(b) mkPart(decoF, "Buoy", Vector3.new(1.8, 0.6, 1.8), b * CFrame.new(3.1, 3.4, 0), Color3.fromRGB(235, 78, 56), Enum.Material.SmoothPlastic, 0, Enum.PartType.Cylinder) end)
	mkStall(decoF, "ShopUpgrade", Vector3.new(18, 2.75, -9), Color3.fromRGB(238, 138, 58), "UPGRADE TAMBAK", "Farm", function(b) mkPart(decoF, "Planks", Vector3.new(2.8, 0.6, 1.6), b * CFrame.new(2.6, 3.4, 0), Color3.fromRGB(152, 104, 62), Enum.Material.WoodPlanks) end)
	local appr = mkPart(decoF, "AppraisalDesk", Vector3.new(5.5, 2.5, 3.4), CFrame.new(28, 4.0, -2), Color3.fromRGB(98, 62, 128), Enum.Material.Wood)
	mkSign(appr, "APPRAISAL", Vector3.new(0, 3.4, 0), 130, 34, ThemeConfig.Colors.PurpleRare, ThemeConfig.Colors.TextLight)
	local apPr = Instance.new("ProximityPrompt"); apPr.ObjectText = "Appraisal"; apPr.ActionText = "Buka"; apPr.HoldDuration = 0; apPr.MaxActivationDistance = 12; apPr.RequiresLineOfSight = false; apPr.Parent = appr
	apPr.Triggered:Connect(function(plr) if WB._onPrompt then WB._onPrompt(plr, "Plot") end end)
	table.clear(WB._cages)
	for idx = 1, 16 do
		local col = (idx - 1) % 4; local row = math.floor((idx - 1) / 4)
		local cx = -16.5 + col * 11; local cz = 18 + row * 11
		local cf = Instance.new("Folder"); cf.Name = "Cage_" .. idx; cf.Parent = root
		local parts = {}
		local fw = mkPart(cf, "FrameN", Vector3.new(8.6, 0.7, 0.7), CFrame.new(cx, 0.8, cz - 4), Color3.fromRGB(98, 66, 38), Enum.Material.WoodPlanks); table.insert(parts, fw)
		table.insert(parts, mkPart(cf, "FrameS", Vector3.new(8.6, 0.7, 0.7), CFrame.new(cx, 0.8, cz + 4), Color3.fromRGB(98, 66, 38), Enum.Material.WoodPlanks))
		table.insert(parts, mkPart(cf, "FrameW", Vector3.new(0.7, 0.7, 8.6), CFrame.new(cx - 4, 0.8, cz), Color3.fromRGB(98, 66, 38), Enum.Material.WoodPlanks))
		table.insert(parts, mkPart(cf, "FrameE", Vector3.new(0.7, 0.7, 8.6), CFrame.new(cx + 4, 0.8, cz), Color3.fromRGB(98, 66, 38), Enum.Material.WoodPlanks))
		for _, bx in ipairs({ -4, 4 }) do for _, bz in ipairs({ -4, 4 }) do table.insert(parts, mkPart(cf, "Buoy", Vector3.new(1.1, 1.1, 1.1), CFrame.new(cx + bx, 1.1, cz + bz), Color3.fromRGB(48, 138, 212), Enum.Material.SmoothPlastic, 0, Enum.PartType.Ball)) end end
		local net = mkPart(cf, "NetWater", Vector3.new(7.4, 0.35, 7.4), CFrame.new(cx, 0.35, cz), Color3.fromRGB(36, 178, 188), Enum.Material.Neon, 0.62); net.CanCollide = false; table.insert(parts, net)
		local lbl = mkSign(net, "Slot " .. idx, Vector3.new(0, 3.0, 0), 130, 36, ThemeConfig.Colors.TimberDark, ThemeConfig.Colors.TextLight)
		WB._cages[idx] = { Folder = cf, Parts = parts, Center = Vector3.new(cx, -0.8, cz), Label = lbl, Net = net }
	end
	mkPart(root, "CatwalkMain", Vector3.new(44, 0.9, 2.2), CFrame.new(0, 1.3, 12), Color3.fromRGB(108, 72, 44), Enum.Material.WoodPlanks)
	table.clear(WB._showcase)
	mkPart(root, "ShowcaseDeck", Vector3.new(12, 1.4, 48), CFrame.new(-40, 1.8, 24), Color3.fromRGB(82, 56, 38), Enum.Material.WoodPlanks)
	mkSign(mkPart(root, "ShowHeader", Vector3.new(2, 1, 2), CFrame.new(-40, 8, 4), Color3.fromRGB(255, 200, 80), Enum.Material.Neon, 1), "KERAMBA PAMER", Vector3.new(0, 0, 0), 170, 38, ThemeConfig.Colors.GoldCoin, ThemeConfig.Colors.TextDark)
	for s = 1, 6 do
		local sz = 8 + (s - 1) * 7.2
		mkPart(root, "ShowBase_" .. s, Vector3.new(5.6, 1.0, 5.6), CFrame.new(-40, 3.0, sz), Color3.fromRGB(52, 42, 36), Enum.Material.Slate)
		local glass = mkPart(root, "ShowGlass_" .. s, Vector3.new(5.2, 4.2, 5.2), CFrame.new(-40, 5.6, sz), Color3.fromRGB(120, 225, 255), Enum.Material.Glass, 0.72); glass.CanCollide = false
		local slbl = mkSign(glass, "Pamer " .. s, Vector3.new(0, 3.2, 0), 125, 34, ThemeConfig.Colors.TimberDark, ThemeConfig.Colors.GoldCoin)
		WB._showcase[s] = { Center = Vector3.new(-40, 5.4, sz), Label = slbl, Glass = glass }
	end
	local zf = Instance.new("Folder"); zf.Name = "SeaZones"; zf.Parent = root
	mkPart(zf, "ReefDeck", Vector3.new(16, 1.2, 12), CFrame.new(0, 1.4, 110), Color3.fromRGB(122, 86, 52), Enum.Material.WoodPlanks)
	mkSign(mkPart(zf, "ReefPost", Vector3.new(1, 7, 1), CFrame.new(0, 4.5, 115), Color3.fromRGB(92, 62, 38), Enum.Material.Wood), "KARANG DANGKAL", Vector3.new(0, 4.5, 0), 170, 36, ThemeConfig.Colors.GreenGood, ThemeConfig.Colors.TextDark)
	for i = 1, 6 do mkPart(zf, "Coral", Vector3.new(3.5, 2.5 + (i % 3), 3.5), CFrame.new(-14 + i * 5, 0.2, 122 + (i % 2) * 6), Color3.fromRGB(235, 110 + i * 18, 130), Enum.Material.Rock, 0, Enum.PartType.Ball) end
	mkPart(zf, "MidDeck", Vector3.new(16, 1.2, 12), CFrame.new(-92, 1.4, 150), Color3.fromRGB(98, 72, 48), Enum.Material.WoodPlanks)
	local bc = mkPart(zf, "MidBeacon", Vector3.new(2.2, 2.2, 2.2), CFrame.new(-92, 10, 162), Color3.fromRGB(255, 78, 52), Enum.Material.Neon, 0, Enum.PartType.Ball); bc.CanCollide = false
	mkPart(zf, "MidBuoy", Vector3.new(4, 10, 4), CFrame.new(-92, 4, 162), Color3.fromRGB(215, 72, 58), Enum.Material.Metal)
	mkSign(bc, "LAUT TENGAH", Vector3.new(0, 3.2, 0), 160, 36, ThemeConfig.Colors.CalmSea, ThemeConfig.Colors.TextLight)
	mkPart(zf, "DeepDeck", Vector3.new(16, 1.2, 12), CFrame.new(105, 1.4, 170), Color3.fromRGB(66, 52, 78), Enum.Material.Slate)
	local wr = mkPart(zf, "WhirlRing", Vector3.new(24, 0.7, 24), CFrame.new(105, 0.3, 192), Color3.fromRGB(58, 215, 255), Enum.Material.Neon, 0.45, Enum.PartType.Cylinder); wr.Orientation = Vector3.new(0, 0, 90); wr.CanCollide = false
	for s = 1, 5 do mkPart(zf, "Crystal", Vector3.new(3, 11 + s * 2, 3), CFrame.new(105 + math.cos(s * 1.25) * 18, 4, 192 + math.sin(s * 1.25) * 18), Color3.fromRGB(95, 75, 235), Enum.Material.Neon, 0.15) end
	mkSign(wr, "PALUNG PUSARAN", Vector3.new(0, 7, 0), 175, 38, ThemeConfig.Colors.PurpleRare, ThemeConfig.Colors.TextLight)
	WB.UpdateBoat("WoodenSampan")
end
function WB.SyncPlots(prof, dm, weatherMult: number)
	if not prof or not WB._fishFolder then return end
	local tierCfg = ShopsConfig.FarmUpgradeShop.Tiers[prof.FarmTier or 1] or ShopsConfig.FarmUpgradeShop.Tiers[1]
	WB.UpdateBoat(prof.EquippedBoat or "WoodenSampan")
	local bySlot = {}; for _, sl in ipairs(prof.Plots or {}) do if sl.SlotId then bySlot[sl.SlotId] = sl end end
	for idx = 1, 16 do
		local cg = WB._cages[idx]
		local unlocked = idx <= (tierCfg.Slots or 4)
		if cg then
			for _, pt in ipairs(cg.Parts) do pt.Transparency = if not unlocked then 0.85 elseif pt == cg.Net then 0.58 else 0 end
			local sl = bySlot[idx]
			local fname = "PlotFish_" .. idx
			if not unlocked then
				cg.Label.Text = "Terkunci"; cg.Label.TextColor3 = Color3.fromRGB(165, 165, 165)
				local old = WB._fishFolder:FindFirstChild(fname); if old then old:Destroy() end; WB._fish[fname] = nil
			elseif not sl then
				cg.Label.Text = "Slot " .. idx .. " Kosong"; cg.Label.TextColor3 = ThemeConfig.Colors.TextLight
				local old = WB._fishFolder:FindFirstChild(fname); if old then old:Destroy() end; WB._fish[fname] = nil
			else
				local info = ItemsConfig.Items[sl.ItemId]
				local pct, rem, ready = dm.GetProgress(sl, tierCfg, weatherMult)
				local mut = ItemsConfig.Mutations[sl.MutationKey or "None"] or ItemsConfig.Mutations.None
				if ready then cg.Label.Text = (info and info.Name or sl.ItemId) .. " SIAP!"; cg.Label.TextColor3 = ThemeConfig.Colors.GoldCoin
				else cg.Label.Text = string.format("%s %d%% (%s)", info and info.Name or sl.ItemId, math.floor(pct * 100), Utils.FormatTimer(rem)); cg.Label.TextColor3 = if sl.MutationKey ~= "None" then mut.Color else ThemeConfig.Colors.TextLight end
				local sig = tostring(sl.ItemId) .. "|" .. tostring(sl.SizeKey) .. "|" .. tostring(sl.MutationKey) .. "|" .. tostring(sl.Shiny)
				if WB._fish[fname] ~= sig and info then
					local old = WB._fishFolder:FindFirstChild(fname); if old then old:Destroy() end
					buildCreature(WB._fishFolder, fname, info, sl.SizeKey, sl.MutationKey, sl.Shiny, cg.Center, 2.0)
					WB._fish[fname] = sig
				end
			end
		end
	end
	for s = 1, 6 do
		local sc = WB._showcase[s]; local item = prof.Showcase and prof.Showcase[s]; local sname = "ShowFish_" .. s
		if sc then
			if item and ItemsConfig.Items[item.ItemId] then
				local info = ItemsConfig.Items[item.ItemId]
				local sz = ItemsConfig.Sizes[item.SizeKey or "Normal"] or ItemsConfig.Sizes.Normal
				local mut = ItemsConfig.Mutations[item.MutationKey or "None"] or ItemsConfig.Mutations.None
				sc.Label.Text = string.format("%s (%s)", info.Name, sz.Label); sc.Label.TextColor3 = mut.Color
				local sig = tostring(item.ItemId) .. "|" .. tostring(item.SizeKey) .. "|" .. tostring(item.MutationKey) .. "|" .. tostring(item.Shiny)
				if WB._fish[sname] ~= sig then
					local old = WB._fishFolder:FindFirstChild(sname); if old then old:Destroy() end
					buildCreature(WB._fishFolder, sname, info, item.SizeKey, item.MutationKey, item.Shiny, sc.Center, 0.7)
					WB._fish[sname] = sig
				end
			else
				sc.Label.Text = if s <= (tierCfg.ShowcaseSlots or 1) then "Pamer Kosong" else "Terkunci"; sc.Label.TextColor3 = Color3.fromRGB(200, 200, 200)
				local old = WB._fishFolder:FindFirstChild(sname); if old then old:Destroy() end; WB._fish[sname] = nil
			end
		end
	end
end
return WB
