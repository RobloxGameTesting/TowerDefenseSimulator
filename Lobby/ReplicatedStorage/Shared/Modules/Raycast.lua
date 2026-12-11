local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local UserInputService = game:GetService("UserInputService")

local Modules = ReplicatedStorage.Shared.Modules

require(Modules.Utils.math)
local tbl = require(Modules.Utils.table)
local CurrentCamera = workspace.CurrentCamera

local v = {
	All = workspace.FindPartOnRay,
	Whitelist = workspace.FindPartOnRayWithWhitelist,
	Blacklist = workspace.FindPartOnRayWithIgnoreList
}

local Raycast = {}
Raycast.__index = Raycast

function Raycast.new(value, options)
	return (setmetatable({
		Mode = value or "All",
		List = options or {}
	}, Raycast))
end

function Raycast:Cast(p)
	local v2 = v[self.Mode]
	local hit, position, normal, material

	if v2 == v.All then
		hit, position, normal, material = v2(workspace, p)
	else
		hit, position, normal, material = v2(workspace, p, self.List)
	end

	return { Hit = hit, Position = position, Normal = normal, Material = material }
end

function Raycast:CastMouse(value)
	local mouseLocation = UserInputService:GetMouseLocation()

	local viewportPointToRay = CurrentCamera:ViewportPointToRay(mouseLocation.X, mouseLocation.Y)
	return self:Cast((Ray.new(viewportPointToRay.Origin, viewportPointToRay.Direction * (value or 500))))
end

function Raycast.Add(p, p2)
	tbl.insert(p.List, p2)
end

function Raycast.Remove(p, p2)
	tbl.pull(p.List, p2)
end

function Raycast:Clear()
	self.List = {}
end

function Raycast.GetGroundPosition(vector3: Vector3, p: number)
	local Enum2 = require(Modules.Enum)
	local GameState = require(Modules.GameState)
	local MapManager = require(Modules.MapManager)

	local loadedMapRaw = MapManager.GetLoadedMapRaw()

	if loadedMapRaw and RunService:IsServer() and GameState.GameMode == "PVP" then
		loadedMapRaw = loadedMapRaw:FindFirstChild(Enum2.Team.ToString(p))
	end

	local ground

	if RunService:IsClient() then
		ground = workspace:FindFirstChild("Ground") or loadedMapRaw and loadedMapRaw:FindFirstChild("Ground")
	else
		ground = loadedMapRaw and loadedMapRaw:FindFirstChild("Ground")
	end

	if not ground then
		return vector3
	end

	local raycastParams = RaycastParams.new()
	raycastParams.IncludeInstances = { ground }
	raycastParams.IgnoreWater = true
	local raycastResult = workspace:Raycast(vector3 + Vector3.new(0, 500, 0), -Vector3.new(0, 2000, 0), raycastParams)
	return if raycastResult then raycastResult.Position else vector3
end

return Raycast