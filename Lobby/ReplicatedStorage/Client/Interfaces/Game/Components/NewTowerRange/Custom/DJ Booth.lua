local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DJRangeRing = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange.Classes.DJRangeRing)

local React = require(ReplicatedStorage.Shared.UI.React)
local useEffect = React.useEffect

local useOneShot = require(ReplicatedStorage.Client.Interfaces.Hooks.useOneShot)
local useReactBindings = require(ReplicatedStorage.Client.Interfaces.Hooks.useReactBindings)
local useReplicatorBinding = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatorBinding)

local useTagReplicatorInstance = require(ReplicatedStorage.Client.Interfaces.Hooks.useTagReplicatorInstance)

local trackColors = {
	["Purple"] = Color3.fromRGB(216, 154, 255),
	Red = Color3.fromRGB(255, 96, 96),
	Green = Color3.fromRGB(105, 255, 88)
}

local function getMaxBars(qualityMode: number?): number -- 1 equivalent call inferred from this helper
	return if qualityMode and qualityMode >= 6 then 99 else 49
end

return {
	HideDefaultRing = true,
	RequiresTowerReplicator = true,
	ShowDefaultRingWhenLowQuality = true,
	Render = function(data): nil
		local model = data.Model
		local range = data.Range
		local rangeRef = data.RangeRef

		local track = useReplicatorBinding(
			useTagReplicatorInstance(model, "TowerReplicator", "Tower"),
			"Track",
			"Purple"
		)

		local v = data.isLowQuality ~= true
		local maxBars

		if v then
			maxBars = getMaxBars(data.QualityMode) -- inferred equivalent call
		else
			maxBars = 0
		end

		local rangeAnimation, v2 = useOneShot(
			0,
			1,
			TweenInfo.new(0.2, Enum.EasingStyle.Sine, Enum.EasingDirection.Out),
			0,
			true
		)

		useReactBindings(function(p)
			if v and maxBars > 0 then
				return
			end

			local v3 = trackColors[p]

			if v3 then
				data.SetRangeColor(v3)
			end
		end, { track }, { maxBars, data.SetRangeColor, v })

		useEffect(function()
			if v and maxBars > 0 then
				return
			end

			task.defer(function()
				local v3 = trackColors[track:getValue()]

				if v3 then
					data.SetRangeColor(v3)
				end
			end)
		end, { maxBars, data.SetRangeColor, v, track })

		useEffect(function()
			if not v then
				return
			end

			local v3 = DJRangeRing.new({
				MaxBars = maxBars,
				Model = model,
				Range = range,
				RangeAnimation = rangeAnimation,
				RangeColor = data.RangeColor,
				RangeRef = rangeRef,
				SetRangeColor = data.SetRangeColor,
				Track = track,
				TrackColors = trackColors
			})

			return function()
				v3:Destroy()
			end
		end, {
			maxBars,
			model,
			data.RangeColor,
			data.SetRangeColor,
			range,
			rangeAnimation,
			rangeRef,
			v,
			track
		})

		useReactBindings(function(_)
			v2()
		end, { range })

		return nil
	end
}