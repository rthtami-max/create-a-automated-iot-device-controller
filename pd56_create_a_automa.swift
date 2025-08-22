import CoreBluetooth

struct IoTDevice {
    let name: String
    let uuid: String
    let services: [CBUUID]
    let characteristics: [CBUUID]
}

class AutomatedIoTDeviceController {
    let device: IoTDevice
    let centralManager: CBCentralManager
    
    init(device: IoTDevice) {
        self.device = device
        self.centralManager = CBCentralManager(delegate: self, queue: nil)
    }
    
    func connectToDevice() {
        centralManager.scanForPeripherals(withServices: device.services)
    }
    
    func writeCharacteristic(_ characteristic: CBUUID, value: Data) {
        guard let peripheral = centralManager.connectedPeripherals.first else { return }
        peripheral.writeValue(value, for: characteristic, type: .withResponse)
    }
    
    func readCharacteristic(_ characteristic: CBUUID) -> Data? {
        guard let peripheral = centralManager.connectedPeripherals.first else { return nil }
        return peripheral.readValue(for: characteristic)
    }
}

extension AutomatedIoTDeviceController: CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        switch central.state {
        case .poweredOn:
            connectToDevice()
        default:
            break
        }
    }
    
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        centralManager.connect(peripheral, options: nil)
    }
    
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        peripheral.delegate = self
        peripheral.discoverServices(device.services)
    }
}

extension AutomatedIoTDeviceController: CBPeripheralDelegate {
    func peripheral(_ peripheral: CBPeripheral, didDiscoverServices error: Error?) {
        guard let services = peripheral.services else { return }
        for service in services {
            peripheral.discoverCharacteristics(device.characteristics, for: service)
        }
    }
    
    func peripheral(_ peripheral: CBPeripheral, didUpdateValueFor characteristic: CBCharacteristic, error: Error?) {
        // Handle updated characteristic value
    }
}

let device = IoTDevice(name: "My IoT Device", uuid: "12345678-1234-1234-1234-1234567890AB", services: [CBUUID(string: "12345678-1234-1234-1234-1234567890AB")], characteristics: [CBUUID(string: "90123456-1234-1234-1234-1234567890AB")])
let controller = AutomatedIoTDeviceController(device: device)