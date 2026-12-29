local Utils = {}
function Utils.IsNum(n): boolean return type(n) == "number" and n == n and n > -1e15 and n < 1e15 end
function Utils.FormatCoins(amount: number): string
	local n = math.max(0, math.floor(if Utils.IsNum(amount) then amount else 0))
	if n >= 1000000000 then return string.format("%.1fM", n / 1000000000) end
	if n >= 1000000 then return string.format("%.1fJT", n / 1000000) end
	if n >= 1000 then return string.format("%.1fK", n / 1000) end
	return tostring(n)
end
function Utils.FormatTimer(seconds: number): string
	local s = math.max(0, math.floor(if Utils.IsNum(seconds) then seconds else 0))
	if s >= 3600 then return string.format("%d:%02d:%02d", math.floor(s / 3600), math.floor((s % 3600) / 60), s % 60) end
	return string.format("%02d:%02d", math.floor(s / 60), s % 60)
end
function Utils.PickWeighted(entries, rng: Random)
	local total = 0; for _, e in ipairs(entries) do if e.Weight > 0 then total += e.Weight end end
	if total <= 0 then return entries[1] and entries[1].Value end
	local roll = rng:NextNumber(0, total); local acc = 0
	for _, e in ipairs(entries) do if e.Weight > 0 then acc += e.Weight; if roll <= acc then return e.Value end end end
	return entries[#entries] and entries[#entries].Value
end
function Utils.DeepCopy(t)
	if type(t) ~= "table" then return t end
	local out = {}; for k, v in pairs(t) do out[k] = Utils.DeepCopy(v) end
	return out
end
function Utils.BoatRank(boatId: string?, shopsCfg): number
	for _, b in ipairs(shopsCfg.GearAndBoatShop.Boats) do if b.Id == boatId then return b.Rank or 1 end end
	return 1
end
return Utils
