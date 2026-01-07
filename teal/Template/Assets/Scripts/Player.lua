
















local InputMultiHandler = require('Scripts.Utils.Components.InputUtils')

require('Assets.Scripts.Utils.RayCast')
























local Player =
{
   Properties =
{
      Events =
{
         ActionRequestEvents = ScriptEventsAssetRef(),
         ActionNotificationEvents = ScriptEventsAssetRef(),
         MoveRequestEvents = ScriptEventsAssetRef(),
      },
   },
}

function Player:OnActivate()
   self.attack = false
   self.actionHandler = ActionNotificationEvents.Connect(self, self.entityId)

   UiCursorBus.Broadcast.IncrementVisibleCounter()

   self.inputHandlers = InputMultiHandler.ConnectMultiHandlers(
   {
      [InputEventNotificationId("Move")] =
{
         OnPressed = function(value) self:OnMovePressed() end,
      },
      [InputEventNotificationId("Attack")] =
{
         OnPressed = function(value) self:OnAttackPressed() end,
      },
   })
end

function Player:OnMovePressed()
   if not self.attack then
      local result = RayCastFromScreenCursor()

      if result ~= nil then
         MoveRequestEvents.Event.MoveToward(self.entityId, result.Position)
      end
   end
end

function Player:OnAttackPressed()
   if not self.attack then
      local result = RayCastFromScreenCursor()

      if result ~= nil then
         local isEnemy = TagComponentRequestBus.Event.HasTag(result.EntityId, Crc32("Enemy"))

         if isEnemy then
            self.attack = true
            MoveRequestEvents.Event.CancelMove(self.entityId)
            ActionRequestEvents.Event.Attack(self.entityId, result.EntityId)
         end
      end
   end
end

function Player:OnAttackEnd()
   self.attack = false
end

function Player:OnDeactivate()
   self.inputHandlers:Disconnect()
   self.actionHandler:Disconnect()
end

return Player
