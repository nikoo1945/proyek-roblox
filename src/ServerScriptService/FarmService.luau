local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Shared = ReplicatedStorage:WaitForChild("Shared")
local ItemsConfig = require(Shared:WaitForChild("ItemsConfig"))
local ShopsConfig = require(Shared:WaitForChild("ShopsConfig"))
local Remotes = require(Shared:WaitForChild("Remotes"))
local Utils = require(Shared:WaitForChild("Utils"))
local FarmService = {}
local function toast(plr: Player, msg: string) local ev = Remotes.Get("ToastNotify"); if ev then ev:FireClient(plr, msg) end end
local function bumpQuest(prof, qid: string, amt: number)
	prof.QuestProgress[qid] = (prof.QuestProgress[qid] or 0) + amt
end
function FarmService.GetTierCfg(tier: number?)
	local ts = ShopsConfig.FarmUpgradeShop.Tiers
	return ts[math.clamp(tier or 1, 1, #ts)] or ts[1]
end
function FarmService.PickSize(rng: Random, boost: number)
	local e = {}
	for k, sz in pairs(ItemsConfig.Sizes) do
		local w = sz.Weight; if k == "Large" or k == "Giant" or k == "Titan" then w *= (1 + boost) end
		table.insert(e, { Weight = w, Value = k })
	end
	return Utils.PickWeighted(e, rng) or "Normal"
end
function FarmService.PickMutation(rng: Random, phase: string, weather: string, baseChance: number)
	if rng:NextNumber() > baseChance then return "None" end
	if weather == "Aurora" then return if rng:NextNumber() < 0.35 then "Abyssal" else "Aurora" end
	if weather == "Storm" then return "Storm" end
	if phase == "Night" then return "Neon" end
	if phase == "Sunset" then return "SunsetGold" end
	return if rng:NextNumber() < 0.45 then "SunsetGold" else "Neon"
end
function FarmService.FindFreeSlot(prof): number?
	local used = {}; for _, sl in ipairs(prof.Plots) do if sl.SlotId then used[sl.SlotId] = true end end
	local t = FarmService.GetTierCfg(prof.FarmTier)
	for i = 1, (t.Slots or 4) do if not used[i] then return i end end
	return nil
end
function FarmService.PlantSeed(dm, ws, plr: Player, itemId: string)
	local prof = dm.Get(plr); local info = type(itemId) == "string" and ItemsConfig.Items[itemId]
	if not prof or not info then return end
	if (prof.SeedInventory[itemId] or 0) <= 0 then toast(plr, "Bibit habis!"); return end
	local slotId = FarmService.FindFreeSlot(prof)
	if not slotId then toast(plr, "Keramba penuh! Upgrade tambak."); return end
	prof.SeedInventory[itemId] -= 1; prof.Collection[itemId] = true
	table.insert(prof.Plots, { SlotId = slotId, ItemId = itemId, PlantedAt = os.time(), BoostSeconds = 0, SizeKey = "Normal", MutationKey = "None", Shiny = false, Favorite = false })
	bumpQuest(prof, "plant", 1); toast(plr, "Tebar " .. info.Name .. " di Slot " .. slotId)
	ws.Push(plr)
end
function FarmService.FeedAll(dm, ws, plr: Player, accuracy: number, phase: string, weather: string, rng: Random, rodBonus: number, wChance: number, wMult: number)
	local prof = dm.Get(plr); if not prof or #prof.Plots == 0 then toast(plr, "Belum ada ikan di keramba."); return end
	local acc = math.clamp(if Utils.IsNum(accuracy) then accuracy else 0.25, 0, 1)
	local boost = if acc >= 0.9 then 55 elseif acc >= 0.72 then 32 else 12
	local tierCfg = FarmService.GetTierCfg(prof.FarmTier)
	local touched = 0
	for _, sl in ipairs(prof.Plots) do
		local _, _, ready = dm.GetProgress(sl, tierCfg, wMult)
		if not ready then
			sl.BoostSeconds = (sl.BoostSeconds or 0) + boost; touched += 1
			if acc >= 0.72 then
				local nSize = FarmService.PickSize(rng, 0.35 + rodBonus + (if acc >= 0.9 then 0.5 else 0))
				local curSz = ItemsConfig.Sizes[sl.SizeKey or "Normal"] or ItemsConfig.Sizes.Normal
				local newSz = ItemsConfig.Sizes[nSize] or ItemsConfig.Sizes.Normal
				if newSz.Scale > curSz.Scale then sl.SizeKey = nSize end
				local nMut = FarmService.PickMutation(rng, phase, weather, wChance + rodBonus + (if acc >= 0.9 then 0.18 else 0))
				local curM = ItemsConfig.Mutations[sl.MutationKey or "None"] or ItemsConfig.Mutations.None
				local newM = ItemsConfig.Mutations[nMut] or ItemsConfig.Mutations.None
				if newM.Priority > curM.Priority then sl.MutationKey = nMut end
				if acc >= 0.9 and rng:NextNumber() < 0.16 then sl.Shiny = true end
			end
		end
	end
	if touched == 0 then toast(plr, "Semua ikan sudah siap panen!"); return end
	if acc >= 0.72 then bumpQuest(prof, "feed", 1) end
	toast(plr, if acc >= 0.9 then "PAKAN SEMPURNA! +" .. boost .. "s & peluang mutasi!" elseif acc >= 0.72 then "Pakan bagus! +" .. boost .. "s" else "Pakan biasa +" .. boost .. "s")
	ws.Push(plr)
end
function FarmService.Harvest(dm, ws, plr: Player, slotId: number, mode: string?, rng: Random, wMult: number)
	local prof = dm.Get(plr); if not prof or not Utils.IsNum(slotId) then return end
	local idx, sl = nil, nil
	for i, p in ipairs(prof.Plots) do if p.SlotId == slotId then idx = i; sl = p; break end end
	if not sl then return end
	local tierCfg = FarmService.GetTierCfg(prof.FarmTier)
	local _, _, ready = dm.GetProgress(sl, tierCfg, wMult)
	if not ready then toast(plr, "Ikan belum siap panen."); return end
	if mode ~= "Showcase" and sl.Favorite then toast(plr, "Ikan dikunci favorit!"); return end
	local info = ItemsConfig.Items[sl.ItemId]; if not info then return end
	if mode == "Showcase" then
		if #prof.Showcase >= (tierCfg.ShowcaseSlots or 1) then toast(plr, "Keramba Pamer penuh!"); return end
		table.remove(prof.Plots, idx)
		table.insert(prof.Showcase, { ItemId = sl.ItemId, SizeKey = sl.SizeKey, MutationKey = sl.MutationKey, Shiny = sl.Shiny })
		bumpQuest(prof, "harvest", 1); toast(plr, info.Name .. " masuk Keramba Pamer!")
		ws.Push(plr); return
	end
	table.remove(prof.Plots, idx)
	local pay = ItemsConfig.GetSellValue(sl.ItemId, sl.SizeKey, sl.MutationKey, sl.Shiny)
	prof.Coins += pay; prof.TotalHarvested += 1; bumpQuest(prof, "harvest", 1)
	local extra = ""
	if rng:NextNumber() < 0.16 and info.BuyPrice > 0 then prof.SeedInventory[sl.ItemId] = (prof.SeedInventory[sl.ItemId] or 0) + 1; extra = " +1 Bibit!" end
	dm.SyncStats(plr); toast(plr, "Jual +" .. Utils.FormatCoins(pay) .. extra)
	ws.Push(plr)
end
function FarmService.HarvestAll(dm, ws, plr: Player, rng: Random, wMult: number)
	local prof = dm.Get(plr); if not prof then return end
	local tierCfg = FarmService.GetTierCfg(prof.FarmTier)
	local kept = {}; local sold, totalPay = 0, 0
	for _, sl in ipairs(prof.Plots) do
		local _, _, ready = dm.GetProgress(sl, tierCfg, wMult)
		if ready and not sl.Favorite and ItemsConfig.Items[sl.ItemId] then
			local pay = ItemsConfig.GetSellValue(sl.ItemId, sl.SizeKey, sl.MutationKey, sl.Shiny)
			prof.Coins += pay; prof.TotalHarvested += 1; sold += 1; totalPay += pay; bumpQuest(prof, "harvest", 1)
			if rng:NextNumber() < 0.16 and ItemsConfig.Items[sl.ItemId].BuyPrice > 0 then prof.SeedInventory[sl.ItemId] = (prof.SeedInventory[sl.ItemId] or 0) + 1 end
		else table.insert(kept, sl) end
	end
	prof.Plots = kept
	if sold == 0 then toast(plr, "Tidak ada ikan siap jual."); return end
	dm.SyncStats(plr); toast(plr, "Panen " .. sold .. " ikan: +" .. Utils.FormatCoins(totalPay))
	ws.Push(plr)
end
function FarmService.ToggleFavorite(dm, ws, plr: Player, slotId: number)
	local prof = dm.Get(plr); if not prof or not Utils.IsNum(slotId) then return end
	for _, sl in ipairs(prof.Plots) do if sl.SlotId == slotId then sl.Favorite = not sl.Favorite; toast(plr, if sl.Favorite then "Ikan dikunci favorit" else "Kunci dibuka"); ws.Push(plr); return end end
end
function FarmService.AppraiseFish(dm, ws, plr: Player, slotId: number, phase: string, weather: string, rng: Random, wChance: number, wMult: number)
	local prof = dm.Get(plr); if not prof or not Utils.IsNum(slotId) then return end
	local tierCfg = FarmService.GetTierCfg(prof.FarmTier)
	for _, sl in ipairs(prof.Plots) do
		if sl.SlotId == slotId then
			local _, _, ready = dm.GetProgress(sl, tierCfg, wMult)
			if not ready then toast(plr, "Tunggu ikan siap dulu."); return end
			local cost = ItemsConfig.GetAppraiseCost(sl.ItemId)
			if prof.Coins < cost then toast(plr, "Butuh " .. Utils.FormatCoins(cost) .. " koin."); return end
			prof.Coins -= cost; sl.SizeKey = FarmService.PickSize(rng, 0.55); sl.MutationKey = FarmService.PickMutation(rng, phase, weather, math.min(0.95, wChance + 0.35))
			if rng:NextNumber() < 0.14 then sl.Shiny = true end
			dm.SyncStats(plr); toast(plr, "Appraisal: " .. (ItemsConfig.Sizes[sl.SizeKey].Label) .. " / " .. (ItemsConfig.Mutations[sl.MutationKey].Label))
			ws.Push(plr); return
		end
	end
end
return FarmService
