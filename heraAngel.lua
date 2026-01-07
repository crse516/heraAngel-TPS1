local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua"))()

local deleted = setmetatable({}, {__mode = "k"})
local keywords = {"Banned", "Walkspeed", "Ban", "AntiCheat", "TayfunAC"}

local function containsKeyword(str)
    for _, word in ipairs(keywords) do
        if str:find(word, 1, true) then
            return true
        end
    end
    return false
end

local function scanAndDestroy(parent)
    for _, obj in ipairs(parent:GetDescendants()) do
        if (obj:IsA("LocalScript") or obj:IsA("ModuleScript") or 
           (obj:IsA("Script") and obj.RunContext == Enum.RunContext.Client)) and not deleted[obj] then
            local ok, source = pcall(function() return obj.Source end)
            if ok and type(source) == "string" and containsKeyword(source) then
                pcall(function() obj:Destroy() end)
                deleted[obj] = true
            end
        end
    end
end

for _, func in ipairs(getgc(true)) do
    if type(func) == "function" and (islclosure(func) or (isluaclosure and isluaclosure(func))) then
        local success, consts = pcall(getconstants, func)
        if success and type(consts) == "table" then
            for _, const in ipairs(consts) do
                if type(const) == "string" and containsKeyword(const) then
                    local ok, env = pcall(getfenv, func)
                    if ok and type(env) == "table" then
                        local scriptRef = rawget(env, "script")
                        if typeof(scriptRef) == "Instance" and not deleted[scriptRef] then
                            if scriptRef:IsA("LocalScript") or scriptRef:IsA("ModuleScript") or 
                               (scriptRef:IsA("Script") and scriptRef.RunContext == Enum.RunContext.Client) then
                                pcall(function() scriptRef:Destroy() end)
                                deleted[scriptRef] = true
                            end
                        end
                    end
                end
            end
        end
    end
end

spawn(function()
    for _, v in ipairs(game:GetDescendants()) do
        scanAndDestroy(v)
    end
    scanAndDestroy(game)
end)

game.DescendantAdded:Connect(function(obj)
    scanAndDestroy(obj)
end)

local mt = getrawmetatable(game)
local oldNamecall = mt.__namecall
setreadonly(mt, false)
mt.__namecall = newcclosure(function(self, ...)
    local method = getnamecallmethod()
    if method == "Kick" and self == game.Players.LocalPlayer then
        return  -- Anti-kick/vote kick bypass
    end
    return oldNamecall(self, ...)
end)
setreadonly(mt, true)

local oldindex = mt.__index
mt.__index = newcclosure(function(self, b)
    if b == "WalkSpeed" then return 22 end  -- Walkspeed bypass
    return oldindex(self, b)
end)

-- Enhanced anti-cheat bypass (for Tayfun 2026 updates)
local function enhancedAnticheatBypass()
    local deleted = {}
    local found = false
    for _, func in ipairs(getgc(true)) do
        if typeof(func) == "function" and (islclosure(func) or (isluaclosure and isluaclosure(func))) then
            local success, consts = pcall(getconstants, func)
            if success and typeof(consts) == "table" then
                for _, const in ipairs(consts) do
                    if typeof(const) == "string" and (const:find("Banned") or const:find("Walkspeed") or const:find("Tayfun")) then
                        local ok, env = pcall(getfenv, func)
                        if ok and typeof(env) == "table" then
                            local scriptRef = rawget(env, "script")
                            if typeof(scriptRef) == "Instance" and not deleted[scriptRef] then
                                scriptRef:Destroy()
                                deleted[scriptRef] = true
                                found = true
                            end
                        end
                    end
                end
            end
        end
    end
    return found
end

enhancedAnticheatBypass()  -- Run on load

local Window = Library:CreateWindow({
    Title = "heraAngel - TPS Ultimate Soccer",
    Footer = "heraAngel | Bypasses Tayfun 2026 AC | v1.0",
    Icon = 12140499119,
    NotifySide = "Right",
})

local Tabs = {
    Reach = Window:AddTab("Reach", "zap"),
    Reacts = Window:AddTab("Reacts", "star"),
    Teleporter = Window:AddTab("Teleporter", "navigation"),
    Misc = Window:AddTab("Misc", "fingerprint"),
    DelayReducer = Window:AddTab("Delay Reducer", "timer"),
}

-- Services and Config
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Config = {
    TPSBall = nil,
    ReachEnabled = false,
    ReachDistance = 3,
    LegSettings = {Right = true, Left = true},
    HeadReachEnabled = false,
    HeadReachDistance = 5,
    ChestReachEnabled = false,
    ChestReachDistance = 5,
    Notifications = true,
    DelayReducerEnabled = false,
    AntiVoteKickEnabled = true,  -- Always on, but toggle in UI
}

local character, humanoidRootPart

local function getCharacter()
    character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    humanoidRootPart = character:WaitForChild("HumanoidRootPart")
end

getCharacter()
LocalPlayer.CharacterAdded:Connect(getCharacter)

local function GetTPSBall()
    local ballNames = {"TPS", "PSoccerBall", "SoccerBall", "Ball", "Football"}
    for _, name in ipairs(ballNames) do
        local tpsSystem = workspace:FindFirstChild("TPSSystem")
        if tpsSystem then
            local ball = tpsSystem:FindFirstChild(name)
            if ball and ball:IsA("BasePart") then return ball end
        end
        local practice = workspace:FindFirstChild("Practice")
        if practice then
            for _, obj in pairs(practice:GetChildren()) do
                if obj.Name == name and obj:IsA("BasePart") then return obj end
            end
        end
        local ball = workspace:FindFirstChild(name)
        if ball and ball:IsA("BasePart") then return ball end
    end
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Part") and (obj.Name:lower():find("ball") or obj.Name:lower():find("tps")) then return obj end
    end
    return nil
end

-- Firetouch Execution
local function ExecuteReach(partName, distance)
    local ball = GetTPSBall()
    if not ball or not character then return end
    local part = character:FindFirstChild(partName) or character:FindFirstChild(partName:gsub(" ", ""))
    if not part then return end
    local dist = (ball.Position - part.Position).Magnitude
    if dist > distance then return end
    pcall(function()
        firetouchinterest(part, ball, 0)
        task.wait(0.01)
        firetouchinterest(part, ball, 1)
    end)
end

RunService.RenderStepped:Connect(function()
    if Config.ReachEnabled then
        if Config.LegSettings.Right then ExecuteReach("Right Leg", Config.ReachDistance) end
        if Config.LegSettings.Left then ExecuteReach("Left Leg", Config.ReachDistance) end
    end
    if Config.HeadReachEnabled then ExecuteReach("Head", Config.HeadReachDistance) end
    if Config.ChestReachEnabled then ExecuteReach("UpperTorso", Config.ChestReachDistance) end  -- For R15; adjust if R6
end)

-- Reach Tab
local ReachGroup = Tabs.Reach:AddLeftGroupbox("Leg Reach")
ReachGroup:AddToggle("EnableReach", {Text = "Enable Leg Reach", Default = false, Callback = function(v) Config.ReachEnabled = v end})
ReachGroup:AddSlider("ReachDist", {Text = "Reach Distance", Default = 3, Min = 1, Max = 10, Rounding = 1, Suffix = "studs", Callback = function(v) Config.ReachDistance = v end})
ReachGroup:AddToggle("RightLeg", {Text = "Right Leg", Default = true, Callback = function(v) Config.LegSettings.Right = v end})
ReachGroup:AddToggle("LeftLeg", {Text = "Left Leg", Default = true, Callback = function(v) Config.LegSettings.Left = v end})

local HeadChestGroup = Tabs.Reach:AddRightGroupbox("Head/Chest Reach")
HeadChestGroup:AddToggle("HeadReach", {Text = "Enable Head Reach", Default = false, Callback = function(v) Config.HeadReachEnabled = v end})
HeadChestGroup:AddSlider("HeadDist", {Text = "Head Distance", Default = 5, Min = 1, Max = 10, Rounding = 1, Suffix = "studs", Callback = function(v) Config.HeadReachDistance = v end})
HeadChestGroup:AddToggle("ChestReach", {Text = "Enable Chest Reach", Default = false, Callback = function(v) Config.ChestReachEnabled = v end})
HeadChestGroup:AddSlider("ChestDist", {Text = "Chest Distance", Default = 5, Min = 1, Max = 10, Rounding = 1, Suffix = "studs", Callback = function(v) Config.ChestReachDistance = v end})

-- Reacts Tab
local ReactsGroup = Tabs.Reacts:AddLeftGroupbox("Player Reacts")
local function setReact(vel)
    local ball = GetTPSBall()
    if ball then ball.Velocity = Vector3.new(vel, vel, vel) end
end
ReactsGroup:AddButton("Tenho (Fast React)", function() setReact(2.5) end)
ReactsGroup:AddButton("Dreelov (Lightspeed React)", function() setReact(3.0) end)
ReactsGroup:AddButton("Sourenos (Smooth React)", function() setReact(1.8) end)

-- Teleporter Tab
local TeleGroup = Tabs.Teleporter:AddLeftGroupbox("Teleports")
TeleGroup:AddButton("Green Side", function() if humanoidRootPart then humanoidRootPart.CFrame = CFrame.new(0, 175, 179) end end)
TeleGroup:AddButton("Blue Side", function() if humanoidRootPart then humanoidRootPart.CFrame = CFrame.new(0.4269, 175.29, 377.40) end end)

-- Misc Tab
local MiscGroup = Tabs.Misc:AddLeftGroupbox("Utilities")
MiscGroup:AddToggle("AntiVoteKick", {Text = "Anti Vote Kick", Default = true, Callback = function(v) Config.AntiVoteKickEnabled = v end})  -- Already hooked, toggle for UI

-- Delay Reducer Tab
local DelayGroup = Tabs.DelayReducer:AddLeftGroupbox("Delay Minimizer")
DelayGroup:AddLabel("Sets replication lag to 0 for max sync.")
DelayGroup:AddToggle("EnableDelayReducer", {Text = "Enable", Default = false, Callback = function(v) 
    Config.DelayReducerEnabled = v 
    game:GetService("NetworkSettings").IncomingReplicationLag = v and 0 or 0.1 
end})

Library:Notify({Title = "heraAngel Loaded", Content = "Script ready! Bypassed Tayfun 2026 AC.", Duration = 5})
