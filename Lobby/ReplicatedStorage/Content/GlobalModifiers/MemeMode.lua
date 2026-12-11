local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local TweenService = game:GetService("TweenService")

local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
require(ReplicatedStorage.Shared.Types.GlobalModifierTypes)
local LegacyMiddleware = require(ReplicatedStorage.Shared.Modules.LegacyMiddleware)
local MemeMode = {}
MemeMode.displayName = "Brain Rot"
MemeMode.description = "Dop dop yes yes"
MemeMode.icon = 16972125270
MemeMode.rewardMultiplier = 0.5

function MemeMode.onEnableServer(p, _, _)
	local Meme = require(ServerStorage.Server.Modules.EnemyReplaceLists.Meme)

	local MiddlewareTranslations = require(ServerStorage.Server.Modules.ServerMiddlewareMeta.MiddlewareTranslations)

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.ManagerCreatedEnemy,
		LegacyMiddleware.Boundedness.Inbound,
		function(_, p2, p3, p4, p5, p6, p7, p8, p9)
			return Meme.Enemies[p2] or p2, p3, p4, p5, p6, p7, p8, p9
		end
	))

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.SpawnEnemy,
		LegacyMiddleware.Boundedness.Outbound,
		function(_, object)
			if not Meme.Health[object.Name] then
				return object
			end

			object.MaxHealth = typeof(Meme.Health[object.Name]) == "number" and Meme.Health[object.Name]
				or Meme.Health[object.Name][GameState.Difficulty]
				or object.MaxHealth
			object.Health = object.MaxHealth

			object.Replicator:Set("MaxHealth", object.MaxHealth)
			object.Replicator:Set("Health", object.Health)

			object:ResetCashHealth()

			return object
		end
	))

	p.middleware(LegacyMiddleware:Hook(
		LegacyMiddleware.HookType.OnDialogue,
		LegacyMiddleware.Boundedness.Inbound,
		function(_, items)
			for _, item in pairs(items) do
				item.Text = MiddlewareTranslations.Furry(item.Text) or item.Text
			end

			return items
		end
	))
end
function MemeMode.onEnableClient(data, _, _)
	local Notification = require(ReplicatedStorage.Client.Modules.Universal.Interface.Components.Notification)
	local Shaker = require(ReplicatedStorage.Client.Modules.Shaker)

	local instance = data.makeInstance("Sound", {
		Name = "Fart",
		SoundId = "rbxassetid://6445594239",
		Volume = 1,
		Parent = workspace.CurrentCamera
	})

	local instance2 = data.makeInstance("ScreenGui", {
		Name = "VignetteGui",
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		Children = { data.makeInstance("ImageLabel", {
				Name = "Vignette",
				Image = "rbxassetid://8052577310",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = Color3.fromRGB(255, 255, 255),
				BackgroundTransparency = 1,
				ImageTransparency = 1,
				BorderColor3 = Color3.fromRGB(0, 0, 0),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1)
			}) }
	})

	instance:Play()
	TweenService:Create(instance2.Vignette, TweenInfo.new(1, Enum.EasingStyle.Exponential), {
		ImageTransparency = 0
	}):Play()

	Shaker:Shake({ 1.5, 20, 0.1, 1 }, 0.2, 0.5)

	data.task(task.delay(1, function()
		TweenService:Create(instance2.Vignette, TweenInfo.new(5, Enum.EasingStyle.Exponential), {
			ImageTransparency = 1
		}):Play()
	end))

	Notification.Create({ Text = "The brain rot has begun!" })

	data.modifyInstance(workspace.Music, { Value = "Skibidi" })
end

return MemeMode