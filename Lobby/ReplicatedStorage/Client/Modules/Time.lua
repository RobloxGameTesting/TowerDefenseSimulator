return function(p)
	return math.floor(math.fmod(p, 3600) / 60), (math.floor((math.fmod(p, 60))))
end