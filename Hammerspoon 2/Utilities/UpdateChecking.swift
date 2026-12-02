/// The update-checking interface exposed by the JavaScript bridge.
@_documentation(visibility: private)
protocol UpdateChecking: AnyObject {
    var canCheckForUpdates: Bool { get }
    func checkForUpdates()
}
