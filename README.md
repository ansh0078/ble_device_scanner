# BLE Device Scanner

## 1. Overview

A Flutter app that finds a nearby Bluetooth Low Energy (BLE) device, connects to it and shows the data it sends. One phone runs this app (**central**). A second phone runs nRF Connect and acts as the BLE device (**peripheral**).

## Screen Recording

<video width="100%" controls>
  <source src="./recording.mp4" type="video/mp4">
</video>

**Features**

- Bluetooth permission handling
- Scan filtered by service UUID, with an RSSI (signal strength) filter
- Scan stops automatically after 15 seconds
- Connect and disconnect
- Read a characteristic and receive notifications, shown in hex

**Tech:** Flutter, [`universal_ble`](https://pub.dev/packages/universal_ble), Provider, MVVM

| Layer | Responsibility |
|---|---|
| Screens | Show state and forward user actions |
| View models | Hold scan and connection state, timers and subscriptions |
| BLE service | The BLE calls (`universal_ble`) |

**UUIDs**

| Item | UUID |
|---|---|
| Service | `6e1a0001-7b3c-4d2e-9f10-2a5c8d4e6f70` |
| Characteristic | `6e1a0002-7b3c-4d2e-9f10-2a5c8d4e6f70` |

**Test devices**

| Role | Device |
|---|---|
| App (central) | Moto edge 64 |
| nRF Connect (peripheral) | Vivo y51A |

## 2. Setup and run

**Requirements:** Flutter SDK and two physical phones. Emulators are not suitable for this test.

1. Clone the repository and open the project folder.
2. Install packages: `flutter pub get`
3. Enable USB debugging on the app phone and connect it.
4. Run the app: `flutter run`
5. Run the tests: `flutter test`
6. Turn Bluetooth on. On Android 11 or lower, also turn Location on.

**Platform notes**

- Android 12+ needs the Nearby devices permission (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`).
- Android 11 and lower needs location permission to scan.
- The scan uses `AndroidOptions(legacy: true)` so that legacy advertisements, as used by the test peripheral, are found.
- iOS needs `NSBluetoothAlwaysUsageDescription` in `Info.plist`. This app has not been tested on iOS.

## 3. Phone 2 setup in nRF Connect

Install **nRF Connect for Mobile** and turn Bluetooth on.

### GATT server

1. Open the menu and choose **Configure GATT server**.
2. Add a service with the service UUID above.
3. Add a characteristic with the characteristic UUID above.
4. Set its properties to **Read** and **Notify**, with **Read** permission.
5. Add the **Client Characteristic Configuration** descriptor (CCCD, `0x2902`) with read and write permission. Notifications need it.
6. Set an initial value and save the configuration.

### Advertising

1. Open the **Advertiser** tab and add a new advertising set.
2. Use legacy advertising and make it **connectable**.
3. Add the **Service UUID** to the advertising data. Without it, the app's filter will not find the device.
4. Start advertising.

### Send a value as a byte array

1. Connect from the app and wait for the status `READY`.
2. In nRF Connect, open the connection to the app phone and go to the **Server** view.
3. Tap the send (upload arrow) icon on the characteristic.
4. Choose **Byte array** as the type, enter `0102` and send.
5. The app shows `01 02`.

If you send `01 02` as **text**, the app shows `30 31 20 30 32`, which is the hex code of each typed character.

## 4. App flow

1. Request Bluetooth permissions.
2. Check that Bluetooth is on.
3. Scan for the service UUID.
4. Show devices that pass the RSSI filter, strongest first. Devices not seen for 10 seconds are hidden.
5. The scan stops after 15 seconds, or when the user stops it.
6. The user taps a device. The scan stops and the device screen opens.
7. The user taps **Connect**.
8. Discover services and check that the expected characteristic exists.
9. Read the current value.
10. Subscribe to notifications and show each new value in hex.
11. On **Disconnect**, leaving the screen or an unexpected drop, cancel subscriptions and close the connection.

**Connection states:** `disconnected` → `connecting` → `discovering` → `ready`, or `failed`.

## 5. References

1. [universal_ble documentation](https://pub.dev/documentation/universal_ble/latest/): scanning, connecting, permissions and notifications
2. [Android: Transfer BLE data](https://developer.android.com/develop/connectivity/bluetooth/transfer-ble-data): services, characteristics, reading and notifications

## Live chat of claude conversation
[Open Claude Conversation](https://claude.ai/share/efa64f3e-6422-41ea-acf2-ed814946b59d)
