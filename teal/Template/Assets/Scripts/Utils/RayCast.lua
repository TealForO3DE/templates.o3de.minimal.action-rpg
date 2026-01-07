




























function RayCastFromScreenCursor()
   local screenPosition = UiCursorBus.Broadcast.GetUiCursorPosition()

   local cameraId = CameraSystemRequestBus.Broadcast.GetActiveCamera()

   local origin = CameraRequestBus.Event.ScreenToWorld(cameraId, screenPosition, 0.0)
   local offset = CameraRequestBus.Event.ScreenToWorld(cameraId, screenPosition, 1.0)

   local direction = (offset - origin):GetNormalized()
   local request = SceneQueries.CreateRayCastRequest(origin, direction, 500, "All")

   local physicsSystem = GetPhysicsSystem()
   local physicsSceneHandle = physicsSystem:GetSceneHandle(DefaultPhysicsSceneName)
   local physicsScene = physicsSystem:GetScene(physicsSceneHandle)

   local result = physicsScene:QueryScene(request)
   if not result.HitArray:Empty() then
      return result.HitArray[1]
   else
      return nil
   end
end
