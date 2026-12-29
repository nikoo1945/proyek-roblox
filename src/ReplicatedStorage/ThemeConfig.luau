local ThemeConfig = {}
ThemeConfig.Colors = {
	TimberDark = Color3.fromRGB(36, 26, 20),
	TimberMid = Color3.fromRGB(58, 43, 32),
	TimberLight = Color3.fromRGB(96, 68, 46),
	SandCream = Color3.fromRGB(246, 234, 212),
	CalmSea = Color3.fromRGB(26, 112, 132),
	DeepSea = Color3.fromRGB(16, 68, 92),
	SunsetAccent = Color3.fromRGB(238, 134, 58),
	SunsetPink = Color3.fromRGB(224, 92, 112),
	GoldCoin = Color3.fromRGB(255, 206, 64),
	GreenGood = Color3.fromRGB(64, 188, 112),
	RedWarn = Color3.fromRGB(218, 76, 72),
	PurpleRare = Color3.fromRGB(152, 86, 224),
	TextLight = Color3.fromRGB(252, 245, 234),
	TextDark = Color3.fromRGB(36, 26, 20),
}
ThemeConfig.TimePhases = {
	Morning = { Label = "Pagi", ClockTime = 7.4, Brightness = 2.4, Ambient = Color3.fromRGB(115, 110, 120), Outdoor = Color3.fromRGB(178, 168, 155), Atmo = Color3.fromRGB(235, 212, 195), Decay = Color3.fromRGB(255, 185, 145), Density = 0.28, Water = Color3.fromRGB(35, 142, 160), Cloud = Color3.fromRGB(255, 240, 225) },
	Day = { Label = "Siang", ClockTime = 13.0, Brightness = 3.0, Ambient = Color3.fromRGB(128, 136, 145), Outdoor = Color3.fromRGB(190, 198, 205), Atmo = Color3.fromRGB(185, 222, 245), Decay = Color3.fromRGB(145, 195, 232), Density = 0.22, Water = Color3.fromRGB(28, 152, 175), Cloud = Color3.fromRGB(255, 255, 255) },
	Sunset = { Label = "Senja", ClockTime = 17.7, Brightness = 2.3, Ambient = Color3.fromRGB(125, 84, 72), Outdoor = Color3.fromRGB(212, 138, 96), Atmo = Color3.fromRGB(255, 174, 118), Decay = Color3.fromRGB(178, 78, 92), Density = 0.36, Water = Color3.fromRGB(28, 118, 138), Cloud = Color3.fromRGB(255, 196, 155) },
	Night = { Label = "Malam", ClockTime = 22.0, Brightness = 1.4, Ambient = Color3.fromRGB(48, 58, 92), Outdoor = Color3.fromRGB(68, 84, 128), Atmo = Color3.fromRGB(58, 76, 135), Decay = Color3.fromRGB(34, 42, 82), Density = 0.38, Water = Color3.fromRGB(18, 66, 96), Cloud = Color3.fromRGB(95, 115, 165) },
}
ThemeConfig.Weathers = {
	Clear = { Label = "Cerah", GrowthMult = 1.0, MutChance = 0.14 },
	Drizzle = { Label = "Gerimis", GrowthMult = 1.2, MutChance = 0.22 },
	Storm = { Label = "Badai", GrowthMult = 1.35, MutChance = 0.34 },
	Aurora = { Label = "Aurora", GrowthMult = 1.5, MutChance = 0.45 },
}
return ThemeConfig
