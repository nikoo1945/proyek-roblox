local ItemsConfig = {}
ItemsConfig.Sizes = {
	Small = { Label = "Kecil", Scale = 0.75, PriceMultiplier = 0.8, Weight = 20 },
	Normal = { Label = "Normal", Scale = 1.0, PriceMultiplier = 1.0, Weight = 45 },
	Large = { Label = "Besar", Scale = 1.35, PriceMultiplier = 1.6, Weight = 22 },
	Giant = { Label = "Raksasa", Scale = 1.85, PriceMultiplier = 2.8, Weight = 10 },
	Titan = { Label = "Titan", Scale = 2.5, PriceMultiplier = 5.2, Weight = 3 },
}
ItemsConfig.Mutations = {
	None = { Label = "Normal", Multiplier = 1.0, Priority = 0, Color = Color3.fromRGB(245, 245, 245), Sparkle = false },
	SunsetGold = { Label = "Senja Emas", Multiplier = 2.2, Priority = 2, Color = Color3.fromRGB(255, 190, 65), Sparkle = true },
	Neon = { Label = "Neon", Multiplier = 2.6, Priority = 3, Color = Color3.fromRGB(45, 255, 220), Sparkle = true },
	Storm = { Label = "Badai", Multiplier = 3.2, Priority = 4, Color = Color3.fromRGB(110, 170, 255), Sparkle = true },
	Aurora = { Label = "Aurora", Multiplier = 4.5, Priority = 5, Color = Color3.fromRGB(235, 105, 255), Sparkle = true },
	Abyssal = { Label = "Abyssal", Multiplier = 6.0, Priority = 6, Color = Color3.fromRGB(100, 55, 210), Sparkle = true },
}
ItemsConfig.Order = { "Bandeng", "KakapMerah", "Kembung", "BawalPutih", "KerangMutiara", "KepitingBakau", "LobsterLaut", "TunaSiripKuning", "KerapuMacan", "PariManta", "Marlin", "NagaSenja" }
ItemsConfig.Items = {
	Bandeng = { Name = "Bandeng", Tier = 1, GrowSeconds = 35, BuyPrice = 25, SellPrice = 50, RestockChance = 1.0, Shape = "Fish", BodyColor = Color3.fromRGB(190, 210, 225), AccentColor = Color3.fromRGB(115, 150, 175), FinColor = Color3.fromRGB(150, 185, 205), BaseScale = 1.0, WildZone = "Reef" },
	KakapMerah = { Name = "Kakap Merah", Tier = 1, GrowSeconds = 55, BuyPrice = 45, SellPrice = 90, RestockChance = 1.0, Shape = "Fish", BodyColor = Color3.fromRGB(235, 92, 72), AccentColor = Color3.fromRGB(255, 165, 120), FinColor = Color3.fromRGB(205, 55, 45), BaseScale = 1.08, WildZone = "Reef" },
	Kembung = { Name = "Kembung", Tier = 1, GrowSeconds = 75, BuyPrice = 70, SellPrice = 135, RestockChance = 1.0, Shape = "Fish", BodyColor = Color3.fromRGB(72, 168, 198), AccentColor = Color3.fromRGB(220, 240, 250), FinColor = Color3.fromRGB(48, 120, 150), BaseScale = 0.96, WildZone = "Reef" },
	BawalPutih = { Name = "Bawal Putih", Tier = 1, GrowSeconds = 95, BuyPrice = 100, SellPrice = 195, RestockChance = 0.85, Shape = "Fish", BodyColor = Color3.fromRGB(232, 238, 245), AccentColor = Color3.fromRGB(175, 195, 215), FinColor = Color3.fromRGB(130, 155, 180), BaseScale = 1.12, WildZone = "Reef" },
	KerangMutiara = { Name = "Kerang Mutiara", Tier = 2, GrowSeconds = 130, BuyPrice = 180, SellPrice = 370, RestockChance = 0.55, Shape = "Shell", BodyColor = Color3.fromRGB(165, 125, 160), AccentColor = Color3.fromRGB(255, 245, 225), FinColor = Color3.fromRGB(115, 82, 115), BaseScale = 1.0, WildZone = "Reef" },
	KepitingBakau = { Name = "Kepiting Bakau", Tier = 2, GrowSeconds = 165, BuyPrice = 260, SellPrice = 520, RestockChance = 0.45, Shape = "Crab", BodyColor = Color3.fromRGB(196, 86, 48), AccentColor = Color3.fromRGB(235, 145, 78), FinColor = Color3.fromRGB(145, 52, 28), BaseScale = 1.05, WildZone = "Reef" },
	LobsterLaut = { Name = "Lobster Air Laut", Tier = 2, GrowSeconds = 210, BuyPrice = 360, SellPrice = 740, RestockChance = 0.35, Shape = "Crab", BodyColor = Color3.fromRGB(55, 112, 175), AccentColor = Color3.fromRGB(240, 175, 65), FinColor = Color3.fromRGB(35, 75, 125), BaseScale = 1.18, WildZone = "MidSea" },
	TunaSiripKuning = { Name = "Tuna Sirip Kuning", Tier = 3, GrowSeconds = 270, BuyPrice = 780, SellPrice = 1650, RestockChance = 0.25, Shape = "Fish", BodyColor = Color3.fromRGB(42, 92, 165), AccentColor = Color3.fromRGB(250, 214, 52), FinColor = Color3.fromRGB(250, 200, 35), BaseScale = 1.38, WildZone = "MidSea" },
	KerapuMacan = { Name = "Kerapu Macan", Tier = 3, GrowSeconds = 330, BuyPrice = 1150, SellPrice = 2500, RestockChance = 0.18, Shape = "Fish", BodyColor = Color3.fromRGB(186, 128, 66), AccentColor = Color3.fromRGB(92, 58, 32), FinColor = Color3.fromRGB(220, 165, 82), BaseScale = 1.42, WildZone = "MidSea" },
	PariManta = { Name = "Pari Manta", Tier = 3, GrowSeconds = 390, BuyPrice = 1800, SellPrice = 3900, RestockChance = 0.12, Shape = "Ray", BodyColor = Color3.fromRGB(38, 52, 78), AccentColor = Color3.fromRGB(215, 232, 245), FinColor = Color3.fromRGB(68, 120, 165), BaseScale = 1.5, WildZone = "DeepWhirlpool" },
	Marlin = { Name = "Ikan Marlin", Tier = 4, GrowSeconds = 460, BuyPrice = 0, SellPrice = 6800, RestockChance = 0, Shape = "Fish", BodyColor = Color3.fromRGB(28, 138, 215), AccentColor = Color3.fromRGB(125, 232, 255), FinColor = Color3.fromRGB(18, 86, 160), BaseScale = 1.65, WildZone = "DeepWhirlpool" },
	NagaSenja = { Name = "Naga Senja", Tier = 4, GrowSeconds = 600, BuyPrice = 0, SellPrice = 12500, RestockChance = 0, Shape = "Ray", BodyColor = Color3.fromRGB(245, 118, 48), AccentColor = Color3.fromRGB(255, 230, 110), FinColor = Color3.fromRGB(185, 48, 115), BaseScale = 1.75, WildZone = "DeepWhirlpool" },
}
function ItemsConfig.GetSellValue(id: string, sizeKey: string?, mutKey: string?, isShiny: boolean?): number
	local info = ItemsConfig.Items[id]; if not info then return 0 end
	local sz = ItemsConfig.Sizes[sizeKey or "Normal"] or ItemsConfig.Sizes.Normal
	local mut = ItemsConfig.Mutations[mutKey or "None"] or ItemsConfig.Mutations.None
	local sh = if isShiny then 1.5 else 1.0
	return math.max(1, math.floor(info.SellPrice * sz.PriceMultiplier * mut.Multiplier * sh))
end
function ItemsConfig.GetAppraiseCost(id: string): number
	local info = ItemsConfig.Items[id]; if not info then return 50 end
	return math.max(30, math.floor(info.SellPrice * 0.28))
end
return ItemsConfig
