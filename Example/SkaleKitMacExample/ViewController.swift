//
//  ViewController.swift
//  SkaleKitMacExample
//
//  Created by Ryan on 2024/12/14.
//  Copyright © 2024 Atomax Inc. All rights reserved.
//

import Cocoa
import SkaleKit

class ViewController: NSViewController, SKSkaleDelegate {

    // MARK: - Outlets

    @IBOutlet weak var statusIndicator: NSBox!
    @IBOutlet weak var statusLabel: NSTextField!
    @IBOutlet weak var weightLabel: NSTextField!
    @IBOutlet weak var batteryLabel: NSTextField!
    @IBOutlet weak var connectButton: NSButton!
    @IBOutlet weak var tareButton: NSButton!
    @IBOutlet weak var disconnectButton: NSButton!

    // MARK: - Properties

    private let skale = SKSkale()
    private var devicePicker: SKDevicePicker?

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        skale.delegate = self
        setupStatusIndicator()
        updateUI(for: .disconnected)
    }

    private func setupStatusIndicator() {
        statusIndicator.wantsLayer = true
        statusIndicator.layer?.cornerRadius = 6
    }

    // MARK: - Actions

    @IBAction func connectClicked(_ sender: Any) {
        devicePicker = SKDevicePicker(skale: skale)
        devicePicker?.show { [weak self] peripheral, error in
            guard let self = self else {
                return
            }

            if let error = error {
                if case SKError.cancelled = error {
                    // User cancelled, do nothing
                } else {
                    self.showAlert(message: "Error: \(error.localizedDescription)")
                }
                return
            }

            if let peripheral = peripheral {
                self.updateUI(for: .connecting)
                self.skale.connect(to: peripheral) { error in
                    if let error = error {
                        self.showAlert(message: "Connection failed: \(error.localizedDescription)")
                        self.updateUI(for: .disconnected)
                    }
                }
            }
        }
    }

    @IBAction func tareClicked(_ sender: Any) {
        skale.tare()
    }

    @IBAction func disconnectClicked(_ sender: Any) {
        skale.disconnect()
    }

    // MARK: - UI Updates

    private func updateUI(for state: SKConnectionState) {
        DispatchQueue.main.async { [weak self] in
            guard let self = self else { return }

            switch state {
            case .disconnected:
                self.statusIndicator.fillColor = NSColor.red
                self.statusLabel.stringValue = "Disconnected"
                self.connectButton.isHidden = false
                self.connectButton.isEnabled = true
                self.connectButton.title = "Connect Scale"
                self.tareButton.isHidden = true
                self.disconnectButton.isHidden = true
                self.weightLabel.stringValue = "0.0 g"
                self.batteryLabel.stringValue = ""

            case .scanning:
                self.statusIndicator.fillColor = NSColor.orange
                self.statusLabel.stringValue = "Scanning..."
                self.connectButton.isEnabled = false
                self.connectButton.title = "Scanning..."

            case .connecting:
                self.statusIndicator.fillColor = NSColor.orange
                self.statusLabel.stringValue = "Connecting..."
                self.connectButton.isEnabled = false
                self.connectButton.title = "Connecting..."

            case .connected:
                self.statusIndicator.fillColor = NSColor.green
                self.statusLabel.stringValue = "Connected"
                self.connectButton.isHidden = true
                self.tareButton.isHidden = false
                self.tareButton.isEnabled = true
                self.disconnectButton.isHidden = false
                self.disconnectButton.isEnabled = true

                // Request battery level
                self.skale.readBatteryLevel { level in
                    DispatchQueue.main.async {
                        self.batteryLabel.stringValue = "Battery: \(level)%"
                    }
                }
            }
        }
    }

    private func showAlert(message: String) {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "SkaleKit"
            alert.informativeText = message
            alert.alertStyle = .warning
            alert.addButton(withTitle: "OK")
            alert.runModal()
        }
    }

    // MARK: - SKSkaleDelegate

    func skaleDidConnect(_ skale: SKSkale) {
        updateUI(for: .connected)
    }

    func skaleDidDisconnect(_ skale: SKSkale) {
        updateUI(for: .disconnected)
    }

    func skale(_ skale: SKSkale, didUpdateWeight weight: Float) {
        DispatchQueue.main.async { [weak self] in
            self?.weightLabel.stringValue = String(format: "%.1f g", weight)
        }
    }

    func skale(_ skale: SKSkale, didClickButton buttonIndex: Int) {
        if buttonIndex == 1 {
            skale.tare()
        }
    }

    func skale(_ skale: SKSkale, didUpdateBattery level: Int) {
        DispatchQueue.main.async { [weak self] in
            self?.batteryLabel.stringValue = "Battery: \(level)%"
        }
    }

    func skale(_ skale: SKSkale, didEncounterError error: SKError) {
        showAlert(message: error.localizedDescription)
        updateUI(for: .disconnected)
    }
}
