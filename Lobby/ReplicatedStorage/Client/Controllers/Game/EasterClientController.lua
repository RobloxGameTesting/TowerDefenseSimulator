local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local MapManager = require(ReplicatedStorage.Shared.Modules.MapManager)

MapManager.GetLoadedMap():andThen(function(instance)
	local bonus = ReplicatedStorage.Assets.Effects.Particles.CropParticles.Bonus
	local pathCenter = instance:FindFirstChild("PathCenter")

	if not pathCenter then
		return
	end

	local bonus2 = pathCenter.Bonus
	local sound = pathCenter.Sound

	local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)
	local Network = require(ReplicatedStorage.Shared.Modules.Network)
	local Maid = require(ReplicatedStorage.Shared.Modules.Maid)
	local Comma = require(ReplicatedStorage.Client.Modules.Comma)
	local GameState = require(ReplicatedStorage.Shared.Modules.GameState)

	local Promise = require(ReplicatedStorage.Shared.Modules.Promise)

	local channel = Network.Channel("Easter")

	local v = SpringClass.new(0, 1, 15)
	local v3 = SpringClass.new(0, 1, 30)

	local uiScale = bonus2.Container.UIScale
	local textLabel = bonus2.Container.Status.TextLabel
	local value = bonus2.Container.Cash.Value
	local maxDistance = bonus2.MaxDistance

	local function formatTime(bonusTimer) -- 1 equivalent call inferred from this helper
		local v2 = math.floor(bonusTimer / 3600)
		local v4 = math.floor(bonusTimer / 60)

		if v2 > 0 then
			return string.format("%02d:%02d:%02d", v2, v4 % 60, bonusTimer % 60)
		end

		return string.format("%02d:%02d", v4 % 60, bonusTimer % 60)
	end

	local function updateBonusUI()
		value.Text = string.format("$%s", Comma((math.round(v.p))))

		local v2 = maxDistance < (bonus2.Parent.Position - workspace.Camera.CFrame.Position).Magnitude and 0 or 1

		if v3.t ~= v2 then
			v3.t = v2
		end

		uiScale.Scale = v3.p
	end

	local function fn()
		RunService:UnbindFromRenderStep("UPDATE_EASTER_BONUS_UI")
		RunService:BindToRenderStep("UPDATE_EASTER_BONUS_UI", Enum.RenderPriority.Camera.Value, updateBonusUI)
	end

	local v4 = nil
	bonus2.MaxDistance = 1e999
	uiScale.Scale = 0
	textLabel.Text = "00:00"
	value.Text = "$0"

	ReplicatedStorage:GetAttributeChangedSignal("Bonus"):Connect(function()
		v.t = ReplicatedStorage:GetAttribute("Bonus") or 0
	end)

	ReplicatedStorage:GetAttributeChangedSignal("BonusTimer"):Connect(function()
		local bonusTimer = ReplicatedStorage:GetAttribute("BonusTimer") or 0

		if v4 and v4 < bonusTimer then
			sound:Play()
		end

		textLabel.Text = formatTime(bonusTimer) -- inferred equivalent call
		v4 = bonusTimer
	end)

	local pileLevels = instance:WaitForChild("Environment"):WaitForChild("Platform"):WaitForChild("Pile Levels")
	local count = 0
	local children = {}

	for i, child in ipairs(pileLevels:GetChildren()) do
		count += 1
		children[i] = child
	end

	local function refreshBread()
		local v2 = math.ceil(ReplicatedStorage.State.Health.Current.Value / 1910 * count)

		for i = 1, count do
			local canCollide = i <= v2
			children[i].Transparency = canCollide and 0 or 1
			children[i].CanCollide = canCollide
		end
	end

	ReplicatedStorage.State.Health.Current.Changed:Connect(refreshBread)
	ReplicatedStorage.State.Health.Max.Changed:Connect(refreshBread)

	refreshBread()

	Promise.new(function(callback)
		local plotAmount = ReplicatedStorage:GetAttribute("PlotAmount")

		if plotAmount and plotAmount > 0 then
			callback(plotAmount)
		end

		local plotAmountChangedConnection = nil
		plotAmountChangedConnection = ReplicatedStorage:GetAttributeChangedSignal("PlotAmount"):Connect(function()
			local plotAmount2 = ReplicatedStorage:GetAttribute("PlotAmount")

			if plotAmount2 and plotAmount2 > 0 then
				plotAmountChangedConnection:Disconnect()
				callback(plotAmount2)
			end
		end)
	end):andThen(function(_) end)

	ReplicatedStorage:GetAttributeChangedSignal("PlotsBought"):Connect(function() end)

	ReplicatedStorage:GetAttributeChangedSignal("Boss"):Connect(function()
		if ReplicatedStorage:GetAttribute("Boss") then
		end
	end)

	ReplicatedStorage:GetAttributeChangedSignal("BossDead"):Connect(function()
		if ReplicatedStorage:GetAttributeChangedSignal("BossDead") then
		end
	end)

	if GameState.State:Get("Wave") > 0 then
		fn()
	end

	GameState.State:GetStateChangedSignal("Wave"):Connect(function(p)
		if p == 1 then
			fn()
		end
	end)

	for k, v2 in pairs({
		EasterBonus = function(p, position)
			local clone = bonus:Clone()

			local v2 = Maid.new()

			local v3 = SpringClass.new(0, 1, 20)

			v2:Mark(RunService.Heartbeat:Connect(function()
				v3.t = p

				clone.ActionText.Value.Text = string.format("$%s", Comma((math.round(v3.p))))
			end))

			local attachment = Instance.new("Attachment")
			clone.Parent = attachment
			attachment.Position = position
			attachment.Parent = workspace.Terrain

			TweenService:Create(attachment, TweenInfo.new(1), {
				Position = attachment.Position + Vector3.new(0, 1, 0)
			}):Play()

			TweenService:Create(clone.ActionText.Value, TweenInfo.new(1), { TextTransparency = 0 }):Play()
			TweenService:Create(clone.ActionText.Icon, TweenInfo.new(1), { ImageTransparency = 0 }):Play()

			TweenService:Create(clone.ActionText.Value.UIStroke, TweenInfo.new(1), {
				Transparency = 0.3
			}):Play()

			task.delay(1.5, function()
				local tween = TweenService:Create(
					attachment,
					TweenInfo.new(1, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
					{
						Position = attachment.Position + Vector3.new(0, 3, 0)
					}
				)

				TweenService:Create(clone.ActionText.Value, TweenInfo.new(1), {
					TextTransparency = 1
				}):Play()
				TweenService:Create(clone.ActionText.Icon, TweenInfo.new(1), {
					ImageTransparency = 1
				}):Play()
				TweenService:Create(clone.ActionText.Value.UIStroke, TweenInfo.new(1), {
					Transparency = 1
				}):Play()

				tween:Play()
				tween.Completed:Wait()
				v2:Sweep()
				attachment:Destroy()
			end)
		end
	}) do
		channel:On(k, v2)
	end
end)
return {}