import Foundation
import SwiftUI

@MainActor
class DeviceListViewModel: ObservableObject {
    @Published var devices: [IOSDevice] = []
    @Published var isLoading = false
    @Published var error: AppError?
    @Published var selectedDevice: IOSDevice?
    
    private let deviceService = DeviceService.shared
    private let pairingService = PairingService.shared
    
    func loadDevices() async {
        isLoading = true
        error = nil
        
        do {
            let udids = try await deviceService.getConnectedDeviceUDIDs()
            
            var loadedDevices: [IOSDevice] = []
            for udid in udids {
                var device = try await deviceService.getDeviceInfo(udid: udid)
                device.isPaired = (try? await pairingService.validatePairing(udid: udid)) ?? false
                device.isTrusted = device.isPaired
                loadedDevices.append(device)
            }
            
            devices = loadedDevices
            
            if selectedDevice == nil, let first = devices.first {
                selectedDevice = first
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
        
        isLoading = false
    }
    
    func selectDevice(_ device: IOSDevice) {
        selectedDevice = device
    }
    
    func pairDevice(_ device: IOSDevice) async {
        do {
            let success = try await pairingService.pairDevice(udid: device.udid)
            if success {
                await loadDevices()
            } else {
                self.error = .deviceNotPaired
            }
        } catch let appError as AppError {
            error = appError
        } catch {
            self.error = .unknown(error.localizedDescription)
        }
    }
}
