return function(ctx)
    local Hub = ctx.Hub
    local Lighting = ctx.Lighting
    local RunService = ctx.RunService
    local budgetYield = ctx.budgetYield
    do
        local fogColor = Lighting.FogColor

        if typeof(fogColor) == "Color3" and (fogColor.R + fogColor.G + fogColor.B < 0.3) then
            fogColor = Color3.fromRGB(188, 194, 204)
        end

        local worldVisuals = {
            preset = "Default",
            colorEffect = nil,
            bloomEffect = nil,
            sunRaysEffect = nil,
            depthEffect = nil,
            skybox = "Default",
            customSky = nil,
            hiddenSkies = {},
            snowEnabled = false,
            snowDensity = 600,
            snowPart = nil,
            snowEmitter = nil,
            snowConnection = nil,
            fogEnabled = false,
            fogColor = fogColor,
            fogDensity = "Medium",
            fogConnection = nil,
            applyingFog = false,
            original = {
                Ambient = Lighting.Ambient,
                OutdoorAmbient = Lighting.OutdoorAmbient,
                Brightness = Lighting.Brightness,
                ExposureCompensation = Lighting.ExposureCompensation,
                EnvironmentDiffuseScale = Lighting.EnvironmentDiffuseScale,
                EnvironmentSpecularScale = Lighting.EnvironmentSpecularScale,
                GlobalShadows = Lighting.GlobalShadows,
                ShadowSoftness = Lighting.ShadowSoftness,
                FogColor = Lighting.FogColor,
                FogStart = Lighting.FogStart,
                FogEnd = Lighting.FogEnd,
            },
        }

        Hub.WorldVisuals = worldVisuals

        local function createColorCorrectionEffect()
            if worldVisuals.colorEffect and worldVisuals.colorEffect.Parent then
                return worldVisuals.colorEffect
            end
            local v9 = Lighting:FindFirstChild("FoxnameWorldColor_" .. ctx.sessionId)

            if v9 then
                v9:Destroy()
            end

            local colorCorrectionEffect = Instance.new("ColorCorrectionEffect")
            colorCorrectionEffect.Name = "FoxnameWorldColor_" .. ctx.sessionId
            colorCorrectionEffect.Parent = Lighting
            worldVisuals.colorEffect = colorCorrectionEffect
            return colorCorrectionEffect
        end

        local function fn38()
            if not (worldVisuals.bloomEffect and worldVisuals.bloomEffect.Parent) then
                local bloomEffect = Instance.new("BloomEffect")
                bloomEffect.Name = "FoxnameWorldBloom_" .. ctx.sessionId
                bloomEffect.Parent = Lighting
                worldVisuals.bloomEffect = bloomEffect
            end

            if not (worldVisuals.sunRaysEffect and worldVisuals.sunRaysEffect.Parent) then
                local sunRaysEffect = Instance.new("SunRaysEffect")
                sunRaysEffect.Name = "FoxnameWorldSunRays_" .. ctx.sessionId
                sunRaysEffect.Parent = Lighting
                worldVisuals.sunRaysEffect = sunRaysEffect
            end

            if not (worldVisuals.depthEffect and worldVisuals.depthEffect.Parent) then
                local depthOfFieldEffect = Instance.new("DepthOfFieldEffect")
                depthOfFieldEffect.Name = "FoxnameWorldDepth_" .. ctx.sessionId
                depthOfFieldEffect.Parent = Lighting
                worldVisuals.depthEffect = depthOfFieldEffect
            end

            return worldVisuals.bloomEffect, worldVisuals.sunRaysEffect, worldVisuals.depthEffect
        end

        local tbl7 = {
            ["Purple Nebula"] = {
                Bk = "159454299",
                Dn = "159454296",
                Ft = "159454293",
                Lf = "159454286",
                Rt = "159454300",
                Up = "159454288",
            },
            ["Dreamy Sunset"] = {
                Bk = "1417494030",
                Dn = "1417494146",
                Ft = "1417494253",
                Lf = "1417494402",
                Rt = "1417494499",
                Up = "1417494643",
            },
            Redshift = {
                Bk = "401664839",
                Dn = "401664862",
                Ft = "401664960",
                Lf = "401664881",
                Rt = "401664901",
                Up = "401664936",
            },
        }

        local fn39 = nil

        local function fn40()
            if worldVisuals.customSky then
                worldVisuals.customSky:Destroy()
                worldVisuals.customSky = nil
            end

            for _, hiddenSky in ipairs(worldVisuals.hiddenSkies) do
                if hiddenSky and hiddenSky.Parent == nil then
                    hiddenSky.Parent = Lighting
                end
            end

            table.clear(worldVisuals.hiddenSkies)
        end

        local function fn41(arg)
            local str = tostring(arg or "Default")
            worldVisuals.skybox = tbl7[str] and str or "Default"
            fn40()

            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Atmosphere") then
                    pcall(function()
                        child:Destroy()
                    end)
                end
            end

            if worldVisuals.skybox == "Default" then
                if worldVisuals.fogEnabled and fn39 then
                    task.defer(fn39)
                end

                return
            end

            for _, child in ipairs(Lighting:GetChildren()) do
                if child:IsA("Sky") then
                    table.insert(worldVisuals.hiddenSkies, child)
                    child.Parent = nil
                end
            end

            local v9 = tbl7[worldVisuals.skybox]
            if not v9 then
                return
            end
            local sky = Instance.new("Sky")
            sky.Name = "FoxnameWorldSky_" .. ctx.sessionId
            sky.SkyboxBk = "rbxassetid://" .. v9.Bk
            sky.SkyboxDn = "rbxassetid://" .. v9.Dn
            sky.SkyboxFt = "rbxassetid://" .. v9.Ft
            sky.SkyboxLf = "rbxassetid://" .. v9.Lf
            sky.SkyboxRt = "rbxassetid://" .. v9.Rt
            sky.SkyboxUp = "rbxassetid://" .. v9.Up
            sky.CelestialBodiesShown = true
            sky.SunAngularSize = 0
            sky.MoonAngularSize = 0
            sky.StarCount = 3000
            sky.Parent = Lighting
            worldVisuals.customSky = sky

            if worldVisuals.fogEnabled and fn39 then
                task.defer(fn39)
            end
        end

        local function fn42()
            if worldVisuals.fogConnection then
                worldVisuals.fogConnection:Disconnect()
                worldVisuals.fogConnection = nil
            end
        end

        local function fn43()
            if worldVisuals.snowConnection then
                worldVisuals.snowConnection:Disconnect()
                worldVisuals.snowConnection = nil
            end

            if worldVisuals.snowPart then
                worldVisuals.snowPart:Destroy()
                worldVisuals.snowPart = nil
                worldVisuals.snowEmitter = nil
            end
        end

        local function fn44(arg)
            worldVisuals.snowEnabled = arg and true or false
            fn43()
            if not worldVisuals.snowEnabled then
                return
            end
            local part = Instance.new("Part")
            part.Name = "FoxnameSnowEmitter_" .. ctx.sessionId
            part.Anchored = true
            part.CanCollide = false
            part.CanQuery = false
            part.CanTouch = false
            part.CastShadow = false
            part.Transparency = 1
            part.Size = Vector3.new(96, 1, 96)
            part.Parent = workspace
            local particleEmitter = Instance.new("ParticleEmitter")
            particleEmitter.Name = "Snowflakes"
            particleEmitter.Texture = "rbxassetid://8158344433"
            particleEmitter.Rate = worldVisuals.snowDensity
            particleEmitter.Lifetime = NumberRange.new(3.6, 5.2)
            particleEmitter.Speed = NumberRange.new(12, 19)
            particleEmitter.Acceleration = Vector3.new(1.8, -4.2, 0.9)
            particleEmitter.Drag = 0.65
            particleEmitter.Rotation = NumberRange.new(0, 360)
            particleEmitter.RotSpeed = NumberRange.new(-55, 55)
            local numberSequence = NumberSequence.new
            local tbl8 = {}
            local v9 = NumberSequenceKeypoint.new(0, 0.38)
            local v10 = NumberSequenceKeypoint.new(0.7, 0.27)
            local new = NumberSequenceKeypoint.new
            tbl8[1] = v9
            tbl8[2] = v10

            do
                local values = table.pack(new(1, 0.08))
                table.move(values, 1, values.n, 3, tbl8)
            end

            particleEmitter.Size = numberSequence(tbl8)
            local numberSequence2 = NumberSequence.new
            local tbl9 = {}
            local v11 = NumberSequenceKeypoint.new(0, 0.02)
            local v12 = NumberSequenceKeypoint.new(0.82, 0.1)
            local new2 = NumberSequenceKeypoint.new
            tbl9[1] = v11
            tbl9[2] = v12

            do
                local values = table.pack(new2(1, 1))
                table.move(values, 1, values.n, 3, tbl9)
            end

            particleEmitter.Transparency = numberSequence2(tbl9)
            particleEmitter.LightInfluence = 0.25
            particleEmitter.LightEmission = 0.58
            particleEmitter.EmissionDirection = Enum.NormalId.Bottom
            particleEmitter.SpreadAngle = Vector2.new(12, 12)

            pcall(function()
                particleEmitter.Shape = Enum.ParticleEmitterShape.Box
                particleEmitter.ShapeStyle = Enum.ParticleEmitterShapeStyle.Volume
                particleEmitter.ShapeInOut = Enum.ParticleEmitterShapeInOut.Outward
            end)

            particleEmitter.Parent = part
            worldVisuals.snowPart = part
            worldVisuals.snowEmitter = particleEmitter
            local n2 = 0

            worldVisuals.snowConnection = RunService.Heartbeat:Connect(function(deltaTime)
                n2 += deltaTime
                if n2 < 0.083333333333333329 then
                    return
                end
                n2 = 0
                local currentCamera2 = workspace.CurrentCamera
                if not currentCamera2 or not part.Parent then
                    return
                end
                local position = currentCamera2.CFrame.Position
                part.CFrame = CFrame.new(position.X, position.Y + 30, position.Z)
            end)
        end

        local fn45 = nil

        fn45 = function(arg)
            if typeof(arg) == "Color3" then
                return arg
            end

            if type(arg) == "string" then
                local match = arg:match("^%s*#?([%x][%x][%x][%x][%x][%x])%s*$")
                if not match then
                    return nil
                end
                local ok, result = pcall(Color3.fromHex, "#" .. match)
                return ok and result or nil
            end

            if type(arg) ~= "table" then
                return nil
            end
            local color = arg.Color or arg.color or arg.Value or arg.value

            if color ~= nil then
                local v9 = fn45(color)
                if v9 then
                    return v9
                end
            end

            local num = tonumber(arg.R or arg.r or arg[1])
            local num2 = tonumber(arg.G or arg.g or arg[2])
            local num3 = tonumber(arg.B or arg.b or arg[3])
            if not num or not num2 or not num3 then
                return nil
            end

            if num > 1 or num2 > 1 or num3 > 1 then
                local clamp = math.clamp
                return Color3.fromRGB(math.clamp(num, 0, 255), math.clamp(num2, 0, 255), clamp(num3, 0, 255))
            end
            local clamp = math.clamp
            return Color3.new(math.clamp(num, 0, 1), math.clamp(num2, 0, 1), clamp(num3, 0, 1))
        end

        fn39 = function()
            if worldVisuals.applyingFog then
                return
            end
            worldVisuals.applyingFog = true

            if not worldVisuals.fogEnabled then
                Lighting.FogColor = worldVisuals.original.FogColor
                Lighting.FogStart = worldVisuals.original.FogStart
                Lighting.FogEnd = worldVisuals.original.FogEnd
                worldVisuals.applyingFog = false
                return
            end

            local str = tostring(worldVisuals.fogDensity or "Medium")

            local tbl8 = {
                Low = { FogStart = 60, FogEnd = 500 },
                Medium = { FogStart = 25, FogEnd = 300 },
                High = { FogStart = 5, FogEnd = 150 },
            }

            local medium = tbl8[str] or tbl8.Medium
            Lighting.FogColor = worldVisuals.fogColor
            Lighting.FogStart = medium.FogStart
            Lighting.FogEnd = medium.FogEnd
            worldVisuals.applyingFog = false
        end

        local function fn46(arg)
            fn42()
            worldVisuals.fogEnabled = arg and true or false
            fn39()

            if worldVisuals.fogEnabled then
                worldVisuals.fogConnection = Lighting:GetPropertyChangedSignal("FogEnd"):Connect(function()
                    if worldVisuals.fogEnabled and not worldVisuals.applyingFog then
                        task.defer(fn39)
                    end
                end)
            end
        end

        local function fn47(arg)
            worldVisuals.preset = tostring(arg or "Default")
            local v9 = createColorCorrectionEffect()
            local v10, v11, v12 = fn38()
            v9.Enabled = worldVisuals.preset ~= "Default"
            v9.Brightness = 0
            v9.Contrast = 0
            v9.Saturation = 0
            v9.TintColor = Color3.new(1, 1, 1)
            v10.Enabled = false
            v10.Intensity = 0
            v10.Size = 18
            v10.Threshold = 1.2
            v11.Enabled = false
            v11.Intensity = 0
            v11.Spread = 0.8
            v12.Enabled = false
            v12.FarIntensity = 0
            v12.FocusDistance = 55
            v12.InFocusRadius = 40
            v12.NearIntensity = 0
            Lighting.Ambient = worldVisuals.original.Ambient
            Lighting.OutdoorAmbient = worldVisuals.original.OutdoorAmbient
            Lighting.Brightness = worldVisuals.original.Brightness
            Lighting.ExposureCompensation = worldVisuals.original.ExposureCompensation
            Lighting.EnvironmentDiffuseScale = worldVisuals.original.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = worldVisuals.original.EnvironmentSpecularScale
            Lighting.GlobalShadows = worldVisuals.original.GlobalShadows
            Lighting.ShadowSoftness = worldVisuals.original.ShadowSoftness

            if worldVisuals.preset == "RTX Reflection & Shaders" then
                v9.Contrast = 0.12
                v9.Saturation = 0.1
                v9.TintColor = Color3.fromRGB(255, 255, 255)
                Lighting.EnvironmentDiffuseScale = 1
                Lighting.EnvironmentSpecularScale = 1
                Lighting.GlobalShadows = true
                Lighting.ShadowSoftness = 0.12
                Lighting.ExposureCompensation = 0.1
                v10.Enabled = true
                v10.Intensity = 0.18
                v10.Size = 28
                v10.Threshold = 1.05
                v11.Enabled = true
                v11.Intensity = 0.045
                v11.Spread = 0.8
                v12.Enabled = true
                v12.FarIntensity = 0.02
                v12.FocusDistance = 55
                v12.InFocusRadius = 42
                v12.NearIntensity = 0.02

                if atmosphere then
                    atmosphere.Density = 0.3
                    atmosphere.Offset = 0.25
                    atmosphere.Haze = 0.15
                    atmosphere.Color = Color3.fromRGB(199, 218, 255)
                    atmosphere.Decay = Color3.fromRGB(106, 122, 160)
                end
            elseif worldVisuals.preset == "Realistic Shader" then
                v9.Contrast = 0.09
                v9.Saturation = 0.06
                v9.TintColor = Color3.fromRGB(248, 251, 255)
                Lighting.EnvironmentDiffuseScale = 1
                Lighting.EnvironmentSpecularScale = 1
                Lighting.GlobalShadows = true
                Lighting.ShadowSoftness = 0.18
                v10.Enabled = true
                v10.Intensity = 0.12
                v10.Size = 24
                v10.Threshold = 1.15
                v11.Enabled = true
                v11.Intensity = 0.035
                v11.Spread = 0.76
                v12.Enabled = true
                v12.FarIntensity = 0.018
                v12.FocusDistance = 60
                v12.InFocusRadius = 46
                v12.NearIntensity = 0.025

                if atmosphere then
                    atmosphere.Density = 0.25
                    atmosphere.Offset = 0.1
                    atmosphere.Haze = 0.1
                end
            elseif worldVisuals.preset == "Deep Shader" then
                v9.Contrast = 0.145
                v9.Saturation = 0.04
                v9.TintColor = Color3.fromRGB(241, 247, 255)
                Lighting.EnvironmentDiffuseScale = 0.95
                Lighting.EnvironmentSpecularScale = 1
                Lighting.GlobalShadows = true
                Lighting.ShadowSoftness = 0.1
                v10.Enabled = true
                v10.Intensity = 0.1
                v10.Size = 22
                v10.Threshold = 1.22
                v12.Enabled = true
                v12.FarIntensity = 0.025
                v12.FocusDistance = 52
                v12.InFocusRadius = 38
                v12.NearIntensity = 0.035

                if atmosphere then
                    atmosphere.Density = 0.35
                    atmosphere.Offset = 0.15
                    atmosphere.Haze = 0.2
                end
            elseif worldVisuals.preset == "Cinematic" then
                v9.Contrast = 0.16
                v9.Saturation = -0.03
                v9.TintColor = Color3.fromRGB(235, 242, 255)
                Lighting.EnvironmentDiffuseScale = 0.9
                Lighting.EnvironmentSpecularScale = 0.98
                Lighting.GlobalShadows = true
                Lighting.ShadowSoftness = 0.14
                v10.Enabled = true
                v10.Intensity = 0.13
                v10.Size = 26
                v10.Threshold = 1.16
                v11.Enabled = true
                v11.Intensity = 0.028
                v11.Spread = 0.7
                v12.Enabled = true
                v12.FarIntensity = 0.04
                v12.FocusDistance = 48
                v12.InFocusRadius = 34
                v12.NearIntensity = 0.055

                if atmosphere then
                    atmosphere.Density = 0.4
                    atmosphere.Offset = 0.3
                    atmosphere.Haze = 0.25
                end
            elseif worldVisuals.preset == "Soft Shader" then
                v9.Contrast = 0.055
                v9.Saturation = 0.03
                v9.TintColor = Color3.fromRGB(255, 248, 243)
                Lighting.EnvironmentDiffuseScale = 0.95
                Lighting.EnvironmentSpecularScale = 0.95
                Lighting.GlobalShadows = true
                Lighting.ShadowSoftness = 0.28
                v10.Enabled = true
                v10.Intensity = 0.09
                v10.Size = 20
                v10.Threshold = 1.28
                v12.Enabled = true
                v12.FarIntensity = 0.012
                v12.FocusDistance = 64
                v12.InFocusRadius = 52
                v12.NearIntensity = 0.018
            else
                worldVisuals.preset = "Default"
                v9.Enabled = false
            end
        end

        budgetYield()

        ctx.Tabs.ESP:Section({ Title = "Shaders & Lighting", TextXAlignment = "Center", TextSize = 17, Opened = true })

        ctx.Tabs.ESP:Dropdown({
            Title = "Shader Preset",
            Flag = "Visuals_WorldPreset",
            Values = {
                "Default",
                "RTX Reflection & Shaders",
                "Realistic Shader",
                "Deep Shader",
                "Cinematic",
                "Soft Shader",
            },
            Value = "Default",
            Callback = fn47,
        })

        ctx.Tabs.ESP:Slider({
            Title = "Reflection Specular Scale",
            Flag = "Visuals_ReflectionScale",
            Value = { Min = 0, Max = 1, Default = 1 },
            Step = 0.05,
            Callback = function(arg)
                Lighting.EnvironmentSpecularScale = math.clamp(tonumber(arg) or 1, 0, 1)
                Lighting.EnvironmentDiffuseScale = math.clamp(tonumber(arg) or 1, 0, 1)
            end,
        })

        budgetYield()

        ctx.Tabs.ESP:Section({ Title = "Skybox / Weather", TextXAlignment = "Center", TextSize = 17, Opened = true })

        ctx.Tabs.ESP:Dropdown({
            Title = "Skybox",
            Flag = "Visuals_Skybox",
            Values = { "Default", "Purple Nebula", "Dreamy Sunset", "Redshift" },
            Value = "Default",
            Callback = fn41,
        })

        ctx.Tabs.ESP:Toggle({ Title = "Snowflakes", Flag = "Visuals_Snowflakes", Default = false, Callback = fn44 })

        ctx.Tabs.ESP:Dropdown({
            Title = "Snow Density",
            Flag = "Visuals_SnowDensityLevel",
            Values = { "Low", "Medium", "High" },
            Value = "Medium",
            Callback = function(arg)
                local tbl8 = { Low = 300, Medium = 600, High = 1000 }
                worldVisuals.snowDensity = tbl8[tostring(arg)] or tbl8.Medium

                if worldVisuals.snowEmitter then
                    worldVisuals.snowEmitter.Rate = worldVisuals.snowDensity
                end
            end,
        })

        ctx.Tabs.ESP:Toggle({ Title = "Fog", Flag = "Visuals_Fog", Default = false, Callback = fn46 })

        worldVisuals.fogColorControl = ctx.Tabs.ESP:Colorpicker({
            Title = "Fog Color",
            Flag = "Visuals_FogColor",
            Default = worldVisuals.fogColor,
            Callback = function(arg)
                local v9 = fn45(arg)

                if v9 then
                    worldVisuals.fogColor = v9

                    if worldVisuals.fogEnabled then
                        fn39()
                    end
                end
            end,
        })

        Hub.SyncConfigColorValues = function()
            local fogColorControl = worldVisuals.fogColorControl
            fogColorControl = fogColorControl and fn45(fogColorControl.Default)

            if fogColorControl then
                worldVisuals.fogColor = fogColorControl
                fn39()
            end
        end

        ctx.Tabs.ESP:Dropdown({
            Title = "Fog Density",
            Flag = "Visuals_FogDensityLevel",
            Values = { "Low", "Medium", "High" },
            Value = "Medium",
            Callback = function(arg)
                local str = tostring(arg or "Medium")
                worldVisuals.fogDensity = (str == "Low" or str == "High") and str or "Medium"

                if worldVisuals.fogEnabled then
                    fn39()
                end
            end,
        })

        Hub.CleanupWorldVisuals = function()
            fn43()
            fn42()
            fn40()

            if worldVisuals.colorEffect then
                worldVisuals.colorEffect:Destroy()
            end

            if worldVisuals.bloomEffect then
                worldVisuals.bloomEffect:Destroy()
            end

            if worldVisuals.sunRaysEffect then
                worldVisuals.sunRaysEffect:Destroy()
            end

            if worldVisuals.depthEffect then
                worldVisuals.depthEffect:Destroy()
            end

            Lighting.Ambient = worldVisuals.original.Ambient
            Lighting.OutdoorAmbient = worldVisuals.original.OutdoorAmbient
            Lighting.Brightness = worldVisuals.original.Brightness
            Lighting.ExposureCompensation = worldVisuals.original.ExposureCompensation
            Lighting.EnvironmentDiffuseScale = worldVisuals.original.EnvironmentDiffuseScale
            Lighting.EnvironmentSpecularScale = worldVisuals.original.EnvironmentSpecularScale
            Lighting.GlobalShadows = worldVisuals.original.GlobalShadows
            Lighting.ShadowSoftness = worldVisuals.original.ShadowSoftness
            Lighting.FogColor = worldVisuals.original.FogColor
            Lighting.FogStart = worldVisuals.original.FogStart
            Lighting.FogEnd = worldVisuals.original.FogEnd
        end
    end
end
