return function(Env)
    local Library = Env.Library
    local Window = Env.Window
    local CurrentGame = Env.CurrentGame
    local SCRIPT_URL = Env.ScriptUrl or ''

    
-- =========================================
-- SETTINGS folder
-- =========================================
local LibraryFunctions = Window:CreateTab(
    'settings', false, 'rbxassetid://131063614268548',
    Vector2.new(0, 0), Vector2.new(0, 0)

)


-- ===== GROUP 1: UI CONTROL =====
local UIControlGroup = LibraryFunctions:CreateGroup('UI Control', 'Left', false,'rbxassetid://128206730917756')


local UISection = UIControlGroup:CreateSection('UI Settings')
UISection:CreateButton('un load', function()
    Library:DestroyUI()
end)

-- ===== AUTO EXECUTE =====
local SCRIPT_URL = 'DAN_LINK_SCRIPT_CHINH_VAO_DAY'   -- link raw của script chính (vd: https://raw.githubusercontent.com/.../main.lua)
local AUTOEXEC_FILE = 'BB/autoexecute.txt'

local function ReadAutoExec()
    if not isfile(AUTOEXEC_FILE) then return false end
    local Ok, Text = pcall(readfile, AUTOEXEC_FILE)
    return Ok and tostring(Text):gsub('%s', '') == 'true'
end

local QueueTp = queue_on_teleport
    or (syn and syn.queue_on_teleport)
    or (fluxus and fluxus.queue_on_teleport)

local function QueueAutoExec()
    if not QueueTp then
        Library:CreateNotification('Auto Execute', 'Your executor has no queue_on_teleport.', 5)
        return
    end
    -- code này chạy sau khi teleport; nó tự đọc file nên tắt toggle là không chạy nữa
    QueueTp([[
        if isfile and isfile('BB/autoexecute.txt') and readfile('BB/autoexecute.txt') == 'true' then
            loadstring(game:HttpGet(']] .. SCRIPT_URL .. [['))()
        end
    ]])
end

UISection:CreateToggle('Auto Execute', ReadAutoExec(), Color3.fromRGB(0, 125, 255), 0.25, function(Value)
    pcall(writefile, AUTOEXEC_FILE, Value and 'true' or 'false')
    if Value then QueueAutoExec() end
end, { Tooltip = 'Tự chạy lại script khi đổi map / rejoin (không lưu trong config hay theme)' })
Library:IgnoreConfig('Auto Execute')
-- ===== HẾT AUTO EXECUTE =====

UISection:CreateKeybind("Minimize / Restore UI", "E", function()
    Library:ToggleUI()
end, {
    Tooltip = "Ẩn / hiện giao diện",
    Keybind = true
})

UISection:CreateToggle("Show Keybind Panel", false, Color3.fromRGB(0, 125, 255), 0.25, function(Value)
    Library:ShowKeybindPanel(Value)
end, { Tooltip = "keybrind." })

UISection:CreateToggle("Show Search Bar", true, Color3.fromRGB(0, 125, 255), 0.25, function(Value)
    Library:ShowSearchBar(Value)
end, { Tooltip = "Ẩn / hiện thanh tìm kiếm phía trên UI" })

UISection:CreateDropdown(
    'UI Scale',
    { '30%', '40%', '50%', '60%', '70%', '80%', '90%', '100%' },
    '100%', 0.25,
    function(Value)
        Library:SetScale(tonumber(Value:match('%d+')))
    end
)

local ResponseSection = UIControlGroup:CreateSection('Response')

ResponseSection:CreateSlider('Button delay (ms)', 0, 500, 100, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetResponse(Value / 1000, nil, nil)
end)

ResponseSection:CreateSlider('Slider delay (ms)', 0, 500, 50, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetResponse(nil, Value / 1000, nil)
end)

ResponseSection:CreateSlider('Dropdown open delay (ms)', 0, 500, 0, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetResponse(nil, nil, Value / 1000)
end)

local NotifySection = UIControlGroup:CreateSection('Notification')

local NotifyPosDrop = NotifySection:CreateDropdown('Notification position',
    { 'Bottom (default)', 'Top' },
    'Bottom (default)', 0.25,
    function(Value)
        Library:SetNotifyPosition(Value == 'Top' and 'Top' or 'Bottom')
    end
)
Library:IgnoreConfig('Notification position')


-- ===== GROUP 2: CONFIG =====
local ConfigGroup = LibraryFunctions:CreateGroup('Config', 'Right', false,'rbxassetid://114536672630981')

local ConfigSection = ConfigGroup:CreateSection('Config Manager')

local ConfigNameString = ''
local ConfigName = ConfigSection:CreateTextbox('Config Name', 'Input', function(Value)
    ConfigNameString = Value
end)

local SaveConfigButton = ConfigSection:CreateButton('Save Config', function()
    Library:SaveConfig(ConfigNameString)
end)

local SelectedConfig = ''
local ConfigsDropdown = ConfigSection:CreateDropdown('Configs', Library:GetConfigs(), nil, 0.25, function(Value)
    SelectedConfig = Value
end)

Library:IgnoreConfig('Configs')
Library:IgnoreConfig('Import: paste config')
Library:IgnoreConfig('Import: paste theme')

local function ResetConfigDropdown()
    SelectedConfig = ''
    ConfigsDropdown:UpdateDropdown(Library:GetConfigs())
    ConfigsDropdown:Reset()
end

ConfigSection:CreateButton('Delete Config', function()
    Library:DeleteConfig(SelectedConfig)
end)

ConfigSection:CreateButton('Load Config', function()
    Library:LoadConfig(SelectedConfig)
end)

ConfigSection:CreateButton('Overwrite Selected Config', function()
    if SelectedConfig == '' then
        Library:CreateNotification('Overwrite Config', 'Please select a config from the dropdown first.', 4)
        return
    end

    Library:SaveConfig(SelectedConfig)
end)

ConfigSection:CreateButton('Refresh', function()
    ResetConfigDropdown()
end)

local AutoConfigLabel = ConfigSection:CreateLabel('Auto load config: None')
local function RefreshAutoConfigLabel()
    AutoConfigLabel:UpdateLabel('Auto load config ['..CurrentGame..']: '..(Library:GetAutoLoadConfig() or 'None'))
end
RefreshAutoConfigLabel()

ConfigSection:CreateButton('Auto Load Selected Config', function()
    if Library:SetAutoLoadConfig(SelectedConfig) then RefreshAutoConfigLabel() end
end)

ConfigSection:CreateButton('Un Auto Load Config', function()
    Library:ClearAutoLoadConfig()
    RefreshAutoConfigLabel()
end)

ConfigSection:CreateButton('Export Config (copy)', function()
    Library:ExportConfig(SelectedConfig)
end)

local ImportJson = ''
local ImportBox = ConfigSection:CreateTextArea('Import: paste config', 'Paste JSON here', function(Value)
    ImportJson = Value
end, 90)

ConfigSection:CreateButton('Import Config', function()
    Library:ImportConfig(ImportBox:Get(), ConfigNameString)
end)


-- ===== GROUP 3: THEMES =====
Library:SetConfigScope(false)        -- THÊM: từ đây các nút KHÔNG lưu vào config

local ThemesGroup = LibraryFunctions:CreateGroup('Themes', 'Left', false,'rbxassetid://6953987987' )
local SyncColorPickers      -- khai báo trước, định nghĩa ở phần Custom Colors bên dưới
-- Background
local DEFAULT_BG_ID = "72272986499594"
local PendingBgId = ""

local BgSection = ThemesGroup:CreateSection('Background')

-- BgSection:CreateTextbox('Image ID', 'Enter ID', function(Value)
--     PendingBgId = Value:match("%d+") or ""
-- end, {
--     Save = true,
--     Tooltip = "ID ảnh nền, được lưu theo config"
-- })
local BgIdBox = BgSection:CreateTextbox('Image ID', 'Enter ID', function(Value)
    PendingBgId = Value:match("%d+") or ""
end, {
    Save = true,
    Tooltip = "ID ảnh nền, được lưu theo theme (My Themes)"
})


BgSection:CreateButton('Apply Background', function()
    if PendingBgId == "" then
        Library:CreateNotification('Background', 'Please enter a valid image ID first.', 4)
        return
    end

    local Id = PendingBgId

    Library:CreatePrompt('TwoButton', 'Change Background', 'Apply image ID ' .. Id .. ' as the background?', {
        'No',
        function() end,
        'Ok',
        function()
            Library:SetBackground(Id)
        end
    })
end)

BgSection:CreateButton('Remove Background', function()
    Library:RemoveBackground()
end)

BgSection:CreateDropdown(
    'Background mode',
    { 'Fill (cropped)', 'Full image', 'Stretch to window' },
    'Stretch to window', 0.25,
    function(Value)
        local Modes = {
            ['Fill (cropped)'] = 'Crop',
            ['Full image'] = 'Fit',
            ['Stretch to window'] = 'Stretch',
        }

        Library:SetBackgroundMode(Modes[Value] or 'Crop')
    end
)

BgSection:CreateSlider('Background size ', 95, 200, 100, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetBackgroundSize(Value)
end)


-- Transparency
local TransparencySection = ThemesGroup:CreateSection('Transparency')

local TransparencySlider = TransparencySection:CreateSlider('Transparency', 0, 100, 35, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetTransparency(Value / 100, true)
end)

TransparencySection:CreateSlider('Search bar transparency', 0, 95, 35, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetPanelTransparency('SearchBar', Value / 100)
end)

TransparencySection:CreateSlider('Keybind panel transparency', 0, 95, 35, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetPanelTransparency('KeybindPanel', Value / 100)
end)

-- Nền của group
local GroupBgSection = ThemesGroup:CreateSection('Group Background')

GroupBgSection:CreateSlider('Group bg transparency', 0, 95, 35, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetGroupTransparency(Value / 100)
end, nil)

local GroupColorInit = true
GroupBgSection:CreateColorpicker('Group bg color', Color3.fromRGB(17, 17, 17), 0.25, function(Color)
    if GroupColorInit then return end      -- bỏ lần gọi tự động lúc tạo, giữ màu theo theme
    Library:SetGroupColor(Color)
end, {true})
GroupColorInit = false

GroupBgSection:CreateButton('Reset group color (follow theme)', function()
    Library:ResetGroupColor()
end)
-- Màu ô nhập
local InputSection = ThemesGroup:CreateSection('Input Boxes')

local InputColorInit = true
InputSection:CreateColorpicker('Input box color', Color3.fromRGB(50, 50, 50), 0.25, function(Color)
    if InputColorInit then return end      -- bỏ lần gọi tự động lúc tạo
    Library:SetInputColor(Color)
end, {true})
InputColorInit = false

InputSection:CreateButton('Reset input color (follow theme)', function()
    Library:ResetInputColor()
end)
-- Theme selector / Import / Export
local ThemesSection = ThemesGroup:CreateSection('Theme Manager')

-- local ThemesDropdown = ThemesSection:CreateDropdown('Themes', Library:GetThemes(), nil, 0.25, function(Value)
--     Library:ChangeTheme(Value)
-- end)
local ThemesDropdown = ThemesSection:CreateDropdown('Themes', Library:GetThemes(), nil, 0.25, function(Value)
    Library:ChangeTheme(Value)
    if SyncColorPickers then SyncColorPickers() end
end)

ThemesSection:CreateButton('Export Theme (copy)', function()
    Library:ExportTheme()
end)

local ThemeImportBox = ThemesSection:CreateTextArea('Import: paste theme', 'Paste theme JSON here', function() end, 70)

-- ThemesSection:CreateButton('Import Theme', function()
--     Library:ImportTheme(ThemeImportBox:Get())
-- end)

ThemesSection:CreateButton('Import Theme', function()
    Library:ImportTheme(ThemeImportBox:Get())
    if SyncColorPickers then SyncColorPickers() end
end)
-- My Themes (lưu theme riêng vào hello/my themes)
local MyThemesSection = ThemesGroup:CreateSection('My Themes')

local ThemeNameString = ''
MyThemesSection:CreateTextbox('Theme Name', 'Input', function(Value)
    ThemeNameString = Value
end)

MyThemesSection:CreateButton('Save Theme', function()
    Library:SaveTheme(ThemeNameString)
end)

local SelectedTheme = ''
local MyThemesDropdown = MyThemesSection:CreateDropdown('My Themes', Library:GetMyThemes(), nil, 0.25, function(Value)
    SelectedTheme = Value
end)
Library:IgnoreConfig('My Themes')

local function ResetMyThemesDropdown()
    SelectedTheme = ''
    MyThemesDropdown:UpdateDropdown(Library:GetMyThemes())
    MyThemesDropdown:Reset()
end

MyThemesSection:CreateButton('Load Selected Theme', function()
    Library:LoadTheme(SelectedTheme)
end)

MyThemesSection:CreateButton('Overwrite Selected Theme', function()
    if SelectedTheme == '' then
        Library:CreateNotification('Overwrite Theme', 'Please select a theme from the list first.', 4)
        return
    end
    Library:SaveTheme(SelectedTheme)
end)

MyThemesSection:CreateButton('Delete Selected Theme', function()
    Library:DeleteTheme(SelectedTheme)
end)

MyThemesSection:CreateButton('Refresh', function()
    ResetMyThemesDropdown()
end)


local AutoThemeLabel = MyThemesSection:CreateLabel('Auto load theme: None')
local function RefreshAutoThemeLabel()
    AutoThemeLabel:UpdateLabel('Auto load theme: '..(Library:GetAutoLoadTheme() or 'None'))
end
RefreshAutoThemeLabel()

MyThemesSection:CreateButton('Auto Load Selected Theme', function()
    if Library:SetAutoLoadTheme(SelectedTheme) then RefreshAutoThemeLabel() end
end)

MyThemesSection:CreateButton('Un Auto Load Theme', function()
    Library:ClearAutoLoadTheme()
    RefreshAutoThemeLabel()
end)

Library:OnThemesChanged(ResetMyThemesDropdown)

-- Custom colors
-- local ColorSection = ThemesGroup:CreateSection('Custom Colors')

-- for Index, CurrentColor in next, Library:ReturnTheme() do
--     ColorSection:CreateColorpicker(Index, CurrentColor, 0.25, function(Color)
--         Library:ChangeColor(Index, Color)
--     end, {true})
-- end

local ColorSection = ThemesGroup:CreateSection('Custom Colors')

local ColorPickers = {}
local SyncingColors = false     -- đang đồng bộ thì không ghi ngược lại vào theme

for Index, CurrentColor in next, Library:ReturnTheme() do
    ColorPickers[Index] = ColorSection:CreateColorpicker(Index, CurrentColor, 0.25, function(Color)
        if SyncingColors then return end
        Library:ChangeColor(Index, Color)
    end, {true})
end

-- cập nhật 12 ô màu cho khớp theme hiện tại
SyncColorPickers = function()
    SyncingColors = true
    for Index, Color in next, Library:ReturnTheme() do
        local P = ColorPickers[Index]
        if P then pcall(P.Set, P, Color) end
    end
    SyncingColors = false
end
Library:SetConfigScope(true)         -- THÊM: sau vòng `for ... Custom Colors ... end`
-- ===== GROUP 4: UI TEST =====
local UITestGroup = LibraryFunctions:CreateGroup('UI Test', 'Right', false,'rbxassetid://117220391583627')

local UIFunctions = UITestGroup:CreateSection('UI Functions')



UIFunctions:CreateTextbox('Notification', 'Text', function(Value)
    Library:CreateNotification('Notification', Value, 5)
end)

UIFunctions:CreateButton('Test notification', function()
    Library:CreateNotification('Test', 'This is a test notification.', 4)
end)

UIFunctions:CreateButton('Test notification (image)', function()
    Library:CreateNotification('Test', 'Notification with an image.', 4, 'rbxassetid://100698867542221')
end)
UIFunctions:CreateButton('Test bad notification', function()
    Library:CreateBadNotification('Warning', 'This is a bad event notification.', 4)
end)

-- Các nút test Prompt cũ có thể thêm lại ở đây nếu cần
-- UIFunctions:CreateButton('Create Text Prompt', function()
--     Library:CreatePrompt('Text', 'Prompt Title', 'Prompt Text', 'Alright')
-- end)

-- UIFunctions:CreateButton('Create One Button Prompt', function()
--     Library:CreatePrompt('OneButton', 'Prompt Title', 'Prompt Text', {
--         'Alright',
--         function()
--             print('Prompt Button Pressed')
--         end
--     })
-- end)

-- UIFunctions:CreateButton('Create Two Button Prompt', function()
--     Library:CreatePrompt('TwoButton', 'Prompt Title', 'Prompt Text', {
--         'Button 1',
--         function()
--             print('Button 1')
--         end,
--         'Button 2',
--         function()
--             print('Button 2')
--         end
--     })
-- end)

-- ===== GROUP 5: SOUND =====
local SoundGroup = LibraryFunctions:CreateGroup('Sound', 'Right', false, 'rbxassetid://94504336158014')

local function SfxChoices(Kind)
    local L = { 'None' }
    for _, V in ipairs(Library:GetBuiltInSfx(Kind)) do L[#L + 1] = V end
    return L
end

-- Startup: sound có sẵn + file nhạc trong BB/music
-- local function StartupChoices()
--     local L = SfxChoices()
--     for _, F in ipairs(Library:GetMusicFiles()) do L[#L + 1] = '[file] '..F end
--     return L
-- end

-- ---- Hiệu ứng ----
local SfxSection = SoundGroup:CreateSection('Sound Effects')

-- local SliderSfxDrop = SfxSection:CreateDropdown('Slider sound', SfxChoices(), nil, 0.25, function(Value)
--     Library:SetSfx('Slider', Value)
-- end)

-- local ClickSfxDrop = SfxSection:CreateDropdown('Button / Toggle sound', SfxChoices(), nil, 0.25, function(Value)
--     Library:SetSfx('Click', Value)
-- end)
--=========================
local SliderSfxDrop = SfxSection:CreateDropdown('Slider sound', SfxChoices('Slider'), nil, 0.25, function(Value)
    Library:SetSfx('Slider', Value)
end)
-- có slider sound nhung ko thch dung :))
--========================



local ClickSfxDrop = SfxSection:CreateDropdown('Button / Toggle sound', SfxChoices('Click'), nil, 0.25, function(Value)
    Library:SetSfx('Click', Value)
end)

local SfxVolSlider = SfxSection:CreateSlider('Effect volume', 0, 100, 50, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetSfxVolume(Value / 50)      -- 50 = âm lượng gốc
end)

local NotifySoundDrop = SfxSection:CreateDropdown('Notification sound', SfxChoices('Notify'), 'Default', 0.25, function(Value)
    Library:SetSfx('Notify', Value)
end)

local NotifyVolSlider = SfxSection:CreateSlider('Notification volume', 0, 100, 50, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetNotifyVolume(Value / 50)
end)

Library:IgnoreConfig('Slider sound')
Library:IgnoreConfig('Button / Toggle sound')
Library:IgnoreConfig('Effect volume')
Library:IgnoreConfig('Notification sound')
Library:IgnoreConfig('Notification volume')
Library:IgnoreConfig('Notification position')
Library:IgnoreConfig('Play volume')

-- ---- Trình phát ----
local PlayerSection = SoundGroup:CreateSection('Sound Player')

local SoundIdBox = PlayerSection:CreateTextbox('Sound ID', 'Enter ID', function() end, { Save = true })
local SoundNameBox = PlayerSection:CreateTextbox('Sound name', 'Optional', function() end, { Save = true })
Library:IgnoreConfig('Sound ID')
Library:IgnoreConfig('Sound name')

PlayerSection:CreateSlider('Play volume', 0, 100, 50, Color3.fromRGB(0, 125, 255), function(Value)
    Library:SetPreviewVolume(Value / 50)
end)

PlayerSection:CreateButton('Play', function()
    Library:PlaySound(SoundIdBox:Get())
end)

PlayerSection:CreateButton('Stop', function()
    Library:StopSound()
end)

PlayerSection:CreateButton('Save Sound', function()
    Library:AddSound(SoundIdBox:Get(), SoundNameBox:Get())
end)
-- ---- Thư mục nhạc (BB/music, mp3 / ogg) ----
local MusicSection = SoundGroup:CreateSection('Music Files')

local SelectedMusic = ''
local MusicDrop = MusicSection:CreateDropdown('Music files', Library:GetMusicFiles(), nil, 0.25, function(Value)
    SelectedMusic = Value
end)
Library:IgnoreConfig('Music files')

MusicSection:CreateButton('Play Music File', function()
    Library:PlayMusicFile(SelectedMusic)
end)

MusicSection:CreateButton('Stop Music', function()
    Library:StopSound()
end)

local function RefreshMusic()
    task.spawn(function()
        MusicDrop:UpdateDropdown(Library:GetMusicFiles())
        MusicDrop:Reset()
        SelectedMusic = ''
        --StartupSfxDrop:UpdateDropdown(StartupChoices())
    end)
end

MusicSection:CreateButton('Refresh Music List', function()
    RefreshMusic()
end)

MusicSection:CreateButton('Delete Selected File', function()
    if SelectedMusic == '' then
        Library:CreateNotification('Music', 'Please select a music file first.', 4)
        return
    end
    local Target = SelectedMusic
    Library:CreatePrompt('TwoButton', 'Delete Music', 'Delete this file from BB/music?', {
        'No',
        function() end,
        'Yes',
        function()
            Library:DeleteMusicFile(Target)
            RefreshMusic()
        end
    })
end)
-- ---- Danh sách đã lưu ----
local SavedSection = SoundGroup:CreateSection('Saved Sounds')

local SelectedSound = ''
local SavedDrop = SavedSection:CreateDropdown('Saved list', Library:GetSavedSounds(), nil, 0.25, function(Value)
    SelectedSound = Value
    local Id = Library:GetSoundId(Value)
    if Id then SoundIdBox:Set(Id) end      -- chọn xong tự điền ID vào ô nhập để bấm Play
end)
Library:IgnoreConfig('Saved list')

SavedSection:CreateButton('Delete Selected Sound', function()
    if SelectedSound == '' then
        Library:CreateNotification('Sound', 'Please select a saved sound first.', 4)
        return
    end
    local Target = SelectedSound
    Library:CreatePrompt('TwoButton', 'Delete Sound', 'Delete this sound from your list?', {
        'No',
        function() end,
        'Yes',
        function() Library:RemoveSound(Target) end
    })
end)

-- khi danh sách đổi (lưu / xóa) thì cập nhật cả 4 dropdown
-- khi danh sách ID đã lưu đổi thì chỉ cập nhật Saved list
Library:OnSoundsChanged(function()
    task.spawn(function()
        SavedDrop:UpdateDropdown(Library:GetSavedSounds())
        SavedDrop:Reset()
        SelectedSound = ''
    end)
end)

Library:OnConfigsChanged(ResetConfigDropdown)


Library:OnThemeLoaded(function(Data)
    if SyncColorPickers then SyncColorPickers() end      -- THÊM dòng này
    if type(Data.Bg) == 'table' then
        local Id = tostring(Data.Bg.Id or '')
        PendingBgId = Id
        BgIdBox:Set(Id)
    end
    if type(Data.Notify) == 'table' then
        NotifyPosDrop:Set(Data.Notify.Position == 'Top' and 'Top' or 'Bottom (default)')
        if Data.Notify.Sound then NotifySoundDrop:Set(Data.Notify.Sound) end
        if tonumber(Data.Notify.Volume) then
            NotifyVolSlider:Set(math.floor(Data.Notify.Volume * 50 + 0.5))
        end
    end
    if type(Data.Sfx) == 'table' then
        if Data.Sfx.Slider then SliderSfxDrop:Set(Data.Sfx.Slider) end
        if Data.Sfx.Click then ClickSfxDrop:Set(Data.Sfx.Click) end
        if tonumber(Data.Sfx.Volume) then
            SfxVolSlider:Set(math.floor(Data.Sfx.Volume * 50 + 0.5))
        end
    end
end)

end
