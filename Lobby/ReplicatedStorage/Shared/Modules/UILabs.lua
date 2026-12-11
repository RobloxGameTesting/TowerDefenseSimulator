local RunService = game:GetService("RunService")

local isRunning = RunService:IsRunning()
local isStudio = RunService:IsStudio()

local function getEnv()
	if isRunning or not isStudio then
		return nil
	end

	return getfenv().__hotreload_env_global_injection__
end

local UILabs = {}

function UILabs.isStory(): boolean
	return getEnv() ~= nil
end

UILabs.getEnv = getEnv

function UILabs.getPlugin()
	local env = getEnv()
	return env and env.Plugin
end

function UILabs.getPluginWidget()
	local env = getEnv()
	return env and env.Widget
end

function UILabs.getStoryJanitor()
	local env = getEnv()
	return env and env.StoryJanitor
end

return UILabs