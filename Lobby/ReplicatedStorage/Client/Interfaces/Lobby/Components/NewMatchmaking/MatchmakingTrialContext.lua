local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Shared.UI.React)

require(script.Parent.MatchmakingModel)

return React.createContext(nil)