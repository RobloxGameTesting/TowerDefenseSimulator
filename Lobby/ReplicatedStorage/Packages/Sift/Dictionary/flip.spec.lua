return function()
	local flip = require(script.Parent.flip)

	it("should return a flipped dictionary", function()
		local v = flip({ hello = "roblox", goodbye = "world" })

		expect(v).to.be.a("table")

		expect(v.world).to.equal("goodbye")
		expect(v.roblox).to.equal("hello")
	end)
end