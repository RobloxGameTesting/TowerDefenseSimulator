local parent = script.Parent.Parent
require(parent.PubTypes)

return { dependencySet = nil, initialisedStack = {}, initialisedStackSize = 0 }