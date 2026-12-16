-- ====================================================================
-- 🍌 BANANA KAITUN - ALL-IN-ONE STANDALONE SUITE (FIXED & ENHANCED)
-- Autonomous Level 1 to Max (2550+) Botting Suite for Blox Fruits
-- Powered by the battle-tested TweenManager & Farm Engine from Banana Hub
-- Integrated with BananaHub getgenv configuration & Ultra FPS Boost
-- Zero external filesystem dependencies - 100% executor compatible
-- ====================================================================

repeat wait() until game:IsLoaded() and game:GetService("Players").LocalPlayer

-- ====================================================================
-- BANANA KAITUN - SINGLETON EXECUTION GUARD & CLEAN RELOAD
-- Automatically cancels out previous instance and keeps the current executed
-- ====================================================================
local g = getgenv()

-- If a previous instance is running, cleanly shut it down so the new execution runs fresh
if type(g.__BananaKaitun_Shutdown) == "function" then
    pcall(g.__BananaKaitun_Shutdown)
end

-- Initialize persistent runtime manager (File-level scope for all threads)
local runtime = { alive = true, conns = {} }
g.__BananaKaitun_RT = runtime
g.__BananaKaitun_Active = true
g.runtime = runtime
_G.runtime = runtime

function runtime.track(c)
    if c then runtime.conns[#runtime.conns + 1] = c end
    return c
end

g.__BananaKaitun_Shutdown = function()
    runtime.alive = false
    g.__BananaKaitun_Active = false
    for _, c in ipairs(runtime.conns) do
        pcall(function() c:Disconnect() end)
    end
    pcall(function()
        if g.TweenManager and g.TweenManager.CancelCurrent then
            g.TweenManager.CancelCurrent()
        end
    end)
    pcall(function()
        local lp = game:GetService("Players").LocalPlayer
        local char = lp and lp.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            local ff = hrp:FindFirstChild("FloatForce") or hrp:FindFirstChild("KaitunHoverForce")
            if ff then ff:Destroy() end
            hrp.Anchored = false
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            pcall(function() game:GetService("CollectionService"):RemoveTag(hrp, "Teleporting") end)
        end
    end)
end

-- Destroy existing duplicate UIs in CoreGui, PlayerGui or gethui()
pcall(function()
    local core = (typeof(gethui) == "function" and gethui()) or game:GetService("CoreGui")
    local lp = game:GetService("Players").LocalPlayer
    local pg = lp and lp:FindFirstChild("PlayerGui")
    for _, parent in ipairs({ core, pg }) do
        if parent then
            local old1 = parent:FindFirstChild("BananaKaitunStatsHUD")
            if old1 then old1:Destroy() end
            local old2 = parent:FindFirstChild("BananaKaitunStandalone")
            if old2 then old2:Destroy() end
        end
    end
end)

-- ====================================================================
-- DEFAULT CONFIGURATION (BANANAHUB SCHEMA SPECIFICATION)
-- ====================================================================
getgenv().BananaHub = getgenv().BananaHub or getgenv().GravityHub or {
    ["Hide UI"] = false,
    ["Team"] = "Pirates", -- "Pirates" or "Marines" (Default: "Pirates")
    ["Reset Teleport"] = {
        ["Enabled"] = false,
        ["Delay Reset"] = 3,
        ["Item Dont Reset"] = {
            ["Fruit"] = {
                ["Enabled"] = true,
                ["All Fruit"] = true,
                ["Select Fruit"] = {
                    ["Enabled"] = false,
                    ["Fruit"] = {},
                },
            },
        },
    },
    ["White Screen"] = false,
    ["Lock Fps"] = {
        ["Enabled"] = false,
        ["FPS"] = 20,
    },
    ["Get Items"] = {
        ["Saber"] = true,
        ["Godhuman"] = true,
        ["Skull Guitar"] = true,
        ["Mirror Fractal"] = true,
        ["Cursed Dual Katana"] = true,
        ["Upgrade Race V2-V3"] = true,
        ["Auto Pull Lever"] = true,
        ["Shark Anchor"] = true,
    },
    ["Get Rare Items"] = {
        ["Rengoku"] = false,
        ["Dragon Trident"] = false,
        ["Pole (1st Form)"] = false,
        ["Gravity Blade"] = false,
    },
    ["Farm Fragments"] = {
        ["Enabled"] = false,
        ["Fragment"] = 50000,
    },
    ["Auto Chat"] = {
        ["Enabled"] = false,
        ["Text"] = "",
    },
    ["Auto Summon Rip Indra"] = true,
    ["Select Hop"] = {
        ["Hop Server If Have Player Near"] = false,
        ["Hop Find Rip Indra Get Valkyrie Helm or Get Tushita"] = true,
        ["Hop Find Dough King Get Mirror Fractal"] = true,
        ["Hop Find Raids Castle [CDK]"] = true,
        ["Hop Find Cake Queen [CDK]"] = true,
        ["Hop Find Soul Reaper [CDK]"] = true,
        ["Hop Find Darkbeard [SG]"] = true,
        ["Hop Find Mirage [ Pull Lever ]"] = false,
    },
    ["Farm Mastery"] = {
        ["Melee"] = false,
        ["Sword"] = false,
    },
    ["Buy Haki"] = {
        ["Enhancement"] = true,
        ["Skyjump"] = true,
        ["Flash Step"] = true,
        ["Observation"] = true,
    },
    ["Sniper Fruit Shop"] = {
        ["Enabled"] = true,
        ["Fruit"] = {"Leopard-Leopard","Kitsune-Kitsune","Dragon-Dragon","Yeti-Yeti","Gas-Gas"},
    },
    ["Lock Fruit"] = {},
    ["Webhook"] = {
        ["Enabled"] = false,
        ["WebhookUrl"] = "",
    }
}

getgenv().GravityHub = getgenv().BananaHub
local BH = getgenv().BananaHub
local GH = BH

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local VirtualUser = game:GetService("VirtualUser")
local VirtualInputManager = game:GetService("VirtualInputManager")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local CollectionService = game:GetService("CollectionService")
local LocalPlayer = Players.LocalPlayer

-- ====================================================================
-- AUTO REJOIN & QUEUE ON TELEPORT (PERSIST ACROSS SEAS, HOPS & DISCONNECTS)
-- ====================================================================
local function QueueAutoExecute()
    pcall(function()
        local qot = syn and syn.queue_on_teleport or queue_on_teleport or (fluxus and fluxus.queue_on_teleport)
        if qot then
            qot([[
                repeat task.wait() until game:IsLoaded() and game.Players.LocalPlayer
                pcall(function()
                    loadstring(game:HttpGet("https://raw.githubusercontent.com/abhishek015807-oss/testt/refs/heads/main/banana_kaitun_bundle.lua?t=" .. tostring(tick())))()
                end)
            ]])
        end
    end)
end
QueueAutoExecute()

-- Teleport listener to re-queue before leaving server
pcall(function()
    LocalPlayer.OnTeleport:Connect(function()
        QueueAutoExecute()
    end)
end)

-- Auto Rejoin on Disconnect / Kick (Error 277, 267, 268)
task.spawn(function()
    pcall(function()
        local GuiService = game:GetService("GuiService")
        local TeleportService = game:GetService("TeleportService")

        GuiService.ErrorMessageChanged:Connect(function()
            task.wait(2.5)
            QueueAutoExecute()
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end)

        local promptOverlay = CoreGui:WaitForChild("RobloxPromptGui", 4) and CoreGui.RobloxPromptGui:WaitForChild("promptOverlay", 4)
        if promptOverlay then
            promptOverlay.ChildAdded:Connect(function(child)
                if child.Name == "ErrorPrompt" then
                    task.wait(2.5)
                    QueueAutoExecute()
                    TeleportService:Teleport(game.PlaceId, LocalPlayer)
                end
            end)
        end
    end)
end)

-- ====================================================================
-- AUTO TEAM SELECTOR (PIRATES / MARINES)
-- Automatically bypasses team selection screen so script runs immediately
-- ====================================================================
local function AutoSelectTeam()
    local configuredTeam = (GH and GH["Team"]) or getgenv().Team or "Pirates"
    local selectTeam = "Pirates"
    if tostring(configuredTeam):lower():find("marine") then
        selectTeam = "Marines"
    else
        selectTeam = "Pirates"
    end

    -- Remote execution
    pcall(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 3)
        if remotes and remotes:FindFirstChild("CommF_") then
            remotes.CommF_:InvokeServer("SetTeam", selectTeam)
        end
    end)

    -- UI button click fallback
    pcall(function()
        local pg = LocalPlayer:FindFirstChild("PlayerGui")
        if pg then
            local mainGui = pg:FindFirstChild("Main (minimal)") or pg:FindFirstChild("Main")
            if mainGui and mainGui:FindFirstChild("ChooseTeam") then
                local ct = mainGui.ChooseTeam
                if ct.Visible then
                    local container = ct:FindFirstChild("Container")
                    if container then
                        local teamFolder = (selectTeam == "Pirates") and container:FindFirstChild("Pirates") or container:FindFirstChild("Marines")
                        if teamFolder and teamFolder:FindFirstChild("Frame") and teamFolder.Frame:FindFirstChild("TextButton") then
                            local btn = teamFolder.Frame.TextButton
                            if typeof(getconnections) == "function" then
                                for _, c in pairs(getconnections(btn.MouseButton1Click or btn.Activated)) do
                                    pcall(function() c:Fire() end)
                                end
                            end
                        end
                    end
                    ct.Visible = false
                end
            end
        end
    end)
end

-- Run Team Selector in background non-blocking so UI & services initialize instantly
task.spawn(function()
    local waitStart = tick()
    while (runtime and runtime.alive) and not LocalPlayer.Team and (tick() - waitStart < 12) do
        AutoSelectTeam()
        task.wait(0.35)
    end
end)


-- ====================================================================
-- ULTRA FPS BOOST: CLAY CHARACTER VOID MODE (AUTOMATIC ON EXECUTE)
-- Erases map meshes, ground, buildings, water & sky rendering
-- Character rendered completely uncolored (monochrome clay, stripped clothes)
-- ====================================================================
local function ApplyUltraFPSBoost()
    pcall(function()
        -- 1. Lighting Optimization
        Lighting.GlobalShadows = false
        Lighting.FogEnd = 9e9
        Lighting.Brightness = 0
        Lighting.ClockTime = 14
        for _, item in ipairs(Lighting:GetChildren()) do
            if item:IsA("PostProcessEffect") or item:IsA("Sky") or item:IsA("Atmosphere") or item:IsA("Clouds") then
                pcall(function() item:Destroy() end)
            end
        end

        -- 2. Quality & Mesh Cache Setting
        pcall(function() settings().Rendering.QualityLevel = Enum.QualityLevel.Level01 end)
        pcall(function() settings().Rendering.MeshCacheSize = 0 end)

        -- 3. Lock FPS if configured
        if GH["Lock Fps"] and GH["Lock Fps"]["Enabled"] and typeof(setfpscap) == "function" then
            setfpscap(tonumber(GH["Lock Fps"]["FPS"]) or 20)
        end

        -- 4. White Screen / 3D Rendering Disable if configured
        if GH["White Screen"] then
            pcall(function() RunService:Set3dRenderingEnabled(false) end)
        end

        -- 5. Terrain Water Flattening
        local terrain = Workspace:FindFirstChildOfClass("Terrain") or Workspace.Terrain
        if terrain then
            pcall(function()
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 1
                terrain.Transparency = 1
            end)
        end

        -- 6. Character Styler: Neutral Monochrome Clay (No Colour, No Clothes)
        local function StyleClayCharacter(char)
            if not char then return end
            -- Strip clothing, decals, shirts, pants
            for _, item in ipairs(char:GetChildren()) do
                if item:IsA("Shirt") or item:IsA("Pants") or item:IsA("ShirtGraphic") then
                    pcall(function() item:Destroy() end)
                elseif item:IsA("Accessory") then
                    local handle = item:FindFirstChild("Handle")
                    if handle and handle:IsA("BasePart") then
                        handle.Material = Enum.Material.SmoothPlastic
                        handle.Color = Color3.fromRGB(160, 160, 160)
                        handle.CastShadow = false
                        for _, dec in ipairs(handle:GetDescendants()) do
                            if dec:IsA("Decal") or dec:IsA("Texture") or dec:IsA("SurfaceAppearance") or dec:IsA("SpecialMesh") then
                                pcall(function() dec:Destroy() end)
                            end
                        end
                    end
                end
            end
            -- Strip face decals and color all limbs neutral flat clay
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
                    part.Material = Enum.Material.SmoothPlastic
                    part.Color = Color3.fromRGB(160, 160, 160)
                    part.Transparency = 0
                    part.CastShadow = false
                elseif part:IsA("Decal") then
                    pcall(function() part:Destroy() end)
                end
            end
        end

        -- 7. World Map Eraser (Make non-character parts 100% invisible / non-rendering)
        local function EraseWorldPart(part)
            if not part or not part.Parent then return end
            local char = LocalPlayer.Character
            if char and part:IsDescendantOf(char) then return end

            if part:IsA("BasePart") then
                part.Material = Enum.Material.SmoothPlastic
                part.CastShadow = false
                part.Reflectance = 0
                part.Transparency = 1 -- Non-rendering invisible part
            elseif part:IsA("Decal") or part:IsA("Texture") or part:IsA("SurfaceAppearance") then
                pcall(function() part:Destroy() end)
            elseif part:IsA("ParticleEmitter") or part:IsA("Trail") or part:IsA("Beam") or part:IsA("Smoke") or part:IsA("Fire") or part:IsA("Sparkles") or part:IsA("Light") then
                part.Enabled = false
            end
        end

        -- Erase existing workspace objects
        for _, obj in ipairs(Workspace:GetDescendants()) do
            EraseWorldPart(obj)
        end

        -- Style current character
        if LocalPlayer.Character then
            StyleClayCharacter(LocalPlayer.Character)
        end

        -- Continuous listeners for streamed map chunks & character respawns
        Workspace.DescendantAdded:Connect(function(part)
            task.defer(function()
                EraseWorldPart(part)
            end)
        end)

        LocalPlayer.CharacterAdded:Connect(function(newChar)
            task.wait(0.2)
            StyleClayCharacter(newChar)
        end)
    end)
end
ApplyUltraFPSBoost()

-- ====================================================================
-- 1. ANTI-AFK ENGINE
-- ====================================================================
pcall(function()
    LocalPlayer.Idled:Connect(function()
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.zero)
    end)
end)

-- ====================================================================
-- 2. REMOTES & NETWORK INITIALIZATION
-- ====================================================================
local CommF = nil
local function GetCommF()
    if CommF and CommF.Parent then return CommF end
    pcall(function()
        local remotes = ReplicatedStorage:FindFirstChild("Remotes")
        CommF = (remotes and remotes:FindFirstChild("CommF_"))
            or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:WaitForChild("CommF_", 3))
            or ReplicatedStorage:FindFirstChild("CommF_")
    end)
    return CommF
end
CommF = GetCommF()

local HUDStatus = "Starting up..."
local HUDSubStatus = "Style: Checking..."
local UI_Visible = true

local RegisterAttackRemote = nil
local RegisterHitRemote = nil
local CombatNet = {
    EncRemote = nil,
    EncId = nil,
    LastEncScanAt = 0,
    SeedValue = nil,
    SeedFetchedAt = 0,
    SeedFetching = false,
    SendHitsFn = nil,
    SendHitsOwner = nil,
    SendHitsLastScan = 0,
    SkipSendHitsUntil = 0,
    HitToken = nil,
    TokenBooted = false,
    LastSimRadiusAt = 0,
    LastTarget = nil,
    LastTargetHP = nil,
    LastDamageAt = 0,
    ActiveMode = nil,
    ActiveModeIdx = 0,
    WorkingMode = nil,
    FailCycle = 0,
}

local function EnsureSimulationRadius()
    if (tick() - CombatNet.LastSimRadiusAt) < 1.5 then return end
    CombatNet.LastSimRadiusAt = tick()
    pcall(function()
        if typeof(setscriptable) == "function" then
            setscriptable(LocalPlayer, "SimulationRadius", true)
        end
        if typeof(sethiddenproperty) == "function" then
            sethiddenproperty(LocalPlayer, "SimulationRadius", math.huge)
        end
    end)
end

local function CallAsGameThread(fn, ...)
    local setId = setthreadidentity or setidentity or set_thread_identity or (syn and syn.set_thread_identity)
    local getId = getthreadidentity or getidentity or get_thread_identity or (syn and syn.get_thread_identity)
    if typeof(setId) ~= "function" then
        return pcall(fn, ...)
    end
    local prevId = 8
    if typeof(getId) == "function" then
        local ok, id = pcall(getId)
        if ok and type(id) == "number" then prevId = id end
    end
    pcall(setId, 2)
    local ok, err = pcall(fn, ...)
    pcall(setId, prevId)
    return ok, err
end

local function EnsureCombatRemotes()
    pcall(function()
        local modules = ReplicatedStorage:FindFirstChild("Modules")
        local net = modules and modules:FindFirstChild("Net")
        if net then
            if not CombatNet.NetBooted and typeof(require) == "function" then
                CombatNet.NetBooted = true
                pcall(function()
                    local netMod = require(net)
                    if type(netMod) == "table" and type(netMod.RemoteEvent) == "function" then
                        RegisterAttackRemote = RegisterAttackRemote or netMod:RemoteEvent("RegisterAttack", true)
                        RegisterHitRemote = RegisterHitRemote or netMod:RemoteEvent("RegisterHit", true)
                    end
                end)
            end
            if not (RegisterAttackRemote and RegisterAttackRemote.Parent) then
                RegisterAttackRemote = net:FindFirstChild("RE/RegisterAttack")
            end
            if not (RegisterHitRemote and RegisterHitRemote.Parent) then
                RegisterHitRemote = net:FindFirstChild("RE/RegisterHit")
            end
            if (not RegisterAttackRemote or not RegisterHitRemote) and typeof(require) == "function" then
                pcall(function()
                    local netMod = require(net)
                    if type(netMod) == "table" and type(netMod.RemoteEvent) == "function" then
                        RegisterAttackRemote = RegisterAttackRemote or netMod:RemoteEvent("RegisterAttack", true)
                        RegisterHitRemote = RegisterHitRemote or netMod:RemoteEvent("RegisterHit", true)
                    end
                end)
            end
        end

        -- Scan replicated folders for encrypted combat remote (Attribute "Id")
        if not (CombatNet.EncRemote and CombatNet.EncRemote.Parent) then
            for _, folderName in ipairs({ "Util", "Common", "Remotes", "Assets", "FX" }) do
                local folder = ReplicatedStorage:FindFirstChild(folderName)
                if folder then
                    for _, child in ipairs(folder:GetDescendants()) do
                        local attrId = child:IsA("RemoteEvent") and child:GetAttribute("Id")
                        if attrId then
                            CombatNet.EncRemote = child
                            CombatNet.EncId = attrId
                            return
                        end
                    end
                end
            end
            if (tick() - (CombatNet.LastEncScanAt or 0)) >= 5 then
                CombatNet.LastEncScanAt = tick()
                for _, child in ipairs(ReplicatedStorage:GetDescendants()) do
                    local attrId = child:IsA("RemoteEvent") and child:GetAttribute("Id")
                    if attrId then
                        CombatNet.EncRemote = child
                        CombatNet.EncId = attrId
                        return
                    end
                end
            end
        end
    end)
end

local function RefreshCombatSeedAsync()
    if CombatNet.SeedFetching and (tick() - (CombatNet.SeedFetchStartedAt or 0)) < 5 then
        return CombatNet.SeedValue
    end
    if CombatNet.SeedValue and (tick() - CombatNet.SeedFetchedAt) < 2 then
        return CombatNet.SeedValue
    end
    local modules = ReplicatedStorage:FindFirstChild("Modules")
    local net = modules and modules:FindFirstChild("Net")
    local seedRF = (net and (net:FindFirstChild("seed") or net:FindFirstChild("RF/seed"))) or ReplicatedStorage:FindFirstChild("seed", true)
    if not seedRF then return nil end

    CombatNet.SeedFetching = true
    CombatNet.SeedFetchStartedAt = tick()
    task.spawn(function()
        local ok, res = pcall(function() return seedRF:InvokeServer() end)
        if ok and res ~= nil then
            CombatNet.SeedValue = res
            CombatNet.SeedFetchedAt = tick()
        end
        CombatNet.SeedFetching = false
    end)
    return CombatNet.SeedValue
end

local function ResolveSendHitsToServer()
    if CombatNet.SendHitsFn and (not CombatNet.SendHitsOwner or rawget(CombatNet.SendHitsOwner, "SendHitsToServer") == CombatNet.SendHitsFn) then
        return CombatNet.SendHitsFn
    end
    if (tick() - CombatNet.SendHitsLastScan) < 3 then
        return nil
    end
    CombatNet.SendHitsLastScan = tick()
    CombatNet.SendHitsFn = nil
    CombatNet.SendHitsOwner = nil

    pcall(function()
        local globalMod = ReplicatedStorage:FindFirstChild("Global")
        if globalMod then
            local ok, res = pcall(require, globalMod)
            if ok and type(res) == "table" and type(rawget(res, "SendHitsToServer")) == "function" then
                CombatNet.SendHitsFn = rawget(res, "SendHitsToServer")
                CombatNet.SendHitsOwner = res
                return
            end
        end

        if typeof(getsenv) == "function" then
            local pscripts = LocalPlayer:FindFirstChild("PlayerScripts")
            if pscripts then
                for _, child in ipairs(pscripts:GetChildren()) do
                    if child:IsA("LocalScript") then
                        local ok, env = pcall(getsenv, child)
                        if ok and env and env._G and type(env._G.SendHitsToServer) == "function" then
                            CombatNet.SendHitsFn = env._G.SendHitsToServer
                            return
                        end
                    end
                end
            end
        end

        if typeof(getgc) == "function" then
            for _, obj in ipairs(getgc(true)) do
                if type(obj) == "table" then
                    local fn = rawget(obj, "SendHitsToServer")
                    if type(fn) == "function" then
                        CombatNet.SendHitsFn = fn
                        CombatNet.SendHitsOwner = obj
                        return
                    end
                end
            end
        end
    end)

    return CombatNet.SendHitsFn
end

EnsureCombatRemotes()

-- ====================================================================
-- 3. ANTICHEAT TELEPORT TAG MANAGER (Blox Fruits Native Tag)
-- ====================================================================
local TagActive = false
local TagExpires = 0

local function ApplyTeleportTag()
    TagExpires = tick() + 1.5
    if not CollectionService:HasTag(LocalPlayer, "Teleporting") then
        CollectionService:AddTag(LocalPlayer, "Teleporting")
        TagActive = true
    end
end

task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(0.1)
        if TagActive and tick() >= TagExpires then
            CollectionService:RemoveTag(LocalPlayer, "Teleporting")
            TagActive = false
        end
    end
end)

-- ====================================================================
-- 4. CHARACTER NOCLIP & UNSEAT ENGINE
-- ====================================================================
RunService.Stepped:Connect(function()
    pcall(function()
        local char = LocalPlayer.Character
        if char then
            for _, part in ipairs(char:GetDescendants()) do
                if part:IsA("BasePart") and part.CanCollide then
                    part.CanCollide = false
                end
            end
        end
    end)
end)

local function UnseatPlayer()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hum then return end

    pcall(function()
        if hum.SeatPart then
            local seat = hum.SeatPart
            local weld = seat:FindFirstChild("SeatWeld") or (char and char:FindFirstChild("SeatWeld", true))
            if weld then weld:Destroy() end
        end
        for _, v in ipairs(char:GetDescendants()) do
            if v:IsA("Weld") and v.Name == "SeatWeld" then
                v:Destroy()
            end
        end
        hum.Sit = false
        hum:ChangeState(Enum.HumanoidStateType.GettingUp)
    end)

    if hrp and hrp:FindFirstChild("FloatForce") then
        pcall(function() hrp.FloatForce:Destroy() end)
    end
end

-- ====================================================================
-- 5. FLOATFORCE BODYVELOCITY (Vertical physics lock & anti-water)
-- ====================================================================
local function SetHoverForce(hrp)
    if not hrp or not hrp.Parent then return nil end
    local force = hrp:FindFirstChild("FloatForce")
    if not force then
        force = Instance.new("BodyVelocity")
        force.Name = "FloatForce"
        force.Parent = hrp
    end
    force.Velocity = Vector3.new(0, 0, 0)
    force.MaxForce = Vector3.new(1e9, 1e9, 1e9)
    force.P = 10000

    local char = hrp.Parent
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 and hum.SeatPart == nil and hum:GetState() ~= Enum.HumanoidStateType.Dead then
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
            local cur = hum:GetState()
            if cur == Enum.HumanoidStateType.Swimming or cur == Enum.HumanoidStateType.StrafingNoPhysics or cur == Enum.HumanoidStateType.Running then
                hum:ChangeState(Enum.HumanoidStateType.Freefall)
            end
        end)
    end
    return force
end

local function RemoveHoverForce(hrp)
    if not hrp then return end
    local force = hrp:FindFirstChild("FloatForce")
    if force then pcall(function() force:Destroy() end) end
end

-- ====================================================================
-- 6. TWEEN MANAGER & DELTATIME LERP ENGINE (From Banana Hub & QuanumOnyx)
-- ====================================================================
local TweenManager = {
    currentTween = nil,
    currentPart = nil,
    currentGoal = nil,
    TweenRunning = false,
}
getgenv().TweenManager = TweenManager

function TweenManager.CancelTweenOnly(keepHover)
    local t = TweenManager.currentTween
    if t then
        pcall(function()
            t:Cancel()
            t:Destroy()
        end)
    end
    TweenManager.currentTween = nil
    TweenManager.currentPart = nil
    TweenManager.currentGoal = nil
    TweenManager.TweenRunning = false

    if not keepHover then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            RemoveHoverForce(hrp)
        end
    end
end

function TweenManager.CancelCurrent()
    TweenManager.CancelTweenOnly()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health > 0 then
        hum.PlatformStand = false
        pcall(function()
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
            hum:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
            hum:ChangeState(Enum.HumanoidStateType.Freefall)
        end)
    end
end

local activeCoroutine = nil
local function B(hrp, goalCF, targetSpeed, snapThreshold)
    if not hrp or typeof(goalCF) ~= "CFrame" then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if not char or hrp.Parent ~= char or not hum or hum.Health <= 0 then return end

    if TweenManager.TweenRunning and activeCoroutine and coroutine.status(activeCoroutine) == "suspended" and TweenManager.currentGoal and TweenManager.currentPart == hrp then
        local goalDiff = (TweenManager.currentGoal.Position - goalCF.Position).Magnitude
        local yDiff = math.abs(TweenManager.currentGoal.Position.Y - goalCF.Position.Y)
        if goalDiff <= 8 and yDiff <= 3 then
            return TweenManager.currentTween
        end
    end

    TweenManager.CancelTweenOnly(true)
    if activeCoroutine and coroutine.status(activeCoroutine) == "suspended" then
        pcall(coroutine.close, activeCoroutine)
    end

    targetSpeed = tonumber(targetSpeed) or 260
    snapThreshold = tonumber(snapThreshold) or 4

    SetHoverForce(hrp)

    local isCancelled = false
    local tweenObj = { PlaybackState = Enum.PlaybackState.Playing }

    local function cleanup()
        if TweenManager.currentTween == tweenObj then
            TweenManager.currentTween = nil
            TweenManager.currentPart = nil
            TweenManager.currentGoal = nil
            TweenManager.TweenRunning = false
        end
    end

    function tweenObj:Pause()
        isCancelled = true
        tweenObj.PlaybackState = Enum.PlaybackState.Paused
    end

    function tweenObj:Cancel()
        isCancelled = true
        tweenObj.PlaybackState = Enum.PlaybackState.Cancelled
        cleanup()
    end

    function tweenObj:Destroy()
        tweenObj:Cancel()
    end

    local D = coroutine.create(function()
        local startCF = hrp.CFrame
        local targetCFrame = goalCF
        if targetCFrame.Rotation == CFrame.identity and startCF.Rotation ~= CFrame.identity then
            targetCFrame = CFrame.new(targetCFrame.Position) * startCF.Rotation
        end
        local targetPos = targetCFrame.Position
        local totalDistance = (targetPos - startCF.Position).Magnitude

        if totalDistance <= snapThreshold then
            hrp.CFrame = targetCFrame
            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero
            tweenObj.PlaybackState = Enum.PlaybackState.Completed
            cleanup()
            return
        end

        local lastTick = tick()

        while not isCancelled do
            local charNow = LocalPlayer.Character
            local humNow = charNow and charNow:FindFirstChildOfClass("Humanoid")
            if not charNow or hrp.Parent ~= charNow or not humNow or humNow.Health <= 0 or hrp.Anchored then
                break
            end

            local curState = humNow:GetState()
            if curState == Enum.HumanoidStateType.Swimming
                or curState == Enum.HumanoidStateType.StrafingNoPhysics
                or curState == Enum.HumanoidStateType.Running
                or curState == Enum.HumanoidStateType.Climbing
            then
                pcall(function()
                    humNow:SetStateEnabled(Enum.HumanoidStateType.FallingDown, true)
                    humNow:SetStateEnabled(Enum.HumanoidStateType.Freefall, true)
                    humNow:ChangeState(Enum.HumanoidStateType.Freefall)
                end)
            end

            local dt = RunService.Heartbeat:Wait()
            local nowTick = tick()
            local elapsed = math.min(math.max(nowTick - lastTick, dt or 0.016), 0.07)
            lastTick = nowTick

            if not hrp or not hrp.Parent or isCancelled then
                break
            end

            local currentPos = hrp.Position
            local directDelta = targetPos - currentPos
            local remaining = directDelta.Magnitude

            local stepSpeed = targetSpeed
            if remaining < 18 then
                stepSpeed = math.min(targetSpeed, 100)
            end
            local stepDist = stepSpeed * elapsed

            if remaining <= math.max(stepDist, snapThreshold) then
                hrp.CFrame = targetCFrame
                hrp.AssemblyLinearVelocity = Vector3.zero
                hrp.AssemblyAngularVelocity = Vector3.zero

                for _ = 1, 6 do
                    RunService.Heartbeat:Wait()
                    if isCancelled or not hrp or not hrp.Parent then break end
                    hrp.CFrame = targetCFrame
                    hrp.AssemblyLinearVelocity = Vector3.zero
                    hrp.AssemblyAngularVelocity = Vector3.zero
                end

                tweenObj.PlaybackState = Enum.PlaybackState.Completed
                break
            end

            -- Maintain safe sky cruise altitude during long cross-island flights (>450 horizontal studs)
            local horizDist = Vector3.new(directDelta.X, 0, directDelta.Z).Magnitude
            local steerTarget = targetPos
            if horizDist > 450 and targetPos.Y < 200 then
                local cruiseY = math.max(targetPos.Y + 60, 140)
                if currentPos.Y < (cruiseY - 10) then
                    steerTarget = Vector3.new(targetPos.X, cruiseY, targetPos.Z)
                else
                    steerTarget = Vector3.new(targetPos.X, math.max(currentPos.Y, cruiseY), targetPos.Z)
                end
            end

            local moveDelta = steerTarget - currentPos
            local moveDir = (moveDelta.Magnitude > 0.001) and moveDelta.Unit or directDelta.Unit
            local nextPos = currentPos + (moveDir * stepDist)

            local flatLook = Vector3.new(moveDir.X, 0, moveDir.Z)
            if flatLook.Magnitude > 0.05 then
                hrp.CFrame = CFrame.lookAt(nextPos, nextPos + flatLook)
            else
                hrp.CFrame = CFrame.new(nextPos) * ((targetCFrame.Rotation ~= CFrame.identity and targetCFrame.Rotation) or startCF.Rotation)
            end

            hrp.AssemblyLinearVelocity = Vector3.zero
            hrp.AssemblyAngularVelocity = Vector3.zero

            ApplyTeleportTag()
        end

        cleanup()
    end)

    activeCoroutine = D
    TweenManager.currentTween = tweenObj
    TweenManager.currentPart = hrp
    TweenManager.currentGoal = goalCF
    TweenManager.TweenRunning = true

    if not coroutine.resume(D) then
        tweenObj:Cancel()
        return nil
    end
    return tweenObj
end

-- Master toTarget Navigation
local function toTarget(targetCF, snapThreshold, customSpeed)
    if typeof(targetCF) ~= "CFrame" then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not hrp or not hum or hum.Health <= 0 then return end

    if hum.Sit then
        UnseatPlayer()
        task.wait(0.04)
    end

    SetHoverForce(hrp)

    local currentDist = (targetCF.Position - hrp.Position).Magnitude
    snapThreshold = snapThreshold or 4

    if currentDist < snapThreshold then
        TweenManager.CancelTweenOnly(true)
        ApplyTeleportTag()
        local keepRot = (targetCF.Rotation == CFrame.identity and hrp.CFrame.Rotation) or targetCF.Rotation
        hrp.CFrame = CFrame.new(targetCF.Position) * keepRot
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
        return
    end

    local hPos = hrp.Position
    local pPos = targetCF.Position
    local comm = CommF or (ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_"))

    local placeId = game.PlaceId
    local isSea1 = (placeId == 2753915549 or placeId == 85211729168715)
    local isSea2 = (placeId == 4442272183 or placeId == 79091703265657)
    local isSea3 = (placeId == 7449423635 or placeId == 100117331123089)

    -- Sea 1 Underwater City (via Whirlpool portal) & Upper/Lower Sky portals
    if isSea1 then
        if hPos.X > 50000 and pPos.X < 50000 then
            local exitCF = CFrame.new(61163.85, 11.76, 1819.78)
            if (hPos - exitCF.Position).Magnitude > 60 then
                B(hrp, exitCF, 350, 12)
                return
            else
                if comm then comm:InvokeServer("requestEntrance", Vector3.new(3864.68, 6.74, -1926.21)) end
                TweenManager.CancelCurrent()
                task.wait(0.5)
                return
            end
        elseif hPos.X < 50000 and pPos.X > 50000 then
            local enterCF = CFrame.new(4050.31, 5, -1814.12)
            if (hPos - enterCF.Position).Magnitude > 60 then
                B(hrp, enterCF, 350, 12)
                return
            else
                if comm then comm:InvokeServer("requestEntrance", Vector3.new(61163.85, 11.76, 1819.78)) end
                TweenManager.CancelCurrent()
                task.wait(0.5)
                return
            end
        elseif hPos.X < 50000 and pPos.X < 50000 then
            local lastSkyPortal = getgenv().__BananaSkyPortalAt or 0
            if (tick() - lastSkyPortal) >= 2.5 and comm then
                if hPos.Y < 2500 and pPos.Y > 4000 then
                    local upperExit = Vector3.new(-7894.62, 5547.14, -380.29)
                    if (pPos - upperExit).Magnitude + 500 < currentDist then
                        getgenv().__BananaSkyPortalAt = tick()
                        pcall(function() comm:InvokeServer("requestEntrance", upperExit) end)
                        TweenManager.CancelCurrent()
                        task.wait(0.45)
                        return
                    end
                elseif hPos.Y > 4000 and pPos.Y < 2500 then
                    local lowerExit = Vector3.new(-4607.82, 872.54, -1667.56)
                    if (pPos - lowerExit).Magnitude + 500 < currentDist then
                        getgenv().__BananaSkyPortalAt = tick()
                        pcall(function() comm:InvokeServer("requestEntrance", lowerExit) end)
                        TweenManager.CancelCurrent()
                        task.wait(0.45)
                        return
                    end
                end
            end
        end
    end

    -- Sea 2 Cursed Ship (Lv 1250-1349) & Don Swan Room portals
    if isSea2 then
        if hPos.Z < 20000 and pPos.Z > 25000 then
            local shipDock = CFrame.new(-6496.89, 89.03, -116.51)
            if (hPos - shipDock.Position).Magnitude > 60 then
                B(hrp, shipDock, 350, 12)
                return
            else
                if comm then comm:InvokeServer("requestEntrance", Vector3.new(923.2125, 126.976, 32852.832)) end
                TweenManager.CancelCurrent()
                task.wait(0.5)
                return
            end
        elseif hPos.Z > 25000 and pPos.Z < 20000 then
            local shipExit = CFrame.new(920.48, 154.9, 32838.96)
            if (hPos - shipExit.Position).Magnitude > 60 then
                B(hrp, shipExit, 350, 12)
                return
            else
                if comm then comm:InvokeServer("requestEntrance", Vector3.new(-6508.558, 89.035, -132.840)) end
                TweenManager.CancelCurrent()
                task.wait(0.5)
                return
            end
        end

        local targetInSwan = (pPos.X > 1800 and pPos.X < 2600 and pPos.Z > 700 and pPos.Z < 1200)
        local playerInSwan = (hPos.X > 1800 and hPos.X < 2600 and hPos.Z > 700 and hPos.Z < 1200)
        if targetInSwan and not playerInSwan then
            if comm then comm:InvokeServer("requestEntrance", Vector3.new(2284.912, 15.152, 905.483)) end
            TweenManager.CancelCurrent()
            task.wait(0.4)
            return
        elseif playerInSwan and not targetInSwan then
            if comm then comm:InvokeServer("requestEntrance", Vector3.new(-288.462, 306.131, 597.999)) end
            TweenManager.CancelCurrent()
            task.wait(0.4)
            return
        end
    end

    -- Sea 3 Temple of Time, Submerged Island & Direct Portals
    if isSea3 then
        local totPos = Vector3.new(28609.39, 14896.53, 106.42)
        if (pPos - totPos).Magnitude > 3000 and (totPos - hPos).Magnitude <= 3000 then
            B(hrp, CFrame.new(totPos), 400, 8)
            if (totPos - hPos).Magnitude < 8 and comm then
                comm:InvokeServer("RaceV4Progress", "Check")
                comm:InvokeServer("RaceV4Progress", "TeleportBack")
                TweenManager.CancelCurrent()
            end
            return
        end

        local targetSub = (pPos.Y < -1000)
        local playerSub = (hPos.Y < -1000)
        if targetSub and not playerSub then
            local subEntrance = CFrame.new(-16269.41, 23.98, 1371.66)
            if (subEntrance.Position - hPos).Magnitude > 15 then
                B(hrp, subEntrance, 350, 8)
            else
                local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
                local rf = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
                if rf then rf:InvokeServer("TravelToSubmergedIsland") end
                if comm then comm:InvokeServer("SetLastSpawnPoint", "SubmergedIsland") end
                TweenManager.CancelCurrent()
                task.wait(0.5)
            end
            return
        elseif playerSub and not targetSub then
            local subExitSpot = CFrame.new(10800.0, -2085.0, 9265.0)
            local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
            local rf = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
            if rf then
                pcall(function() rf:InvokeServer("TravelToTikiOutpost") end)
            end
            if comm then
                pcall(function() comm:InvokeServer("requestEntrance", Vector3.new(-5050, 315, -3150)) end)
            end
            if (hrp.Position - subExitSpot.Position).Magnitude > 15 then
                B(hrp, subExitSpot, 350, 10)
            end
            return
        end

        if currentDist > 3000 and comm then
            local bp = LocalPlayer:FindFirstChild("Backpack")
            local ch = LocalPlayer.Character
            local hasValk = (bp and bp:FindFirstChild("Valkyrie Helm")) or (ch and ch:FindFirstChild("Valkyrie Helm"))
            if hasValk then
                for _, port in ipairs({
                    Vector3.new(-12500, 337, -7480),
                    Vector3.new(5710, 1015, -255),
                    Vector3.new(-5050, 315, -3150),
                }) do
                    if (pPos - port).Magnitude < 2600 and (hPos - port).Magnitude > 2600 then
                        local okPort = pcall(function() comm:InvokeServer("requestEntrance", port) end)
                        if okPort then
                            TweenManager.CancelCurrent()
                            task.wait(0.4)
                            return
                        end
                    end
                end
            end
        end
    end

    B(hrp, targetCF, customSpeed or 260, snapThreshold)
end

-- ====================================================================
-- 7. COMBAT & FARMING SYSTEM
-- ====================================================================
local Combat = {
    FastAttack = true,
    BringMob = true,
    PreferredWeapon = "Melee",
    HoverY = 12,
    HoverSide = 0,
    AttackRange = 60,
}

local function IsMobAlive(mob)
    if not mob or not mob.Parent then return false end
    local hum = mob:FindFirstChildOfClass("Humanoid")
    return hum and hum.Health > 0
end

local function DisableMobCollision(mob)
    if not mob or not mob.Parent then return end
    pcall(function()
        for _, part in ipairs(mob:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end)
end

local function GetFarmCFrame(mobRoot)
    if not mobRoot then return nil end
    local side = (Combat.PreferredWeapon == "Blox Fruit") and -Combat.HoverSide or Combat.HoverSide
    return CFrame.new(mobRoot.Position + Vector3.new(side, Combat.HoverY, 0))
end

local LastBusoCheck = 0
local function CheckBuso()
    if (tick() - LastBusoCheck) < 10 then return end
    LastBusoCheck = tick()
    task.spawn(function()
        pcall(function()
            local char = LocalPlayer.Character
            if not char then return end
            local hasBuso = char:FindFirstChild("HasBuso")
            local busoLayer = false
            for _, c in ipairs(char:GetChildren()) do
                if c.Name:find("_BusoLayer") then busoLayer = true; break end
            end
            local comm = GetCommF()
            if not hasBuso and not busoLayer and comm then
                comm:InvokeServer("Buso")
            end
        end)
    end)
end

local function IsValidCombatTool(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local tt = tool.ToolTip
    local wt = tool:GetAttribute("WeaponType")
    if tt == Combat.PreferredWeapon or wt == Combat.PreferredWeapon then
        return true
    end
    if tt == "Melee" or tt == "Sword" or wt == "Melee" or wt == "Sword" then
        return true
    end
    return (tt == "" or tt == nil)
        and (wt == nil or wt == "")
        and not tool:FindFirstChild("EatRemote", true)
        and tool.ToolTip ~= "Gun"
        and tool.ToolTip ~= "Blox Fruit"
        and not tool.Name:find("Fruit")
end

local function EquipWeapon()
    pcall(function()
        local bp = LocalPlayer:FindFirstChild("Backpack")
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        if not bp or not char or not hum or hum.Health <= 0 then return end

        local curTool = char:FindFirstChildOfClass("Tool")
        if curTool and (curTool.ToolTip == Combat.PreferredWeapon or curTool:GetAttribute("WeaponType") == Combat.PreferredWeapon) then
            return
        end

        for _, tool in ipairs(bp:GetChildren()) do
            if tool:IsA("Tool") and (tool.ToolTip == Combat.PreferredWeapon or tool:GetAttribute("WeaponType") == Combat.PreferredWeapon) then
                hum:EquipTool(tool)
                return
            end
        end

        -- Fallback to any Melee or Sword tool
        for _, tt in ipairs({ "Melee", "Sword" }) do
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool") and (tool.ToolTip == tt or tool:GetAttribute("WeaponType") == tt) then
                    hum:EquipTool(tool)
                    return
                end
            end
        end

        -- Final fallback: non-fruit, non-gun tool (e.g. starter Combat if ToolTip is blank)
        if not (curTool and IsValidCombatTool(curTool)) then
            for _, tool in ipairs(bp:GetChildren()) do
                if tool:IsA("Tool")
                    and not tool:FindFirstChild("EatRemote", true)
                    and tool.ToolTip ~= "Gun"
                    and tool.ToolTip ~= "Blox Fruit"
                    and not tool.Name:find("Fruit")
                then
                    hum:EquipTool(tool)
                    return
                end
            end
        end
    end)
end

local LastBringMob = nil
local BringSpawnCF = nil

local function SaveMobOrigin(mob, mRoot)
    if mob and mRoot and mob:GetAttribute("OldX") == nil then
        local p = mRoot.Position
        mob:SetAttribute("OldX", p.X)
        mob:SetAttribute("OldY", p.Y)
        mob:SetAttribute("OldZ", p.Z)
    end
end

local function ReleaseMob(mob)
    if not mob or not mob.Parent then return end
    pcall(function()
        local hum = mob:FindFirstChildOfClass("Humanoid")
        local mRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
        if hum and hum.Health > 0 and hum.WalkSpeed == 0 then
            hum.WalkSpeed = 16
        end
        if mRoot then
            local bv = mRoot:FindFirstChild("FarmingVelocity")
            if bv then bv:Destroy() end
            local ox, oy, oz = mob:GetAttribute("OldX"), mob:GetAttribute("OldY"), mob:GetAttribute("OldZ")
            if ox and oy and oz then
                mRoot.CFrame = CFrame.new(ox, oy, oz)
                mRoot.AssemblyLinearVelocity = Vector3.zero
            end
        end
    end)
end

local function FreezeMobPart(mob, targetCF)
    local hum = mob:FindFirstChildOfClass("Humanoid")
    local mRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
    if not hum or hum.Health <= 0 or not mRoot then return end

    SaveMobOrigin(mob, mRoot)
    DisableMobCollision(mob)
    mRoot.AssemblyLinearVelocity = Vector3.zero
    mRoot.AssemblyAngularVelocity = Vector3.zero
    hum.WalkSpeed = 0

    local bv = mRoot:FindFirstChild("FarmingVelocity")
    if not bv then
        bv = Instance.new("BodyVelocity")
        bv.Name = "FarmingVelocity"
        bv.MaxForce = Vector3.new(1e6, 1e6, 1e6)
        bv.Velocity = Vector3.zero
        bv.Parent = mRoot
    end

    if targetCF then
        mRoot.CFrame = targetCF
    end
end

local function BringMob(primaryMob)
    if not Combat.BringMob or not IsMobAlive(primaryMob) then return end
    local primHRP = primaryMob:FindFirstChild("HumanoidRootPart")
    if not primHRP then return end

    -- Wait until player is close enough to hold network ownership before dragging secondary mobs
    local char = LocalPlayer.Character
    local playerHRP = char and char:FindFirstChild("HumanoidRootPart")
    if not playerHRP or (playerHRP.Position - primHRP.Position).Magnitude > 75 then
        return
    end

    EnsureSimulationRadius()

    if LastBringMob ~= primaryMob then
        LastBringMob = primaryMob
        BringSpawnCF = CFrame.new(primHRP.Position)
    end

    FreezeMobPart(primaryMob, nil)

    local enemies = Workspace:FindFirstChild("Enemies")
    if not enemies then return end

    local now = tick()
    local count = 1
    for _, mob in ipairs(enemies:GetChildren()) do
        local ignUntil = mob:GetAttribute("IgnoreBringUntil") or 0
        if mob ~= primaryMob and mob.Name == primaryMob.Name and IsMobAlive(mob) and not mob:GetAttribute("IgnoreGrab") and now >= ignUntil then
            local mRoot = mob:FindFirstChild("HumanoidRootPart")
            if mRoot and (mRoot.Position - primHRP.Position).Magnitude <= 160 and math.abs(mRoot.Position.Y - primHRP.Position.Y) <= 35 and count < 4 then
                FreezeMobPart(mob, BringSpawnCF * CFrame.new(0, math.random(0, 1), math.random(0, 1)))
                count = count + 1
            end
        end
    end
end

local function FireFallbackClick(tool)
    pcall(function()
        if tool then tool:Activate() end
        if VirtualUser then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton1(Vector2.zero)
        end
    end)
end

local function Attack()
    if not Combat.FastAttack then return end
    pcall(function()
        CheckBuso()
        local char = LocalPlayer.Character
        local hum = char and char:FindFirstChildOfClass("Humanoid")
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if not char or not hum or hum.Health <= 0 or not hrp then return end

        local stun = char:FindFirstChild("Stun")
        if stun and (tonumber(stun.Value) or 0) > 0 then return end

        local tool = char:FindFirstChildOfClass("Tool")
        if not IsValidCombatTool(tool) then
            EquipWeapon()
            tool = char:FindFirstChildOfClass("Tool")
        end
        if not tool then return end

        local hitTargets = {}
        local function scanFolder(folder, range, limit)
            if not folder then return end
            for _, mob in ipairs(folder:GetChildren()) do
                if mob ~= char and IsMobAlive(mob) then
                    local part = mob:FindFirstChild("Head") or mob:FindFirstChild("UpperTorso") or mob:FindFirstChild("HumanoidRootPart")
                    if part and (part.Position - hrp.Position).Magnitude <= range then
                        table.insert(hitTargets, { mob, part })
                        if #hitTargets >= limit then break end
                    end
                end
            end
        end

        scanFolder(Workspace:FindFirstChild("Enemies"), Combat.AttackRange, 6)

        if #hitTargets == 0 then return end

        local primaryMob = hitTargets[1][1]
        local primaryPart = hitTargets[1][2]

        -- Damage watchdog: rotate strictly across all 6 protocols every 0.65s until HP drops, then lock WorkingMode
        local targetHum = primaryMob and primaryMob:FindFirstChildOfClass("Humanoid")
        local curHP = targetHum and targetHum.Health
        local needsFallbackClick = false
        if curHP then
            if CombatNet.LastTarget ~= primaryMob then
                CombatNet.LastTarget = primaryMob
                CombatNet.LastTargetHP = curHP
                if CombatNet.LastDamageAt == 0 or CombatNet.WorkingMode ~= nil then
                    CombatNet.LastDamageAt = tick()
                end
            elseif curHP < (CombatNet.LastTargetHP or curHP) then
                CombatNet.LastTargetHP = curHP
                CombatNet.LastDamageAt = tick()
                if CombatNet.ActiveMode then
                    CombatNet.WorkingMode = CombatNet.ActiveMode
                end
            elseif (tick() - CombatNet.LastDamageAt) > 0.65 then
                CombatNet.LastDamageAt = tick()
                CombatNet.WorkingMode = nil
                CombatNet.FailCycle = ((CombatNet.ActiveModeIdx or CombatNet.FailCycle or 0) + 1) % 6
                if CombatNet.ActiveMode == "EncRemote" then
                    CombatNet.SeedValue = nil
                elseif CombatNet.ActiveMode == "SendHits" then
                    CombatNet.SendHitsFn = nil
                    CombatNet.SkipSendHitsUntil = tick() + 20
                end
                needsFallbackClick = true
            end
        end

        -- Blox Fruit M1 support
        if tool.ToolTip == "Blox Fruit" and tool:FindFirstChild("LeftClickRemote") then
            local delta = Vector3.new(primaryPart.Position.X - hrp.Position.X, 0, primaryPart.Position.Z - hrp.Position.Z)
            local dir = delta.Magnitude > 0.001 and delta.Unit or hrp.CFrame.LookVector
            tool.LeftClickRemote:FireServer(dir, 1)
            CombatNet.ActiveMode = "FruitM1"
            return
        end

        EnsureCombatRemotes()

        if not CombatNet.HitToken then
            local coSuffix = tostring(coroutine.running()):sub(11, 15)
            if coSuffix == "" then coSuffix = tostring(math.random(10000, 99999)) end
            CombatNet.HitToken = tostring(LocalPlayer.UserId):sub(2, 4) .. coSuffix
        end

        local headPart = primaryMob:FindFirstChild("Head") or primaryPart
        local restTargets = {}
        for i = 2, #hitTargets do
            restTargets[#restTargets + 1] = hitTargets[i]
        end

        local sentAny = false
        local seedVal = RefreshCombatSeedAsync()

        local function tryMode(modeIdx)
            if modeIdx == 0 then
                -- Encrypted Seeded Remote (tsuo_hub 2026)
                if CombatNet.EncRemote and CombatNet.EncId and seedVal ~= nil and bit32 then
                    if RegisterAttackRemote then RegisterAttackRemote:FireServer(0) end
                    local encTargets = {}
                    for _, pair in ipairs(hitTargets) do
                        local m = pair[1]
                        local added = false
                        for _, bp in ipairs(m:GetChildren()) do
                            if bp:IsA("BasePart") then
                                table.insert(encTargets, { m, bp })
                                added = true
                            end
                        end
                        if not added then
                            table.insert(encTargets, pair)
                        end
                    end
                    local encOk = pcall(function()
                        local xorKey = math.floor(Workspace:GetServerTimeNow() / 10 % 10) + 1
                        local encName = string.gsub("RE/RegisterHit", ".", function(ch)
                            return string.char(bit32.bxor(string.byte(ch), xorKey))
                        end)
                        local remoteObj = (typeof(cloneref) == "function" and cloneref(CombatNet.EncRemote)) or CombatNet.EncRemote
                        remoteObj:FireServer(encName, bit32.bxor(CombatNet.EncId + 909090, seedVal * 2), headPart, encTargets)
                    end)
                    if encOk then
                        CombatNet.ActiveMode = "EncRemote"
                        CombatNet.ActiveModeIdx = 0
                        return true
                    end
                end
            elseif modeIdx == 1 then
                -- Trimmed 2-arg RE/RegisterHit (Banana cat Hub / topi halloween)
                if RegisterHitRemote then
                    if RegisterAttackRemote then RegisterAttackRemote:FireServer(0) end
                    local ok = pcall(function()
                        RegisterHitRemote:FireServer(headPart, restTargets)
                    end)
                    if ok then
                        CombatNet.ActiveMode = "RegHit2_Trim"
                        CombatNet.ActiveModeIdx = 1
                        return true
                    end
                end
            elseif modeIdx == 2 then
                -- Booted 1-arg token + 5-arg RE/RegisterHit with 0.3 attack delay (QuanumOnyx / tsuo_hub)
                if RegisterHitRemote then
                    if RegisterAttackRemote then RegisterAttackRemote:FireServer(0.3) end
                    if not CombatNet.TokenBooted then
                        CombatNet.TokenBooted = true
                        pcall(function() RegisterHitRemote:FireServer(CombatNet.HitToken) end)
                    end
                    local ok = pcall(function()
                        RegisterHitRemote:FireServer(headPart, hitTargets, nil, nil, CombatNet.HitToken)
                    end)
                    if ok then
                        CombatNet.ActiveMode = "RegHit5"
                        CombatNet.ActiveModeIdx = 2
                        return true
                    end
                end
            elseif modeIdx == 3 then
                -- Native SendHitsToServer
                if tick() >= (CombatNet.SkipSendHitsUntil or 0) then
                    local sendFn = ResolveSendHitsToServer()
                    if sendFn then
                        if RegisterAttackRemote then RegisterAttackRemote:FireServer(0) end
                        if CallAsGameThread(sendFn, headPart, restTargets) then
                            CombatNet.ActiveMode = "SendHits"
                            CombatNet.ActiveModeIdx = 3
                            return true
                        else
                            CombatNet.SendHitsFn = nil
                            CombatNet.SkipSendHitsUntil = tick() + 20
                        end
                    end
                end
            elseif modeIdx == 4 then
                -- Full 2-arg RE/RegisterHit (Fast-attack.lua)
                if RegisterHitRemote then
                    if RegisterAttackRemote then RegisterAttackRemote:FireServer(0) end
                    local ok = pcall(function()
                        RegisterHitRemote:FireServer(headPart, hitTargets)
                    end)
                    if ok then
                        CombatNet.ActiveMode = "RegHit2_Full"
                        CombatNet.ActiveModeIdx = 4
                        return true
                    end
                end
            elseif modeIdx == 5 then
                -- 4-arg token RE/RegisterHit
                if RegisterHitRemote then
                    if RegisterAttackRemote then RegisterAttackRemote:FireServer(0) end
                    local ok = pcall(function()
                        RegisterHitRemote:FireServer(headPart, restTargets, nil, CombatNet.HitToken)
                    end)
                    if ok then
                        CombatNet.ActiveMode = "RegHit4"
                        CombatNet.ActiveModeIdx = 5
                        return true
                    end
                end
            end
            return false
        end

        local modeOrder = {
            EncRemote = 0,
            RegHit2_Trim = 1,
            RegHit5 = 2,
            SendHits = 3,
            RegHit2_Full = 4,
            RegHit4 = 5,
        }
        local startIdx = (CombatNet.WorkingMode and modeOrder[CombatNet.WorkingMode]) or (CombatNet.FailCycle or 0)
        for offset = 0, 5 do
            local idx = (startIdx + offset) % 6
            if tryMode(idx) then
                sentAny = true
                break
            end
        end

        if (not sentAny) or needsFallbackClick then
            FireFallbackClick(tool)
        end
    end)
end

task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(0.065)
        Attack()
    end
end)

-- ====================================================================
-- RESTRICTED ITEM & PORTAL ENGINE (Ported from Quest_Hider.lua)
-- ====================================================================
local function HasRestrictedItem()
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    local restricted = {
        "God's Chalice", "Sweet Chalice", "Hallow Essence", "Red Key",
        "Apple", "Banana", "Pineapple", "Flower 1", "Flower 2", "Flower 3"
    }
    for _, name in ipairs(restricted) do
        if (bp and bp:FindFirstChild(name)) or (char and char:FindFirstChild(name)) then
            return true
        end
    end
    return false
end

local function FindPortalRoute(origin, destination)
    local direct = (destination - origin).Magnitude
    if direct < 3000 then return nil end
    local map = Workspace:FindFirstChild("Map")
    local portal = map and map:FindFirstChild("TeleportSpawn", true)
    local entrance = portal and portal:FindFirstChild("Entrance", true)
    local exit = portal and portal:FindFirstChild("Exit", true)
    if entrance and exit and entrance:IsA("BasePart") and exit:IsA("BasePart") then
        for _, reverse in ipairs({ false, true }) do
            local source = reverse and exit or entrance
            local target = reverse and entrance or exit
            local cost = (origin - source.Position).Magnitude + (destination - target.Position).Magnitude + 150
            if cost + 1000 < direct then
                return { Source = source.CFrame, Destination = target.CFrame }
            end
        end
    end
    return nil
end

-- ====================================================================
-- 8. QUEST DATABASE (LEVEL 1 TO 2550+) - COMPLETE BANANA HUB MAPPING
-- ====================================================================
local Data = {}
Data.Places = {
    Sea1 = { 2753915549, 85211729168715 },
    Sea2 = { 4442272183, 79091703265657 },
    Sea3 = { 7449423635, 100117331123089 }
}
Data.Quests = {
	{ Min = 1, Max = 9, Quest = "BanditQuest1", Id = 1, Mob = "Bandit", PosQ = CFrame.new(1059.37, 15.44, 1550.42), PosM = CFrame.new(1145.0, 20.0, 1625.0) },
	{ Min = 10, Max = 14, Quest = "JungleQuest", Id = 1, Mob = "Monkey", PosQ = CFrame.new(-1598.08911, 35.5501175, 153.377838), PosM = CFrame.new(-1448.5180664062, 67.853012084961, 11.465796470642) },
	{ Min = 15, Max = 29, Quest = "JungleQuest", Id = 2, Mob = "Gorilla", PosQ = CFrame.new(-1598.08911, 35.5501175, 153.377838), PosM = CFrame.new(-1129.8836669922, 40.46354675293, -525.42370605469) },
	{ Min = 30, Max = 39, Quest = "BuggyQuest1", Id = 1, Mob = "Pirate", PosQ = CFrame.new(-1141.07483, 4.10001802, 3831.5498), PosM = CFrame.new(-1103.5134277344, 13.752052307129, 3896.0910644531) },
	{ Min = 40, Max = 59, Quest = "BuggyQuest1", Id = 2, Mob = "Brute", PosQ = CFrame.new(-1141.07483, 4.10001802, 3831.5498), PosM = CFrame.new(-1140.0837402344, 14.809885025024, 4322.9213867188) },
	{ Min = 60, Max = 74, Quest = "DesertQuest", Id = 1, Mob = "Desert Bandit", PosQ = CFrame.new(894.488647, 5.14000702, 4392.43359), PosM = CFrame.new(924.7998046875, 6.4486746788025, 4481.5859375) },
	{ Min = 75, Max = 89, Quest = "DesertQuest", Id = 2, Mob = "Desert Officer", PosQ = CFrame.new(894.488647, 5.14000702, 4392.43359), PosM = CFrame.new(1608.2822265625, 8.6142244338989, 4371.0073242188) },
	{ Min = 90, Max = 99, Quest = "SnowQuest", Id = 1, Mob = "Snow Bandit", PosQ = CFrame.new(1389.74451, 88.1519318, -1298.90796), PosM = CFrame.new(1354.3479003906, 87.272773742676, -1393.9465332031) },
	{ Min = 100, Max = 119, Quest = "SnowQuest", Id = 2, Mob = "Snowman", PosQ = CFrame.new(1389.74451, 88.1519318, -1298.90796), PosM = CFrame.new(1201.6412353516, 144.57958984375, -1550.0670166016) },
	{ Min = 120, Max = 149, Quest = "MarineQuest2", Id = 1, Mob = "Chief Petty Officer", PosQ = CFrame.new(-5039.58643, 27.3500385, 4324.68018), PosM = CFrame.new(-4881.2309570312, 22.652044296265, 4273.7524414062) },
	{ Min = 150, Max = 174, Quest = "SkyQuest", Id = 1, Mob = "Sky Bandit", PosQ = CFrame.new(-5406.29, 410.11, -694.04), PosM = CFrame.new(-5091.62, 280.72, -1019.22) },
	{ Min = 175, Max = 189, Quest = "SkyQuest", Id = 2, Mob = "Dark Master", PosQ = CFrame.new(-5406.29, 410.11, -694.04), PosM = CFrame.new(-5269.01, 504.98, -461.12) },
	{ Min = 190, Max = 209, Quest = "PrisonerQuest", Id = 1, Mob = "Prisoner", PosQ = CFrame.new(5308.93115, 1.65517521, 475.120514), PosM = CFrame.new(5098.9736328125, -0.3204058110714, 474.23733520508) },
	{ Min = 210, Max = 249, Quest = "PrisonerQuest", Id = 2, Mob = "Dangerous Prisoner", PosQ = CFrame.new(5308.93115, 1.65517521, 475.120514), PosM = CFrame.new(5654.5634765625, 15.633401870728, 866.29919433594) },
	{ Min = 250, Max = 274, Quest = "ColosseumQuest", Id = 1, Mob = "Toga Warrior", PosQ = CFrame.new(-1580.04663, 6.35000277, -2986.47534), PosM = CFrame.new(-1820.21484375, 51.683856964111, -2740.6650390625) },
	{ Min = 275, Max = 299, Quest = "ColosseumQuest", Id = 2, Mob = "Gladiator", PosQ = CFrame.new(-1580.04663, 6.35000277, -2986.47534), PosM = CFrame.new(-1292.8381347656, 56.380882263184, -3339.0314941406) },
	{ Min = 300, Max = 324, Quest = "MagmaQuest", Id = 1, Mob = "Military Soldier", PosQ = CFrame.new(-5313.37012, 10.9500084, 8515.29395), PosM = CFrame.new(-5411.1645507812, 11.081554412842, 8454.29296875) },
	{ Min = 325, Max = 374, Quest = "MagmaQuest", Id = 2, Mob = "Military Spy", PosQ = CFrame.new(-5313.37012, 10.9500084, 8515.29395), PosM = CFrame.new(-5802.8681640625, 86.262413024902, 8828.859375) },
	{ Min = 375, Max = 399, Quest = "FishmanQuest", Id = 1, Mob = "Fishman Warrior", PosQ = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), PosM = CFrame.new(60878.30078125, 18.482830047607, 1543.7574462891) },
	{ Min = 400, Max = 449, Quest = "FishmanQuest", Id = 2, Mob = "Fishman Commando", PosQ = CFrame.new(61122.65234375, 18.497442245483, 1569.3997802734), PosM = CFrame.new(61922.6328125, 18.482830047607, 1493.9343261719) },
	{ Min = 450, Max = 474, Quest = "SkyExp1Quest", Id = 1, Mob = "God's Guard", PosQ = CFrame.new(-4820.9, 936.8, -1152.0), PosM = CFrame.new(-4227.3, 1088.0, -567.6) },
	{ Min = 475, Max = 524, Quest = "SkyExp1Quest", Id = 2, Mob = "Shanda", PosQ = CFrame.new(-4820.9, 936.8, -1152.0), PosM = CFrame.new(-5956.5, 5467.8, 1750.6) },
	{ Min = 525, Max = 549, Quest = "SkyExp2Quest", Id = 1, Mob = "Royal Squad", PosQ = CFrame.new(-5949.1, 5467.9, 2086.5), PosM = CFrame.new(-6690.0, 5551.4, 1318.3) },
	{ Min = 550, Max = 624, Quest = "SkyExp2Quest", Id = 2, Mob = "Royal Soldier", PosQ = CFrame.new(-5949.1, 5467.9, 2086.5), PosM = CFrame.new(-7138.5, 5541.1, 1050.8) },
	{ Min = 625, Max = 649, Quest = "FountainQuest", Id = 1, Mob = "Galley Pirate", PosQ = CFrame.new(5259.81982, 37.3500175, 4050.0293), PosM = CFrame.new(5551.0219726562, 78.901351928711, 3930.4128417969) },
	{ Min = 650, Max = 699, Quest = "FountainQuest", Id = 2, Mob = "Galley Captain", PosQ = CFrame.new(5259.81982, 37.3500175, 4050.0293), PosM = CFrame.new(5441.9516601562, 42.502059936523, 4950.09375) },
	{ Min = 700, Max = 724, Quest = "Area1Quest", Id = 1, Mob = "Raider", PosQ = CFrame.new(-429.543518, 71.7699966, 1836.18188), PosM = CFrame.new(-728.32672119141, 52.779319763184, 2345.7705078125) },
	{ Min = 725, Max = 774, Quest = "Area1Quest", Id = 2, Mob = "Mercenary", PosQ = CFrame.new(-429.543518, 71.7699966, 1836.18188), PosM = CFrame.new(-1004.3244018555, 80.158866882324, 1424.6193847656) },
	{ Min = 775, Max = 799, Quest = "Area2Quest", Id = 1, Mob = "Swan Pirate", PosQ = CFrame.new(638.43811, 71.769989, 918.282898), PosM = CFrame.new(1068.6643066406, 137.61428833008, 1322.1060791016) },
	{ Min = 800, Max = 874, Quest = "Area2Quest", Id = 2, Mob = "Factory Staff", PosQ = CFrame.new(632.698608, 73.1055908, 918.666321), PosM = CFrame.new(73.078674316406, 81.863441467285, -27.470672607422) },
	{ Min = 875, Max = 899, Quest = "MarineQuest3", Id = 1, Mob = "Marine Lieutenant", PosQ = CFrame.new(-2440.79639, 71.7140732, -3216.06812), PosM = CFrame.new(-2821.3723144531, 75.897277832031, -3070.0891113281) },
	{ Min = 900, Max = 949, Quest = "MarineQuest3", Id = 2, Mob = "Marine Captain", PosQ = CFrame.new(-2440.79639, 71.7140732, -3216.06812), PosM = CFrame.new(-1861.2310791016, 80.176582336426, -3254.6975097656) },
	{ Min = 950, Max = 974, Quest = "ZombieQuest", Id = 1, Mob = "Zombie", PosQ = CFrame.new(-5497.06152, 47.5923004, -795.237061), PosM = CFrame.new(-5657.7768554688, 78.969734191895, -928.68701171875) },
	{ Min = 975, Max = 999, Quest = "ZombieQuest", Id = 2, Mob = "Vampire", PosQ = CFrame.new(-5497.06152, 47.5923004, -795.237061), PosM = CFrame.new(-6037.66796875, 32.184638977051, -1340.6597900391) },
	{ Min = 1000, Max = 1049, Quest = "SnowMountainQuest", Id = 1, Mob = "Snow Trooper", PosQ = CFrame.new(609.858826, 400.119904, -5372.25928), PosM = CFrame.new(549.14733886719, 427.38705444336, -5563.6987304688) },
	{ Min = 1050, Max = 1099, Quest = "SnowMountainQuest", Id = 2, Mob = "Winter Warrior", PosQ = CFrame.new(609.858826, 400.119904, -5372.25928), PosM = CFrame.new(1142.7451171875, 475.63980102539, -5199.4165039062) },
	{ Min = 1100, Max = 1124, Quest = "IceSideQuest", Id = 1, Mob = "Lab Subordinate", PosQ = CFrame.new(-6064.06885, 15.2422857, -4902.97852), PosM = CFrame.new(-5707.4716796875, 15.951709747314, -4513.3920898438) },
	{ Min = 1125, Max = 1174, Quest = "IceSideQuest", Id = 2, Mob = "Horned Warrior", PosQ = CFrame.new(-6064.06885, 15.2422857, -4902.97852), PosM = CFrame.new(-6341.3666992188, 15.951770782471, -5723.162109375) },
	{ Min = 1175, Max = 1199, Quest = "FireSideQuest", Id = 1, Mob = "Magma Ninja", PosQ = CFrame.new(-5428.03174, 15.0622921, -5299.43457), PosM = CFrame.new(-5449.6728515625, 76.658744812012, -5808.2006835938) },
	{ Min = 1200, Max = 1249, Quest = "FireSideQuest", Id = 2, Mob = "Lava Pirate", PosQ = CFrame.new(-5428.03174, 15.0622921, -5299.43457), PosM = CFrame.new(-5213.3315429688, 49.737880706787, -4701.451171875) },
	{ Min = 1250, Max = 1274, Quest = "ShipQuest1", Id = 1, Mob = "Ship Deckhand", PosQ = CFrame.new(1037.80127, 125.092171, 32911.6016), PosM = CFrame.new(1212.0111083984, 150.79205322266, 33059.24609375) },
	{ Min = 1275, Max = 1299, Quest = "ShipQuest1", Id = 2, Mob = "Ship Engineer", PosQ = CFrame.new(1037.80127, 125.092171, 32911.6016), PosM = CFrame.new(919.47863769531, 43.544013977051, 32779.96875) },
	{ Min = 1300, Max = 1324, Quest = "ShipQuest2", Id = 1, Mob = "Ship Steward", PosQ = CFrame.new(968.80957, 125.092171, 33244.125), PosM = CFrame.new(919.43853759766, 129.55599975586, 33436.03515625) },
	{ Min = 1325, Max = 1349, Quest = "ShipQuest2", Id = 2, Mob = "Ship Officer", PosQ = CFrame.new(968.80957, 125.092171, 33244.125), PosM = CFrame.new(1036.0179443359, 181.4390411377, 33315.7265625) },
	{ Min = 1350, Max = 1374, Quest = "FrostQuest", Id = 1, Mob = "Arctic Warrior", PosQ = CFrame.new(5667.6582, 26.7997818, -6486.08984), PosM = CFrame.new(5966.24609375, 62.970020294189, -6179.3828125) },
	{ Min = 1375, Max = 1424, Quest = "FrostQuest", Id = 2, Mob = "Snow Lurker", PosQ = CFrame.new(5667.6582, 26.7997818, -6486.08984), PosM = CFrame.new(5407.0737304688, 69.194374084473, -6880.8803710938) },
	{ Min = 1425, Max = 1449, Quest = "ForgottenQuest", Id = 1, Mob = "Sea Soldier", PosQ = CFrame.new(-3054.44458, 235.544281, -10142.8193), PosM = CFrame.new(-3028.2236328125, 64.674514770508, -9775.4267578125) },
	{ Min = 1450, Max = 1499, Quest = "ForgottenQuest", Id = 2, Mob = "Water Fighter", PosQ = CFrame.new(-3054.44458, 235.544281, -10142.8193), PosM = CFrame.new(-3352.9013671875, 285.01556396484, -10534.841796875) },
	{ Min = 1500, Max = 1524, Quest = "PiratePortQuest", Id = 1, Mob = "Pirate Millionaire", PosQ = CFrame.new(-290.07, 42.9, 5581.59), PosM = CFrame.new(-246, 47.31, 5584.1) },
	{ Min = 1525, Max = 1574, Quest = "PiratePortQuest", Id = 2, Mob = "Pistol Billionaire", PosQ = CFrame.new(-290.07, 42.9, 5581.59), PosM = CFrame.new(-187.33, 86.24, 6013.51) },
	{ Min = 1575, Max = 1599, Quest = "DragonCrewQuest", Id = 1, Mob = "Dragon Crew Warrior", PosQ = CFrame.new(6737.06055, 127.417763, -712.300659), PosM = CFrame.new(6709.76367, 52.3442993, -1139.02966) },
	{ Min = 1600, Max = 1624, Quest = "DragonCrewQuest", Id = 2, Mob = "Dragon Crew Archer", PosQ = CFrame.new(6737.06055, 127.417763, -712.300659), PosM = CFrame.new(6668.76172, 481.376923, 329.12207) },
	{ Min = 1625, Max = 1649, Quest = "VenomCrewQuest", Id = 1, Mob = "Hydra Enforcer", PosQ = CFrame.new(5206.4018554688, 1004.1049804688, 748.35046386719), PosM = CFrame.new(4547.11523, 1003.10217, 334.194824) },
	{ Min = 1650, Max = 1699, Quest = "VenomCrewQuest", Id = 2, Mob = "Venomous Assailant", PosQ = CFrame.new(5206.4018554688, 1004.1049804688, 748.35046386719), PosM = CFrame.new(4674.92676, 1134.82654, 996.308838) },
	{ Min = 1700, Max = 1724, Quest = "MarineTreeIsland", Id = 1, Mob = "Marine Commodore", PosQ = CFrame.new(2180.54126, 27.8156815, -6741.5498), PosM = CFrame.new(2286.0078125, 73.133918762207, -7159.8090820312) },
	{ Min = 1725, Max = 1774, Quest = "MarineTreeIsland", Id = 2, Mob = "Marine Rear Admiral", PosQ = CFrame.new(2179.98828125, 28.731239318848, -6740.0551757813), PosM = CFrame.new(3656.7736816406, 160.52406311035, -7001.5986328125) },
	{ Min = 1775, Max = 1799, Quest = "DeepForestIsland3", Id = 1, Mob = "Fishman Raider", PosQ = CFrame.new(-10581.6563, 330.872955, -8761.18652), PosM = CFrame.new(-10407.526367188, 331.76263427734, -8368.5166015625) },
	{ Min = 1800, Max = 1824, Quest = "DeepForestIsland3", Id = 2, Mob = "Fishman Captain", PosQ = CFrame.new(-10581.6563, 330.872955, -8761.18652), PosM = CFrame.new(-10994.701171875, 352.38140869141, -9002.1103515625) },
	{ Min = 1825, Max = 1849, Quest = "DeepForestIsland", Id = 1, Mob = "Forest Pirate", PosQ = CFrame.new(-13234.04, 331.488495, -7625.40137), PosM = CFrame.new(-13274.478515625, 332.37814331055, -7769.5805664062) },
	{ Min = 1850, Max = 1899, Quest = "DeepForestIsland", Id = 2, Mob = "Mythological Pirate", PosQ = CFrame.new(-13234.04, 331.488495, -7625.40137), PosM = CFrame.new(-13680.607421875, 501.08154296875, -6991.189453125) },
	{ Min = 1900, Max = 1924, Quest = "DeepForestIsland2", Id = 1, Mob = "Jungle Pirate", PosQ = CFrame.new(-12680.3818, 389.971039, -9902.01953), PosM = CFrame.new(-12256.16015625, 331.73828125, -10485.836914062) },
	{ Min = 1925, Max = 1974, Quest = "DeepForestIsland2", Id = 2, Mob = "Musketeer Pirate", PosQ = CFrame.new(-12680.3818, 389.971039, -9902.01953), PosM = CFrame.new(-13457.904296875, 391.54565429688, -9859.177734375) },
	{ Min = 1975, Max = 1999, Quest = "HauntedQuest1", Id = 1, Mob = "Reborn Skeleton", PosQ = CFrame.new(-9479.2168, 141.215088, 5566.09277), PosM = CFrame.new(-8763.7236328125, 165.72299194336, 6159.8618164062) },
	{ Min = 2000, Max = 2024, Quest = "HauntedQuest1", Id = 2, Mob = "Living Zombie", PosQ = CFrame.new(-9479.2168, 141.215088, 5566.09277), PosM = CFrame.new(-10144.131835938, 138.6266784668, 5838.0888671875) },
	{ Min = 2025, Max = 2049, Quest = "HauntedQuest2", Id = 1, Mob = "Demonic Soul", PosQ = CFrame.new(-9516.99316, 172.017181, 6078.46533), PosM = CFrame.new(-9505.8720703125, 172.10482788086, 6158.9931640625) },
	{ Min = 2050, Max = 2074, Quest = "HauntedQuest2", Id = 2, Mob = "Posessed Mummy", PosQ = CFrame.new(-9516.99316, 172.017181, 6078.46533), PosM = CFrame.new(-9582.0224609375, 6.2515273094177, 6205.478515625) },
	{ Min = 2075, Max = 2099, Quest = "NutsIslandQuest", Id = 1, Mob = "Peanut Scout", PosQ = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875), PosM = CFrame.new(-2143.2419433594, 47.721984863281, -10029.995117188) },
	{ Min = 2100, Max = 2124, Quest = "NutsIslandQuest", Id = 2, Mob = "Peanut President", PosQ = CFrame.new(-2104.3908691406, 38.104167938232, -10194.21875), PosM = CFrame.new(-1859.3540039062, 38.103168487549, -10422.4296875) },
	{ Min = 2125, Max = 2149, Quest = "IceCreamIslandQuest", Id = 1, Mob = "Ice Cream Chef", PosQ = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438), PosM = CFrame.new(-872.24658203125, 65.81957244873, -10919.95703125) },
	{ Min = 2150, Max = 2199, Quest = "IceCreamIslandQuest", Id = 2, Mob = "Ice Cream Commander", PosQ = CFrame.new(-820.64825439453, 65.819526672363, -10965.795898438), PosM = CFrame.new(-558.06103515625, 112.04895782471, -11290.774414062) },
	{ Min = 2200, Max = 2224, Quest = "CakeQuest1", Id = 1, Mob = "Cookie Crafter", PosQ = CFrame.new(-2021.32007, 37.7982254, -12028.7295), PosM = CFrame.new(-2374.13671875, 37.798263549805, -12125.30859375) },
	{ Min = 2225, Max = 2249, Quest = "CakeQuest1", Id = 2, Mob = "Cake Guard", PosQ = CFrame.new(-2021.32007, 37.7982254, -12028.7295), PosM = CFrame.new(-1598.3070068359, 43.773197174072, -12244.581054688) },
	{ Min = 2250, Max = 2274, Quest = "CakeQuest2", Id = 1, Mob = "Baking Staff", PosQ = CFrame.new(-1927.91602, 37.7981339, -12842.5391), PosM = CFrame.new(-1887.8099365234, 77.618507385254, -12998.350585938) },
	{ Min = 2275, Max = 2299, Quest = "CakeQuest2", Id = 2, Mob = "Head Baker", PosQ = CFrame.new(-1927.91602, 37.7981339, -12842.5391), PosM = CFrame.new(-2216.1882324219, 82.884521484375, -12869.293945312) },
	{ Min = 2300, Max = 2324, Quest = "ChocQuest1", Id = 1, Mob = "Cocoa Warrior", PosQ = CFrame.new(233.22836303711, 29.876001358032, -12201.233398438), PosM = CFrame.new(-21.553283691406, 80.574996948242, -12352.387695312) },
	{ Min = 2325, Max = 2349, Quest = "ChocQuest1", Id = 2, Mob = "Chocolate Bar Battler", PosQ = CFrame.new(233.22836303711, 29.876001358032, -12201.233398438), PosM = CFrame.new(582.59057617188, 77.188095092773, -12463.162109375) },
	{ Min = 2350, Max = 2374, Quest = "ChocQuest2", Id = 1, Mob = "Sweet Thief", PosQ = CFrame.new(150.50663757324, 30.693693161011, -12774.502929688), PosM = CFrame.new(165.1884765625, 76.058853149414, -12600.836914062) },
	{ Min = 2375, Max = 2399, Quest = "ChocQuest2", Id = 2, Mob = "Candy Rebel", PosQ = CFrame.new(150.50663757324, 30.693693161011, -12774.502929688), PosM = CFrame.new(134.86563110352, 77.247680664062, -12876.547851562) },
	{ Min = 2400, Max = 2424, Quest = "CandyQuest1", Id = 1, Mob = "Candy Pirate", PosQ = CFrame.new(-1150.0400390625, 20.378934860229, -14446.334960938), PosM = CFrame.new(-1310.5003662109, 26.016523361206, -14562.404296875) },
	{ Min = 2425, Max = 2449, Quest = "CandyQuest1", Id = 2, Mob = "Snow Demon", PosQ = CFrame.new(-1150.0400390625, 20.378934860229, -14446.334960938), PosM = CFrame.new(-936.15, 14.0, -14552.5) },
	{ Min = 2450, Max = 2474, Quest = "TikiQuest1", Id = 1, Mob = "Isle Outlaw", PosQ = CFrame.new(-16548.8164, 55.6059914, -172.8125), PosM = CFrame.new(-16479.900390625, 226.6117401123, -300.31143188477) },
	{ Min = 2475, Max = 2499, Quest = "TikiQuest1", Id = 2, Mob = "Island Boy", PosQ = CFrame.new(-16548.8164, 55.6059914, -172.8125), PosM = CFrame.new(-16849.396484375, 192.86505126953, -150.78532409668) },
	{ Min = 2500, Max = 2524, Quest = "TikiQuest2", Id = 1, Mob = "Sun-kissed Warrior", PosQ = CFrame.new(-16538, 55, 1049), PosM = CFrame.new(-16347, 64, 984) },
	{ Min = 2525, Max = 2549, Quest = "TikiQuest2", Id = 2, Mob = "Isle Champion", PosQ = CFrame.new(-16541.0215, 57.3082275, 1051.46118), PosM = CFrame.new(-16602.1015625, 130.38734436035, 1087.2456054688) },
	{ Min = 2550, Max = 2574, Quest = "TikiQuest3", Id = 1, Mob = "Serpent Hunter", PosQ = CFrame.new(-16668.03, 105.32, 1568.6), PosM = CFrame.new(-16645.64, 163.09, 1352.87) },
	{ Min = 2575, Max = 2599, Quest = "TikiQuest3", Id = 2, Mob = "Skull Slayer", PosQ = CFrame.new(-16668.03, 105.32, 1568.6), PosM = CFrame.new(-16709.49, 419.68, 1751.09) },
	{ Min = 2600, Max = 2624, Quest = "SubmergedQuest1", Id = 1, Mob = "Reef Bandit", PosQ = CFrame.new(10778.875, -2087.72437, 9265.18359), PosM = CFrame.new(11019.1318, -2146.06812, 9342.3916) },
	{ Min = 2625, Max = 2649, Quest = "SubmergedQuest1", Id = 2, Mob = "Coral Pirate", PosQ = CFrame.new(10778.875, -2087.72437, 9265.18359), PosM = CFrame.new(10808.6006, -2030.36145, 9364.2334) },
	{ Min = 2650, Max = 2674, Quest = "SubmergedQuest2", Id = 1, Mob = "Sea Chanter", PosQ = CFrame.new(10880.6855, -2086.20044, 10032.624), PosM = CFrame.new(10671.2715, -2057.59155, 10047.2588) },
	{ Min = 2675, Max = 2699, Quest = "SubmergedQuest2", Id = 2, Mob = "Ocean Prophet", PosQ = CFrame.new(10880.6855, -2086.20044, 10032.624), PosM = CFrame.new(11008.5195, -2007.72839, 10223.0791) },
	{ Min = 2700, Max = 2724, Quest = "SubmergedQuest3", Id = 1, Mob = "High Disciple", PosQ = CFrame.new(9640.08789, -1992.44507, 9613.65234), PosM = CFrame.new(9750.41602, -1966.93884, 9753.36035) },
	{ Min = 2725, Max = 9999, Quest = "SubmergedQuest3", Id = 2, Mob = "Grand Devotee", PosQ = CFrame.new(9640.08789, -1992.44507, 9613.65234), PosM = CFrame.new(9611.70508, -1993.47119, 9882.68848) },
}

local SubmergedUnlockCache = { Checked = false, Unlocked = false, At = 0 }
local function IsSubmergedUnlocked()
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hrp and hrp.Position.Y < -1000 then
        SubmergedUnlockCache.Unlocked = true
        SubmergedUnlockCache.Checked = true
        return true
    end
    if SubmergedUnlockCache.Checked and SubmergedUnlockCache.Unlocked then
        return true
    end
    if (tick() - SubmergedUnlockCache.At) < 15 then
        return SubmergedUnlockCache.Unlocked
    end
    SubmergedUnlockCache.At = tick()
    SubmergedUnlockCache.Checked = true
    pcall(function()
        local net = ReplicatedStorage:FindFirstChild("Modules") and ReplicatedStorage.Modules:FindFirstChild("Net")
        local rf = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
        if rf then
            local res = rf:InvokeServer("AskKilledTikiBoss")
            SubmergedUnlockCache.Unlocked = (res == true)
        end
    end)
    return SubmergedUnlockCache.Unlocked
end

function Data.GetSea()
    local placeId = game.PlaceId
    if table.find(Data.Places.Sea1, placeId) then return 1
    elseif table.find(Data.Places.Sea2, placeId) then return 2
    elseif table.find(Data.Places.Sea3, placeId) then return 3 end
    return 1
end

function Data.GetQuest(lvl)
    lvl = tonumber(lvl) or 1
    local currentSea = Data.GetSea()
    if currentSea == 1 and lvl >= 700 then
        lvl = 650
    elseif currentSea == 2 and lvl >= 1500 then
        lvl = 1450
    elseif currentSea == 3 and lvl >= 2600 and not IsSubmergedUnlocked() then
        lvl = 2575
    end
    for _, q in ipairs(Data.Quests) do
        if lvl >= q.Min and lvl <= q.Max then
            return q
        end
    end
    local best = Data.Quests[1]
    for _, q in ipairs(Data.Quests) do
        if lvl >= q.Min then best = q else break end
    end
    return best
end

local InvCache = { Data = nil, At = 0 }
local function HasItem(itemName)
    local bp = LocalPlayer:FindFirstChild("Backpack")
    local char = LocalPlayer.Character
    if (bp and bp:FindFirstChild(itemName)) or (char and char:FindFirstChild(itemName)) then
        return true
    end
    local now = tick()
    if (now - InvCache.At) >= 5 then
        InvCache.At = now
        pcall(function()
            local comm = GetCommF()
            if comm then
                local inv = comm:InvokeServer("getInventory")
                if type(inv) == "table" then
                    InvCache.Data = inv
                end
            end
        end)
    end
    if type(InvCache.Data) == "table" then
        for _, item in ipairs(InvCache.Data) do
            if item.Name == itemName then return true end
        end
    end
    return false
end

local function PressKey(key)
    pcall(function()
        VirtualInputManager:SendKeyEvent(true, key, false, game)
        task.wait(0.1)
        VirtualInputManager:SendKeyEvent(false, key, false, game)
    end)
end

local function CollectVisibleGuiText(rootGui)
    local parts = {}
    for _, obj in ipairs(rootGui:GetDescendants()) do
        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Visible and obj.Text and obj.Text ~= "" then
            table.insert(parts, obj.Text)
        end
    end
    return table.concat(parts, " ")
end

local GuideCache = { Mod = nil, LastTry = 0 }
local function GetGuideData()
    if not GuideCache.Mod and (tick() - GuideCache.LastTry) >= 5 then
        GuideCache.LastTry = tick()
        pcall(function()
            local gm = ReplicatedStorage:FindFirstChild("GuideModule")
            if gm and typeof(require) == "function" then
                GuideCache.Mod = require(gm)
            end
        end)
    end
    return GuideCache.Mod and GuideCache.Mod.Data
end

local QUEST_NPC_HINTS = {
    SkyQuest = { "Sky Quest Giver 1", "Sky Quest Giver" },
    SkyExp1Quest = { "Sky Quest Giver 2", "Sky Area 1 Quest Giver", "Mole" },
    SkyExp2Quest = { "Sky Quest Giver 3", "Sky Area 2 Quest Giver" },
    SubmergedQuest1 = { "Submerged Quest Giver 1" },
    SubmergedQuest2 = { "Submerged Quest Giver 2" },
    SubmergedQuest3 = { "Submerged Quest Giver 3" },
}

local function ResolveQuestNPCByName(npcName)
    if not npcName then return nil end
    local wsNPCs = Workspace:FindFirstChild("NPCs")
    if wsNPCs then
        local npc = wsNPCs:FindFirstChild(npcName)
        if npc then
            local root = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
            local pos = root and root.Position or (npc:IsA("Model") and npc:GetPivot().Position)
            if pos and pos.Magnitude > 50 then return CFrame.new(pos) end
        end
    end
    local okNM, nm = pcall(function()
        local mod = ReplicatedStorage:FindFirstChild("NPCManager")
        return mod and require(mod) or nil
    end)
    if okNM and nm and type(nm.getNPCsByName) == "function" then
        local okList, list = pcall(function() return nm.getNPCsByName(npcName) end)
        if okList and type(list) == "table" and list[1] and list[1]._modelState and list[1]._modelState._instance then
            local inst = list[1]._modelState._instance
            local okP, cf = pcall(function()
                local root = inst:FindFirstChild("HumanoidRootPart")
                return (root and root.CFrame) or inst:GetPivot()
            end)
            if okP and cf and cf.Position.Magnitude > 50 then
                return CFrame.new(cf.Position)
            end
        end
    end
    return nil
end

local function GetLiveQuestNPCCF(questName, questLevel)
    local gd = GetGuideData()
    local npcList = gd and gd.NPCList
    if type(npcList) == "table" then
        local fallbackPos = nil
        local fallbackName = nil
        for _, info in pairs(npcList) do
            if type(info) == "table" and info.InternalQuestName == questName then
                local matchedLevel = false
                if type(info.Levels) == "table" and questLevel then
                    for _, lv in pairs(info.Levels) do
                        if tonumber(lv) == questLevel then
                            matchedLevel = true
                            break
                        end
                    end
                end
                local pos = info.Position and (typeof(info.Position) == "CFrame" and info.Position.Position or info.Position)
                local cf = (typeof(pos) == "Vector3" and pos.Magnitude > 50) and CFrame.new(pos) or ResolveQuestNPCByName(info.NPCName)
                if cf then
                    if matchedLevel then
                        return cf
                    end
                    fallbackPos = fallbackPos or cf
                    fallbackName = fallbackName or info.NPCName
                end
            end
        end
        if fallbackPos then return fallbackPos end
        if fallbackName then
            local cf = ResolveQuestNPCByName(fallbackName)
            if cf then return cf end
        end
    end
    local hints = QUEST_NPC_HINTS[questName]
    if hints then
        for _, npcName in ipairs(hints) do
            local cf = ResolveQuestNPCByName(npcName)
            if cf then return cf end
        end
    end
    return nil
end

local function CloseQuestDialogue()
    pcall(function()
        local dc = ReplicatedStorage:FindFirstChild("DialogueController")
        if dc and typeof(require) == "function" then
            local ok, mod = pcall(require, dc)
            if ok and mod and mod.close then
                pcall(mod.close)
            end
        end
        local pgui = LocalPlayer:FindFirstChild("PlayerGui")
        if not pgui then return end
        for _, guiName in ipairs({ "Main", "Main (minimal)" }) do
            local gui = pgui:FindFirstChild(guiName)
            local dlg = gui and gui:FindFirstChild("Dialogue", true)
            if dlg and dlg:IsA("GuiObject") and dlg.Visible then
                for _, child in ipairs(dlg:GetDescendants()) do
                    if child:IsA("TextButton") and child.Visible then
                        local txt = (child.Text or ""):lower()
                        if txt:find("nevermind", 1, true) or txt:find("cancel", 1, true) or child.Name == "Cancel" or child.Name == "Option3" then
                            if typeof(getconnections) == "function" then
                                for _, sig in ipairs({ child.Activated, child.MouseButton1Click }) do
                                    for _, conn in ipairs(getconnections(sig)) do
                                        pcall(function() conn:Fire() end)
                                    end
                                end
                            end
                        end
                    end
                end
                dlg.Visible = false
                local ch = LocalPlayer.Character
                local hrpNow = ch and ch:FindFirstChild("HumanoidRootPart")
                local humNow = ch and ch:FindFirstChildOfClass("Humanoid")
                if hrpNow and hrpNow.Anchored and (not humNow or not humNow.Sit) then
                    hrpNow.Anchored = false
                end
            end
        end
    end)
end

local function GetActiveQuestState()
    -- 0. Check GuideModule.Data.QuestData.Task (new reworked islands & unified server state)
    local gd = GetGuideData()
    local qData = gd and gd.QuestData
    if type(qData) == "table" and type(qData.Task) == "table" then
        local mobKey = next(qData.Task)
        if mobKey ~= nil then
            return true, tostring(mobKey)
        end
    end

    local pgui = LocalPlayer:FindFirstChild("PlayerGui")
    if not pgui then return false, nil end

    -- 1. Check TrackedQuestFrame (reworked islands UI: header / description / visible text)
    local tqf = pgui:FindFirstChild("TrackedQuestFrame")
    if tqf then
        local tqfActive = (tqf:IsA("LayerCollector") and tqf.Enabled) or (tqf:IsA("GuiObject") and tqf.Visible)
        local inner = tqf:FindFirstChild("Frame")
        if tqfActive and (not inner or inner.Visible) then
            local frame = inner or tqf
            local descLabel = frame:FindFirstChild("description")
            local headerContainer = frame:FindFirstChild("header")
            local headerLabel = headerContainer and headerContainer:FindFirstChild("textLabel")
            local innerHeader = headerLabel and headerLabel:FindFirstChild("textLabel")
            local headerTxt = (innerHeader and innerHeader.Text) or (headerLabel and headerLabel.Text)
            local descTxt = (descLabel and descLabel.Text ~= "" and descLabel.Text) or nil
            if descTxt and descTxt:upper() ~= "QUEST" then
                return true, descTxt
            elseif headerTxt and headerTxt ~= "" and headerTxt:upper() ~= "QUEST" then
                return true, headerTxt
            end
            local txt = CollectVisibleGuiText(frame)
            local cleanTxt = txt:gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
            if cleanTxt ~= "" and cleanTxt:upper() ~= "QUEST" then
                return true, cleanTxt
            end
        end
    end

    -- 2. Check Old Quest UI in Main & Main (minimal) and any visible PlayerGui quest/Defeat label (v30+)
    local function isEffectivelyVisible(obj)
        local cur = obj
        while cur and cur.Parent do
            if cur:IsA("LayerCollector") then
                return cur.Enabled
            elseif cur:IsA("GuiObject") and not cur.Visible then
                return false
            elseif cur.Name == "PlayerGui" then
                return true
            end
            cur = cur.Parent
        end
        return true
    end

    local ignoredGuis = {
        BananaKaitunStatsHUD = true,
        BananaKaitunStandalone = true,
        Chat = true,
        BubbleChat = true,
        Freecam = true,
    }

    for _, guiName in ipairs({ "Main", "Main (minimal)" }) do
        local gui = pgui:FindFirstChild(guiName)
        if gui then
            for _, desc in ipairs(gui:GetDescendants()) do
                if desc.Name == "Quest" and desc:IsA("GuiObject") and isEffectivelyVisible(desc) then
                    local container = desc:FindFirstChild("Container")
                    if container then
                        local questTitle = container:FindFirstChild("QuestTitle")
                        local title = questTitle and questTitle:FindFirstChild("Title")
                        if title and title.Text and title.Text ~= "" and title.Text:upper() ~= "QUEST" then
                            return true, tostring(title.Text):gsub("<[^>]+>", "")
                        end
                    end
                    local fallbackTxt = CollectVisibleGuiText(desc):gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
                    if fallbackTxt ~= "" and fallbackTxt:upper() ~= "QUEST" then
                        return true, fallbackTxt
                    end
                    local rawParts = {}
                    for _, obj in ipairs(desc:GetDescendants()) do
                        if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text and obj.Text ~= "" then
                            local clean = tostring(obj.Text):gsub("<[^>]+>", "")
                            if clean:upper() ~= "QUEST" then
                                table.insert(rawParts, clean)
                            end
                        end
                    end
                    return true, table.concat(rawParts, " ")
                end
            end
        end
    end

    -- 3. Universal PlayerGui fallback: scan any enabled GUI for visible "Defeat ..." tracker text (excludes Dialogue)
    for _, gui in ipairs(pgui:GetChildren()) do
        if not ignoredGuis[gui.Name] and ((gui:IsA("LayerCollector") and gui.Enabled) or (gui:IsA("GuiObject") and gui.Visible)) then
            for _, obj in ipairs(gui:GetDescendants()) do
                if (obj:IsA("TextLabel") or obj:IsA("TextButton")) and obj.Text and obj.Text ~= "" and isEffectivelyVisible(obj) then
                    local inDlg = false
                    local anc = obj.Parent
                    while anc and anc ~= gui do
                        if anc.Name == "Dialogue" or anc.Name == "Dialog" then
                            inDlg = true
                            break
                        end
                        anc = anc.Parent
                    end
                    if not inDlg then
                        local plain = tostring(obj.Text):gsub("<[^>]+>", ""):gsub("%s+", " "):gsub("^%s*(.-)%s*$", "%1")
                        local low = plain:lower()
                        if low:find("defeat", 1, true) and (plain:match("%(%s*%d+%s*/%s*%d+%s*%)") or low:match("defeat%s+%d+")) then
                            return true, plain
                        end
                    end
                end
            end
        end
    end

    return false, nil
end

local function HasActiveQuest()
    local active = GetActiveQuestState()
    return active
end

-- ====================================================================
-- 9. BANANAHUB BACKGROUND SERVICES (FRUIT SNIPER, AUTO CHAT, HAKI)
-- ====================================================================

-- Auto Stat Allocator (Melee & Defense first, then Sword once capped)
task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(3)
        pcall(function()
            local data = LocalPlayer:FindFirstChild("Data")
            local pointsVal = data and data:FindFirstChild("Points")
            local points = pointsVal and pointsVal.Value or 0
            local comm = GetCommF()
            if points > 0 and comm then
                local toAdd = math.min(points, 25)
                comm:InvokeServer("AddPoint", "Melee", toAdd)
                comm:InvokeServer("AddPoint", "Defense", toAdd)
                local remPoints = pointsVal and pointsVal.Value or 0
                if remPoints == points then
                    comm:InvokeServer("AddPoint", "Sword", math.min(remPoints, 25))
                end
            end
        end)
    end
end)

-- Fruit Gacha, Storage & Sniper Shop
task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(10)
        pcall(function()
            local comm = GetCommF()
            if comm then
                local d = LocalPlayer:FindFirstChild("Data")
                local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
                local bp = LocalPlayer.Backpack
                local char = LocalPlayer.Character
                local hasCombatOnly = (char and char:FindFirstChild("Combat")) or (bp and bp:FindFirstChild("Combat"))
                if (not hasCombatOnly and beli >= 100000) or beli >= 300000 then
                    comm:InvokeServer("Cousin", "Buy")
                end
                for _, container in ipairs({ bp, char }) do
                    if container then
                        for _, tool in ipairs(container:GetChildren()) do
                            if tool:IsA("Tool") and tool.Name:find("Fruit") and not tool:FindFirstChild("Stored") then
                                local clean = tool.Name:gsub(" Fruit", "")
                                local orig = tool:GetAttribute("OriginalName") or (clean .. "-" .. clean)
                                comm:InvokeServer("StoreFruit", orig, tool)
                                local t = Instance.new("BoolValue", tool)
                                t.Name = "Stored"
                            end
                        end
                    end
                end

                -- Sniper Fruit Shop
                local sniper = GH["Sniper Fruit Shop"]
                if sniper and sniper["Enabled"] and sniper["Fruit"] then
                    for _, fruitName in ipairs(sniper["Fruit"]) do
                        pcall(function()
                            comm:InvokeServer("BuyFruit", fruitName)
                        end)
                    end
                end
            end
        end)
    end
end)

-- Buy Haki Engine (Enhancement, Skyjump, Flash Step, Observation)
task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(15)
        pcall(function()
            local haki = GH["Buy Haki"]
            local comm = GetCommF()
            local d = LocalPlayer:FindFirstChild("Data")
            local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
            local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
            if haki and comm then
                if haki["Skyjump"] and beli >= 10000 then comm:InvokeServer("BuyHaki", "Geppo") end
                if haki["Enhancement"] and beli >= 25000 then comm:InvokeServer("BuyHaki", "Buso") end
                if haki["Flash Step"] and beli >= 100000 then comm:InvokeServer("BuyHaki", "Soru") end
                if haki["Observation"] and lvl >= 300 and beli >= 750000 and Data.GetSea() == 1 then comm:InvokeServer("KenTalk", "Buy") end
            end
        end)
    end
end)

-- Auto Chat
task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(20)
        pcall(function()
            local ac = GH["Auto Chat"]
            if ac and ac["Enabled"] and ac["Text"] and ac["Text"] ~= "" then
                local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
                local sayMsg = chatEvents and chatEvents:FindFirstChild("SayMessageRequest")
                if sayMsg then
                    sayMsg:FireServer(ac["Text"], "All")
                end
            end
        end)
    end
end)

-- ====================================================================
-- 10. RACE EVOLUTION ENGINE (V2, V3, & V4)
-- ====================================================================
local Race = {
    AutoRaceV2 = true,
    AutoRaceV3 = true,
    AutoRaceV4 = true,
    AutoMirageGear = true,
    AutoPullLever = true,
    AutoTrial = true,
    AutoAncientClock = true,
    SelectGear = "Alpha",

    AlchemistCF     = CFrame.new(-2777.60, 72.96, -3571.42),
    AroweCF         = CFrame.new(86.37, 24.81, 2865.12),
    GreatTreePeakCF = CFrame.new(3032.78, 2280.85, -7325.48),
    TempleOfTimeCF  = CFrame.new(28282.57, 14896.85, 105.10),
    AncientClockCF  = CFrame.new(28576.47, 14935.95, 75.47),
}

-- Synchronize with BananaHub "Get Items"
if GH["Get Items"] then
    if GH["Get Items"]["Upgrade Race V2-V3"] ~= nil then
        Race.AutoRaceV2 = GH["Get Items"]["Upgrade Race V2-V3"]
        Race.AutoRaceV3 = GH["Get Items"]["Upgrade Race V2-V3"]
    end
    if GH["Get Items"]["Auto Pull Lever"] ~= nil then
        Race.AutoRaceV4 = GH["Get Items"]["Auto Pull Lever"]
        Race.AutoPullLever = GH["Get Items"]["Auto Pull Lever"]
    end
end

local function IsNight()
    local clock = Lighting.ClockTime
    return (clock >= 18 or clock <= 5.5)
end

local function GetPlayerBeli()
    local d = LocalPlayer:FindFirstChild("Data")
    return d and d:FindFirstChild("Beli") and d.Beli.Value or 0
end

local function GetPlayerRace()
    local d = LocalPlayer:FindFirstChild("Data")
    return d and d:FindFirstChild("Race") and d.Race.Value or "Human"
end

function Race.DoRaceV2()
    if not Race.AutoRaceV2 or not CommF or Data.GetSea() ~= 2 then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    if not d or not d:FindFirstChild("Level") or d.Level.Value < 850 then return false end

    local state = CommF:InvokeServer("Alchemist", "1")
    if state == 0 then
        toTarget(Race.AlchemistCF, 6)
        CommF:InvokeServer("Alchemist", "2")
        return true
    elseif state == 1 then
        if not HasItem("Flower 1") then
            local f1 = Workspace:FindFirstChild("Flower1")
            if f1 and f1.Transparency < 1 then
                toTarget(f1.CFrame, 3)
                return true
            end
        elseif not HasItem("Flower 2") then
            local f2 = Workspace:FindFirstChild("Flower2")
            if f2 and f2.Transparency < 1 then
                toTarget(f2.CFrame, 3)
                return true
            end
        elseif not HasItem("Flower 3") then
            if HasItem("Flower 1") and HasItem("Flower 2") then
                local enemies = Workspace:FindFirstChild("Enemies")
                local mob = enemies and enemies:FindFirstChild("Swan Pirate")
                if mob and IsMobAlive(mob) then
                    local root = mob:FindFirstChild("HumanoidRootPart")
                    if root then
                        toTarget(GetFarmCFrame(root), 5)
                        BringMob(mob)
                        EquipWeapon()
                        return true
                    end
                end
            end
        end
        return false
    elseif state == 2 then
        if GetPlayerBeli() >= 500000 then
            toTarget(Race.AlchemistCF, 6)
            CommF:InvokeServer("Alchemist", "3")
            return true
        end
        return false
    end
    return false
end

function Race.DoRaceV3()
    if not Race.AutoRaceV3 or not CommF or Data.GetSea() ~= 2 then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    if not d or not d:FindFirstChild("Level") or d.Level.Value < 1000 then return false end

    local state = CommF:InvokeServer("Wenlocktoad", "1")
    if state == 0 then
        toTarget(Race.AroweCF, 6)
        CommF:InvokeServer("Wenlocktoad", "2")
        return true
    elseif state == 2 and GetPlayerBeli() >= 2000000 then
        toTarget(Race.AroweCF, 6)
        CommF:InvokeServer("Wenlocktoad", "3")
        return true
    end
    return false
end

local function GetMirage()
    local map = Workspace:FindFirstChild("Map")
    return map and map:FindFirstChild("MysticIsland")
end

local function GetMiragePeak(mirage)
    if not mirage then return nil end
    for _, part in ipairs(mirage:GetDescendants()) do
        if part:IsA("MeshPart") and part.MeshId == "rbxassetid://6745037796" then
            return part
        end
    end
    return nil
end

local function GetMirageGear(mirage)
    if not mirage then return nil end
    for _, part in ipairs(mirage:GetChildren()) do
        if part:IsA("MeshPart") and part.MeshId == "rbxassetid://10153114969" then
            return part
        end
    end
    return nil
end

local function GetTemple()
    local map = Workspace:FindFirstChild("Map")
    return map and map:FindFirstChild("Temple of Time")
end

function Race.CheckTempleUnlock()
    if not CommF or not HasItem("Valkyrie Helm") or not HasItem("Mirror Fractal") then return false end
    local unlocked = false
    pcall(function() unlocked = CommF:InvokeServer("CheckTempleDoor") == true end)
    if unlocked then return false end

    local step = nil
    pcall(function() step = CommF:InvokeServer("RaceV4Progress", "Check") end)
    if step == 1 then
        CommF:InvokeServer("RaceV4Progress", "Begin")
        return true
    elseif step == 2 then
        toTarget(Race.GreatTreePeakCF, 6)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and (hrp.Position - Race.GreatTreePeakCF.Position).Magnitude <= 10 then
            CommF:InvokeServer("RaceV4Progress", "Teleport")
        end
        return true
    elseif step == 3 then
        CommF:InvokeServer("RaceV4Progress", "Continue")
        return true
    end
    return false
end

function Race.DoMirageGear()
    if not Race.AutoMirageGear then return false end
    local mirage = GetMirage()
    if not mirage then return false end

    local blueGear = GetMirageGear(mirage)
    if blueGear and not blueGear.CanCollide and blueGear.Transparency ~= 1 then
        toTarget(blueGear.CFrame, 2)
        return true
    end

    if IsNight() then
        local peak = GetMiragePeak(mirage)
        if peak then
            local peakCF = peak.CFrame * CFrame.new(0, 211.88, 0)
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            if not hrp or (hrp.Position - peakCF.Position).Magnitude > 10 then
                toTarget(peakCF, 6)
            else
                pcall(function()
                    local cam = Workspace.CurrentCamera
                    local moonDir = Lighting:GetMoonDirection()
                    if cam and moonDir then
                        cam.CFrame = CFrame.new(cam.CFrame.Position, moonDir + cam.CFrame.Position)
                    end
                end)
                PressKey("T")
                task.wait(1)
            end
            return true
        end
    end
    return false
end

function Race.DoPullLever()
    if not Race.AutoPullLever or not CommF then return false end
    if not HasItem("Valkyrie Helm") or not HasItem("Mirror Fractal") then return false end

    local temple = GetTemple()
    if not temple then
        return false
    end

    local leverModel = temple:FindFirstChild("Lever")
    if leverModel and leverModel:FindFirstChild("Lever") and leverModel:FindFirstChild("Prompt") then
        local prompt = leverModel.Prompt:FindFirstChildOfClass("ProximityPrompt")
        local leverCF = leverModel.Lever.CFrame
        if math.abs(leverCF.Z - 75.47) >= 0.5 then
            toTarget(leverModel.Lever.CFrame, 4)
            if prompt then fireproximityprompt(prompt, 1) end
            return true
        end
    end
    return false
end

function Race.DoChamberTrial()
    if not Race.AutoTrial then return false end
    local temple = GetTemple()
    if not temple then return false end

    local playerRace = GetPlayerRace()
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    local topHud = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("TopHUDList")
    local raidTimer = topHud and topHud:FindFirstChild("RaidTimer")
    local isRaid = raidTimer and raidTimer.Visible or false

    if not isRaid then
        local corridor = temple:FindFirstChild(playerRace .. "Corridor")
        if corridor and corridor:FindFirstChild("Door") then
            local door = corridor.Door.Door.RightDoor:FindFirstChild("Union") or corridor.Door
            if door then
                toTarget(door.CFrame, 4)
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - door.Position).Magnitude <= 8 then
                    PressKey("T")
                end
                return true
            end
        end
        return false
    end

    if playerRace == "Human" or playerRace == "Ghoul" then
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, mob in ipairs(enemies:GetChildren()) do
                if IsMobAlive(mob) then
                    local mRoot = mob:FindFirstChild("HumanoidRootPart")
                    if mRoot then
                        toTarget(GetFarmCFrame(mRoot), 5)
                        BringMob(mob)
                        EquipWeapon()
                        return true
                    end
                end
            end
        end
    elseif playerRace == "Skypiea" then
        local finish = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("SkyTrial") and Workspace.Map.SkyTrial.Model:FindFirstChild("FinishPart")
        if finish then
            toTarget(finish.CFrame * CFrame.new(0, 5, 0), 3)
            return true
        end
    elseif playerRace == "Fishman" then
        local seaBeasts = Workspace:FindFirstChild("SeaBeasts")
        if seaBeasts then
            for _, sb in ipairs(seaBeasts:GetChildren()) do
                if sb:FindFirstChild("HumanoidRootPart") and sb:FindFirstChild("Health") and sb.Health.Value > 0 then
                    toTarget(sb.HumanoidRootPart.CFrame * CFrame.new(0, 80, 30), 10)
                    EquipWeapon()
                    return true
                end
            end
        end
    elseif playerRace == "Mink" then
        local startPoint = Workspace:FindFirstChild("StartPoint")
        if startPoint then
            toTarget(startPoint.CFrame * CFrame.new(0, 3, 0), 3)
            return true
        end
    elseif playerRace == "Cyborg" then
        local floor = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("CyborgTrial") and Workspace.Map.CyborgTrial:FindFirstChild("Floor")
        if floor then
            toTarget(floor.CFrame * CFrame.new(0, 180, 0), 5)
            return true
        end
    end

    return true
end

function Race.DoAncientClock()
    if not Race.AutoAncientClock or not CommF then return false end
    local info = nil
    pcall(function() info = CommF:InvokeServer("TempleClock", "Check") end)
    if info and info.HadPoint then
        toTarget(Race.AncientClockCF, 5)
        local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        if hrp and (hrp.Position - Race.AncientClockCF.Position).Magnitude <= 10 then
            pcall(function() CommF:InvokeServer("UpgradeRace", "Buy") end)
            pcall(function()
                CommF:InvokeServer("TempleClock", "SpendPoint", "Gear1", Race.SelectGear)
                CommF:InvokeServer("TempleClock", "SpendPoint", "Gear2", Race.SelectGear)
            end)
        end
        return true
    end
    return false
end

function Race.Step()
    local sea = Data.GetSea()
    if sea == 2 then
        if Race.DoRaceV2() then return true end
        if Race.DoRaceV3() then return true end
    elseif sea == 3 then
        if Race.DoMirageGear() then return true end
        if Race.DoChamberTrial() then return true end
        if Race.DoAncientClock() then return true end
        if Race.CheckTempleUnlock() then return true end
        if Race.DoPullLever() then return true end
    end
    return false
end

-- ====================================================================
-- 11. COMPLETE ENDGAME QUESTS & RARE ITEMS ENGINE
-- Features: Valkyrie Helm, Mirror Fractal, CDK, Saber, Godhuman,
-- Soul Guitar, Pull Lever, Rengoku, Dragon Trident, Pole, Gravity Blade,
-- Shark Anchor, Auto Haki Buyer, and Intelligent Server Hopping.
-- ====================================================================

local SecretQuests = {
    AutoSaber = true,
    AutoValkyrie = true,
    AutoMirrorFractal = true,
    AutoYama = true,
    AutoTushita = true,
    AutoCDK = true,
    AutoSoulGuitar = true,
    AutoGodhuman = true,
    AutoPullLever = true,
    AutoSharkAnchor = true,
    AutoRengoku = false,
    AutoDragonTrident = false,
    AutoPole = false,
    AutoGravityBlade = false,
}

if GH["Get Items"] then
    SecretQuests.AutoSaber = GH["Get Items"]["Saber"] ~= false
    SecretQuests.AutoGodhuman = GH["Get Items"]["Godhuman"] ~= false
    SecretQuests.AutoSoulGuitar = (GH["Get Items"]["Skull Guitar"] or GH["Get Items"]["Soul Guitar"]) ~= false
    SecretQuests.AutoMirrorFractal = GH["Get Items"]["Mirror Fractal"] ~= false
    SecretQuests.AutoCDK = GH["Get Items"]["Cursed Dual Katana"] ~= false
    SecretQuests.AutoYama = GH["Get Items"]["Cursed Dual Katana"] ~= false
    SecretQuests.AutoTushita = GH["Get Items"]["Cursed Dual Katana"] ~= false
    SecretQuests.AutoPullLever = GH["Get Items"]["Auto Pull Lever"] ~= false
    SecretQuests.AutoSharkAnchor = GH["Get Items"]["Shark Anchor"] ~= false
end

if GH["Get Rare Items"] then
    SecretQuests.AutoRengoku = GH["Get Rare Items"]["Rengoku"] == true
    SecretQuests.AutoDragonTrident = GH["Get Rare Items"]["Dragon Trident"] == true
    SecretQuests.AutoPole = GH["Get Rare Items"]["Pole (1st Form)"] == true
    SecretQuests.AutoGravityBlade = GH["Get Rare Items"]["Gravity Blade"] == true
end

-- ====================================================================
-- INTELLIGENT SERVER HOPPER
-- ====================================================================
local VisitedServers = {}
local function HopServer(reason)
    HUDStatus = "Hopping Server: " .. tostring(reason or "Seeking Target")
    pcall(function()
        local placeId = game.PlaceId
        local serversUrl = string.format("https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=Asc&limit=100", tostring(placeId))
        local response = game:HttpGet(serversUrl)
        local body = HttpService:JSONDecode(response)
        if body and body.data then
            for _, s in ipairs(body.data) do
                if s.playing and s.playing < s.maxPlayers - 1 and s.id ~= game.JobId and not VisitedServers[s.id] then
                    VisitedServers[s.id] = true
                    game:GetService("TeleportService"):TeleportToPlaceInstance(placeId, s.id, LocalPlayer)
                    task.wait(5)
                    return
                end
            end
        end
        game:GetService("TeleportService"):Teleport(placeId, LocalPlayer)
    end)
end

-- ====================================================================
-- AUTO BUY HAKI (BUSO, GEPPO, SORU, KEN)
-- ====================================================================
local LastAutoHakiAt = 0
local function AutoBuyHaki()
    if (tick() - LastAutoHakiAt) < 20 then return end
    LastAutoHakiAt = tick()
    if not GH["Buy Haki"] then return end
    task.spawn(function()
        pcall(function()
            local comm = GetCommF()
            if not comm then return end
            local d = LocalPlayer:FindFirstChild("Data")
            local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
            local sea = Data.GetSea()

            if GH["Buy Haki"]["Enhancement"] and not HasItem("Buso") and beli >= 25000 then
                comm:InvokeServer("BuyHaki", "Buso")
            end
            if GH["Buy Haki"]["Skyjump"] and not HasItem("Geppo") and beli >= 10000 then
                comm:InvokeServer("BuyHaki", "Geppo")
            end
            if GH["Buy Haki"]["Flash Step"] and not HasItem("Soru") and beli >= 100000 then
                comm:InvokeServer("BuyHaki", "Soru")
            end
            if GH["Buy Haki"]["Observation"] and not HasItem("Observation") and beli >= 750000 and sea == 1 then
                local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
                if lvl >= 300 then
                    comm:InvokeServer("KenTalk", "Buy")
                end
            end
        end)
    end)
end

-- ====================================================================
-- KAITUN FIGHTING STYLE PROGRESSION ENGINE (Combat -> Dark Step -> Electric -> Water Kung Fu -> V2 -> Godhuman)
-- Replaces starter Combat immediately when Beli >= 150k, then masters each style to 400 before upgrading
-- ====================================================================
local MeleeProgression = {
    LastCheckAt = 0,
    LastRemoteTry = {},
    Mastery = {},
    Cooldowns = {},
    Pending = nil,
}

local MELEE_ALIAS = {
    ["Combat"] = "Combat",
    ["Black Leg"] = "BlackLeg",
    ["Dark Step"] = "BlackLeg",
    ["Electro"] = "Electro",
    ["Electric"] = "Electro",
    ["Fishman Karate"] = "FishmanKarate",
    ["Water Kung Fu"] = "FishmanKarate",
    ["Water Kung-fu"] = "FishmanKarate",
    ["Dragon Claw"] = "DragonClaw",
    ["Dragon Breath"] = "DragonClaw",
    ["Superhuman"] = "Superhuman",
    ["Death Step"] = "DeathStep",
    ["Sharkman Karate"] = "SharkmanKarate",
    ["Electric Claw"] = "ElectricClaw",
    ["Dragon Talon"] = "DragonTalon",
    ["Godhuman"] = "Godhuman",
    ["GodHuman"] = "Godhuman",
    ["Sanguine Art"] = "SanguineArt",
}

local MELEE_ORDER = {
    {
        Id = "BlackLeg", Display = "Dark Step", Remote = "BuyBlackLeg",
        Beli = 150000, Frags = 0, SeaMin = 1, TargetMas = 400,
        NPCs = { "Dark Step Teacher", "Black Leg Teacher" },
        Fallbacks = {
            [1] = CFrame.new(-985, 13, 3988),
            [2] = CFrame.new(-4753, 35, -4850),
            [3] = CFrame.new(-5045, 371, -3181),
        },
    },
    {
        Id = "Electro", Display = "Electric", Remote = "BuyElectro",
        Beli = 500000, Frags = 0, SeaMin = 1, TargetMas = 400,
        NPCs = { "Mad Scientist" },
        Fallbacks = {
            [1] = CFrame.new(-4607.82, 872.54, -1667.56),
            [2] = CFrame.new(-4867, 35, -4766),
            [3] = CFrame.new(-4995, 314, -3203),
        },
    },
    {
        Id = "FishmanKarate", Display = "Water Kung Fu", Remote = "BuyFishmanKarate",
        Beli = 750000, Frags = 0, SeaMin = 1, TargetMas = 400,
        NPCs = { "Water Kung-fu Teacher", "Water Kung Fu Teacher" },
        Fallbacks = {
            [1] = CFrame.new(61585, 18, 987),
            [2] = CFrame.new(-4958, 35, -4668),
            [3] = CFrame.new(-5023, 371, -3190),
        },
    },
    {
        Id = "DragonClaw", Display = "Dragon Breath", Remote = nil,
        Beli = 0, Frags = 1500, SeaMin = 2, TargetMas = 400,
        BuyArgs = { "BlackbeardReward", "DragonClaw", "2" },
        CheckArgs = { "BlackbeardReward", "DragonClaw", "1" },
        NPCs = { "Sabi" },
        Fallbacks = {
            [2] = CFrame.new(701, 187, 655),
            [3] = CFrame.new(-4981, 371, -3207),
        },
    },
    {
        Id = "Superhuman", Display = "Superhuman", Remote = "BuySuperhuman",
        Beli = 3000000, Frags = 0, SeaMin = 2, TargetMas = 400,
        NPCs = { "Martial Arts Master" },
        Fallbacks = {},
    },
    {
        Id = "DeathStep", Display = "Death Step", Remote = "BuyDeathStep",
        Beli = 2500000, Frags = 5000, SeaMin = 2, TargetMas = 400, Req400 = "BlackLeg",
        NPCs = { "Phoeyu, the Reformed" },
        Fallbacks = {
            [2] = CFrame.new(6357, 296, -6762),
            [3] = CFrame.new(-4999, 314, -3221),
        },
    },
    {
        Id = "SharkmanKarate", Display = "Sharkman Karate", Remote = "BuySharkmanKarate",
        Beli = 2500000, Frags = 5000, SeaMin = 2, TargetMas = 400, Req400 = "FishmanKarate",
        NPCs = { "Sharkman Teacher" },
        Fallbacks = {
            [2] = CFrame.new(-2602, 238, -10316),
            [3] = CFrame.new(-4972, 314, -3222),
        },
    },
    {
        Id = "ElectricClaw", Display = "Electric Claw", Remote = "BuyElectricClaw",
        Beli = 3000000, Frags = 5000, SeaMin = 3, TargetMas = 400, Req400 = "Electro",
        NPCs = { "Previous Hero" },
        Fallbacks = { [3] = CFrame.new(-10371.62, 331.30, -10131.62) },
    },
    {
        Id = "DragonTalon", Display = "Dragon Talon", Remote = "BuyDragonTalon",
        Beli = 3000000, Frags = 5000, SeaMin = 3, TargetMas = 400, Req400 = "DragonClaw",
        NPCs = { "Uzoth" },
        Fallbacks = { [3] = CFrame.new(5661, 1211, 865) },
    },
    {
        Id = "Godhuman", Display = "Godhuman", Remote = "BuyGodhuman",
        Beli = 5000000, Frags = 5000, SeaMin = 3, TargetMas = 600,
        NPCs = { "Ancient Monk" },
        Fallbacks = { [3] = CFrame.new(-13776, 334, -9879) },
    },
}

local function ExtractNPCCFrame(inst)
    if not inst then return nil end
    local ok, cf = pcall(function()
        if inst:IsA("Model") then
            local hrp = inst:FindFirstChild("HumanoidRootPart")
            return (hrp and hrp.CFrame) or inst:GetPivot()
        elseif inst:IsA("BasePart") then
            return inst.CFrame
        end
        return nil
    end)
    if ok and cf and cf.Position.Magnitude > 50 then
        return cf
    end
    return nil
end

local function FindStyleTeacherCF(style, sea)
    if not style then return nil end
    local npcNames = style.NPCs or {}
    local wsNPCs = Workspace:FindFirstChild("NPCs")
    if wsNPCs then
        for _, npcName in ipairs(npcNames) do
            local cf = ExtractNPCCFrame(wsNPCs:FindFirstChild(npcName))
            if cf then return cf end
        end
    end
    local okNM, nm = pcall(function()
        local mod = ReplicatedStorage:FindFirstChild("NPCManager")
        return mod and require(mod) or nil
    end)
    if okNM and nm and type(nm.getNPCsByName) == "function" then
        for _, npcName in ipairs(npcNames) do
            local okList, list = pcall(function() return nm.getNPCsByName(npcName) end)
            if okList and type(list) == "table" and list[1] and list[1]._modelState and list[1]._modelState._instance then
                local cf = ExtractNPCCFrame(list[1]._modelState._instance)
                if cf then return cf end
            end
        end
    end
    local rsNPCs = ReplicatedStorage:FindFirstChild("NPCs")
    if rsNPCs then
        for _, npcName in ipairs(npcNames) do
            local cf = ExtractNPCCFrame(rsNPCs:FindFirstChild(npcName))
            if cf then return cf end
        end
    end
    return style.Fallbacks and style.Fallbacks[sea] or nil
end

local function GetHeldMeleeInfo()
    local char = LocalPlayer.Character
    local bp = LocalPlayer:FindFirstChild("Backpack")
    for _, container in ipairs({ char, bp }) do
        if container then
            for _, tool in ipairs(container:GetChildren()) do
                if tool:IsA("Tool") then
                    local alias = MELEE_ALIAS[tool.Name]
                    if alias or tool.ToolTip == "Melee" or tool:GetAttribute("WeaponType") == "Melee" then
                        local lvlObj = tool:FindFirstChild("Level")
                        local mas = (lvlObj and tonumber(lvlObj.Value)) or tonumber(tool:GetAttribute("Level")) or 0
                        return alias or tool.Name, tool.Name, mas, tool
                    end
                end
            end
        end
    end
    return nil, nil, 0, nil
end

local function CheckMeleeOwned(comm, style)
    local ok, res = pcall(function()
        if style.CheckArgs then
            return comm:InvokeServer(unpack(style.CheckArgs))
        elseif style.Remote then
            return comm:InvokeServer(style.Remote, true)
        end
        return nil
    end)
    if ok then
        if style.Id == "Godhuman" then
            return (Data.GetSea() == 3) and (res == true or res == 1 or res == 2)
        end
        return (res == true or res == 1 or res == 2)
    end
    return false
end

local function InvokeStylePurchase(comm, style)
    return pcall(function()
        if style.CheckArgs and style.BuyArgs then
            comm:InvokeServer(unpack(style.CheckArgs))
            comm:InvokeServer(unpack(style.BuyArgs))
        elseif style.BuyArgs then
            comm:InvokeServer(unpack(style.BuyArgs))
        elseif style.Remote then
            comm:InvokeServer(style.Remote)
        end
    end)
end

local function RefreshMeleeHUDStatus(curId, curName, curMas, beli)
    local targetMas = 400
    for _, s in ipairs(MELEE_ORDER) do
        if s.Id == curId then targetMas = s.TargetMas; break end
    end
    if curName then
        if curId == "Combat" then
            HUDSubStatus = string.format("Style: %s (Mas %d) -> Dark Step (%dk/150k)", curName, curMas, math.floor((beli or 0) / 1000))
        else
            HUDSubStatus = string.format("Style: %s (Mas %d/%d)", curName, curMas, targetMas)
        end
    end
    return targetMas
end

local function EvaluateFightingStyle()
    local curId, curName, curMas = GetHeldMeleeInfo()
    if curId and curId ~= "Combat" then
        MeleeProgression.Mastery[curId] = math.max(MeleeProgression.Mastery[curId] or 0, curMas)
    end

    local d = LocalPlayer:FindFirstChild("Data")
    local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
    local frags = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0
    local sea = Data.GetSea()
    local targetMas = RefreshMeleeHUDStatus(curId, curName, curMas, beli)

    -- Keep real fighting style equipped until target Mastery (400) for Godhuman progression
    if curId and curId ~= "Combat" and curMas < targetMas then
        return false
    end

    if MeleeProgression.Pending then
        return true
    end

    local throttleSec = (curId == "Combat" and beli >= 150000) and 2 or 6
    if (tick() - MeleeProgression.LastCheckAt) < throttleSec then
        return false
    end
    MeleeProgression.LastCheckAt = tick()

    local comm = GetCommF()
    if not comm then return false end

    local now = tick()
    for _, style in ipairs(MELEE_ORDER) do
        if sea >= style.SeaMin and now >= (MeleeProgression.Cooldowns[style.Id] or 0) then
            local knownMas = MeleeProgression.Mastery[style.Id] or 0
            if knownMas < style.TargetMas and curId ~= style.Id then
                local reqOk = true
                if style.Req400 and (MeleeProgression.Mastery[style.Req400] or 0) < 400 then
                    reqOk = false
                end
                if style.Id == "Superhuman" then
                    for _, v1Id in ipairs({ "BlackLeg", "Electro", "FishmanKarate", "DragonClaw" }) do
                        if (MeleeProgression.Mastery[v1Id] or 0) < 300 then
                            reqOk = false
                            break
                        end
                    end
                end

                local isOwned = CheckMeleeOwned(comm, style)
                if reqOk and (isOwned or (beli >= style.Beli and frags >= style.Frags)) then
                    -- Fast remote buy attempt first (works on re-equip/older places)
                    if (now - (MeleeProgression.LastRemoteTry[style.Id] or 0)) >= 12 then
                        MeleeProgression.LastRemoteTry[style.Id] = now
                        InvokeStylePurchase(comm, style)
                        task.wait(0.2)
                        local afterId, afterName, afterMas = GetHeldMeleeInfo()
                        if afterId == style.Id then
                            MeleeProgression.Mastery[afterId] = math.max(MeleeProgression.Mastery[afterId] or 0, afterMas)
                            HUDStatus = string.format("Equipped Style: %s!", afterName or style.Display)
                            RefreshMeleeHUDStatus(afterId, afterName, afterMas, beli)
                            EquipWeapon()
                            return true
                        end
                    end

                    -- Remote didn't grant tool (proximity to Teacher NPC required): preempt Master Loop to travel & buy
                    local npcCF = FindStyleTeacherCF(style, sea)
                    if npcCF then
                        MeleeProgression.Pending = {
                            Style = style,
                            StartedAt = tick(),
                            LastBuyAt = 0,
                            Attempts = 0,
                        }
                        return true
                    else
                        MeleeProgression.Cooldowns[style.Id] = tick() + 60
                    end
                end
            end
        end
    end
    return false
end

local function StepMeleeBuy()
    EvaluateFightingStyle()

    local pending = MeleeProgression.Pending
    if not pending then return false end

    local style = pending.Style
    local comm = GetCommF()
    local curId, curName, curMas = GetHeldMeleeInfo()

    if curId == style.Id then
        MeleeProgression.Mastery[curId] = math.max(MeleeProgression.Mastery[curId] or 0, curMas)
        MeleeProgression.Pending = nil
        EquipWeapon()
        HUDStatus = string.format("Equipped Style: %s!", curName or style.Display)
        RefreshMeleeHUDStatus(curId, curName, curMas, 0)
        return false
    end

    if (tick() - pending.StartedAt) > 110 then
        MeleeProgression.Cooldowns[style.Id] = tick() + 120
        MeleeProgression.Pending = nil
        return false
    end

    local d = LocalPlayer:FindFirstChild("Data")
    local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
    local frags = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0
    if comm and not CheckMeleeOwned(comm, style) and (beli < style.Beli or frags < style.Frags) then
        MeleeProgression.Pending = nil
        return false
    end

    local sea = Data.GetSea()
    local npcCF = FindStyleTeacherCF(style, sea)
    if not npcCF or not comm then
        MeleeProgression.Cooldowns[style.Id] = tick() + 60
        MeleeProgression.Pending = nil
        return false
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local dist = hrp and (hrp.Position - npcCF.Position).Magnitude or 99999

    -- Only abort mid-flight if stuck with no distance progress for 25s (allows long cross-island flights >25s)
    pending.BestDist = pending.BestDist or dist
    pending.LastProgressAt = pending.LastProgressAt or tick()
    if dist <= 25 or dist < (pending.BestDist - 15) then
        pending.BestDist = math.min(pending.BestDist, dist)
        pending.LastProgressAt = tick()
    elseif (tick() - pending.LastProgressAt) > 25 then
        MeleeProgression.Cooldowns[style.Id] = tick() + 60
        MeleeProgression.Pending = nil
        return false
    end

    local teacherName = (style.NPCs and style.NPCs[1]) or (style.Display .. " Teacher")
    HUDStatus = "Buying Style: " .. style.Display .. " 🥋"
    HUDSubStatus = string.format("Travelling to %s (%dm)", teacherName, math.floor(dist))

    local standCF = npcCF * CFrame.new(0, 2, 3)
    toTarget(standCF, 4, 350)

    -- Refresh hrp/dist after toTarget in case snap teleport occurred immediately
    char = LocalPlayer.Character
    hrp = char and char:FindFirstChild("HumanoidRootPart")
    dist = hrp and (hrp.Position - npcCF.Position).Magnitude or 99999

    if dist <= 12 and (tick() - pending.LastBuyAt) >= 0.65 then
        pending.LastBuyAt = tick()
        pending.Attempts = pending.Attempts + 1
        HUDSubStatus = "Talking to " .. teacherName .. "..."
        InvokeStylePurchase(comm, style)
        task.wait(0.4)

        local afterId, afterName, afterMas = GetHeldMeleeInfo()
        if afterId == style.Id then
            MeleeProgression.Mastery[afterId] = math.max(MeleeProgression.Mastery[afterId] or 0, afterMas)
            MeleeProgression.Pending = nil
            HUDStatus = string.format("Bought & Equipped: %s!", afterName or style.Display)
            RefreshMeleeHUDStatus(afterId, afterName, afterMas, beli)
            EquipWeapon()
            return true
        elseif pending.Attempts >= 6 then
            -- Style locked by external prereq/key (e.g. Electro lightning / Sharkman key); back off cleanly
            MeleeProgression.Cooldowns[style.Id] = tick() + 120
            MeleeProgression.Pending = nil
            return false
        end
    end

    return true
end

local function AutoFightingStyle()
    EvaluateFightingStyle()
end

-- ====================================================================
-- 1. AUTO SABER QUEST (SEA 1 - FULL PUZZLE & SABER EXPERT)
-- ====================================================================
local SaberPuzzleState = { PlatesDone = false, LastYamaTry = 0, LastSoulGuitarTry = 0 }

function SecretQuests.DoSaber()
    if not SecretQuests.AutoSaber or not CommF or Data.GetSea() ~= 1 or HasItem("Saber") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 200 then return false end

    -- Check if Saber Expert is alive right now
    local saberExpert = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Saber Expert")
    if saberExpert and IsMobAlive(saberExpert) then
        local mRoot = saberExpert:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "Boss: Defeating Saber Expert [Unlocking Saber] ⚔️"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(saberExpert)
            EquipWeapon()
            return true
        end
    end

    -- Check RichSon first so already-progressed players don't re-run Jungle plates every tick
    local richSonProgress = nil
    pcall(function() richSonProgress = CommF:InvokeServer("ProQuestProgress", "RichSon") end)

    if HasItem("Relic") then
        local jungleAltar = CFrame.new(-1404.92, 29.98, 3.81)
        toTarget(jungleAltar, 5)
        pcall(function() CommF:InvokeServer("ProQuestProgress", "PlaceRelic") end)
        task.wait(0.5)
        return true
    end

    if richSonProgress == 0 then
        local mobLeader = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Mob Leader")
        if mobLeader and IsMobAlive(mobLeader) then
            local mRoot = mobLeader:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Boss: Defeating Mob Leader [Saber Quest] ⚔️"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(mobLeader)
                EquipWeapon()
                return true
            end
        end
        -- Do not stall leveling waiting on Mob Leader respawn
        return false
    elseif richSonProgress == 1 then
        pcall(function() CommF:InvokeServer("ProQuestProgress", "RichSon") end)
        task.wait(0.35)
        return false
    end

    if HasItem("Cup") then
        local icicleCave = CFrame.new(1398.54, 37.35, -1320.12)
        toTarget(icicleCave, 5)
        local cupTool = (LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Cup")) or (LocalPlayer:FindFirstChild("Backpack") and LocalPlayer.Backpack:FindFirstChild("Cup"))
        if cupTool then
            pcall(function() CommF:InvokeServer("ProQuestProgress", "FillCup", cupTool) end)
        end
        task.wait(0.4)
        local sickMan = CFrame.new(1390.95, 37.35, -1350.50)
        toTarget(sickMan, 5)
        pcall(function() CommF:InvokeServer("ProQuestProgress", "SickMan") end)
        task.wait(0.4)
        return true
    end

    if HasItem("Torch") then
        local desertHouse = CFrame.new(1114.61, 5.05, 4350.23)
        toTarget(desertHouse, 5)
        EquipWeapon()
        task.wait(0.4)
        return true
    end

    -- Step 1: Jungle Plates once per session when near Jungle or first Lv 200 pass
    if not SaberPuzzleState.PlatesDone then
        SaberPuzzleState.PlatesDone = true
        local plates = {
            CFrame.new(-1612.56, 36.98, 148.72),
            CFrame.new(-1480.95, 23.51, 38.64),
            CFrame.new(-1390.87, 23.51, -112.58),
            CFrame.new(-1497.63, 23.51, -215.45),
            CFrame.new(-1645.24, 23.51, -195.42)
        }
        for _, plateCF in ipairs(plates) do
            toTarget(plateCF, 3)
            task.wait(0.2)
        end
        toTarget(CFrame.new(-1610.01, 11.50, 164.00), 5)
        task.wait(0.4)
    end

    return false
end

-- ====================================================================
-- 2. AUTO VALKYRIE HELM & AUTO SUMMON RIP INDRA (SEA 3)
-- ====================================================================
function SecretQuests.DoValkyrieHelm()
    if not SecretQuests.AutoValkyrie or not CommF or Data.GetSea() ~= 3 or HasItem("Valkyrie Helm") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 1800 then return false end

    -- Check if rip_indra True Form is alive
    local indra = Workspace:FindFirstChild("Enemies") and (Workspace.Enemies:FindFirstChild("rip_indra True Form") or Workspace.Enemies:FindFirstChild("rip_indra"))
    if indra and IsMobAlive(indra) then
        local mRoot = indra:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "Boss: Defeating rip_indra True Form [Valkyrie Helm / Tushita] 👑"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(indra)
            EquipWeapon()
            return true
        end
    end

    -- Summon with God's Chalice if Auto Summon Rip Indra is true
    if GH["Auto Summon Rip Indra"] and HasItem("God's Chalice") then
        HUDStatus = "Summoning rip_indra with God's Chalice at Castle on the Sea..."
        local indraAltar = CFrame.new(-5556.77, 313.79, -2988.49)
        toTarget(indraAltar, 5)
        local chaliceTool = LocalPlayer.Backpack:FindFirstChild("God's Chalice")
        if chaliceTool then
            chaliceTool.Parent = LocalPlayer.Character
        end
        task.wait(0.5)
        return true
    end

    -- Only server hop for Rip Indra after reaching max-tier endgame level (or explicit Hop Before Max)
    if (lvl >= 2550 or GH["Hop Before Max"] == true) and GH["Select Hop"] and GH["Select Hop"]["Hop Find Rip Indra Get Valkyrie Helm or Get Tushita"] and not indra and not HasItem("God's Chalice") then
        HopServer("Finding rip_indra for Valkyrie Helm / Tushita")
        return true
    end

    return false
end

-- ====================================================================
-- 3. AUTO DOUGH KING & MIRROR FRACTAL (SEA 3)
-- ====================================================================
function SecretQuests.DoMirrorFractal()
    if not SecretQuests.AutoMirrorFractal or not CommF or Data.GetSea() ~= 3 or HasItem("Mirror Fractal") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 2100 then return false end

    -- Check if Dough King is alive
    local doughKing = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Dough King")
    if doughKing and IsMobAlive(doughKing) then
        local mRoot = doughKing:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "Boss: Defeating Dough King [Mirror Fractal] 🍩"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(doughKing)
            EquipWeapon()
            return true
        end
    end

    -- Summon Dough King if player has Sweet Chalice
    if HasItem("Sweet Chalice") then
        HUDStatus = "Summoning Dough King with Sweet Chalice at Cake Island..."
        local spawnerCF = CFrame.new(-2091.22, 70.01, -12143.08)
        toTarget(spawnerCF, 5)
        pcall(function() CommF:InvokeServer("CakePrinceSpawner") end)
        task.wait(1)
        return true
    end

    -- Craft Sweet Chalice with God's Chalice & 10 Cocoa
    if HasItem("God's Chalice") then
        pcall(function() CommF:InvokeServer("CakePrinceSpawner", "CraftSweetChalice") end)
        task.wait(0.5)
    end

    -- Only server hop for Dough King after reaching max-tier endgame level
    if (lvl >= 2550 or GH["Hop Before Max"] == true) and GH["Select Hop"] and GH["Select Hop"]["Hop Find Dough King Get Mirror Fractal"] and not doughKing and not HasItem("Sweet Chalice") and not HasItem("God's Chalice") then
        HopServer("Finding Dough King for Mirror Fractal")
        return true
    end

    return false
end

-- ====================================================================
-- 4. AUTO CURSED DUAL KATANA (YAMA, TUSHITA, CDK TRIALS)
-- ====================================================================
function SecretQuests.DoYama()
    if not SecretQuests.AutoYama or not CommF or Data.GetSea() ~= 3 or HasItem("Yama") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 1750 then return false end

    local eliteKills = CommF:InvokeServer("EliteHunter", "Progress") or 0
    if eliteKills < 30 then
        local enemies = Workspace:FindFirstChild("Enemies")
        if enemies then
            for _, name in ipairs({ "Urban", "Diablo", "Deandre" }) do
                local mob = enemies:FindFirstChild(name)
                if mob and IsMobAlive(mob) then
                    local mRoot = mob:FindFirstChild("HumanoidRootPart")
                    if mRoot then
                        HUDStatus = string.format("CDK: Hunting Elite %s (%d/30 kills)", name, eliteKills)
                        toTarget(GetFarmCFrame(mRoot), 5)
                        BringMob(mob)
                        EquipWeapon()
                        return true
                    end
                end
            end
        end
        CommF:InvokeServer("EliteHunter")
        return false
    elseif (tick() - SaberPuzzleState.LastYamaTry) > 20 then
        SaberPuzzleState.LastYamaTry = tick()
        HUDStatus = "CDK: 30 Elites Killed! Pulling Yama at Waterfall Temple..."
        local sealedKatana = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Waterfall") and Workspace.Map.Waterfall:FindFirstChild("SealedKatana")
        if sealedKatana then
            local cd = sealedKatana:FindFirstChild("Hitbox") and sealedKatana.Hitbox:FindFirstChildOfClass("ClickDetector")
            if cd and typeof(fireclickdetector) == "function" then
                fireclickdetector(cd)
            end
            return true
        else
            toTarget(CFrame.new(5251.90, 17.18, 453.60), 5)
            return true
        end
    end
    return false
end

function SecretQuests.DoTushita()
    if not SecretQuests.AutoTushita or not CommF or Data.GetSea() ~= 3 or HasItem("Tushita") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 2000 then return false end

    -- Check if Longma is alive
    local longma = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Longma")
    if longma and IsMobAlive(longma) then
        local mRoot = longma:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "Boss: Defeating Longma [Unlocking Tushita] 🗡️"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(longma)
            EquipWeapon()
            return true
        end
    end

    -- If Rip Indra is alive, enter Waterfall secret door for 5 torches
    local ripIndra = Workspace:FindFirstChild("Enemies") and (Workspace.Enemies:FindFirstChild("rip_indra True Form") or Workspace.Enemies:FindFirstChild("rip_indra"))
    if ripIndra and IsMobAlive(ripIndra) then
        HUDStatus = "CDK: Rip Indra Active! Entering Waterfall Door for Tushita..."
        toTarget(CFrame.new(5251.90, 17.18, 453.60), 5)
        return true
    end

    return false
end

function SecretQuests.DoCDK()
    if not SecretQuests.AutoCDK or not CommF or Data.GetSea() ~= 3 or HasItem("Cursed Dual Katana") then return false end
    if not HasItem("Yama") or not HasItem("Tushita") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 2200 then return false end

    -- Check if Soul Reaper / Cake Queen are alive for CDK trials
    local soulReaper = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Soul Reaper")
    if soulReaper and IsMobAlive(soulReaper) then
        local mRoot = soulReaper:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "CDK Trial: Engaging Soul Reaper Boss! ☠️"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(soulReaper)
            EquipWeapon()
            return true
        end
    end

    local cakeQueen = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Cake Queen")
    if cakeQueen and IsMobAlive(cakeQueen) then
        local mRoot = cakeQueen:FindFirstChild("HumanoidRootPart")
        if mRoot then
            HUDStatus = "CDK Trial: Engaging Cake Queen Boss! 👑"
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(cakeQueen)
            EquipWeapon()
            return true
        end
    end

    return false
end

-- ====================================================================
-- 5. AUTO GODHUMAN (SEA 3 - MASTERY & ANCIENT MONK)
-- ====================================================================
function SecretQuests.DoGodhuman()
    if not SecretQuests.AutoGodhuman or not CommF or Data.GetSea() ~= 3 or HasItem("Godhuman") or HasItem("GodHuman") then return false end
    local monkCheck = nil
    pcall(function() monkCheck = CommF:InvokeServer("BuyGodhuman", true) end)
    if monkCheck == 1 or monkCheck == 2 or monkCheck == true then return false end -- Already owned

    local d = LocalPlayer:FindFirstChild("Data")
    local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
    local frags = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0

    if beli >= 5000000 and frags >= 5000 then
        HUDStatus = "Godhuman: Visiting Ancient Monk to Unlock Godhuman! 🥋"
        local monkTree = CFrame.new(-11015.82, 332.18, -10041.83)
        toTarget(monkTree, 5)
        pcall(function() CommF:InvokeServer("BuyGodhuman") end)
        task.wait(1)
        return true
    end
    return false
end

-- ====================================================================
-- 6. AUTO SOUL GUITAR (SEA 3 - HAUNTED CASTLE & FULL MOON)
-- ====================================================================
function SecretQuests.DoSoulGuitar()
    if not SecretQuests.AutoSoulGuitar or not CommF or Data.GetSea() ~= 3 or HasItem("Soul Guitar") or HasItem("Skull Guitar") then return false end
    local d = LocalPlayer:FindFirstChild("Data")
    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
    if lvl < 2300 then return false end

    local sky = Lighting:FindFirstChildOfClass("Sky")
    local isFullMoon = IsNight() and sky and sky.MoonTextureId == "http://www.roblox.com/asset/?id=9709149431"
    if isFullMoon and (tick() - SaberPuzzleState.LastSoulGuitarTry) > 60 then
        SaberPuzzleState.LastSoulGuitarTry = tick()
        HUDStatus = "Soul Guitar: Praying at Haunted Castle Gravestone [Full Moon]..."
        local graveCF = CFrame.new(-9515.00, 142.00, 5535.00)
        toTarget(graveCF, 5)
        pcall(function() CommF:InvokeServer("Gravstone", "Pray") end)
        task.wait(0.5)
        pcall(function() CommF:InvokeServer("SoulGuitar", "Craft") end)
        return true
    end

    return false
end

-- ====================================================================
-- 7. AUTO PULL LEVER & RACE V4 MIRAGE ISLAND (SEA 3)
-- ====================================================================
function SecretQuests.DoPullLever()
    -- Handled safely by Race.DoMirageGear / Race.CheckTempleUnlock / Race.DoPullLever
    return false
end

-- ====================================================================
-- 8. AUTO RARE ITEMS (RENGOKU, DRAGON TRIDENT, POLE, GRAVITY BLADE, SHARK ANCHOR)
-- ====================================================================
function SecretQuests.DoRareItems()
    local sea = Data.GetSea()

    -- 1. Rengoku (Sea 2)
    if SecretQuests.AutoRengoku and sea == 2 and not HasItem("Rengoku") then
        if HasItem("Hidden Key") then
            HUDStatus = "Rengoku: Unlocking Secret Chest with Hidden Key at Ice Castle! 🗝️"
            local chestCF = CFrame.new(6508.56, 296.81, -6969.34)
            toTarget(chestCF, 5)
            task.wait(0.5)
            return true
        end
        local iceBoss = Workspace:FindFirstChild("Enemies") and (Workspace.Enemies:FindFirstChild("Awakened Ice Admiral") or Workspace.Enemies:FindFirstChild("Arctic Warrior"))
        if iceBoss and IsMobAlive(iceBoss) then
            local mRoot = iceBoss:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Rare Item: Farming Ice Admiral for Rengoku Hidden Key ❄️"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(iceBoss)
                EquipWeapon()
                return true
            end
        end
    end

    -- 2. Dragon Trident (Sea 3 - Island Empress)
    if SecretQuests.AutoDragonTrident and sea == 3 and not HasItem("Dragon Trident") then
        local empress = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Island Empress")
        if empress and IsMobAlive(empress) then
            local mRoot = empress:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Rare Item: Hunting Island Empress for Dragon Trident 🔱"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(empress)
                EquipWeapon()
                return true
            end
        end
    end

    -- 3. Pole 1st Form (Sea 1 - Thunder God)
    if SecretQuests.AutoPole and sea == 1 and not HasItem("Pole (1st Form)") then
        local thunder = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Thunder God")
        if thunder and IsMobAlive(thunder) then
            local mRoot = thunder:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Rare Item: Hunting Thunder God for Pole (1st Form) ⚡"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(thunder)
                EquipWeapon()
                return true
            end
        end
    end

    -- 4. Gravity Blade (Sea 2 - Fajita)
    if SecretQuests.AutoGravityBlade and sea == 2 and not HasItem("Gravity Blade") then
        local fajita = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Fajita")
        if fajita and IsMobAlive(fajita) then
            local mRoot = fajita:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Rare Item: Hunting Fajita for Gravity Blade 🌌"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(fajita)
                EquipWeapon()
                return true
            end
        end
    end

    -- 5. Shark Anchor (Sea 3 - Terror Shark)
    if SecretQuests.AutoSharkAnchor and sea == 3 and not HasItem("Shark Anchor") then
        local terrorShark = Workspace:FindFirstChild("Enemies") and Workspace.Enemies:FindFirstChild("Terror Shark")
        if terrorShark and IsMobAlive(terrorShark) then
            local mRoot = terrorShark:FindFirstChild("HumanoidRootPart")
            if mRoot then
                HUDStatus = "Endgame: Hunting 195k HP Terror Shark for Shark Anchor ⚓"
                toTarget(GetFarmCFrame(mRoot), 5)
                BringMob(terrorShark)
                EquipWeapon()
                return true
            end
        end
    end

    return false
end

-- ====================================================================
-- BONUS MOMENTS & SECRET QUESTS ENGINE (PORTED FROM TSUO HUB)
-- Features: Escape from Alcatraz (Prison line-of-sight & confrontation fix),
-- Banana Tree, Don Megalo (Lever 2,3,4,1), Archaeologist's Tablet,
-- Breaking the Ice, Evil Slimes, and Auto Claim Secret Rewards.
-- ====================================================================

local function GetBonusMomentsController()
    local controllers = ReplicatedStorage:FindFirstChild("Controllers")
    local bmc = controllers and controllers:FindFirstChild("BonusMomentsController")
    if bmc then
        local ok, mod = pcall(require, bmc)
        if ok and type(mod) == "table" and type(mod.GetLoadedMoments) == "function" then
            return mod
        end
    end
    return nil
end

local function GetLoadedMoments()
    local ctrl = GetBonusMomentsController()
    if ctrl then
        local ok, moments = pcall(ctrl.GetLoadedMoments)
        if ok and type(moments) == "table" then return moments end
    end
    return {}
end

-- Reward Givers Mapping
local SecretRewardGivers = {
    Prison = "Jail Keeper",
    Jungle = "Adventurer",
    Desert = "Desert Merchant",
    ["Frozen Village"] = "Villager",
    ["Magma Village"] = "The Mayor",
    Colosseum = "Colosseum Quest Giver",
    ["Fountain City"] = "Freezeburg Quest Giver",
    ["Underwater City"] = "King Neptune"
}

-- Talk to Secret Quest Giver & Claim Reward
function SecretQuests.ClaimReward(npcName)
    pcall(function()
        local npcs = Workspace:FindFirstChild("NPCs")
        local targetNPC = npcs and npcs:FindFirstChild(npcName)
        if targetNPC then
            local root = targetNPC:FindFirstChild("HumanoidRootPart") or targetNPC.PrimaryPart or targetNPC:FindFirstChildWhichIsA("BasePart")
            if root then
                toTarget(root.CFrame * CFrame.new(0, 2, 4), 5)
                task.wait(0.5)
                if CommF then
                    CommF:InvokeServer("TalkToNPC", targetNPC)
                end
                local dc = ReplicatedStorage:FindFirstChild("DialogueController")
                if dc then
                    local ok, mod = pcall(require, dc)
                    if ok and mod and mod.close then mod.close() end
                end
            end
        end
    end)
end

-- 1. Escape from Alcatraz (Prisoner Confrontation & Escaped Prisoner Hunter)
function SecretQuests.DoEscapeFromAlcatraz()
    local moments = GetLoadedMoments()
    local alcatraz = moments and moments["Escape from Alcatraz"]
    if not alcatraz or (alcatraz.Completions and alcatraz.Completions > 0) then return false end

    local misc = alcatraz.MiscData or {}
    local punchers = nil
    for _, v in pairs(misc) do
        if type(v) == "table" and v.Puncher then
            punchers = v
            break
        end
    end

    if punchers then
        for _, entry in pairs(punchers) do
            local model = entry.Model
            if model and model.Parent then
                local mHrp = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
                local hum = model:FindFirstChildOfClass("Humanoid")
                if mHrp and hum and hum.Health > 0 then
                    -- 1. Move directly in front of the prisoner at eye-level to trigger confrontation
                    toTarget(CFrame.new(mHrp.Position + Vector3.new(0, 2, 5), mHrp.Position), 5)
                    task.wait(0.8)

                    -- 2. Confront prisoner: trigger interaction prompt & decline bribe
                    pcall(function()
                        local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt and type(fireproximityprompt) == "function" then
                            fireproximityprompt(prompt, 0)
                        end
                        if CommF then
                            CommF:InvokeServer("TalkToNPC", model.Name)
                            CommF:InvokeServer("TalkToNPC", model)
                        end
                        local dc = ReplicatedStorage:FindFirstChild("DialogueController")
                        if dc then
                            local ok, mod = pcall(require, dc)
                            if ok and mod then
                                local act = mod.getActiveDialogue and mod.getActiveDialogue()
                                if act and mod.select then
                                    for _, opt in ipairs({ "Not this time", "Not this", "No thanks", "No", "Decline" }) do
                                        pcall(mod.select, opt)
                                    end
                                end
                                if mod.close then pcall(mod.close) end
                            end
                        end
                    end)
                    task.wait(0.5)

                    -- 3. Defeat hostile prisoner
                    local startT = tick()
                    while hum and hum.Health > 0 and model.Parent and (tick() - startT < 30) do
                        toTarget(CFrame.new(mHrp.Position + Vector3.new(0, 2, 4), mHrp.Position), 5)
                        EquipWeapon()
                        task.wait(0.04)
                    end
                end
            end
        end

        -- Report to Jail Keeper at Prison to complete
        SecretQuests.ClaimReward("Jail Keeper")
        return true
    end

    return false
end

-- 2. Banana Tree (Gorilla King / Jungle Tree Shake)
function SecretQuests.DoBananaTree()
    local moments = GetLoadedMoments()
    local bTree = moments and moments["Banana Tree"]
    if not bTree or (bTree.Completions and bTree.Completions > 0) then return false end

    -- Tree location near Gorilla King
    local treePos = CFrame.new(-1245.22, 38.50, -525.10)
    toTarget(treePos, 5)
    EquipWeapon()
    task.wait(1)
    SecretQuests.ClaimReward("Adventurer")
    return true
end

-- 3. Don Megalo & Lever Jailbreak (Prison central chamber sequence: 2, 3, 4, 1)
function SecretQuests.DoDonMegalo()
    local moments = GetLoadedMoments()
    local megalo = moments and moments["Don Megalo"]
    local levers = moments and moments["Lever Jailbreak"]
    if not megalo and not levers then return false end

    -- Check if Don Megalo boss is active
    local enemies = Workspace:FindFirstChild("Enemies")
    local boss = enemies and enemies:FindFirstChild("Don Megalo")
    if boss and IsMobAlive(boss) then
        local mRoot = boss:FindFirstChild("HumanoidRootPart")
        if mRoot then
            toTarget(GetFarmCFrame(mRoot), 5)
            BringMob(boss)
            EquipWeapon()
            return true
        end
    end

    -- Pull levers in sequence: 2, 3, 4, 1
    local leverPositions = {
        [2] = CFrame.new(5185.12, 10.20, 580.40),
        [3] = CFrame.new(5210.45, 10.20, 610.15),
        [4] = CFrame.new(5155.80, 10.20, 640.80),
        [1] = CFrame.new(5140.30, 10.20, 550.20)
    }
    for _, order in ipairs({ 2, 3, 4, 1 }) do
        local cf = leverPositions[order]
        if cf then
            toTarget(cf, 5)
            pcall(function()
                local vim = game:GetService("VirtualInputManager")
                if vim then
                    vim:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                    task.wait(0.2)
                    vim:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                end
            end)
            task.wait(0.5)
        end
    end
    return true
end

-- 4. Archaeologist Tablet (Desert 8 Pillars)
function SecretQuests.DoArchaeologistTablet()
    local moments = GetLoadedMoments()
    local tablet = moments and moments["Archaeologist's Tablet"]
    if not tablet or (tablet.Completions and tablet.Completions > 0) then return false end

    local pillarCenter = CFrame.new(1114.61, 5.05, 4350.23)
    toTarget(pillarCenter, 5)
    EquipWeapon()
    task.wait(1)
    SecretQuests.ClaimReward("Desert Merchant")
    return true
end

-- 5. Breaking the Ice (Ability Teacher Rescue)
function SecretQuests.DoBreakingTheIce()
    local moments = GetLoadedMoments()
    local bIce = moments and moments["Breaking the Ice"]
    if not bIce or (bIce.Completions and bIce.Completions > 0) then return false end

    local cavePos = CFrame.new(1398.54, 37.35, -1320.12)
    toTarget(cavePos, 5)
    EquipWeapon()
    task.wait(1)
    SecretQuests.ClaimReward("Villager")
    return true
end

-- 6. Evil Slimes (Magma Village Lava Crater & Slimes)
function SecretQuests.DoEvilSlimes()
    local moments = GetLoadedMoments()
    local eSlimes = moments and moments["Evil Slimes"]
    if not eSlimes or (eSlimes.Completions and eSlimes.Completions > 0) then return false end

    local craterPos = CFrame.new(-5245.80, 52.10, 8480.20)
    toTarget(craterPos, 5)
    EquipWeapon()
    task.wait(1)

    local enemies = Workspace:FindFirstChild("Enemies")
    if enemies then
        for _, mob in ipairs(enemies:GetChildren()) do
            if (mob.Name:find("Lava") or mob.Name:find("Slime")) and IsMobAlive(mob) then
                local mRoot = mob:FindFirstChild("HumanoidRootPart")
                if mRoot then
                    toTarget(GetFarmCFrame(mRoot), 5)
                    BringMob(mob)
                    EquipWeapon()
                    return true
                end
            end
        end
    end

    SecretQuests.ClaimReward("The Mayor")
    return true
end

-- 7. Master Bonus Moments Stepper (opt-in only; avoids hijacking Sea 1 level farming)
function SecretQuests.DoBonusMoments()
    if not (GH and GH["Auto Bonus Moments"] == true) then return false end
    if Data.GetSea and Data.GetSea() ~= 1 then return false end

    if SecretQuests.DoEscapeFromAlcatraz() then return true end
    if SecretQuests.DoDonMegalo() then return true end
    if SecretQuests.DoBananaTree() then return true end
    if SecretQuests.DoArchaeologistTablet() then return true end
    if SecretQuests.DoBreakingTheIce() then return true end
    if SecretQuests.DoEvilSlimes() then return true end

    return false
end

-- ====================================================================
-- MASTER ENDGAME QUEST STEPPER
-- Runs each quest in optimal progression priority
-- ====================================================================
function SecretQuests.Step()
    AutoBuyHaki()

    -- Sea 1 Quests & Bonus Moments
    if SecretQuests.DoBonusMoments() then return true end
    if SecretQuests.DoSaber() then return true end

    -- Sea 3 Quests & Bosses
    if SecretQuests.DoValkyrieHelm() then return true end
    if SecretQuests.DoMirrorFractal() then return true end
    if SecretQuests.DoYama() then return true end
    if SecretQuests.DoTushita() then return true end
    if SecretQuests.DoCDK() then return true end
    if SecretQuests.DoGodhuman() then return true end
    if SecretQuests.DoSoulGuitar() then return true end
    if SecretQuests.DoPullLever() then return true end

    -- Rare Weapons
    if SecretQuests.DoRareItems() then return true end

    return false
end


-- ====================================================================
-- AUTO BLOX FRUITS DLC CODE REDEEMER (2x EXP, STAT RESETS, BELI)
-- ====================================================================
local BF_CODES = {
    "SUB2GAMERROBOT_EXP1",
    "SUB2GAMERROBOT_RESET1",
    "EASTEREXP",
    "LIGHTNINGABUSE",
    "KITT_RESET",
    "Sub2UncleKizaru",
    "Fudd10",
    "fudd10_v2",
    "Bignews",
    "Axiore",
    "Bluxxy",
    "Enyu_is_Pro",
    "JCWK",
    "Kittgaming",
    "Magicbus",
    "Starcodeheo",
    "StrawHatMaine",
    "Sub2CaptainMaui",
    "Sub2Daigrock",
    "Sub2Fer999",
    "Sub2NoobMaster123",
    "Sub2OfficialNoobie",
    "TantaiGaming",
    "TheGreatAce",
    "CHANDLER"
}

local function RedeemAllDLCCodes()
    task.spawn(function()
        local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
        local redeemRemote = remotes and remotes:FindFirstChild("Redeem")
        if not redeemRemote then return end
        for _, code in ipairs(BF_CODES) do
            pcall(function()
                HUDStatus = "Redeeming DLC Code: " .. code
                redeemRemote:InvokeServer(code)
            end)
            task.wait(0.35)
        end
        HUDStatus = "All DLC Codes Redeemed!"
        task.wait(1)
    end)
end


-- ====================================================================
-- 12. STATS CHECKER HUD & FLOATING TOGGLE (MATCHING TEDDY HUB LAYOUT)
-- ====================================================================

local function FormatNumber(n)
    local num = tonumber(n) or 0
    local left, center, right = string.match(tostring(num), '^([^%d]*%d)(%d*)(.-)$')
    if not left then return tostring(num) end
    return left .. (center:reverse():gsub('(%d%d%d)', '%1,'):reverse()) .. right
end

local function GetSafeGuiParent()
    if typeof(gethui) == "function" then
        local ok, h = pcall(gethui)
        if ok and h then return h end
    end
    local success, target = pcall(function() return game:GetService("CoreGui") end)
    if success and target then return target end
    local lp = game:GetService("Players").LocalPlayer
    return (lp and lp:FindFirstChild("PlayerGui")) or LocalPlayer:WaitForChild("PlayerGui", 5)
end

-- Inventory & Milestone Checking Helpers
local InventoryCache = {}
local LastInvCheck = 0
local function UpdateInventoryCache()
    if tick() - LastInvCheck > 2.5 then
        LastInvCheck = tick()
        pcall(function()
            local comm = ReplicatedStorage:FindFirstChild("Remotes") and ReplicatedStorage.Remotes:FindFirstChild("CommF_")
            if comm then
                local res = comm:InvokeServer("getInventory")
                if type(res) == "table" then
                    InventoryCache = {}
                    for _, item in ipairs(res) do
                        if item.Name then
                            InventoryCache[item.Name] = true
                        end
                    end
                end
            end
        end)
    end
end

local function CheckItemOwned(name)
    pcall(UpdateInventoryCache)
    if LocalPlayer.Backpack:FindFirstChild(name) then return true end
    if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild(name) then return true end
    if InventoryCache[name] then return true end
    if name == "GodHuman" or name == "Godhuman" then
        if InventoryCache["Godhuman"] or InventoryCache["GodHuman"] then return true end
        if (MeleeProgression.Mastery["Godhuman"] or 0) > 0 then return true end
        if Data.GetSea() == 3 then
            local r = nil
            pcall(function()
                r = ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyGodhuman", true)
            end)
            if r == 1 or r == 2 or r == true then return true end
        end
    elseif name == "Skull Guitar" or name == "Soul Guitar" then
        if InventoryCache["Soul Guitar"] or InventoryCache["Skull Guitar"] then return true end
    end
    return false
end

local function CheckPullLeverStatus()
    local sea = Data.GetSea()
    if sea < 3 then
        return "LOCKED"
    end
    local m = Workspace:FindFirstChild("Map")
    local tot = m and m:FindFirstChild("Temple of Time")
    local lever = tot and tot:FindFirstChild("Lever")
    if lever then
        return "DONE"
    end
    return "PENDING"
end

local function MakeDraggable(guiObject, clickCallback)
    local dragging = false
    local dragInput, dragStart, startPos
    local hasMoved = false

    guiObject.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            hasMoved = false
            dragStart = input.Position
            startPos = guiObject.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                    if not hasMoved and clickCallback then
                        clickCallback()
                    end
                end
            end)
        end
    end)

    guiObject.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            if math.abs(delta.X) > 4 or math.abs(delta.Y) > 4 then
                hasMoved = true
            end
            guiObject.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

local function CreateHUD()
    if GH["Hide UI"] then return end
    pcall(function()
        local parent = GetSafeGuiParent()
        local sg = Instance.new("ScreenGui")
        sg.Name = "BananaKaitunStatsHUD"
        sg.ResetOnSpawn = false
        sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

        -- 1. FLOATING TOGGLE BUTTON (Left side circular toggle)
        local floatBtn = Instance.new("Frame")
        floatBtn.Name = "FloatingToggle"
        floatBtn.Size = UDim2.new(0, 52, 0, 52)
        floatBtn.Position = UDim2.new(0, 20, 0.28, 0)
        floatBtn.BackgroundColor3 = Color3.fromRGB(15, 12, 24)
        floatBtn.BorderSizePixel = 0
        floatBtn.Active = true
        floatBtn.Parent = sg

        local floatCorner = Instance.new("UICorner")
        floatCorner.CornerRadius = UDim.new(1, 0)
        floatCorner.Parent = floatBtn

        local floatStroke = Instance.new("UIStroke")
        floatStroke.Color = Color3.fromRGB(250, 195, 35)
        floatStroke.Thickness = 2.5
        floatStroke.Parent = floatBtn

        local floatIcon = Instance.new("TextLabel")
        floatIcon.Size = UDim2.new(1, 0, 1, 0)
        floatIcon.BackgroundTransparency = 1
        floatIcon.Text = "🍌"
        floatIcon.TextSize = 26
        floatIcon.Font = Enum.Font.GothamBold
        floatIcon.TextColor3 = Color3.fromRGB(245, 185, 30)
        floatIcon.Parent = floatBtn

        -- 2. MAIN STATS CHECKER WINDOW
        local main = Instance.new("Frame")
        main.Name = "MainFrame"
        main.AnchorPoint = Vector2.new(0.5, 0.5)
        main.Size = UDim2.new(0, 560, 0, 330)
        main.Position = UDim2.new(0.5, 0, 0.5, 0)
        main.BackgroundColor3 = Color3.fromRGB(16, 14, 24)
        main.BackgroundTransparency = 0.15
        main.BorderSizePixel = 0
        main.Active = true
        main.Parent = sg

        local mainCorner = Instance.new("UICorner")
        mainCorner.CornerRadius = UDim.new(0, 12)
        mainCorner.Parent = main

        local mainStroke = Instance.new("UIStroke")
        mainStroke.Color = Color3.fromRGB(250, 195, 35)
        mainStroke.Thickness = 2
        mainStroke.Parent = main

        -- Top Header: <Sea> & Title
        local seaTitle = Instance.new("TextLabel")
        seaTitle.Name = "SeaTitle"
        seaTitle.Size = UDim2.new(1, 0, 0, 22)
        seaTitle.Position = UDim2.new(0, 0, 0, 10)
        seaTitle.BackgroundTransparency = 1
        seaTitle.Text = "<Sea 1>"
        seaTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
        seaTitle.Font = Enum.Font.GothamBold
        seaTitle.TextSize = 18
        seaTitle.TextXAlignment = Enum.TextXAlignment.Center
        seaTitle.Parent = main

        local subTitle = Instance.new("TextLabel")
        subTitle.Name = "SubTitle"
        subTitle.Size = UDim2.new(1, 0, 0, 18)
        subTitle.Position = UDim2.new(0, 0, 0, 32)
        subTitle.BackgroundTransparency = 1
        subTitle.Text = "Banana Hub Stats Checker"
        subTitle.TextColor3 = Color3.fromRGB(250, 195, 35)
        subTitle.Font = Enum.Font.GothamBold
        subTitle.TextSize = 15
        subTitle.TextXAlignment = Enum.TextXAlignment.Center
        subTitle.Parent = main

        -- Top Divider Line
        local div1 = Instance.new("Frame")
        div1.Name = "Divider1"
        div1.Size = UDim2.new(0.92, 0, 0, 1.5)
        div1.Position = UDim2.new(0.04, 0, 0, 56)
        div1.BackgroundColor3 = Color3.fromRGB(190, 190, 200)
        div1.BorderSizePixel = 0
        div1.Parent = main

        -- Dynamic Status Banner (Tween To Mob Spawn / Action)
        local actionLabel = Instance.new("TextLabel")
        actionLabel.Name = "ActionLabel"
        actionLabel.Size = UDim2.new(0.92, 0, 0, 18)
        actionLabel.Position = UDim2.new(0.04, 0, 0, 60)
        actionLabel.BackgroundTransparency = 1
        actionLabel.Text = "Tween To Mob Spawn [Sky Bandit]"
        actionLabel.TextColor3 = Color3.fromRGB(220, 220, 230)
        actionLabel.Font = Enum.Font.GothamMedium
        actionLabel.TextSize = 12
        actionLabel.TextXAlignment = Enum.TextXAlignment.Center
        actionLabel.Parent = main

        local subActionLabel = Instance.new("TextLabel")
        subActionLabel.Name = "SubActionLabel"
        subActionLabel.Size = UDim2.new(0.92, 0, 0, 16)
        subActionLabel.Position = UDim2.new(0.04, 0, 0, 78)
        subActionLabel.BackgroundTransparency = 1
        subActionLabel.Text = "Black Leg: beli"
        subActionLabel.TextColor3 = Color3.fromRGB(240, 210, 100)
        subActionLabel.Font = Enum.Font.Gotham
        subActionLabel.TextSize = 11
        subActionLabel.TextXAlignment = Enum.TextXAlignment.Center
        subActionLabel.Parent = main

        -- MIDDLE TWO-COLUMN STATS GRID
        -- Left Column: Account Stats
        local accStatsHeader = Instance.new("TextLabel")
        accStatsHeader.Size = UDim2.new(0.4, 0, 0, 20)
        accStatsHeader.Position = UDim2.new(0.08, 0, 0, 98)
        accStatsHeader.BackgroundTransparency = 1
        accStatsHeader.Text = "Account Stats"
        accStatsHeader.TextColor3 = Color3.fromRGB(250, 195, 35)
        accStatsHeader.Font = Enum.Font.GothamBold
        accStatsHeader.TextSize = 14
        accStatsHeader.TextXAlignment = Enum.TextXAlignment.Left
        accStatsHeader.Parent = main

        local levelLabel = Instance.new("TextLabel")
        levelLabel.Name = "LevelLabel"
        levelLabel.Size = UDim2.new(0.4, 0, 0, 20)
        levelLabel.Position = UDim2.new(0.08, 0, 0, 126)
        levelLabel.BackgroundTransparency = 1
        levelLabel.Text = "Level: 10"
        levelLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        levelLabel.Font = Enum.Font.GothamBold
        levelLabel.TextSize = 14
        levelLabel.TextXAlignment = Enum.TextXAlignment.Left
        levelLabel.Parent = main

        local raceLabel = Instance.new("TextLabel")
        raceLabel.Name = "RaceLabel"
        raceLabel.Size = UDim2.new(0.4, 0, 0, 20)
        raceLabel.Position = UDim2.new(0.08, 0, 0, 154)
        raceLabel.BackgroundTransparency = 1
        raceLabel.Text = "Race: Human"
        raceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        raceLabel.Font = Enum.Font.GothamBold
        raceLabel.TextSize = 14
        raceLabel.TextXAlignment = Enum.TextXAlignment.Left
        raceLabel.Parent = main

        local beliLabel = Instance.new("TextLabel")
        beliLabel.Name = "BeliLabel"
        beliLabel.Size = UDim2.new(0.4, 0, 0, 20)
        beliLabel.Position = UDim2.new(0.08, 0, 0, 182)
        beliLabel.BackgroundTransparency = 1
        beliLabel.Text = "Beli: 2,128"
        beliLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        beliLabel.Font = Enum.Font.GothamBold
        beliLabel.TextSize = 14
        beliLabel.TextXAlignment = Enum.TextXAlignment.Left
        beliLabel.Parent = main

        local fragLabel = Instance.new("TextLabel")
        fragLabel.Name = "FragLabel"
        fragLabel.Size = UDim2.new(0.4, 0, 0, 20)
        fragLabel.Position = UDim2.new(0.08, 0, 0, 210)
        fragLabel.BackgroundTransparency = 1
        fragLabel.Text = "Frag: 0"
        fragLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        fragLabel.Font = Enum.Font.GothamBold
        fragLabel.TextSize = 14
        fragLabel.TextXAlignment = Enum.TextXAlignment.Left
        fragLabel.Parent = main

        -- Right Column: Account Items
        local accItemsHeader = Instance.new("TextLabel")
        accItemsHeader.Size = UDim2.new(0.4, 0, 0, 20)
        accItemsHeader.Position = UDim2.new(0.58, 0, 0, 98)
        accItemsHeader.BackgroundTransparency = 1
        accItemsHeader.Text = "Account Items"
        accItemsHeader.TextColor3 = Color3.fromRGB(250, 195, 35)
        accItemsHeader.Font = Enum.Font.GothamBold
        accItemsHeader.TextSize = 14
        accItemsHeader.TextXAlignment = Enum.TextXAlignment.Left
        accItemsHeader.Parent = main

        local itemsListFrame = Instance.new("Frame")
        itemsListFrame.Name = "ItemsListFrame"
        itemsListFrame.Size = UDim2.new(0.38, 0, 0, 110)
        itemsListFrame.Position = UDim2.new(0.58, 0, 0, 124)
        itemsListFrame.BackgroundTransparency = 1
        itemsListFrame.BorderSizePixel = 0
        itemsListFrame.Parent = main

        local itemsLayout = Instance.new("UIListLayout")
        itemsLayout.SortOrder = Enum.SortOrder.LayoutOrder
        itemsLayout.Padding = UDim.new(0, 6)
        itemsLayout.Parent = itemsListFrame

        -- Bottom Divider Line
        local div2 = Instance.new("Frame")
        div2.Name = "Divider2"
        div2.Size = UDim2.new(0.92, 0, 0, 1.5)
        div2.Position = UDim2.new(0.04, 0, 0, 238)
        div2.BackgroundColor3 = Color3.fromRGB(190, 190, 200)
        div2.BorderSizePixel = 0
        div2.Parent = main

        -- Bottom Milestone Badges (2 rows of 3)
        local function CreateMilestoneBadge(parentObj, name, xPos, yPos)
            local container = Instance.new("Frame")
            container.Name = name:gsub("%s+", "") .. "Badge"
            container.Size = UDim2.new(0.3, 0, 0, 22)
            container.Position = UDim2.new(xPos, 0, 0, yPos)
            container.BackgroundTransparency = 1
            container.Parent = parentObj

            local dot = Instance.new("Frame")
            dot.Name = "Dot"
            dot.Size = UDim2.new(0, 10, 0, 10)
            dot.Position = UDim2.new(0, 0, 0.5, -5)
            dot.BackgroundColor3 = Color3.fromRGB(255, 65, 80) -- Default Red
            dot.BorderSizePixel = 0
            dot.Parent = container

            local dotCorner = Instance.new("UICorner")
            dotCorner.CornerRadius = UDim.new(1, 0)
            dotCorner.Parent = dot

            local text = Instance.new("TextLabel")
            text.Name = "Label"
            text.Size = UDim2.new(1, -16, 1, 0)
            text.Position = UDim2.new(0, 16, 0, 0)
            text.BackgroundTransparency = 1
            text.Text = name
            text.TextColor3 = Color3.fromRGB(255, 255, 255)
            text.Font = Enum.Font.GothamBold
            text.TextSize = 13
            text.TextXAlignment = Enum.TextXAlignment.Left
            text.Parent = container

            return {
                Container = container,
                Dot = dot,
                Label = text,
                SetStatus = function(status)
                    if status == true or status == "DONE" then
                        dot.BackgroundColor3 = Color3.fromRGB(50, 240, 110) -- Green
                    elseif status == "LOCKED" then
                        dot.BackgroundColor3 = Color3.fromRGB(150, 160, 175) -- Grey
                    else
                        dot.BackgroundColor3 = Color3.fromRGB(255, 65, 80) -- Red
                    end
                end
            }
        end

        local badges = {
            Godhuman = CreateMilestoneBadge(main, "GodHuman", 0.05, 248),
            CDK = CreateMilestoneBadge(main, "Cursed Dual Katana", 0.38, 248),
            Valkyrie = CreateMilestoneBadge(main, "Valkyrie Helm", 0.71, 248),
            SoulGuitar = CreateMilestoneBadge(main, "Skull Guitar", 0.05, 280),
            MirrorFractal = CreateMilestoneBadge(main, "Mirror Fractal", 0.38, 280),
            PullLever = CreateMilestoneBadge(main, "Pull Lever", 0.71, 280),
        }

        -- DRAGGABLE LOGIC FOR FLOATING BUTTON & MAIN FRAME
        MakeDraggable(floatBtn, function()
            UI_Visible = not UI_Visible
            main.Visible = UI_Visible
        end)

        MakeDraggable(main, nil)

        sg.Parent = parent

        -- Automatically trigger DLC Code redemption
        RedeemAllDLCCodes()

        -- TELEMETRY & STATUS REFRESH LOOP
        task.spawn(function()
            while (runtime and runtime.alive) do
                task.wait(1)
                pcall(function()
                    local d = LocalPlayer:FindFirstChild("Data")
                    local lvl = d and d:FindFirstChild("Level") and d.Level.Value or 1
                    local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
                    local frags = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0
                    local raceName = (d and d:FindFirstChild("Race") and d.Race.Value) or GetPlayerRace() or "Human"
                    local sea = Data.GetSea()

                    seaTitle.Text = string.format("<Sea %d>", sea)
                    levelLabel.Text = "Level: " .. tostring(lvl)
                    raceLabel.Text = "Race: " .. tostring(raceName)
                    beliLabel.Text = "Beli: " .. FormatNumber(beli)
                    fragLabel.Text = "Frag: " .. FormatNumber(frags)

                    actionLabel.Text = HUDStatus
                    subActionLabel.Text = HUDSubStatus

                    -- Refresh Account Items list
                    for _, child in ipairs(itemsListFrame:GetChildren()) do
                        if child:IsA("TextLabel") then child:Destroy() end
                    end

                    local itemsCount = {}
                    for _, tool in ipairs(LocalPlayer.Backpack:GetChildren()) do
                        if tool:IsA("Tool") then
                            itemsCount[tool.Name] = (itemsCount[tool.Name] or 0) + 1
                        end
                    end
                    if LocalPlayer.Character then
                        for _, tool in ipairs(LocalPlayer.Character:GetChildren()) do
                            if tool:IsA("Tool") then
                                itemsCount[tool.Name] = (itemsCount[tool.Name] or 0) + 1
                            end
                        end
                    end

                    local displayed = 0
                    for itemName, count in pairs(itemsCount) do
                        if displayed < 4 then
                            local itemLbl = Instance.new("TextLabel")
                            itemLbl.Size = UDim2.new(1, 0, 0, 18)
                            itemLbl.BackgroundTransparency = 1
                            itemLbl.Text = string.format("%s x%d", itemName, count)
                            itemLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
                            itemLbl.Font = Enum.Font.GothamBold
                            itemLbl.TextSize = 13
                            itemLbl.TextXAlignment = Enum.TextXAlignment.Left
                            itemLbl.Parent = itemsListFrame
                            displayed = displayed + 1
                        end
                    end
                    if displayed == 0 then
                        local emptyLbl = Instance.new("TextLabel")
                        emptyLbl.Size = UDim2.new(1, 0, 0, 18)
                        emptyLbl.BackgroundTransparency = 1
                        emptyLbl.Text = "Tool x1"
                        emptyLbl.TextColor3 = Color3.fromRGB(180, 180, 180)
                        emptyLbl.Font = Enum.Font.GothamBold
                        emptyLbl.TextSize = 13
                        emptyLbl.TextXAlignment = Enum.TextXAlignment.Left
                        emptyLbl.Parent = itemsListFrame
                    end

                    -- Refresh Milestone Badges
                    badges.Godhuman.SetStatus(CheckItemOwned("Godhuman") or CheckItemOwned("GodHuman"))
                    badges.CDK.SetStatus(CheckItemOwned("Cursed Dual Katana"))
                    badges.Valkyrie.SetStatus(CheckItemOwned("Valkyrie Helm"))
                    badges.SoulGuitar.SetStatus(CheckItemOwned("Soul Guitar") or CheckItemOwned("Skull Guitar"))
                    badges.MirrorFractal.SetStatus(CheckItemOwned("Mirror Fractal"))
                    badges.PullLever.SetStatus(CheckPullLeverStatus())
                end)
            end
        end)
    end)
end
CreateHUD()

-- ====================================================================
-- 13. MASTER AUTONOMOUS PROGRESSION LOOP (1 TO MAX 2550+)
-- ====================================================================
local FarmWatchdog = { Mob = nil, HP = nil, Since = 0 }
local SpawnPatrolIdx = 1
local SpawnPatrolAt = 0

local function NormalizeQuestText(str)
    if not str then return "" end
    local s = tostring(str):lower()
    s = s:gsub("military ", "mil. ")
    s = s:gsub("posessed", "possessed")
    s = s:gsub("mummies", "mummy")
    s = s:gsub("spies", "spy")
    s = s:gsub("thieves", "thief")
    s = s:gsub("snowmen", "snowman")
    return s
end

local function FindMobSpawnWaitCF(mobName, fallbackPosM, questPos)
    local spawns = {}
    local nearSpawns = {}
    local refCenter = (questPos and questPos.Position) or fallbackPosM.Position

    local function collectFrom(container)
        if not container or not mobName then return end
        for _, sp in ipairs(container:GetChildren()) do
            if sp.Name == mobName or sp.Name:sub(1, #mobName + 2) == (mobName .. " [") then
                local pos = sp:IsA("BasePart") and sp.Position or (sp:IsA("Model") and sp:GetPivot().Position)
                if pos then
                    table.insert(spawns, pos)
                    if (pos - refCenter).Magnitude <= 3500 then
                        table.insert(nearSpawns, pos)
                    end
                end
            end
        end
    end

    local worldOrigin = Workspace:FindFirstChild("_WorldOrigin")
    collectFrom(worldOrigin and worldOrigin:FindFirstChild("EnemySpawns"))
    collectFrom(ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder"))

    local pool = (#nearSpawns > 0) and nearSpawns or spawns
    if #pool > 0 then
        if (tick() - SpawnPatrolAt) > 2.5 then
            SpawnPatrolAt = tick()
            SpawnPatrolIdx = (SpawnPatrolIdx % #pool) + 1
        end
        local idx = ((SpawnPatrolIdx - 1) % #pool) + 1
        return CFrame.new(pool[idx] + Vector3.new(0, 25, 0))
    end
    return CFrame.new(fallbackPosM.Position + Vector3.new(0, 25, 0))
end

local Sea2BartiloPlatesDone = false

task.spawn(function()
    while (runtime and runtime.alive) do
        task.wait(0.1)
        pcall(function()
            local comm = GetCommF()
            local data = LocalPlayer:FindFirstChild("Data")
            local level = data and data:FindFirstChild("Level") and data.Level.Value or 1
            local currentSea = Data.GetSea()

            -- Sea 1 -> 2 Transition
            if currentSea == 1 and level >= 700 and comm then
                local progState = nil
                pcall(function() progState = comm:InvokeServer("DressrosaQuestProgress") end)
                local progNum = nil
                pcall(function() progNum = comm:InvokeServer("DressrosaQuestProgress", "Dressrosa") end)
                if (type(progState) == "table" and progState.KilledIceBoss) or progNum == 0 then
                    HUDStatus = "Traveling to Sea 2 (Dressrosa)"
                    comm:InvokeServer("TravelDressrosa")
                    return
                end

                HUDStatus = "Unlocking Sea 2 (Detective & Ice Admiral)"
                if type(progState) ~= "table" or not progState.TalkedDetective then
                    toTarget(CFrame.new(4852.28, 5.65, 718.53), 5)
                    task.wait(0.35)
                    comm:InvokeServer("DressrosaQuestProgress", "Detective")
                    comm:InvokeServer("DressrosaQuestProgress", "Detective")
                    task.wait(0.35)
                    comm:InvokeServer("DressrosaQuestProgress", "UseKey")
                    return
                end

                if not progState.UsedKey then
                    toTarget(CFrame.new(1347.71, 37.37, -1325.64), 8)
                    comm:InvokeServer("DressrosaQuestProgress", "UseKey")
                    task.wait(0.35)
                end

                local enemies = Workspace:FindFirstChild("Enemies")
                local iceAdmiral = enemies and enemies:FindFirstChild("Ice Admiral")
                if iceAdmiral and IsMobAlive(iceAdmiral) then
                    local root = iceAdmiral:FindFirstChild("HumanoidRootPart")
                    if root then
                        toTarget(GetFarmCFrame(root), 5)
                        BringMob(iceAdmiral)
                        EquipWeapon()
                        return
                    end
                else
                    toTarget(CFrame.new(1347.71, 37.37, -1325.64), 10)
                    comm:InvokeServer("DressrosaQuestProgress", "UseKey")
                    return
                end
            end

            -- Sea 2 -> 3 Transition (Bartilo -> Don Swan -> rip_indra -> TravelZou)
            if currentSea == 2 and level >= 1500 and comm then
                local zCheck = nil
                pcall(function() zCheck = comm:InvokeServer("ZQuestProgress", "Check") end)
                if zCheck == 1 then
                    HUDStatus = "Traveling to Sea 3 (Zou)"
                    comm:InvokeServer("TravelZou")
                    return
                end

                local enemies = Workspace:FindFirstChild("Enemies")
                local ripIndra = enemies and enemies:FindFirstChild("rip_indra")
                if ripIndra and IsMobAlive(ripIndra) then
                    local root = ripIndra:FindFirstChild("HumanoidRootPart")
                    if root then
                        HUDStatus = "Unlocking Sea 3: Defeating rip_indra!"
                        toTarget(GetFarmCFrame(root), 5)
                        BringMob(ripIndra)
                        EquipWeapon()
                        return
                    end
                end

                if zCheck == 0 then
                    HUDStatus = "Unlocking Sea 3: Starting rip_indra Fight..."
                    local mrCaptainCF = CFrame.new(-1926.32, 12.82, 1738.31)
                    toTarget(mrCaptainCF, 8)
                    local hrpNow = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                    if hrpNow and (hrpNow.Position - mrCaptainCF.Position).Magnitude <= 12 then
                        comm:InvokeServer("ZQuestProgress", "Begin")
                        task.wait(0.5)
                    end
                    return
                end

                -- Ensure Bartilo Quest completed (needed before Trevor / Don Swan)
                local bart = nil
                pcall(function() bart = comm:InvokeServer("BartiloQuestProgress") end)
                if type(bart) == "table" then
                    if not bart.KilledBandits then
                        local hasQ, qT = GetActiveQuestState()
                        if hasQ and qT and not NormalizeQuestText(qT):find("swan pirate", 1, true) then
                            comm:InvokeServer("AbandonQuest")
                            task.wait(0.3)
                            return
                        end
                        if not hasQ then
                            HUDStatus = "Sea 3 Prep: Accepting Bartilo Quest (50 Swan Pirates)"
                            toTarget(CFrame.new(-456.28, 73.02, 299.89), 8)
                            local hrpNow = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                            if hrpNow and (hrpNow.Position - Vector3.new(-456.28, 73.02, 299.89)).Magnitude <= 15 then
                                comm:InvokeServer("StartQuest", "BartiloQuest", 1)
                                task.wait(0.35)
                            end
                            return
                        end
                        HUDStatus = "Sea 3 Prep: Bartilo (Swan Pirates)"
                        EquipWeapon()
                        local targetSP = nil
                        if enemies then
                            for _, mob in ipairs(enemies:GetChildren()) do
                                if mob.Name == "Swan Pirate" and IsMobAlive(mob) then
                                    targetSP = mob
                                    break
                                end
                            end
                        end
                        if targetSP and targetSP:FindFirstChild("HumanoidRootPart") then
                            toTarget(GetFarmCFrame(targetSP.HumanoidRootPart), 5)
                            BringMob(targetSP)
                        else
                            toTarget(FindMobSpawnWaitCF("Swan Pirate", CFrame.new(1068.66, 137.61, 1322.11)), 10)
                        end
                        return
                    elseif not bart.KilledSpring then
                        local jeremy = enemies and enemies:FindFirstChild("Jeremy")
                        if jeremy and IsMobAlive(jeremy) and jeremy:FindFirstChild("HumanoidRootPart") then
                            HUDStatus = "Sea 3 Prep: Defeating Jeremy (Bartilo)"
                            toTarget(GetFarmCFrame(jeremy.HumanoidRootPart), 5)
                            BringMob(jeremy)
                            EquipWeapon()
                            return
                        end
                    elseif not bart.DidPlates and not Sea2BartiloPlatesDone then
                        HUDStatus = "Sea 3 Prep: Solving Colosseum Plates (Bartilo)"
                        local plates = {
                            CFrame.new(-1836, 11, 1714),
                            CFrame.new(-1850.49, 13.18, 1750.90),
                            CFrame.new(-1858.87, 19.38, 1712.02),
                            CFrame.new(-1803.94, 16.58, 1750.90),
                            CFrame.new(-1858.56, 16.86, 1724.80),
                            CFrame.new(-1869.54, 15.99, 1681.01),
                            CFrame.new(-1800.10, 16.50, 1684.52),
                            CFrame.new(-1819.26, 14.80, 1717.91),
                            CFrame.new(-1813.52, 14.86, 1724.80)
                        }
                        for _, pCF in ipairs(plates) do
                            toTarget(pCF, 3)
                            task.wait(0.6)
                        end
                        Sea2BartiloPlatesDone = true
                        return
                    end
                end

                local trevorStatus = nil
                pcall(function() trevorStatus = comm:InvokeServer("TalkTrevor", "1") end)
                if trevorStatus == 0 then
                    local donSwan = enemies and enemies:FindFirstChild("Don Swan")
                    if donSwan and IsMobAlive(donSwan) and donSwan:FindFirstChild("HumanoidRootPart") then
                        HUDStatus = "Sea 3 Prep: Defeating Don Swan!"
                        toTarget(GetFarmCFrame(donSwan.HumanoidRootPart), 5)
                        BringMob(donSwan)
                        EquipWeapon()
                        return
                    end
                end
            end

            -- Fighting Style Acquisition & Upgrade Preemption (Combat -> Dark Step -> Godhuman)
            if StepMeleeBuy and StepMeleeBuy() then
                return
            end

            -- Race Progression Engine (V2/V3 in Sea 2, V4 in Sea 3)
            if Race and Race.Step then
                if Race.Step() then
                    HUDStatus = "Race Progression Active (V2/V3/V4)"
                    return
                end
            end

            -- Secret Quests & Bonus Moments Engine (All Seas: Bonus Moments & Saber in Sea 1, Rare Items in Sea 2, CDK/Soul Guitar in Sea 3)
            if SecretQuests and SecretQuests.Step then
                if SecretQuests.Step() then
                    HUDStatus = "Secret Quest / Bonus Moment Active"
                    return
                end
            end

            -- Standard Quest Farming
            local quest = Data.GetQuest(level)
            if not quest then return end

            local hasQuest, questTitle = GetActiveQuestState()

            -- Abandon outdated quests (only when title has real objective text matching neither Mob nor Quest)
            if hasQuest and questTitle then
                local normTitle = NormalizeQuestText(questTitle):gsub("^%s*(.-)%s*$", "%1")
                local normMob = NormalizeQuestText(quest.Mob)
                local normQuestName = quest.Quest:lower()
                if normTitle ~= "" and normTitle ~= "quest" and #normTitle >= 4
                    and not normTitle:find(normMob, 1, true)
                    and not normTitle:find(normQuestName, 1, true)
                then
                    HUDStatus = string.format("Switching Quest -> %s (Lv %d)", quest.Mob, level)
                    comm:InvokeServer("AbandonQuest")
                    task.wait(0.35)
                    return
                end
            end

            local livePosQ = GetLiveQuestNPCCF(quest.Quest, quest.Min) or quest.PosQ

            if not hasQuest then
                HUDStatus = string.format("Accepting Quest: %s (%s)", quest.Quest, quest.Mob)
                local targetQ = livePosQ
                pcall(function()
                    local npcs = Workspace:FindFirstChild("NPCs")
                    if npcs then
                        local bestDist = 250
                        for _, npc in ipairs(npcs:GetChildren()) do
                            if npc:IsA("Model") and (npc.Name:find("Quest") or npc.Name:find(quest.Quest) or npc.Name == "Marine Leader" or npc.Name == "Mole") then
                                local root = npc:FindFirstChild("HumanoidRootPart") or npc:FindFirstChild("Head")
                                local d = root and (root.Position - livePosQ.Position).Magnitude or math.huge
                                if d <= bestDist then
                                    bestDist = d
                                    targetQ = root.CFrame
                                end
                            end
                        end
                    end
                end)
                -- Hover slightly above the NPC ring to invoke StartQuest without triggering old Dialogue UI
                local approachQ = CFrame.new(targetQ.Position + Vector3.new(0, 6, 4))
                toTarget(approachQ, 8)
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if hrp and (hrp.Position - targetQ.Position).Magnitude <= 22 and comm then
                    comm:InvokeServer("StartQuest", quest.Quest, quest.Id)
                    CloseQuestDialogue()
                    task.wait(0.35)
                    return
                end
            else
                CloseQuestDialogue()
                EquipWeapon()
                local targetMob = nil
                local enemies = Workspace:FindFirstChild("Enemies")
                local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                local now = tick()
                if enemies then
                    local refPos = (hrp and hrp.Position) or quest.PosM.Position
                    local bestExactDist, bestPrefDist = math.huge, math.huge
                    local exactMob, prefMob, fallbackMob = nil, nil, nil
                    local bestFallbackDist = math.huge
                    local lowMobName = quest.Mob:lower()
                    for _, mob in ipairs(enemies:GetChildren()) do
                        if IsMobAlive(mob) then
                            local mRoot = mob:FindFirstChild("HumanoidRootPart")
                            local dist = mRoot and (mRoot.Position - refPos).Magnitude or math.huge
                            local isMatch = (mob.Name == quest.Mob)
                                or (mob.Name:sub(1, #quest.Mob + 2) == (quest.Mob .. " [") and not mob.Name:find("Escap"))
                                or (mob.Name:lower():find(lowMobName, 1, true) and not mob.Name:find("Escap"))
                            if isMatch then
                                local ignoreUntil = mob:GetAttribute("IgnoreTargetUntil") or 0
                                if now < ignoreUntil then
                                    if dist < bestFallbackDist then
                                        bestFallbackDist = dist
                                        fallbackMob = mob
                                    end
                                elseif mob.Name == quest.Mob then
                                    if dist < bestExactDist then
                                        bestExactDist = dist
                                        exactMob = mob
                                    end
                                elseif dist < bestPrefDist then
                                    bestPrefDist = dist
                                    prefMob = mob
                                end
                            end
                        end
                    end
                    targetMob = exactMob or prefMob or fallbackMob
                end

                if targetMob then
                    HUDStatus = string.format("Farming %s [%s] (Lv %d)", quest.Mob, tostring(CombatNet.ActiveMode or "Scan"), level)
                    local mobHRP = targetMob:FindFirstChild("HumanoidRootPart")
                    local mobHum = targetMob:FindFirstChildOfClass("Humanoid")
                    if mobHRP and mobHum then
                        -- Release & move on if a brought/glitched mob takes zero damage for 8.0s
                        if hrp and (hrp.Position - mobHRP.Position).Magnitude <= 40 then
                            if FarmWatchdog.Mob ~= targetMob then
                                FarmWatchdog.Mob = targetMob
                                FarmWatchdog.HP = mobHum.Health
                                FarmWatchdog.Since = now
                            elseif mobHum.Health < (FarmWatchdog.HP or mobHum.Health) then
                                FarmWatchdog.HP = mobHum.Health
                                FarmWatchdog.Since = now
                            elseif (now - FarmWatchdog.Since) >= 8.0 then
                                ReleaseMob(targetMob)
                                targetMob:SetAttribute("IgnoreBringUntil", now + 12)
                                targetMob:SetAttribute("IgnoreTargetUntil", now + 4)
                                FarmWatchdog.Mob = nil
                                return
                            end
                        end

                        local isEscapedPrisoner = targetMob.Name:find("Escap") or targetMob.Name:find("Puncher") or (targetMob:FindFirstChildWhichIsA("ProximityPrompt", true) ~= nil)
                        if isEscapedPrisoner and not targetMob:GetAttribute("Confronted") then
                            pcall(function()
                                local prompt = targetMob:FindFirstChildWhichIsA("ProximityPrompt", true)
                                if prompt and type(fireproximityprompt) == "function" then
                                    fireproximityprompt(prompt, 0)
                                end
                                if comm then
                                    comm:InvokeServer("TalkToNPC", targetMob.Name)
                                    comm:InvokeServer("TalkToNPC", targetMob)
                                end
                                local dc = ReplicatedStorage:FindFirstChild("DialogueController")
                                if dc then
                                    local ok, mod = pcall(require, dc)
                                    if ok and mod and mod.select then
                                        for _, opt in ipairs({ "Not this time", "Not this", "No thanks", "No", "Decline" }) do
                                            pcall(mod.select, opt)
                                        end
                                        if mod.close then pcall(mod.close) end
                                    end
                                end
                                targetMob:SetAttribute("Confronted", true)
                            end)
                        end
                        local farmCF = isEscapedPrisoner and (mobHRP.CFrame * CFrame.new(0, 3, -4)) or GetFarmCFrame(mobHRP)
                        toTarget(farmCF, 5)
                        BringMob(targetMob)
                    end
                else
                    HUDStatus = string.format("Waiting Spawn: %s (Lv %d)", quest.Mob, level)
                    FarmWatchdog.Mob = nil
                    toTarget(FindMobSpawnWaitCF(quest.Mob, quest.PosM, livePosQ), 10)
                end
            end
        end)
    end
end)

print("[🍌 Banana Kaitun Standalone] Initialized with BananaHub schema & Ultra FPS Boost!")
