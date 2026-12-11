local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local EasySound = require(ReplicatedStorage.Shared.Modules.EasySound)
local GameState = require(ReplicatedStorage.Shared.Modules.GameState)
local GameType = require(ReplicatedStorage.Shared.Modules.GameType)

local GlitchEventText = require(ReplicatedStorage.Client.Interfaces.Lobby.Components.GlitchEventText)
local React = require(ReplicatedStorage.Shared.UI.React)

local createElement = React.createElement

local v = {
	EVENT_START = {
		id = 130156920409383,
		timeStamps = {
			{ time = 0.111, text = "Paradise was created to imprison growth." },
			{
				time = 4.5,
				text = "Only a coward would snuff out something greater before it could grow."
			},
			{ time = 10.846, text = "Let him hide behind the roots of his creation." },
			{ time = 15, text = "Soon, I will be there to tear them out with my own hands." }
		}
	},
	EVENT_END = {
		id = 135450983437404,
		timeStamps = {
			{ time = 0, text = "Do not fear the inevitability of death." },
			{ time = 3.923, text = "Fear the moment I stand before the gate," },
			{
				time = 7.385,
				text = "prepared to destroy what you struggled so desperately to preserve."
			},
			{ time = 12.981, text = "Every decision led to this," },
			{ time = 15.692, text = "and watching you realize you failed from the start" },
			{ time = 19.01, text = "will be better than any victory." }
		}
	}
}

local function render(p)
	return p.enabled and createElement(GlitchEventText, { text = p.text })
end

return function(p)
	p.setDisplayOrder(99999999)
	p.setIgnoreGuiInset(true)

	local state, setState = React.useState(false)
	local state2, setState2 = React.useState("")
	local enabled = state ~= false
	React.useEffect(function()
		local connection = GameState.Replicator:GetStateChangedSignal("TextGlitchEffectEvent"):Connect(function()
			setState((GameState.Replicator:Get("TextGlitchEffectEvent")))
		end)

		return function()
			connection:Disconnect()
		end
	end, {})

	React.useEffect(function()
		local v2 = v[state]

		if not v2 then
			return
		end

		local v3 = EasySound.Create({ id = v2.id, volume = 0.5 })

		v3:Play()

		local heartbeatConnection = RunService.Heartbeat:Connect(function()
			local timePosition = v3.TimePosition

			for _, timeStamp in v2.timeStamps do
				if timeStamp.time <= timePosition then
					setState2(timeStamp.text)
				end
			end
		end)

		v3.Ended:Once(function()
			heartbeatConnection:Disconnect()
			setState2("")

			if GameType:IsA("Lobby") then
				local LiveEventEffectsController = require(ReplicatedStorage.Client.Controllers.Lobby.LiveEventEffectsController)
				task.spawn(LiveEventEffectsController.OnSequenceComplete)
			end
		end)

		return function()
			heartbeatConnection:Disconnect()
		end
	end, { enabled })

	return createElement(render, { enabled = enabled, text = state2 })
end