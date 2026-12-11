local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Enum2 = require(ReplicatedStorage.Shared.Modules.Enum)

local React = require(ReplicatedStorage.Shared.UI.React)
local SettingsStore = require(ReplicatedStorage.Client.Interfaces.Stores.Shared.SettingsStore)
local useCharmSelector = require(ReplicatedStorage.Client.Interfaces.Hooks.useCharmSelector)
local useViewportSize = require(ReplicatedStorage.Client.Interfaces.Hooks.useViewportSize)

local v = {
	[Enum2.UIScale.Small] = 0.8,
	[Enum2.UIScale.Default] = 1,
	[Enum2.UIScale.Large] = 1.1,
	[Enum2.UIScale.Huge] = 1.35
}

local function getScaleFactor(vector2: Vector2, value: number?) -- 2 equivalent calls inferred from this helper
	return (value or 1) * math.min(vector2.X, vector2.Y) / 1157
end

return function(p: number?, udim: UDim2?, flag: boolean?, flag2: boolean?, flag3: boolean?, flag4: boolean?)
	local v2 = useViewportSize()

	local v3 = flag4 and getScaleFactor(v2, p) or math.min(1, getScaleFactor(v2, p)) -- inferred equivalent call

	if flag2 then
		v3 = math.max(1, v3 == 0 and 1 or 1 / v3)
	end

	local v4

	if flag3 then
		local useBinding = React.useBinding
		local v5

		if udim then
			v5 = UDim2.new(udim.X.Scale, udim.X.Offset * v3, udim.Y.Scale, udim.Y.Offset * v3)
		else
			v5 = v3
		end

		p, v4 = useBinding(v5)
	end

	if flag ~= true then
		v3 *= not RunService:IsRunning() and 1 or useCharmSelector(SettingsStore.getState, function(p2)
			local uiScale = p2.Game and p2.Game["UI Scale"] or Enum2.UIScale.Default
			return v[tostring(uiScale)] or 1
		end)

		if flag3 then
			local v5

			if udim then
				v5 = UDim2.new(udim.X.Scale, udim.X.Offset * v3, udim.Y.Scale, udim.Y.Offset * v3)
			else
				v5 = v3
			end

			v4(v5)
		end
	end

	if flag3 then
		return p
	end

	if udim then
		return UDim2.new(udim.X.Scale, udim.X.Offset * v3, udim.Y.Scale, udim.Y.Offset * v3)
	end

	return v3
end