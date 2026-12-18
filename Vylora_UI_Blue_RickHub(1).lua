--[[
    Vylora UI - FULL EXAMPLE
    by SeniorHub.cc

    (Loadstring ada di bagian bawah / file ini sendiri contoh full-nya)
]]

local Library = loadstring(game:HttpGet("https://pastefy.app/QpyE3ote/raw"))()

local Window = Library:CreateWindow({
    Title = "Vylora",
    Logo = "rbxthumb://type=Asset&id=111120497195378&w=420&h=420", -- RickHub icon
    Theme = "Blue",
    Accent = Color3.fromRGB(35, 125, 255),
    AccentColor = Color3.fromRGB(35, 125, 255),
    -- Logo = "vylora", -- default: logo V (drawn). Bisa juga icon name / asset id (123456) / "rbxassetid://123456" / URL
    Size = Vector2.new(714, 588),
    MenuKey = Enum.KeyCode.F,
    ShowBinds = true,
})

-- =========================================================
-- TABS (semua tab punya icon frame/background rounded)
-- =========================================================
local MainTab      = Window:AddTab({Name = "Main",      Icon = "home",          Category = "GENERAL"})
local VisualTab    = Window:AddTab({Name = "Visuals",   Icon = "eye",           Category = "GENERAL"})
local PlayerTab    = Window:AddTab({Name = "Player",    Icon = "user-round",    Category = "PLAYER"})
local MiscTab      = Window:AddTab({Name = "Misc",      Icon = "zap",           Category = "PLAYER"})
local SettingsTab  = Window:AddTab({Name = "Settings",  Icon = "settings"})

-- =========================================================
-- MAIN TAB
-- =========================================================
local MainLeft = MainTab:AddSection({Name = "Main Features", Side = "Left"})

MainLeft:AddToggle({
    Text = "Enable Script",
    Flag = "main_enable",
    Default = true,
    Callback = function(v)
        print("[Main] Enable Script:", v)
    end
})

MainLeft:AddSlider({
    Text = "WalkSpeed",
    Flag = "walkspeed",
    Min = 16,
    Max = 300,
    Default = 16,
    Suffix = "",
    Callback = function(v)
        local plr = game:GetService("Players").LocalPlayer
        local char = plr and plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.WalkSpeed = v end
    end
})

MainLeft:AddSlider({
    Text = "JumpPower",
    Flag = "jumppower",
    Min = 50,
    Max = 500,
    Default = 50,
    Suffix = "",
    Callback = function(v)
        local plr = game:GetService("Players").LocalPlayer
        local char = plr and plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then
            hum.UseJumpPower = true
            hum.JumpPower = v
        end
    end
})

MainLeft:AddDropdown({
    Text = "Mode",
    Flag = "main_mode",
    Items = {"Safe", "Normal", "Aggressive", "Custom"},
    Default = "Normal",
    Callback = function(v)
        print("[Main] Mode:", v)
    end
})

MainLeft:AddTextbox({
    Text = "Target Name",
    Flag = "target_name",
    Placeholder = "Masukkan nama player...",
    Default = "",
    Callback = function(v)
        print("[Main] Target:", v)
    end
})

MainLeft:AddKeybind({
    Text = "Toggle Script",
    Flag = "main_keybind",
    Default = Enum.KeyCode.RightShift,
    Callback = function(v)
        print("[Main] Keybind:", v)
    end
})

MainLeft:AddButton({
    Text = "Reset Character",
    Icon = "rotate-ccw",
    Callback = function()
        local plr = game:GetService("Players").LocalPlayer
        local char = plr and plr.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if hum then hum.Health = 0 end
    end
})

local MainRight = MainTab:AddSection({Name = "Quick Actions", Side = "Right"})

MainRight:AddLabel({Text = "Contoh semua komponen UI Vylora.", Muted = true})
MainRight:AddSeparator()

MainRight:AddButtons({
    Items = {
        {Text = "Notify", Icon = "bell", Callback = function()
            Window:Notify({Title = "Info", Text = "Ini contoh notifikasi.", Icon = "bell"})
        end},
        {Text = "Confirm", Icon = "circle-check", Callback = function()
            Window:Confirm("Konfirmasi", "Lanjutkan aksi ini?", function(yes)
                Window:Notify({
                    Title = yes and "OK" or "Batal",
                    Text = yes and "Kamu memilih lanjut." or "Aksi dibatalkan.",
                    Icon = yes and "check" or "x"
                })
            end)
        end}
    }
})

MainRight:AddButton({
    Text = "Copy Game JobId",
    Icon = "copy",
    Callback = function()
        if type(setclipboard) == "function" then
            setclipboard(game.JobId)
            Window:Notify({Title = "Copied", Text = "JobId disalin.", Icon = "check"})
        else
            Window:Notify({Title = "JobId", Text = tostring(game.JobId), Icon = "info"})
        end
    end
})

MainRight:AddSegmented({
    Text = "Profile",
    Flag = "main_profile",
    Items = {"Legit", "Rage", "Safe"},
    Default = "Legit",
    Callback = function(v)
        print("[Main] Profile:", v)
    end
})

MainRight:AddColor({
    Text = "Accent Preview",
    Flag = "main_color_preview",
    Default = Color3.fromRGB(35, 125, 255),
    Callback = function(c)
        print("[Main] Color:", c)
    end
})

-- =========================================================
-- VISUALS TAB
-- =========================================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local VisualLeft = VisualTab:AddSection({Name = "Player ESP", Side = "Left"})
local visualEnabled = false
local healthEnabled = false
local distanceEnabled = false
local inventoryEnabled = false
local maxDistance = 1000
local espColor = Color3.fromRGB(255, 80, 80)
local playerTags = {}
local playerWatchers = {}
local droppedTags = {}
local droppedEnabled = false

local function clearTag(player)
    local tag = playerTags[player]
    if tag then tag:Destroy(); playerTags[player] = nil end
end

local function collectTools(player)
    local names = {}
    local backpack = player:FindFirstChildOfClass("Backpack")
    if backpack then
        for _, item in ipairs(backpack:GetChildren()) do
            if item:IsA("Tool") then table.insert(names, item.Name) end
        end
    end
    local character = player.Character
    if character then
        for _, item in ipairs(character:GetChildren()) do
            if item:IsA("Tool") then table.insert(names, item.Name) end
        end
    end
    return names
end

local function updatePlayerTag(player)
    if player == LocalPlayer then return end
    local character = player.Character
    local head = character and character:FindFirstChild("Head")
    local humanoid = character and character:FindFirstChildOfClass("Humanoid")
    if not head or not humanoid then clearTag(player); return end
    if not visualEnabled and not inventoryEnabled then clearTag(player); return end
    if playerTags[player] and playerTags[player].Parent ~= head then clearTag(player) end
    local gui = playerTags[player]
    if not gui then
        gui = Instance.new("BillboardGui")
        gui.Name = "Vylora_PlayerInfo"
        gui.Adornee = head
        gui.Size = UDim2.fromOffset(220, 54)
        gui.StudsOffset = Vector3.new(0, 0.3, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = maxDistance
        local label = Instance.new("TextLabel")
        label.Name = "Info"
        label.BackgroundTransparency = 1
        label.Size = UDim2.fromScale(1, 1)
        label.Font = Enum.Font.RobotoMono
        label.TextSize = 13
        label.TextColor3 = Color3.new(1,1,1)
        label.TextStrokeColor3 = Color3.new(0,0,0)
        label.TextStrokeTransparency = 0
        label.TextWrapped = true
        label.Parent = gui
        gui.Parent = head
        playerTags[player] = gui
    end
    local root = character:FindFirstChild("HumanoidRootPart")
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local lines = {}
    if visualEnabled then
        table.insert(lines, player.Name)
        if healthEnabled then table.insert(lines, string.format("HP: %d/%d", math.floor(humanoid.Health), math.floor(humanoid.MaxHealth))) end
        if distanceEnabled and root and myRoot then table.insert(lines, string.format("%dm", math.floor((root.Position-myRoot.Position).Magnitude))) end
    end
    if inventoryEnabled then
        local tools = collectTools(player)
        table.insert(lines, "Items: " .. (#tools > 0 and table.concat(tools, ", ") or "None"))
    end
    local label = gui:FindFirstChild("Info")
    if label then
        label.Text = table.concat(lines, "\n")
        label.TextColor3 = espColor
    end
    gui.MaxDistance = maxDistance
end

local function watchPlayer(player)
    if player == LocalPlayer then return end
    if playerWatchers[player] then playerWatchers[player]:Disconnect() end
    playerWatchers[player] = player.CharacterAdded:Connect(function(char)
        task.wait(0.25)
        if char.Parent then updatePlayerTag(player) end
    end)
    if player.Character then updatePlayerTag(player) end
end

local function refreshPlayerTags()
    for _, player in ipairs(Players:GetPlayers()) do updatePlayerTag(player) end
end

VisualLeft:AddToggle({Text="Name ESP", Flag="esp_name", Default=false, Callback=function(v)
    visualEnabled = v or healthEnabled or distanceEnabled
    if not v and not healthEnabled and not distanceEnabled then
        for player in pairs(playerTags) do if not inventoryEnabled then clearTag(player) end end
    else refreshPlayerTags() end
end})
VisualLeft:AddToggle({Text="Health ESP", Flag="esp_health", Default=false, Callback=function(v)
    healthEnabled = v; visualEnabled = visualEnabled or v
    if not v and not healthEnabled and not distanceEnabled then visualEnabled = false end
    refreshPlayerTags()
end})
VisualLeft:AddToggle({Text="Distance ESP", Flag="esp_distance_toggle", Default=false, Callback=function(v)
    distanceEnabled = v; visualEnabled = visualEnabled or v
    if not v and not healthEnabled and not distanceEnabled then visualEnabled = false end
    refreshPlayerTags()
end})
VisualLeft:AddToggle({Text="Inventory Viewer", Flag="inventory_viewer", Default=false, Callback=function(v)
    inventoryEnabled = v; refreshPlayerTags()
    if not v and not visualEnabled then for player in pairs(playerTags) do clearTag(player) end end
end})
VisualLeft:AddSlider({Text="ESP Max Distance", Flag="esp_max_distance", Min=100, Max=3000, Default=1000, Suffix="m", Callback=function(v)
    maxDistance = v; refreshPlayerTags()
end})
VisualLeft:AddColor({Text="ESP Text Color", Flag="esp_color", Default=Color3.fromRGB(255,80,80), Callback=function(c)
    espColor = c; refreshPlayerTags()
end})
Players.PlayerAdded:Connect(watchPlayer)
Players.PlayerRemoving:Connect(function(player)
    clearTag(player)
    if playerWatchers[player] then playerWatchers[player]:Disconnect(); playerWatchers[player]=nil end
end)
for _, player in ipairs(Players:GetPlayers()) do watchPlayer(player) end

local VisualRight = VisualTab:AddSection({Name = "World & Items", Side = "Right"})
local oldLighting = {Brightness=Lighting.Brightness, ClockTime=Lighting.ClockTime, FogEnd=Lighting.FogEnd, GlobalShadows=Lighting.GlobalShadows}
VisualRight:AddToggle({Text="Fullbright", Flag="fullbright", Default=false, Callback=function(v)
    if v then
        Lighting.Brightness=2; Lighting.ClockTime=14; Lighting.FogEnd=100000; Lighting.GlobalShadows=false
    else
        Lighting.Brightness=oldLighting.Brightness; Lighting.ClockTime=oldLighting.ClockTime
        Lighting.FogEnd=oldLighting.FogEnd; Lighting.GlobalShadows=oldLighting.GlobalShadows
    end
end})
VisualRight:AddSlider({Text="Camera FOV", Flag="camera_fov", Min=70, Max=120, Default=70, Suffix="°", Callback=function(v)
    if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView=v end
end})
VisualRight:AddDropdown({Text="World Time", Flag="world_time", Items={"Morning","Noon","Sunset","Night"}, Default="Noon", Callback=function(v)
    Lighting.ClockTime=({Morning=7,Noon=14,Sunset=18,Night=0})[v] or 14
end})
VisualRight:AddColor({Text="Ambient Color", Flag="ambient_color", Default=Color3.fromRGB(120,120,120), Callback=function(c) Lighting.Ambient=c end})

local function setDroppedVisible(enabled)
    droppedEnabled = enabled
    if not enabled then
        for item, gui in pairs(droppedTags) do if gui then gui:Destroy() end; droppedTags[item]=nil end
    end
end
VisualRight:AddToggle({Text="Dropped Items ESP", Flag="dropped_items_esp", Default=false, Callback=setDroppedVisible})

local function refreshDropped()
    if not droppedEnabled then return end
    local folder = workspace:FindFirstChild("DroppedItems")
    if not folder then return end
    local seen = {}
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA("Model") and not model:GetAttribute("Locked") then
            local part = model:FindFirstChild("PickUpZone") or model.PrimaryPart or model:FindFirstChildWhichIsA("BasePart")
            if part then
                seen[model] = true
                if not droppedTags[model] then
                    local gui = Instance.new("BillboardGui")
                    gui.Name="Vylora_DroppedItem"; gui.Adornee=part; gui.Size=UDim2.fromOffset(180,24)
                    gui.StudsOffset=Vector3.new(0,1.5,0); gui.AlwaysOnTop=true; gui.MaxDistance=1500
                    local label=Instance.new("TextLabel"); label.BackgroundTransparency=1; label.Size=UDim2.fromScale(1,1)
                    label.Font=Enum.Font.RobotoMono; label.TextSize=13; label.TextColor3=Color3.new(1,1,1)
                    label.TextStrokeColor3=Color3.new(0,0,0); label.TextStrokeTransparency=0
                    label.Text=model.Name; label.Parent=gui; gui.Parent=part; droppedTags[model]=gui
                end
            end
        end
    end
    for model, gui in pairs(droppedTags) do
        if not seen[model] or not model.Parent then gui:Destroy(); droppedTags[model]=nil end
    end
end
local visualRefreshClock = 0
RunService.Heartbeat:Connect(function(dt)
    visualRefreshClock = visualRefreshClock + dt
    if visualRefreshClock >= 0.35 then
        visualRefreshClock = 0
        if visualEnabled or inventoryEnabled then refreshPlayerTags() end
        if droppedEnabled then refreshDropped() end
    end
end)

-- =========================================================
-- PLAYER TAB
-- =========================================================
local PlayerLeft = PlayerTab:AddSection({Name="Movement", Side="Left"})
local noclipEnabled, infiniteJumpEnabled = false, false
local noclipConnection
PlayerLeft:AddToggle({Text="Noclip", Flag="noclip", Default=false, Callback=function(v)
    noclipEnabled=v
    if noclipConnection then noclipConnection:Disconnect(); noclipConnection=nil end
    if v then
        noclipConnection=RunService.Stepped:Connect(function()
            local char=LocalPlayer.Character
            if char then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide=false end end end
        end)
    else
        local char=LocalPlayer.Character
        if char then for _, part in ipairs(char:GetDescendants()) do if part:IsA("BasePart") and part.Name~="HumanoidRootPart" then part.CanCollide=true end end end
    end
end})
PlayerLeft:AddToggle({Text="Infinite Jump", Flag="inf_jump", Default=false, Callback=function(v) infiniteJumpEnabled=v end})
UserInputService.JumpRequest:Connect(function()
    if infiniteJumpEnabled then
        local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)
PlayerLeft:AddSlider({Text="WalkSpeed", Flag="player_walkspeed", Min=16, Max=150, Default=16, Callback=function(v)
    local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.WalkSpeed=v end
end})
PlayerLeft:AddSlider({Text="JumpPower", Flag="player_jumppower", Min=50, Max=200, Default=50, Callback=function(v)
    local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.UseJumpPower=true; hum.JumpPower=v end
end})
local PlayerRight = PlayerTab:AddSection({Name="Utilities", Side="Right"})
PlayerRight:AddButton({Text="Rejoin Server", Icon="refresh-cw", Callback=function()
    game:GetService("TeleportService"):Teleport(game.PlaceId, LocalPlayer)
end})
PlayerRight:AddButton({Text="Copy JobId", Icon="copy", Callback=function()
    if type(setclipboard)=="function" then setclipboard(game.JobId); Window:Notify({Title="Copied",Text="JobId copied.",Icon="check"})
    else Window:Notify({Title="JobId",Text=tostring(game.JobId),Icon="info"}) end
end})
PlayerRight:AddTextbox({Text="Spectate Player", Flag="spectate_player", Placeholder="Player name...", Default="", Callback=function(value)
    local target
    for _, p in ipairs(Players:GetPlayers()) do if p~=LocalPlayer and p.Name:lower():sub(1,#value)==value:lower() then target=p; break end end
    local cam=workspace.CurrentCamera
    local hum=target and target.Character and target.Character:FindFirstChildOfClass("Humanoid")
    if hum and cam then cam.CameraSubject=hum else
        local own=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if own and cam then cam.CameraSubject=own end
    end
end})

-- =========================================================
-- MISC TAB
-- =========================================================
local MiscLeft = MiscTab:AddSection({Name="General", Side="Left"})
local antiAfkConnection
MiscLeft:AddToggle({Text="Anti AFK", Flag="anti_afk", Default=false, Callback=function(v)
    if antiAfkConnection then antiAfkConnection:Disconnect(); antiAfkConnection=nil end
    if v then
        antiAfkConnection=LocalPlayer.Idled:Connect(function()
            pcall(function() VirtualUser:CaptureController(); VirtualUser:ClickButton2(Vector2.new()) end)
        end)
    end
end})
local autoRejoinConnection
MiscLeft:AddToggle({Text="Auto Rejoin on Disconnect", Flag="auto_rejoin", Default=false, Callback=function(v)
    if autoRejoinConnection then autoRejoinConnection:Disconnect(); autoRejoinConnection=nil end
    if v then
        autoRejoinConnection=game:GetService("TeleportService").TeleportInitFailed:Connect(function(player, result)
            if player==LocalPlayer then task.wait(3); pcall(function() game:GetService("TeleportService"):Teleport(game.PlaceId,LocalPlayer) end) end
        end)
    end
end})
MiscLeft:AddSlider({Text="FPS Cap", Flag="fps_cap", Min=30, Max=240, Default=60, Suffix=" fps", Callback=function(v)
    if type(setfpscap)=="function" then pcall(setfpscap,v) end
end})
MiscLeft:AddButton({Text="Copy PlaceId", Icon="copy", Callback=function()
    if type(setclipboard)=="function" then setclipboard(tostring(game.PlaceId)) end
end})

local MiscRight = MiscTab:AddSection({Name="Client", Side="Right"})
MiscRight:AddButton({Text="Reset Camera", Icon="camera", Callback=function()
    local cam=workspace.CurrentCamera; local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
    if cam and hum then cam.CameraSubject=hum; cam.CameraType=Enum.CameraType.Custom end
end})
MiscRight:AddButton({Text="Refresh Character", Icon="refresh-cw", Callback=function()
    local hum=LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid"); if hum then hum.Health=0 end
end})
MiscRight:AddTextbox({Text="Window Logo", Flag="window_logo", Placeholder="vylora / home / asset id / URL", Default="vylora", Callback=function(v) Window:SetLogo(v) end})

-- =========================================================
-- AUTOFARM TAB (RickHub Auto Minigame)
-- =========================================================
local AutofarmTab = Window:AddTab({Name="Autofarm", Icon="zap", Category="PLAYER"})
local FarmSection = AutofarmTab:AddSection({Name="Minigames", Side="Left"})
local autoMinigameEnabled = false
local SliderModule
pcall(function()
    SliderModule = require(ReplicatedStorage.Modules.Game.Minigames.SliderMinigame)
end)
local function clickMinigame()
    pcall(function()
        VirtualInputManager:SendMouseButtonEvent(0,0,0,true,game,0)
        VirtualInputManager:SendMouseButtonEvent(0,0,0,false,game,0)
    end)
end
local function minigameLoop()
    while autoMinigameEnabled do
        task.wait(0.05)
        if SliderModule and SliderModule.enabled and SliderModule.enabled.get and SliderModule.enabled.get() then
            pcall(function()
                SliderModule.needle_pos.set(SliderModule.target_pos.get())
            end)
            clickMinigame()
            task.wait(0.01)
            clickMinigame()
        end
    end
end
FarmSection:AddToggle({Text="Auto Minigame (ATM / Fishing)", Flag="auto_minigame", Default=false, Callback=function(v)
    autoMinigameEnabled=v
    if v then task.spawn(minigameLoop) end
end})
FarmSection:AddLabel({Text="Uses the game's SliderMinigame module when it is available.", Muted=true})

-- =========================================================
-- SETTINGS TAB (fitur bawaan library)
-- =========================================================
SettingsTab:AddThemeManager()
SettingsTab:AddConfigManager()

-- =========================================================
-- FINISH
-- =========================================================
Window:Notify({
    Title = "Vylora Loaded",
    Text = "Main, Visuals, Player, Misc, Autofarm and Settings loaded.",
    Icon = "sparkles",
})

print("[Vylora] Loaded without Combat/Weapons.")
