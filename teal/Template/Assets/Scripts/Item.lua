




































local Item =
{
   Properties =
{
      Events =
{
         HealthRequestEvents = ScriptEventsAssetRef(),
      },
   },
}

function Item:OnActivate()
   self.physicsHandler = RigidBodyNotificationBus.Connect(self, self.entityId)
end

function Item:OnPhysicsEnabled(entityId)
   self.triggerHandler = SimulatedBody.GetOnTriggerEnterEvent(entityId)

   self.triggerHandler:Connect(function(bodyHandle, triggerEvent) self:OnTriggerEnter(triggerEvent) end)
end

function Item:OnTriggerEnter(triggerEvent)
   local otherId = triggerEvent:GetOtherEntityId()

   local isPlayer = TagComponentRequestBus.Event.HasTag(otherId, Crc32("Player"))
   if isPlayer then
      HealthRequestEvents.Event.IncreaseHealth(otherId)

      local containerId = TransformBus.Event.GetParentId(self.entityId)
      GameEntityContextRequestBus.Broadcast.DestroyGameEntityAndDescendants(containerId)
   end
end

function Item:OnDeactivate()
   self.physicsHandler:Disconnect()
end

return Item
