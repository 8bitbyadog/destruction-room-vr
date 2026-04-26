extends Node
## Manages XR initialization and lifecycle for the VR experience

var xr_interface: XRInterface
var xr_is_active: bool = false

func _ready() -> void:
	initialize_xr()

func initialize_xr() -> void:
	xr_interface = XRServer.find_interface("OpenXR")
	if xr_interface and xr_interface.is_initialized():
		print("OpenXR interface found and initialized")
		
		# Get the viewport and enable XR
		var viewport: Viewport = get_viewport()
		viewport.use_xr = true
		xr_is_active = true
		
		print("XR mode enabled successfully")
	else:
		print("OpenXR not available - running in desktop mode")
		xr_is_active = false

func _process(_delta: float) -> void:
	# Monitor XR state
	if xr_interface and xr_is_active:
		if not xr_interface.is_initialized():
			print("XR interface lost!")
			xr_is_active = false

func _notification(what: int) -> void:
	# Handle app lifecycle events
	match what:
		NOTIFICATION_APPLICATION_PAUSED:
			print("Application paused")
		NOTIFICATION_APPLICATION_RESUMED:
			print("Application resumed")
		NOTIFICATION_WM_CLOSE_REQUEST:
			cleanup_xr()

func cleanup_xr() -> void:
	if xr_interface and xr_is_active:
		var viewport: Viewport = get_viewport()
		viewport.use_xr = false
		xr_is_active = false
		print("XR cleaned up")
