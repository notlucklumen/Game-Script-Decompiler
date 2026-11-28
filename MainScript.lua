local UniqueCleanupID = 'ScriptDecompiler'
local cleanupTable = UniqueCleanupID..'_CleanupTable'

repeat task.wait() until game:IsLoaded()

local function rootClean(v)
    if type(v) == 'function' then
        pcall(v)
        return
    end
    if type(v) == 'table' then
        for _, value in pairs(v) do
            rootClean(value)
        end
        table.clear(v)
        return
    end
    pcall(function() task.cancel(v) end)
    pcall(function() v:Stop()       end)
    pcall(function() v:Disconnect() end)
    pcall(function() v:Cancel()     end)
    pcall(function() v:Disable()    end)
    pcall(function() v:Remove()     end)
    pcall(function() v:Destroy()    end)
end

local function cleanEverything()
    if shared[cleanupTable] then
        for _, v in shared[cleanupTable] do
            rootClean(v)
        end
    end
    
    shared[cleanupTable] = {}
end
cleanEverything()

local function clean(obj, boolFunc)
    table.insert(shared[cleanupTable], obj)
    if boolFunc ~= nil then
        task.spawn(function()
            pcall(function()
                repeat task.wait() until boolFunc() == false
                rootClean(obj)
            end)
        end)
    end
    return obj
end

local screenGui = clean(Instance.new('ScreenGui'))
screenGui.Parent = gethui and gethui() or game:GetService('CoreGui')

local function makeLabel()
    local label = Instance.new('TextLabel')
    label.Size = UDim2.fromScale(1, 0.06)
    label.BackgroundTransparency = 1
    label.TextScaled = true
    label.Font = Enum.Font.Code
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextColor3 = Color3.fromRGB(255, 255, 255)
    label.TextStrokeTransparency = 0
    label.Position = UDim2.fromScale(0.5, 0.5)
    label.AnchorPoint = Vector2.new(0.5, 0.5)
    label.Parent = screenGui
    return label
end

local function makeImg()
    local img = Instance.new("ImageLabel")
    local asp = Instance.new("UIAspectRatioConstraint")
    img.Name = "img"
    img.Parent = screenGui
    img.AnchorPoint = Vector2.new(0, 1)
    img.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    img.BorderColor3 = Color3.fromRGB(0, 0, 0)
    img.BorderSizePixel = 0
    img.Position = UDim2.fromScale(0, 1)
    img.Size = UDim2.fromScale(0.1, 0.1)
    img.Image = "rbxassetid://659588077"
    asp.Name = "asp"
    asp.Parent = img
    return img
end

local function makeBtn(text, func)
    local btn = Instance.new('TextButton')
    local asp = Instance.new("UIAspectRatioConstraint")

    btn.Text = text
    btn.BackgroundTransparency = 0.5
    btn.BorderSizePixel = 0
    btn.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    btn.Font = Enum.Font.Code
    btn.TextScaled = true
    btn.TextStrokeTransparency = 0
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Size = UDim2.fromScale(0.1, 0.1)
    btn.AnchorPoint = Vector2.new(0, 1)
    btn.Position = UDim2.fromScale(0.1, 1)
    btn.Parent = screenGui

    asp.Name = "asp"
    asp.Parent = btn

    clean(btn.MouseButton1Click:Connect(func))
    return btn
end

local executor = ({identifyexecutor()})[1]

local executorTips = {
    Xeno = 'This executor may not support functions like decompile,\nYou can still use lua.expert\'s decompiler.\nShould work well, but may lack performance',
    Solara = 'This executor may not support functions like decompile,\nYou can still use lua.expert\'s decompiler.\nShould work well, but may lack performance'
}

local extensionVal = isfile('LumenDecompExtension.txt') and readfile('LumenDecompExtension.txt') or '.lua'

if not isfile('LumenDecompExtension.txt') then
    writefile('LumenDecompExtension.txt', '.lua')
end

makeBtn('Abort', function()
    cleanEverything()
end)

local extension
extension = makeBtn('extens: '..extensionVal, function()
    extension.Text = extension.Text == 'extens: .luau' and 'extens: .lua' or 'extens: .luau'
    extensionVal = extension.Text == 'extens: .luau' and '.luau' or '.lua'
    writefile('LumenDecompExtension.txt', extensionVal)
end)

extension.Position = UDim2.new(0.05, 0, 1, 0)

makeImg()

--[[
    Didn't work for some reason also commented out because this would probably accidentally delete your whole entire workspace and we wouldnt want that happening would we

    for _, folder in listfiles('') do
        if isfolder(folder) then
            if table.find(listfiles(folder), 'notReady.txt') then
                print('should delete: '..folder..'?')
            end
        end
    end
]]

local baseName = 'LumenDecomp_'..(select(2, pcall(function() return game:GetService('MarketplaceService'):GetProductInfo(game.PlaceId).Name end)) or tostring(game.PlaceId)):gsub('[<>:"/\\|?*]', '_')

local rootFolder = baseName
local n = 1
while isfolder(rootFolder) do
    n += 1
    rootFolder = baseName..' ('..n..')'
end
makefolder(rootFolder)

clean(function()
    if not finished then
        delfolder(rootFolder)
    end
end)

if isfolder(rootFolder) then
    writefile(rootFolder..'/notReady.txt', 'true')
end

local abortTip = makeLabel()
abortTip.Size = UDim2.fromScale(1, 0.06)
abortTip.AnchorPoint = Vector2.new(0, 1)
abortTip.Text = 'Click incase you change your mind\nor any errors occur'
abortTip.Position = UDim2.fromScale(0.15, 0.97)

local title = makeLabel()
title.Size = UDim2.fromScale(1, 0.06)
title.Text = 'Lumen script decompiler'

local text = makeLabel()
text.Size = UDim2.fromScale(1, 0.06)
text.Text = '...'
text.Position = UDim2.fromScale(0.5, 0.56)

local directory = makeLabel()
directory.Size = UDim2.fromScale(0.3, 0.06)
directory.Text = 'Will save to folder: '..rootFolder
directory.Position = UDim2.fromScale(0, 0.72)
directory.AnchorPoint = Vector2.new(0, 0.5)

local requirements = makeLabel()
requirements.Position = UDim2.new(0, 0, 0.5, 0)
requirements.AnchorPoint = Vector2.new(0, 0.5)
requirements.Size = UDim2.fromScale(0.2, 0.3)
requirements.Text = 'It\'s best to use a executor with\na lot of sUNC and function support\n\n(Executor: '..executor..')'..(if executorTips[executor] then ('\n'..executorTips[executor]) else '')

text.Position = text.Position + UDim2.fromScale(0, 0.3)
title.Position = title.Position + UDim2.fromScale(0, 0.3)

local function setStatus(str)
    text.Text = str
end

local allowedServices = {
    'Workspace',
    'Players',
    'Lighting',
    'ReplicatedStorage',
    --'StarterPlayer', somehow pauses on Animate
    'StarterGui'
}

local readyScripts = {}
local decompiledScripts = {}

local failedAmount = 0
local seconds = os.clock()

clean(task.spawn(function()
    for _, service in allowedServices do
        service = game:GetService(service)
    
        for _, obj in service:GetDescendants() do
            if obj:IsA('ModuleScript') or obj:IsA('LocalScript') then
                table.insert(readyScripts, {
                    script = obj,
                    index = #readyScripts
                })
                setStatus('Collecting scripts.. ('..obj:GetFullName()..')\nIndex: '..#readyScripts)
            end
        end
    end
    
    for _, script in readyScripts do
        local obj = script.script
        local index = script.index
        setStatus('Decompiling '..obj:GetFullName()..'\nIndex: '..index..' (Progress: '..math.min(100, math.floor(((index / #readyScripts)) * 100 + 1))..'%)')

        local suc, res = pcall(function()
            return decompile(obj)
        end)

        if suc then
            table.insert(decompiledScripts, {
                name = (obj:GetFullName():gsub('%.', '/')),
                source = res
            })
        else
            game:GetService('StarterGui'):SetCore('SendNotification', {
                Title = 'Failed to Decompile',
                Text = 'Script: '..obj.Name..' (results: '..res..')',
                Duration = 10
            })

            failedAmount += 1
        end

        task.wait(0.01)
    end

    local finishedFileSaving = false

    local function letsGo(extens)
        local thread = clean(task.spawn(function()
            for _, file in listfiles(rootFolder) do
                if isfile(file) then
                    delfile(file)
                elseif isfolder(file) then
                    delfolder(file)
                end
            end

            for _, script in decompiledScripts do
                local name = script.name
                local source = script.source
        
                setStatus('Now writing files ('..rootFolder..'/'..name..extens..')')
        
                local suc, res = pcall(function()
                    writefile(rootFolder..'/'..name..extens, source)
                end)
        
                if not suc then
                    game:GetService('StarterGui'):SetCore('SendNotification', {
                        Title = 'Failed to save file',
                        Text = 'File '..rootFolder..'/'..name..extens..' was unable to save: '..res,
                        Duration = 5
                    })
                end
        
                task.wait()
            end

            finishedFileSaving = true
        end))
        return thread
    end

    local thread
    thread = letsGo(extensionVal)

    clean(extension.MouseButton1Click:Connect(function()
        task.wait(0.01)
        task.cancel(thread)
        thread = letsGo(extensionVal)
        game:GetService('StarterGui'):SetCore('SendNotification', {
            Title = 'Restarting file save',
            Text = '',
            Duration = 5
        })
    end))

    repeat task.wait() until finishedFileSaving

    game:GetService('StarterGui'):SetCore('SendNotification', {
        Title = 'Finished in '..math.floor(math.abs(seconds - os.clock()))..' seconds!',
        Text = 'Completed, failed around '..failedAmount..' scripts\nsaved to folder'..rootFolder,
        Duration = 5
    })

    finished = true

    if isfile(rootFolder..'/notReady.txt') then
        delfile(rootFolder..'/notReady.txt')
    end

    cleanEverything()
end))

clean(game:GetService('Players').PlayerRemoving:Connect(function(plr)
    if plr == game:GetService('Players').LocalPlayer then
        cleanEverything()
    end
end))
