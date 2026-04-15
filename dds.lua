--[[
    =========================================================
    ☕ AUTO BARISTA V29 - PRO MAX EDITION ☕
    👑 Owner        : King Akbar (GitHub: Akbar025zzz)
    🛡️ Protection   : Plan B Pro Max (Memory, Killer, Anti-Log)
    ⚙️ Features     : Tween TP, Smart Minigame, Auto Failsafe
    =========================================================
]]

-- ==========================================
-- 1. SERVICES & VARIABLES
-- ==========================================
local Players               = game:GetService("Players")
local VirtualUser           = game:GetService("VirtualUser")
local VirtualInputManager   = game:GetService("VirtualInputManager")
local RunService            = game:GetService("RunService")
local ReplicatedStorage     = game:GetService("ReplicatedStorage")
local TweenService          = game:GetService("TweenService")
local StarterGui            = game:GetService("StarterGui")

local player                = Players.LocalPlayer
local character             = player.Character or player.CharacterAdded:Wait()
local humanoid              = character:WaitForChild("Humanoid")
local root                  = character:WaitForChild("HumanoidRootPart")

-- ==========================================
-- 2. HIDE IDENTITY
-- ==========================================
pcall(function()
    player.DisplayName = "King Akbar"
end)

-- ==========================================
-- 3. PLAN B PRO MAX: ANTI-CHEAT BYPASS
-- ==========================================
print("🛡️ [King Akbar AC] Memulai Plan B Pro Max...")

task.spawn(function()
    -- A. Anti-LogService (Bungkam alarm merah)
    pcall(function()
        local ScriptContext = game:GetService("ScriptContext")
        local LogService = game:GetService("LogService")

        if getconnections then
            for _, conn in ipairs(getconnections(ScriptContext.Error)) do conn:Disable() end
            for _, conn in ipairs(getconnections(LogService.MessageOut)) do conn:Disable() end
        end
    end)

    -- B. Script Killer (Membunuh script '.Client.Core.Anti')
    task.spawn(function()
        while task.wait(5) do
            pcall(function()
                for _, obj in ipairs(game:GetDescendants()) do
                    if obj:IsA("LocalScript") and obj.Name == "Anti" then
                        obj.Disabled = true
                    end
                end
            end)
        end
    end)

    -- C. Memory Bypass (Melumpuhkan Detected function)
    while task.wait(2) do
        pcall(function()
            for _, v in next, getgc(true) do
                if typeof(v) == "table" and rawget(v, "Detected") and typeof(rawget(v, "Detected")) == "function" then
                    hookfunction(v.Detected, function(...) return nil end)
                end
            end
        end)
    end
end)
print("✅ [King Akbar AC] Bypass Aktif! Anti-Cheat berhasil dibungkam.")

-- ==========================================
-- 4. ANTI AFK SYSTEM
-- ==========================================
player.Idled:Connect(function()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton2(Vector2.new())
end)

-- ==========================================
-- 5. COORDINATES & SETTINGS
-- ==========================================
local TARGET_BARISTA     = Vector3.new(-4990.83, 4.09, -715.61)
local COFFEE_MACHINE_POS = Vector3.new(-4998.02, 4.09, -793.15)
local CASHIER_POS        = Vector3.new(-4995.42, 4.09, -759.04)
local SHIFT_START_POS    = Vector3.new(-4990.83, 4.09, -715.61) 

local MACHINE_ROUTE = {
    Vector3.new(-4995.341309, 4.289086, -801.850220),
    Vector3.new(-5007.872070, 4.289086, -801.314514),
    Vector3.new(-5006.809082, 4.289086, -728.798645),
    Vector3.new(-4999.592773, 3.189320, -670.799133),
    Vector3.new(-5113.675781, 3.189320, -672.781311),
}

-- ==========================================
-- 6. UTILITY FUNCTIONS (OPTIMIZED)
-- ==========================================
local function randomDelay(min, max)
    task.wait(math.random(min * 100, max * 100) / 100)
end

local function teleportTo(pos)
    root.CFrame = CFrame.new(pos)
    task.wait(0.1)
end

local function tweenTo(targetPos)
    -- Nonaktifkan collision sekali, bukan loop GetDescendants
    local parts = {}
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            parts[part] = part.CanCollide
            part.CanCollide = false
        end
    end

    local speed = 35
    local distance = (root.Position - targetPos).Magnitude
    local timeToTravel = math.max(distance / speed, 0.05)
    local tweenInfo = TweenInfo.new(timeToTravel, Enum.EasingStyle.Linear)
    local tween = TweenService:Create(root, tweenInfo, {CFrame = CFrame.new(targetPos)})

    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.zero
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Parent = root

    tween:Play()
    tween.Completed:Wait()
    bv:Destroy()

    -- Restore collision
    for part, wasCollide in pairs(parts) do
        part.CanCollide = wasCollide
    end
end

-- ==========================================
-- CACHE HELPERS (Kurangi GetDescendants spam)
-- ==========================================
local cachedWorkspaceDescendants = {}
local lastCacheTime = 0
local CACHE_TTL = 3 -- detik

local function getWorkspaceDescendants()
    local now = tick()
    if now - lastCacheTime > CACHE_TTL then
        cachedWorkspaceDescendants = workspace:GetDescendants()
        lastCacheTime = now
    end
    return cachedWorkspaceDescendants
end

-- ==========================================
-- 7. SHIFT MANAGEMENT (OPTIMIZED)
-- ==========================================
local shiftActive = false

local function isShiftActive()
    for _, v in ipairs(getWorkspaceDescendants()) do
        if v:IsA("ProximityPrompt") and v.ActionText == "Start Shift" then
            if v.Enabled and (v.Parent.Position - root.Position).Magnitude < 50 then
                return false
            end
        end
    end
    local gui = player.PlayerGui:FindFirstChild("BaristaGUI")
    return (gui and gui.Enabled)
end

local function startShift()
    if (root.Position - SHIFT_START_POS).Magnitude > 10 then tweenTo(SHIFT_START_POS) end
    for _, v in ipairs(getWorkspaceDescendants()) do
        if v:IsA("ProximityPrompt") and v.ActionText == "Start Shift"
            and (v.Parent.Position - root.Position).Magnitude < 20 then
            if v.HoldDuration > 0 then task.wait(v.HoldDuration) end
            pcall(fireproximityprompt, v)
            task.wait(1.5)
            return true
        end
    end
    return false
end

local function endShift()
    for _, v in ipairs(getWorkspaceDescendants()) do
        if v:IsA("ProximityPrompt") then
            local txt = string.lower(v.ActionText or v.Name or "")
            if (txt:find("end shift") or txt:find("stop shift") or txt:find("quit"))
                and (v.Parent.Position - root.Position).Magnitude < 40 then
                if v.HoldDuration > 0 then task.wait(v.HoldDuration) end
                pcall(fireproximityprompt, v)
                task.wait(2)
                return true
            end
        end
    end
    return false
end

local function restartShift()
    print("⚠️ Anti-Stuck: Me-restart Shift...")
    if (root.Position - SHIFT_START_POS).Magnitude > 15 then teleportTo(SHIFT_START_POS) end
    endShift()
    randomDelay(1.5, 2.5)
    shiftActive = startShift()
end

-- ==========================================
-- 8. FIX MACHINE SYSTEM (OPTIMIZED)
-- ==========================================
local fixingMachine = false

local function doFixMachine()
    if fixingMachine then return end
    fixingMachine = true
    print("🛠️ Mesin rusak! Memperbaiki otomatis...")
    pcall(function() humanoid:UnequipTools() end)

    for _, pos in ipairs(MACHINE_ROUTE) do
        tweenTo(pos)
        randomDelay(0.1, 0.3)
    end

    for retry = 1, 7 do
        local fixed = false
        for _, v in ipairs(getWorkspaceDescendants()) do
            if v:IsA("ProximityPrompt") and v.Enabled then
                local txt = string.lower(v.ActionText or v.Name or "")
                if (txt:find("fix") or txt:find("repair") or txt:find("restock") or txt:find("machine"))
                    and (v.Parent.Position - root.Position).Magnitude < 30 then
                    if v.HoldDuration > 0 then task.wait(v.HoldDuration) end
                    pcall(fireproximityprompt, v)
                    task.wait(2.5)
                    fixed = true
                    break
                end
            end
        end
        if fixed then break end
        randomDelay(1, 1.5)
    end

    for i = #MACHINE_ROUTE - 1, 1, -1 do
        tweenTo(MACHINE_ROUTE[i])
        randomDelay(0.1, 0.3)
    end

    tweenTo(COFFEE_MACHINE_POS)
    randomDelay(0.5, 1)
    fixingMachine = false
    print("✅ Perbaikan selesai!")
end

-- ==========================================
-- 10. SMART MINIGAME (OPTIMIZED - Throttled)
-- ==========================================
local isTapping = false
local MINIGAME_INTERVAL = 0.05 -- cek tiap 50ms, bukan tiap frame

task.spawn(function()
    while true do
        task.wait(MINIGAME_INTERVAL)
        pcall(function()
            local gui = player.PlayerGui:FindFirstChild("BaristaGUI")
            if not (gui and gui.Enabled) then return end

            local mf = gui:FindFirstChild("MinigameFrame")
            if not (mf and mf.Visible) then return end

            local bg = mf:FindFirstChild("BackgroundBar")
            if not bg then return end

            local targetZone = bg:FindFirstChild("TargetZone")
            local capsule = nil
            for _, v in ipairs(bg:GetChildren()) do
                if v:IsA("GuiObject") and v.Name ~= "TargetZone"
                    and not v:IsA("UIStroke") and not v:IsA("UICorner") then
                    capsule = v
                    break
                end
            end

            if not (targetZone and capsule and not isTapping) then return end

            local offsetError = math.random(-25, 25)
            local fakeTargetCenterY = targetZone.AbsolutePosition.Y + (targetZone.AbsoluteSize.Y / 2) + offsetError
            local capsuleCenterY = capsule.AbsolutePosition.Y + (capsule.AbsoluteSize.Y / 2)

            if capsuleCenterY <= fakeTargetCenterY then return end

            isTapping = true
            local cam = workspace.CurrentCamera
            local cx = cam.ViewportSize.X / 2
            local cy = cam.ViewportSize.Y / 2

            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)

            local r = math.random(1, 100)
            if r <= 12 then
                task.wait(math.random(60, 90) / 100)
            elseif r <= 25 then
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                task.wait(0.02)
                VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                task.wait(0.05)
                VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
                task.wait(0.02)
                VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
                task.wait(math.random(15, 20) / 100)
            else
                task.wait(math.random(15, 30) / 100)
            end
            isTapping = false
        end)
    end
end)

-- ==========================================
-- 11. MAIN FARMING LOOP (OPTIMIZED)
-- ==========================================
task.spawn(function()
    local lastOrderTime = tick()
    local lastShiftCheck = tick()

    while true do
        task.wait(0.9)

        if tick() - lastShiftCheck > 60 then
            lastShiftCheck = tick()
            local currentStatus = isShiftActive()
            if currentStatus ~= shiftActive then
                shiftActive = currentStatus
                if not shiftActive then
                    restartShift()
                    lastOrderTime = tick() + 10
                end
            end
        end

        local machineNeedsRepair = false
        local hasOrder = false

        -- Cek GUI sekali, bukan GetDescendants
        pcall(function()
            local baristaGui = player.PlayerGui:FindFirstChild("BaristaGUI")
            if not baristaGui then return end
            for _, element in ipairs(baristaGui:GetDescendants()) do
                if element:IsA("TextLabel") and element.Visible and element.Text then
                    local txt = string.lower(element.Text)
                    if txt:find("fix machine") or txt:find("maintenance") or txt:find("machine broke") then
                        machineNeedsRepair = true
                        break
                    elseif txt:find("npc") or txt:find("make:") or txt:find("order") or txt:find("brew") then
                        hasOrder = true
                    end
                end
            end
        end)

        if machineNeedsRepair and not fixingMachine then
            doFixMachine()
            lastOrderTime = tick()
        elseif not fixingMachine and hasOrder then
            lastOrderTime = tick()
            tweenTo(COFFEE_MACHINE_POS)
            randomDelay(0.4, 0.8)

            for _, v in ipairs(getWorkspaceDescendants()) do
                if v:IsA("ProximityPrompt") then
                    local act = string.lower(v.ActionText or "")
                    if (act == "start brewing!" or act:find("brew"))
                        and (v.Parent.Position - root.Position).Magnitude < 20 then
                        if v.HoldDuration > 0 then task.wait(v.HoldDuration) end
                        pcall(fireproximityprompt, v)
                        break
                    end
                end
            end

            local brewingTimeout = tick()
            while tick() - brewingTimeout < 25 do
                task.wait(0.5)
                local gui = player.PlayerGui:FindFirstChild("BaristaGUI")
                if not gui then break end
                local mf = gui:FindFirstChild("MinigameFrame", true)
                if not mf or not mf.Visible then break end
            end

            task.wait(1.2)

            local drinkReady = false
            for _, child in ipairs(character:GetChildren()) do
                if child:IsA("Tool") then drinkReady = true; break end
            end
            if not drinkReady then
                for _, child in ipairs(player.Backpack:GetChildren()) do
                    if child:IsA("Tool") then
                        humanoid:EquipTool(child)
                        drinkReady = true
                        break
                    end
                end
            end

            if drinkReady then
                tweenTo(CASHIER_POS)
                randomDelay(0.4, 0.8)
                for _, v in ipairs(getWorkspaceDescendants()) do
                    if v:IsA("ProximityPrompt") and string.find(string.lower(v.ActionText or ""), "serve")
                        and (v.Parent.Position - root.Position).Magnitude < 30 then
                        if v.HoldDuration > 0 then task.wait(v.HoldDuration) end
                        pcall(fireproximityprompt, v)
                        break
                    end
                end
            end
            randomDelay(3, 6)
        else
            if tick() - lastOrderTime > 90 then
                restartShift()
                lastOrderTime = tick() + 10
            end
        end
    end
end)
          
-- ==========================================
-- 12. FAILSAFE LOCATION LOOP
-- ==========================================
task.spawn(function()
    while true do
        task.wait(10)
        pcall(function()
            if not shiftActive and (root.Position - SHIFT_START_POS).Magnitude > 20 then 
                teleportTo(SHIFT_START_POS) 
            end
        end)
    end
end)

