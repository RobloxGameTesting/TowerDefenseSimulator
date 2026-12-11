local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Charm = require(ReplicatedStorage.Packages.Charm)
local StarterPackStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.StarterPackStore)

local StarterPackController = {}

local starterPackSign = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Templates"):WaitForChild("StarterPackSign")

StarterPackController.EndTime = 0
StarterPackController.Renderered = false

StarterPackController.Interface = nil
StarterPackController.Asset = nil

function StarterPackController.Start()
	if StarterPackController.Asset then
		return
	end

	local clone = starterPackSign:Clone()
	local board = clone:FindFirstChild("Board")
	assert(board and board:IsA("BasePart"), "StarterPackSign is missing its Board part")

	clone.Parent = workspace

	local starterPackBundlePortal = Instance.new("SurfaceGui")
	starterPackBundlePortal.Name = "StarterPackBundlePortal"
	starterPackBundlePortal.Adornee = board
	starterPackBundlePortal.Face = Enum.NormalId.Front
	starterPackBundlePortal.ResetOnSpawn = false
	starterPackBundlePortal.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	starterPackBundlePortal.PixelsPerStud = 25
	starterPackBundlePortal.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	starterPackBundlePortal.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	CollectionService:AddTag(starterPackBundlePortal, "StarterPackBundlePortal")

	StarterPackController.Asset = clone
	StarterPackController.Interface = starterPackBundlePortal
end

function StarterPackController.Stop()
	if StarterPackController.Interface then
		CollectionService:RemoveTag(StarterPackController.Interface, "StarterPackBundlePortal")
		StarterPackController.Interface:Destroy()
		StarterPackController.Interface = nil
	end

	if StarterPackController.Asset then
		StarterPackController.Asset:Destroy()
		StarterPackController.Asset = nil
	end
end

function StarterPackController.Update()
	if StarterPackController.EndTime - workspace:GetServerTimeNow() > 0 then
		if not StarterPackController.Renderered then
			StarterPackController.Renderered = true
			StarterPackController.Start()
		end
	elseif StarterPackController.Renderered then
		StarterPackController.Renderered = false
		StarterPackController.Stop()
	end
end

function StarterPackController.init()
	local function updateEndTime(endTime: number) -- 1 equivalent call inferred from this helper
		if endTime <= 0 then
			StarterPackController.EndTime = 0
		else
			StarterPackController.EndTime = endTime
		end

		StarterPackController.Update()
	end

	updateEndTime(StarterPackStore.getEndTime()) -- inferred equivalent call
	Charm.subscribe(StarterPackStore.getEndTime, updateEndTime)

	while task.wait(0.5) do
		StarterPackController.Update()
	end
end

task.spawn(StarterPackController.init)

return StarterPackController