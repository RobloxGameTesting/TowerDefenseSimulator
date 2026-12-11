local Rain = { map = nil }

function Rain.start(_)
	Rain.map.Rain.Effect.Enabled = true
end

function Rain.rewind(_)
	Rain.map.Rain.Effect.Enabled = false
end

return Rain