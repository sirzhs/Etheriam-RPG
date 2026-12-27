using Etheria.CameraSystem;
using Etheria.Player;
using UnityEngine;

namespace Etheria.Bootstrap
{
    /// <summary>
    /// Temporary editor bootstrap to validate the Unity project without imported
    /// art. Replace this generated test setup with authored scenes as migration proceeds.
    /// </summary>
    public sealed class EtheriaBootstrap : MonoBehaviour
    {
        [SerializeField] private bool buildTestRoomOnPlay = true;

        private void Start()
        {
            if (!buildTestRoomOnPlay) return;

            if (GameObject.FindWithTag("MainCamera") == null)
            {
                var cameraObject = new GameObject("Main Camera");
                cameraObject.tag = "MainCamera";
                cameraObject.AddComponent<Camera>();
                cameraObject.AddComponent<AudioListener>();
            }

            var floor = GameObject.CreatePrimitive(PrimitiveType.Plane);
            floor.name = "Migration Test Floor";
            floor.transform.localScale = new Vector3(8f, 1f, 8f);

            var player = GameObject.CreatePrimitive(PrimitiveType.Capsule);
            player.name = "ETHERIA Player (graybox)";
            player.transform.position = new Vector3(0f, 1.1f, 0f);
            Destroy(player.GetComponent<Collider>());
            var controller = player.AddComponent<CharacterController>();
            controller.height = 2f;
            controller.radius = 0.42f;
            player.AddComponent<PlayerMotor>();

            var camera = Camera.main;
            if (camera != null)
            {
                var rig = camera.gameObject.AddComponent<ThirdPersonCameraRig>();
                rig.SetTarget(player.transform);
            }
        }
    }
}
