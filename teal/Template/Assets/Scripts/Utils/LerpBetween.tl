-- Copyright (c) 2025 Matteo Grasso
-- 
--     https://github.com/matteogrs/templates.o3de.minimal.action-rpg
-- 
-- Licensed under the Apache License, Version 2.0 (the "License");
-- you may not use this file except in compliance with the License.
-- You may obtain a copy of the License at
-- 
--     http://www.apache.org/licenses/LICENSE-2.0
-- 
-- Unless required by applicable law or agreed to in writing, software
-- distributed under the License is distributed on an "AS IS" BASIS,
-- WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
-- See the License for the specific language governing permissions and
-- limitations under the License.
--

local record LerpBetween
	record Callbacks
		OnTick: function(value: number | Vector3, percent: number)
		OnCompleted: function
		OnCanceled: function
	end

	fromValue: number | Vector3
	toValue: number | Vector3
	isNumber: boolean
	callbacks: Callbacks
	duration: number
	elapsedTime: number
	tickHandler: EBusHandler<TickBus>
end

local mt: metatable<LerpBetween> = { __index = LerpBetween }

function LerpBetween:StartWithDuration(from: number | Vector3, to: number | Vector3, duration: number, callbacks: LerpBetween.Callbacks): LerpBetween
	local instance: LerpBetween = {}
	setmetatable(instance, mt)
	
	instance.fromValue = from
	instance.toValue = to
	instance.isNumber = from is number
	instance.callbacks = callbacks

	instance.duration = duration
	instance.elapsedTime = 0.0

	instance.tickHandler = TickBus.Connect(instance)

	return instance
end

function LerpBetween:StartWithSpeed(from: number | Vector3, to: number | Vector3, speed: number, callbacks: LerpBetween.Callbacks): LerpBetween
	local distance = 0.0
	if from is number then
		distance = Math.Abs((to as number) - (from as number))
	else
		distance = (from as Vector3):GetDistance((to as Vector3))
	end

	local duration = distance / speed

	return self:StartWithDuration(from, to, duration, callbacks)
end

function LerpBetween:OnTick(deltaTime: number, time: ScriptTimePoint)
	self.elapsedTime = self.elapsedTime + deltaTime

	local parameter = Math.Min(self.elapsedTime / self.duration, 1.0)
	local value: number | Vector3 = nil

	if self.isNumber then
		value = Math.Lerp(self.fromValue as number, self.toValue as number, parameter)
	else
		value = (self.fromValue as Vector3):Lerp((self.toValue as Vector3), parameter)
	end

	if self.callbacks.OnTick ~= nil then
		self.callbacks.OnTick(value, parameter)
	end

	if self.elapsedTime > self.duration then
		self.tickHandler:Disconnect()
		self.tickHandler = nil

		if self.callbacks.OnCompleted ~= nil then
			self.callbacks.OnCompleted()
		end
	end
end

function LerpBetween:Cancel()	
	if self.tickHandler ~= nil then
		self.tickHandler:Disconnect()
		self.tickHandler = nil

		if self.callbacks.OnCanceled ~= nil then
			self.callbacks.OnCanceled()
		end
	end
end

return LerpBetween
