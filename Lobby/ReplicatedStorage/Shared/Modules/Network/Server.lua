local ReplicatedStorage = game:GetService("ReplicatedStorage")

local function getOrCreateRemote(className: string, name: string)
	local remote = ReplicatedStorage:FindFirstChild(name)

	if not remote or remote.ClassName ~= className then
		remote = Instance.new(className)
		remote.Name = name
		remote.Parent = ReplicatedStorage
	end

	for _, child in ReplicatedStorage:GetChildren() do
		if child ~= remote and child.Name == name and child.ClassName == className then
			child:Destroy()
		end
	end

	return remote
end

local remote = getOrCreateRemote("RemoteEvent", "RemoteEvent")
local remote2 = getOrCreateRemote("RemoteFunction", "RemoteFunction")

local remote3 = getOrCreateRemote("UnreliableRemoteEvent", "UnreliableRemoteEvent")

local Network = {}
Network.__index = Network

function Network.Initialize(object)
	remote.OnServerEvent:Connect(function(p, p2: string, p3: string, ...)
		object:Emit(p2, p3, p, ...)
	end)

	remote2.OnServerInvoke = function(p, p2: string, p3: string, ...)
		return object:Emit(p2, p3, p, ...)
	end

	remote3.OnServerEvent:Connect(function(p, p2: string, p3: string, ...)
		object:Emit(p2, p3, p, ...)
	end)
end

function Network:FireClient(player, p: string, ...)
	remote:FireClient(player, self.Channel, p, ...)
end

function Network.FireUnreliableClient(p, player, p2: string, ...)
	remote3:FireClient(player, p.Channel, p2, ...)
end

function Network.FireAllClientsUnreliable(p, p2: string, ...)
	remote3:FireAllClients(p.Channel, p2, ...)
end

function Network:FireAllClients(p: string, ...)
	remote:FireAllClients(self.Channel, p, ...)
end

return Network