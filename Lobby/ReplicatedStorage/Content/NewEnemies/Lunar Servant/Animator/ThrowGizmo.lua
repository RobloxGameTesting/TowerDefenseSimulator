local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DebugController = require(ReplicatedStorage.Client.Controllers.Shared.DebugController)
local Effects = require(script.Parent.Effects)
local Geometry = require(script.Parent.Parent.Geometry)
local ServerTicks = require(ReplicatedStorage.Shared.Modules.ServerTicks)

local color = Color3.fromRGB(255, 0, 64)
local color2 = Color3.fromRGB(255, 220, 0)
local color3 = Color3.fromRGB(170, 90, 255)

local v = {}

local function drawCircle(vector3: Vector3, p: number)
	local function point(p2: number) -- 2 equivalent calls inferred from this helper
		local v2 = p2 / 24 * 6.283185307179586
		return vector3 + Vector3.new(math.cos(v2), 0, (math.sin(v2))) * p
	end

	for i = 1, 24 do
		DebugController.Gizmo.Ray:Draw(point(i - 1), point(i)) -- inferred equivalent call
	end
end

local function drawFlight(flight)
	local flightTime = Geometry.flightTime(flight)
	local v2 = Effects.flightPoint(flight, 0)

	for i = 1, #flight.bounces * 24 do
		local flightPoint = Effects.flightPoint(flight, i / (#flight.bounces * 24) * flightTime)
		DebugController.Gizmo.Ray:Draw(v2, flightPoint)
		v2 = flightPoint
	end
end

DebugController.createGizmo("Lunar Servant Throw", function()
	local gizmo = DebugController.Gizmo
	local time = ServerTicks.getTime()

	for k in v do
		local snapshot = k.snapshot
		local throw = snapshot.throw
		local v2 = time - snapshot.startedAt - snapshot.windupTime

		for k2, bounce in throw.bounces do
			local v3 = Geometry.strikeTime(throw, k2) <= v2
			local setStyle = gizmo.SetStyle
			local v4 = if v3 then color2 else color
			setStyle(v4, 0, true)
			drawCircle(bounce + Vector3.new(0, 0.1, 0), 1.5)
		end

		gizmo.SetStyle(color3, 0, true)
		drawFlight(k.flight)
	end
end)

return {
	track = function(p)
		v[p] = true
		return function()
			v[p] = nil
		end
	end
}