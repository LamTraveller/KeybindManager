--- Example: put KeybindManager in ReplicatedStorage and this in StarterPlayerScripts.
local replicatedStorage = game:GetService("ReplicatedStorage")
local keybindManager = require(replicatedStorage.KeybindManager)

keybindManager.Init()

-- Listen by action name, not by key
keybindManager.signal:Connect(function(actionName: string, inputState: Enum.UserInputState)
	if inputState ~= Enum.UserInputState.Begin then
		return
	end

	if actionName == "Wave" then
		print("Wave pressed")
	elseif actionName == "Sprint" then
		print("Sprint pressed")
	end
end)

-- Mobile players get an on-screen Sprint button
keybindManager.SetTouchButton("Sprint", true)

-- Change a key at runtime, the old key stops working right away
keybindManager.Rebind("Wave", Enum.KeyCode.G)

-- Turn emotes off while a menu is open, and back on when it closes
keybindManager.SetEnabled("Wave", false)
keybindManager.SetEnabled("Wave", true)

-- Save keybinds as strings, load them back next session
local saved = keybindManager.Export()
keybindManager.Load(saved)
