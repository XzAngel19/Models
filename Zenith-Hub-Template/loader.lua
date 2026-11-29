-- Zenith Hub GUI Template | Remote executor loader.
local url = "https://raw.githubusercontent.com/XzAngel19/Models/arena/cbc36148-models/Zenith-Hub-Template/ZenithHubTemplate.lua"
local source = game:HttpGet(url, true)
local chunk, compileError = loadstring(source, "ZenithHubTemplate")
if not chunk then
	error("[Zenith Hub Template] Compile failed: " .. tostring(compileError), 0)
end
return chunk()
