return function()
	local map = require(script.Parent.map)

	it("should return a dictionary where entries are the result of the mapper function", function()
		local v = map({ hello = "roblox", goodbye = "world" }, function(p)
			return p .. "!"
		end)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox!")
		expect(v.goodbye).to.equal("world!")
	end)

	it("should not modify the original dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		map(v, function(p)
			return p .. "!"
		end)

		expect(v).to.be.a("table")

		expect(v.hello).to.equal("roblox")
		expect(v.goodbye).to.equal("world")
	end)
end