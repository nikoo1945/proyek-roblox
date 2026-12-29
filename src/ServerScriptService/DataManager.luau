local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared:WaitForChild("ItemsConfig"))
local ShopsConfig = require(Shared:WaitForChild("ShopsConfig"))
local Utils = require(Shared:WaitForChild("Utils"))
local DataManager = { _profiles = {}, _loaded = {}, _sessionOnly = {}, _store = nil }
local dsOk, ds = pcall(function() return DataStoreService:GetDataStore("KerambaSenja_v2") end)
if dsOk and ds then DataManager._store = ds else warn("[KerambaSenja] DataStore fallback ke memori sementara.") end
local function freshProfile()
	return { Version = 2, Coins = 180, TotalHarvested = 0, LastSeen = os.time(), FarmTier = 1, EquippedTool = "BambooRod", EquippedBoat = "WoodenSampan", OwnedGear = { BambooRod = true, WoodenSampan = true }, SeedInventory = { Bandeng = 2, KakapMerah = 1 }, Plots = {}, Showcase = {}, Collection = {}, DailyStreak = 0, LastDailyClaim = 0, QuestProgress = { plant = 0, feed = 0, harvest = 0 }, QuestClaimed = {} }
end
local function sanitize(p)
	local base = freshProfile()
	if type(p) ~= "table" then return base end
	for k, v in pairs(base) do if p[k] == nil or type(p[k]) ~= type(v) then p[k] = Utils.DeepCopy(v) end end
	p.OwnedGear.BambooRod = true; p.OwnedGear.WoodenSampan = true
	p.FarmTier = math.clamp(math.floor(p.FarmTier), 1, #ShopsConfig.FarmUpgradeShop.Tiers)
	p.Coins = math.max(0, math.floor(p.Coins))
	return p
end
function DataManager.Get(plr: Player) return DataManager._profiles[plr.UserId] end
function DataManager.GetProgress(slot, tierCfg, weatherMult: number?)
	local info = ItemsConfig.Items[slot.ItemId]; if not info then return 1, 0, true end
	local total = math.max(10, info.GrowSeconds)
	local mult = (1 + (tierCfg.OfflineSpeedBonus or 0)) * (weatherMult or 1)
	local elapsed = math.max(0, os.time() - (slot.PlantedAt or os.time())) * mult + (slot.BoostSeconds or 0)
	local remain = math.max(0, total - elapsed)
	return math.clamp(elapsed / total, 0, 1), remain, remain <= 0
end
function DataManager.SyncStats(plr: Player)
	local p = DataManager._profiles[plr.UserId]; if not p then return end
	local ls = plr:FindFirstChild("leaderstats")
	if not ls then ls = Instance.new("Folder"); ls.Name = "leaderstats"; ls.Parent = plr end
	local c = ls:FindFirstChild("Koin") or Instance.new("IntValue"); c.Name = "Koin"; c.Value = math.floor(p.Coins); c.Parent = ls
	local h = ls:FindFirstChild("Panen") or Instance.new("IntValue"); h.Name = "Panen"; h.Value = math.floor(p.TotalHarvested); h.Parent = ls
end
function DataManager.SaveNow(plr: Player)
	local uid = plr.UserId; local p = DataManager._profiles[uid]
	if not p or not DataManager._loaded[uid] or DataManager._sessionOnly[uid] or not DataManager._store then return end
	p.LastSeen = os.time()
	local snap = Utils.DeepCopy(p)
	local key = "Player_" .. tostring(uid)
	for attempt = 1, 3 do
		local ok, err = pcall(function() DataManager._store:UpdateAsync(key, function() return snap end) end)
		if ok then return end
		warn("[KerambaSenja] Save retry", attempt, err); task.wait(0.8 * attempt)
	end
end
function DataManager.LoadPlayer(plr: Player)
	local uid = plr.UserId; local key = "Player_" .. tostring(uid)
	local loadedData, okLoad = nil, false
	if DataManager._store then
		for attempt = 1, 3 do
			local ok, res = pcall(function() return DataManager._store:GetAsync(key) end)
			if ok then loadedData = res; okLoad = true; break end
			local msg = tostring(res)
			if RunService:IsStudio() or string.find(msg, "API") or string.find(msg, "403") or string.find(msg, "Studio") then
				DataManager._sessionOnly[uid] = true; okLoad = true; break
			end
			task.wait(0.6 * attempt)
		end
	else
		DataManager._sessionOnly[uid] = true; okLoad = true
	end
	DataManager._profiles[uid] = sanitize(loadedData)
	DataManager._loaded[uid] = okLoad
	DataManager.SyncStats(plr)
end
function DataManager.Init(onReadyFn)
	local function onJoin(plr: Player)
		DataManager.LoadPlayer(plr)
		if onReadyFn and plr.Parent == Players then onReadyFn(plr) end
	end
	for _, plr in ipairs(Players:GetPlayers()) do task.spawn(onJoin, plr) end
	Players.PlayerAdded:Connect(onJoin)
	Players.PlayerRemoving:Connect(function(plr: Player)
		DataManager.SaveNow(plr)
		local uid = plr.UserId; DataManager._profiles[uid] = nil; DataManager._loaded[uid] = nil; DataManager._sessionOnly[uid] = nil
	end)
	game:BindToClose(function()
		local list = Players:GetPlayers(); local left = #list; if left == 0 then return end
		for _, plr in ipairs(list) do task.spawn(function() DataManager.SaveNow(plr); left -= 1 end) end
		local t0 = os.clock(); while left > 0 and os.clock() - t0 < 22 do task.wait(0.1) end
	end)
	task.spawn(function()
		while true do task.wait(90); for _, plr in ipairs(Players:GetPlayers()) do DataManager.SaveNow(plr) end end
	end)
end
return DataManager
