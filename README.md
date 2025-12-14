# SkaleKit for macOS

Native macOS SDK for Skale Bluetooth scales.

## Contents

```
dist/
├── SkaleKit.xcframework/   # Pre-compiled SDK (no source code)
├── Package.swift           # Swift Package Manager manifest
├── Example/                # Example application
└── README.md
```

## Requirements

- macOS 11.0+
- Xcode 15.0+
- Swift 5.9+

## Installation

### Swift Package Manager

Add this package to your Xcode project:

1. File → Add Package Dependencies
2. Enter the package URL or add locally
3. Select "SkaleKit" library

Or add to your `Package.swift`:

```swift
dependencies: [
    .package(path: "path/to/SkaleKit")
]
```

### Manual Installation

1. Drag `SkaleKit.xcframework` into your Xcode project
2. Ensure it's added to "Frameworks, Libraries, and Embedded Content"
3. Set "Embed" to "Embed & Sign"

## Setup

### 1. Add Bluetooth Permission

Add to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>This app uses Bluetooth to connect to your Skale coffee scale.</string>
```

### 2. Enable Bluetooth Entitlement (if using App Sandbox)

In your `.entitlements` file:

```xml
<key>com.apple.security.device.bluetooth</key>
<true/>
```

## Usage

### Basic Usage

```swift
import SkaleKit

class ViewController: NSViewController, SKSkaleDelegate {

    let skale = SKSkale()

    override func viewDidLoad() {
        super.viewDidLoad()
        skale.delegate = self
    }

    // Connect using device picker
    func connectToScale() {
        let picker = SKDevicePicker(skale: skale)
        picker.show { [weak self] peripheral, error in
            guard let self = self, let peripheral = peripheral else {
                if let error = error {
                    print("Error: \(error)")
                }
                return
            }
            self.skale.connect(to: peripheral)
        }
    }

    // SKSkaleDelegate methods
    func skaleDidConnect(_ skale: SKSkale) {
        print("Connected!")
    }

    func skaleDidDisconnect(_ skale: SKSkale) {
        print("Disconnected")
    }

    func skale(_ skale: SKSkale, didUpdateWeight weight: Float) {
        print("Weight: \(weight) g")
    }

    func skale(_ skale: SKSkale, didEncounterError error: SKError) {
        print("Error: \(error.localizedDescription)")
    }
}
```

### Scale Operations

```swift
// Tare (zero the scale)
skale.tare()

// Control LED display
skale.setLEDDisplay(on: true)
skale.setLEDDisplay(on: false)

// Read battery level
skale.readBatteryLevel { level in
    print("Battery: \(level)%")
}

// Disconnect
skale.disconnect()
```

## API Reference

### SKSkale

| Property               | Type                | Description                   |
| ---------------------- | ------------------- | ----------------------------- |
| `delegate`             | `SKSkaleDelegate?`  | Delegate for receiving events |
| `isAutoConnectEnabled` | `Bool`              | Enable auto-connect on scan   |
| `isConnected`          | `Bool`              | Current connection status     |
| `connectionState`      | `SKConnectionState` | Current connection state      |

| Method                          | Description                    |
| ------------------------------- | ------------------------------ |
| `startScanning()`               | Start scanning for devices     |
| `stopScanning()`                | Stop scanning                  |
| `getDiscoveredDevices()`        | Get list of discovered devices |
| `connect(to:completion:)`       | Connect to a device            |
| `disconnect()`                  | Disconnect from current device |
| `tare()`                        | Tare the scale                 |
| `setLEDDisplay(on:)`            | Control LED display            |
| `readBatteryLevel(completion:)` | Read battery level             |

### SKSkaleDelegate

| Method                        | Required | Description                 |
| ----------------------------- | -------- | --------------------------- |
| `skaleDidConnect(_:)`         | Yes      | Called when connected       |
| `skaleDidDisconnect(_:)`      | Yes      | Called when disconnected    |
| `skale(_:didUpdateWeight:)`   | Yes      | Called with weight updates  |
| `skale(_:didEncounterError:)` | Yes      | Called on errors            |
| `skale(_:didClickButton:)`    | No       | Called when button pressed  |
| `skale(_:didUpdateBattery:)`  | No       | Called with battery updates |

### SKError

| Case                      | Description          |
| ------------------------- | -------------------- |
| `.cancelled`              | User cancelled       |
| `.bleNotAvailable`        | BLE not available    |
| `.deviceAlreadyConnected` | Already connected    |
| `.connectionTimeout`      | Connection timed out |
| `.invalidDevice`          | Not a valid Skale    |
| `.bluetoothPoweredOff`    | Bluetooth is off     |

## Example Project

See the `Example` folder for a complete macOS application example.

## License

MIT License - Copyright © 2025 Atomax Inc.

## Support

For issues and feature requests, please contact Atomax Inc.
