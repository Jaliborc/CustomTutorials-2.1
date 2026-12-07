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
local IsClassic = WOW_PROJECT_ID == WOW_PROJECT_CLASSIC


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

	-- Title
	local content = frame.content or frame
	local title = frame.TitleText or frame.TitleContainer.TitleText
	title:SetText(data.title or frame.data.title)

	-- Content
	local textY = data.textY or 20
	local imageY = data.imageY or 40
	if not IsClassic then
		imageY = max(0, imageY - 24)
	end

	local widget = data.frame
	local widgetY = imageY + (data.image and data.imageH + 12 or 0)
	local width = data.size and data.size[1] or max(IsClassic and 350 or 450,
	              (widget and widget:GetWidth() or 0) + (IsClassic and 24 or 34))

	frame.text:SetPoint('BOTTOM', content, 0, textY + (IsClassic and 30 or 0))
	frame.text:SetFontObject(frame.data.font or GameFontHighlight)
	frame.text:SetWidth(max(1, width - (data.textX or 30) * 2))
	frame.text:SetText(data.text)

	local height = data.size and data.size[2] or max(160,
			(data.height or (data.image and 220 or 100))
			+ (data.image and 42 or 6)
			+ (widget and widget:GetHeight() or 0)
			+ (data.text and frame.text:GetHeight() + textY or 0))

	frame:ClearAllPoints()
	frame:SetPoint(data.point or 'CENTER', data.anchor or UIParent, data.relPoint or data.point or 'CENTER', data.x or 0, data.y or 0)
	frame:SetSize(width, height)
	frame:Show()
	frame.i = i

	-- Image
	if data.image then
		local img = frame.image or content:CreateTexture()
		img:SetPoint('TOP', content, data.imageX or 0, -imageY)
		img:SetSize(data.imageW or 0, data.imageH or 0)
		img:SetTexture(data.image)
		img:Show()

		frame.image = img
	elseif frame.image then
		frame.image:Hide()
	end

	-- Custom Frame
	if frame.widget and frame.widget ~= widget then
		frame.widget:Hide()
	end
	frame.widget = widget

	if widget then
		widget:ClearAllPoints()
		widget:SetParent(content)
		widget:SetPoint('TOP', content, 0, -widgetY)
		widget:Show()
	end

	-- Shine
	if data.shine then
		frame.shine:ClearAllPoints()
		frame.shine:SetParent(data.shine)
		frame.shine:SetPoint('BOTTOMRIGHT', data.shineRight or 0, data.shineBottom or 0)
		frame.shine:SetPoint('TOPLEFT', data.shineLeft or 0, data.shineTop or 0)
		frame.shine:Show()
		frame.flash:Play()
	else
		frame.flash:Stop()
		frame.shine:Hide()
	end

	-- Save
	local sv = frame.data.key or frame.data.savedvariable
	if sv then
		local table = frame.data.key and frame.data.savedvariable or _G
		table[sv] = max(i, table[sv] or 0)
	end

	-- Buttons
	frame.next:SetShown(i < (frame.unlocked or 0))
	frame.prev:SetShown(i > 1)
end

local function NewButton(frame, name, direction)
	local button = CreateFrame('Button', nil, frame, not IsClassic and 'SharedButtonTemplate')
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
		button:SetPoint(direction < 0 and 'BOTTOMLEFT' or 'BOTTOMRIGHT', -4 * direction, 2)
		button:SetHighlightTexture('Interface\\Buttons\\UI-Common-MouseHilight')
		button:SetDisabledTexture(textures:format(name, 'Disabled'))
		button:SetPushedTexture(textures:format(name, 'Down'))
		button:SetNormalTexture(textures:format(name, 'Up'))
		button:SetSize(26, 26)
	else
		button:SetText(label)
		button:SetWidth(max(80, button:GetFontString():GetStringWidth() + 24))
		button:SetPoint(direction < 0 and 'BOTTOMLEFT' or 'BOTTOMRIGHT', 2 - 10 * direction, 6)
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
	frame:HookScript('OnShow', function() PlaySound(SOUNDKIT.TUTORIAL_POPUP) end)
	frame:SetFrameStrata('DIALOG')
	frame:SetClampedToScreen(true)
	frame:EnableMouse(true)
	frame:SetToplevel(true)
	frame:SetWidth(350)
	frame:SetScript('OnHide', function()
		frame.flash:Stop()
		frame.shine:Hide()
	end)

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
		frame.Inset.Bg:SetColorTexture(0,0,0)
	else
		frame.content = CreateFrame('Frame', nil, frame)
		frame.content:SetPoint('TOPLEFT', 4, -60)
		frame.content:SetPoint('BOTTOMRIGHT', -6, 32)

		frame.CloseButton = CreateFrame('Button', nil, frame, 'UIPanelCloseButtonDefaultAnchors')
	end

	local content = frame.content or frame
	local text = content:CreateFontString(nil, nil, 'GameFontHighlight')
	text:SetJustifyH('LEFT')

	local shine = CreateFrame('Frame', nil, UIParent, BackdropTemplateMixin and 'BackdropTemplate')
	shine:SetBackdrop({edgeFile = 'Interface\\TutorialFrame\\UI-TutorialFrame-CalloutGlow', edgeSize = 16})

	local flash = shine:CreateAnimationGroup()
	flash:SetLooping('BOUNCE')

	local step = flash:CreateAnimation('Alpha')
	step:SetDuration(.75)
	step:SetFromAlpha(1)
	step:SetToAlpha(.3)

	for i = 1, shine:GetNumRegions() do
		select(i, shine:GetRegions()):SetBlendMode('ADD')
	end

	frame.text, frame.shine, frame.flash = text, shine, flash
	frame.prev = NewButton(frame, 'Prev', -1)
	frame.next = NewButton(frame, 'Next', 1)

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
