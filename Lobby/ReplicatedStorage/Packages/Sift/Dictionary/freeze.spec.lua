return function()
	local freeze = require(script.Parent.freeze)

	it("should return a read-only copy of the given dictionary", function()
		local v = { hello = "roblox", goodbye = "world" }

		local v2 = freeze(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("roblox")
		expect(v2.goodbye).to.equal("world")

		expect(function()
			v2.hello = "world"
		end).to.throw()
	end)

	it("should not freeze nested dictionaries", function()
		local v = {
			hello = "roblox",
			goodbye = { world = "goodbye" }
		}

		local v2 = freeze(v)

		expect(v2).to.be.a("table")
		expect(v2).never.to.equal(v)

		expect(v2.hello).to.equal("roblox")
		expect(v2.goodbye).to.be.a("table")
		expect(v2.goodbye).to.equal(v.goodbye)

		expect(v2.goodbye.world).to.equal("goodbye")

		expect(function()
			v2.hello = "world"
		end).to.throw()

		expect(function()
			v2.goodbye.world = "hello"
		end).never.to.throw()
	end)
end