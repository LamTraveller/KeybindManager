--!strict
--- Keybind Manager, Does everything.
--- Binds every action in the keybind config with ContextActionService and fires one signal.
--- Other scripts listen to the signal by action name, so they never care which key was pressed.
local module = {}


-- Services --
local contextService = game:GetService("ContextActionService")
local userInputService = game:GetService("UserInputService")

-- Modules --
local goodsignal = require(script.GoodSignal) :: any

-- Types --
export type Profile = { [string]: { [string]: Enum.KeyCode | string } }
export type Settings = { [string]: Profile }

-- Player Related --
local keybindType: string = "Keyboard"
local defaultSettings: Settings = {}
local keybindSettings: Settings = {}
local boundActions: { [string]: Enum.KeyCode } = {}
local disabledActions: { [string]: boolean } = {}
local touchActions: { [string]: boolean } = {}

-- Connections --
local connection = goodsignal.new()
local inputTypeConnection: RBXScriptConnection? = nil

module.signal = connection


--- Turns a key from the config or from saved data into a KeyCode.
--- The config uses Enum.KeyCode.X and saved data uses "X", so both are accepted.
local function ToKeyCode(key: any): Enum.KeyCode?
	if typeof(key) == "EnumItem" and key.EnumType == Enum.KeyCode then
		return key
	end
	if type(key) == "string" then
		local success, keyCode = pcall(function()
			return (Enum.KeyCode :: any)[key]
		end)
		if success then
			return keyCode
		end
	end
	return nil
end

--- None means no key. Older saves and configs use Unknown, which means the same thing.
local function IsUnbound(keyCode: Enum.KeyCode): boolean
	return keyCode.Name == "None" or keyCode.Name == "Unknown"
end

local function DeepCopy<T>(value: T): T
	if type(value) ~= "table" then
		return value
	end
	local copy = {}
	for k, v in value :: any do
		copy[k] = DeepCopy(v)
	end
	return copy :: any
end

--- Fills in actions that exist in the defaults but are missing from saved settings,
--- so players with old saves still get keybinds that were added later.
local function Reconcile(target: { [any]: any }, defaults: { [any]: any })
	for key, value in defaults do
		if target[key] == nil then
			target[key] = DeepCopy(value)
		elseif type(value) == "table" and type(target[key]) == "table" then
			Reconcile(target[key], value)
		end
	end
end

--- Keyboard profile for mouse and keyboard, Controller profile for gamepads.
--- Touch keeps whatever profile was active, touch buttons work on both.
local function GetKeybindType(inputType: Enum.UserInputType): string?
	local name = inputType.Name
	if string.find(name, "^Gamepad") then
		return "Controller"
	end
	if name == "Keyboard" or string.find(name, "^Mouse") then
		return "Keyboard"
	end
	return nil
end


local function FireSignal(actionName: string, inputState: Enum.UserInputState, inputObject: InputObject): Enum.ContextActionResult
	if not disabledActions[actionName] then
		connection:Fire(actionName, inputState, inputObject)
	end
	-- Pass so other actions on the same key still get the input
	return Enum.ContextActionResult.Pass
end

--- Binds one action, unbinding its old key first so rebinding never leaves the old key active.
local function BindAction(actionName: string, keyCode: Enum.KeyCode)
	contextService:UnbindAction(actionName)
	boundActions[actionName] = nil

	if IsUnbound(keyCode) then
		return
	end

	contextService:BindAction(actionName, FireSignal, touchActions[actionName] == true, keyCode)
	if touchActions[actionName] then
		contextService:SetTitle(actionName, actionName)
	end
	boundActions[actionName] = keyCode
end

local function UnbindAll()
	for actionName in boundActions do
		contextService:UnbindAction(actionName)
	end
	table.clear(boundActions)
end

--- Main Function to set up keybinds for the active profile
local function SetUpKeybinds()
	UnbindAll()

	local playerKeybinds = keybindSettings[keybindType]
	if playerKeybinds == nil then
		warn(string.format("No [%s] keybinds found // %s", keybindType, script.Name))
		return
	end

	for _, actions in playerKeybinds do
		if typeof(actions) ~= "table" then
			continue
		end

		for actionName, key in actions do
			local keyCode = ToKeyCode(key)
			if keyCode == nil then
				warn(string.format("Invalid key %s for %s, skipping // %s", tostring(key), actionName, script.Name))
				continue
			end
			-- Shared keys are allowed on purpose: if Vision and Berserk are both on F, both still work
			BindAction(actionName, keyCode)
		end
	end
end


--- Loads a player's saved keybinds. Pass nil to use the defaults.
--- Missing actions are filled in from the defaults.
function module.Load(settings: Settings?)
	keybindSettings = DeepCopy(settings or defaultSettings)
	Reconcile(keybindSettings, defaultSettings)
	SetUpKeybinds()
end

--- Changes the key for one action in the active profile. Returns false if the key or action is invalid.
function module.Rebind(actionName: string, key: Enum.KeyCode | string): boolean
	local keyCode = ToKeyCode(key)
	if keyCode == nil then
		warn(string.format("Invalid key %s for %s // %s", tostring(key), actionName, script.Name))
		return false
	end

	local playerKeybinds = keybindSettings[keybindType]
	if playerKeybinds then
		for _, actions in playerKeybinds do
			if typeof(actions) == "table" and actions[actionName] ~= nil then
				actions[actionName] = keyCode
				BindAction(actionName, keyCode)
				return true
			end
		end
	end

	warn(string.format("No action named %s in the [%s] keybinds // %s", actionName, keybindType, script.Name))
	return false
end

--- Stops an action from firing without unbinding it, for example while a menu is open.
function module.SetEnabled(actionName: string, enabled: boolean)
	disabledActions[actionName] = if enabled then nil else true
end

--- Gives an action an on-screen button on touch devices.
function module.SetTouchButton(actionName: string, enabled: boolean)
	touchActions[actionName] = if enabled then true else nil
	local keyCode = boundActions[actionName]
	if keyCode then
		BindAction(actionName, keyCode)
	end
end

--- Returns the key an action is bound to right now, or nil.
function module.GetKey(actionName: string): Enum.KeyCode?
	return boundActions[actionName]
end

--- Returns every profile with keys as strings, ready to save in a DataStore.
function module.Export(): { [string]: { [string]: { [string]: string } } }
	local export = {}
	for profileName, profile in keybindSettings do
		export[profileName] = {}
		for category, actions in profile do
			export[profileName][category] = {}
			for actionName, key in actions do
				local keyCode = ToKeyCode(key)
				export[profileName][category][actionName] = if keyCode and not IsUnbound(keyCode) then keyCode.Name else "None"
			end
		end
	end
	return export
end


--- Call once on the client. Uses KeybindsConfig unless you pass your own defaults.
function module.Init(defaults: Settings?)
	defaultSettings = DeepCopy(defaults or (require(script.KeybindsConfig) :: any))

	keybindType = GetKeybindType(userInputService:GetLastInputType()) or keybindType
	if userInputService.GamepadEnabled and not userInputService.KeyboardEnabled then
		keybindType = "Controller"
	end

	-- Swap profiles when a player picks up a controller, or goes back to the keyboard
	if inputTypeConnection ~= nil then
		inputTypeConnection:Disconnect()
		inputTypeConnection = nil
	end
	inputTypeConnection = userInputService.LastInputTypeChanged:Connect(function(inputType)
		local newType = GetKeybindType(inputType)
		if newType and newType ~= keybindType then
			keybindType = newType
			SetUpKeybinds()
		end
	end)

	module.Load(nil)
end

return module
