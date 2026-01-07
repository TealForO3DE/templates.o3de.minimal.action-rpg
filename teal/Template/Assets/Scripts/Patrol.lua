
















local TimeDelay = require('Assets.Scripts.Utils.TimeDelay')



























local Patrol =
{
   Properties =
{
      Points =
{
         Vector3(0.0, 0.0, 0.0),
      },

      Events =
{
         HealthNotificationEvents = ScriptEventsAssetRef(),
         MoveRequestEvents = ScriptEventsAssetRef(),
         MoveNotificationEvents = ScriptEventsAssetRef(),
      },
   },
}

function Patrol:OnActivate()
   self.healthHandler = HealthNotificationEvents.Connect(self, self.entityId)
   self.moveHandler = MoveNotificationEvents.Connect(self, self.entityId)

   self.timer = TimeDelay:Start(1.0, function() self:OnSpawn() end)
end

function Patrol:OnSpawn()
   self.pointIndex = 0

   local firstPointPosition = self.Properties.Points[1]
   CharacterControllerRequestBus.Event.SetBasePosition(self.entityId, firstPointPosition)

   self:OnMoveEnd()
end

function Patrol:OnMoveEnd()
   self.pointIndex = (self.pointIndex + 1) % #self.Properties.Points

   local nextPointPosition = self.Properties.Points[1 + self.pointIndex]
   MoveRequestEvents.Event.MoveToward(self.entityId, nextPointPosition)
end

function Patrol:OnDeactivate()
   self.moveHandler:Disconnect()
   self.healthHandler:Disconnect()
end

return Patrol
