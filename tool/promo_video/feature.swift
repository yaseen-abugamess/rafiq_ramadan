// Puts together the short video of one feature.
//   swift tool/promo_video/feature.swift 3_share_dua stills                        (pictures the cards need)
//   flutter test tool/store_screenshots/screenshots_test.dart --name "^episode"   (draws the cards)
//   swift tool/promo_video/feature.swift 3_share_dua [4x5]                         (from the project folder)
//
// An episode (tool/promo_video/episodes/NAME.json) has steps, and each step has:
//   cuts: [from, to, seconds]   a part of the recording and how long it lasts here
//   taps: [when, x, y]          a touch, in seconds from the start of the step
//   zoom: at, scale, from, to   the place the screen closes in on
//   clip:                       another recording than the episode's own
// hookShot and resultShot are moments of a recording shown on the first and last cards.
// Places are in the simulator's tap space, 721 x 1568.
import AppKit
import AVFoundation
import QuartzCore

struct Zoom: Decodable { let at: [Double], scale: Double, from: Double, to: Double }
struct Step: Decodable { let cuts: [[Double]], taps: [[Double]]?, zoom: Zoom?, clip: String? }
struct Shot: Decodable { let clip: String?, at: Double }
struct Episode: Decodable {
  let clip: String, hookSeconds: Double, resultSeconds: Double, endSeconds: Double, steps: [Step]
  let hookShot: Shot?, resultShot: Shot?
}
let id = CommandLine.arguments[1]
let feed = CommandLine.arguments.contains("4x5"), sfx = feed ? "_4x5" : ""
let F = "store_assets/social/features"
let ep = try! JSONDecoder().decode(
  Episode.self, from: Data(contentsOf: URL(fileURLWithPath: "tool/promo_video/episodes/\(id).json")))
func t(_ s: Double) -> CMTime { CMTime(seconds: s, preferredTimescale: 600) }

if CommandLine.arguments.contains("stills") {
  for (name, shot) in [("hook", ep.hookShot), ("result", ep.resultShot)] {
    guard let shot else { continue }
    let grab = AVAssetImageGenerator(asset: AVURLAsset(url: URL(fileURLWithPath: "\(F)/clips/\(shot.clip ?? ep.clip)")))
    grab.requestedTimeToleranceBefore = .zero
    grab.requestedTimeToleranceAfter = .zero
    let picture = NSBitmapImageRep(cgImage: try! grab.copyCGImage(at: t(shot.at), actualTime: nil))
    try! picture.representation(using: .png, properties: [:])!
      .write(to: URL(fileURLWithPath: "\(F)/parts/\(id)_\(name)Shot.png"))
  }
  exit(0)
}

let comp = AVMutableComposition()
let vt = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
var recordings: [String: AVURLAsset] = [:]
func track(_ name: String?) -> AVAssetTrack {
  let file = name ?? ep.clip
  let asset = recordings[file] ?? AVURLAsset(url: URL(fileURLWithPath: "\(F)/clips/\(file)"))
  recordings[file] = asset
  return asset.tracks(withMediaType: .video)[0]
}
let size = track(nil).naturalSize
// The recording's first moment fills the opening card, so that the track has no gap.
var cursor = 0.0
func put(_ name: String?, _ a: Double, _ b: Double, _ seconds: Double) {
  try! vt.insertTimeRange(CMTimeRange(start: t(a), end: t(b)), of: track(name), at: t(cursor))
  vt.scaleTimeRange(CMTimeRange(start: t(cursor), duration: t(b - a)), toDuration: t(seconds))
  cursor += seconds
}
let first = ep.steps[0].cuts[0], last = ep.steps.last!.cuts.last!
put(ep.steps[0].clip, first[0], first[0] + 0.1, ep.hookSeconds)
var starts: [Double] = []
for s in ep.steps {
  starts.append(cursor)
  for c in s.cuts { put(s.clip, c[0], c[1], c[2]) }
}
let resultAt = cursor, endAt = cursor + ep.resultSeconds, total = endAt + ep.endSeconds
put(ep.steps.last!.clip, last[1] - 0.1, last[1], total - cursor)
print(id, "steps", starts, "result", resultAt, "end", endAt, "total", total)

let W: CGFloat = 1080, H: CGFloat = feed ? 1350 : 1920
let vc = AVMutableVideoComposition()
vc.renderSize = CGSize(width: W, height: H)
vc.frameDuration = CMTime(value: 1, timescale: 30)
let ins = AVMutableVideoCompositionInstruction()
ins.timeRange = CMTimeRange(start: .zero, duration: t(total))
let li = AVMutableVideoCompositionLayerInstruction(assetTrack: vt)
li.setTransform(CGAffineTransform(scaleX: W / size.width, y: H / size.height), at: .zero)
ins.layerInstructions = [li]
vc.instructions = [ins]

/// Moves a property through (second, value) points.
func animate(_ layer: CALayer, _ key: String, _ points: [(Double, Any)]) {
  let pts = [(0.0, points[0].1)] + points.filter { $0.0 > 0 && $0.0 < total } + [(total, points.last!.1)]
  let k = CAKeyframeAnimation(keyPath: key)
  k.values = pts.map { $0.1 }
  k.keyTimes = pts.map { NSNumber(value: $0.0 / total) }
  k.timingFunctions = (1..<pts.count).map { _ in CAMediaTimingFunction(name: .easeInEaseOut) }
  k.duration = total
  k.beginTime = AVCoreAnimationBeginTimeAtZero
  k.isRemovedOnCompletion = false
  k.fillMode = .both
  layer.add(k, forKey: key)
}
let parent = CALayer()
parent.frame = CGRect(x: 0, y: 0, width: W, height: H)
parent.isGeometryFlipped = true

/// A full card that fades in at [at] and stays under the next ones.
func card(_ part: String, at: Double, settle: Bool = false) {
  let l = CALayer()
  l.frame = parent.frame
  l.contents = NSImage(contentsOfFile: "\(F)/parts/\(id)_\(part)\(sfx).png")!
    .cgImage(forProposedRect: nil, context: nil, hints: nil)!
  if at > 0 { animate(l, "opacity", [(at, 0.0), (at + 0.3, 1.0)]) }
  if settle {
    animate(l, "transform", [(at, CATransform3DMakeScale(1.05, 1.05, 1)), (at + 2.4, CATransform3DIdentity)])
  }
  parent.addSublayer(l)
}
card("hook", at: 0, settle: true)
for i in ep.steps.indices { card("\(i + 1)", at: starts[i]) }

let sw: CGFloat = feed ? 430 : 640, sh = sw * size.height / size.width
let screen = CGRect(x: (W - sw) / 2, y: feed ? 375 : 450, width: sw, height: sh)
let edge = sw * 0.024
let phone = CALayer()
phone.frame = parent.frame
let bezel = CALayer()
bezel.frame = screen.insetBy(dx: -edge, dy: -edge)
bezel.backgroundColor = NSColor(white: 0.07, alpha: 1).cgColor
bezel.cornerRadius = sw * 0.163
bezel.shadowOpacity = 0.45
bezel.shadowRadius = 40
bezel.shadowOffset = CGSize(width: 0, height: 20)
let window = CALayer()
window.frame = screen
window.cornerRadius = sw * 0.139
window.masksToBounds = true
let content = CALayer()
content.anchorPoint = .zero
content.frame = CGRect(origin: .zero, size: screen.size)
let video = CALayer()
video.frame = content.bounds
content.addSublayer(video)
window.addSublayer(content)
phone.addSublayer(bezel)
phone.addSublayer(window)
let p = ep.hookSeconds
animate(phone, "opacity", [(p, 0.0), (p + 0.25, 1.0)])
animate(phone, "transform", [(p, CATransform3DMakeTranslation(0, 160, 0)), (p + 0.5, CATransform3DIdentity)])
parent.addSublayer(phone)

let k = sw / 721
var zooms: [(Double, Any)] = [(0, CATransform3DIdentity)]
for (i, s) in ep.steps.enumerated() {
  let end = i + 1 < starts.count ? starts[i + 1] : resultAt + 0.4
  if let z = s.zoom {
    let f = CGFloat(z.scale)
    func shift(_ at: Double, _ length: CGFloat) -> CGFloat {
      min(0, max(length * (1 - f), length / 2 - f * CGFloat(at) * k))
    }
    var m = CATransform3DMakeTranslation(shift(z.at[0], sw), shift(z.at[1], sh), 0)
    m = CATransform3DScale(m, f, f, 1)
    zooms.append((starts[i] + z.from, CATransform3DIdentity))
    zooms.append((starts[i] + z.from + 0.7, m))
    if starts[i] + z.to < end {
      zooms.append((starts[i] + z.to, m))
      zooms.append((starts[i] + z.to + 0.5, CATransform3DIdentity))
    }
  }
  for tap in s.taps ?? [] {
    let at = starts[i] + tap[0], r = 46 * k
    for ring in [true, false] {
      let dot = CALayer()
      dot.frame = CGRect(x: CGFloat(tap[1]) * k - r, y: CGFloat(tap[2]) * k - r, width: 2 * r, height: 2 * r)
      dot.cornerRadius = r
      let gold = NSColor(red: 0.79, green: 0.64, blue: 0.29, alpha: 1)
      dot.opacity = 0
      if ring {
        dot.borderColor = gold.cgColor
        dot.borderWidth = 5 * k
        animate(dot, "opacity", [(at - 0.02, 0.0), (at, 1.0), (at + 0.55, 0.0)])
        animate(dot, "transform", [(at, CATransform3DMakeScale(0.7, 0.7, 1)), (at + 0.55, CATransform3DMakeScale(1.7, 1.7, 1))])
      } else {
        dot.backgroundColor = gold.withAlphaComponent(0.55).cgColor
        animate(dot, "opacity", [(at - 0.6, 0.0), (at - 0.4, 1.0), (at + 0.12, 1.0), (at + 0.35, 0.0)])
        animate(dot, "transform", [
          (at - 0.6, CATransform3DMakeScale(1.4, 1.4, 1)), (at - 0.2, CATransform3DIdentity),
          (at, CATransform3DMakeScale(0.7, 0.7, 1)), (at + 0.2, CATransform3DIdentity),
        ])
      }
      content.addSublayer(dot)
    }
  }
}
animate(content, "transform", zooms)
card("result", at: resultAt)
card("end", at: endAt)
vc.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: video, in: parent)

let out = URL(fileURLWithPath: "\(F)/\(id)\(sfx).mp4")
try? FileManager.default.removeItem(at: out)
let ex = AVAssetExportSession(asset: comp, presetName: AVAssetExportPresetHighestQuality)!
ex.outputURL = out
ex.outputFileType = .mp4
ex.videoComposition = vc
ex.shouldOptimizeForNetworkUse = true
ex.timeRange = CMTimeRange(start: .zero, duration: t(total))
let sem = DispatchSemaphore(value: 0)
ex.exportAsynchronously { sem.signal() }
sem.wait()
print(ex.status == .completed ? "done \(out.path)" : "failed \(String(describing: ex.error))")
