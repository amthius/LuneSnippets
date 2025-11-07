local STUDIO_FILE_PATH = ""
local EXPORT_LOCATIONS = {
    "ReplicatedStorage",
    "ServerScriptService"
}

local fs = require("@lune/fs")
local roblox = require("@lune/roblox")

local file = fs.readFile(STUDIO_FILE_PATH)
local game = roblox.deserializePlace(file)

-- accessing `Enum` can only be done through roblox; also gives type errors so rip.
local r_api = roblox :: any

if fs.isDir("exported") then
    fs.removeDir("exported")
end

fs.writeDir("exported")
fs.writeDir("exported/src")

local function export_scripts(location, path: string)
    for _, item in location:GetChildren() do

        if item:IsA("Folder") then
            local folder_path = path .. "/" .. item.Name
      			fs.writeDir(folder_path)
      			export_scripts(item, folder_path)
        elseif item:IsA("ModuleScript") or item:IsA("LocalScript") then
            local has_children = #item:GetChildren() > 0
            if has_children then
                local module_folder = path .. "/" .. item.Name
                fs.writeDir(module_folder)
                fs.writeFile(module_folder .. "/init.luau", item.Source)
                export_scripts(item, module_folder)
            else
                fs.writeFile(path .. "/" .. item.Name .. ".luau", item.Source)
            end
        elseif item:IsA("Script") then
            local has_children = #item:GetChildren() > 0
            local run_context = if item.RunContext == r_api.Enum.RunContext.Client then ".client.luau" else ".server.luau"

            if has_children then
                local module_folder = path .. "/" .. item.Name
                fs.writeDir(module_folder)
                fs.writeFile(module_folder .. "/init.luau", item.Source)
                export_scripts(item, module_folder)
            else
                fs.writeFile(path .. "/" .. item.Name .. run_context, item.Source)
            end
        end
    end
end

for i = 1, #EXPORT_LOCATIONS do
    local location = game:GetService(EXPORT_LOCATIONS[i])
    export_scripts(location, "exported/src/"..location.Name)
end
