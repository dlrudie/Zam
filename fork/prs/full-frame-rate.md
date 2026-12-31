# feat(ios): allow frame rates above 60 Hz on ProMotion iPhones

Branch: `pr/full-frame-rate`

## Why

Without `CADisableMinimumFrameDurationOnPhone`, iOS holds an iPhone app to 60 Hz even on a 120 Hz
display, so scrolling and compositor animations in the web view look rougher than in other apps.

## What changes

- `Info.plist`: `CADisableMinimumFrameDurationOnPhone` = `true`. This is Apple's public opt-in
  (documented in the Information Property List reference); no private WebKit settings are used.
  iOS still lowers the rate in Low Power Mode, when the phone is hot, and whenever nothing moves.
- `docs/architecture/platforms.md`.

## Testing

- The iOS app compiles unsigned (`xcodebuild ... CODE_SIGNING_ALLOWED=NO build`), as `ios.yml`
  builds it.
- [ ] On a ProMotion iPhone with Settings > Accessibility > Motion > Limit Frame Rate off: scrolling a
      room and the page slides look smoother than without the key.

## About this pull request

Written with Claude Code (Claude Opus 5.5) and reviewed by me; the commit carries a
`Co-Authored-By` trailer.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
