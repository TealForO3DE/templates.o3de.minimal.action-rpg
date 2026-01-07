
















local TimeDelay = {}





local mt = { __index = TimeDelay }

function TimeDelay:Start(delay, callback)
   local instance = {}
   setmetatable(instance, mt)

   instance.timer = delay
   instance.callback = callback
   instance.tickHandler = TickBus.Connect(instance)

   return instance
end

function TimeDelay:OnTick(deltaTime, time)
   self.timer = self.timer - deltaTime

   if self.timer < 0.0 then
      self.tickHandler:Disconnect()
      self.tickHandler = nil

      if self.callback ~= nil then
         self.callback()
      end
   end
end

function TimeDelay:Stop()
   if self.tickHandler ~= nil then
      self.tickHandler:Disconnect()
      self.tickHandler = nil
   end
end

return TimeDelay
