import XCTest
@testable import iManageKit

final class CommandParserTests: XCTestCase {
    func testParseDeviceInfo() {
        let input = """
        DeviceName: Test iPhone
        ProductType: iPhone15,2
        ProductVersion: 17.5.1
        BuildVersion: 21F90
        SerialNumber: ABCDEFGHIJ
        """
        
        let result = CommandParser.parseDeviceInfo(input)
        
        XCTAssertEqual(result["DeviceName"], "Test iPhone")
        XCTAssertEqual(result["ProductType"], "iPhone15,2")
        XCTAssertEqual(result["ProductVersion"], "17.5.1")
        XCTAssertEqual(result["BuildVersion"], "21F90")
        XCTAssertEqual(result["SerialNumber"], "ABCDEFGHIJ")
    }
    
    func testParseDeviceInfoEmpty() {
        let result = CommandParser.parseDeviceInfo("")
        XCTAssertTrue(result.isEmpty)
    }
    
    func testParseDeviceInfoWithColonInValue() {
        let input = "WiFiAddress: aa:bb:cc:dd:ee:ff"
        let result = CommandParser.parseDeviceInfo(input)
        XCTAssertEqual(result["WiFiAddress"], "aa:bb:cc:dd:ee:ff")
    }
}

final class IOSDeviceTests: XCTestCase {
    func testDeviceDisplayName() {
        let device = IOSDevice(
            id: "test-id",
            udid: "test-udid",
            name: nil,
            productType: nil,
            productVersion: nil,
            buildVersion: nil,
            serialNumber: nil,
            phoneNumber: nil,
            isPaired: false,
            isTrusted: false
        )
        
        XCTAssertEqual(device.displayName, "未命名设备")
    }
    
    func testDeviceDisplayNameWithName() {
        let device = IOSDevice(
            id: "test-id",
            udid: "test-udid",
            name: "My iPhone",
            productType: nil,
            productVersion: nil,
            buildVersion: nil,
            serialNumber: nil,
            phoneNumber: nil,
            isPaired: false,
            isTrusted: false
        )
        
        XCTAssertEqual(device.displayName, "My iPhone")
    }
    
    func testMaskedSerialNumber() {
        let device = IOSDevice(
            id: "test-id",
            udid: "test-udid",
            name: nil,
            productType: nil,
            productVersion: nil,
            buildVersion: nil,
            serialNumber: "ABCDEFGHIJ",
            phoneNumber: nil,
            isPaired: false,
            isTrusted: false
        )
        
        XCTAssertEqual(device.maskedSerialNumber, "AB****IJ")
    }
    
    func testMaskedSerialNumberShort() {
        let device = IOSDevice(
            id: "test-id",
            udid: "test-udid",
            name: nil,
            productType: nil,
            productVersion: nil,
            buildVersion: nil,
            serialNumber: "AB",
            phoneNumber: nil,
            isPaired: false,
            isTrusted: false
        )
        
        XCTAssertEqual(device.maskedSerialNumber, "AB")
    }
}

final class AppErrorTests: XCTestCase {
    func testErrorDescriptions() {
        let dependencyError = AppError.dependencyMissing("idevice_id")
        XCTAssertNotNil(dependencyError.errorDescription)
        XCTAssertTrue(dependencyError.errorDescription!.contains("idevice_id"))
        
        let deviceNotFoundError = AppError.deviceNotFound
        XCTAssertNotNil(deviceNotFoundError.errorDescription)
        
        let deviceNotPairedError = AppError.deviceNotPaired
        XCTAssertNotNil(deviceNotPairedError.errorDescription)
    }
    
    func testRecoverySuggestion() {
        let dependencyError = AppError.dependencyMissing("test")
        XCTAssertNotNil(dependencyError.recoverySuggestion)
        
        let deviceNotFoundError = AppError.deviceNotFound
        XCTAssertNotNil(deviceNotFoundError.recoverySuggestion)
    }
}

final class InstalledAppTests: XCTestCase {
    func testAppDisplayName() {
        let app = InstalledApp(
            id: "com.test.app",
            bundleId: "com.test.app",
            name: "TestApp",
            version: "1.0",
            displayName: "Test App",
            isSystemApp: false
        )
        
        XCTAssertEqual(app.appDisplayName, "Test App")
    }
    
    func testAppDisplayNameFallback() {
        let app = InstalledApp(
            id: "com.test.app",
            bundleId: "com.test.app",
            name: "TestApp",
            version: "1.0",
            displayName: nil,
            isSystemApp: false
        )
        
        XCTAssertEqual(app.appDisplayName, "TestApp")
    }
    
    func testAppDisplayNameBundleId() {
        let app = InstalledApp(
            id: "com.test.app",
            bundleId: "com.test.app",
            name: nil,
            version: nil,
            displayName: nil,
            isSystemApp: false
        )
        
        XCTAssertEqual(app.appDisplayName, "com.test.app")
    }
}
