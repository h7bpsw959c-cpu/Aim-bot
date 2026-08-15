-- من صنع tik@.l64
-- Body Aimbot + Red ESP

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

local AIM_ENABLED = true
local AIM_RANGE = 1000
local AIM_FOV = 250
local ESP_COLOR = Color3.fromRGB(255, 0, 0)

local function getBodyPart(character)
	return character:FindFirstChild("UpperTorso")
		or character:FindFirstChild("Torso")
		or character:FindFirstChild("HumanoidRootPart")
end

local function getWeapon(player)
	local character = player.Character
	if not character then
		return "None", "Unknown"
	end

	for _, obj in ipairs(character:GetChildren()) do
		if obj:IsA("Tool") then
			return obj.Name, tostring(obj:GetAttribute("Rarity") or "Unknown")
		end
	end

	return "None", "Unknown"
end

local function createESP(player)
	if player == LocalPlayer then return end

	local line = Drawing.new("Line")
	line.Color = ESP_COLOR
	line.Thickness = 2

	local text = Drawing.new("Text")
	text.Color = ESP_COLOR
	text.Size = 13
	text.Center = true
	text.Outline = true

	RunService.RenderStepped:Connect(function()
		local character = player.Character
		local part = character and getBodyPart(character)

		if not part then
			line.Visible = false
			text.Visible = false
			return
		end

		local pos, visible = Camera:WorldToViewportPoint(part.Position)

		if visible and pos.Z > 0 then
			line.From = Vector2.new(
				Camera.ViewportSize.X / 2,
				Camera.ViewportSize.Y
			)
			line.To = Vector2.new(pos.X, pos.Y)
			line.Visible = true

			local weapon, rarity = getWeapon(player)
			local distance = math.floor(
				(Camera.CFrame.Position - part.Position).Magnitude
			)

			text.Position = Vector2.new(pos.X, pos.Y - 55)
			text.Text =
				player.Name ..
				"\nWeapon: " .. weapon ..
				"\nRarity: " .. rarity ..
				"\nDistance: " .. distance .. "m"

			text.Visible = true
		else
			line.Visible = false
			text.Visible = false
		end
	end)
end

local function getClosestBody()
	local closest
	local closestDistance = AIM_FOV

	local center = Vector2.new(
		Camera.ViewportSize.X / 2,
		Camera.ViewportSize.Y / 2
	)

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character then
			local humanoid =
				player.Character:FindFirstChildOfClass("Humanoid")
			local part = getBodyPart(player.Character)

			if humanoid and humanoid.Health > 0 and part then
				local distance =
					(Camera.CFrame.Position - part.Position).Magnitude

				if distance <= AIM_RANGE then
					local screenPos, visible =
						Camera:WorldToViewportPoint(part.Position)

					if visible and screenPos.Z > 0 then
						local screenDistance =
							(Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude

						if screenDistance < closestDistance then
							closestDistance = screenDistance
							closest = part
						end
					end
				end
			end
		end
	end

	return closest
end

for _, player in ipairs(Players:GetPlayers()) do
	createESP(player)
end

Players.PlayerAdded:Connect(createESP)

RunService.RenderStepped:Connect(function()
	if not AIM_ENABLED then return end

	local target = getClosestBody()

	if target then
		Camera.CFrame = CFrame.lookAt(
			Camera.CFrame.Position,
			target.Position
		)
	end
end)
