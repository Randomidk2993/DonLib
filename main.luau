-- DonLib - a lightweight UI library for Roblox
-- Usage: local Lib = loadstring(game:HttpGet("..."))()
--        local Gui = Lib("My Hub")
--        local tab = Gui:CreateTab("Tab")
--        tab:CreateButton("Print", function() print("Hello") end)
--        tab:CreateSlider("Speed", 10, 200, 50, function(v) print(v) end)
--        tab:CreateToggle("Fly", false, function(state) print(state) end)

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local DonLib = {}
DonLib.__index = DonLib

-- Internal helper to create rounded corners
local function applyCorner(parent, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = parent
end

-- Build the base GUI structure
function DonLib.new(title)
	local self = setmetatable({}, DonLib)
	self.Title = title or "Hub"
	self.Tabs = {}
	self.CurrentTab = nil
	self.MinimizedConnection = nil

	-- Create ScreenGui
	self.Gui = Instance.new("ScreenGui")
	self.Gui.Name = "DonLib"
	self.Gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	self.Gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	-- Main window
	self.Main = Instance.new("Frame")
	self.Main.Name = "Main"
	self.Main.BackgroundColor3 = Color3.fromRGB(33, 33, 33)
	self.Main.BorderSizePixel = 0
	self.Main.ClipsDescendants = true
	self.Main.Position = UDim2.new(0.289, 0, 0.301, 0)
	self.Main.Size = UDim2.new(0, 524, 0, 310)
	self.Main.Parent = self.Gui
	applyCorner(self.Main, 9)

	-- Background image
	local BackgroundImage = Instance.new("ImageLabel")
	BackgroundImage.Name = "BackgroundImage"
	BackgroundImage.BackgroundTransparency = 1
	BackgroundImage.BorderSizePixel = 0
	BackgroundImage.Position = UDim2.new(0.1718, 0, 0.1097, 0)
	BackgroundImage.Size = UDim2.new(0, 434, 0, 276)
	BackgroundImage.Image = "rbxassetid://89415043814572"
	BackgroundImage.Parent = self.Main
	applyCorner(BackgroundImage, 9)

	-- Top bar (draggable area)
	self.TopBar = Instance.new("Frame")
	self.TopBar.Name = "TopBar"
	self.TopBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	self.TopBar.BorderSizePixel = 0
	self.TopBar.Size = UDim2.new(1, 0, 0, 41)
	self.TopBar.Parent = self.Main
	applyCorner(self.TopBar, 9)

	-- Title label
	self.PanelName = Instance.new("TextLabel")
	self.PanelName.Name = "PanelName"
	self.PanelName.BackgroundTransparency = 1
	self.PanelName.BorderSizePixel = 0
	self.PanelName.Position = UDim2.new(0.067, 0, 0.025, 0)
	self.PanelName.Size = UDim2.new(0, 98, 0, 24)
	self.PanelName.Font = Enum.Font.Unknown
	self.PanelName.Text = self.Title
	self.PanelName.TextColor3 = Color3.fromRGB(255, 255, 255)
	self.PanelName.TextScaled = true
	self.PanelName.TextSize = 14
	self.PanelName.TextXAlignment = Enum.TextXAlignment.Left
	self.PanelName.ZIndex = 4
	self.PanelName.Parent = self.Main

	-- Window controls
	self.CloseButton = Instance.new("ImageButton")
	self.CloseButton.Name = "CloseButton"
	self.CloseButton.BackgroundTransparency = 1
	self.CloseButton.BorderSizePixel = 0
	self.CloseButton.Position = UDim2.new(0.93, 0, 0.031, 0)
	self.CloseButton.Size = UDim2.new(0, 21, 0, 21)
	self.CloseButton.Image = "rbxassetid://116701844988455"
	self.CloseButton.Parent = self.Main

	self.MinimizeButton = Instance.new("ImageButton")
	self.MinimizeButton.Name = "MinimizeButton"
	self.MinimizeButton.BackgroundTransparency = 1
	self.MinimizeButton.BorderSizePixel = 0
	self.MinimizeButton.Position = UDim2.new(0.796, 0, 0.035, 0)
	self.MinimizeButton.Size = UDim2.new(0, 22, 0, 18)
	self.MinimizeButton.Image = "rbxassetid://76189297663167"
	self.MinimizeButton.Parent = self.Main

	self.MaximizeButton = Instance.new("ImageButton")
	self.MaximizeButton.Name = "MaximizeButton"
	self.MaximizeButton.BackgroundTransparency = 1
	self.MaximizeButton.BorderSizePixel = 0
	self.MaximizeButton.Position = UDim2.new(0.865, 0, 0.041, 0)
	self.MaximizeButton.Size = UDim2.new(0, 17, 0, 15)
	self.MaximizeButton.Image = "rbxassetid://86455294426466"
	self.MaximizeButton.Parent = self.Main

	-- Pane icon (left of title)
	local PaneImage = Instance.new("ImageLabel")
	PaneImage.BackgroundTransparency = 1
	PaneImage.BorderSizePixel = 0
	PaneImage.Position = UDim2.new(0.0086, 0, 0.031, 0)
	PaneImage.Size = UDim2.new(0, 23, 0, 21)
	PaneImage.Image = "rbxassetid://133600647523576"
	PaneImage.Parent = self.Main

	-- Side bar (tab list)
	self.SideBar = Instance.new("Frame")
	self.SideBar.Name = "SideBar"
	self.SideBar.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
	self.SideBar.BorderSizePixel = 0
	self.SideBar.ClipsDescendants = true
	self.SideBar.Position = UDim2.new(0, 0, 0, 41)
	self.SideBar.Size = UDim2.new(0, 133, 0, 269)
	self.SideBar.Parent = self.Main
	applyCorner(self.SideBar, 9)

	-- Tabs container inside side bar
	self.TabsContainer = Instance.new("Frame")
	self.TabsContainer.Name = "Tabs"
	self.TabsContainer.BackgroundTransparency = 1
	self.TabsContainer.BorderSizePixel = 0
	self.TabsContainer.Position = UDim2.new(0, 0, 0.072, 0)
	self.TabsContainer.Size = UDim2.new(1, 0, 0, 256)
	self.TabsContainer.Parent = self.SideBar

	local UIListLayout = Instance.new("UIListLayout")
	UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	UIListLayout.Padding = UDim.new(0, 5)
	UIListLayout.Parent = self.TabsContainer

	-- Content area (right side of side bar)
	self.ContentContainer = Instance.new("Frame")
	self.ContentContainer.Name = "Content"
	self.ContentContainer.BackgroundTransparency = 1
	self.ContentContainer.BorderSizePixel = 0
	self.ContentContainer.ClipsDescendants = true
	self.ContentContainer.Position = UDim2.new(0, 133, 0, 41)
	self.ContentContainer.Size = UDim2.new(1, -133, 1, -41)
	self.ContentContainer.Parent = self.Main

	-- Resize handle
	self.ResizeButton = Instance.new("ImageButton")
	self.ResizeButton.Name = "ResizeButton"
	self.ResizeButton.BackgroundTransparency = 1
	self.ResizeButton.BorderSizePixel = 0
	self.ResizeButton.Position = UDim2.new(0.706, 0, 0.681, 0)
	self.ResizeButton.Rotation = -180
	self.ResizeButton.Size = UDim2.new(0, 19, 0, 20)
	self.ResizeButton.Image = "rbxassetid://97230206297272"
	self.ResizeButton.Parent = self.Gui

	-- Connect events
	self:_connectEvents()

	return self
end

-- Set up interactivity (drag, resize, minimize, close)
function DonLib:_connectEvents()
	local main = self.Main
	local gui = self.Gui
	local dragging = false
	local dragInput, dragStart, startPos
	local resizing = false
	local resizeInput, resizeStart, startSize
	local minimizedConnection = nil

	-- Drag window by top bar
	self.TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = main.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)
	self.TopBar.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			local newX = math.clamp(startPos.X.Offset + delta.X, 0, workspace.CurrentCamera.ViewportSize.X - main.AbsoluteSize.X)
			local newY = math.clamp(startPos.Y.Offset + delta.Y, 0, workspace.CurrentCamera.ViewportSize.Y - main.AbsoluteSize.Y)
			main.Position = UDim2.new(0, newX, 0, newY)
		end
		if resizing and input == resizeInput then
			local delta = input.Position - resizeStart
			local newWidth = math.clamp(startSize.X.Offset + delta.X, 400, 800)
			local newHeight = math.clamp(startSize.Y.Offset + delta.Y, 250, 600)
			-- Smooth tweening on resize
			local tween = TweenService:Create(main, TweenInfo.new(0.05, Enum.EasingStyle.Quad), {Size = UDim2.new(0, newWidth, 0, newHeight)})
			tween:Play()
		end
	end)

	-- Resize button
	self.ResizeButton.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStart = input.Position
			startSize = main.Size
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					resizing = false
				end
			end)
		end
	end)
	self.ResizeButton.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			resizeInput = input
		end
	end)

	-- Close button (destroy the GUI)
	self.CloseButton.MouseButton1Click:Connect(function()
		gui:Destroy()
	end)

	-- Minimize button (hide and listen for left ctrl to restore)
	self.MinimizeButton.MouseButton1Click:Connect(function()
		main.Visible = false
		if not minimizedConnection then
			minimizedConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
				if not gameProcessed and input.KeyCode == Enum.KeyCode.LeftControl then
					main.Visible = true
					if minimizedConnection then
						minimizedConnection:Disconnect()
						minimizedConnection = nil
					end
				end
			end)
		end
	end)
end

-- Create a new tab
function DonLib:CreateTab(name)
	if self.CurrentTab == nil then
		self.CurrentTab = name -- first tab becomes default
	end

	-- Tab button in side bar
	local tabFrame = Instance.new("Frame")
	tabFrame.BackgroundTransparency = 1
	tabFrame.BorderSizePixel = 0
	tabFrame.Size = UDim2.new(1, -8, 0, 33)
	tabFrame.Parent = self.TabsContainer

	local tabButton = Instance.new("TextButton")
	tabButton.Name = "TabButton"
	tabButton.BackgroundTransparency = 1
	tabButton.BorderSizePixel = 0
	tabButton.Position = UDim2.new(0.24, 0, 0.09, 0)
	tabButton.Size = UDim2.new(0, 92, 0, 26)
	tabButton.Font = Enum.Font.Unknown
	tabButton.Text = name
	tabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	tabButton.TextSize = 20
	tabButton.Parent = tabFrame

	local tabImage = Instance.new("ImageLabel")
	tabImage.BackgroundTransparency = 1
	tabImage.BorderSizePixel = 0
	tabImage.Position = UDim2.new(0.08, 0, 0.18, 0)
	tabImage.Size = UDim2.new(0, 20, 0, 19)
	tabImage.Image = "rbxassetid://102011622981493"
	tabImage.Parent = tabFrame

	-- Content frame for this tab
	local content = Instance.new("Frame")
	content.Name = name .. "Comp"
	content.BackgroundTransparency = 1
	content.BorderSizePixel = 0
	content.Size = UDim2.new(1, 0, 1, 0)
	content.Visible = false
	content.Parent = self.ContentContainer

	-- Create the three columns (Left, Middle, Right)
	local left = Instance.new("Frame")
	left.BackgroundTransparency = 1
	left.BorderSizePixel = 0
	left.Size = UDim2.new(0.292, 0, 1, 0)
	left.Parent = content

	local middle = Instance.new("Frame")
	middle.BackgroundTransparency = 1
	middle.BorderSizePixel = 0
	middle.Position = UDim2.new(0.292, 0, 0, 0)
	middle.Size = UDim2.new(0.363, 0, 1, 0)
	middle.Parent = content

	local right = Instance.new("Frame")
	right.BackgroundTransparency = 1
	right.BorderSizePixel = 0
	right.Position = UDim2.new(0.655, 0, 0, 0)
	right.Size = UDim2.new(0.345, 0, 1, 0)
	right.Parent = content

	-- Add UIListLayout to middle column for automatic stacking
	local list = Instance.new("UIListLayout")
	list.HorizontalAlignment = Enum.HorizontalAlignment.Center
	list.SortOrder = Enum.SortOrder.LayoutOrder
	list.Padding = UDim.new(0, 5)
	list.Parent = middle

	-- Store tab data
	local tabData = {
		Name = name,
		Frame = tabFrame,
		Content = content,
		Left = left,
		Middle = middle,
		Right = right,
		MiddleList = list
	}
	table.insert(self.Tabs, tabData)

	-- Click handler to switch tabs
	tabButton.MouseButton1Click:Connect(function()
		self:SwitchTab(name)
	end)

	-- If this is the first tab, show it by default
	if #self.Tabs == 1 then
		self:SwitchTab(name)
	end

	-- Return a tab object with element creation methods
	return {
		CreateButton = function(text, callback)
			self:_createButton(tabData, text, callback)
		end,
		CreateSlider = function(text, min, max, default, callback)
			self:_createSlider(tabData, text, min, max, default, callback)
		end,
		CreateToggle = function(text, default, callback)
			self:_createToggle(tabData, text, default, callback)
		end
	}
end

-- Switch visible tab
function DonLib:SwitchTab(name)
	for _, tab in ipairs(self.Tabs) do
		tab.Content.Visible = (tab.Name == name)
	end
	self.CurrentTab = name
end

-- Button element
function DonLib:_createButton(tab, text, callback)
	local buttonFrame = Instance.new("Frame")
	buttonFrame.BackgroundColor3 = Color3.fromRGB(49, 49, 49)
	buttonFrame.BackgroundTransparency = 0.2
	buttonFrame.BorderSizePixel = 0
	buttonFrame.Size = UDim2.new(0, 130, 0, 33)
	buttonFrame.Parent = tab.Middle
	applyCorner(buttonFrame, 9)

	local btn = Instance.new("TextButton")
	btn.BackgroundTransparency = 1
	btn.BorderSizePixel = 0
	btn.Position = UDim2.new(0.034, 0, 0, 0)
	btn.Size = UDim2.new(0, 125, 0, 32)
	btn.Font = Enum.Font.Unknown
	btn.Text = text
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.TextSize = 20
	btn.Parent = buttonFrame

	local img = Instance.new("ImageLabel")
	img.BackgroundTransparency = 1
	img.BorderSizePixel = 0
	img.Position = UDim2.new(0.034, 0, 0.18, 0)
	img.Size = UDim2.new(0, 20, 0, 19)
	img.Image = "rbxassetid://102011622981493"
	img.Parent = buttonFrame

	btn.MouseButton1Click:Connect(function()
		callback()
	end)
end

-- Slider element
function DonLib:_createSlider(tab, text, min, max, default, callback)
	local sliderFrame = Instance.new("Frame")
	sliderFrame.BackgroundTransparency = 1
	sliderFrame.BorderSizePixel = 0
	sliderFrame.Size = UDim2.new(0, 130, 0, 30)
	sliderFrame.Parent = tab.Middle

	local display = Instance.new("TextLabel")
	display.BackgroundTransparency = 1
	display.BorderSizePixel = 0
	display.Size = UDim2.new(1, 0, 0, 11)
	display.Font = Enum.Font.Unknown
	display.Text = tostring(default)
	display.TextColor3 = Color3.fromRGB(255, 255, 255)
	display.TextSize = 14
	display.TextXAlignment = Enum.TextXAlignment.Right
	display.Parent = sliderFrame

	local bar = Instance.new("Frame")
	bar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	bar.BorderSizePixel = 0
	bar.Position = UDim2.new(0, 0, 0.367, 0)
	bar.Size = UDim2.new(1, -7, 0, 9)
	bar.Parent = sliderFrame
	applyCorner(bar, 9)

	local fill = Instance.new("Frame")
	fill.BackgroundColor3 = Color3.fromRGB(135, 255, 116)
	fill.BorderSizePixel = 0
	fill.Position = UDim2.new(0, 0, 0.367, 0)
	fill.Size = UDim2.new(0, 0, 0, 9) -- will be set by script
	fill.Parent = sliderFrame
	applyCorner(fill, 9)

	local function update(value)
		local percent = (value - min) / (max - min)
		fill.Size = UDim2.new(percent, 0, 0, 9)
		display.Text = tostring(value)
		callback(value)
	end

	-- Drag detection on the bar
	local dragging = false
	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			local relX = (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X
			local newValue = min + (max - min) * math.clamp(relX, 0, 1)
			update(math.floor(newValue + 0.5))
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = false
		end
	end)
	bar.InputChanged:Connect(function(input)
		if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
			local relX = math.clamp((input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1)
			local newValue = min + (max - min) * relX
			update(math.floor(newValue + 0.5))
		end
	end)

	-- Set default value
	update(default)
end

-- Toggle element
function DonLib:_createToggle(tab, text, default, callback)
	local toggleFrame = Instance.new("Frame")
	toggleFrame.BackgroundColor3 = Color3.fromRGB(52, 52, 52)
	toggleFrame.BorderSizePixel = 0
	toggleFrame.Size = UDim2.new(0, 91, 0, 28)
	toggleFrame.Parent = tab.Middle
	applyCorner(toggleFrame, 30)

	local colorFrame = Instance.new("Frame")
	colorFrame.BorderSizePixel = 0
	colorFrame.Position = UDim2.new(0.044, 0, 0.082, 0)
	colorFrame.Size = UDim2.new(0, 81, 0, 23)
	colorFrame.Parent = toggleFrame
	applyCorner(colorFrame, 30)

	local knob = Instance.new("ImageButton")
	knob.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
	knob.BorderSizePixel = 0
	knob.Position = UDim2.new(0, 4, 0.5, -8.5) -- vertically centered
	knob.Size = UDim2.new(0, 18, 0, 17)
	knob.Image = "rbxasset://textures/ui/GuiImagePlaceholder.png"
	knob.ImageTransparency = 1
	knob.Parent = colorFrame
	applyCorner(knob, 30)

	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.BorderSizePixel = 0
	label.Position = UDim2.new(0.055, 0, 0.071, 0)
	label.Size = UDim2.new(0, 86, 0, 22)
	label.Font = Enum.Font.Unknown
	label.Text = text
	label.TextColor3 = Color3.fromRGB(255, 255, 255)
	label.TextScaled = true
	label.TextSize = 14
	label.Parent = toggleFrame

	local isOn = default
	local function setState(state)
		isOn = state
		if state then
			colorFrame.BackgroundColor3 = Color3.fromRGB(81, 156, 0)
			knob.BackgroundColor3 = Color3.fromRGB(42, 221, 23)
			knob:TweenPosition(UDim2.new(1, -22, 0.5, -8.5), "Out", "Quad", 0.25)
		else
			colorFrame.BackgroundColor3 = Color3.fromRGB(156, 0, 0)
			knob.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
			knob:TweenPosition(UDim2.new(0, 4, 0.5, -8.5), "Out", "Quad", 0.25)
		end
		callback(state)
	end

	-- Tap anywhere on the toggle to change state
	toggleFrame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			setState(not isOn)
		end
	end)

	-- Set initial state
	setState(default)
end

return DonLib.new
