local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Create = require(ReplicatedStorage.Shared.Modules.Standalone.Create)
require(ReplicatedStorage.Shared.Modules.NewNetwork.Types)

local isServer = RunService:IsServer()
local isRunning = RunService:IsRunning()
local v = { UnreliableRemoteEvent = "URE", RemoteEvent = "RE", RemoteFunction = "RF" }

local NetworkContainer = {}

local function getEventName(p: string, p2) -- 2 equivalent calls inferred from this helper
	local v2 = v[p2]

	if v2 then
		return `{v2}:{p}`
	end

	return p
end

local function getChildOrCreate(instance, childName: string, className: string)
	if not isRunning then
		return nil
	end

	if not isServer then
		return instance:WaitForChild(childName)
	end

	local v2 = instance:FindFirstChild(childName) or Create(className, {
		Name = childName,
		Parent = instance
	})

	if v2 then
		assert(
			v2:IsA(className),
			`{childName} is not of type {className} (got {v2.ClassName}), are you sure the remote is correct?`
		)
	end

	return v2
end

NetworkContainer.Folder = getChildOrCreate(ReplicatedStorage, "Network", "Folder")

function NetworkContainer.getNamespace(name: string)
	return getChildOrCreate(NetworkContainer.Folder, name, "Folder")
end

function NetworkContainer.getOrCreateEvent(p: string, p2: string, value)
	local v2 = value or "RemoteEvent"
	p2 = getEventName(p2, v2) -- inferred equivalent call
	return getChildOrCreate(NetworkContainer.getNamespace(p), p2, v2)
end

function NetworkContainer.getEvent(p: string, childName: string, className)
	childName = getEventName(childName, className or "RemoteEvent") -- inferred equivalent call
	local namespace = NetworkContainer.getNamespace(p)
	local event = isServer and namespace:FindFirstChild(childName) or namespace:WaitForChild(childName)

	if className and event and not event:IsA(className) then
		error(`{p}:{childName} is not of event type: {className}`)
	end

	return event
end

return NetworkContainer