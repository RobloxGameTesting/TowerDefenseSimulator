local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Modules.Signal)

local Mobile = {
	Index = 1,
	IndexChanged = Signal.new(),
	Initialized = false,
	Signals = {
		Run = Signal.new(),
		Emote = Signal.new(),
		Sticker = Signal.new(),
		Communication = Signal.new(),
		Rotate = Signal.new(),
		Trash = Signal.new()
	}
}

Mobile.Buttons = Mobile

function Mobile.Init()
	if Mobile.Initialized then
		return
	end

	Mobile.Initialized = true
end

function Mobile.Enable(p: number)
	Mobile.Index = p
	Mobile.IndexChanged:Fire(p)
end

task.spawn(Mobile.Init)

return Mobile