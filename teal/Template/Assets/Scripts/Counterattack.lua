
















local TimeDelay = require('Assets.Scripts.Utils.TimeDelay')







































local CounterAttack =
{
   Properties =
{
      Delay = 1.0,
      OutOfRange = 3.0,

      Events =
{
         ActionNotificationEvents = ScriptEventsAssetRef(),
         ActionRequestEvents = ScriptEventsAssetRef(),
         HealthRequestEvents = ScriptEventsAssetRef(),
         HealthNotificationEvents = ScriptEventsAssetRef(),
         MoveRequestEvents = ScriptEventsAssetRef(),
      },
   },
}

function CounterAttack:OnActivate()
   self.attack = false

   self.healthHandler = HealthRequestEvents.Connect(self, self.entityId)
   self.deathHandler = HealthNotificationEvents.Connect(self, self.entityId)
end

function CounterAttack:DecreaseHealth(causeId)
   if causeId:IsValid() and not self.attack then
      self.attack = true
      self.attackerId = causeId

      MoveRequestEvents.Event.CancelMove(self.entityId)

      self.actionHandler = ActionNotificationEvents.Connect(self, self.entityId)
      self.transformHandler = TransformNotificationBus.Connect(self, self.attackerId)

      self:OnAttackEnd()
   end
end

function CounterAttack:OnAttackEnd()
   self.timer = TimeDelay:Start(self.Properties.Delay, function() self:OnAttackDelayEnd() end)
end

function CounterAttack:OnAttackDelayEnd()
   ActionRequestEvents.Event.Attack(self.entityId, self.attackerId)
end

function CounterAttack:OnTransformChanged(_, worldTransform)
   local attackerPosition = worldTransform.translation
   local position = CharacterControllerRequestBus.Event.GetBasePosition(self.entityId)

   if attackerPosition:GetDistance(position) > self.Properties.OutOfRange then
      self.actionHandler:Disconnect()
      self.transformHandler:Disconnect()

      self.attack = false

      MoveRequestEvents.Event.ResumeMove(self.entityId)
   end
end

function CounterAttack:OnDead()
   if self.attack then
      self:StopAttack()
   end
end

function CounterAttack:StopAttack()
   self.actionHandler:Disconnect()
   self.transformHandler:Disconnect()

   self.timer:Stop()

   self.attack = false
end

function CounterAttack:OnDeactivate()
   self.healthHandler:Disconnect()
   self.deathHandler:Disconnect()

   if self.attack then
      self:StopAttack()
   end
end

return CounterAttack
