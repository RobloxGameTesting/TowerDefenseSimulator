local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ChallengeMapStore = require(ReplicatedStorage.Client.Interfaces.Stores.Lobby.ChallengeMapStore)
local Network = require(ReplicatedStorage.Shared.Modules.Network)

local channel = Network.Channel("Rotation")
local LocalPlayer = Players.LocalPlayer

local function updateChallenge()
	local data = channel:InvokeServer("Request", "Challenges").Data

	ChallengeMapStore.setChallenge(data.name)
	ChallengeMapStore.setMap(data.map)
	ChallengeMapStore.setTimeExpires(data.timeExpires)
	ChallengeMapStore.setRewards(data.rewards)
	ChallengeMapStore.setTimestamp(data.currentTimestamp)
	ChallengeMapStore.setCompleted(LocalPlayer:WaitForChild("ChallengeTimestamp").Value == data.lastSundayTimestamp)
end

local ChallengeController = {
	init = function()
		workspace:GetAttributeChangedSignal("ChallengeMapCount"):Connect(updateChallenge)

		LocalPlayer:WaitForChild("ChallengeTimestamp").Changed:Connect(function(p)
			ChallengeMapStore.setCompleted(p == ChallengeMapStore.getState().currentTimestamp)
		end)

		updateChallenge()

		task.spawn(function()
			while task.wait() do
				local timeExpires = ChallengeMapStore.getState().timeExpires

				if timeExpires and timeExpires < workspace:GetServerTimeNow() then
					updateChallenge()
				end
			end
		end)
	end
}

task.spawn(ChallengeController.init)
return ChallengeController