import SwiftUI
import MapKit

// MARK: - Map Picker View

struct MapPickerView: View {
    @Binding var areaText: String
    @Binding var locationText: String
    @Environment(\.dismiss) var dismiss
    
    @State private var region = MKCoordinateRegion(
        center: CLLocationCoordinate2D(latitude: 20.5937, longitude: 78.9629),
        span: MKCoordinateSpan(latitudeDelta: 0.05, longitudeDelta: 0.05)
    )
    @State private var pins: [CLLocationCoordinate2D] = []
    @State private var calculatedArea: Double = 0  // in hectares
    @State private var showInstructions = true
    @State private var isMapReady = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                // MARK: Map
                MapView(
                    region: $region,
                    pins: $pins,
                    onTap: handleMapTap
                )
                .ignoresSafeArea(edges: .bottom)
                
                // MARK: Overlay UI
                VStack(spacing: 0) {
                    // Header
                    MapHeaderBar(
                        area: calculatedArea,
                        pinCount: pins.count,
                        onClear: clearPins,
                        onUndo: undoPin
                    )
                    
                    Spacer()
                    
                    // Instructions
                    if showInstructions && pins.isEmpty {
                        InstructionBubble()
                            .padding(.horizontal, 20)
                            .padding(.bottom, 16)
                    }
                    
                    // Bottom action bar
                    MapBottomBar(
                        area: calculatedArea,
                        onUse: useArea,
                        onCancel: { dismiss() }
                    )
                }
            }
            .navigationBarHidden(true)
        }
    }
    
    // MARK: Actions
    private func handleMapTap(_ coord: CLLocationCoordinate2D) {
        withAnimation(.spring(response: 0.3)) {
            pins.append(coord)
            showInstructions = false
            if pins.count >= 3 {
                calculatedArea = calculatePolygonArea(coordinates: pins)
            }
        }
    }
    
    private func clearPins() {
        withAnimation {
            pins.removeAll()
            calculatedArea = 0
            showInstructions = true
        }
    }
    
    private func undoPin() {
        withAnimation {
            if !pins.isEmpty {
                pins.removeLast()
                calculatedArea = pins.count >= 3 ? calculatePolygonArea(coordinates: pins) : 0
            }
        }
    }
    
    private func useArea() {
        let rounded = (calculatedArea * 100).rounded() / 100
        areaText = rounded > 0 ? String(rounded) : "0"
        
        // Reverse geocode (best-effort, works with GPS cache offline)
        if let firstPin = pins.first {
            let geocoder = CLGeocoder()
            let loc = CLLocation(latitude: firstPin.latitude, longitude: firstPin.longitude)
            geocoder.reverseGeocodeLocation(loc) { placemarks, _ in
                DispatchQueue.main.async {
                    if let place = placemarks?.first {
                        let parts = [place.locality, place.administrativeArea, place.country]
                            .compactMap { $0 }
                            .joined(separator: ", ")
                        if !parts.isEmpty { locationText = parts }
                    }
                }
            }
        }
        dismiss()
    }
    
    // MARK: Spherical Shoelace Area Calculation
    // Returns area in hectares
    private func calculatePolygonArea(coordinates: [CLLocationCoordinate2D]) -> Double {
        guard coordinates.count >= 3 else { return 0 }
        
        let earthRadius: Double = 6371008.8  // meters
        var area: Double = 0
        let n = coordinates.count
        
        for i in 0..<n {
            let j = (i + 1) % n
            let lat1 = coordinates[i].latitude * .pi / 180
            let lat2 = coordinates[j].latitude * .pi / 180
            let dLon = (coordinates[j].longitude - coordinates[i].longitude) * .pi / 180
            area += dLon * (2 + sin(lat1) + sin(lat2))
        }
        
        area = abs(area) * earthRadius * earthRadius / 2
        return area / 10000  // Convert m² to hectares
    }
}

// MARK: - MapKit UIViewRepresentable

struct MapView: UIViewRepresentable {
    @Binding var region: MKCoordinateRegion
    @Binding var pins: [CLLocationCoordinate2D]
    let onTap: (CLLocationCoordinate2D) -> Void
    
    func makeUIView(context: Context) -> MKMapView {
        let mapView = MKMapView()
        mapView.delegate = context.coordinator
        mapView.setRegion(region, animated: false)
        mapView.mapType = .standard
        mapView.showsUserLocation = true
        
        let tap = UITapGestureRecognizer(target: context.coordinator, action: #selector(Coordinator.handleTap(_:)))
        mapView.addGestureRecognizer(tap)
        return mapView
    }
    
    func updateUIView(_ mapView: MKMapView, context: Context) {
        // Remove old overlays & annotations
        mapView.removeOverlays(mapView.overlays)
        mapView.removeAnnotations(mapView.annotations.filter { !($0 is MKUserLocation) })
        
        // Add pin annotations
        for (idx, coord) in pins.enumerated() {
            let ann = MKPointAnnotation()
            ann.coordinate = coord
            ann.title = "Point \(idx + 1)"
            mapView.addAnnotation(ann)
        }
        
        // Draw polygon if enough points
        if pins.count >= 3 {
            var closedPins = pins
            closedPins.append(pins[0])  // close the loop
            let polyline = MKPolyline(coordinates: closedPins, count: closedPins.count)
            mapView.addOverlay(polyline)
            
            let polygon = MKPolygon(coordinates: pins, count: pins.count)
            mapView.addOverlay(polygon)
        } else if pins.count >= 2 {
            let polyline = MKPolyline(coordinates: pins, count: pins.count)
            mapView.addOverlay(polyline)
        }
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(onTap: onTap)
    }
    
    @MainActor
    class Coordinator: NSObject, MKMapViewDelegate {
        let onTap: (CLLocationCoordinate2D) -> Void
        
        init(onTap: @escaping (CLLocationCoordinate2D) -> Void) {
            self.onTap = onTap
        }
        
        @objc func handleTap(_ gesture: UITapGestureRecognizer) {
            guard let mapView = gesture.view as? MKMapView else { return }
            let point = gesture.location(in: mapView)
            let coord = mapView.convert(point, toCoordinateFrom: mapView)
            onTap(coord)
        }
        
        func mapView(_ mapView: MKMapView, rendererFor overlay: MKOverlay) -> MKOverlayRenderer {
            if let polygon = overlay as? MKPolygon {
                let renderer = MKPolygonRenderer(polygon: polygon)
                renderer.fillColor = UIColor(red: 0.31, green: 0.60, blue: 0.40, alpha: 0.2)
                renderer.strokeColor = UIColor(red: 0.14, green: 0.35, blue: 0.18, alpha: 0.9)
                renderer.lineWidth = 2
                return renderer
            }
            if let polyline = overlay as? MKPolyline {
                let renderer = MKPolylineRenderer(polyline: polyline)
                renderer.strokeColor = UIColor(red: 0.14, green: 0.35, blue: 0.18, alpha: 0.9)
                renderer.lineWidth = 2
                renderer.lineDashPattern = [6, 3]
                return renderer
            }
            return MKOverlayRenderer(overlay: overlay)
        }
        
        func mapView(_ mapView: MKMapView, viewFor annotation: MKAnnotation) -> MKAnnotationView? {
            guard !(annotation is MKUserLocation) else { return nil }
            let view = MKMarkerAnnotationView(annotation: annotation, reuseIdentifier: "pin")
            view.markerTintColor = UIColor(red: 0.14, green: 0.35, blue: 0.18, alpha: 1)
            view.glyphText = annotation.title ?? "·"
            view.displayPriority = .required
            return view
        }
    }
}

// MARK: - Map Header Bar

private struct MapHeaderBar: View {
    let area: Double
    let pinCount: Int
    let onClear: () -> Void
    let onUndo: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            // Title bar
            HStack {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Land Area Calculator")
                        .font(CarboneFont.heading(16))
                        .foregroundColor(.white)
                    Text("Draw on the map to calculate your land area")
                        .font(CarboneFont.label(11))
                        .foregroundColor(CarboneTheme.textOnDarkSub)
                }
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.top, 16)
            .padding(.bottom, 12)
            .background(CarboneTheme.forestMid)
            
            // Drawing tools row
            HStack(spacing: 12) {
                MapToolButton(icon: "plus.circle.fill", label: "Add Point", color: CarboneTheme.mintAccent) {}
                MapToolButton(icon: "arrow.uturn.backward.circle", label: "Undo", color: CarboneTheme.goldWarm, action: onUndo)
                    .disabled(pinCount == 0)
                MapToolButton(icon: "trash.circle.fill", label: "Clear", color: CarboneTheme.danger, action: onClear)
                    .disabled(pinCount == 0)
                
                Spacer()
                
                // Area display pill
                if area > 0 {
                    Text(String(format: "%.3f ha", area))
                        .font(CarboneFont.subheading(14))
                        .foregroundColor(CarboneTheme.forestDark)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(CarboneTheme.cream)
                        .cornerRadius(20)
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(CarboneTheme.forestDark.opacity(0.85))
        }
    }
}

private struct MapToolButton: View {
    let icon: String
    let label: String
    let color: Color
    var action: () -> Void = {}
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Image(systemName: icon)
                    .font(.system(size: 22))
                    .foregroundColor(color)
                Text(label)
                    .font(CarboneFont.label(9))
                    .foregroundColor(CarboneTheme.textOnDarkSub)
            }
        }
    }
}

// MARK: - Map Bottom Bar

private struct MapBottomBar: View {
    let area: Double
    let onUse: () -> Void
    let onCancel: () -> Void
    
    var body: some View {
        HStack {
            Button(action: onCancel) {
                Text("Cancel")
                    .font(CarboneFont.subheading(15))
                    .foregroundColor(CarboneTheme.textPrimary)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 13)
                    .background(CarboneTheme.textMuted.opacity(0.2))
                    .cornerRadius(12)
            }
            
            Spacer()
            
            Button(action: onUse) {
                HStack(spacing: 6) {
                    Text(area > 0 ? String(format: "Use This Area (%.2f ha)", area) : "Use This Area (0 ha)")
                    Image(systemName: "checkmark")
                }
                .font(CarboneFont.subheading(14))
                .foregroundColor(CarboneTheme.textPrimary)
                .padding(.horizontal, 18)
                .padding(.vertical, 13)
                .background(CarboneTheme.cream)
                .cornerRadius(12)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
    }
}

// MARK: - Instruction Bubble

private struct InstructionBubble: View {
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "hand.tap.fill")
                .foregroundColor(CarboneTheme.leafGreen)
            Text("Tap on the map to mark your land boundary. The area will be calculated automatically in hectares.")
                .font(CarboneFont.body(13))
                .foregroundColor(CarboneTheme.textPrimary)
        }
        .padding(14)
        .background(.ultraThinMaterial)
        .cornerRadius(14)
        .shadow(color: Color.black.opacity(0.12), radius: 8)
    }
}
