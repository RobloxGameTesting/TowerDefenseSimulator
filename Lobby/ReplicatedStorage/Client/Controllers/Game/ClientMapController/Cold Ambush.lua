local Lighting = game:GetService("Lighting")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Comma = require(ReplicatedStorage.Client.Modules.Comma)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local Promise = require(ReplicatedStorage.Shared.Modules.Promise)
local SpringClass = require(ReplicatedStorage.Shared.Modules.Standalone.SpringClass)

local channel = Network.Channel("Easter")

local v = nil

local v2 = {
	Atmosphere = {
		Color = Color3.fromRGB(255, 0, 0),
		Decay = Color3.fromRGB(105, 152, 157),
		Glare = 0.55,
		Haze = 2.11
	},
	ColorCorrectionEffect = {
		Brightness = 0,
		Contrast = 0,
		Saturation = 0,
		TintColor = Color3.fromRGB(255, 195, 121)
	}
}

local function doFinalWave()
	for className, goal in v2 do
		local v3 = workspace:FindFirstChildWhichIsA(className)

		if not v3 then
			v3 = Instance.new(className)
			pcall(function()
				v3.Enabled = true
			end)

			v3.Parent = Lighting
		end

		TweenService:Create(v3, TweenInfo.new(20), goal):Play()
	end

	v.Environment.Embers.Embers.Enabled = true
end

return function(instance, p)
	local bonus = ReplicatedStorage.Assets.Effects.Particles.CropParticles.Bonus
	local pathCenter = instance:WaitForChild("PathCenter")
	v = instance

	if not pathCenter then
		return
	end

	local bonus2 = pathCenter.Bonus
	local sound = pathCenter.Sound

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

	local levels = instance:WaitForChild("Environment"):WaitForChild("Wagon"):WaitForChild("Levels")
	local count = 0
	local children = {}

	for i, child in ipairs(levels:GetChildren()) do
		count += 1
		children[i] = child
		child:SetAttribute("_CanCollide", child.CanCollide)
	end

	local function refreshBread()
		local v3 = math.ceil(math.clamp(ReplicatedStorage.State.Health.Current.Value - 200, 0, 520) / 700 * count)

		for i = 1, count do
			local v4 = i <= v3
			children[i].Transparency = v4 and 0 or 1
			local v5 = children[i]
			local canCollide

			if v4 then
				canCollide = children[i]:GetAttribute("_CanCollide") or false
			else
				canCollide = false
			end

			v5.CanCollide = canCollide
		end
	end

	ReplicatedStorage.State.Health.Current.Changed:Connect(refreshBread)
	ReplicatedStorage.State.Health.Max.Changed:Connect(refreshBread)

	refreshBread()

	local v3 = SpringClass.new(ReplicatedStorage:GetAttribute("Bonus") or 0, 1, 15)

	local v5 = SpringClass.new(ReplicatedStorage:GetAttribute("HealthBonus") or 0, 1, 15)
	local v6 = SpringClass.new(0, 1, 30)

	local uiScale = bonus2.Container.UIScale
	local textLabel = bonus2.Container.Status.TextLabel
	local value = bonus2.Container.Cash.Value
	local value2 = bonus2.Container.Health.Value
	local maxDistance = bonus2.MaxDistance

	local function formatTime(bonusTimer) -- 1 equivalent call inferred from this helper
		local v4 = math.floor(bonusTimer / 3600)
		local v7 = math.floor(bonusTimer / 60)

		if v4 > 0 then
			return string.format("%02d:%02d:%02d", v4, v7 % 60, bonusTimer % 60)
		end

		return string.format("%02d:%02d", v7 % 60, bonusTimer % 60)
	end

	local function updateBonusUI()
		value.Text = string.format("$%s", Comma((math.round(v3.p))))
		value2.Text = string.format("%s", Comma((math.round(v5.p))))

		local v4 = maxDistance < (bonus2.Parent.Position - workspace.Camera.CFrame.Position).Magnitude and 0 or 1

		if v6.t ~= v4 then
			v6.t = v4
		end

		uiScale.Scale = v6.p
	end

	local function fn()
		RunService:UnbindFromRenderStep("UPDATE_EASTER_BONUS_UI")
		RunService:BindToRenderStep("UPDATE_EASTER_BONUS_UI", Enum.RenderPriority.Camera.Value, updateBonusUI)
	end

	local v7 = nil
	bonus2.MaxDistance = 1e999
	uiScale.Scale = 0
	textLabel.Text = "00:00"
	value.Text = "$0"

	ReplicatedStorage:GetAttributeChangedSignal("Bonus"):Connect(function()
		v3.t = ReplicatedStorage:GetAttribute("Bonus") or 0
	end)

	ReplicatedStorage:GetAttributeChangedSignal("HealthBonus"):Connect(function()
		v5.t = ReplicatedStorage:GetAttribute("HealthBonus") or 0
	end)

	ReplicatedStorage:GetAttributeChangedSignal("BonusTimer"):Connect(function()
		local bonusTimer = ReplicatedStorage:GetAttribute("BonusTimer") or 0

		if v7 and v7 < bonusTimer then
			sound:Play()
		end

		textLabel.Text = formatTime(bonusTimer) -- inferred equivalent call
		v7 = bonusTimer
	end)

	ReplicatedStorage:GetAttributeChangedSignal("Boss"):Connect(function()
		if ReplicatedStorage:GetAttribute("Boss") then
		end
	end)

	ReplicatedStorage:GetAttributeChangedSignal("BossDead"):Connect(function() end)

	if GameState.State:Get("Wave") > 0 then
		fn()
	end

	GameState.State:GetStateChangedSignal("Wave"):Connect(function(p2)
		if p2 == 1 then
			fn()
		end

		if p2 == "❄️" then
			doFinalWave()
		end
	end)

	for k, v4 in pairs({
		EasterBonus = function(p2, position)
			local clone = bonus:Clone()

			local v4 = p.new()

			local v5 = SpringClass.new(0, 1, 20)

			v4:Mark(RunService.Heartbeat:Connect(function()
				v5.t = p2

				clone.ActionText.Value.Text = string.format("$%s", Comma((math.round(v5.p))))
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
				v4:Sweep()
				attachment:Destroy()
			end)
		end
	}) do
		channel:On(k, v4)
	end
end