local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared:WaitForChild("ItemsConfig"))
local ShopsConfig = require(Shared:WaitForChild("ShopsConfig"))
local ThemeConfig = require(Shared:WaitForChild("ThemeConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Utils = require(Shared:WaitForChild("Utils"))
local S = { _rng = Random.new(), _stock = {}, _nextRestock = os.time() + 180, _phase = "Sunset", _weather = "Clear", _dm = nil, _farm = nil, _wb = nil, _cd = {} }
local PHASES = { "Morning", "Day", "Sunset", "Night" }
local WEATHERS = { "Clear", "Drizzle", "Storm", "Aurora" }
local function toast(plr: Player, msg: string) local ev = Remotes.Get("ToastNotify"); if ev then ev:FireClient(plr, msg) end end
local function okCd(plr: Player, key: string, sec: number): boolean
	local k = tostring(plr.UserId) .. "_" .. key; local now = os.clock()
	if (S._cd[k] or 0) > now then return false end; S._cd[k] = now + sec; return true
end
local function rodStats(prof)
	for _, t in ipairs(ShopsConfig.GearAndBoatShop.Tools) do if t.Id == prof.EquippedTool then return t.GreenZoneBonus or 0, t.MutBonus or 0 end end
	return 0, 0
end
function S.RollStock()
	table.clear(S._stock); local rare = nil
	for _, id in ipairs(ShopsConfig.SeedShop.Items) do
		local info = ItemsConfig.Items[id]; local c = info and info.RestockChance or 0
		local qty = if c >= 1 or S._rng:NextNumber() <= c then S._rng:NextInteger(2, 6) else 0
		S._stock[id] = qty; if qty > 0 and info.Tier >= 3 then rare = info.Name end
	end
	S._nextRestock = os.time() + ShopsConfig.SeedShop.RestockIntervalSeconds
	for _, p in ipairs(Players:GetPlayers()) do toast(p, if rare then "Restock! Langka: " .. rare else "Toko Bibit di-restock!") end
end
function S.ApplyEnv()
	local p = ThemeConfig.TimePhases[S._phase] or ThemeConfig.TimePhases.Sunset
	local ti = TweenInfo.new(8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
	TweenService:Create(Lighting, ti, { ClockTime = p.ClockTime, Brightness = p.Brightness, Ambient = p.Ambient, OutdoorAmbient = p.Outdoor }):Play()
	local atmo = Lighting:FindFirstChild("KSAtmosphere"); if atmo then TweenService:Create(atmo, ti, { Color = p.Atmo, Decay = p.Decay, Density = p.Density }):Play() end
	local cl = workspace.Terrain:FindFirstChild("KSClouds"); if cl then TweenService:Create(cl, ti, { Color = p.Cloud }):Play() end
	TweenService:Create(workspace.Terrain, ti, { WaterColor = p.Water }):Play()
end
function S.BuildPayload(plr: Player)
	local prof = S._dm.Get(plr); if not prof then return nil end
	local wCfg = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear
	local tCfg = S._farm.GetTierCfg(prof.FarmTier)
	local plotsOut = {}
	for _, sl in ipairs(prof.Plots) do
		local pct, rem, ready = S._dm.GetProgress(sl, tCfg, wCfg.GrowthMult)
		table.insert(plotsOut, { SlotId = sl.SlotId, ItemId = sl.ItemId, SizeKey = sl.SizeKey, MutationKey = sl.MutationKey, Shiny = sl.Shiny, Favorite = sl.Favorite, Pct = pct, RemainingSeconds = rem, Ready = ready })
	end
	local gz, mb = rodStats(prof)
	return { Coins = prof.Coins, TotalHarvested = prof.TotalHarvested, FarmTier = prof.FarmTier, EquippedTool = prof.EquippedTool, EquippedBoat = prof.EquippedBoat, OwnedGear = prof.OwnedGear, SeedInventory = prof.SeedInventory, Plots = plotsOut, Showcase = prof.Showcase, Collection = prof.Collection, DailyStreak = prof.DailyStreak, LastDailyClaim = prof.LastDailyClaim, QuestProgress = prof.QuestProgress, QuestClaimed = prof.QuestClaimed, Stock = S._stock, NextRestockAt = S._nextRestock, TimePhase = S._phase, Weather = S._weather, RodGreenBonus = gz, RodMutBonus = mb }
end
function S.Push(plr: Player?)
	local ev = Remotes.Get("StateChanged"); if not ev then return end
	local wCfg = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear
	local targets = if plr then { plr } else Players:GetPlayers()
	local host = Players:GetPlayers()[1]
	for _, p in ipairs(targets) do
		local pl = S.BuildPayload(p); if pl then ev:FireClient(p, pl) end
	end
	if host and S._wb then local hp = S._dm.Get(host); if hp then S._wb.SyncPlots(hp, S._dm, wCfg.GrowthMult) end end
end
function S.Init(dm, farm, wb)
	S._dm = dm; S._farm = farm; S._wb = wb; S.RollStock(); S.ApplyEnv()
	local function conn(name, fn) local r = Remotes.Get(name); if r then r.OnServerEvent:Connect(fn) end end
	conn("BuySeed", function(plr, id) if not okCd(plr, "buy", 0.25) then return end; local prof = dm.Get(plr); local info = type(id) == "string" and ItemsConfig.Items[id]; if not prof or not info or info.BuyPrice <= 0 then return end; if (S._stock[id] or 0) <= 0 then toast(plr, "Stok habis!"); return end; if prof.Coins < info.BuyPrice then toast(plr, "Koin kurang!"); return end; prof.Coins -= info.BuyPrice; S._stock[id] -= 1; prof.SeedInventory[id] = (prof.SeedInventory[id] or 0) + 1; dm.SyncStats(plr); toast(plr, "Beli " .. info.Name); S.Push() end)
	conn("BuyGearOrBoat", function(plr, cat, id) if not okCd(plr, "gear", 0.25) then return end; local prof = dm.Get(plr); if not prof or type(cat) ~= "string" or type(id) ~= "string" then return end; local list = if cat == "Boat" then ShopsConfig.GearAndBoatShop.Boats else ShopsConfig.GearAndBoatShop.Tools; for _, x in ipairs(list) do if x.Id == id then if prof.OwnedGear[id] then if cat == "Boat" then prof.EquippedBoat = id else prof.EquippedTool = id end; toast(plr, "Pakai " .. x.Name); S.Push(plr); return end; if prof.Coins < x.Price then toast(plr, "Koin kurang!"); return end; prof.Coins -= x.Price; prof.OwnedGear[id] = true; if cat == "Boat" then prof.EquippedBoat = id else prof.EquippedTool = id end; dm.SyncStats(plr); toast(plr, "Beli " .. x.Name); S.Push(plr); return end end end)
	conn("BuyFarmUpgrade", function(plr) if not okCd(plr, "up", 0.4) then return end; local prof = dm.Get(plr); if not prof then return end; local nxt = ShopsConfig.FarmUpgradeShop.Tiers[(prof.FarmTier or 1) + 1]; if not nxt then toast(plr, "Sudah tier maksimal!"); return end; if prof.Coins < nxt.Price then toast(plr, "Koin kurang!"); return end; prof.Coins -= nxt.Price; prof.FarmTier += 1; dm.SyncStats(plr); toast(plr, "Upgrade " .. nxt.Name .. "!"); S.Push(plr) end)
	conn("PlantSeed", function(plr, id) if not okCd(plr, "plant", 0.25) then return end; farm.PlantSeed(dm, S, plr, id) end)
	conn("FeedFish", function(plr, acc) if not okCd(plr, "feed", 3.0) then toast(plr, "Tunggu sebentar..."); return end; local prof = dm.Get(plr); if not prof then return end; local _, mb = rodStats(prof); local w = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear; farm.FeedAll(dm, S, plr, acc, S._phase, S._weather, S._rng, mb, w.MutChance, w.GrowthMult) end)
	conn("HarvestFish", function(plr, slotId, mode) if not okCd(plr, "harv", 0.2) then return end; local w = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear; farm.Harvest(dm, S, plr, slotId, mode, S._rng, w.GrowthMult) end)
	conn("HarvestAll", function(plr) if not okCd(plr, "hall", 0.5) then return end; local w = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear; farm.HarvestAll(dm, S, plr, S._rng, w.GrowthMult) end)
	conn("ToggleFavorite", function(plr, slotId) if not okCd(plr, "fav", 0.2) then return end; farm.ToggleFavorite(dm, S, plr, slotId) end)
	conn("AppraiseFish", function(plr, slotId) if not okCd(plr, "appr", 0.5) then return end; local w = ThemeConfig.Weathers[S._weather] or ThemeConfig.Weathers.Clear; farm.AppraiseFish(dm, S, plr, slotId, S._phase, S._weather, S._rng, w.MutChance, w.GrowthMult) end)
	conn("RemoveShowcase", function(plr, sIdx) local prof = dm.Get(plr); if not prof or not Utils.IsNum(sIdx) then return end; local it = prof.Showcase[sIdx]; if not it then return end; table.remove(prof.Showcase, sIdx); local pay = ItemsConfig.GetSellValue(it.ItemId, it.SizeKey, it.MutationKey, it.Shiny); prof.Coins += pay; dm.SyncStats(plr); toast(plr, "Jual pamer +" .. Utils.FormatCoins(pay)); S.Push(plr) end)
	conn("ClaimDaily", function(plr) local prof = dm.Get(plr); if not prof then return end; local now = os.time(); if now - (prof.LastDailyClaim or 0) < 72000 then toast(plr, "Hadiah harian sudah diklaim."); return end; prof.DailyStreak = (prof.DailyStreak % #ShopsConfig.DailyRewards) + 1; prof.LastDailyClaim = now; local r = ShopsConfig.DailyRewards[prof.DailyStreak]; prof.Coins += r.Coins; prof.SeedInventory[r.SeedId] = (prof.SeedInventory[r.SeedId] or 0) + r.Count; dm.SyncStats(plr); toast(plr, "Hari " .. r.Day .. ": +" .. r.Coins .. " koin!"); S.Push(plr) end)
	conn("ClaimQuest", function(plr, qid) local prof = dm.Get(plr); if not prof or type(qid) ~= "string" then return end; for _, q in ipairs(ShopsConfig.Quests) do if q.Id == qid then local prog = prof.QuestProgress[qid] or 0; if prog >= q.Goal and not prof.QuestClaimed[qid] then prof.QuestProgress[qid] = 0; prof.Coins += q.RewardCoins; prof.SeedInventory[q.SeedId] = (prof.SeedInventory[q.SeedId] or 0) + 1; dm.SyncStats(plr); toast(plr, "Misi selesai! +" .. q.RewardCoins .. " koin"); S.Push(plr) else toast(plr, "Misi belum selesai."); end; return end end end)
	conn("CatchWildSeed", function(plr, zoneKey, accuracy) if not okCd(plr, "fish", 2.6) then toast(plr, "Joran masih ditarik..."); return end; local prof = dm.Get(plr); local z = type(zoneKey) == "string" and ShopsConfig.Zones[zoneKey]; if not prof or not z or not z.Pool then return end; if Utils.BoatRank(prof.EquippedBoat, ShopsConfig) < (z.BoatRank or 1) then toast(plr, "Upgrade kapal dulu untuk ke " .. z.Label .. "!"); return end; local acc = math.clamp(if Utils.IsNum(accuracy) then accuracy else 0.3, 0, 1); local id = Utils.PickWeighted(z.Pool, S._rng) or "Bandeng"; prof.SeedInventory[id] = (prof.SeedInventory[id] or 0) + 1; prof.Collection[id] = true; local bonus = if acc >= 0.9 then 80 elseif acc >= 0.72 then 35 else 0; prof.Coins += bonus; dm.SyncStats(plr); toast(plr, "Dapat bibit " .. (ItemsConfig.Items[id].Name) .. (if bonus > 0 then " (+" .. bonus .. " koin)" else "")); S.Push(plr) end)
	conn("TeleportZone", function(plr, zoneKey) local prof = dm.Get(plr); local z = type(zoneKey) == "string" and ShopsConfig.Zones[zoneKey]; if not prof or not z then return end; if Utils.BoatRank(prof.EquippedBoat, ShopsConfig) < (z.BoatRank or 1) then toast(plr, "Butuh kapal lebih tinggi untuk " .. z.Label); return end; local ch = plr.Character; local hrp = ch and ch:FindFirstChild("HumanoidRootPart"); if hrp then hrp.CFrame = CFrame.new(z.Pos); toast(plr, "Tiba di " .. z.Label) end end)
	task.spawn(function()
		local pi, wi = 3, 1; local tickN = 0
		while true do
			task.wait(1); tickN += 1
			if os.time() >= S._nextRestock then S.RollStock() end
			if tickN % 85 == 0 then pi = (pi % #PHASES) + 1; S._phase = PHASES[pi]; if tickN % 170 == 0 then wi = (wi % #WEATHERS) + 1; S._weather = WEATHERS[wi] end; S.ApplyEnv() end
			S.Push()
		end
	end)
end
return S
