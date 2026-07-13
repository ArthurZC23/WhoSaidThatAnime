local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ComposedKey = require(ReplicatedStorage.TableUtils.ComposedKey)
local Mod = require(ComposedKey.getAsync(ReplicatedStorage, { "Sherlocks", "Shared", "Mod" }))
local SignalE = Mod:find({ "Signal", "Event" })

local module = {}

function module.createSignals()
	local signals = {}

	signals.events = {
		startChooseCollectableToMutate = SignalE.new(),
		selectCollectableToMutate = SignalE.new(),
		finishChooseCollectableToMutate = SignalE.new(),
	}

	local events = signals.events

	signals.bindedToAction = {
		startChooseCollectableToMutate = {
			events.startChooseCollectableToMutate,
		},
		selectCollectableToMutate = {
			events.selectCollectableToMutate,
		},
		finishChooseCollectableToMutate = {
			events.finishChooseCollectableToMutate,
		},
	}

	return signals
end

return module
