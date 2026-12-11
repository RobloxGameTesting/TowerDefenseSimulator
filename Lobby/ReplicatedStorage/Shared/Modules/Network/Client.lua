local ReplicatedStorage = game:GetService("ReplicatedStorage")

local RemoteEvent = ReplicatedStorage:WaitForChild("RemoteEvent")
local RemoteFunction = ReplicatedStorage:WaitForChild("RemoteFunction")
local UnreliableRemoteEvent = ReplicatedStorage:WaitForChild("UnreliableRemoteEvent")

local Network = {}
Network.__index = Network

function Network.Initialize(object)
	RemoteEvent.OnClientEvent:Connect(function(p: string, p2: string, ...)
		while not object.Emit do
			task.wait()
		end

		object:Emit(p, p2, ...)
	end)

	UnreliableRemoteEvent.OnClientEvent:Connect(function(p: string, p2: string, ...)
		while not object.Emit do
			task.wait()
		end

		object:Emit(p, p2, ...)
	end)
end

function Network:FireServer(p: string, ...)
	RemoteEvent:FireServer(self.Channel, p, ...)
end

function Network.FireUnreliableServer(p, p2: string, ...)
	UnreliableRemoteEvent:FireServer(p.Channel, p2, ...)
end

function Network:InvokeServer(p: string, ...)
	return RemoteFunction:InvokeServer(self.Channel, p, ...)
end

return Network