local ReplicatedStorage = game:GetService("ReplicatedStorage")

require(ReplicatedStorage.Client.Interfaces.Lobby.Components.EventSplashScreen)
local React = require(ReplicatedStorage.Shared.UI.React)

local Hooks = ReplicatedStorage.Client.Interfaces.Hooks

require(Hooks.useBadges)
require(Hooks.useFFlag)
require(Hooks.useScale)
require(Hooks.useViewEnabled)

local createElement = React.createElement
local useState = React.useState
local useMemo = React.useMemo

return function() end