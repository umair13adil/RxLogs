# Changelog

All notable changes to this project will be documented in this file.

## [1.0.28]
### Fixed
- **Release builds of apps that use R8/ProGuard (e.g. Flutter release builds, AGP 9 strict full mode).**
  RxLogs now ships consumer keep rules (`plog/consumer-rules.pro`, packaged as `proguard.txt` in the AAR)
  that are applied automatically to any app that shrinks its code. They keep all `com.blackbox.plog.**`
  classes, members and annotations, plus the `Signature`, `*Annotation*`, `InnerClasses` and
  `EnclosingMethod` attributes. Without them, an app's R8 pass could rename or strip RxLogs classes, which
  caused:
  - `LogsConfig` failing to save/load from its Gson JSON file,
  - ELK JSON output with obfuscated field names,
  - field-level redaction (`@Sensitive`, found by reflection) silently doing nothing.
  Apps no longer need to add their own `-keep` rules for RxLogs. Gson's own rules are not included; Gson
  ships them itself (or the app provides them).
- **Saved configuration could not be loaded back when encryption was enabled.** The generated AES
  `SecretKey` was serialized into the persisted `LogsConfig` JSON, and Gson cannot deserialize it
  (`Unable to invoke no-args constructor for interface javax.crypto.SecretKey`). Whenever the config had
  to be reloaded from preferences (e.g. after a process restart, before `applyConfigurations()`), the
  error was swallowed and default settings were used silently, so encrypted logs were neither written
  nor readable. `secretKey` is now `@Transient` and is re-derived from `encryptionKey` when the config is
  loaded. Configs saved by earlier versions (which contain a `secretKey` entry) still load.
- **Data-log export zip names grew with every export.** `DataLogsExporter` appended each composed zip name
  to a long-lived `exportFileName` field, so names nested on each export (first
  `MyLogs[MyLogs…].zip`, then `MyLogs[MyLogs…].zip[MyLogs[MyLogs…].zip…].zip`, …). The zip name is now
  composed fresh for every export: `[MyLogs<timestamp>_today_[n]].zip`. This also removes a possible
  crash when `DataLogsExporter` was first used before a config was set.
- Export zip names for PLogs no longer keep a stale timestamp or file count from a previous export when
  `attachTimeStamp` / `attachNoOfFiles` is turned off.
- **Security:** the raw AES key is no longer written to SharedPreferences. It may remain in preferences
  saved by earlier versions until the next `applyConfigurations()` call overwrites them.

### Changed
- The library's `release` build type no longer minifies (`minifyEnabled false`). Shrinking and
  obfuscation are left to the consuming app, which now receives the consumer rules above. The published
  AAR contains RxLogs' real class names. `proguard-rules.pro` is kept in the repo but is no longer used
  for the release build.
- `org.jetbrains.kotlin:kotlin-test` is now a `testImplementation` dependency instead of
  `implementation`, so it is no longer pulled into apps that depend on RxLogs.

## [1.0.10]
### Changed
- Log deletion now respects retention window: only logs older than `(today - logsRetentionPeriodInDays)` are removed when `autoClearLogs = true`.
- `Triggers.shouldClearLogs()` updated to use selective deletion and to respect `autoClearLogs`.

### Added
- `PLog.clearLogsOlderThan(retentionDays: Int)` helper to prune old logs without affecting recent ones.

## [1.0.9]
### Changed
- Parameter name in `LogsConfig` changed from `enabled` to `enableLogsWriteToFile`.


