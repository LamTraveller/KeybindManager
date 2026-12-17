--!nocheck
--- Keybind Manager, Does everything.
local module = {
	_LoadOrder = 2.1,
	_Nickname = "KeybindManager",
}


-- Services --
local contextService
local replicatedStorage
local userInputService

-- Modules --
local keybindsConfig
local goodsignal

-- Player Related --
local keybindType:string = "Keyboard"
local keybindSettings = {}
local playerKeybinds = {}

-- Events --
local clientLoadEvent: RemoteEvent

-- Connections --
local connection:RBXScriptSignal
local respawnConnection:RBXScriptConnection


--[[local function SetUpEmotes(playerKeybinds)
	local success, errorMessage = pcall(function()
		local boundKeys = {}
		local keybindsToUse = playerKeybinds.Animation
		for keyname, keybindDetails in pairs(keybindsToUse) do
			if keybindDetails == "Unknown" then
				warn("Keybind for " .. keyname .. " is set to Unknown. Skipping.")
				continue
			end
			if boundKeys[keybindDetails] then
				warn("Key " .. tostring(keybindDetails) .. " already bound for emotes. Skipping duplicate.")
				continue
			end
			-- Bind the action to the keybind
			if EmoteFolder:FindFirstChild(keyname) == nil then
				warn("Emote " .. keyname .. " not found in EmoteFolder. Skipping.")
				continue
			end
			boundKeys[keybindDetails] = true
			-- Bind the action to the keybind
			contextService:BindAction(
				"Animation"..keyname,
				Emotes.onKeyPress,
				false,
				Enum.KeyCode[keybindDetails]
			)
			print("Bound keybind: " .. keyname .. " to " .. keybindDetails)
		end
	end)
	if not success then
		warn("Failed to set up default keybinds for emotes: ", errorMessage)
	else
		print("Default keybinds set up successfully.")
	end
end]]


function FireSignal(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject)
	--print("Keybind pressed: " .. inputObject.KeyCode.Name)
	connection:Fire(actionName, inputState, inputObject)
	--print("keybindhandler fired!")
	return Enum.ContextActionResult.Pass
end

--- Main Function to set up keybinds for emotes
function SetUpKeybinds(playerKeybinds)
	local boundKeys = {}
	--print(string.format("Keybinds [%s] to set up: ", tostring(keybindType)), playerKeybinds)
	
	for object, array in pairs(playerKeybinds) do
		if typeof(array) ~= "table" then
			continue
		end

		for keyactionname, keybindstring in pairs(array) do
			--print(keyactionname, keybindstring)
			if keybindstring == "Unknown" then
				--warn(string.format("Keybind for " .. keyactionname .. " is set to Unknown. Skipping // [%s]", script.Name))
				continue
			end
			--COMMENTED THIS OUT BECAUSE IF YOU HAVE VISION ON F AND BERSERK ON F, BERSERK WONT WORK
			--[[  if boundKeys[keybindstring] then
                print(
                    "keybind for "
                        .. keyactionname
                        .. " is already bound to "
                        .. boundKeys[keybindstring]
                        .. " skipping.."
                )
                continue
            end]]

			if boundKeys[keybindstring] == nil then boundKeys[keybindstring] = {} end
			boundKeys[keybindstring] = table.insert(boundKeys[keybindstring], keyactionname)
			contextService:BindAction(keyactionname, FireSignal, false, Enum.KeyCode[keybindstring])
		end
	end
end


function module.Init()
	--print(string.format("Initializing [%s]", script.Name))

	contextService = game:GetService("ContextActionService")
	replicatedStorage = game:GetService("ReplicatedStorage")
	userInputService = game:GetService("UserInputService")

	clientLoadEvent = replicatedStorage.Assets.Events.ClientLoadEvent

	keybindsConfig = require(script.KeybindsConfig)
	goodsignal = require(replicatedStorage.Packages.goodsignal)
	connection = goodsignal.new()
	module.signal = connection


	if respawnConnection ~= nil then respawnConnection:Disconnect() respawnConnection = nil end
	respawnConnection = clientLoadEvent.OnClientEvent:Connect(function(data, request)
		if request == "Load" then
			--print(string.format("Noticed connection for player (Load) // %s", script.Name))
			keybindSettings = data["Settings"]["Keybinds"]
			
			if userInputService.GamepadEnabled and not userInputService.KeyboardEnabled then
				keybindType = "Controller"
			end

			if keybindSettings then
				if respawnConnection ~= nil then respawnConnection:Disconnect() respawnConnection = nil end
				
			else
				keybindSettings = keybindsConfig
			end
			
			playerKeybinds = keybindSettings[keybindType]
			warn("Keybinds settings are: ", keybindSettings)
			warn("Player keybinds are: ", playerKeybinds)
			
			SetUpKeybinds(playerKeybinds)
		end
	end)
end

return module
