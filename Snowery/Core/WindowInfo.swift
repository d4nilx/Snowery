import Foundation

/// Чуже вікно на екрані. Координати: Y знизу вгору.
struct WindowInfo: Identifiable, Equatable {
    let id: Int
    var frame: CGRect
}
