1. Create LocalScript in StarterPlayerScripts
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- Shake Settings
local shaking = false
local power = 10
local decayRate = 5
local frequency = 20
local amplitude = 0
local shakeStart = 0

local function startShake(power)
    shaking = true
    amplitude = power
    shakeStart = tick()
end

RunService.RenderStepped:Connect(function(dt)
    if shaking then
        local elapsed = tick() - shakeStart
        local decay = math.exp(-decayRate * elapsed)
        local currentAmplitude = amplitude * decay

        if currentAmplitude < 0.01 then
            camera.CFrame = CFrame.new(camera.CFrame.Position, camera.CFrame.Position + camera.CFrame.LookVector)
            shaking = false
            return
        end

        local angleX = math.sin(tick() * frequency) * currentAmplitude
        local angleY = math.cos(tick() * frequency * 0.9) * currentAmplitude

        local rotation = CFrame.Angles(math.rad(angleX), math.rad(angleY), 0)
        local camCF = CFrame.new(camera.CFrame.Position, camera.CFrame.Position + camera.CFrame.LookVector)
        camera.CFrame = camCF * rotation
    end
end)

local function onCharacterAdded(character)
    local humanoid = character:WaitForChild("Humanoid")
    local lastHealth = humanoid.Health

    humanoid.HealthChanged:Connect(function(newHealth)
        if newHealth < lastHealth then
            local damage = lastHealth - newHealth
            local shakePower = math.clamp(damage / power, 1, 5)
            startShake(shakePower)
        end
        lastHealth = newHealth
    end)
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)