--[[
Copyright 2010-2026 João Cardoso
CustomTutorials is distributed under the terms of the GNU General Public License (or the Lesser GPL).
This file is part of CustomTutorials.

CustomTutorials is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

CustomTutorials is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with CustomTutorials. If not, see <http://www.gnu.org/licenses/>.
--]]

local Lib = LibStub:NewLibrary('CustomTutorials-2.1', 16)
if Lib then
	Lib.numFrames = Lib.numFrames or 1
	Lib.frames = Lib.frames or {}
else
	return
end

local Embeds = {'RegisterTutorials', 'TriggerTutorial', 'ResetTutorials', 'GetTutorials'}
local IsClassic = WOW_PROJECT_ID ~= WOW_PROJECT_MAINLINE and WOW_PROJECT_ID ~= 18


--[[ Internal Logic ]]--

local function UpdateFrame(frame, i)
	local data = frame.data[i]
	if not data then
		return
	end

	-- Callback
	if frame.data.onShow then
		frame.data.onShow(frame.data, i)
	end

	-- Text
	local widget = data.frame
	local textY = data.textY or 20
	local width = data.size and data.size[1] or max(IsClassic and 350 or 450,
	              (widget and widget:GetWidth() or 0) + (IsClassic and 24 or 34))

	frame.Text:SetPoint('BOTTOM', frame.Content, 0, textY + (IsClassic and 30 or 0))
	frame.Text:SetFontObject(data.font or frame.data.font or GameFontHighlight)
	frame.Text:SetWidth(max(1, width - (data.textX or 30) * 2))
	frame.Text:SetText(data.text)

	-- Image
	local imageY = max(0, (data.imageY or 40) - (IsClassic and 0 or 24))
	if data.image then
		local img = frame.image or frame.Content:CreateTexture()
		img:SetPoint('TOP', frame.Content, data.imageX or 0, -imageY)
		img:SetSize(data.imageW or 0, data.imageH or 0)
		img:SetTexture(data.image)
		img:Show()

		frame.image = img
	elseif frame.image then
		frame.image:Hide()
	end

	-- Custom Content
	if widget then
		widget:ClearAllPoints()
		widget:SetParent(frame.Content)
		widget:Show()

		if data.image then
			widget:SetPoint('TOP', frame.image, 'BOTTOM', -(data.imageX or 0), -12)
		else
			widget:SetPoint('TOP', frame.Content, 0, -imageY)
		end
	end

	if frame.widget and frame.widget ~= widget then
		frame.widget:Hide()
	end
	frame.widget = widget

	-- Bottom Bar
	local flat = frame.data.flat
	local buttonY = IsClassic and 2 or flat and 6 or 5

	frame.PageNumber:SetFormattedText('%d of %d', i, #frame.data)
	frame.Next:SetPoint('BOTTOMRIGHT', frame, IsClassic and -4 or flat and -8 or -6, buttonY)
	frame.Prev:SetPoint('BOTTOMLEFT', frame, IsClassic and 4 or flat and 12 or 10, buttonY)
	frame.Next:SetShown(i < (frame.unlocked or 0))
	frame.Prev:SetShown(i > 1)

	-- Frame
	local baseHeight = data.height
		or (IsClassic and (data.image and 220 or 100)
			or (data.image and 252 or 86))

	local height = data.size and data.size[2] or max(data.height or 160,
		baseHeight + (widget and widget:GetHeight() or 0)
		           + (data.text and frame.Text:GetHeight() + textY or 0))

	local position = {
		point = data.point or 'CENTER',
		anchor = data.anchor or UIParent,
		relPoint = data.relPoint or data.point or 'CENTER',
		x = data.x or 0, y = data.y or 0}

	if not frame.pagePosition or not tCompare(position, frame.pagePosition) then
		frame:ClearAllPoints()
		frame:SetPoint(position.point, position.anchor, position.relPoint, position.x, position.y)
	end

	frame.TitleContainer.TitleText:SetText(data.title or frame.data.title)
	frame.Inset:SetShown(IsClassic or not flat)
	frame.pagePosition = position
	frame:SetSize(width, height)
	frame:Show()
	frame.i = i

	-- Shine
	if data.shine then
		frame.Shine:ClearAllPoints()
		frame.Shine:SetParent(data.shine)
		frame.Shine:SetPoint('BOTTOMRIGHT', data.shineRight or 0, data.shineBottom or 0)
		frame.Shine:SetPoint('TOPLEFT', data.shineLeft or 0, data.shineTop or 0)
		frame.Shine:Show()
		frame.Flash:Play()
	else
		frame.Flash:Stop()
		frame.Shine:Hide()
	end

	-- Save
	local sv = frame.data.key or frame.data.savedvariable
	if sv then
		local table = frame.data.key and frame.data.savedvariable or _G
		table[sv] = max(i, table[sv] or 0)
	end
end

local function NewButton(frame, name, direction)
	local template = not IsClassic and 'SharedButtonTemplate'
	local button = CreateFrame('Button', nil, frame.Content, template)
	local label = _G[strupper(name)]

	if IsClassic then
		local text = button:CreateFontString(nil, nil, 'GameFontHighlightSmall')
		text:SetText(label)

		if direction < 0 then
			text:SetPoint('LEFT', button, 'RIGHT', 4, 0)
		else
			text:SetPoint('RIGHT', button, 'LEFT', -4, 0)
		end

		local textures = 'Interface\\Buttons\\UI-SpellbookIcon-%sPage-%s'
		button:SetHighlightTexture('Interface\\Buttons\\UI-Common-MouseHilight')
		button:SetDisabledTexture(textures:format(name, 'Disabled'))
		button:SetPushedTexture(textures:format(name, 'Down'))
		button:SetNormalTexture(textures:format(name, 'Up'))
		button:SetSize(26, 26)
	else
		button:SetText(label)
		button:SetWidth(max(80, button:GetFontString():GetStringWidth() + 24))
	end

	button:SetScript('OnClick', function()
		PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
		UpdateFrame(frame, frame.i + direction)
	end)

	return button
end

local function NewFrame()
	local template = IsClassic and 'ButtonFrameTemplate' or 'DefaultPanelFlatTemplate'
	local frame = CreateFrame('Frame', 'CustomTutorials'..Lib.numFrames, UIParent, template)
	frame:HookScript('OnShow', function() PlaySound(39517) end)
	frame:SetFrameStrata('DIALOG')
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetToplevel(true)
	frame:SetMovable(true)
	frame:SetWidth(350)
	frame:SetScript('OnHide', function()
		frame:StopMovingOrSizing()
		frame.Flash:Stop()
		frame.Shine:Hide()
	end)

	frame.TitleContainer:SetScript('OnDragStop', function() frame:StopMovingOrSizing() end)
	frame.TitleContainer:SetScript('OnDragStart', function() frame:StartMoving() end)
	frame.TitleContainer:RegisterForDrag('LeftButton')
	frame.TitleContainer:EnableMouse(true)

	if IsClassic then
		local header = frame.NineSlice or frame
		local left = header:CreateTexture(nil, 'OVERLAY', nil, 5)
		local middle = header:CreateTexture(nil, 'OVERLAY', nil, 5)
		local right = header:CreateTexture(nil, 'OVERLAY', nil, 5)
		for _, slice in ipairs({left, middle, right}) do
			slice:SetTexture('Interface\\TutorialFrame\\UI-Tutorial-Frame')
			slice:SetHeight(80)
		end

		left:SetTexCoord(1/512, 80/512, 1/512, 80/512)
		left:SetPoint('TOPLEFT', -13, 13)
		left:SetWidth(79)

		right:SetTexCoord(330/512, 364/512, 1/512, 80/512)
		right:SetPoint('TOPRIGHT', 0, 13)
		right:SetWidth(34)

		middle:SetTexCoord(80/512, 330/512, 1/512, 80/512)
		middle:SetPoint('TOPLEFT', left, 'TOPRIGHT')
		middle:SetPoint('TOPRIGHT', right, 'TOPLEFT')

		frame.Inset:SetPoint('TOPLEFT', 4, -23)
		frame.Content = frame
	else
		frame.CloseButton = CreateFrame('Button', nil, frame, 'UIPanelCloseButtonDefaultAnchors')
		frame.Inset = CreateFrame('Frame', nil, frame, 'InsetFrameTemplate')
		frame.Inset:SetPoint('BOTTOMRIGHT', -6, 32)
		frame.Inset:SetPoint('TOPLEFT', 6, -26)

		local footer = frame.Inset:CreateTexture(nil, 'BACKGROUND')
		footer:SetTexture('Interface\\FrameGeneral\\UI-Background-Rock', 'REPEAT', 'REPEAT')
		footer:SetPoint('TOPLEFT', frame.Inset, 'BOTTOMLEFT')
		footer:SetPoint('BOTTOMRIGHT', frame, -6, 6)
		footer:SetHorizTile(true)
		footer:SetVertTile(true)

		frame.Content = CreateFrame('Frame', nil, frame)
		frame.Content:SetPoint('BOTTOMRIGHT', -6, 44)
		frame.Content:SetPoint('TOPLEFT', 4, -42)
		frame.Content:Raise()
	end

	local text = frame.Content:CreateFontString(nil, nil, 'GameFontHighlight')
	text:SetJustifyH('LEFT')

	local shine = CreateFrame('Frame', nil, UIParent, BackdropTemplateMixin and 'BackdropTemplate')
	shine:SetBackdrop{edgeFile = 'Interface\\TutorialFrame\\UI-TutorialFrame-CalloutGlow', edgeSize = 16}

	local flash = shine:CreateAnimationGroup()
	flash:SetLooping('BOUNCE')

	local step = flash:CreateAnimation('Alpha')
	step:SetDuration(.75)
	step:SetFromAlpha(1)
	step:SetToAlpha(.3)

	for i = 1, shine:GetNumRegions() do
		select(i, shine:GetRegions()):SetBlendMode('ADD')
	end

	frame.Text, frame.Shine, frame.Flash = text, shine, flash
	frame.Inset.Bg:SetColorTexture(0, 0, 0, 1)
	frame.PageNumber = frame.Content:CreateFontString(nil, 'OVERLAY', 'GameFontHighlightSmall')
	frame.PageNumber:SetPoint('CENTER', frame, 'BOTTOM', 0, IsClassic and 15 or 17)
	frame.Prev = NewButton(frame, 'Prev', -1)
	frame.Next = NewButton(frame, 'Next', 1)

	Lib.numFrames = Lib.numFrames + 1
	return frame
end


--[[ Public API ]]--

function Lib:RegisterTutorials(data)
	assert(type(data) == 'table', 'RegisterTutorials: 2nd arg must be a table', 2)
	assert(self, 'RegisterTutorials: 1st arg was not provided', 2)

	if not Lib.frames[self] then
		Lib.frames[self] = NewFrame()
	end

	Lib.frames[self].data = data
end

function Lib:TriggerTutorial(index, maxAdvance)
	assert(type(index) == 'number', 'TriggerTutorial: 2nd arg must be a number', 2)
	assert(self, 'RegisterTutorials: 1st arg was not provided', 2)

	local frame = Lib.frames[self]
	if frame then
		local sv = frame.data.key or frame.data.savedvariable
		local table = frame.data.key and frame.data.savedvariable or _G
		local last = sv and table[sv] or 0

		if index > last then
			frame.unlocked = index
			UpdateFrame(frame, (maxAdvance == true or not sv) and index or last + (maxAdvance or 1))
		end
	end
end

function Lib:ResetTutorials()
	assert(self, 'RegisterTutorials: 1st arg was not provided', 2)

	local frame = Lib.frames[self]
	if frame then
		local sv = frame.data.key or frame.data.savedvariable
		if sv then
			local table = frame.data.key and frame.data.savedvariable or _G
			table[sv] = false
		end

		frame.pagePosition = nil
		frame:Hide()
	end
end

function Lib:GetTutorials()
	return self and Lib.frames[self] and Lib.frames[self].data
end

function Lib:Embed(object)
	for _,k in ipairs(Embeds) do
		object[k] = self[k]
	end
end
