import Cocoa

final class MouseController {

    func isNear(mouse: NSPoint, target: NSPoint) -> Bool {
        let tolerance: CGFloat = 2 //pixels
        return ((pow((mouse.x - target.x), 2) + pow((mouse.y - target.y), 2)).squareRoot() < tolerance)
    }

    func checkLocation(_ event: NSEvent) {
        if let name = application(at: NSEvent.mouseLocation, command: event.modifierFlags.contains(.command)) {
            launchApp(name: name)
        }
    }

    func application(at mouse: NSPoint, command: Bool) -> String? {
        let corners = Corners.shared
        for corner in [Corner.lowerLeft, .lowerRight, .upperLeft, .upperRight] {
            let points: [NSPoint]
            switch corner {
            case .lowerLeft: points = corners.lowerLeft
            case .lowerRight: points = corners.lowerRight
            case .upperLeft: points = corners.upperLeft
            case .upperRight: points = corners.upperRight
            }
            if points.contains(where: { isNear(mouse: mouse, target: $0) }),
               let name = CornerTrigger(corner: corner, command: command).applicationName {
                return name
            }
        }
        return nil
    }

    func launchApp(name: String) {
        if !UserDefaults.isPaused {
            NSWorkspace.shared.launchApplication(name)
        }
        
        // Other ways to launch applicayion
        // by bundler identifier:
        // NSWorkspace.shared.launchApplication(withBundleIdentifier: "pro.writer.mac",
        //                            options: .andHideOthers,
        //                            additionalEventParamDescriptor: nil,
        //                            launchIdentifier: nil)
        //
        // to launch an app by URL:
        // newapp = try! workspace.launchApplication(at: URL(string: "file:///Applications/Calculator.app/")!,
        // options: .andHideOthers,
        // configuration: [:])
        // newapp.activate(options: .activateIgnoringOtherApps) // bad practice, should be omitted
    }
}
