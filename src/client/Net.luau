-- The connection to the server, and the latest profile it sent (Net.Data: Sheets, upgrade Levels/Costs, Best, Eggs).
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local Net = {
	Remotes = remotes,
	Data = nil, -- the latest profile. (Net.Profile is the RemoteEvent.)
	ProfileChanged = Instance.new("BindableEvent"),
}

for _, name in { "Request", "Profile", "Charge", "Roll", "Result", "Toast" } do
	Net[name] = remotes:WaitForChild(name)
end

-- Ask the server to do something. Always returns a table (never errors).
function Net.Ask(action, ...)
	local ok, result = pcall(Net.Request.InvokeServer, Net.Request, action, ...)
	if not ok or type(result) ~= "table" then
		return { Ok = false, Error = "Couldn't reach the server, try again." }
	end
	return result
end

Net.Profile.OnClientEvent:Connect(function(profile)
	Net.Data = profile
	Net.ProfileChanged:Fire(profile)
end)

-- ask for our profile once everything is listening (Main calls this)
function Net.Hello()
	task.spawn(Net.Ask, "Hello")
end

return Net
