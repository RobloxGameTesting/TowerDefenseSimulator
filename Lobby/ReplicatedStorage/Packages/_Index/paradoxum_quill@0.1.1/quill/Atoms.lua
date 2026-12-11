local Dependencies = require(script.Parent.Dependencies)
local atom = Dependencies.get("Charm").atom

return { currentNpcId = atom(nil), inDialogMode = atom(false) }