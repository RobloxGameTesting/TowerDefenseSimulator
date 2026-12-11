return function()
	local freezeDeep = require(script.Parent.freezeDeep)

	it("should return a read-only copy of the given dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		local v2 = freezeDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("roblox")
		expect(v2.goodbye).to.equal("world")

		expect(function()
			v2.hello = "world"
		end).to.throw()
	end)

	it("should freeze nested dictionaries", function()
		local v = {
			hello = "roblox",
			goodbye = { world = "goodbye" }
		}

		local v2 = freezeDeep(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("roblox")

		expect(v2.goodbye).to.be.a("table")
		expect(v2.goodbye).never.to.equal(v.goodbye)

		expect(v2.goodbye.world).to.equal("goodbye")

		expect(function()
			v2.hello = "world"
		end).to.throw()

		expect(function()
			v2.goodbye.world = "hello"
		end).to.throw()
	end)
end