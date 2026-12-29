local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local plr = Players.LocalPlayer
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared:WaitForChild("ItemsConfig"))
local ShopsConfig = require(Shared:WaitForChild("ShopsConfig"))
local ThemeConfig = require(Shared:WaitForChild("ThemeConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Utils = require(Shared:WaitForChild("Utils"))
local C = ThemeConfig.Colors
local st = { Coins = 180, TotalHarvested = 0, FarmTier = 1, EquippedTool = "BambooRod", EquippedBoat = "WoodenSampan", OwnedGear = { BambooRod = true, WoodenSampan = true }, SeedInventory = {}, Plots = {}, Showcase = {}, Collection = {}, DailyStreak = 0, LastDailyClaim = 0, QuestProgress = {}, Stock = {}, NextRestockAt = os.time() + 180, TimePhase = "Sunset", Weather = "Clear", RodGreenBonus = 0 }
local curZone = "Reef"; local activeTab = ""; local miniMode = nil; local miniPos = 0; local miniDir = 1; local miniActive = false
local function fire(n, ...) local ev = Remotes.Get(n); if ev then ev:FireServer(...) end end
local function corner(p, r) local u = Instance.new("UICorner"); u.CornerRadius = UDim.new(0, r or 10); u.Parent = p; return u end
local function stroke(p, col, th) local u = Instance.new("UIStroke"); u.Color = col or C.SunsetAccent; u.Thickness = th or 1.5; u.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; u.Parent = p; return u end
local gui = Instance.new("ScreenGui"); gui.Name = "KerambaSenjaUI"; gui.ResetOnSpawn = false; gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; gui.Parent = plr:WaitForChild("PlayerGui")
local top = Instance.new("Frame"); top.Size = UDim2.fromScale(0.96, 0.08); top.Position = UDim2.fromScale(0.02, 0.015); top.BackgroundColor3 = C.TimberDark; top.BackgroundTransparency = 0.08; top.Parent = gui; corner(top, 12); stroke(top, C.SunsetAccent, 1.5)
local topCoin = Instance.new("TextLabel"); topCoin.Size = UDim2.fromScale(0.26, 0.84); topCoin.Position = UDim2.fromScale(0.02, 0.08); topCoin.BackgroundTransparency = 1; topCoin.Font = Enum.Font.GothamBlack; topCoin.TextScaled = true; topCoin.TextColor3 = C.GoldCoin; topCoin.TextXAlignment = Enum.TextXAlignment.Left; topCoin.Text = "Koin: 180"; topCoin.Parent = top
local topInfo = Instance.new("TextLabel"); topInfo.Size = UDim2.fromScale(0.68, 0.82); topInfo.Position = UDim2.fromScale(0.3, 0.09); topInfo.BackgroundTransparency = 1; topInfo.Font = Enum.Font.GothamBold; topInfo.TextScaled = true; topInfo.TextColor3 = C.TextLight; topInfo.TextXAlignment = Enum.TextXAlignment.Right; topInfo.Text = "Senja | Cerah | Restock 03:00"; topInfo.Parent = top
local toast = Instance.new("TextLabel"); toast.Size = UDim2.fromScale(0.46, 0.06); toast.Position = UDim2.fromScale(0.27, 0.105); toast.BackgroundColor3 = C.SunsetAccent; toast.TextColor3 = C.TextDark; toast.Font = Enum.Font.GothamBold; toast.TextScaled = true; toast.Visible = false; toast.ZIndex = 20; toast.Parent = gui; corner(toast, 10); stroke(toast, C.TimberDark, 1.5)
local quick = Instance.new("Frame"); quick.Size = UDim2.fromScale(0.145, 0.34); quick.Position = UDim2.fromScale(0.835, 0.28); quick.BackgroundTransparency = 1; quick.Parent = gui
local ql = Instance.new("UIListLayout"); ql.Padding = UDim.new(0.03, 0); ql.Parent = quick
local function mkQuick(txt, col, fn)
	local b = Instance.new("TextButton"); b.Size = UDim2.fromScale(1, 0.22); b.BackgroundColor3 = col; b.TextColor3 = C.TextLight; b.Font = Enum.Font.GothamBold; b.TextScaled = true; b.Text = txt; b.Parent = quick; corner(b, 10); stroke(b, C.TimberDark, 1.5); b.MouseButton1Click:Connect(fn)
end
local panel = Instance.new("Frame"); panel.Size = UDim2.fromScale(0.56, 0.68); panel.Position = UDim2.fromScale(0.02, 0.12); panel.BackgroundColor3 = C.SandCream; panel.Visible = false; panel.Parent = gui; corner(panel, 14); stroke(panel, C.TimberDark, 2)
local pHdr = Instance.new("TextLabel"); pHdr.Size = UDim2.fromScale(0.82, 0.09); pHdr.Position = UDim2.fromScale(0.03, 0.015); pHdr.BackgroundTransparency = 1; pHdr.Font = Enum.Font.GothamBlack; pHdr.TextScaled = true; pHdr.TextColor3 = C.TextDark; pHdr.TextXAlignment = Enum.TextXAlignment.Left; pHdr.Parent = panel
local pClose = Instance.new("TextButton"); pClose.Size = UDim2.fromScale(0.1, 0.08); pClose.Position = UDim2.fromScale(0.87, 0.02); pClose.BackgroundColor3 = C.RedWarn; pClose.TextColor3 = C.TextLight; pClose.Font = Enum.Font.GothamBlack; pClose.TextScaled = true; pClose.Text = "X"; pClose.Parent = panel; corner(pClose, 8)
pClose.MouseButton1Click:Connect(function() panel.Visible = false; activeTab = "" end)
local scroll = Instance.new("ScrollingFrame"); scroll.Size = UDim2.fromScale(0.95, 0.85); scroll.Position = UDim2.fromScale(0.025, 0.12); scroll.BackgroundTransparency = 1; scroll.BorderSizePixel = 0; scroll.ScrollBarThickness = 6; scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y; scroll.CanvasSize = UDim2.new(0, 0, 0, 0); scroll.Parent = panel
local slLayout = Instance.new("UIListLayout"); slLayout.Padding = UDim.new(0, 8); slLayout.SortOrder = Enum.SortOrder.LayoutOrder; slLayout.Parent = scroll
local slPad = Instance.new("UIPadding"); slPad.PaddingBottom = UDim.new(0, 12); slPad.PaddingRight = UDim.new(0, 6); slPad.Parent = scroll
local mini = Instance.new("Frame"); mini.Size = UDim2.fromScale(0.46, 0.24); mini.Position = UDim2.fromScale(0.27, 0.56); mini.BackgroundColor3 = C.TimberDark; mini.Visible = false; mini.ZIndex = 15; mini.Parent = gui; corner(mini, 14); stroke(mini, C.GoldCoin, 2)
local mTitle = Instance.new("TextLabel"); mTitle.Size = UDim2.fromScale(0.92, 0.22); mTitle.Position = UDim2.fromScale(0.04, 0.05); mTitle.BackgroundTransparency = 1; mTitle.Font = Enum.Font.GothamBlack; mTitle.TextScaled = true; mTitle.TextColor3 = C.GoldCoin; mTitle.Text = "MINIGAME"; mTitle.ZIndex = 16; mTitle.Parent = mini
local track = Instance.new("Frame"); track.Size = UDim2.fromScale(0.88, 0.24); track.Position = UDim2.fromScale(0.06, 0.34); track.BackgroundColor3 = C.TimberMid; track.ZIndex = 16; track.Parent = mini; corner(track, 8)
local yZone = Instance.new("Frame"); yZone.BackgroundColor3 = C.SunsetAccent; yZone.ZIndex = 17; yZone.Parent = track; corner(yZone, 6)
local gZone = Instance.new("Frame"); gZone.BackgroundColor3 = C.GreenGood; gZone.ZIndex = 18; gZone.Parent = track; corner(gZone, 6)
local needle = Instance.new("Frame"); needle.Size = UDim2.fromScale(0.03, 1.25); needle.Position = UDim2.fromScale(0, -0.125); needle.BackgroundColor3 = C.TextLight; needle.ZIndex = 19; needle.Parent = track; corner(needle, 4)
local mBtn = Instance.new("TextButton"); mBtn.Size = UDim2.fromScale(0.56, 0.28); mBtn.Position = UDim2.fromScale(0.22, 0.66); mBtn.BackgroundColor3 = C.GreenGood; mBtn.TextColor3 = C.TextDark; mBtn.Font = Enum.Font.GothamBlack; mBtn.TextScaled = true; mBtn.Text = "TEKAN! (SPACE)"; mBtn.ZIndex = 16; mBtn.Parent = mini; corner(mBtn, 10)
local function startMini(mode)
	miniMode = mode; miniActive = true; miniPos = 0; miniDir = 1; mini.Visible = true
	mTitle.Text = if mode == "Feed" then "PAKAN IKAN - Hentikan di Zona Hijau!" else "MANCING LIAR (" .. curZone .. ")"
	local gW = math.clamp(0.14 + (st.RodGreenBonus or 0) * 0.38, 0.14, 0.32)
	local yW = math.clamp(gW + 0.24, 0.36, 0.62)
	local center = 0.5
	yZone.Size = UDim2.fromScale(yW, 1); yZone.Position = UDim2.fromScale(center - yW / 2, 0)
	gZone.Size = UDim2.fromScale(gW, 1); gZone.Position = UDim2.fromScale(center - gW / 2, 0)
end
local function finishMini()
	if not miniActive then return end; miniActive = false
	local dist = math.abs(miniPos - 0.5)
	local gHalf = gZone.Size.X.Scale / 2; local yHalf = yZone.Size.X.Scale / 2
	local acc = if dist <= gHalf then 0.96 elseif dist <= yHalf then 0.78 else 0.25
	mTitle.Text = if acc >= 0.9 then "SEMPURNA!" elseif acc >= 0.72 then "BAGUS!" else "BIASA"
	if miniMode == "Feed" then fire("FeedFish", acc) else fire("CatchWildSeed", curZone, acc) end
	task.delay(0.45, function() if not miniActive then mini.Visible = false end end)
end
mBtn.MouseButton1Click:Connect(finishMini)
UserInputService.InputBegan:Connect(function(inp, gpe) if not gpe and inp.KeyCode == Enum.KeyCode.Space and miniActive then finishMini() end end)
local function clearScroll() for _, ch in ipairs(scroll:GetChildren()) do if ch:IsA("GuiObject") then ch:Destroy() end end end
local function mkRow(order, title, sub, btnText, btnCol, fn, extraTxt, extraCol, extraFn)
	local r = Instance.new("Frame"); r.Size = UDim2.new(1, -4, 0, 56); r.LayoutOrder = order; r.BackgroundColor3 = C.TimberMid; r.Parent = scroll; corner(r, 10)
	local l1 = Instance.new("TextLabel"); l1.Size = UDim2.fromScale(if extraFn then 0.48 else 0.65, 0.52); l1.Position = UDim2.fromScale(0.03, 0.08); l1.BackgroundTransparency = 1; l1.Font = Enum.Font.GothamBold; l1.TextScaled = true; l1.TextColor3 = C.TextLight; l1.TextXAlignment = Enum.TextXAlignment.Left; l1.Text = title; l1.Parent = r
	local l2 = Instance.new("TextLabel"); l2.Size = UDim2.fromScale(if extraFn then 0.48 else 0.65, 0.34); l2.Position = UDim2.fromScale(0.03, 0.58); l2.BackgroundTransparency = 1; l2.Font = Enum.Font.GothamMedium; l2.TextScaled = true; l2.TextColor3 = Color3.fromRGB(228, 212, 185); l2.TextXAlignment = Enum.TextXAlignment.Left; l2.Text = sub; l2.Parent = r
	if extraFn then local eb = Instance.new("TextButton"); eb.Size = UDim2.fromScale(0.2, 0.7); eb.Position = UDim2.fromScale(0.53, 0.15); eb.BackgroundColor3 = extraCol or C.CalmSea; eb.TextColor3 = C.TextLight; eb.Font = Enum.Font.GothamBold; eb.TextScaled = true; eb.Text = extraTxt; eb.Parent = r; corner(eb, 8); eb.MouseButton1Click:Connect(extraFn) end
	local b = Instance.new("TextButton"); b.Size = UDim2.fromScale(0.23, 0.7); b.Position = UDim2.fromScale(0.75, 0.15); b.BackgroundColor3 = btnCol or C.SunsetAccent; b.TextColor3 = C.TextDark; b.Font = Enum.Font.GothamBlack; b.TextScaled = true; b.Text = btnText; b.Parent = r; corner(b, 8); b.MouseButton1Click:Connect(fn)
end
local function renderTab(name)
	if name == "" then panel.Visible = false; activeTab = ""; return end
	activeTab = name; panel.Visible = true; clearScroll(); local ord = 1
	if name == "Seed" then
		pHdr.Text = "TOKO BIBIT SENJA"
		for _, id in ipairs(ShopsConfig.SeedShop.Items) do
			local info = ItemsConfig.Items[id]; local q = st.Stock[id] or 0
			if info then mkRow(ord, info.Name .. " (T" .. info.Tier .. ")", "Stok: " .. q .. " | Jual: " .. Utils.FormatCoins(info.SellPrice), if q > 0 then Utils.FormatCoins(info.BuyPrice) else "Habis", if q > 0 then C.GreenGood else Color3.fromRGB(120, 120, 120), function() fire("BuySeed", id) end); ord += 1 end
		end
	elseif name == "Gear" then
		pHdr.Text = "ALAT & KAPAL BAHARI"
		for _, x in ipairs(ShopsConfig.GearAndBoatShop.Tools) do local own = st.OwnedGear and st.OwnedGear[x.Id]; local eq = st.EquippedTool == x.Id; mkRow(ord, x.Name, "Zona +" .. math.floor(x.GreenZoneBonus * 100) .. "% | Mutasi +" .. math.floor(x.MutBonus * 100) .. "%", if eq then "Aktif" elseif own then "Pakai" else Utils.FormatCoins(x.Price), if eq then C.GoldCoin elseif own then C.CalmSea else C.SunsetAccent, function() fire("BuyGearOrBoat", "Tool", x.Id) end); ord += 1 end
		for _, x in ipairs(ShopsConfig.GearAndBoatShop.Boats) do local own = st.OwnedGear and st.OwnedGear[x.Id]; local eq = st.EquippedBoat == x.Id; mkRow(ord, x.Name, "Akses: " .. x.MaxZone .. " | Cepat x" .. x.SpeedMultiplier, if eq then "Aktif" elseif own then "Pakai" else Utils.FormatCoins(x.Price), if eq then C.GoldCoin elseif own then C.CalmSea else C.SunsetAccent, function() fire("BuyGearOrBoat", "Boat", x.Id) end); ord += 1 end
	elseif name == "Farm" then
		pHdr.Text = "TAMBAK, BIBIT & MISI"
		local nxt = ShopsConfig.FarmUpgradeShop.Tiers[(st.FarmTier or 1) + 1]
		if nxt then mkRow(ord, "Upgrade: " .. nxt.Name, nxt.Slots .. " Slot | Offline +" .. math.floor(nxt.OfflineSpeedBonus * 100) .. "%", Utils.FormatCoins(nxt.Price), C.GoldCoin, function() fire("BuyFarmUpgrade") end); ord += 1 end
		mkRow(ord, "Hadiah Harian (Hari " .. ((st.DailyStreak % 5) + 1) .. ")", "Koin & bibit gratis setiap 20 jam", "Klaim", C.SunsetAccent, function() fire("ClaimDaily") end); ord += 1
		for _, q in ipairs(ShopsConfig.Quests) do local pr = st.QuestProgress[q.Id] or 0; mkRow(ord, q.Label, "Progres " .. pr .. "/" .. q.Goal .. " | +" .. q.RewardCoins .. " koin", if pr >= q.Goal then "Klaim" else "Jalan", if pr >= q.Goal then C.GreenGood else C.CalmSea, function() fire("ClaimQuest", q.Id) end); ord += 1 end
		for _, id in ipairs(ItemsConfig.Order) do local cnt = st.SeedInventory[id] or 0; if cnt > 0 then mkRow(ord, "Bibit " .. ItemsConfig.Items[id].Name, "Jumlah di tas: x" .. cnt, "Tebar", C.GreenGood, function() fire("PlantSeed", id) end); ord += 1 end end
	elseif name == "Plot" then
		pHdr.Text = "KELOLA KERAMBA (" .. #st.Plots .. " Aktif)"
		if #st.Plots == 0 then mkRow(ord, "Keramba kosong", "Buka tab Tambak lalu tekan Tebar bibit", "Tambak", C.SunsetAccent, function() renderTab("Farm") end) end
		for _, sl in ipairs(st.Plots) do
			local info = ItemsConfig.Items[sl.ItemId]; local sz = ItemsConfig.Sizes[sl.SizeKey] or ItemsConfig.Sizes.Normal; local mut = ItemsConfig.Mutations[sl.MutationKey] or ItemsConfig.Mutations.None
			local tag = (if sl.Favorite then "[KUNCI] " else "") .. (if sl.Shiny then "[SHINY] " else "")
			local title = tag .. "S" .. sl.SlotId .. " " .. (info and info.Name or sl.ItemId) .. " (" .. sz.Label .. ")"
			local sub = if sl.Ready then mut.Label .. " | Nilai: " .. Utils.FormatCoins(ItemsConfig.GetSellValue(sl.ItemId, sl.SizeKey, sl.MutationKey, sl.Shiny)) else mut.Label .. " | " .. math.floor((sl.Pct or 0) * 100) .. "% (" .. Utils.FormatTimer(sl.RemainingSeconds or 0) .. ")"
			if sl.Ready then mkRow(ord, title, sub, if sl.Favorite then "Kunci" else "Jual", if sl.Favorite then C.GoldCoin else C.GreenGood, function() if sl.Favorite then fire("ToggleFavorite", sl.SlotId) else fire("HarvestFish", sl.SlotId, "Sell") end end, "Pamer", C.PurpleRare, function() fire("HarvestFish", sl.SlotId, "Showcase") end); ord += 1; mkRow(ord, "Appraisal Slot " .. sl.SlotId, "Acak ulang ukuran/mutasi (" .. Utils.FormatCoins(ItemsConfig.GetAppraiseCost(sl.ItemId)) .. ")", "Acak", C.PurpleRare, function() fire("AppraiseFish", sl.SlotId) end, if sl.Favorite then "Buka" else "Favorit", C.GoldCoin, function() fire("ToggleFavorite", sl.SlotId) end); ord += 1
			else mkRow(ord, title, sub, if sl.Favorite then "Buka" else "Favorit", C.GoldCoin, function() fire("ToggleFavorite", sl.SlotId) end); ord += 1 end
		end
	elseif name == "Dex" then
		local got = 0; for _, id in ipairs(ItemsConfig.Order) do if st.Collection[id] then got += 1 end end
		pHdr.Text = "KOLEKSI (" .. got .. "/" .. #ItemsConfig.Order .. ")"
		for _, id in ipairs(ItemsConfig.Order) do local info = ItemsConfig.Items[id]; local has = st.Collection[id]; mkRow(ord, if has then info.Name else "??? (Belum didapat)", "Tier " .. info.Tier .. " | Zona: " .. info.WildZone, if has then "Ditemukan" else "Belum", if has then C.GreenGood else Color3.fromRGB(120, 120, 120), function() end); ord += 1 end
	elseif name == "Show" then
		pHdr.Text = "KERAMBA PAMER TROFI"
		if #st.Showcase == 0 then mkRow(ord, "Belum ada ikan trofi", "Panen ikan lalu pilih Pamer di tab Keramba", "Keramba", C.PurpleRare, function() renderTab("Plot") end) end
		for idx, it in ipairs(st.Showcase) do local info = ItemsConfig.Items[it.ItemId]; local sz = ItemsConfig.Sizes[it.SizeKey] or ItemsConfig.Sizes.Normal; local mut = ItemsConfig.Mutations[it.MutationKey] or ItemsConfig.Mutations.None; mkRow(ord, (info and info.Name or it.ItemId) .. " (" .. sz.Label .. ")", mut.Label .. " | " .. Utils.FormatCoins(ItemsConfig.GetSellValue(it.ItemId, it.SizeKey, it.MutationKey, it.Shiny)), "Jual", C.SunsetAccent, function() fire("RemoveShowcase", idx) end); ord += 1 end
	elseif name == "Zones" then
		pHdr.Text = "LOKASI MANCING & TELEPORT"
		for _, zk in ipairs({ "Dock", "Reef", "MidSea", "DeepWhirlpool" }) do local z = ShopsConfig.Zones[zk]; mkRow(ord, z.Label, "Minimal Rank Kapal: " .. z.BoatRank, "Ke Sana", C.CalmSea, function() if zk ~= "Dock" then curZone = zk end; fire("TeleportZone", zk); renderTab("") end); ord += 1 end
	end
end
local function toggleTab(k) if activeTab == k and panel.Visible then renderTab("") else renderTab(k) end end
mkQuick("Pakan!", C.GreenGood, function() startMini("Feed") end)
mkQuick("Mancing!", C.CalmSea, function() startMini("Fish") end)
mkQuick("Panen All", C.GoldCoin, function() fire("HarvestAll") end)
mkQuick("Lokasi", C.PurpleRare, function() toggleTab("Zones") end)
local bar = Instance.new("Frame"); bar.Size = UDim2.fromScale(0.96, 0.08); bar.Position = UDim2.fromScale(0.02, 0.905); bar.BackgroundColor3 = C.TimberDark; bar.Parent = gui; corner(bar, 12); stroke(bar, C.SunsetAccent, 1.5)
local tabs = { { "Bibit", "Seed" }, { "Alat & Kapal", "Gear" }, { "Tambak", "Farm" }, { "Keramba", "Plot" }, { "Koleksi", "Dex" }, { "Pamer", "Show" } }
for i, t in ipairs(tabs) do
	local b = Instance.new("TextButton"); b.Size = UDim2.fromScale(0.155, 0.74); b.Position = UDim2.fromScale(0.01 + (i - 1) * 0.165, 0.13); b.BackgroundColor3 = C.CalmSea; b.TextColor3 = C.TextLight; b.Font = Enum.Font.GothamBold; b.TextScaled = true; b.Text = t[1]; b.Parent = bar; corner(b, 8); b.MouseButton1Click:Connect(function() toggleTab(t[2]) end)
end
local rState = Remotes.Get("StateChanged"); if rState then rState.OnClientEvent:Connect(function(ns) local prevPlots = #st.Plots; for k, v in pairs(ns) do st[k] = v end; if panel.Visible and activeTab ~= "" and (activeTab ~= "Plot" or prevPlots ~= #st.Plots) then renderTab(activeTab) end end) end
local rToast = Remotes.Get("ToastNotify"); if rToast then rToast.OnClientEvent:Connect(function(m) if type(m) == "string" then toast.Text = m; toast.Visible = true; local tag = m; task.delay(2.4, function() if toast.Text == tag then toast.Visible = false end end) end end) end
local rOpen = Remotes.Get("OpenShopPanel"); if rOpen then rOpen.OnClientEvent:Connect(function(tabKey) if type(tabKey) == "string" then renderTab(tabKey) end end) end
local rainPart = Instance.new("Part"); rainPart.Name = "LocalRain"; rainPart.Size = Vector3.new(80, 1, 80); rainPart.Anchored = true; rainPart.CanCollide = false; rainPart.Transparency = 1; rainPart.Parent = workspace
local rainEm = Instance.new("ParticleEmitter"); rainEm.Enabled = false; rainEm.Rate = 180; rainEm.Lifetime = NumberRange.new(0.8, 1.1); rainEm.Speed = NumberRange.new(42, 55); rainEm.EmissionDirection = Enum.NormalId.Bottom; rainEm.Size = NumberSequence.new(0.18); rainEm.Color = ColorSequence.new(Color3.fromRGB(190, 225, 255)); rainEm.Transparency = NumberSequence.new(0.35); rainEm.Parent = rainPart
RunService.RenderStepped:Connect(function(dt)
	if miniActive then local spd = if miniMode == "Fish" then 1.25 else 1.05; miniPos += miniDir * dt * spd; if miniPos >= 1 then miniPos = 1; miniDir = -1 elseif miniPos <= 0 then miniPos = 0; miniDir = 1 end; needle.Position = UDim2.fromScale(miniPos - 0.015, -0.125) end
	local t = os.clock(); local w = workspace:FindFirstChild("KerambaSenjaWorld")
	if w then
		local fv = w:FindFirstChild("FishVisuals")
		if fv then for _, m in ipairs(fv:GetChildren()) do if m:IsA("Model") and m.PrimaryPart then local cx = m:GetAttribute("CX") or 0; local cy = m:GetAttribute("CY") or 0; local cz = m:GetAttribute("CZ") or 0; local rad = m:GetAttribute("Radius") or 1.5; local spd = m:GetAttribute("Speed") or 1; local ph = m:GetAttribute("Phase") or 0; local ang = t * spd + ph; local px = cx + math.cos(ang) * rad; local pz = cz + math.sin(ang) * rad; local py = cy + math.sin(ang * 2) * 0.25; local nx = cx + math.cos(ang + 0.08) * rad; local nz = cz + math.sin(ang + 0.08) * rad; m:PivotTo(CFrame.lookAt(Vector3.new(px, py, pz), Vector3.new(nx, py, nz))) end end end
		local sz = w:FindFirstChild("SeaZones")
		if sz then local bc = sz:FindFirstChild("MidBeacon"); if bc then bc.Transparency = if math.sin(t * 4) > 0 then 0 else 0.75 end; local wr = sz:FindFirstChild("WhirlRing"); if wr then wr.CFrame = CFrame.new(105, 0.3, 192) * CFrame.Angles(0, t * 1.4, math.rad(90)) end end
	end
	local cam = workspace.CurrentCamera; if cam then rainPart.CFrame = CFrame.new(cam.CFrame.Position + Vector3.new(0, 26, 0)) end
	rainEm.Enabled = (st.Weather == "Drizzle" or st.Weather == "Storm")
end)
task.spawn(function()
	while true do
		task.wait(0.35)
		local ph = ThemeConfig.TimePhases[st.TimePhase] or ThemeConfig.TimePhases.Sunset
		local wt = ThemeConfig.Weathers[st.Weather] or ThemeConfig.Weathers.Clear
		topCoin.Text = "Koin: " .. Utils.FormatCoins(st.Coins or 0) .. " | T" .. (st.FarmTier or 1)
		topInfo.Text = string.format("%s | %s (x%.1f) | Restock: %s", ph.Label, wt.Label, wt.GrowthMult, Utils.FormatTimer((st.NextRestockAt or os.time()) - os.time()))
		if panel.Visible and activeTab == "Plot" then renderTab("Plot") end
	end
end)
