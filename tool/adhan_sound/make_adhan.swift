// Gives the adhan the sound of a great mosque: warmth, the echo of loudspeakers
// around a courtyard and a long reverberation. The voice is raised a little,
// made brighter and evener, and the full adhan is slower, with longer pauses.
//
// swiftc -O make_adhan.swift -o make_adhan && ./make_adhan source.mp3 out_folder
import AVFoundation

let args = CommandLine.arguments
let source = try! AVAudioFile(forReading: URL(fileURLWithPath: args[1]))
let format = source.processingFormat
let rate = format.sampleRate
let whole = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(source.length))!
try! source.read(into: whole)
let count = Int(whole.frameLength)

/// Middles of the short pauses in the source, in seconds.
let pauses = [5.75, 10.9, 18.7, 37.2, 53.2, 59.8, 65.4, 77.2]

/// The source from 0 to [end], with [pause] seconds of silence added at each pause.
func speech(until end: Double, pause: Double, tail: Double) -> AVAudioPCMBuffer {
  let last = min(count, Int(end * rate))
  let cuts = pauses.map { Int($0 * rate) }.filter { $0 < last }
  let gap = Int(pause * rate)
  let total = last + cuts.count * gap + Int(tail * rate)
  let out = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(total))!
  out.frameLength = AVAudioFrameCount(total)
  let fade = Int(0.05 * rate)
  for ch in 0..<Int(format.channelCount) {
    let from = whole.floatChannelData![ch], to = out.floatChannelData![ch]
    for i in 0..<total { to[i] = 0 }
    var at = 0, start = 0
    for stop in cuts + [last] {
      for i in start..<stop {
        // Short fades, so the room noise does not click on and off.
        let edge = min(i - start, stop - 1 - i)
        to[at] = from[i] * min(1, Float(edge) / Float(fade))
        at += 1
      }
      start = stop
      at += gap
    }
  }
  level(out)
  return out
}

/// Brings quiet and loud words closer together, by at most 7 dB, and leaves pauses quiet.
func level(_ buffer: AVAudioPCMBuffer) {
  let total = Int(buffer.frameLength), channels = Int(format.channelCount)
  let smooth = Float(exp(-1 / (0.15 * rate)))
  var power = [Float](repeating: 0, count: total), run: Float = 0
  for i in 0..<total { let v = buffer.floatChannelData![0][i]; run = v * v + (run - v * v) * smooth; power[i] = run }
  run = 0
  for i in stride(from: total - 1, through: 0, by: -1) { run = power[i] + (run - power[i]) * smooth; power[i] = run }
  for i in 0..<total {
    let now = 10 * log10(power[i] + 1e-9)
    // Full effect on the voice (over -28 dB), none on the room noise (under -38 dB).
    let voice = min(1, max(0, (now + 38) / 10))
    let gain = pow(10, min(7, max(-7, (-16 - now) * 0.75)) * voice / 20)
    for ch in 0..<channels { buffer.floatChannelData![ch][i] *= gain }
  }
}

func render(_ input: AVAudioPCMBuffer, speed: Double, fadeOut: Double, to path: String) {
  let engine = AVAudioEngine(), player = AVAudioPlayerNode(), voice = AVAudioUnitTimePitch()
  voice.pitch = 300; voice.rate = Float(speed); voice.overlap = 16
  let eq = AVAudioUnitEQ(numberOfBands: 4), echo = AVAudioUnitDelay(), hall = AVAudioUnitReverb()
  for (band, (type, frequency, gain, width)) in zip(eq.bands, [
    (AVAudioUnitEQFilterType.highPass, Float(130), Float(0), Float(0.7)),
    (.lowShelf, 260, -4, 1),
    (.parametric, 2300, 8, 1.8),
    (.highShelf, 6500, -5, 1),
  ]) {
    band.filterType = type; band.frequency = frequency; band.gain = gain; band.bandwidth = width; band.bypass = false
  }
  echo.delayTime = 0.23; echo.feedback = 24; echo.lowPassCutoff = 3200; echo.wetDryMix = 16
  hall.loadFactoryPreset(.cathedral); hall.wetDryMix = 24
  for node in [player, voice, eq, echo, hall] as [AVAudioNode] { engine.attach(node) }
  engine.connect(player, to: voice, format: format)
  engine.connect(voice, to: eq, format: format)
  engine.connect(eq, to: echo, format: format)
  engine.connect(echo, to: hall, format: format)
  engine.connect(hall, to: engine.mainMixerNode, format: format)
  // Headroom: the level is set afterwards.
  engine.mainMixerNode.outputVolume = 0.5
  try! engine.enableManualRenderingMode(.offline, format: format, maximumFrameCount: 4096)
  try! engine.start()
  player.scheduleBuffer(input)
  player.play()

  let total = Int(Double(input.frameLength) / speed), channels = Int(format.channelCount)
  var data = [[Float]](repeating: [], count: channels)
  let chunk = AVAudioPCMBuffer(pcmFormat: engine.manualRenderingFormat, frameCapacity: 4096)!
  while data[0].count < total {
    let status = try! engine.renderOffline(AVAudioFrameCount(min(4096, total - data[0].count)), to: chunk)
    precondition(status == .success)
    for ch in 0..<channels {
      data[ch].append(contentsOf: UnsafeBufferPointer(start: chunk.floatChannelData![ch], count: Int(chunk.frameLength)))
    }
  }
  engine.stop()

  // Louder, with a look-ahead limiter that keeps every peak under -1 dB.
  var sum = 0.0, voiced = 0
  for v in data[0] where abs(v) > 0.01 { sum += Double(v * v); voiced += 1 }
  let gain = Float(pow(10, -12.5 / 20) / (sum / Double(max(1, voiced))).squareRoot())
  let ceiling = Float(pow(10, -1.0 / 20)), look = Int(0.005 * rate), release = Float(exp(-1 / (0.12 * rate)))
  var need = [Float](repeating: 1, count: total)
  for i in 0..<total {
    let peak = (0..<channels).map { abs(data[$0][i]) * gain }.max()!
    if peak > ceiling { need[i] = ceiling / peak }
  }
  var level: Float = 1, held = [Float](repeating: 1, count: total)
  for i in 0..<total {
    let ahead = need[i..<min(total, i + look)].min()!
    level = ahead < level ? ahead : 1 - (1 - level) * release
    held[i] = min(level, ahead)
  }
  let out = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: AVAudioFrameCount(total))!
  out.frameLength = AVAudioFrameCount(total)
  let fade = Int(fadeOut * rate)
  for ch in 0..<channels {
    for i in 0..<total {
      let left = Float(total - 1 - i) / Float(fade)
      out.floatChannelData![ch][i] = data[ch][i] * gain * held[i] * (left < 1 ? left * left : 1)
    }
  }
  let file = try! AVAudioFile(forWriting: URL(fileURLWithPath: path), settings: [
    AVFormatIDKey: kAudioFormatLinearPCM, AVSampleRateKey: rate, AVNumberOfChannelsKey: channels,
    AVLinearPCMBitDepthKey: 16, AVLinearPCMIsFloatKey: false,
  ])
  try! file.write(from: out)
}

render(speech(until: 86, pause: 2, tail: 3.5), speed: 0.86, fadeOut: 2.5, to: args[2] + "/adhan_full.wav")
// iOS replaces a sound of 30 seconds or more with its default one: only the opening of the adhan.
render(speech(until: 26.6, pause: 0, tail: 2.6), speed: 1, fadeOut: 2, to: args[2] + "/adhan_short.wav")
