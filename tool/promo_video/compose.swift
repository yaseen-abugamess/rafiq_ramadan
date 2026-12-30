// Builds the launch video from the app recordings and the captions.
//   flutter test tool/store_screenshots/screenshots_test.dart --name "^social video"
//   swift tool/promo_video/compose.swift        (9:16, statuses and reels)
//   swift tool/promo_video/compose.swift 4x5    (Facebook feed)
// Run from the project folder. Clips: store_assets/social/video/clips (iPhone 17 Pro simulator, 1206 x 2622).
// 1_today shows the days left to Ramadan: record it again on the day the video is posted.
import AppKit
import AVFoundation
import QuartzCore

let V = "store_assets/social/video"
let feed = CommandLine.arguments.contains("4x5"), sfx = feed ? "_4x5" : ""
func t(_ s: Double) -> CMTime { CMTime(seconds: s, preferredTimescale: 600) }
let comp = AVMutableComposition()
let vt = comp.addMutableTrack(withMediaType: .video, preferredTrackID: kCMPersistentTrackID_Invalid)!
let at = comp.addMutableTrack(withMediaType: .audio, preferredTrackID: kCMPersistentTrackID_Invalid)!

// Clip, from, to. The first verse is being recited until 14 s, so the mushaf scene must end before that.
let scenes: [(String, Double, Double)] = [
  ("1_today", 0.5, 4.1), ("2_quran", 3.0, 12.0), ("3_khatma", 0.3, 3.8), ("4_share", 0.6, 5.2),
]
var cursor = 0.0
var bounds: [Double] = [0]
for (name, a, b) in scenes {
  let asset = AVURLAsset(url: URL(fileURLWithPath: "\(V)/clips/\(name).mov"))
  let track = asset.tracks(withMediaType: .video)[0]
  let clipEnd = min(b, CMTimeGetSeconds(track.timeRange.end))
  try! vt.insertTimeRange(CMTimeRange(start: t(a), end: t(clipEnd)), of: track, at: t(cursor))
  if clipEnd < b { vt.scaleTimeRange(CMTimeRange(start: t(cursor), duration: t(clipEnd - a)), toDuration: t(b - a)) }
  cursor += b - a
  bounds.append(cursor)
}
let endStart = cursor, total = cursor + 5.3
vt.insertEmptyTimeRange(CMTimeRange(start: t(endStart), duration: t(total - endStart)))
let recitation = AVURLAsset(url: URL(fileURLWithPath: "\(V)/clips/recitation.m4a"))
let voice = recitation.tracks(withMediaType: .audio)[0]
try! at.insertTimeRange(CMTimeRange(start: .zero, duration: min(voice.timeRange.duration, t(total))), of: voice, at: .zero)
print("scenes", bounds, "total", total, "audio", CMTimeGetSeconds(voice.timeRange.duration))

let W: CGFloat = 1080, H: CGFloat = feed ? 1350 : 1920
let vc = AVMutableVideoComposition()
vc.renderSize = CGSize(width: W, height: H)
vc.frameDuration = CMTime(value: 1, timescale: 30)
let ins = AVMutableVideoCompositionInstruction()
ins.timeRange = CMTimeRange(start: .zero, duration: t(total))
let li = AVMutableVideoCompositionLayerInstruction(assetTrack: vt)
li.setTransform(CGAffineTransform(scaleX: W / 1206, y: H / 2622), at: .zero)
ins.layerInstructions = [li]
vc.instructions = [ins]

func img(_ p: String) -> CGImage { NSImage(contentsOfFile: p)!.cgImage(forProposedRect: nil, context: nil, hints: nil)! }
let parent = CALayer()
parent.frame = CGRect(x: 0, y: 0, width: W, height: H)
parent.isGeometryFlipped = true
func timed(_ layer: CALayer, _ from: Double, _ to: Double, fade: Double = 0) {
  let k = CAKeyframeAnimation(keyPath: "opacity")
  k.values = [0, 0, 1, 1, 0, 0]
  k.keyTimes = [0, from / total, (from + fade) / total, to / total, (to + 0.0001) / total, 1]
    .map { NSNumber(value: min($0, 1)) }
  k.duration = total
  k.beginTime = AVCoreAnimationBeginTimeAtZero
  k.isRemovedOnCompletion = false
  k.fillMode = .both
  layer.opacity = 0
  layer.add(k, forKey: "o")
}
for i in scenes.indices {
  let l = CALayer()
  l.frame = parent.frame
  l.contents = img("\(V)/parts/frame_\(i + 1)\(sfx).png")
  timed(l, bounds[i], bounds[i + 1])
  parent.addSublayer(l)
}
let sw: CGFloat = 590, sh = sw * 2622 / 1206
let screen = CGRect(x: (W - sw) / 2, y: feed ? 460 : 560, width: sw, height: sh)
let bezel = CALayer()
bezel.frame = screen.insetBy(dx: -14, dy: -14)
bezel.backgroundColor = NSColor(white: 0.07, alpha: 1).cgColor
bezel.cornerRadius = 96
bezel.shadowOpacity = 0.45
bezel.shadowRadius = 40
bezel.shadowOffset = CGSize(width: 0, height: 20)
let video = CALayer()
video.frame = screen
video.cornerRadius = 82
video.masksToBounds = true
let phone = CALayer()
phone.frame = parent.frame
phone.addSublayer(bezel)
phone.addSublayer(video)
timed(phone, 0, endStart)
parent.addSublayer(phone)
let end = CALayer()
end.frame = parent.frame
end.contents = img("\(V)/parts/end\(sfx).png")
timed(end, endStart, total + 1, fade: 0.5)
parent.addSublayer(end)
vc.animationTool = AVVideoCompositionCoreAnimationTool(postProcessingAsVideoLayer: video, in: parent)

let out = URL(fileURLWithPath: "\(V)/rafiq_ramadan_launch\(sfx).mp4")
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
