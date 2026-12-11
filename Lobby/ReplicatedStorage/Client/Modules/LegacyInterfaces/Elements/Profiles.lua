local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
game:GetService("UserInputService")

local PlayerListStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.PlayerListStore)

local Asset = require(ReplicatedStorage.Shared.Modules.Asset)
local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
local Network = require(ReplicatedStorage.Shared.Modules.Network)
local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local GameType = require(ReplicatedStorage.Shared.Modules.GameType)

local channel = Network.Channel("Profiles")
local LocalPlayer = Players.LocalPlayer
local mouse = LocalPlayer:GetMouse()
local playerGui

if GameType:IsA("Lobby") then
	playerGui = LocalPlayer:WaitForChild("PlayerGui")
end

local Profiles = {}

local v = false

local profile = ReplicatedStorage:WaitForChild("Assets"):WaitForChild("Templates"):WaitForChild("Cards"):WaitForChild("Profile")
local v2 = Maid.new()

local create = Create("Highlight", {
	Name = "PlayerSelect",
	DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
	FillColor = Color3.new(1, 1, 1),
	OutlineColor = Color3.new(1, 1, 1),
	OutlineTransparency = 0,
	FillTransparency = 1,
	Parent = playerGui
})

local function _createInterface()
	local clone = profile:Clone()

	local main = clone:WaitForChild("Main")

	return clone, {
		Main = main,
		Stats = main:WaitForChild("Stats"),
		Troops = main:WaitForChild("Troops"),
		Rank = main:WaitForChild("RankIcon"),
		Player = main:WaitForChild("PlayerIcon"),
		Level = main:WaitForChild("Level"),
		Title = main:WaitForChild("Title"),
		Loading = main:WaitForChild("Loading")
	}
end

local function _sineTween(p)
	while p.Parent do
		p.FillTransparency = (math.cos(14 * tick() / 2) + 0.5) * 0.5 + 0.5

		RunService.RenderStepped:Wait()
	end
end

local function isMobile(): boolean -- 1 equivalent call inferred from this helper
	return workspace.CurrentCamera.ViewportSize.X < 1024
end

function Profiles.Enable(player)
	local character = player.Character

	if isMobile() then -- inferred equivalent call
		if not character then
			return true
		end

		local interface, v3 = _createInterface()

		v2:Mark(interface)

		v3.Title.Text = player.Name
		v3.Player.Image = "rbxthumb://type=AvatarHeadShot&id=" .. player.UserId .. "&w=150&h=150"

		interface.Parent = character:WaitForChild("HumanoidRootPart")

		local create2 = Create("Highlight", {
			Name = "ProfileHighlight",
			DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
			FillColor = Color3.new(1, 1, 1),
			OutlineColor = Color3.new(1, 1, 1),
			OutlineTransparency = 0,
			FillTransparency = 0.4,
			Parent = character
		})

		task.spawn(_sineTween, create2)

		local v4 = Signal.new()

		coroutine.wrap(function(object)
			local v5 = channel:InvokeServer("Download", player)

			if v5 then
				return object:Fire(v5)
			end
		end)(v4)

		v2:Mark(v4:Connect(function(data)
			if data then
				local icon = data.Icon

				local values = data.Values
				local troops = data.Troops

				if icon and values and troops then
					v3.Main.Image = "rbxassetid://" .. icon

					v3.Level.Text = "Lv. " .. values.Level

					local function _updateStatus(childName) -- 3 equivalent calls inferred from this helper
						local text = values[childName]

						local child = v3.Stats:WaitForChild(childName)

						local amount = text and child and child:WaitForChild("Amount")

						if amount then
							amount.Text = text
						end
					end

					local function _updateTroop(childName, text): boolean -- 1 equivalent call inferred from this helper
						local stats = Asset("Troops", text).Stats

						local child = v3.Troops:WaitForChild(childName)

						local textLabel = child:WaitForChild("TextLabel")
						local imageLabel = child:WaitForChild("ImageLabel")

						textLabel.Text = text

						imageLabel.Image = "rbxassetid://" .. (stats.Icon or 0)

						return true
					end

					for k, troop in pairs(troops) do
						_updateTroop(k, troop) -- inferred equivalent call
					end

					_updateStatus("Wins") -- inferred equivalent call
					_updateStatus("Loses") -- inferred equivalent call
					_updateStatus("Triumphs") -- inferred equivalent call
					v3.Loading:Destroy()
				end
			end
		end))

		v2:Mark(function()
			if create2.Parent then
				create2:Destroy()
			end
		end)

		v = true

		return true
	end

	v = true
	PlayerListStore.selectProfile(player.UserId)
end

function Profiles.Disable(): boolean
	v2:Sweep()

	if not v then
		return false
	end

	v = false
	PlayerListStore.selectProfile(nil)

	return true
end

local stopSignal = Signal.new()
Profiles.stopSignal = stopSignal

stopSignal:Connect(function()
	Profiles.Disable()
end)

function Profiles.ShouldShow()
	if GameType:IsA("Game") and workspace:GetAttribute("Map") == nil then
		return true
	end

	return GameType:IsA("Lobby")
end

if GameType:IsA("Game") and Profiles.ShouldShow() then
	workspace:GetAttributeChangedSignal("Map"):Once(function()
		stopSignal:Fire()
	end)
end

if not Profiles.ShouldShow() then
	return Profiles
end

local v3 = nil
local v4 = nil
local moveConnection = mouse.Move:Connect(function()
	local target = mouse.Target

	if target == v3 then
		return
	end

	local targetModel = target and target:FindFirstAncestorOfClass("Model")
	local adornee = targetModel and Players:GetPlayerFromCharacter(targetModel) and targetModel

	if v4 ~= adornee then
		v4 = targetModel
		create.Adornee = adornee
	end

	v3 = target
end)

stopSignal:Connect(function()
	moveConnection:Disconnect()
	create.Adornee = nil
end)

return Profiles