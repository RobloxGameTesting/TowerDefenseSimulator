local CutscenePlaybackGate = {}
CutscenePlaybackGate.__index = CutscenePlaybackGate

function CutscenePlaybackGate.new()
	return (setmetatable({ interrupts = {}, pending = {} }, CutscenePlaybackGate))
end

function CutscenePlaybackGate.RegisterInterrupt(p, callback)
	p.interrupts[callback] = true
	return function()
		p.interrupts[callback] = nil
	end
end

function CutscenePlaybackGate:Cancel(p: string?)
	local v = false

	for k in self.pending do
		if not (p == nil or k.name == p) then
			continue
		end

		k.cancelled = true
		v = true
	end

	return v
end

function CutscenePlaybackGate.IsPending(p): boolean
	return next(p.pending) ~= nil
end

function CutscenePlaybackGate:Run(name: string, callback)
	self:Cancel(name)
	local v = { name = name, cancelled = false }
	self.pending[v] = true
	local success, result = pcall(function()
		for k in table.clone(self.interrupts) do
			k()
		end

		if v.cancelled then
			return nil
		end

		return callback(function()
			return v.cancelled
		end)
	end)

	self.pending[v] = nil

	if not success then
		error(result, 0)
	end

	return result
end

return CutscenePlaybackGate