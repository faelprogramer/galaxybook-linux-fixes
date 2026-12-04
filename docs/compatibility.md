# Compatibility

| Model | Distribution | Kernel | Bluetooth DKMS | Bluetooth firmware/initramfs | Graphics / VA-API | Notes |
|---|---|---|---|---|---|---|
| Samsung 767XCL / NP767XCM-K02BR | Ubuntu 26.04.1 | 7.0.0-38-generic | ✅ Validated | ✅ Validated | ⚠️ Experimental; validated | Original graphics and Bluetooth validation |
| Samsung 767XCL / NP767XCM-K02BR | Ubuntu 26.04.1 | 7.0.0-44-generic | ⏳ Untested | ⏳ Untested | ⚠️ Experimental; validated after reboot | Current graphics and video-decoding validation |

Kernel auto-build hooks cover later Ubuntu `7.0.0-<ABI>-generic` updates only when matching source and headers are available and the patch applies cleanly. A later ABI is not considered validated until boot and runtime checks pass. Other kernel series, models and distributions remain untested.
