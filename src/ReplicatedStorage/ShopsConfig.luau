local ShopsConfig = {}
ShopsConfig.SeedShop = {
	RestockIntervalSeconds = 180,
	Items = { "Bandeng", "KakapMerah", "Kembung", "BawalPutih", "KerangMutiara", "KepitingBakau", "LobsterLaut", "TunaSiripKuning", "KerapuMacan", "PariManta" },
}
ShopsConfig.GearAndBoatShop = {
	Tools = {
		{ Id = "BambooRod", Name = "Joran Bambu", Tier = 1, Price = 0, GreenZoneBonus = 0, MutBonus = 0 },
		{ Id = "FiberRod", Name = "Joran Fiber", Tier = 2, Price = 320, GreenZoneBonus = 0.14, MutBonus = 0.08 },
		{ Id = "CarbonProRod", Name = "Joran Karbon Pro", Tier = 3, Price = 1200, GreenZoneBonus = 0.26, MutBonus = 0.16 },
		{ Id = "SenjaRelicRod", Name = "Joran Relik Senja", Tier = 4, Price = 4200, GreenZoneBonus = 0.38, MutBonus = 0.28 },
	},
	Boats = {
		{ Id = "WoodenSampan", Name = "Sampan Kayu", Tier = 1, Price = 0, SpeedMultiplier = 1.0, MaxZone = "Reef", Rank = 1, Color = Color3.fromRGB(132, 86, 52) },
		{ Id = "KatirMotor", Name = "Katir Motor", Tier = 2, Price = 480, SpeedMultiplier = 1.6, MaxZone = "MidSea", Rank = 2, Color = Color3.fromRGB(48, 128, 175) },
		{ Id = "NelayanBoat", Name = "Kapal Nelayan", Tier = 3, Price = 1850, SpeedMultiplier = 2.3, MaxZone = "DeepWhirlpool", Rank = 3, Color = Color3.fromRGB(220, 118, 52) },
	},
}
ShopsConfig.FarmUpgradeShop = {
	Tiers = {
		{ Tier = 1, Name = "Keramba 2x2", Slots = 4, Price = 0, OfflineSpeedBonus = 0, ShowcaseSlots = 1 },
		{ Tier = 2, Name = "Keramba 3x3 + Lentera", Slots = 9, Price = 400, OfflineSpeedBonus = 0.15, ShowcaseSlots = 2 },
		{ Tier = 3, Name = "Keramba 4x4 + Gazebo", Slots = 16, Price = 1600, OfflineSpeedBonus = 0.35, ShowcaseSlots = 4 },
		{ Tier = 4, Name = "Keramba Sultan Senja", Slots = 16, Price = 5500, OfflineSpeedBonus = 0.65, ShowcaseSlots = 6 },
	},
}
ShopsConfig.Zones = {
	Dock = { Label = "Dermaga Senja", BoatRank = 1, Pos = Vector3.new(0, 5, -2) },
	Reef = { Label = "Karang Dangkal", BoatRank = 1, Pos = Vector3.new(0, 5, 110), Pool = { { Value = "Bandeng", Weight = 28 }, { Value = "KakapMerah", Weight = 24 }, { Value = "Kembung", Weight = 20 }, { Value = "KerangMutiara", Weight = 16 }, { Value = "KepitingBakau", Weight = 12 } } },
	MidSea = { Label = "Laut Tengah", BoatRank = 2, Pos = Vector3.new(-92, 5, 150), Pool = { { Value = "KepitingBakau", Weight = 20 }, { Value = "LobsterLaut", Weight = 28 }, { Value = "TunaSiripKuning", Weight = 28 }, { Value = "KerapuMacan", Weight = 18 }, { Value = "PariManta", Weight = 6 } } },
	DeepWhirlpool = { Label = "Palung Pusaran", BoatRank = 3, Pos = Vector3.new(105, 5, 170), Pool = { { Value = "TunaSiripKuning", Weight = 20 }, { Value = "KerapuMacan", Weight = 24 }, { Value = "PariManta", Weight = 26 }, { Value = "Marlin", Weight = 20 }, { Value = "NagaSenja", Weight = 10 } } },
}
ShopsConfig.DailyRewards = {
	{ Day = 1, Coins = 120, SeedId = "KakapMerah", Count = 2 },
	{ Day = 2, Coins = 220, SeedId = "KerangMutiara", Count = 1 },
	{ Day = 3, Coins = 360, SeedId = "KepitingBakau", Count = 1 },
	{ Day = 4, Coins = 550, SeedId = "LobsterLaut", Count = 1 },
	{ Day = 5, Coins = 1000, SeedId = "TunaSiripKuning", Count = 1 },
}
ShopsConfig.Quests = {
	{ Id = "plant", Label = "Tebar 3 bibit ikan", Goal = 3, RewardCoins = 160, SeedId = "Kembung" },
	{ Id = "feed", Label = "Pakan pas 2 kali", Goal = 2, RewardCoins = 220, SeedId = "KerangMutiara" },
	{ Id = "harvest", Label = "Panen 2 ikan", Goal = 2, RewardCoins = 300, SeedId = "KepitingBakau" },
}
return ShopsConfig
