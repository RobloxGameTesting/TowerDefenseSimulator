local NewMatchmaking = {}

for k, v in _G[script].import(script, script, "client") or {} do
	NewMatchmaking[k] = v
end

return NewMatchmaking