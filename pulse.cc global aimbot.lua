--// Pulse.cc | Mega Elite Master (All Features + Team Check Fix)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

--// Load Aimbot V2 Core
loadstring(game:HttpGet("https://raw.githubusercontent.com/Exunys/Aimbot-V2/main/Resources/Scripts/Raw%20Main.lua"))()
local Aimbot = getgenv().Aimbot
local Settings = Aimbot.Settings

local Pulse = {
    Running = true,
    ESP = { 
        Enabled = false, Team = true, FullBody = false, 
        Boxes = false, Skeletons = false, Names = false, 
        Distance = false, HealthBar = false, Tracers = false,
        Color = Color3.fromRGB(0, 170, 255) 
    },
    Combat = { 
        SilentAim = false, BulletTP = false, HitboxSize = 2, Expand = false,
        TPKill = false, TPDuration = 5, TPActive = false, OriginalPos = nil,
        InfAmmo = false, RapidFire = false
    },
    Self = { Speed = 16, Noclip = false }
}

--// WEAPON MOD LOGIC
local function ModWeapons()
    local weapons = ReplicatedStorage:FindFirstChild("Weapons")
    if not weapons then return end
    for _, v in pairs(weapons:GetDescendants()) do
        if Pulse.Combat.InfAmmo and (v.Name == "Ammo" or v.Name == "Clip" or v.Name == "StoredAmmo") then
            if v:IsA("IntValue") or v:IsA("NumberValue") then v.Value = 999 end
        end
        if Pulse.Combat.RapidFire and (v.Name == "FireRate" or v.Name == "Rate" or v.Name == "Delay") then
            if v:IsA("NumberValue") then v.Value = 0.01 end
        end
    end
end

--// UI SETUP
local Library = loadstring(game:GetObjects("rbxassetid://7657867786")[1].Source)()
local MainFrame = Library:CreateWindow({
    Name = "Pulse.cc | Mega Elite",
    Theme = [[{"__Designer.Colors.main":"00AAFF","__Designer.Colors.background":"050505"}]]
})

MainFrame:Hide() -- Starts closed as requested
local MenuVisible = false
local ToggleCon = UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.LeftAlt and Pulse.Running then
        MenuVisible = not MenuVisible
        if MenuVisible then MainFrame:Show() else MainFrame:Hide() end
    end
end)

--// TABS
local VisualsTab = MainFrame:CreateTab({ Name = "Visuals" })
local CombatTab = MainFrame:CreateTab({ Name = "Combat" })
local LegitTab = MainFrame:CreateTab({ Name = "Legit" })
local MoveTab = MainFrame:CreateTab({ Name = "Movement" })
local MiscTab = MainFrame:CreateTab({ Name = "Misc" })

--// VISUALS
local ESPSec = VisualsTab:CreateSection({ Name = "Visual Master" })
ESPSec:AddToggle({ Name = "Master Switch", Value = false, Callback = function(v) Pulse.ESP.Enabled = v end })
ESPSec:AddToggle({ Name = "Team Check", Value = true, Callback = function(v) Pulse.ESP.Team = v end })
ESPSec:AddToggle({ Name = "Skeleton ESP", Value = false, Callback = function(v) Pulse.ESP.Skeletons = v end })
ESPSec:AddToggle({ Name = "Corner Boxes", Value = false, Callback = function(v) Pulse.ESP.Boxes = v end })
ESPSec:AddToggle({ Name = "Health Bar", Value = false, Callback = function(v) Pulse.ESP.HealthBar = v end })

--// COMBAT
local ComSec = CombatTab:CreateSection({ Name = "Rage/Violent" })
ComSec:AddToggle({ Name = "TP Kill (Hold V)", Value = false, Callback = function(v) Pulse.Combat.TPKill = v end })
ComSec:AddSlider({ Name = "TP Duration", Min = 3, Max = 15, Value = 5, Callback = function(v) Pulse.Combat.TPDuration = v end })
ComSec:AddToggle({ Name = "Bullet TP (Silent)", Value = false, Callback = function(v) Pulse.Combat.BulletTP = v end })
ComSec:AddToggle({ Name = "Hitbox Expander", Value = false, Callback = function(v) Pulse.Combat.Expand = v end })
ComSec:AddSlider({ Name = "Head Size", Min = 2, Max = 15, Value = 2, Callback = function(v) Pulse.Combat.HitboxSize = v end })

local WepSec = CombatTab:CreateSection({ Name = "Weapon Mods" })
WepSec:AddToggle({ Name = "Infinite Ammo", Value = false, Callback = function(v) Pulse.Combat.InfAmmo = v end })
WepSec:AddToggle({ Name = "Rapid Fire", Value = false, Callback = function(v) Pulse.Combat.RapidFire = v end })

--// LEGIT (TEAM CHECK RESTORED)
local LegitSec = LegitTab:CreateSection({ Name = "Legit/Aimbot" })
LegitSec:AddToggle({ Name = "Aimbot Enabled", Value = Settings.Enabled, Callback = function(v) Settings.Enabled = v end })
LegitSec:AddToggle({ Name = "Team Check", Value = true, Callback = function(v) Settings.TeamCheck = v end }) -- RESTORED
LegitSec:AddToggle({ Name = "Ignore Walls", Value = false, Callback = function(v) Settings.WallCheck = not v end })
LegitSec:AddSlider({ Name = "Smoothing", Min = 0, Max = 1, Decimals = 2, Value = 0.5, Callback = function(v) Settings.Sensitivity = v end })

--// MOVEMENT
local MoveSec = MoveTab:CreateSection({ Name = "Movement" })
MoveSec:AddSlider({ Name = "WalkSpeed", Min = 16, Max = 250, Value = 16, Callback = function(v) Pulse.Self.Speed = v end })
MoveSec:AddToggle({ Name = "Noclip", Value = false, Callback = function(v) Pulse.Self.Noclip = v end })

--// MISC
local MiscSec = MiscTab:CreateSection({ Name = "Management" })
MiscSec:AddButton({ Name = "Unload Script", Callback = function()
    Pulse.Running = false
    Pulse.ESP.Enabled = false
    Settings.Enabled = false
    if LocalPlayer.Character then LocalPlayer.Character.Humanoid.WalkSpeed = 16 end
    for _, v in pairs(PlayerVisuals) do
        v.Box:Remove() v.Info:Remove() v.HealthBG:Remove() v.HealthMain:Remove()
        for _, line in pairs(v.Skeleton) do line:Remove() end
    end
    ToggleCon:Disconnect()
    Aimbot.Functions:Exit()
    local core = game:GetService("CoreGui"):FindFirstChild("Pulse.cc") or LocalPlayer.PlayerGui:FindFirstChild("Pulse.cc")
    if core then core:Destroy() end
end })

--// SKELETON DATA
local R15_Bones = {{"Head", "UpperTorso"}, {"UpperTorso", "LowerTorso"}, {"LowerTorso", "LeftUpperLeg"}, {"LeftUpperLeg", "LeftLowerLeg"}, {"LowerTorso", "RightUpperLeg"}, {"RightUpperLeg", "RightLowerLeg"}, {"UpperTorso", "LeftUpperArm"}, {"LeftUpperArm", "LeftLowerArm"}, {"UpperTorso", "RightUpperArm"}, {"RightUpperArm", "RightLowerArm"}}
local R6_Bones = {{"Head", "Torso"}, {"Torso", "Left Arm"}, {"Torso", "Right Arm"}, {"Torso", "Left Leg"}, {"Torso", "Right Leg"}}

PlayerVisuals = {}
local function AddPlayer(plr)
    if plr == LocalPlayer then return end
    PlayerVisuals[plr] = {
        Box = Drawing.new("Square"),
        Info = Drawing.new("Text"),
        HealthBG = Drawing.new("Square"),
        HealthMain = Drawing.new("Square"),
        Skeleton = {}
    }
    for i = 1, 12 do PlayerVisuals[plr].Skeleton[i] = Drawing.new("Line") end
end

--// LOOPS
RunService.RenderStepped:Connect(function()
    if not Pulse.Running then return end
    for plr, v in pairs(PlayerVisuals) do
        local char = plr.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local hum = char and char:FindFirstChild("Humanoid")
        local isTeam = (plr.Team == LocalPlayer.Team and plr.Team ~= nil)
        
        if hrp and hum and Pulse.ESP.Enabled and (not (Pulse.ESP.Team and isTeam)) then
            local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen then
                local sX, sY = 2000 / pos.Z, 3000 / pos.Z
                local xPos, yPos = pos.X - sX/2, pos.Y - sY/2
                v.Box.Visible = Pulse.ESP.Boxes
                v.Box.Size, v.Box.Position, v.Box.Color = Vector2.new(sX, sY), Vector2.new(xPos, yPos), Pulse.ESP.Color
                v.HealthBG.Visible, v.HealthBG.Position, v.HealthBG.Size = Pulse.ESP.HealthBar, Vector2.new(xPos - 6, yPos), Vector2.new(4, sY)
                v.HealthBG.Filled = true
                v.HealthMain.Visible = Pulse.ESP.HealthBar
                v.HealthMain.Position = Vector2.new(xPos - 5, yPos + (sY * (1 - hum.Health/hum.MaxHealth)))
                v.HealthMain.Size = Vector2.new(2, sY * (hum.Health/hum.MaxHealth))
                v.HealthMain.Color = Color3.fromRGB(255 - (255 * (hum.Health/hum.MaxHealth)), 255 * (hum.Health/hum.MaxHealth), 0)
                v.HealthMain.Filled = true

                local bones = (hum.RigType == Enum.HumanoidRigType.R15) and R15_Bones or R6_Bones
                for i, bone in pairs(bones) do
                    local line = v.Skeleton[i]
                    local p1, p2 = char:FindFirstChild(bone[1]), char:FindFirstChild(bone[2])
                    if line and p1 and p2 and Pulse.ESP.Skeletons then
                        local v1, v2 = Camera:WorldToViewportPoint(p1.Position), Camera:WorldToViewportPoint(p2.Position)
                        line.Visible, line.From, line.To, line.Color = true, Vector2.new(v1.X, v1.Y), Vector2.new(v2.X, v2.Y), Pulse.ESP.Color
                    elseif line then line.Visible = false end
                end
            else
                v.Box.Visible = false v.HealthBG.Visible = false v.HealthMain.Visible = false
                for _, l in pairs(v.Skeleton) do l.Visible = false end
            end
        else
            v.Box.Visible = false v.HealthBG.Visible = false v.HealthMain.Visible = false
            for _, l in pairs(v.Skeleton) do l.Visible = false end
        end
    end
end)

RunService.Stepped:Connect(function()
    if not Pulse.Running then return end
    ModWeapons()
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
        if not Pulse.Combat.TPActive then LocalPlayer.Character.Humanoid.WalkSpeed = Pulse.Self.Speed end
        if Pulse.Self.Noclip then
            for _, p in pairs(LocalPlayer.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end
        end
    end
    if Pulse.Combat.Expand then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and (not (Settings.TeamCheck and p.Team == LocalPlayer.Team)) then
                p.Character.Head.Size = Vector3.new(Pulse.Combat.HitboxSize, Pulse.Combat.HitboxSize, Pulse.Combat.HitboxSize)
                p.Character.Head.Transparency, p.Character.Head.CanCollide = 0.6, false
            end
        end
    end
end)

--// TP KILL
UserInputService.InputBegan:Connect(function(input, processed)
    if not processed and input.KeyCode == Enum.KeyCode.V and Pulse.Combat.TPKill and not Pulse.Combat.TPActive then
        local target = Aimbot.Functions:GetClosestPlayer()
        if target and target.Character then
            Pulse.Combat.TPActive = true
            Pulse.Combat.OriginalPos = LocalPlayer.Character.HumanoidRootPart.CFrame
            local connection
            connection = RunService.Heartbeat:Connect(function()
                if not Pulse.Combat.TPActive or not target or not target.Character then
                    Pulse.Combat.TPActive = false
                    LocalPlayer.Character.HumanoidRootPart.CFrame = Pulse.Combat.OriginalPos
                    connection:Disconnect()
                    return
                end
                LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            end)
        end
    end
end)

for _, p in pairs(Players:GetPlayers()) do AddPlayer(p) end
Players.PlayerAdded:Connect(AddPlayer)

Library:Notification({Title = "Pulse.cc", Text = "All Features Restored | Team Check Fixed"})
