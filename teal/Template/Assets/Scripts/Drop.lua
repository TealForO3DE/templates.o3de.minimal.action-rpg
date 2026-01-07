






































local Drop =
{
   Properties =
{
      ItemPrefab = SpawnableScriptAssetRef(),

      Events =
{
         HealthNotificationEvents = ScriptEventsAssetRef(),
      },
   },
}

function Drop:OnActivate()
   self.spawnSystem = SpawnableScriptMediator()
   self.spawnTicket = self.spawnSystem:CreateSpawnTicket(self.Properties.ItemPrefab)

   self.healthHandler = HealthNotificationEvents.Connect(self, self.entityId)
end

function Drop:OnDead()
   local position = TransformBus.Event.GetLocalTranslation(self.entityId)
   local parentId = TransformBus.Event.GetParentId(self.entityId)

   self.spawnSystem:SpawnAndParentAndTransform(self.spawnTicket, parentId, position, Vector3(0.0, 0.0, 0.0), 1.0)
end

function Drop:OnDeactivate()
   self.healthHandler:Disconnect()
end

return Drop
