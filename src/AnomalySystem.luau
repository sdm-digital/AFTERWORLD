--!strict
-- AnomalySystem.luau
-- Modular manager for spatial/interdimensional anomalies in AFTERWORLD

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

export type AnomalyConfig = {
	Id: string,
	Position: Vector3,
	Radius: number,
	Duration: number,
	Intensity: number,
}

local AnomalySystem = {}
AnomalySystem.ActiveAnomalies = {} :: { [string]: AnomalyConfig }

function AnomalySystem.SpawnAnomaly(config: AnomalyConfig): BasePart
	local anchor = Instance.new("Part")
	anchor.Name = "Anomaly_" .. config.Id
	anchor.Shape = Enum.PartType.Ball
	anchor.Size = Vector3.new(1, 1, 1)
	anchor.Position = config.Position
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.Material = Enum.Material.Neon
	anchor.Color = Color3.fromRGB(115, 75, 255)
	anchor.Transparency = 0.35
	anchor.Parent = workspace

	AnomalySystem.ActiveAnomalies[config.Id] = config

	local targetSize = Vector3.new(config.Radius * 2, config.Radius * 2, config.Radius * 2)
	local expandTween = TweenService:Create(
		anchor,
		TweenInfo.new(1.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out),
		{ Size = targetSize }
	)
	expandTween:Play()

	if config.Duration > 0 then
		task.delay(config.Duration, function()
			AnomalySystem.RemoveAnomaly(config.Id, anchor)
		end)
	end

	return anchor
end

function AnomalySystem.RemoveAnomaly(id: string, instance: BasePart?)
	AnomalySystem.ActiveAnomalies[id] = nil
	if instance and instance.Parent then
		local shrinkTween = TweenService:Create(
			instance,
			TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
			{ Size = Vector3.new(0.1, 0.1, 0.1), Transparency = 1 }
		)
		shrinkTween:Play()
		shrinkTween.Completed:Wait()
		instance:Destroy()
	end
end

return AnomalySystem
