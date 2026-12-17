--!strict
-- DialogueManager.luau
-- Lightweight narrative dialogue handler with typewriter effect support

export type DialogueLine = {
	Speaker: string,
	Text: string,
	DelayAfter: number?,
}

local DialogueManager = {}
DialogueManager.__index = DialogueManager

function DialogueManager.new(onLineUpdate: (speaker: string, currentText: string) -> ())
	local self = setmetatable({}, DialogueManager)
	self._onLineUpdate = onLineUpdate
	self._isPlaying = false
	self._skipRequested = false
	return self
end

function DialogueManager:PlaySequence(lines: { DialogueLine }, charsPerSecond: number?)
	if self._isPlaying then
		return
	end
	self._isPlaying = true
	self._skipRequested = false

	local stepDelay = 1 / (charsPerSecond or 35)

	for _, line in ipairs(lines) do
		local fullText = line.Text
		for i = 1, #fullText do
			if self._skipRequested then
				self._onLineUpdate(line.Speaker, fullText)
				self._skipRequested = false
				break
			end
			self._onLineUpdate(line.Speaker, string.sub(fullText, 1, i))
			task.wait(stepDelay)
		end
		task.wait(line.DelayAfter or 1.5)
	end

	self._isPlaying = false
end

function DialogueManager:SkipCurrent()
	if self._isPlaying then
		self._skipRequested = true
	end
end

return DialogueManager
