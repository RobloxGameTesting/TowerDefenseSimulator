local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserService = game:GetService("UserService")
local React = require(ReplicatedStorage.Shared.UI.React)

return function(p: number)
	local state, setState = React.useState({
		Id = 1,
		Username = "Loading...",
		DisplayName = "Loading...",
		HasVerifiedBadge = true
	})

	React.useEffect(function()
		local playerByUserId = Players:GetPlayerByUserId(p)

		if playerByUserId then
			setState({
				Id = playerByUserId.UserId,
				Username = playerByUserId.Name,
				DisplayName = playerByUserId.DisplayName,
				HasVerifiedBadge = playerByUserId.HasVerifiedBadge
			})
			return
		end

		local success, result = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync({ p })
		end)

		if success then
			setState(result[1])
		end
	end, { p })

	return state
end