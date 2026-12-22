import Foundation
import Testing
@testable import CodaCore

@Suite("Audio quality file size formatting and popover metadata")
struct AudioQualityFileSizeTests {
    @Test func formattedFileSizePrefersExactByteCountOverBitrate() {
        // 250,296,730 bytes / (1024 * 1024) = 238.70156... -> "238.7 MB" (no "约 " prefix)
        let exact = AudioQualityOption.formattedFileSize(
            sizeBytes: 250_296_730,
            bitrateKbps: 128,
            durationSeconds: 300
        )
        #expect(exact == "238.7 MB")

        // Exact 5.0 MB keeps 1 decimal place.
        let fiveMB = AudioQualityOption.formattedFileSize(
            sizeBytes: 5 * 1_048_576,
            bitrateKbps: nil,
            durationSeconds: 0
        )
        #expect(fiveMB == "5.0 MB")

        // Tiny positive byte count clamps to 0.1 MB (never "0.0 MB").
        let tiny = AudioQualityOption.formattedFileSize(
            sizeBytes: 1024,
            bitrateKbps: nil,
            durationSeconds: 0
        )
        #expect(tiny == "0.1 MB")
    }

    @Test func formattedFileSizeEstimatesFromBitrateAndDurationWhenSizeMissing() {
        // 128 kbps * 361s -> (128 * 1000 / 8) * 361 / 1_048_576 = 5.508 MB -> "约 5.5 MB"
        let standard = AudioQualityOption.formattedFileSize(
            sizeBytes: nil,
            bitrateKbps: 128,
            durationSeconds: 361
        )
        #expect(standard == "约 5.5 MB")

        // 320 kbps * 361s -> 13.771 MB -> "约 13.8 MB"
        let exhigh = AudioQualityOption.formattedFileSize(
            sizeBytes: 0,
            bitrateKbps: 320,
            durationSeconds: 361
        )
        #expect(exhigh == "约 13.8 MB")

        // 5946.2 kbps * 336.7s -> 238.686 MB -> "约 238.7 MB"
        let master = AudioQualityOption.formattedFileSize(
            sizeBytes: nil,
            bitrateKbps: 5946.2,
            durationSeconds: 336.7
        )
        #expect(master == "约 238.7 MB")
    }

    @Test func formattedFileSizeReturnsNilWhenInputsMissingOrInvalid() {
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: nil, bitrateKbps: nil, durationSeconds: 240) == nil)
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: 0, bitrateKbps: 0, durationSeconds: 240) == nil)
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: -100, bitrateKbps: 320, durationSeconds: 0) == nil)
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: nil, bitrateKbps: .nan, durationSeconds: 240) == nil)
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: nil, bitrateKbps: 320, durationSeconds: .infinity) == nil)
        #expect(AudioQualityOption.formattedFileSize(sizeBytes: nil, bitrateKbps: -320, durationSeconds: 240) == nil)
    }

    @Test func audioQualityOptionTitleAppendsSizeAndHidesWhenMissing() {
        let master = AudioQualityOption(quality: .jymaster, title: "母带 · 5946.2 kbps")
        #expect(master.titleWithFileSize(duration: 336.7) == "母带 · 5946.2 kbps · 约 238.7 MB")

        let local = AudioQualityOption(
            quality: .lossless,
            title: "无损 · 1108.7 kbps",
            byteCount: 73_190_605,
            bitrate: 1_108_700
        )
        #expect(local.titleWithFileSize(duration: 300) == "无损 · 1108.7 kbps · 69.8 MB")

        // No byteCount and no bitrate in title -> MB text must stay hidden.
        let bare = AudioQualityOption(quality: .lossless, title: "无损")
        #expect(bare.fileSizeText(duration: 240) == nil)
        #expect(bare.titleWithFileSize(duration: 240) == "无损")
    }

    @Test func badgeTextIsDistinctForEveryAudioQualityCase() {
        let badges = AudioQuality.allCases.map { AudioQualityOption(quality: $0, title: "").badgeText }
        #expect(Set(badges).count == AudioQuality.allCases.count)
    }
}
