# Changelog

## 0.1.3

Patch release. `RecordingAnnouncer>>announceAndWait:timeout:` takes `Integer | Duration`, the type `Announcer` declares, instead of only `Integer`; the recorder ignores the timeout either way. The current Beamtalk type checker requires an override to accept what its parent accepts (BT-6320), so 0.1.2 fails to build with it. No behaviour change.
