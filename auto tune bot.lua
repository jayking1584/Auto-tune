-- AUTO TUNE BOT FOR 6500 STUD RACES
-- Button-only, no keyboard keys
-- Finds optimal 1-8 gear ratios + final drive (0.10 to 10)
-- ================================================

local AutoTuneBot = {
    Version = "4.0 - Button Only",
    TargetDistance = 6500,
    TargetTime = 16.5,
    IsTuning = false,
    TuneIteration = 0,
    BestTime = 999,
    BestGears = {},
    BestFinalDrive = 3.5,
    CurrentRaceTime = 0,
    ButtonPressed = false,
    TuningComplete = false
}

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

-- Player
local LocalPlayer = Players.LocalPlayer

-- ================================================
-- 1. BUTTON-ONLY INTERFACE
-- ================================================
AutoTuneBot.ButtonInterface = {
    ControlPanel = nil,
    VirtualButtons = {},
    
    createButtonPanel = function(self)
        -- Create button-only interface (no keyboard keys)
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "AutoTuneBotButtons"
        screenGui.Parent = game:GetService("CoreGui")
        
        -- Main control panel
        local mainFrame = Instance.new("Frame")
        mainFrame.Size = UDim2.new(0, 400, 0, 500)
        mainFrame.Position = UDim2.new(0.5, -200, 0.5, -250)
        mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        mainFrame.BorderSizePixel = 2
        mainFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
        mainFrame.Parent = screenGui
        
        -- Title
        local title = Instance.new("TextLabel")
        title.Text = "AUTO TUNE BOT v" .. AutoTuneBot.Version
        title.Size = UDim2.new(1, 0, 0, 40)
        title.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
        title.TextColor3 = Color3.white
        title.Font = Enum.Font.SourceSansBold
        title.Parent = mainFrame
        
        -- Close button (X)
        local closeButton = Instance.new("TextButton")
        closeButton.Text = "X"
        closeButton.Size = UDim2.new(0, 30, 0, 30)
        closeButton.Position = UDim2.new(1, -30, 0, 0)
        closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        closeButton.TextColor3 = Color3.white
        closeButton.Parent = mainFrame
        closeButton.MouseButton1Click:Connect(function()
            screenGui:Destroy()
        end)
        
        -- Status display
        local statusFrame = Instance.new("Frame")
        statusFrame.Size = UDim2.new(0.9, 0, 0, 100)
        statusFrame.Position = UDim2.new(0.05, 0, 0.1, 0)
        statusFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        statusFrame.Parent = mainFrame
        
        local statusLabel = Instance.new("TextLabel")
        statusLabel.Name = "StatusLabel"
        statusLabel.Text = "Status: Ready to Tune"
        statusLabel.Size = UDim2.new(1, -10, 0.5, -5)
        statusLabel.Position = UDim2.new(0, 5, 0, 5)
        statusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        statusLabel.BackgroundTransparency = 1
        statusLabel.TextWrapped = true
        statusLabel.Parent = statusFrame
        
        local timeLabel = Instance.new("TextLabel")
        timeLabel.Name = "TimeLabel"
        timeLabel.Text = "Best Time: Not Set"
        timeLabel.Size = UDim2.new(1, -10, 0.5, -5)
        timeLabel.Position = UDim2.new(0, 5, 0.5, 5)
        timeLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
        timeLabel.BackgroundTransparency = 1
        timeLabel.Parent = statusFrame
        
        -- Control buttons grid
        local buttonGrid = Instance.new("Frame")
        buttonGrid.Size = UDim2.new(0.9, 0, 0, 300)
        buttonGrid.Position = UDim2.new(0.05, 0, 0.3, 0)
        buttonGrid.BackgroundTransparency = 1
        buttonGrid.Parent = mainFrame
        
        -- Create button grid (4x3)
        local buttons = {
            {Name = "START AUTO TUNE", Position = UDim2.new(0, 0, 0, 0), 
             Size = UDim2.new(0.48, 0, 0, 60), Color = Color3.fromRGB(0, 180, 0)},
            
            {Name = "STOP TUNING", Position = UDim2.new(0.52, 0, 0, 0),
             Size = UDim2.new(0.48, 0, 0, 60), Color = Color3.fromRGB(180, 0, 0)},
            
            {Name = "SCAN GEARS", Position = UDim2.new(0, 0, 0, 70),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(0, 120, 200)},
            
            {Name = "TEST CURRENT", Position = UDim2.new(0.52, 0, 0, 70),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(200, 100, 0)},
            
            {Name = "APPLY BEST", Position = UDim2.new(0, 0, 0, 130),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(180, 0, 180)},
            
            {Name = "RESET TO DEFAULT", Position = UDim2.new(0.52, 0, 0, 130),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(100, 100, 200)},
            
            {Name = "SHOW TRACK", Position = UDim2.new(0, 0, 0, 190),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(100, 150, 100)},
            
            {Name = "HIDE TRACK", Position = UDim2.new(0.52, 0, 0, 190),
             Size = UDim2.new(0.48, 0, 0, 50), Color = Color3.fromRGB(150, 100, 100)},
            
            {Name = "TUNING LOG", Position = UDim2.new(0, 0, 0, 250),
             Size = UDim2.new(1, 0, 0, 40), Color = Color3.fromRGB(80, 80, 120)}
        }
        
        for _, btnInfo in pairs(buttons) do
            local button = Instance.new("TextButton")
            button.Text = btnInfo.Name
            button.Size = btnInfo.Size
            button.Position = btnInfo.Position
            button.BackgroundColor3 = btnInfo.Color
            button.TextColor3 = Color3.white
            button.Font = Enum.Font.SourceSans
            button.TextSize = 12
            button.Parent = buttonGrid
            
            -- Connect button actions
            self:connectButtonAction(button, btnInfo.Name)
        end
        
        -- Progress bar for tuning
        local progressFrame = Instance.new("Frame")
        progressFrame.Size = UDim2.new(0.9, 0, 0, 20)
        progressFrame.Position = UDim2.new(0.05, 0, 0.9, 0)
        progressFrame.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        progressFrame.Parent = mainFrame
        
        local progressBar = Instance.new("Frame")
        progressBar.Name = "ProgressBar"
        progressBar.Size = UDim2.new(0, 0, 1, 0)
        progressBar.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
        progressBar.BorderSizePixel = 0
        progressBar.Parent = progressFrame
        
        local progressText = Instance.new("TextLabel")
        progressText.Name = "ProgressText"
        progressText.Text = "0/100"
        progressText.Size = UDim2.new(1, 0, 1, 0)
        progressText.BackgroundTransparency = 1
        progressText.TextColor3 = Color3.white
        progressText.Parent = progressFrame
        
        -- Make draggable
        self:makeDraggable(mainFrame)
        
        -- Store references
        self.ControlPanel = screenGui
        self.StatusLabel = statusLabel
        self.TimeLabel = timeLabel
        self.ProgressBar = progressBar
        self.ProgressText = progressText
        
        return screenGui
    end,
    
    connectButtonAction = function(self, button, actionName)
        if actionName == "START AUTO TUNE" then
            button.MouseButton1Click:Connect(function()
                if not AutoTuneBot.IsTuning then
                    self.StatusLabel.Text = "Status: Starting Auto Tune..."
                    self.StatusLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
                    
                    spawn(function()
                        AutoTuneBot:startAutoTune()
                    end)
                else
                    self.StatusLabel.Text = "Status: Already tuning!"
                end
            end)
            
        elseif actionName == "STOP TUNING" then
            button.MouseButton1Click:Connect(function()
                AutoTuneBot.IsTuning = false
                self.StatusLabel.Text = "Status: Tuning Stopped"
                self.StatusLabel.TextColor3 = Color3.fromRGB(255, 100, 100)
            end)
            
        elseif actionName == "SCAN GEARS" then
            button.MouseButton1Click:Connect(function()
                self.StatusLabel.Text = "Status: Scanning for gears..."
                spawn(function()
                    AutoTuneBot.GearFinder:findAllGears()
                    self.StatusLabel.Text = "Status: Gear scan complete"
                end)
            end)
            
        elseif actionName == "TEST CURRENT" then
            button.MouseButton1Click:Connect(function()
                self.StatusLabel.Text = "Status: Testing current setup..."
                spawn(function()
                    local time = AutoTuneBot.RaceTester:run6500Test()
                    if time then
                        self.StatusLabel.Text = string.format("Status: Test complete - %.3f seconds", time)
                    end
                end)
            end)
            
        elseif actionName == "APPLY BEST" then
            button.MouseButton1Click:Connect(function()
                if next(AutoTuneBot.BestGears) then
                    self.StatusLabel.Text = "Status: Applying best tune..."
                    AutoTuneBot.GearTuner:applyGearSetup(AutoTuneBot.BestGears, AutoTuneBot.BestFinalDrive)
                    self.StatusLabel.Text = "Status: Best tune applied!"
                else
                    self.StatusLabel.Text = "Status: No best tune found yet"
                end
            end)
            
        elseif actionName == "RESET TO DEFAULT" then
            button.MouseButton1Click:Connect(function()
                self.StatusLabel.Text = "Status: Resetting to default..."
                AutoTuneBot.GearTuner:resetToDefaults()
                self.StatusLabel.Text = "Status: Default settings restored"
            end)
            
        elseif actionName == "SHOW TRACK" then
            button.MouseButton1Click:Connect(function()
                AutoTuneBot.RaceTester:create6500Track()
                self.StatusLabel.Text = "Status: 6500 stud track shown"
            end)
            
        elseif actionName == "HIDE TRACK" then
            button.MouseButton1Click:Connect(function()
                AutoTuneBot.RaceTester:clearTrack()
                self.StatusLabel.Text = "Status: Track hidden"
            end)
            
        elseif actionName == "TUNING LOG" then
            button.MouseButton1Click:Connect(function()
                self:showTuningLog()
            end)
        end
    end,
    
    makeDraggable = function(self, frame)
        local dragging = false
        local dragStart, startPos
        
        frame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = frame.Position
                
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        
        frame.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then
                dragInput = input
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and input == dragInput then
                local delta = input.Position - dragStart
                frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                          startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            end
        end)
    end,
    
    updateProgress = function(self, current, total)
        if self.ProgressBar and self.ProgressText then
            local percent = current / total
            self.ProgressBar.Size = UDim2.new(percent, 0, 1, 0)
            self.ProgressText.Text = string.format("%d/%d", current, total)
            
            if percent < 0.33 then
                self.ProgressBar.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
            elseif percent < 0.66 then
                self.ProgressBar.BackgroundColor3 = Color3.fromRGB(200, 200, 50)
            else
                self.ProgressBar.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
            end
        end
    end,
    
    showTuningLog = function(self)
        -- Create log window
        local logGui = Instance.new("ScreenGui")
        logGui.Name = "TuningLog"
        logGui.Parent = game:GetService("CoreGui")
        
        local logFrame = Instance.new("Frame")
        logFrame.Size = UDim2.new(0, 600, 0, 400)
        logFrame.Position = UDim2.new(0.5, -300, 0.5, -200)
        logFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
        logFrame.BorderSizePixel = 2
        logFrame.BorderColor3 = Color3.fromRGB(0, 150, 255)
        logFrame.Parent = logGui
        
        -- Title
        local title = Instance.new("TextLabel")
        title.Text = "TUNING LOG - Best Times Found"
        title.Size = UDim2.new(1, 0, 0, 40)
        title.BackgroundColor3 = Color3.fromRGB(0, 80, 160)
        title.TextColor3 = Color3.white
        title.Font = Enum.Font.SourceSansBold
        title.Parent = logFrame
        
        -- Close button
        local closeButton = Instance.new("TextButton")
        closeButton.Text = "X"
        closeButton.Size = UDim2.new(0, 30, 0, 30)
        closeButton.Position = UDim2.new(1, -30, 0, 0)
        closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        closeButton.TextColor3 = Color3.white
        closeButton.Parent = logFrame
        closeButton.MouseButton1Click:Connect(function()
            logGui:Destroy()
        end)
        
        -- Log content
        local scrollFrame = Instance.new("ScrollingFrame")
        scrollFrame.Size = UDim2.new(0.95, 0, 0.85, 0)
        scrollFrame.Position = UDim2.new(0.025, 0, 0.1, 0)
        scrollFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        scrollFrame.BorderSizePixel = 0
        scrollFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
        scrollFrame.Parent = logFrame
        
        -- Add log entries
        local yOffset = 5
        local entryHeight = 60
        
        -- Best tune entry
        local bestEntry = Instance.new("Frame")
        bestEntry.Size = UDim2.new(0.98, 0, 0, entryHeight)
        bestEntry.Position = UDim2.new(0.01, 0, 0, yOffset)
        bestEntry.BackgroundColor3 = Color3.fromRGB(50, 100, 50)
        bestEntry.BorderSizePixel = 1
        bestEntry.BorderColor3 = Color3.fromRGB(0, 255, 0)
        bestEntry.Parent = scrollFrame
        
        local bestLabel = Instance.new("TextLabel")
        bestLabel.Text = "BEST TUNE FOUND: " .. string.format("%.3f seconds", AutoTuneBot.BestTime)
        bestLabel.Size = UDim2.new(1, -10, 0.5, -5)
        bestLabel.Position = UDim2.new(0, 5, 0, 5)
        bestLabel.TextColor3 = Color3.fromRGB(255, 255, 100)
        bestLabel.BackgroundTransparency = 1
        bestLabel.Font = Enum.Font.SourceSansBold
        bestLabel.Parent = bestEntry
        
        local fdLabel = Instance.new("TextLabel")
        fdLabel.Text = "Final Drive: " .. string.format("%.3f", AutoTuneBot.BestFinalDrive)
        fdLabel.Size = UDim2.new(0.5, -5, 0.5, -5)
        fdLabel.Position = UDim2.new(0, 5, 0.5, 5)
        fdLabel.TextColor3 = Color3.white
        fdLabel.BackgroundTransparency = 1
        fdLabel.Parent = bestEntry
        
        -- Make draggable
        self:makeDraggable(logFrame)
    end
}

-- ================================================
-- 2. GEAR FINDER (Auto-detects 1-8 gears + final drive)
-- ================================================
AutoTuneBot.GearFinder = {
    FoundGears = {},
    GearObjects = {},
    FinalDriveObject = nil,
    
    findAllGears = function(self)
        self.FoundGears = {}
        self.GearObjects = {}
        
        print("[GearFinder] Scanning for 1-8 gears and final drive...")
        
        -- First find the car
        local car = self:findPlayerCar()
        if not car then
            warn("[GearFinder] No car found!")
            return false
        end
        
        -- Deep scan for gear values (1-8)
        for i = 1, 8 do
            local gearFound = self:findGearNumber(car, i)
            if gearFound then
                table.insert(self.FoundGears, {
                    Number = i,
                    Object = gearFound.Object,
                    Value = gearFound.Value,
                    Type = gearFound.Type
                })
                self.GearObjects[i] = gearFound.Object
                
                print(string.format("[GearFinder] Found Gear %d: %.3f", i, gearFound.Value))
            end
        end
        
        -- Find final drive
        self.FinalDriveObject = self:findFinalDrive(car)
        if self.FinalDriveObject then
            print(string.format("[GearFinder] Found Final Drive: %.3f", self.FinalDriveObject.Value))
        else
            print("[GearFinder] Final drive not found, using default object")
            self.FinalDriveObject = self:createDefaultFinalDrive()
        end
        
        -- Report findings
        print(string.format("\n[GearFinder] Found %d out of 8 gears", #self.FoundGears))
        
        if #self.FoundGears >= 6 then
            return true
        else
            warn("[GearFinder] Not enough gears found!")
            return false
        end
    end,
    
    findPlayerCar = function(self)
        local character = LocalPlayer.Character
        if not character then return nil end
        
        -- Look for vehicle seat
        for _, seat in pairs(Workspace:GetDescendants()) do
            if seat:IsA("VehicleSeat") then
                local distance = (seat.Position - character.PrimaryPart.Position).Magnitude
                if distance < 30 then
                    return seat.Parent
                end
            end
        end
        
        return nil
    end,
    
    findGearNumber = function(self, car, gearNum)
        -- Look for gear values in different formats
        
        -- Method 1: Direct NumberValue
        local gearNames = {
            "Gear" .. gearNum,
            "Gear_" .. gearNum,
            "Gear " .. gearNum,
            "gear" .. gearNum,
            "Ratio" .. gearNum,
            "GearRatio" .. gearNum
        }
        
        for _, gearName in pairs(gearNames) do
            local obj = car:FindFirstChild(gearName, true)
            if obj and (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
                return {
                    Object = obj,
                    Value = obj.Value,
                    Type = "NumberValue"
                }
            end
        end
        
        -- Method 2: In attributes
        for _, part in pairs(car:GetDescendants()) do
            local attrs = {}
            pcall(function() attrs = part:GetAttributes() end)
            
            for attrName, attrValue in pairs(attrs) do
                if typeof(attrValue) == "number" then
                    for _, gearName in pairs(gearNames) do
                        if string.find(attrName:lower(), gearName:lower()) then
                            return {
                                Object = part,
                                Value = attrValue,
                                Type = "Attribute",
                                AttributeName = attrName
                            }
                        end
                    end
                end
            end
        end
        
        -- Method 3: In ModuleScripts
        for _, module in pairs(car:GetDescendants()) do
            if module:IsA("ModuleScript") then
                local success, moduleTable = pcall(require, module)
                if success and typeof(moduleTable) == "table" then
                    for key, value in pairs(moduleTable) do
                        if typeof(value) == "number" then
                            for _, gearName in pairs(gearNames) do
                                if string.find(tostring(key):lower(), gearName:lower()) then
                                    return {
                                        Object = module,
                                        Value = value,
                                        Type = "Module",
                                        KeyName = key
                                    }
                                end
                            end
                        end
                    end
                end
            end
        end
        
        -- If not found, create a placeholder with default value
        return self:createDefaultGear(gearNum)
    end,
    
    createDefaultGear = function(self, gearNum)
        -- Default gear ratios if not found
        local defaultRatios = {4.0, 3.0, 2.3, 1.8, 1.4, 1.1, 0.9, 0.7}
        local defaultValue = defaultRatios[gearNum] or 1.0
        
        -- Create a NumberValue to control this gear
        local gearValue = Instance.new("NumberValue")
        gearValue.Name = "AutoTune_Gear" .. gearNum
        gearValue.Value = defaultValue
        
        print(string.format("[GearFinder] Created default Gear %d: %.3f", gearNum, defaultValue))
        
        return {
            Object = gearValue,
            Value = defaultValue,
            Type = "Created"
        }
    end,
    
    findFinalDrive = function(self, car)
        -- Look for final drive
        local finalNames = {"FinalDrive", "Final", "FD", "final", "FinalRatio"}
        
        for _, name in pairs(finalNames) do
            local obj = car:FindFirstChild(name, true)
            if obj and (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
                return obj
            end
        end
        
        -- Check attributes
        for _, part in pairs(car:GetDescendants()) do
            local attrs = {}
            pcall(function() attrs = part:GetAttributes() end)
            
            for attrName, attrValue in pairs(attrs) do
                if typeof(attrValue) == "number" then
                    for _, finalName in pairs(finalNames) do
                        if string.find(attrName:lower(), finalName:lower()) then
                            -- Create a proxy NumberValue
                            local proxy = Instance.new("NumberValue")
                            proxy.Name = "AutoTune_FinalDrive"
                            proxy.Value = attrValue
                            
                            -- Store reference to update attribute
                            proxy:GetPropertyChangedSignal("Value"):Connect(function()
                                part:SetAttribute(attrName, proxy.Value)
                            end)
                            
                            return proxy
                        end
                    end
                end
            end
        end
        
        return nil
    end,
    
    createDefaultFinalDrive = function(self)
        -- Create default final drive object
        local fd = Instance.new("NumberValue")
        fd.Name = "AutoTune_FinalDrive"
        fd.Value = 3.5
        
        print("[GearFinder] Created default Final Drive: 3.5")
        
        return fd
    end,
    
    getCurrentGearValues = function(self)
        local gears = {}
        for i = 1, 8 do
            if self.GearObjects[i] then
                gears[i] = self.GearObjects[i].Value
            else
                gears[i] = 1.0 -- Default if not found
            end
        end
        return gears
    end,
    
    getCurrentFinalDrive = function(self)
        if self.FinalDriveObject then
            return self.FinalDriveObject.Value
        end
        return 3.5
    end
}

-- ================================================
-- 3. GEAR TUNER (Adjusts gears 0.10 to 10)
-- ================================================
AutoTuneBot.GearTuner = {
    MinRatio = 0.10,
    MaxRatio = 10.0,
    
    applyGearSetup = function(self, gears, finalDrive)
        -- Apply gear ratios (1-8) and final drive
        
        -- Apply final drive
        if AutoTuneBot.GearFinder.FinalDriveObject then
            local clampedFD = math.clamp(finalDrive, self.MinRatio, self.MaxRatio)
            AutoTuneBot.GearFinder.FinalDriveObject.Value = clampedFD
            print(string.format("[GearTuner] Set Final Drive: %.3f", clampedFD))
        end
        
        -- Apply gear ratios
        for gearNum, ratio in pairs(gears) do
            if gearNum >= 1 and gearNum <= 8 then
                local clampedRatio = math.clamp(ratio, self.MinRatio, self.MaxRatio)
                
                if AutoTuneBot.GearFinder.GearObjects[gearNum] then
                    AutoTuneBot.GearFinder.GearObjects[gearNum].Value = clampedRatio
                    
                    if gearNum <= 3 then -- Only log first 3 to avoid spam
                        print(string.format("[GearTuner] Set Gear %d: %.3f", gearNum, clampedRatio))
                    end
                end
            end
        end
        
        return true
    end,
    
    generateRandomGears = function(self)
        -- Generate random gear ratios that get progressively lower
        local gears = {}
        
        -- Start with random first gear (2.0 to 5.0)
        gears[1] = 2.0 + math.random() * 3.0
        
        -- Generate remaining gears with decreasing ratios
        for i = 2, 8 do
            -- Each gear is 65-85% of previous gear
            local reduction = 0.65 + math.random() * 0.20
            gears[i] = math.max(self.MinRatio, gears[i-1] * reduction)
        end
        
        return gears
    end,
    
    mutateGears = function(self, baseGears, mutationStrength)
        -- Create mutated version of base gears
        local mutated = {}
        
        for i = 1, 8 do
            if baseGears[i] then
                -- Random mutation (-mutationStrength to +mutationStrength)
                local mutation = (math.random() * 2 - 1) * mutationStrength
                mutated[i] = math.clamp(
                    baseGears[i] * (1 + mutation),
                    self.MinRatio,
                    self.MaxRatio
                )
            else
                mutated[i] = 1.0
            end
        end
        
        -- Ensure gears are in descending order
        mutated = self:enforceGearOrder(mutated)
        
        return mutated
    end,
    
    enforceGearOrder = function(self, gears)
        -- Ensure gears are in descending order (1st highest, 8th lowest)
        local ordered = table.clone(gears)
        
        for i = 2, 8 do
            if ordered[i] > ordered[i-1] then
                -- This gear is higher than previous, adjust it
                ordered[i] = ordered[i-1] * 0.9
            end
        end
        
        return ordered
    end,
    
    generateRandomFinalDrive = function(self)
        -- Random final drive between 2.0 and 5.0
        return 2.0 + math.random() * 3.0
    end,
    
    mutateFinalDrive = function(self, baseFD, mutationStrength)
        local mutation = (math.random() * 2 - 1) * mutationStrength
        return math.clamp(
            baseFD * (1 + mutation),
            self.MinRatio,
            self.MaxRatio
        )
    end,
    
    resetToDefaults = function(self)
        -- Reset to reasonable default values
        local defaultGears = {4.0, 3.0, 2.3, 1.8, 1.4, 1.1, 0.9, 0.7}
        local defaultFD = 3.5
        
        self:applyGearSetup(defaultGears, defaultFD)
        
        print("[GearTuner] Reset to default gear ratios")
    end
}

-- ================================================
-- 4. RACE TESTER (6500 stud test with button control)
-- ================================================
AutoTuneBot.RaceTester = {
    IsTesting = false,
    StartPos = nil,
    StartTime = 0,
    MaxTestTime = 30,
    TrackParts = {},
    
    run6500Test = function(self)
        -- Run a single 6500 stud test race
        if self.IsTesting then
            warn("[RaceTester] Already testing!")
            return nil
        end
        
        print("\n[RaceTester] Starting 6500 stud test...")
        
        -- Enter vehicle
        local vehicle = self:enterVehicle()
        if not vehicle then
            warn("[RaceTester] Could not enter vehicle!")
            return nil
        end
        
        -- Setup track
        self:create6500Track()
        
        -- Start test
        self.IsTesting = true
        self.StartTime = tick()
        self.StartPos = vehicle.Position
        
        -- Simulate throttle
        self:simulateThrottle(vehicle)
        
        -- Monitor distance
        local finishTime = nil
        
        local connection
        connection = RunService.Heartbeat:Connect(function()
            if not self.IsTesting then
                connection:Disconnect()
                return
            end
            
            local currentPos = vehicle.Position
            local distance = (currentPos - self.StartPos).Magnitude
            
            -- Check if finished
            if distance >= AutoTuneBot.TargetDistance then
                finishTime = tick() - self.StartTime
                self.IsTesting = false
                
                print(string.format("[RaceTester] Test complete: %.3f seconds", finishTime))
                
                -- Stop vehicle
                if vehicle:FindFirstChild("Throttle") then
                    vehicle.Throttle = 0
                end
                
                -- Return time
                return finishTime
            end
            
            -- Check timeout
            if tick() - self.StartTime > self.MaxTestTime then
                self.IsTesting = false
                warn("[RaceTester] Test timed out!")
            end
        end)
        
        -- Wait for completion
        local startWait = tick()
        while self.IsTesting and tick() - startWait < self.MaxTestTime + 2 do
            RunService.Heartbeat:Wait()
        end
        
        self.IsTesting = false
        
        if finishTime then
            return finishTime
        else
            return 999 -- Very slow time
        end
    end,
    
    enterVehicle = function(self)
        local character = LocalPlayer.Character
        if not character then return nil end
        
        -- Find vehicle seat
        for _, seat in pairs(Workspace:GetDescendants()) do
            if seat:IsA("VehicleSeat") then
                local distance = (seat.Position - character.PrimaryPart.Position).Magnitude
                if distance < 25 then
                    -- Teleport to seat
                    character:SetPrimaryPartCFrame(seat.CFrame * CFrame.new(0, 2, 0))
                    task.wait(0.2)
                    
                    -- Sit down
                    local humanoid = character:FindFirstChildOfClass("Humanoid")
                    if humanoid then
                        humanoid.Sit = true
                    end
                    
                    task.wait(0.5)
                    return seat
                end
            end
        end
        
        return nil
    end,
    
    create6500Track = function(self)
        -- Clear old track
        self:clearTrack()
        
        -- Create start line
        local start = Instance.new("Part")
        start.Name = "AutoTuneTrack_Start"
        start.Size = Vector3.new(50, 2, 5)
        start.Position = Vector3.new(0, 0, 0)
        start.Anchored = true
        start.CanCollide = false
        start.Transparency = 0.3
        start.BrickColor = BrickColor.new("Bright green")
        start.Parent = Workspace
        table.insert(self.TrackParts, start)
        
        -- Create finish line at 6500 studs
        local finish = Instance.new("Part")
        finish.Name = "AutoTuneTrack_Finish"
        finish.Size = Vector3.new(50, 2, 5)
        finish.Position = Vector3.new(0, 0, AutoTuneBot.TargetDistance)
        finish.Anchored = true
        finish.CanCollide = false
        finish.Transparency = 0.3
        finish.BrickColor = BrickColor.new("Bright red")
        finish.Parent = Workspace
        table.insert(self.TrackParts, finish)
        
        -- Create distance markers
        for i = 1, 6 do
            local marker = Instance.new("Part")
            marker.Name = "AutoTuneTrack_Marker"
            marker.Size = Vector3.new(30, 1, 2)
            marker.Position = Vector3.new(0, 0, i * 1000)
            marker.Anchored = true
            marker.CanCollide = false
            marker.Transparency = 0.5
            marker.BrickColor = BrickColor.new("Bright blue")
            marker.Parent = Workspace
            table.insert(self.TrackParts, marker)
            
            -- Add label
            local billboard = Instance.new("BillboardGui")
            billboard.Size = UDim2.new(0, 100, 0, 40)
            billboard.StudsOffset = Vector3.new(0, 3, 0)
            billboard.Adornee = marker
            
            local label = Instance.new("TextLabel")
            label.Size = UDim2.new(1, 0, 1, 0)
            label.Text = tostring(i * 1000) .. " studs"
            label.TextColor3 = Color3.new(1, 1, 1)
            label.BackgroundTransparency = 1
            label.Parent = billboard
            
            billboard.Parent = marker
        end
        
        print("[RaceTester] Created 6500 stud test track")
    end,
    
    clearTrack = function(self)
        for _, part in pairs(self.TrackParts) do
            if part and part.Parent then
                part:Destroy()
            end
        end
        self.TrackParts = {}
    end,
    
    simulateThrottle = function(self, vehicle)
        -- Simulate full throttle
        spawn(function()
            task.wait(1) -- Wait for race start
            
            print("[RaceTester] Applying full throttle...")
            
            if vehicle:FindFirstChild("Throttle") then
                vehicle.Throttle = 1
            end
            
            -- Also try to simulate button press
            self:findAndPressThrottleButton()
            
            -- Hold throttle for test duration
            while self.IsTesting do
                RunService.Heartbeat:Wait()
            end
            
            -- Release
            if vehicle:FindFirstChild("Throttle") then
                vehicle.Throttle = 0
            end
        end)
    end,
    
    findAndPressThrottleButton = function(self)
        -- Look for throttle button in GUI
        local gui = LocalPlayer:FindFirstChild("PlayerGui")
        if gui then
            for _, element in pairs(gui:GetDescendants()) do
                if element:IsA("TextButton") or element:IsA("ImageButton") then
                    local name = element.Name:lower()
                    local text = (element.Text or ""):lower()
                    
                    if string.find(name, "throttle") or 
                       string.find(name, "accelerat") or
                       string.find(name, "gas") or
                       string.find(text, "throttle") or
                       string.find(text, "accelerat") or
                       string.find(text, "gas") then
                        
                        print("[RaceTester] Found throttle button, simulating press...")
                        
                        -- Press the button
                        pcall(function()
                            element.Activated:Fire()
                        end)
                        
                        return true
                    end
                end
            end
        end
        
        return false
    end
}

-- ================================================
-- 5. AUTO TUNE ENGINE (Main optimization logic)
-- ================================================
AutoTuneBot.TuneEngine = {
    TuningPhases = {
        "INITIAL_SCAN",
        "BROAD_SEARCH",
        "FINAL_DRIVE_TUNE",
        "GEAR_RATIO_TUNE",
        "MICRO_TUNE",
        "COMPLETE"
    },
    CurrentPhase = "INITIAL_SCAN",
    TestHistory = {},
    MutationStrength = 0.3,
    
    startTuning = function(self)
        if AutoTuneBot.IsTuning then
            warn("[TuneEngine] Already tuning!")
            return
        end
        
        AutoTuneBot.IsTuning = true
        AutoTuneBot.TuneIteration = 0
        AutoTuneBot.BestTime = 999
        AutoTuneBot.BestGears = {}
        AutoTuneBot.BestFinalDrive = 3.5
        
        print("\n" .. string.rep("=", 70))
        print("AUTO TUNE BOT STARTING")
        print("Finding optimal 1-8 gears + final drive for 6500 studs")
        print(string.rep("=", 70))
        
        -- Start tuning sequence
        spawn(function()
            self:runTuningSequence()
        end)
    end,
    
    runTuningSequence = function(self)
        -- Phase 1: Initial scan
        self.CurrentPhase = "INITIAL_SCAN"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Phase 1: Scanning gears..."
        
        if not AutoTuneBot.GearFinder:findAllGears() then
            AutoTuneBot.ButtonInterface.StatusLabel.Text = "Error: Not enough gears found!"
            AutoTuneBot.IsTuning = false
            return
        end
        
        -- Get current setup
        local currentGears = AutoTuneBot.GearFinder:getCurrentGearValues()
        local currentFD = AutoTuneBot.GearFinder:getCurrentFinalDrive()
        
        -- Test current setup
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Testing current setup..."
        local currentTime = AutoTuneBot.RaceTester:run6500Test()
        
        if currentTime then
            AutoTuneBot.BestTime = currentTime
            AutoTuneBot.BestGears = table.clone(currentGears)
            AutoTuneBot.BestFinalDrive = currentFD
            
            print(string.format("[TuneEngine] Current setup: %.3f seconds", currentTime))
        end
        
        -- Phase 2: Broad search (random combinations)
        self.CurrentPhase = "BROAD_SEARCH"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Phase 2: Broad search..."
        
        self:runBroadSearch(20) -- Test 20 random combos
        
        -- Phase 3: Tune final drive
        self.CurrentPhase = "FINAL_DRIVE_TUNE"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Phase 3: Tuning final drive..."
        
        self:tuneFinalDrive()
        
        -- Phase 4: Tune gear ratios
        self.CurrentPhase = "GEAR_RATIO_TUNE"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Phase 4: Tuning gear ratios..."
        
        self:tuneGearRatios()
        
        -- Phase 5: Micro-tuning
        self.CurrentPhase = "MICRO_TUNE"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Phase 5: Micro-tuning..."
        
        self:microTune()
        
        -- Phase 6: Complete
        self.CurrentPhase = "COMPLETE"
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Tuning complete! Applying best tune..."
        
        -- Apply best found tune
        AutoTuneBot.GearTuner:applyGearSetup(AutoTuneBot.BestGears, AutoTuneBot.BestFinalDrive)
        
        -- Final test
        local finalTime = AutoTuneBot.RaceTester:run6500Test()
        
        -- Report results
        self:generateFinalReport(finalTime)
        
        AutoTuneBot.IsTuning = false
        AutoTuneBot.TuningComplete = true
    end,
    
    runBroadSearch = function(self, iterations)
        -- Test random gear/final drive combinations
        print("\n[BROAD SEARCH] Testing random combinations...")
        
        for i = 1, iterations do
            if not AutoTuneBot.IsTuning then break end
            
            AutoTuneBot.TuneIteration = i
            AutoTuneBot.ButtonInterface.updateProgress(i, iterations)
            
            -- Generate random setup
            local testGears = AutoTuneBot.GearTuner:generateRandomGears()
            local testFD = AutoTuneBot.GearTuner:generateRandomFinalDrive()
            
            -- Apply and test
            AutoTuneBot.GearTuner:applyGearSetup(testGears, testFD)
            
            local testTime = AutoTuneBot.RaceTester:run6500Test()
            
            if testTime then
                -- Store in history
                table.insert(self.TestHistory, {
                    Gears = table.clone(testGears),
                    FD = testFD,
                    Time = testTime,
                    Phase = "Broad"
                })
                
                -- Update best
                if testTime < AutoTuneBot.BestTime then
                    local improvement = AutoTuneBot.BestTime - testTime
                    AutoTuneBot.BestTime = testTime
                    AutoTuneBot.BestGears = table.clone(testGears)
                    AutoTuneBot.BestFinalDrive = testFD
                    
                    print(string.format("  [Iteration %d] New best: %.3f seconds (Improved by %.3f)", 
                        i, testTime, improvement))
                    
                    -- Update UI
                    AutoTuneBot.ButtonInterface.TimeLabel.Text = 
                        string.format("Best Time: %.3f seconds", testTime)
                end
            end
            
            -- Small delay between tests
            task.wait(0.5)
        end
    end,
    
    tuneFinalDrive = function(self)
        -- Fine-tune final drive
        print("\n[FINAL DRIVE TUNE] Optimizing final drive...")
        
        local baseGears = table.clone(AutoTuneBot.BestGears)
        local baseFD = AutoTuneBot.BestFinalDrive
        
        local testFDs = {
            baseFD * 0.7,  -- Lower
            baseFD * 0.85, -- Slightly lower
            baseFD,        -- Current best
            baseFD * 1.15, -- Slightly higher
            baseFD * 1.3   -- Higher
        }
        
        for i, testFD in pairs(testFDs) do
            if not AutoTuneBot.IsTuning then break end
            
            -- Clamp to valid range
            testFD = math.clamp(testFD, 0.10, 10.0)
            
            print(string.format("  Testing FD: %.3f", testFD))
            
            AutoTuneBot.GearTuner:applyGearSetup(baseGears, testFD)
            local testTime = AutoTuneBot.RaceTester:run6500Test()
            
            if testTime then
                if testTime < AutoTuneBot.BestTime then
                    AutoTuneBot.BestTime = testTime
                    AutoTuneBot.BestFinalDrive = testFD
                    
                    print(string.format("    Improved to: %.3f seconds", testTime))
                end
            end
            
            task.wait(0.5)
        end
    end,
    
    tuneGearRatios = function(self)
        -- Fine-tune each gear ratio
        print("\n[GEAR RATIO TUNE] Optimizing individual gears...")
        
        local baseGears = table.clone(AutoTuneBot.BestGears)
        local baseFD = AutoTuneBot.BestFinalDrive
        
        -- Tune each gear individually
        for gearNum = 1, 8 do
            if not AutoTuneBot.IsTuning then break end
            
            print(string.format("  Tuning Gear %d...", gearNum))
            
            local originalRatio = baseGears[gearNum]
            
            -- Test variations
            local testRatios = {
                originalRatio * 0.8,
                originalRatio * 0.9,
                originalRatio,
                originalRatio * 1.1,
                originalRatio * 1.2
            }
            
            local bestRatio = originalRatio
            
            for _, testRatio in pairs(testRatios) do
                if not AutoTuneBot.IsTuning then break end
                
                -- Clamp to valid range
                testRatio = math.clamp(testRatio, 0.10, 10.0)
                
                local testGears = table.clone(baseGears)
                testGears[gearNum] = testRatio
                
                AutoTuneBot.GearTuner:applyGearSetup(testGears, baseFD)
                local testTime = AutoTuneBot.RaceTester:run6500Test()
                
                if testTime and testTime < AutoTuneBot.BestTime then
                    AutoTuneBot.BestTime = testTime
                    bestRatio = testRatio
                    baseGears[gearNum] = testRatio
                    AutoTuneBot.BestGears = table.clone(baseGears)
                    
                    print(string.format("    Gear %d: %.3f -> %.3f (Time: %.3f)", 
                        gearNum, originalRatio, testRatio, testTime))
                end
                
                task.wait(0.5)
            end
            
            -- Update base with best found
            baseGears[gearNum] = bestRatio
        end
    end,
    
    microTune = function(self)
        -- Final micro-adjustments
        print("\n[MICRO TUNE] Final adjustments...")
        
        local baseGears = table.clone(AutoTuneBot.BestGears)
        local baseFD = AutoTuneBot.BestFinalDrive
        
        -- Reduce mutation strength for fine-tuning
        self.MutationStrength = 0.1
        
        for i = 1, 15 do
            if not AutoTuneBot.IsTuning then break end
            
            -- Mutate gears
            local testGears = AutoTuneBot.GearTuner:mutateGears(baseGears, self.MutationStrength)
            local testFD = AutoTuneBot.GearTuner:mutateFinalDrive(baseFD, self.MutationStrength * 0.5)
            
            AutoTuneBot.GearTuner:applyGearSetup(testGears, testFD)
            local testTime = AutoTuneBot.RaceTester:run6500Test()
            
            if testTime then
                if testTime < AutoTuneBot.BestTime then
                    local improvement = AutoTuneBot.BestTime - testTime
                    AutoTuneBot.BestTime = testTime
                    AutoTuneBot.BestGears = table.clone(testGears)
                    AutoTuneBot.BestFinalDrive = testFD
                    
                    print(string.format("  [Micro %d] Improved to: %.3f seconds (by %.3f)", 
                        i, testTime, improvement))
                    
                    -- Update base for next iteration
                    baseGears = table.clone(testGears)
                    baseFD = testFD
                end
            end
            
            -- Gradually reduce mutation strength
            self.MutationStrength = self.MutationStrength * 0.95
            
            task.wait(0.5)
        end
    end,
    
    generateFinalReport = function(self, finalTime)
        print("\n" .. string.rep("=", 70))
        print("AUTO TUNE COMPLETE")
        print(string.rep("=", 70))
        
        print(string.format("\nBEST TIME ACHIEVED: %.3f seconds", AutoTuneBot.BestTime))
        print(string.format("Target was 16-17 seconds"))
        
        local vsTarget = AutoTuneBot.BestTime - AutoTuneBot.TargetTime
        if vsTarget <= 0 then
            print(string.format("✓ BEAT TARGET by %.3f seconds!", math.abs(vsTarget)))
        else
            print(string.format("✗ Missed target by %.3f seconds", vsTarget))
        end
        
        print("\nOPTIMAL GEAR RATIOS:")
        for i = 1, 8 do
            if AutoTuneBot.BestGears[i] then
                print(string.format("  Gear %d: %.3f", i, AutoTuneBot.BestGears[i]))
            end
        end
        
        print(string.format("\nOPTIMAL FINAL DRIVE: %.3f", AutoTuneBot.BestFinalDrive))
        
        print(string.format("\nAverage Speed: %.1f studs/s", 
            AutoTuneBot.TargetDistance / AutoTuneBot.BestTime))
        
        print("\n" .. string.rep("=", 70))
        
        -- Update UI
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Tuning Complete!"
        AutoTuneBot.ButtonInterface.StatusLabel.TextColor3 = Color3.fromRGB(0, 255, 0)
        AutoTuneBot.ButtonInterface.TimeLabel.Text = 
            string.format("Best Time: %.3f seconds", AutoTuneBot.BestTime)
    end
}

-- ================================================
-- 6. RACE START DETECTOR (Auto-starts tuning)
-- ================================================
AutoTuneBot.RaceDetector = {
    LastSpeed = 0,
    LastPosition = nil,
    RaceStarted = false,
    RaceDistance = 0,
    
    init = function(self)
        -- Monitor for race starts
        print("[RaceDetector] Initializing race detection...")
        
        -- Monitor vehicle speed
        self:monitorVehicle()
        
        -- Create auto-start button
        self:createAutoStartButton()
    end,
    
    monitorVehicle = function(self)
        spawn(function()
            while true do
                local character = LocalPlayer.Character
                if character then
                    local vehicle = self:getPlayerVehicle()
                    if vehicle then
                        local speed = vehicle.Velocity.Magnitude
                        
                        -- Detect race start (sudden acceleration)
                        if speed > 10 and self.LastSpeed < 2 and not self.RaceStarted then
                            self:onRaceStart(vehicle)
                        end
                        
                        -- Track race distance
                        if self.RaceStarted then
                            if not self.LastPosition then
                                self.LastPosition = vehicle.Position
                            else
                                self.RaceDistance = self.RaceDistance + 
                                    (vehicle.Position - self.LastPosition).Magnitude
                                self.LastPosition = vehicle.Position
                            end
                            
                            -- Check if race finished (6500 studs)
                            if self.RaceDistance >= AutoTuneBot.TargetDistance then
                                self:onRaceFinish()
                            end
                        end
                        
                        self.LastSpeed = speed
                    end
                end
                
                task.wait(0.1)
            end
        end)
    end,
    
    getPlayerVehicle = function(self)
        local character = LocalPlayer.Character
        if not character then return nil end
        
        for _, seat in pairs(Workspace:GetDescendants()) do
            if seat:IsA("VehicleSeat") then
                local occupant = seat:FindFirstChild("Occupant")
                if occupant and occupant.Value == character then
                    return seat
                end
            end
        end
        
        return nil
    end,
    
    onRaceStart = function(self, vehicle)
        print("\n[RaceDetector] RACE START DETECTED!")
        self.RaceStarted = true
        self.RaceDistance = 0
        self.LastPosition = vehicle.Position
        
        -- If auto-tuning is enabled and not already tuning, start
        if AutoTuneBot.AutoTuneEnabled and not AutoTuneBot.IsTuning then
            task.wait(1) -- Wait a moment
            AutoTuneBot:startAutoTune()
        end
    end,
    
    onRaceFinish = function(self)
        print(string.format("\n[RaceDetector] Race finished! Distance: %.0f studs", self.RaceDistance))
        self.RaceStarted = false
        self.RaceDistance = 0
        self.LastPosition = nil
        
        -- Update UI if race was part of tuning
        if AutoTuneBot.IsTuning then
            AutoTuneBot.ButtonInterface.StatusLabel.Text = 
                string.format("Test complete: %.0f studs", self.RaceDistance)
        end
    end,
    
    createAutoStartButton = function(self)
        -- Add auto-start toggle to UI
        local screenGui = AutoTuneBot.ButtonInterface.ControlPanel
        if not screenGui then return end
        
        local mainFrame = screenGui:FindFirstChild("Frame")
        if not mainFrame then return end
        
        local autoButton = Instance.new("TextButton")
        autoButton.Text = "AUTO-TUNE: OFF"
        autoButton.Size = UDim2.new(0.4, 0, 0, 35)
        autoButton.Position = UDim2.new(0.3, 0, 0.95, 0)
        autoButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
        autoButton.TextColor3 = Color3.white
        autoButton.Font = Enum.Font.SourceSans
        autoButton.TextSize = 12
        autoButton.Parent = mainFrame
        
        autoButton.MouseButton1Click:Connect(function()
            AutoTuneBot.AutoTuneEnabled = not AutoTuneBot.AutoTuneEnabled
            
            if AutoTuneBot.AutoTuneEnabled then
                autoButton.Text = "AUTO-TUNE: ON"
                autoButton.BackgroundColor3 = Color3.fromRGB(0, 150, 0)
                AutoTuneBot.ButtonInterface.StatusLabel.Text = "Auto-tune enabled"
            else
                autoButton.Text = "AUTO-TUNE: OFF"
                autoButton.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
                AutoTuneBot.ButtonInterface.StatusLabel.Text = "Auto-tune disabled"
            end
        end)
    end
}

-- ================================================
-- 7. MAIN FUNCTIONS
-- ================================================
function AutoTuneBot:startAutoTune()
    -- Start the auto-tuning process
    if self.IsTuning then
        self.ButtonInterface.StatusLabel.Text = "Already tuning!"
        return
    end
    
    self.ButtonInterface.StatusLabel.Text = "Starting auto-tune..."
    self.TuneEngine:startTuning()
end

-- ================================================
-- 8. INITIALIZATION
-- ================================================
local function initializeAutoTuneBot()
    print("\n" .. string.rep("=", 70))
    print("AUTO TUNE BOT v" .. AutoTuneBot.Version)
    print(string.rep("=", 70))
    
    print("\nSPECIALIZED FOR:")
    print("  • 6500 stud races")
    print("  • 1-8 gear transmissions")
    print("  • Final drive (0.10 to 10)")
    print("  • Button-only interface (no keyboard keys)")
    print("  • Automatic tuning after races")
    
    -- Create button interface
    AutoTuneBot.ButtonInterface:createButtonPanel()
    
    -- Initialize race detector
    AutoTuneBot.RaceDetector:init()
    
    -- Initial gear scan
    spawn(function()
        task.wait(2)
        print("\nPerforming initial gear scan...")
        AutoTuneBot.GearFinder:findAllGears()
        
        AutoTuneBot.ButtonInterface.StatusLabel.Text = "Ready to tune!"
    end)
    
    print("\n" .. string.rep("-", 70))
    print("INSTRUCTIONS:")
    print("1. Get in your car")
    print("2. Use the button panel to control the bot")
    print("3. Press 'START AUTO TUNE' to begin optimization")
    print("4. The bot will automatically:")
    print("   • Test different gear ratios (0.10 to 10)")
    print("   • Test different final drives")
    print("   • Find the fastest setup for 6500 studs")
    print("   • Apply the optimal tune automatically")
    print("\n" .. string.rep("=", 70))
    
    return true
end

-- Start the bot
local success, err = pcall(initializeAutoTuneBot)
if success then
    print("\n[AutoTuneBot] Ready! Look for the button panel on screen.")
    print("[AutoTuneBot] Get in your car and press 'START AUTO TUNE'!")
else
    warn("[AutoTuneBot] Failed to initialize: " .. tostring(err))
end

return AutoTuneBot