local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage.Packages
local Quill = Packages.Quill
local module = require(Quill)

module.init({
	sounds = { dialogBlip = "rbxassetid://123456789" },
	dependencies = {
		Charm = Packages.Charm,
		Promise = Packages.Promise,
		React = Packages.React,
		ReactFlow = Packages.ReactFlow,
		ReactRoblox = Packages.ReactRoblox
	}
})

module.start()

return nil