
















local LerpBetween = require('Assets.Scripts.Utils.LerpBetween')


local AttackComponent = { PropertiesType = { EventsType = {} } }




























local Attack =
{
   Properties =
{
      MeshId = EntityId(),
      AnimationOffset = 0.5,
      Duration = 1.0,
      Range = 2.0,

      Events =
{
         ActionRequestEvents = ScriptEventsAssetRef(),
         ActionNotificationEvents = ScriptEventsAssetRef(),
         HealthRequestEvents = ScriptEventsAssetRef(),
      },
   },
}

function Attack:OnActivate()
   self.halfDuration = self.Properties.Duration / 2.0

   self.actionHandler = ActionRequestEvents.Connect(self, self.entityId)
end

function Attack:Attack(targetId)
   local attackerPosition = CharacterControllerRequestBus.Event.GetBasePosition(self.entityId)

   local targetPosition = CharacterControllerRequestBus.Event.GetBasePosition(targetId)
   self.targetId = targetId

   local direction = (targetPosition - attackerPosition):GetNormalized()
   local maxAnimationPosition = direction * self.Properties.AnimationOffset

   self.lerp = LerpBetween:StartWithDuration(Vector3(0.0, 0.0, 0.0), maxAnimationPosition, self.halfDuration, {
      OnTick = function(value, percent) self:OnLerpTick(value, percent) end,
      OnCompleted = function() self:OnForwardLerpCompleted() end,
   })
end

function Attack:OnLerpTick(value, _)
   TransformBus.Event.SetLocalTranslation(self.Properties.MeshId, value)
end

function Attack:OnForwardLerpCompleted()
   local attackerPosition = CharacterControllerRequestBus.Event.GetBasePosition(self.entityId)
   local targetPosition = CharacterControllerRequestBus.Event.GetBasePosition(self.targetId)

   if attackerPosition:GetDistance(targetPosition) < self.Properties.Range then
      HealthRequestEvents.Event.DecreaseHealth(self.targetId, self.entityId)
   end

   self.lerp = LerpBetween:StartWithDuration(self.lerp.toValue, self.lerp.fromValue, self.halfDuration,
   {
      OnTick = function(value, percent) self:OnLerpTick(value, percent) end,
      OnCompleted = function() self:OnBackwardLerpCompleted() end,
   })
end

function Attack:OnBackwardLerpCompleted()
   ActionNotificationEvents.Event.OnAttackEnd(self.entityId)
end

function Attack:OnDeactivate()
   self.actionHandler:Disconnect()

   if self.lerp ~= nil then
      self.lerp:Cancel()
      self.lerp = nil
   end
end

return AttackComponent
