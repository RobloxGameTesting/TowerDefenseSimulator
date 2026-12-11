local ReplicatedStorage = game:GetService("ReplicatedStorage")
game:GetService("RunService")

local NewTowerRange = require(ReplicatedStorage.Client.Interfaces.Game.Components.NewTowerRange)

local useReplicatedState = require(ReplicatedStorage.Client.Interfaces.Hooks.useReplicatedState)

local React = require(ReplicatedStorage.Shared.UI.React)
local createElement = React.createElement

local function ignoreOnRange(p: number, p2: number) -- 4 equivalent arithmetic calls inferred from this helper
	return if p and p > 0 then 0 else p2
end

return function(props)
	local replicator = props.Replicator
	local isLowQuality = props.isLowQuality

	local v = useReplicatedState(replicator, "Deadzone")
	local v2 = useReplicatedState(replicator, "Buildzone")

	local v3 = useReplicatedState(replicator, "Range") or 0
	local flightRange = useReplicatedState(replicator, "FlightRange") or 0

	local v4 = useReplicatedState(replicator, "RangeBuff") or 0
	local v5 = useReplicatedState(replicator, "ScaredBuff") or 0
	local v6 = v3 + v3 * v4 / 100 - v3 * v5 / 100

	if props.ShowOnlyBoundary then
		v6 = props.Boundary
	end

	return createElement(NewTowerRange, {
		Valid = props.Valid,
		Target = props.Target,
		Tower = props.Tower or "",
		Model = props.Model,
		ShowOnlyBoundary = props.ShowOnlyBoundary,
		BorderColor = props.BorderColor,
		DisableFill = props.DisableFill,
		FillTransparency = props.FillTransparency,
		LineOffset = props.LineOffset,
		LineSize = props.LineSize,
		LineTransparency = props.LineTransparency,
		Boundary = ignoreOnRange(flightRange, props.Boundary), -- inferred equivalent call
		Range = ignoreOnRange(flightRange, v6), -- inferred equivalent call
		Deadzone = ignoreOnRange(flightRange, v), -- inferred equivalent call
		Buildzone = ignoreOnRange(flightRange, v2), -- inferred equivalent call
		FlightRange = flightRange,
		isLowQuality = isLowQuality,
		QualityMode = props.QualityMode
	})
end