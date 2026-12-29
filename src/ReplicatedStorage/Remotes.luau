local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Remotes = {}
local NAMES = { "BuySeed", "BuyGearOrBoat", "BuyFarmUpgrade", "PlantSeed", "FeedFish", "HarvestFish", "HarvestAll", "ToggleFavorite", "AppraiseFish", "RemoveShowcase", "ClaimDaily", "ClaimQuest", "CatchWildSeed", "TeleportZone", "StateChanged", "ToastNotify", "OpenShopPanel", "ActionFX" }
function Remotes.GetFolder(): Folder?
	local shared = ReplicatedStorage:WaitForChild("Shared", 15)
	if not shared then return nil end
	local folder = shared:FindFirstChild("Remotes")
	if not folder then
		if RunService:IsServer() then
			folder = Instance.new("Folder"); folder.Name = "Remotes"; folder.Parent = shared
		else
			folder = shared:WaitForChild("Remotes", 15)
		end
	end
	return folder
end
function Remotes.EnsureAll(): Folder?
	local folder = Remotes.GetFolder(); if not folder then return nil end
	for _, n in ipairs(NAMES) do
		if not folder:FindFirstChild(n) then local ev = Instance.new("RemoteEvent"); ev.Name = n; ev.Parent = folder end
	end
	return folder
end
function Remotes.Get(name: string): RemoteEvent?
	local folder = Remotes.GetFolder()
	return folder and folder:WaitForChild(name, 15)
end
return Remotes
